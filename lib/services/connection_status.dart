import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'internet_probe.dart';

/// Whether the game is online right now, for the small offline icon in the
/// lobby and the game.
///
/// It is not guessed from errors: a failed Firebase call only asks for a
/// check ([reportOffline]), and the check really connects to Firebase's
/// server. The network is watched too, and while offline it is checked
/// again every few seconds, so the icon goes away by itself when the
/// internet comes back.
///
/// The long "you're offline, progress is saved on this phone" message is
/// shown only once per launch ([announceOffline]); after that the icon says
/// it without covering the screen.
class ConnectionStatus {
  ConnectionStatus._();

  static final ConnectionStatus instance = ConnectionStatus._();

  /// How often to check again while offline.
  static const recheckEvery = Duration(seconds: 10);

  /// True while playing offline (the internet can't be reached).
  final ValueNotifier<bool> offline = ValueNotifier<bool>(false);

  /// Answers "can the internet be reached?". Replaced in tests.
  Future<bool> Function() probe = canReachInternet;

  bool _announced = false;
  Future<bool>? _checking;
  Timer? _recheck;
  StreamSubscription<List<ConnectivityResult>>? _network;

  /// Starts watching the network (once, when the app starts).
  void start() {
    if (_network != null) return;
    try {
      _network = Connectivity().onConnectivityChanged.listen(
        (results) {
          if (results.every((result) => result == ConnectivityResult.none)) {
            _setOffline(true);
          } else {
            unawaited(check());
          }
        },
        onError: (Object error) {
          debugPrint('Could not watch the network: $error');
        },
      );
    } on Object catch (error) {
      debugPrint('Could not watch the network: $error');
    }
    unawaited(check());
  }

  /// Checks the connection now. True when online.
  Future<bool> check() {
    final running = _checking;
    if (running != null) return running;
    final next = _runCheck();
    _checking = next;
    return next;
  }

  Future<bool> _runCheck() async {
    var online = false;
    try {
      online = await probe();
    } on Object {
      online = false;
    } finally {
      _checking = null;
    }
    _setOffline(!online);
    return online;
  }

  void _setOffline(bool value) {
    offline.value = value;
    _recheck?.cancel();
    _recheck = value ? Timer(recheckEvery, () => unawaited(check())) : null;
  }

  /// Something could not reach Firebase: check whether the internet is
  /// really gone (it may have been another problem).
  void reportOffline() => unawaited(check());

  /// Firebase answered: we are online.
  void reportOnline() => _setOffline(false);

  /// Whether to show the "you're offline" message now: only when really
  /// offline, and only the first time in this launch.
  Future<bool> announceOffline() async {
    final online = await check();
    if (online || _announced) return false;
    _announced = true;
    return true;
  }

  @visibleForTesting
  void reset() {
    _recheck?.cancel();
    _recheck = null;
    _checking = null;
    offline.value = false;
    _announced = false;
  }
}
