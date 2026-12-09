import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'offline_game_progress_store.dart';

/// A player's whole save as stored in the cloud: the SQLite rows as JSON and
/// a fingerprint of them.
class CloudSave {
  const CloudSave({required this.hash, required this.data});

  final String hash;
  final String data;
}

/// Where cloud saves live. Firestore in the app; an in-memory fake in tests.
abstract interface class CloudSaveRemote {
  Future<CloudSave?> fetch(String userId);
  Future<void> upload(String userId, CloudSave save);
}

/// `users/{uid}/gameSave/current` in Firestore.
class FirestoreCloudSaveRemote implements CloudSaveRemote {
  FirestoreCloudSaveRemote({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _document(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('gameSave')
      .doc('current');

  @override
  Future<CloudSave?> fetch(String userId) async {
    // Ask the server: a cached copy could be older than this device's save.
    final snapshot = await _document(userId)
        .get(const GetOptions(source: Source.server));
    final data = snapshot.data();
    final hash = data?['hash'];
    final save = data?['data'];
    if (hash is! String || save is! String) return null;
    return CloudSave(hash: hash, data: save);
  }

  @override
  Future<void> upload(String userId, CloudSave save) => _document(userId).set({
    'hash': save.hash,
    'data': save.data,
    'schema': 1,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

enum CloudSyncOutcome {
  /// The phone and the cloud already had the same save.
  unchanged,

  /// This phone's save was sent to the cloud.
  uploaded,

  /// A newer save from the cloud (another device) was put on this phone.
  downloaded,

  /// The cloud couldn't be reached; the save stays on this phone for now.
  offline,
}

/// Keeps the progress saved on the phone (SQLite) and the player's cloud
/// save (Firebase) in step.
///
/// The game always saves to SQLite, online or not. When the cloud is
/// reachable:
///  - progress made on this phone since the last sync is uploaded;
///  - a newer save made on another device is downloaded, if this phone has
///    nothing new;
///  - if both changed, this phone's save wins (it's the one being played).
class CloudSaveSyncService {
  CloudSaveSyncService({
    OfflineGameProgressStore? store,
    CloudSaveRemote? remote,
    this.timeout = const Duration(seconds: 10),
  }) : _store = store ?? OfflineGameProgressStore.instance,
       _remoteOverride = remote;

  static final CloudSaveSyncService instance = CloudSaveSyncService();

  final OfflineGameProgressStore _store;
  final CloudSaveRemote? _remoteOverride;
  CloudSaveRemote? _defaultRemote;
  final Duration timeout;
  final Map<String, Future<CloudSyncOutcome>> _running = {};

  CloudSaveRemote get _remote =>
      _remoteOverride ?? (_defaultRemote ??= FirestoreCloudSaveRemote());

  /// Syncs [userId]'s save. Calls made while a sync is running share it.
  Future<CloudSyncOutcome> sync(String userId) =>
      _running[userId] ??= _sync(userId).whenComplete(() {
        // A block body: returning the removed future would make the sync
        // wait for itself.
        _running.remove(userId);
      });

  Future<CloudSyncOutcome> _sync(String userId) async {
    await _store.initialize();
    final local = await _store.exportSave(userId);
    final localData = jsonEncode(local);
    final localHash = saveFingerprint(localData);
    final lastSynced = await _store.syncedSaveHash(userId);

    final CloudSave? remote;
    try {
      remote = await _remote.fetch(userId).timeout(timeout);
    } on Object {
      return CloudSyncOutcome.offline;
    }

    Future<CloudSyncOutcome> upload() async {
      try {
        await _remote
            .upload(userId, CloudSave(hash: localHash, data: localData))
            .timeout(timeout);
      } on Object {
        return CloudSyncOutcome.offline;
      }
      await _store.setSyncedSaveHash(userId, localHash);
      return CloudSyncOutcome.uploaded;
    }

    if (remote == null) {
      return local.isEmpty ? CloudSyncOutcome.unchanged : upload();
    }
    if (remote.hash == localHash) {
      if (lastSynced != localHash) {
        await _store.setSyncedSaveHash(userId, localHash);
      }
      return CloudSyncOutcome.unchanged;
    }

    final localChanged = local.isNotEmpty && lastSynced != localHash;
    if (!localChanged) {
      await _store.importSave(userId, decodeSave(remote.data));
      await _store.setSyncedSaveHash(userId, remote.hash);
      return CloudSyncOutcome.downloaded;
    }
    return upload();
  }

  static Map<String, List<Map<String, Object?>>> decodeSave(String data) {
    final decoded = jsonDecode(data);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The cloud save is not a JSON object.');
    }
    return {
      for (final entry in decoded.entries)
        entry.key: [
          for (final row in entry.value as List)
            Map<String, Object?>.from(row as Map),
        ],
    };
  }
}

/// A short fingerprint of a save, the same on every platform (two 32-bit
/// FNV-1a hashes, done in 32-bit steps so the web build matches too).
String saveFingerprint(String data) {
  int fnv(int seed, List<int> bytes) {
    var hash = seed;
    for (final byte in bytes) {
      hash ^= byte;
      // hash * 16777619 (2^24 + 403), kept to 32 bits.
      hash = (hash * 403 + ((hash & 0xFF) << 24)) & 0xFFFFFFFF;
    }
    return hash;
  }

  final bytes = utf8.encode(data);
  final a = fnv(0x811C9DC5, bytes);
  final b = fnv(0x01000193 ^ bytes.length, bytes.reversed.toList());
  return '${a.toRadixString(16).padLeft(8, '0')}'
      '${b.toRadixString(16).padLeft(8, '0')}'
      '-${bytes.length}';
}
