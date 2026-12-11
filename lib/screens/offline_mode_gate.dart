import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../create_player_screen.dart';
import '../services/offline_game_progress_store.dart';
import '../services/offline_progress_sync_service.dart';
import 'game_loading_screen.dart';
import 'lobby_screen.dart';
import '../services/connection_status.dart';

/// Offline play for an account that has signed in on this device before.
///
/// Progress is saved on the phone (SQLite) under the account's id and synced
/// to Firebase the next time the player signs in online.
class OfflineModeGate extends StatefulWidget {
  const OfflineModeGate({
    super.key,
    required this.onConnectAccount,
    required this.accountUserId,
    required this.player,
  });

  final VoidCallback onConnectAccount;
  final String accountUserId;

  /// The account's character, as cached on this device.
  final PlayerConfig player;

  @override
  State<OfflineModeGate> createState() => _OfflineModeGateState();
}

class _OfflineModeGateState extends State<OfflineModeGate> {
  final _progressStore = OfflineGameProgressStore.instance;
  late Future<void> _databaseReady;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isSyncing = false;
  int _progressRevision = 0;

  @override
  void initState() {
    super.initState();
    // Playing offline: the offline icon shows it (no repeated messages).
    ConnectionStatus.instance.reportOffline();
    _databaseReady = _progressStore.initialize();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _onConnectivityChanged,
      onError: (Object error) {
        debugPrint('Could not watch the network: $error');
      },
    );
    _databaseReady.then((_) => _trySyncAccountProgress());
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    if (results.any((result) => result != ConnectivityResult.none)) {
      _trySyncAccountProgress();
    }
  }

  Future<void> _trySyncAccountProgress() async {
    final userId = widget.accountUserId;
    if (_isSyncing || !mounted) return;
    _isSyncing = true;
    try {
      final localProgress = await _progressStore.load(userId);
      final guestProgress = await _progressStore.load(
        OfflineGameProgressStore.guestUserId,
      );
      if (localProgress.isEmpty && guestProgress.isEmpty) return;

      await OfflineProgressSyncService.instance.syncToAccount(userId);
      ConnectionStatus.instance.reportOnline();
      if (mounted) {
        setState(() => _progressRevision++);
        _showMessage('Offline progress synced to your account.');
      }
    } on ProgressSyncPendingException {
      // Still offline. Said once per launch; the offline icon shows it.
      // Checked first: the message only shows when really offline.
      unawaited(
        ConnectionStatus.instance.announceOffline().then((show) {
          if (!show) return;
          _showMessage(
            'Progress is safe on this device. It will sync when you are back '
            'online.',
          );
        }),
      );
    } catch (error) {
      debugPrint('Could not sync offline progress: $error');
      ConnectionStatus.instance.reportOffline();
    } finally {
      _isSyncing = false;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
          ),
        );
    });
  }

  void _retryDatabase() {
    setState(() => _databaseReady = _progressStore.initialize());
    _databaseReady.then((_) => _trySyncAccountProgress());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _databaseReady,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return GameLoadingScreen(
            key: ValueKey(('loading', _databaseReady)),
            steps: [
              LoadingStep('PREPARING OFFLINE MODE', (_, _) => _databaseReady),
            ],
          );
        }
        if (snapshot.hasError) {
          return GameLoadingScreen(
            key: ValueKey(('error', _databaseReady)),
            error: snapshot.error,
            onRetry: _retryDatabase,
          );
        }

        return LobbyScreen(
          key: ValueKey(_progressRevision),
          player: widget.player,
          onSignOut: widget.onConnectAccount,
          onLinkAccount: widget.onConnectAccount,
          userId: widget.accountUserId,
          progressStore: _progressStore,
        );
      },
    );
  }
}
