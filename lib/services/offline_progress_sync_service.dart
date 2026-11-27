import 'game_progress_service.dart';
import 'offline_game_progress_store.dart';

class ProgressSyncPendingException implements Exception {
  const ProgressSyncPendingException({
    required this.progress,
    required this.cause,
  });

  final GameProgress progress;
  final Object cause;

  @override
  String toString() => 'Progress sync is pending: $cause';
}

class SyncedGameProgressStore implements GameProgressStore {
  SyncedGameProgressStore({
    required this.userId,
    OfflineGameProgressStore? offlineStore,
    GameProgressService? onlineService,
  }) : _offlineStore = offlineStore ?? OfflineGameProgressStore.instance,
       _onlineService = onlineService ?? GameProgressService.instance;

  final String userId;
  final OfflineGameProgressStore _offlineStore;
  final GameProgressService _onlineService;

  @override
  Future<GameProgress> load(String requestedUserId) async {
    _validateUserId(requestedUserId);
    final localProgress = await _offlineStore.load(userId);
    try {
      final merged = await _onlineService.mergeOfflineProgress(
        userId,
        localProgress,
      );
      await _offlineStore.saveSnapshot(userId, merged);
      return merged;
    } catch (error) {
      throw ProgressSyncPendingException(progress: localProgress, cause: error);
    }
  }

  @override
  Future<GameProgress> completeQuest(
    String requestedUserId,
    int questId,
  ) async {
    _validateUserId(requestedUserId);
    final localProgress = await _offlineStore.completeQuest(userId, questId);
    try {
      final merged = await _onlineService.mergeOfflineProgress(
        userId,
        localProgress,
      );
      await _offlineStore.saveSnapshot(userId, merged);
      return merged;
    } catch (error) {
      throw ProgressSyncPendingException(progress: localProgress, cause: error);
    }
  }

  void _validateUserId(String requestedUserId) {
    if (requestedUserId != userId) {
      throw ArgumentError.value(
        requestedUserId,
        'requestedUserId',
        'Progress store is bound to another user.',
      );
    }
  }
}

class OfflineProgressSyncService {
  OfflineProgressSyncService({
    OfflineGameProgressStore? offlineStore,
    GameProgressService? onlineService,
  }) : _offlineStore = offlineStore ?? OfflineGameProgressStore.instance,
       _onlineService = onlineService ?? GameProgressService.instance;

  static final OfflineProgressSyncService instance =
      OfflineProgressSyncService();

  final OfflineGameProgressStore _offlineStore;
  final GameProgressService _onlineService;

  Future<GameProgress> syncToAccount(String userId) async {
    await _offlineStore.initialize();
    final accountProgress = await _offlineStore.load(userId);
    final guestProgress = await _offlineStore.load(
      OfflineGameProgressStore.guestUserId,
    );
    final localProgress = accountProgress.merge(guestProgress);

    if (localProgress.isEmpty) return localProgress;

    try {
      final merged = await _onlineService.mergeOfflineProgress(
        userId,
        localProgress,
      );
      await _offlineStore.saveSnapshot(userId, merged);
      if (!guestProgress.isEmpty) {
        await _offlineStore.clear(OfflineGameProgressStore.guestUserId);
      }
      return merged;
    } catch (error) {
      await _offlineStore.saveSnapshot(userId, localProgress);
      throw ProgressSyncPendingException(
        progress: localProgress,
        cause: error,
      );
    }
  }
}
