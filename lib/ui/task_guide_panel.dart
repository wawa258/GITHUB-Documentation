import 'package:flutter/material.dart';

import '../models/task_guide_entry.dart';
import 'hud_widgets.dart';

/// Quest journal that docks beside the TASKS button.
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

  @override
  Widget build(BuildContext context) {
    final completedEntries = entries
        .where((entry) => entry.status == TaskGuideStatus.complete)
        .toList();
    final activeEntries = entries
        .where((entry) => entry.status == TaskGuideStatus.active)
        .toList();
    final current = activeEntries.isEmpty ? null : activeEntries.first;
    final remaining = entries
        .where(
          (entry) =>
              entry.status != TaskGuideStatus.complete &&
              !identical(entry, current),
        )
        .toList();
    final progress = entries.isEmpty
        ? 0.0
        : completedEntries.length / entries.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxHeight < 280 || constraints.maxWidth < 220;
        final pad = compact ? 10.0 : 14.0;
        return Material(
          color: HudColors.journal,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: const BorderSide(color: HudColors.journalBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(compact),
                SizedBox(height: compact ? 7 : 12),
                const Divider(height: 1, color: HudColors.journalLine),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(
                      top: compact ? 8 : 14,
                      bottom: pad,
                    ),
                    children: [
                      if (current != null) ...[
                        _currentCard(current, compact),
                        SizedBox(height: compact ? 10 : 16),
                      ] else if (entries.isNotEmpty && remaining.isEmpty) ...[
                        _allDoneCard(compact),
                        SizedBox(height: compact ? 10 : 16),
                      ],
                      _sectionTitle(
                        'IN PROGRESS',
                        '${activeEntries.length} active',
                      ),
                      SizedBox(height: compact ? 6 : 9),
                      _progressCard(
                        progress: progress,
                        completed: completedEntries.length,
                        total: entries.length,
                        remaining: remaining,
                        compact: compact,
                      ),
                      if (completedEntries.isNotEmpty) ...[
                        SizedBox(height: compact ? 10 : 16),
                        _sectionTitle(
                          'COMPLETED',
                          '${completedEntries.length}',
                        ),
                        SizedBox(height: compact ? 4 : 6),
                        for (final entry in completedEntries)
                          _entryRow(entry, compact),
                      ],
                      SizedBox(height: compact ? 8 : 12),
                      Text(
                        controlsHint,
                        style: hudBody(
                          compact ? 8.5 : 9.5,
                          HudColors.journalMuted,
                          weight: FontWeight.w400,
                          height: 1.4,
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

  Widget _header(bool compact) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'QUEST JOURNAL',
              style: hudBody(
                compact ? 6.5 : 7.5,
                HudColors.journalAccent,
                weight: FontWeight.w700,
                height: 1.2,
              ).copyWith(letterSpacing: 0.4),
            ),
            SizedBox(height: compact ? 2 : 4),
            Text(
              'Your tasks',
              style: hudBody(
                compact ? 13 : 17,
                HudColors.journalText,
                weight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
      Tooltip(
        message: 'Hide task guide',
        child: Material(
          color: HudColors.journalRaised,
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            borderRadius: BorderRadius.circular(5),
            onTap: onClose,
            child: SizedBox.square(
              dimension: compact ? 24 : 26,
              child: const Icon(
                Icons.close,
                size: 14,
                color: HudColors.journalMuted,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _currentCard(TaskGuideEntry entry, bool compact) => Container(
    padding: EdgeInsets.all(compact ? 8 : 11),
    decoration: BoxDecoration(
      color: HudColors.journalRaised,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: HudColors.journalHighlightBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: compact ? 16 : 20,
              height: compact ? 15 : 18,
              decoration: BoxDecoration(
                color: HudColors.yellowIcon,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                Icons.flag_rounded,
                size: compact ? 10 : 12,
                color: HudColors.journalInk,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Current task',
              style: hudBody(
                compact ? 10 : 11.5,
                HudColors.yellowIcon,
                weight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 5 : 9),
        Text(
          entry.title,
          style: hudBody(
            compact ? 11 : 12.5,
            HudColors.journalText,
            weight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        SizedBox(height: compact ? 2 : 4),
        Text(
          entry.description,
          style: hudBody(
            compact ? 9 : 10,
            HudColors.journalMuted,
            weight: FontWeight.w400,
            height: 1.35,
          ),
        ),
      ],
    ),
  );

  Widget _allDoneCard(bool compact) => Container(
    padding: EdgeInsets.all(compact ? 8 : 11),
    decoration: BoxDecoration(
      color: HudColors.journalRaised,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: HudColors.journalHighlightBorder),
    ),
    child: Row(
      children: [
        Container(
          width: compact ? 16 : 20,
          height: compact ? 15 : 18,
          decoration: BoxDecoration(
            color: HudColors.yellowIcon,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            Icons.check_rounded,
            size: compact ? 11 : 13,
            color: HudColors.journalInk,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Task complete',
          style: hudBody(
            compact ? 10 : 11.5,
            HudColors.yellowIcon,
            weight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String title, String count) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: hudBody(
            7.5,
            HudColors.journalMuted,
            weight: FontWeight.w700,
            height: 1.2,
          ).copyWith(letterSpacing: 0.3),
        ),
      ),
      Text(
        count,
        style: hudBody(
          7.5,
          HudColors.journalAccent,
          weight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    ],
  );

  Widget _progressCard({
    required double progress,
    required int completed,
    required int total,
    required List<TaskGuideEntry> remaining,
    required bool compact,
  }) => Container(
    padding: EdgeInsets.all(compact ? 8 : 11),
    decoration: BoxDecoration(
      color: HudColors.journalCard,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: HudColors.journalLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Quest progress',
                style: hudBody(
                  compact ? 8.5 : 9,
                  HudColors.journalMuted,
                  weight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: HudColors.journalChip,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$completed / $total',
                style: hudBody(
                  8,
                  HudColors.journalAccent,
                  weight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 6 : 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: HudColors.journalTrack,
            color: HudColors.journalAccent,
          ),
        ),
        if (remaining.isNotEmpty) SizedBox(height: compact ? 4 : 6),
        for (final entry in remaining) _entryRow(entry, compact),
      ],
    ),
  );

  Widget _entryRow(TaskGuideEntry entry, bool compact) {
    final (icon, color, textColor) = switch (entry.status) {
      TaskGuideStatus.complete => (
        Icons.check_rounded,
        HudColors.journalGreen,
        HudColors.journalMuted,
      ),
      TaskGuideStatus.active => (
        Icons.change_history_rounded,
        HudColors.yellowIcon,
        HudColors.journalText,
      ),
      TaskGuideStatus.locked => (
        Icons.lock_outline,
        HudColors.journalMuted.withValues(alpha: 0.6),
        HudColors.journalMuted.withValues(alpha: 0.75),
      ),
    };
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 3 : 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: entry.status == TaskGuideStatus.active
                ? Transform.rotate(
                    angle: 0.785398,
                    child: Container(
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: color, width: 1.6),
                      ),
                    ),
                  )
                : Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: hudBody(
                    compact ? 9.5 : 10.5,
                    textColor,
                    weight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                if (entry.status != TaskGuideStatus.complete) ...[
                  const SizedBox(height: 2),
                  Text(
                    entry.description,
                    style: hudBody(
                      compact ? 8 : 8.5,
                      HudColors.journalMuted.withValues(alpha: 0.8),
                      weight: FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
