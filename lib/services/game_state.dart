import '../models/l1_t1_progress.dart';
import '../models/l1_t2_progress.dart';
import '../models/l1_t3_progress.dart';
import '../models/l1_t4_progress.dart';
import '../models/l1_t5_progress.dart';
import '../models/l2_t1_progress.dart';
import '../models/l2_t2_progress.dart';
import '../models/l2_t3_progress.dart';
import '../models/l2_t4_progress.dart';
import '../models/l2_t5_progress.dart';
import '../models/game_flow_progress.dart';
import 'offline_game_progress_store.dart';

class GameState {
  GameState({required this.userId, OfflineGameProgressStore? store})
    : _store = store ?? OfflineGameProgressStore.instance;

  final String userId;
  final OfflineGameProgressStore _store;

  Future<L1T1Progress> loadL1T1() => _store.loadL1T1(userId);

  Future<void> saveL1T1(L1T1Progress progress) =>
      _store.saveL1T1(userId, progress);

  Future<L1T2Progress> loadL1T2() => _store.loadL1T2(userId);

  Future<void> saveL1T2(L1T2Progress progress) =>
      _store.saveL1T2(userId, progress);

  Future<L1T3Progress> loadL1T3() => _store.loadL1T3(userId);

  Future<void> saveL1T3(L1T3Progress progress) =>
      _store.saveL1T3(userId, progress);

  Future<L1T4Progress> loadL1T4() => _store.loadL1T4(userId);

  Future<void> saveL1T4(L1T4Progress progress) =>
      _store.saveL1T4(userId, progress);

  Future<L1T5Progress> loadL1T5() => _store.loadL1T5(userId);

  Future<void> saveL1T5(L1T5Progress progress) =>
      _store.saveL1T5(userId, progress);

  Future<L2T1Progress> loadL2T1() => _store.loadL2T1(userId);

  Future<void> saveL2T1(L2T1Progress progress) =>
      _store.saveL2T1(userId, progress);

  Future<L2T2Progress> loadL2T2() => _store.loadL2T2(userId);

  Future<void> saveL2T2(L2T2Progress progress) =>
      _store.saveL2T2(userId, progress);

  Future<L2T3Progress> loadL2T3() => _store.loadL2T3(userId);

  Future<void> saveL2T3(L2T3Progress progress) =>
      _store.saveL2T3(userId, progress);

  Future<L2T4Progress> loadL2T4() => _store.loadL2T4(userId);

  Future<void> saveL2T4(L2T4Progress progress) =>
      _store.saveL2T4(userId, progress);

  Future<L2T5Progress> loadL2T5() => _store.loadL2T5(userId);

  Future<void> saveL2T5(L2T5Progress progress) =>
      _store.saveL2T5(userId, progress);

  Future<GameFlowProgress> loadGameFlowProgress() =>
      _store.loadGameFlowProgress(userId);

  Future<void> saveGameFlowProgress(GameFlowProgress progress) =>
      _store.saveGameFlowProgress(userId, progress);

  Future<void> clearProgress() => _store.clear(userId);
}
