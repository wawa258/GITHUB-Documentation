import 'package:flutter/material.dart';

import '../create_player_screen.dart';
import '../services/account_service.dart';
import '../services/game_progress_service.dart';
import '../services/offline_game_progress_store.dart';
import '../services/player_stats_service.dart';
import '../data/story_progress.dart';
import 'account_pages.dart';
import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';
import '../data/points_rules.dart';

enum LobbySection {
  adventure,
  notifications,
  points,
  profile,
  settings,
  wardrobe,
}

class LobbySectionPage extends StatefulWidget {
  const LobbySectionPage({
    super.key,
    required this.section,
    required this.player,
    required this.progress,
    required this.onStartAdventure,
    required this.onSignOut,
    this.sheets,
    this.onLinkAccount,
    this.onOpenPoints,
    this.userId,
    this.account,
    this.stats,
  });

  final LobbySection section;
  final PlayerConfig player;
  final GameProgress progress;
  final SheetSet? sheets;
  final Future<void> Function() onStartAdventure;
  final VoidCallback onSignOut;
  final VoidCallback? onLinkAccount;
  final VoidCallback? onOpenPoints;

  /// The player whose progress and notifications are shown.
  final String? userId;

  /// The signed-in account, for profile actions. Null when playing offline.
  final LobbyAccount? account;

  /// The real game progress; falls back to [progress] when not loaded.
  final PlayerStats? stats;

  @override
  State<LobbySectionPage> createState() => _LobbySectionPageState();
}

class _LobbySectionPageState extends State<LobbySectionPage> {
  /// The player shown on this page; updated after Edit Profile saves.
  late PlayerConfig _player = widget.player;
  PlayerStats get _stats => widget.stats ?? PlayerStats.empty;
  int get _level => _stats.level;
  int get _points => _stats.points;
  int get _exp => widget.stats?.exp ?? widget.progress.experience;
  int get _tasksDone =>
      widget.stats?.tasksDone ?? widget.progress.completedQuestIds.length;
  Future<List<ActivityRecord>>? _activity;

  @override
  void initState() {
    super.initState();
    if (widget.section == LobbySection.wardrobe) {
      _loadLookSheets(widget.player.gender);
    }
    final userId = widget.userId;
    if (widget.section == LobbySection.notifications && userId != null) {
      final store =
          widget.account?.service.store ?? OfflineGameProgressStore.instance;
      _activity = store.activities(userId).then((records) async {
        await store.markActivitiesRead(userId);
        return records;
      });
    }
  }

  static const _ink = Color(0xFF0D0620);
  static const _gold = Color(0xFFFFC933);
  static const _lav = Color(0xFFC6ADFF);
  static const _line = Color(0xFF4A3278);
  static const _lineHi = Color(0xFF8F6BFF);
  static const _panel = Color(0xFF24145C);
  static const _row = Color(0xFF2F1B50);

