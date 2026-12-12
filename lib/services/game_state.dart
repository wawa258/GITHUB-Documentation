import 'package:flutter/foundation.dart' show ValueNotifier;

import 'dart:async';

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
import '../models/l3_t1_progress.dart';
import '../models/l3_t2_progress.dart';
import '../models/l3_t3_progress.dart';
import '../models/l3_t4_progress.dart';
import '../models/l3_t5_progress.dart';
import '../models/l3_t6_progress.dart';
import '../models/l4_t1_progress.dart';
import '../models/l4_t2_progress.dart';
import '../models/l4_t3_progress.dart';
import '../models/l4_t4_progress.dart';
import '../models/l4_t5_progress.dart';
import '../models/level_task_progress.dart';
import '../models/game_flow_progress.dart';
import '../models/player_journey.dart';
import 'offline_game_progress_store.dart';
import 'player_stats_service.dart';

class GameState {
  GameState({required this.userId, OfflineGameProgressStore? store})
    : _store = store ?? OfflineGameProgressStore.instance;

  final String userId;
  final OfflineGameProgressStore _store;

  /// The player's whole result so far.
  Future<PlayerStats> stats() =>
      PlayerStatsService(store: _store).load(userId);

  /// The player's points now (see PointsRules).
  Future<int> points() async => (await stats()).points;

  static final StreamController<String> _progressSaved =
      StreamController<String>.broadcast();

  /// The user ID of a player whose progress was just saved on the phone.
  /// The signed-in screen listens and sends the progress to Firestore, so
  /// the admin website sees it while the student is still playing.
  static Stream<String> get progressSaved => _progressSaved.stream;

  /// Counts this game's own saves (the game's HUD listens to it).
  final ValueNotifier<int> saves = ValueNotifier<int>(0);

  Future<void> _saved(Future<void> save) async {
    await save;
    _progressSaved.add(userId);
    saves.value++;
  }

  Future<PlayerJourney> loadJourney() => _store.loadJourney(userId);

  /// Not announced on [progressSaved]: play time is saved every half
  /// minute and goes to Firestore with the next task save or when the
  /// player leaves the game.
  Future<void> saveJourney(PlayerJourney journey) =>
      _store.saveJourney(userId, journey);

  Future<L1T1Progress> loadL1T1() => _store.loadL1T1(userId);

  Future<void> saveL1T1(L1T1Progress progress) =>
      _saved(_store.saveL1T1(userId, progress));

  Future<L1T2Progress> loadL1T2() => _store.loadL1T2(userId);

  Future<void> saveL1T2(L1T2Progress progress) =>
      _saved(_store.saveL1T2(userId, progress));

  Future<L1T3Progress> loadL1T3() => _store.loadL1T3(userId);

  Future<void> saveL1T3(L1T3Progress progress) =>
      _saved(_store.saveL1T3(userId, progress));

  Future<L1T4Progress> loadL1T4() => _store.loadL1T4(userId);

  Future<void> saveL1T4(L1T4Progress progress) =>
      _saved(_store.saveL1T4(userId, progress));

  Future<L1T5Progress> loadL1T5() => _store.loadL1T5(userId);

  Future<void> saveL1T5(L1T5Progress progress) =>
      _saved(_store.saveL1T5(userId, progress));

  Future<L2T1Progress> loadL2T1() => _store.loadL2T1(userId);

  Future<void> saveL2T1(L2T1Progress progress) =>
      _saved(_store.saveL2T1(userId, progress));

  Future<L2T2Progress> loadL2T2() => _store.loadL2T2(userId);

  Future<void> saveL2T2(L2T2Progress progress) =>
      _saved(_store.saveL2T2(userId, progress));

  Future<L2T3Progress> loadL2T3() => _store.loadL2T3(userId);

  Future<void> saveL2T3(L2T3Progress progress) =>
      _saved(_store.saveL2T3(userId, progress));

  Future<L2T4Progress> loadL2T4() => _store.loadL2T4(userId);

  Future<void> saveL2T4(L2T4Progress progress) =>
      _saved(_store.saveL2T4(userId, progress));

  Future<L2T5Progress> loadL2T5() => _store.loadL2T5(userId);

  Future<void> saveL2T5(L2T5Progress progress) =>
      _saved(_store.saveL2T5(userId, progress));

  Future<L3T1Progress> loadL3T1() => _store.loadL3T1(userId);

  Future<void> saveL3T1(L3T1Progress progress) =>
      _saved(_store.saveL3T1(userId, progress));

  Future<L3T2Progress> loadL3T2() => _store.loadL3T2(userId);

  Future<void> saveL3T2(L3T2Progress progress) =>
      _saved(_store.saveL3T2(userId, progress));

  Future<L3T3Progress> loadL3T3() => _store.loadL3T3(userId);

  Future<void> saveL3T3(L3T3Progress progress) =>
      _saved(_store.saveL3T3(userId, progress));

  Future<L3T4Progress> loadL3T4() => _store.loadL3T4(userId);

  Future<void> saveL3T4(L3T4Progress progress) =>
      _saved(_store.saveL3T4(userId, progress));

  Future<L3T5Progress> loadL3T5() => _store.loadL3T5(userId);

  Future<void> saveL3T5(L3T5Progress progress) =>
      _saved(_store.saveL3T5(userId, progress));

  Future<L3T6Progress> loadL3T6() => _store.loadL3T6(userId);

  Future<void> saveL3T6(L3T6Progress progress) =>
      _saved(_store.saveL3T6(userId, progress));

  Future<L4T1Progress> loadL4T1() => _store.loadL4T1(userId);

  Future<void> saveL4T1(L4T1Progress progress) =>
      _saved(_store.saveL4T1(userId, progress));

  Future<L4T2Progress> loadL4T2() => _store.loadL4T2(userId);

  Future<void> saveL4T2(L4T2Progress progress) =>
      _saved(_store.saveL4T2(userId, progress));

  Future<L4T3Progress> loadL4T3() => _store.loadL4T3(userId);

  Future<void> saveL4T3(L4T3Progress progress) =>
      _saved(_store.saveL4T3(userId, progress));

  Future<L4T4Progress> loadL4T4() => _store.loadL4T4(userId);

  Future<void> saveL4T4(L4T4Progress progress) =>
      _saved(_store.saveL4T4(userId, progress));

  Future<L4T5Progress> loadL4T5() => _store.loadL4T5(userId);

  Future<void> saveL4T5(L4T5Progress progress) =>
      _saved(_store.saveL4T5(userId, progress));

  Future<LevelTaskProgress> loadBuildingTask(String puzzleId) =>
      _store.loadBuildingTask(userId, puzzleId);

  Future<void> saveBuildingTask(String puzzleId, LevelTaskProgress progress) =>
      _saved(_store.saveBuildingTask(userId, puzzleId, progress));

  Future<GameFlowProgress> loadGameFlowProgress() =>
      _store.loadGameFlowProgress(userId);

  Future<void> saveGameFlowProgress(GameFlowProgress progress) =>
      _saved(_store.saveGameFlowProgress(userId, progress));

  Future<void> clearProgress() => _store.clear(userId);
}
