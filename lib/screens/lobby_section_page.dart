import 'package:flutter/material.dart';

import '../create_player_screen.dart';
import '../services/game_progress_service.dart';
import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';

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
  });

  final LobbySection section;
  final PlayerConfig player;
  final GameProgress progress;
  final SheetSet? sheets;
  final Future<void> Function() onStartAdventure;
  final VoidCallback onSignOut;
  final VoidCallback? onLinkAccount;
  final VoidCallback? onOpenPoints;

  @override
  State<LobbySectionPage> createState() => _LobbySectionPageState();
}

class _LobbySectionPageState extends State<LobbySectionPage> {
  bool _musicEnabled = true;
  bool _effectsEnabled = true;
  double _volume = .75;
  String _language = 'English';
  String _textSize = 'Default';
  bool _saved = false;

  static const _ink = Color(0xFF0D0620);
  static const _gold = Color(0xFFFFC933);
  static const _lav = Color(0xFFC6ADFF);
  static const _line = Color(0xFF4A3278);
  static const _lineHi = Color(0xFF8F6BFF);
  static const _panel = Color(0xFF24145C);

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
    required String label,
    required VoidCallback onPressed,
    bool primary = false,
    Widget? icon,
    double? width,
  }) => Semantics(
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
    final player = widget.player;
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
          label: '${widget.progress.points} points',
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
                        '${widget.progress.points} PTS',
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
      SizedBox(
        width: 260,
        child: _card(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _character(width: 150, height: 178),
              const SizedBox(height: 8),
              Text(
                widget.player.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: px(8, Colors.white),
              ),
              const SizedBox(height: 10),
              Text('Level ${widget.progress.level}', style: inter(12, _lav)),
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
                widget.progress.experience == 0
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
                      child: _statCard(
                        '${widget.progress.completedQuestIds.length}',
                        'Missions completed',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        '${widget.progress.points}',
                        'Total points',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Current level', style: inter(11, _lav)),
                  Text('LEVEL ${widget.progress.level}', style: px(8, _lav)),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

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

  Widget _points() => Row(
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
                '${widget.progress.points}',
                style: inter(42, _gold, w: FontWeight.w700, ls: 0),
              ),
              const SizedBox(height: 10),
              Text('TOTAL POINTS', style: px(8, _lav)),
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
              const SizedBox(height: 18),
              Text(
                'Every adventure starts at zero.',
                style: inter(12, _lav, w: FontWeight.w500, ls: 0),
              ),
              const SizedBox(height: 18),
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
                              widget.progress.points == 0
                                  ? 'Your first points are ahead'
                                  : 'You have ${widget.progress.points} points',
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
                              style: inter(11, _lav, w: FontWeight.w500, ls: 0),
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

  Widget _notifications() => _card(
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

  Widget _wardrobe() => Row(
    children: [
      SizedBox(
        width: 260,
        child: _card(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _character(width: 170, height: 190),
              const SizedBox(height: 10),
              Text(
                widget.player.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: px(8, Colors.white),
              ),
              const SizedBox(height: 14),
              Text('Current outfit', style: inter(11, _lav)),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your wardrobe',
                    style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
                  ),
                  Text('1 OUTFIT', style: px(8, _lav)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Choose your look for the adventure.',
                style: inter(11, _lav, w: FontWeight.w500, ls: 0),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF352052),
                          border: Border.all(color: _gold),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _character(width: 64, height: 76),
                            const SizedBox(height: 6),
                            Text('Default', style: inter(11, Colors.white)),
                            const SizedBox(height: 6),
                            Text('✓  Equipped', style: inter(10, _gold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        color: const Color(0xFF2F1B50),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              color: _lav,
                              size: 30,
                            ),
                            const SizedBox(height: 10),
                            Text('Locked', style: inter(11, _lav)),
                            const SizedBox(height: 8),
                            Text('More looks ahead', style: inter(10, _lav)),
                          ],
                        ),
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
  );

  Widget _missionRow(int mission) {
    final available = mission == 1;
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: available ? const Color(0xFF352052) : _panel,
        border: Border.all(color: available ? _lineHi : _line),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(
            available ? Icons.play_arrow : Icons.lock_outline,
            color: available ? _gold : _lav,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text('Mission $mission', style: inter(11, _lav))),
          Text(
            available ? 'READY' : 'LOCKED',
            style: px(6, available ? _gold : _lav),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _adventure() {
    final missionProgress = (widget.progress.experience % 100) / 100;
    return Row(
      children: [
        SizedBox(
          width: 312,
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LEVEL ${widget.progress.level}', style: px(8, _gold)),
                const SizedBox(height: 18),
                Text(
                  'Your adventure',
                  style: inter(18, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 16),
                _missionRow(1),
                _missionRow(2),
                _missionRow(3),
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
                Text('READY TO BEGIN', style: px(7, _lav)),
                const SizedBox(height: 18),
                Text(
                  'Level ${widget.progress.level} · Mission 1',
                  style: inter(20, Colors.white, w: FontWeight.w700, ls: 0),
                ),
                const SizedBox(height: 18),
                Text(
                  'Take your first step into the world of Codenect.',
                  style: inter(12, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 16),
                Container(
                  color: const Color(0xFF2F1B50),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Mission progress', style: inter(10, _lav)),
                      Text(
                        '${(missionProgress * 100).round()}% complete',
                        style: inter(10, _lav),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: _button(
                    label: 'Enter mission',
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

  Widget _settingToggle({
    required String title,
    required IconData icon,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) => Container(
    height: 54,
    color: const Color(0xFF2F1B50),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(
      children: [
        Icon(icon, color: _lav, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: inter(11, Colors.white))),
        Switch(
          value: enabled,
          activeThumbColor: Colors.white,
          activeTrackColor: _lineHi,
          onChanged: onChanged,
        ),
      ],
    ),
  );

  Future<void> _chooseSetting({
    required String title,
    required List<String> options,
    required String value,
    required ValueChanged<String> onSelected,
  }) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: _panel,
        title: Text(title, style: inter(16, Colors.white)),
        children: [
          for (final option in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(option),
              child: Text(
                option,
                style: inter(13, option == value ? _gold : _lav),
              ),
            ),
        ],
      ),
    );
    if (selected != null && mounted) onSelected(selected);
  }

  Widget _settings() => Row(
    children: [
      SizedBox(
        width: 390,
        child: _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sound & music',
                style: inter(17, Colors.white, w: FontWeight.w700, ls: 0),
              ),
              const SizedBox(height: 16),
              _settingToggle(
                title: 'Music',
                icon: Icons.music_note,
                enabled: _musicEnabled,
                onChanged: (value) => setState(() => _musicEnabled = value),
              ),
              const SizedBox(height: 10),
              _settingToggle(
                title: 'Sound effects',
                icon: Icons.volume_up_outlined,
                enabled: _effectsEnabled,
                onChanged: (value) => setState(() => _effectsEnabled = value),
              ),
              const SizedBox(height: 16),
              Text('VOLUME', style: px(7, _lav)),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _volume,
                      activeColor: _lav,
                      inactiveColor: _line,
                      onChanged: (value) => setState(() => _volume = value),
                    ),
                  ),
                  Text('${(_volume * 100).round()}%', style: inter(10, _lav)),
                ],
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
                'Game preferences',
                style: inter(17, Colors.white, w: FontWeight.w700, ls: 0),
              ),
              const SizedBox(height: 16),
              _preferenceRow(
                'Language',
                _language,
                onTap: () => _chooseSetting(
                  title: 'Language',
                  options: const ['English', 'Filipino'],
                  value: _language,
                  onSelected: (value) => setState(() => _language = value),
                ),
              ),
              const SizedBox(height: 10),
              _preferenceRow(
                'Text size',
                _textSize,
                onTap: () => _chooseSetting(
                  title: 'Text size',
                  options: const ['Default', 'Large'],
                  value: _textSize,
                  onSelected: (value) => setState(() => _textSize = value),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: _button(
                  label: _saved ? 'Changes saved' : 'Save changes',
                  primary: true,
                  onPressed: () {
                    setState(() => _saved = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings saved.')),
                    );
                  },
                ),
              ),
              const Spacer(),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onSignOut();
                    },
                    child: Text('SIGN OUT', style: px(6, _lav)),
                  ),
                  if (widget.onLinkAccount != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onLinkAccount!();
                      },
                      child: Text('SIGN IN & SYNC', style: px(6, _lav)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _preferenceRow(
    String title,
    String value, {
    required VoidCallback onTap,
  }) => Material(
    color: const Color(0xFF2F1B50),
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(child: Text(title, style: inter(11, Colors.white))),
              Text(value, style: inter(10, _lav)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: _lav, size: 18),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _content() {
    final child = switch (widget.section) {
      LobbySection.adventure => _adventure(),
      LobbySection.notifications => _notifications(),
      LobbySection.points => _points(),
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