  String get _title => switch (widget.section) {
    LobbySection.adventure => 'Choose your mission',
    LobbySection.notifications => 'Notifications',
    LobbySection.points => 'Your points',
    LobbySection.profile => 'Player profile',
    LobbySection.settings => 'Settings',
    LobbySection.wardrobe => 'Wardrobe',
  };

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
  }) => Container(
    decoration: BoxDecoration(
      color: _panel.withValues(alpha: .94),
      border: Border.all(color: _line, width: 1.5),
    ),
    padding: padding,
    child: child,
  );

  Widget _button({
    Key? key,
    required String label,
    required VoidCallback onPressed,
    bool primary = false,
    Widget? icon,
    double? width,
  }) => Semantics(
    key: key,
    button: true,
    label: label,
    excludeSemantics: true,
    child: SizedBox(
      width: width,
      height: 48,
      child: Material(
        color: primary ? _gold : _panel,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border.all(color: primary ? _gold : _lineHi, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon, const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: px(
                      8,
                      primary ? const Color(0xFF2A1608) : Colors.white,
                    ),
                  ),
                ),
                if (primary) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward,
                    color: Color(0xFF2A1608),
                    size: 17,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _character({required double width, required double height}) {
    final player = _player;
    final sheets = widget.sheets;
    if (sheets == null) {
      return SizedBox(
        width: width,
        height: height,
        child: const Icon(Icons.person, color: _gold, size: 72),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: SpritePainter(
          sheets,
          player.skin,
          player.hairLength,
          player.hairColor,
          player.outfit,
          0,
          kIdleCol,
        ),
      ),
    );
  }

  Widget _header() => Stack(
    children: [
      Positioned(
        left: 24,
        top: 16,
        child: Semantics(
          button: true,
          label: 'Back to lobby',
          excludeSemantics: true,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: _panel,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: _lineHi, width: 1.5),
                  ),
                  child: const Icon(Icons.arrow_back, color: _lav, size: 20),
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: 78,
        top: 27,
        child: Text(
          _title,
          style: inter(17, Colors.white, w: FontWeight.w700, ls: 0),
        ),
      ),
      Positioned(
        top: 26,
        left: 0,
        right: 0,
        child: IgnorePointer(child: Center(child: PixelWordmark(size: 17))),
      ),
      Positioned(
        right: 24,
        top: 16,
        child: Semantics(
          button: widget.onOpenPoints != null,
          label: '${_points} points',
          excludeSemantics: true,
          child: SizedBox(
            width: 104,
            height: 44,
            child: Material(
              color: _panel,
              child: InkWell(
                onTap: widget.onOpenPoints,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: _lineHi, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: _gold, size: 21),
                      const SizedBox(width: 8),
                      Text(
                        '${_points} PTS',
                        style: inter(
                          11,
                          Colors.white,
                          w: FontWeight.w700,
                          ls: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _profile() => Row(
    children: [
      if (widget.account case final account?) ...[
        _profileCharacterCard(),
        const SizedBox(width: 16),
        Expanded(child: _accountCard(account)),
      ] else ...[
        SizedBox(
          width: 260,
          child: _card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _character(width: 150, height: 178),
                const SizedBox(height: 8),
                Text(
                  _player.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: px(8, Colors.white),
                ),
                const SizedBox(height: 10),
                Text('Level ${_level}', style: inter(12, _lav)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR JOURNEY', style: px(8, _lav)),
                const SizedBox(height: 14),
                Text(
                  _exp == 0
                      ? 'A new adventure begins'
                      : 'Your adventure continues',
                  style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your progress will appear here as you complete missions.',
                  style: inter(12, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _statCard('$_tasksDone', 'Tasks completed'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _statCard('${_points}', 'Total points')),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Current level', style: inter(11, _lav)),
                    Text('LEVEL ${_level}', style: px(8, _lav)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  Widget _profileCharacterCard() => SizedBox(
    width: 230,
    child: _card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _character(width: 140, height: 166),
          const SizedBox(height: 8),
          Text(
            _player.name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: px(8, Colors.white),
          ),
          const SizedBox(height: 8),
          Text('Level ${_level} · ${_points} pts', style: inter(11, _lav)),
        ],
      ),
    ),
  );

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(
      children: [
        SizedBox(width: 92, child: Text(label, style: inter(10.5, _lav))),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: inter(12, Colors.white, ls: 0),
          ),
        ),
      ],
    ),
  );

  Widget _accountButton(
    String label,
    IconData icon,
    VoidCallback onPressed, {
    bool primary = false,
    bool danger = false,
  }) => SizedBox(
    height: 34,
    child: Material(
      color: primary ? _gold : const Color(0xFF2F1B50),
      child: InkWell(
        key: ValueKey('profile-${label.toLowerCase().replaceAll(' ', '-')}'),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: danger
                  ? const Color(0xFFFF7A7A)
                  : (primary ? _gold : _lineHi),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: primary
                    ? _ink
                    : (danger ? const Color(0xFFFF7A7A) : _lav),
              ),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: px(
                  6,
                  primary
                      ? _ink
                      : (danger ? const Color(0xFFFF7A7A) : Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _panel,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: _lineHi),
          borderRadius: BorderRadius.zero,
        ),
        title: Text('Log out?', style: px(10, Colors.white)),
        content: Text(
          'Your progress is saved. You will need to sign in again to play '
          'on this phone.',
          style: inter(12, _lav, w: FontWeight.w500, ls: 0),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('CANCEL', style: px(7, _lav)),
          ),
          TextButton(
            key: const ValueKey('logout-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('LOG OUT', style: px(7, _gold)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    Navigator.of(context).pop();
    widget.onSignOut();
  }

  Widget _accountCard(LobbyAccount account) {
    final player = _player;
    final email = account.email;
    return _card(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('ACCOUNT', style: px(8, _lav)),
              const Spacer(),
              if (email != null)
                Text(
                  account.emailVerified
                      ? 'EMAIL VERIFIED'
                      : 'EMAIL NOT VERIFIED',
                  style: px(
                    6,
                    account.emailVerified
                        ? const Color(0xFF8BE6B0)
                        : const Color(0xFFFF7A7A),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _detailRow('Character', player.name),
          _detailRow(
            'Full name',
            player.fullName.isEmpty ? 'Not set' : player.fullName,
          ),
          _detailRow(
            'Section',
            player.section.isEmpty ? 'Not set' : player.section,
          ),
          _detailRow(
            'Email',
            email == null ? 'Google / Facebook sign-in' : maskEmail(email),
          ),
          const Spacer(),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _accountButton('Edit profile', Icons.edit_outlined, () async {
                final saved = await showEditProfileDialog(
                  context,
                  player: player,
                  account: account,
                );
                if (saved != null && mounted) {
                  setState(() => _player = saved);
                }
              }, primary: true),
              _accountButton(
                'Progress report',
                Icons.bar_chart,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProgressReportPage(
                      userId: account.userId,
                      playerName: player.fullName.isEmpty
                          ? player.name
                          : player.fullName,
                    ),
                  ),
                ),
              ),
              _accountButton('Change password', Icons.key_outlined, () async {
                final message = await account.service.sendPasswordReset(
                  account.userId,
                  account.usesPassword ? email : null,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(message)));
              }),
              if (email != null && !account.emailVerified)
                _accountButton(
                  'Verify email',
                  Icons.mark_email_read_outlined,
                  () async {
                    final message = await account.service.sendEmailVerification(
                      account.userId,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(message)));
                  },
                ),
              _accountButton(
                'Report a problem',
                Icons.report_gmailerrorred_outlined,
                () => showReportProblemDialog(context, account: account),
              ),
              _accountButton(
                'Privacy',
                Icons.shield_outlined,
                () => showPrivacySecurityDialog(context),
              ),
              _accountButton('Log out', Icons.logout, _confirmSignOut),
              _accountButton(
                'Delete account',
                Icons.delete_outline,
                () => showDeleteAccountDialog(context, account: account),
                danger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Points earned in each level, from the real game progress.
  Widget _pointsByLevel() {
    // Finished levels, and the level being played once it has wrong
    // answers (they already take 10 points each).
    final byLevel = <int, int>{
      for (final level in {..._stats.levelsDone, ..._stats.wrongByLevel.keys})
        if (_stats.isDone(level) || (_stats.wrongByLevel[level] ?? 0) > 0)
          level: _stats.levelPoints(level),
    };
    final levels = byLevel.keys.toList()..sort();
    return ListView(
      children: [
        if (_stats.flow.tutorialCompleted && !_stats.flow.tutorialSkipped)
          Container(
            key: const ValueKey('points-tutorial'),
            margin: const EdgeInsets.only(bottom: 5),
            color: const Color(0xFF2F1B50),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.school, color: _gold, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tutorial',
                    style: inter(11.5, Colors.white, ls: 0),
                  ),
                ),
                Text(
                  '${PointsRules.tutorialPoints} pts',
                  style: inter(11.5, _gold, ls: 0),
                ),
              ],
            ),
          ),
        for (final level in levels)
          Container(
            key: ValueKey('points-level-$level'),
            margin: const EdgeInsets.only(bottom: 5),
            color: const Color(0xFF2F1B50),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.star, color: _gold, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Level $level · ${storyLevel(level).place}',
                    style: inter(11.5, Colors.white, ls: 0),
                  ),
                ),
                Text(
                  _stats.isDone(level)
                      ? '${byLevel[level]} / ${PointsRules.levelPoints} pts'
                      : '${byLevel[level]} pts · playing',
                  style: inter(
                    11.5,
                    _stats.isDone(level) ? _gold : const Color(0xFFFF8A8A),
                    ls: 0,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _statCard(String value, String label) => Container(
    color: const Color(0xFF2F1B50),
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(value, style: inter(24, _gold, w: FontWeight.w700, ls: 0)),
        const SizedBox(height: 8),
        Text(label, style: inter(11, _lav, w: FontWeight.w500, ls: 0)),
      ],
    ),
  );

  Widget _pointsPage() => Row(
    children: [
      SizedBox(
        width: 260,
        child: _card(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_border, color: _gold, size: 64),
              const SizedBox(height: 6),
              Text(
                '${_points}',
                style: inter(42, _gold, w: FontWeight.w700, ls: 0),
              ),
              const SizedBox(height: 10),
              Text('TOTAL POINTS', style: px(8, _lav)),
              const SizedBox(height: 6),
              Text(
                'out of ${PointsRules.maxPoints}',
                style: inter(11, _lav, w: FontWeight.w500, ls: 0),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Points activity',
                style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
              ),
              const SizedBox(height: 10),
              Text(
                _points == 0 && _stats.wrongAnswers == 0
                    ? 'Tutorial: ${PointsRules.tutorialPoints} pts. Each level: '
                          '${PointsRules.levelPoints} pts, minus '
                          '${PointsRules.wrongAnswerPenalty} for each wrong answer.'
                    : '$_exp EXP · $_tasksDone tasks completed · '
                          '${_stats.wrongAnswers} wrong answers',
                style: inter(12, _lav, w: FontWeight.w500, ls: 0),
              ),
              const SizedBox(height: 10),
              if (_points > 0 ||
                  _stats.levelsDone.isNotEmpty ||
                  _stats.wrongAnswers > 0)
                Expanded(child: _pointsByLevel())
              else
                Expanded(
                  child: Container(
                    color: const Color(0xFF2F1B50),
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: _gold, size: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _points == 0
                                    ? 'Your first points are ahead'
                                    : 'You have ${_points} points',
                                style: inter(
                                  15,
                                  Colors.white,
                                  w: FontWeight.w700,
                                  ls: 0,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Complete your first mission to start your points history.',
                                style: inter(
                                  11,
                                  _lav,
                                  w: FontWeight.w500,
                                  ls: 0,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _button(
                                  label: 'Start adventure',
                                  primary: true,
                                  width: 170,
                                  onPressed: widget.onStartAdventure,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _notifications() {
    final activity = _activity;
    if (activity == null) return _emptyNotifications();
    return FutureBuilder<List<ActivityRecord>>(
      future: activity,
      builder: (context, snapshot) {
        final records = snapshot.data;
        if (snapshot.hasError || (records != null && records.isEmpty)) {
          return _emptyNotifications();
        }
        final unread = records?.where((r) => !r.read).length ?? 0;
        return _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your inbox',
                    style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
                  ),
                  Text('$unread NEW', style: px(8, _lav)),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: records == null
                    ? const Center(
                        child: CircularProgressIndicator(color: _gold),
                      )
                    : ActivityList(records: records),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyNotifications() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your inbox',
              style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
            ),
            Text('0 NEW', style: px(8, _lav)),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            width: double.infinity,
            color: const Color(0xFF2F1B50),
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.notifications_none, color: _lav, size: 48),
                const SizedBox(width: 28),
                SizedBox(
                  width: 470,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You're all caught up",
                        style: inter(
                          18,
                          Colors.white,
                          w: FontWeight.w700,
                          ls: 0,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'There are no notifications yet.\nYour latest game updates will appear here.',
                        style: inter(11, _lav, w: FontWeight.w500, ls: 0),
                      ),
                      const SizedBox(height: 14),
                      _button(
                        label: 'Back to lobby',
                        width: 118,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  // ---------------------------------------------------------------- Wardrobe

  late PlayerConfig _look = widget.player;
  final Map<int, SheetSet> _lookSheets = {};
  bool _savingLook = false;

  bool get _lookChanged =>
      _look.gender != widget.player.gender ||
      _look.skin != widget.player.skin ||
      _look.hairLength != widget.player.hairLength ||
      _look.hairColor != widget.player.hairColor ||
      _look.outfit != widget.player.outfit;

  Future<void> _loadLookSheets(int gender) async {
    if (_lookSheets.containsKey(gender)) return;
    if (gender == widget.player.gender && widget.sheets != null) {
      _lookSheets[gender] = widget.sheets!;
      return;
    }
    try {
      final sheets = await loadSheets(gender == 0 ? 'm' : 'f');
      if (mounted) setState(() => _lookSheets[gender] = sheets);
    } on Object catch (error) {
      debugPrint('Wardrobe sprite failed to load: $error');
    }
  }

  void _setLook({
    int? gender,
    int? skin,
    int? hairLength,
    int? hairColor,
    int? outfit,
  }) {
    final next = PlayerConfig(
      _look.name,
      gender ?? _look.gender,
      skin ?? _look.skin,
      hairLength ?? _look.hairLength,
      hairColor ?? _look.hairColor,
      outfit ?? _look.outfit,
      fullName: _look.fullName,
      section: _look.section,
    );
    setState(() => _look = next);
    _loadLookSheets(next.gender);
  }

  Future<void> _saveLook() async {
    final account = widget.account;
    if (account == null) return;
    setState(() => _savingLook = true);
    final problem = await account.service.updateProfile(
      account.userId,
      _look,
      detail: 'Your character look was changed in the wardrobe.',
      type: ActivityType.lookChanged,
    );
    if (!mounted) return;
    setState(() => _savingLook = false);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    account.onProfileSaved(_look);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New look saved. It is used in the game.')),
    );
    Navigator.of(context).pop();
  }

  Widget _lookPreview(double width, double height) {
    final sheets = _lookSheets[_look.gender];
    if (sheets == null) {
      return SizedBox(
        width: width,
        height: height,
        child: const Icon(Icons.person, color: _gold, size: 72),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: SpritePainter(
          sheets,
          _look.skin,
          _look.hairLength,
          _look.hairColor,
          _look.outfit,
          0,
          kIdleCol,
        ),
      ),
    );
  }

  Widget _lookRow(
    String title,
    List<String> labels,
    int selected,
    ValueChanged<int> onPick, {
    List<Color>? colors,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      children: [
        SizedBox(width: 82, child: Text(title, style: px(6, _lav))),
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Material(
              color: i == selected ? const Color(0xFF352052) : _row,
              child: InkWell(
                key: ValueKey(
                  'wardrobe-${title.toLowerCase().replaceAll(' ', '-')}-$i',
                ),
                onTap: () => onPick(i),
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    border: Border.all(color: i == selected ? _gold : _line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (colors != null) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: colors[i],
                            border: Border.all(color: Colors.white54),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        labels[i],
                        style: inter(
                          10.5,
                          i == selected ? _gold : Colors.white,
                          ls: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _wardrobe() {
    final canSave = widget.account != null && _lookChanged && !_savingLook;
    return Row(
      children: [
        SizedBox(
          width: 230,
          child: _card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _lookPreview(160, 180),
                const SizedBox(height: 10),
                Text(
                  _look.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: px(8, Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  _lookChanged ? 'Preview: not saved yet' : 'Current look',
                  style: inter(11, _lookChanged ? _gold : _lav),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _card(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Change your look',
                  style: inter(15, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 2),
                Text(
                  'Used in the town and in every level.',
                  style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 8),
                _lookRow(
                  'Body',
                  const ['Boy', 'Girl'],
                  _look.gender,
                  (i) => _setLook(gender: i),
                ),
                _lookRow(
                  'Skin',
                  [for (final s in skins) s.$1],
                  _look.skin,
                  (i) => _setLook(skin: i),
                  colors: [for (final s in skins) s.$2],
                ),
                _lookRow(
                  'Hair',
                  lengths,
                  _look.hairLength,
                  (i) => _setLook(hairLength: i),
                ),
                _lookRow(
                  'Hair color',
                  [for (final h in hairs) h.$1],
                  _look.hairColor,
                  (i) => _setLook(hairColor: i),
                  colors: [for (final h in hairs) h.$2],
                ),
                _lookRow(
                  'Outfit',
                  [for (final o in outfits) o.$1],
                  _look.outfit,
                  (i) => _setLook(outfit: i),
                  colors: [for (final o in outfits) o.$2],
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.account == null
                            ? 'Sign in while online to save a new look.'
                            : (_lookChanged
                                  ? 'Save to use this look in the game.'
                                  : 'Pick a new style above.'),
                        style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                      ),
                    ),
                    Opacity(
                      opacity: canSave ? 1 : .45,
                      child: _accountButton(
                        _savingLook ? 'Saving' : 'Save look',
                        Icons.check,
                        canSave ? _saveLook : () {},
                        primary: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _levelRow(StoryLevel story) {
    final done = _stats.isDone(story.number);
    final current = story.number == _level && story.available;
    final color = done
        ? const Color(0xFF8BE6B0)
        : current
        ? _gold
        : _lav;
    return Container(
      key: ValueKey('adventure-level-${story.number}'),
      height: 30,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: current ? const Color(0xFF352052) : _panel,
        border: Border.all(color: current ? _lineHi : _line),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Icon(
            done
                ? Icons.check_circle_outline
                : current
                ? Icons.play_arrow
                : Icons.lock_outline,
            color: color,
            size: 15,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Level ${story.number} · ${story.place}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: inter(10.5, done || current ? Colors.white : _lav),
            ),
          ),
          Text(
            done
                ? 'DONE'
                : current
                ? 'NOW'
                : story.available
                ? 'LOCKED'
                : 'SOON',
            style: px(5.5, color),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _adventure() {
    final stats = _stats;
    final story = storyLevel(_level);
    return Row(
      children: [
        SizedBox(
          width: 312,
          child: _card(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ALL LEVELS', style: px(7, _gold)),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [for (final s in storyLevels) _levelRow(s)],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR CURRENT LEVEL', style: px(7, _lav)),
                const SizedBox(height: 14),
                Text(
                  'Level ${story.number} · ${story.place}',
                  style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 12),
                Text(
                  story.goHint,
                  style: inter(12, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 14),
                Container(
                  color: const Color(0xFF2F1B50),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Level progress', style: inter(10, _lav)),
                          Text(
                            '${stats.levelTasksDone}/${stats.levelTasksTotal} '
                            'tasks',
                            style: inter(10, _lav),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRect(
                        child: LinearProgressIndicator(
                          value: stats.levelProgress,
                          minHeight: 6,
                          color: _gold,
                          backgroundColor: _line,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: _button(
                    label: story.available ? 'Enter the town' : 'Coming soon',
                    primary: true,
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await widget.onStartAdventure();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Settings

  Widget _infoRow(IconData icon, String title, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _gold, size: 17),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$title  ',
                  style: inter(11, Colors.white, ls: 0),
                ),
                TextSpan(
                  text: text,
                  style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _settings() {
    final account = widget.account;
    return Row(
      children: [
        SizedBox(
          width: 330,
          child: _card(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account',
                  style: inter(17, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 6),
                Text(
                  account == null
                      ? 'Playing offline on this phone.'
                      : 'Signed in as ${maskEmail(account.email ?? '')}',
                  style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _accountButton(
                      'Privacy',
                      Icons.shield_outlined,
                      () => showPrivacySecurityDialog(context),
                    ),
                    if (account != null)
                      _accountButton(
                        'Report a problem',
                        Icons.report_gmailerrorred_outlined,
                        () =>
                            showReportProblemDialog(context, account: account),
                      ),
                    if (widget.onLinkAccount != null)
                      _accountButton('Sign in & sync', Icons.cloud_sync, () {
                        Navigator.of(context).pop();
                        widget.onLinkAccount!();
                      }),
                    _accountButton('Log out', Icons.logout, _confirmSignOut),
                  ],
                ),
                const Spacer(),
                Text('SAVING', style: px(6, _gold)),
                const SizedBox(height: 6),
                Text(
                  'Progress saves on this phone after every task and syncs to '
                  'your account when you are online. You can keep playing '
                  'offline after your first sign-in.',
                  style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _card(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How to play',
                  style: inter(17, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 10),
                _infoRow(
                  Icons.gamepad_outlined,
                  'Walk',
                  'Use the on-screen D-pad.',
                ),
                _infoRow(
                  Icons.touch_app_outlined,
                  'Talk / use',
                  'Stand near a person or computer and tap the action button.',
                ),
                _infoRow(
                  Icons.map_outlined,
                  'Minimap',
                  'Top right of the town. Tap the small button to hide it.',
                ),
                _infoRow(
                  Icons.menu_book_outlined,
                  'Tasks',
                  'The quest journal tells you where to go next. Levels open '
                      'in order, 1 to 10.',
                ),
                _infoRow(
                  Icons.smart_toy_outlined,
                  'Helper Bot',
                  'Inside a task, ask it to explain the options.',
                ),
                const Spacer(),
                Text('CODENECT · v1.0', style: px(6, _lav)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _content() {
    final child = switch (widget.section) {
      LobbySection.adventure => _adventure(),
      LobbySection.notifications => _notifications(),
      LobbySection.points => _pointsPage(),
      LobbySection.profile => _profile(),
      LobbySection.settings => _settings(),
      LobbySection.wardrobe => _wardrobe(),
    };
    return Positioned(left: 24, right: 24, top: 76, bottom: 16, child: child);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _ink,
    body: Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 844,
          height: 390,
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedCodenectBackground()),
              const Positioned.fill(
                child: ColoredBox(color: Color(0x520D0620)),
              ),
              _header(),
              _content(),
            ],
          ),
        ),
      ),
    ),
  );
}
