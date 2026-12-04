import 'package:flutter/material.dart';

import '../models/task_guide_entry.dart';

class TaskGuidePanel extends StatelessWidget {
  const TaskGuidePanel({
    super.key,
    required this.entries,
    required this.onClose,
    required this.controlsHint,
  });

  final List<TaskGuideEntry> entries;
  final VoidCallback onClose;
  final String controlsHint;

  static const _background = Color(0xFF160B2D);
  static const _panel = Color(0xFF21133D);
  static const _line = Color(0xFF594080);
  static const _accent = Color(0xFFFFC933);
  static const _text = Color(0xFFF2EEFF);
  static const _muted = Color(0xFFB2A6CB);
  static const _green = Color(0xFF62E39B);

  @override
  Widget build(BuildContext context) {
    final completed = entries
        .where((entry) => entry.status == TaskGuideStatus.complete)
        .length;
    final activeCount = entries
        .where((entry) => entry.status == TaskGuideStatus.active)
        .length;
    final inProgress = entries.where(
      (entry) => entry.status != TaskGuideStatus.complete,
    );
    final completedEntries = entries.where(
      (entry) => entry.status == TaskGuideStatus.complete,
    );
    final progress = entries.isEmpty ? 0.0 : completed / entries.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxHeight < 280 || constraints.maxWidth < 280;
        return Material(
          color: _background,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: _line, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.all(compact ? 8 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'QUEST JOURNAL',
                        style: TextStyle(
                          color: _accent,
                          fontSize: compact ? 8 : 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: compact ? .8 : 1.1,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hide task guide',
                      onPressed: onClose,
                      visualDensity: VisualDensity.compact,
                      constraints: BoxConstraints.tightFor(
                        width: compact ? 28 : 34,
                        height: compact ? 28 : 34,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.close,
                        size: compact ? 16 : 18,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Your tasks',
                  style: TextStyle(
                    color: _text,
                    fontSize: compact ? 17 : 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: compact ? 6 : 12),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      const Divider(height: 1, color: _line),
                      SizedBox(height: compact ? 6 : 12),
                      if (compact)
                        ..._entrySection(
                          'IN PROGRESS',
                          '$activeCount active',
                          inProgress,
                          compact: true,
                        ),
                      if (completed > 0)
                        ..._entrySection(
                          'COMPLETED',
                          '$completed',
                          completedEntries,
                          compact: compact,
                        ),
                      if (!compact)
                        ..._entrySection(
                          'IN PROGRESS',
                          '$activeCount active',
                          inProgress,
                          compact: false,
                        ),
                      if (entries.isNotEmpty) ...[
                        SizedBox(height: compact ? 2 : 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: compact ? 4 : 5,
                            backgroundColor: _line,
                            color: _accent,
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 8),
                      ],
                      Text(
                        controlsHint,
                        style: TextStyle(
                          color: _muted,
                          fontSize: compact ? 9 : 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _entrySection(
    String title,
    String count,
    Iterable<TaskGuideEntry> sectionEntries, {
    required bool compact,
  }) => [
    _sectionTitle(title, count, compact: compact),
    SizedBox(height: compact ? 5 : 7),
    for (final entry in sectionEntries)
      Padding(
        padding: EdgeInsets.only(bottom: compact ? 6 : 8),
        child: _taskCard(entry, compact: compact),
      ),
    SizedBox(height: compact ? 4 : 8),
  ];

  Widget _sectionTitle(String title, String count, {required bool compact}) =>
      Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: _muted,
                fontSize: compact ? 8 : 9,
                fontWeight: FontWeight.w800,
                letterSpacing: compact ? .6 : .8,
              ),
            ),
          ),
          Text(
            count,
            style: TextStyle(color: _muted, fontSize: compact ? 8 : 9),
          ),
        ],
      );

  Widget _taskCard(TaskGuideEntry entry, {required bool compact}) {
    final isComplete = entry.status == TaskGuideStatus.complete;
    final isLocked = entry.status == TaskGuideStatus.locked;
    final color = isComplete
        ? _green
        : isLocked
        ? _muted
        : _accent;
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 10),
      decoration: BoxDecoration(
        color: _panel,
        border: Border.all(
          color: isComplete ? _line : color.withValues(alpha: .75),
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isComplete
                ? Icons.check_circle
                : isLocked
                ? Icons.lock_outline
                : Icons.radio_button_checked,
            size: compact ? 14 : 16,
            color: color,
          ),
          SizedBox(width: compact ? 6 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    color: isLocked ? _muted : _text,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: compact ? 3 : 4),
                Text(
                  entry.description,
                  style: TextStyle(
                    color: _muted,
                    fontSize: compact ? 9 : 10,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
