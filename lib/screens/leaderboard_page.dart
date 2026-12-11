import 'package:flutter/material.dart';

import '../create_player_screen.dart' show inter, px;
import '../data/story_progress.dart';
import '../models/student_models.dart';
import '../services/account_service.dart' show friendlyError;
import '../services/progress_cloud_service.dart';
import '../ui/animated_codenect_background.dart';

const _ink = Color(0xFF0D0620);
const _gold = Color(0xFFFFC933);
const _lav = Color(0xFFC6ADFF);
const _line = Color(0xFF4A3278);
const _lineHi = Color(0xFF8F6BFF);
const _panel = Color(0xFF24145C);
const _row = Color(0xFF2F1B50);
const _silver = Color(0xFFD9DCE8);
const _bronze = Color(0xFFE0A06A);

/// The leaderboard (Ranks): every player ranked by points, shown by
/// character name only. Filter by section.
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({
    super.key,
    required this.userId,
    required this.signedIn,
    this.cloud,
  });

  final String userId;
  final bool signedIn;
  final ProgressCloud? cloud;

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<LeaderboardEntry>? _entries;
  Object? _error;
  String? _section;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!widget.signedIn) return;
    try {
      final entries = await (widget.cloud ?? FirestoreProgressCloud())
          .leaderboard();
      if (mounted) setState(() => _entries = entries);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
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
              Positioned(
                left: 24,
                top: 16,
                child: Material(
                  color: _panel,
                  child: InkWell(
                    key: const ValueKey('ranks-back'),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        border: Border.all(color: _lineHi, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: _lav,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 80,
                top: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ranks', style: inter(17, Colors.white, ls: 0)),
                    Text(
                      'All Codenect players',
                      style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: 72,
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _panel.withValues(alpha: .94),
                    border: Border.all(color: _line, width: 1.5),
                  ),
                  child: _body(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _message(IconData icon, String title, String text) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _lav, size: 42),
        const SizedBox(height: 10),
        Text(title, style: inter(16, Colors.white, ls: 0)),
        const SizedBox(height: 6),
        Text(
          text,
          textAlign: TextAlign.center,
          style: inter(11.5, _lav, w: FontWeight.w500, ls: 0),
        ),
      ],
    ),
  );

  Widget _body() {
    if (!widget.signedIn) {
      return _message(
        Icons.wifi_off,
        'Ranks need your account',
        'Sign in while online to see the ranks.',
      );
    }
    if (_error != null) {
      return _message(
        Icons.error_outline,
        'Could not load the ranks',
        friendlyError(_error!, action: 'load the ranks'),
      );
    }
    final entries = _entries;
    if (entries == null) {
      return const Center(child: CircularProgressIndicator(color: _gold));
    }
    if (entries.isEmpty) {
      return _message(
        Icons.emoji_events_outlined,
        'No ranks yet',
        'Finish a task and the ranks will appear here.',
      );
    }
    final sections =
        entries
            .map((e) => e.section)
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final shown = LeaderboardEntry.ranked(
      entries.where((e) => _section == null || e.section == _section),
    );
    final myRank = LeaderboardEntry.rankOf(widget.userId, entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('RANKS', style: px(7, _gold)),
            const Spacer(),
            if (myRank != null)
              Text(
                'You are #$myRank of ${entries.length}',
                style: inter(11.5, Colors.white, ls: 0),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _chip('All sections', _section == null, () {
                setState(() => _section = null);
              }),
              for (final section in sections)
                _chip(
                  section,
                  _section == section,
                  () => setState(() => _section = section),
                  key: ValueKey('ranks-section-$section'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final e = shown[index];
              final rank = index + 1;
              final me = e.userId == widget.userId;
              final medal = switch (rank) {
                1 => _gold,
                2 => _silver,
                3 => _bronze,
                _ => _lav,
              };
              return Container(
                key: ValueKey('rank-${e.userId}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: me ? const Color(0xFF352052) : _row,
                  border: Border.all(color: me ? _gold : _row),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text('#$rank', style: px(8, medal)),
                    ),
                    if (rank <= 3)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(Icons.emoji_events, color: medal, size: 16),
                      ),
                    Expanded(
                      child: Text(
                        me ? '${e.characterName} (you)' : e.characterName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inter(12, Colors.white, ls: 0),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: Text(
                        'Level ${e.level} · ${storyLevel(e.level).place}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        '${e.points} pts',
                        textAlign: TextAlign.right,
                        style: inter(11.5, _gold, ls: 0),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, {Key? key}) =>
      Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          key: key,
          label: Text(
            label,
            style: inter(10.5, selected ? _ink : Colors.white, ls: 0),
          ),
          selected: selected,
          selectedColor: _gold,
          backgroundColor: _row,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          side: const BorderSide(color: _line),
          shape: const RoundedRectangleBorder(),
          onSelected: (_) => onTap(),
        ),
      );
}
