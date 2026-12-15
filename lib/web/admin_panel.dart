import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/map_object_ids.dart' show MapNames;
import '../data/story_progress.dart';
import '../models/player_journey.dart' show formatPlayTime;
import '../models/student_models.dart';
import '../services/account_service.dart'
    show ActivityType, friendlyError, validateProfile;
import '../services/admin_repository.dart';
import '../services/player_stats_service.dart' show PlayerStats;
import 'file_io.dart' as file_io;
import 'password_dialog.dart';
import 'web_ui.dart';

enum AdminTab { overview, students, activity, reports, backup }

/// Saves a text file for the user (the browser download in the website).
typedef DownloadFile = Future<void> Function(String fileName, String text);

/// Asks the user for a text file; null when they cancel.
typedef PickFile = Future<String?> Function();

/// The Codenect admin website: every student's whole progress, editing and
/// removing students, the activity log, problem reports and backups.
class AdminPanel extends StatefulWidget {
  const AdminPanel({
    super.key,
    required this.adminEmail,
    required this.repository,
    required this.onSignOut,
    required this.confirmPassword,
    this.downloadFile = file_io.downloadTextFile,
    this.pickFile = _pickJson,
  });

  final String adminEmail;
  final AdminRepository repository;
  final VoidCallback onSignOut;

  /// Checks the administrator's password again; throws when it is wrong.
  final ConfirmPassword confirmPassword;
  final DownloadFile downloadFile;
  final PickFile pickFile;

  static Future<String?> _pickJson() => file_io.pickTextFile();

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  AdminTab _tab = AdminTab.overview;
  final _search = TextEditingController();
  String _section = '';
  String _reportFilter = 'open';
  String _activityFilter = 'all';

  List<StudentSummary>? _students;
  List<ActivityEntry>? _activity;
  List<ProblemReport>? _reports;
  List<AdminLogEntry> _adminLog = const [];
  Object? _error;
  bool _loading = false;

  /// The student whose page is open, if any.
  StudentSummary? _open;
  List<ActivityEntry>? _openActivity;

  String? _lastBackup;
  bool _busyBackup = false;

  /// When the last backup was downloaded; [_backupChecked] is false until
  /// that has been looked up.
  DateTime? _lastBackupAt;
  bool _backupChecked = false;

  AdminRepository get _repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final results = await Future.wait([
        _repo.students(),
        _repo.recentActivity(),
        _repo.reports(),
      ]);
      if (!mounted) return;
      _checkBackup();
      _loadAdminLog();
      setState(() {
        _students = results[0] as List<StudentSummary>;
        _activity = results[1] as List<ActivityEntry>;
        _reports = results[2] as List<ProblemReport>;
        final open = _open;
        if (open != null) {
          _open = _students!.where((s) => s.userId == open.userId).firstOrNull;
        }
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkBackup() async {
    try {
      final last = await _repo.lastBackupAt();
      if (mounted) {
        setState(() {
          _lastBackupAt = last;
          _backupChecked = true;
        });
      }
    } on Object {
      // The reminder is a help, not a blocker: leave it hidden on errors.
    }
  }

  Future<void> _loadAdminLog() async {
    try {
      final log = await _repo.adminLog();
      if (mounted) setState(() => _adminLog = log);
    } on Object catch (error) {
      // The rest of the panel works without it.
      debugPrint('Could not load the admin log: $error');
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _do(Future<void> Function() action, String done) async {
    try {
      await action();
      await _load();
      if (mounted) _snack(done);
    } on Object catch (error) {
      if (mounted) _snack(friendlyError(error, action: 'save that'));
    }
  }

  Future<void> _openStudent(StudentSummary student) async {
    setState(() {
      _open = student;
      _openActivity = null;
      _tab = AdminTab.students;
    });
    try {
      final activity = await _repo.activityOf(student.userId);
      if (mounted && _open?.userId == student.userId) {
        setState(() => _openActivity = activity);
      }
    } on Object {
      if (mounted) setState(() => _openActivity = const []);
    }
  }

  String _nameOf(String uid) {
    final s = _students?.where((s) => s.userId == uid).firstOrNull;
    if (s == null) {
      return 'Player ${uid.length > 6 ? uid.substring(0, 6) : uid}';
    }
    return s.characterName.isEmpty ? s.displayName : s.characterName;
  }

  bool _matches(List<String> fields) {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(q));
  }

  // -------------------------------------------------------------- Dialogs

  Future<void> _editStudent(StudentSummary s) async {
    final name = TextEditingController(text: s.characterName);
    final fullName = TextEditingController(text: s.fullName);
    final section = TextEditingController(text: s.section);
    String? problem;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          backgroundColor: WebColors.panel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: WebColors.lineHi),
          ),
          title: Text(
            'Edit student',
            style: webText(20, weight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('edit-character-name'),
                  controller: name,
                  style: webText(15),
                  decoration: webInput(
                    'Character name',
                    icon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('edit-full-name'),
                  controller: fullName,
                  style: webText(15),
                  decoration: webInput('Full name', icon: Icons.badge_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('edit-section'),
                  controller: section,
                  style: webText(15),
                  decoration: webInput(
                    'Section (optional)',
                    icon: Icons.groups_outlined,
                  ),
                ),
                if (problem != null) ...[
                  const SizedBox(height: 12),
                  Text(problem!, style: webText(14, color: WebColors.red)),
                ],
              ],
            ),
          ),
          actions: [
            WebButton(
              label: 'Cancel',
              style: WebButtonStyle.quiet,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            WebButton(
              key: const ValueKey('edit-save'),
              label: 'Save changes',
              style: WebButtonStyle.primary,
              onPressed: () {
                final error = validateProfile(
                  name: name.text,
                  fullName: fullName.text,
                  section: section.text,
                );
                if (error != null) {
                  setDialog(() => problem = error);
                  return;
                }
                Navigator.of(context).pop(true);
              },
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      await _do(
        () => _repo.updateStudent(
          s.userId,
          characterName: name.text.trim(),
          fullName: fullName.text.trim(),
          section: section.text.trim(),
        ),
        'Student details saved.',
      );
    }
  }

  Future<void> _removeStudent(StudentSummary s) async {
    final ok = await showPasswordDialog(
      context,
      title:
          'Remove ${s.characterName.isEmpty ? 'this student' : s.characterName}?',
      text:
          'This deletes the student\'s progress, save, activity history and '
          'rank, and blocks the account from signing in to the game. '
          'Download a backup first if you may need the data later.',
      confirmKey: const ValueKey('remove-student-confirm'),
      confirmLabel: 'Remove student',
      confirmIcon: Icons.delete_outline,
      danger: true,
      confirmPassword: widget.confirmPassword,
    );
    if (!ok || !mounted) return;
    setState(() => _open = null);
    await _do(
      () => _repo.removeStudent(s.userId, name: s.displayName),
      'Student removed.',
    );
  }

  // -------------------------------------------------------------- Backup

  Future<void> _downloadBackup() async {
    setState(() => _busyBackup = true);
    try {
      final backup = await _repo.exportBackup();
      final counts = countBackup(backup);
      final now = DateTime.now();
      final stamp =
          '${webDate(now)}-${now.hour.toString().padLeft(2, '0')}'
          '${now.minute.toString().padLeft(2, '0')}';
      await widget.downloadFile(
        'codenect-backup-$stamp.json',
        const JsonEncoder.withIndent(' ').convert(backup),
      );
      if (!mounted) return;
      setState(() {
        _lastBackup = 'Saved $counts on ${webDate(now)}.';
        _lastBackupAt = now;
        _backupChecked = true;
      });
      _snack('Backup downloaded: $counts.');
      try {
        await _repo.recordBackup(counts);
        await _loadAdminLog();
      } on Object {
        // The file is saved; only the reminder date could not be stored.
      }
    } on Object catch (error) {
      if (mounted) _snack(friendlyError(error, action: 'make the backup'));
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _restoreBackup() async {
    Map<String, Object?> backup;
    BackupCounts counts;
    try {
      final text = await widget.pickFile();
      if (text == null) return;
      backup = Map<String, Object?>.from(jsonDecode(text) as Map);
      counts = countBackup(backup);
    } on Object {
      if (mounted) _snack('That file is not a Codenect backup.');
      return;
    }
    if (!mounted) return;
    final ok = await showPasswordDialog(
      context,
      title: 'Restore this backup?',
      text:
          'Made ${backup['createdAt'] ?? 'at an unknown time'}.\n'
          'It holds $counts. Their data will be written back; newer '
          'changes to the same records are replaced.',
      confirmKey: const ValueKey('restore-confirm'),
      confirmLabel: 'Restore',
      confirmIcon: Icons.settings_backup_restore,
      confirmPassword: widget.confirmPassword,
    );
    if (!ok || !mounted) return;
    setState(() => _busyBackup = true);
    try {
      final restored = await _repo.restoreBackup(backup);
      await _load();
      if (mounted) _snack('Restored $restored.');
    } on Object catch (error) {
      if (mounted) _snack(friendlyError(error, action: 'restore the backup'));
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  // -------------------------------------------------------------- Layout

  static const _titles = {
    AdminTab.overview: ('Overview', 'How all Codenect players are doing.'),
    AdminTab.students: (
      'Students',
      'Every player and their whole progress. Click a student to open.',
    ),
    AdminTab.activity: (
      'Activity',
      'Sign-ins, score and level changes and account changes of all players.',
    ),
    AdminTab.reports: (
      'Problem reports',
      'Sent by players from Profile → Report a problem in the game.',
    ),
    AdminTab.backup: (
      'Backup & restore',
      'Keep a copy of all player data and put it back if it is lost.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final open = _open;
    var (title, subtitle) = _titles[_tab]!;
    if (_tab == AdminTab.students && open != null) {
      title = open.characterName.isEmpty ? 'Student' : open.characterName;
      subtitle = open.fullName.isEmpty ? 'Student progress' : open.fullName;
    }
    final searchable =
        (_tab == AdminTab.students && open == null) ||
        _tab == AdminTab.activity ||
        _tab == AdminTab.reports;
    return WebShell(
      areaLabel: 'ADMIN PANEL',
      userLabel: widget.adminEmail,
      onSignOut: widget.onSignOut,
      signOutKey: const ValueKey('admin-logout'),
      selected: _tab.name,
      onSelect: (id) => setState(() {
        _tab = AdminTab.values.byName(id);
        _open = null;
        _search.clear();
      }),
      items: [
        const WebNavItem(
          id: 'overview',
          icon: Icons.dashboard_outlined,
          label: 'Overview',
        ),
        WebNavItem(
          id: 'students',
          icon: Icons.groups_outlined,
          label: 'Students',
          count: _students?.length,
        ),
        const WebNavItem(
          id: 'activity',
          icon: Icons.history,
          label: 'Activity',
        ),
        WebNavItem(
          id: 'reports',
          icon: Icons.report_gmailerrorred_outlined,
          label: 'Reports',
          count: _reports?.where((r) => !r.isDone).length,
        ),
        const WebNavItem(
          id: 'backup',
          icon: Icons.backup_outlined,
          label: 'Backup',
        ),
      ],
      title: title,
      subtitle: subtitle,
      actions: [
        if (searchable)
          SizedBox(
            width: 280,
            child: TextField(
              key: const ValueKey('admin-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              style: webText(14),
              decoration: webInput('Search', icon: Icons.search).copyWith(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
        WebButton(
          label: _loading ? 'Loading' : 'Refresh',
          icon: Icons.refresh,
          onPressed: _loading ? null : _load,
        ),
      ],
      child: _content(),
    );
  }

  Widget _content() {
    if (_error != null) {
      return Center(
        child: WebPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: WebColors.red, size: 40),
              const SizedBox(height: 12),
              Text(
                friendlyError(_error!, action: 'load the admin data'),
                textAlign: TextAlign.center,
                style: webText(15, color: WebColors.lav),
              ),
              const SizedBox(height: 16),
              WebButton(
                label: 'Try again',
                style: WebButtonStyle.primary,
                onPressed: _load,
              ),
            ],
          ),
        ),
      );
    }
    if (_students == null) {
      return const Center(
        child: CircularProgressIndicator(color: WebColors.gold),
      );
    }
    final open = _open;
    return switch (_tab) {
      AdminTab.overview => _overview(),
      AdminTab.students when open != null => _studentPage(open),
      AdminTab.students => _studentList(),
      AdminTab.activity => _activityPage(),
      AdminTab.reports => _reportsPage(),
      AdminTab.backup => _backupPage(),
    };
  }

  // -------------------------------------------------------------- Overview

  Widget _overview() {
    final students = _students!;
    final openReports = _reports!.where((r) => !r.isDone).length;
    final avgLevel = students.isEmpty
        ? 0.0
        : students.fold<int>(0, (s, x) => s + x.level) / students.length;
    final tasksDone = students.fold<int>(0, (s, x) => s + x.tasksDone);
    final top = [...students]
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
    final perLevel = <int, int>{};
    for (final s in students) {
      perLevel[s.level] = (perLevel[s.level] ?? 0) + 1;
    }
    final most = perLevel.values.fold<int>(1, (a, b) => a > b ? a : b);

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 1100;
        final cardWidth = wide
            ? (box.maxWidth - 4 * 18) / 5
            : (box.maxWidth >= 560 ? (box.maxWidth - 18) / 2 : box.maxWidth);
        final levels = WebPanel(
          title: 'Students per level',
          subtitle: 'Where everyone is in the story',
          child: Column(
            children: [
              for (final story in storyLevels)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 190,
                        child: Text(
                          '${story.number}. ${story.place}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: webText(13.5, color: WebColors.lav),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (perLevel[story.number] ?? 0) / most,
                            minHeight: 12,
                            color: WebColors.gold,
                            backgroundColor: WebColors.ink,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${perLevel[story.number] ?? 0}',
                          textAlign: TextAlign.right,
                          style: webText(14, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
        final topPanel = WebPanel(
          title: 'Top players',
          subtitle: 'Most points',
          trailing: [
            WebButton(
              label: 'All students',
              compact: true,
              style: WebButtonStyle.quiet,
              onPressed: () => setState(() => _tab = AdminTab.students),
            ),
          ],
          child: WebTable(
            emptyText: 'No players yet.',
            columns: const [
              WebColumn('Student', flex: 3),
              WebColumn('Level'),
              WebColumn('Points'),
            ],
            rows: [
              for (final s in top.take(6))
                WebTableRow(
                  key: ValueKey('top-${s.userId}'),
                  onTap: () => _openStudent(s),
                  cells: [
                    WebCell(s.characterName, detail: s.fullName, strong: true),
                    WebCell('${s.level}'),
                    WebCell('${s.totalScore}'),
                  ],
                ),
            ],
          ),
        );
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_backupChecked &&
                  backupOverdue(_lastBackupAt, DateTime.now())) ...[
                _backupReminder(),
                const SizedBox(height: 18),
              ],
              Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: WebStatCard(
                      icon: Icons.groups_outlined,
                      label: 'Students',
                      value: '${students.length}',
                      onTap: () => setState(() => _tab = AdminTab.students),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: WebStatCard(
                      icon: Icons.stairs_outlined,
                      label: 'Average level',
                      value: avgLevel.toStringAsFixed(1),
                      accent: WebColors.lav,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: WebStatCard(
                      icon: Icons.task_alt,
                      label: 'Tasks finished (all students)',
                      value: '$tasksDone',
                      accent: WebColors.green,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: WebStatCard(
                      key: const ValueKey('stat-finished'),
                      icon: Icons.flight_takeoff,
                      label: 'Finished the game',
                      value: '${students.where((s) => s.gameFinished).length}',
                      accent: WebColors.gold,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: WebStatCard(
                      icon: Icons.report_gmailerrorred_outlined,
                      label: 'Open reports',
                      value: '$openReports',
                      accent: WebColors.red,
                      onTap: () => setState(() => _tab = AdminTab.reports),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: levels),
                    const SizedBox(width: 18),
                    Expanded(child: topPanel),
                  ],
                )
              else ...[
                levels,
                const SizedBox(height: 18),
                topPanel,
              ],
            ],
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------- Students

  Widget _studentList() {
    final sections = {
      for (final s in _students!)
        if (s.section.isNotEmpty) s.section,
    }.toList()..sort();
    final students = _students!
        .where((s) => _section.isEmpty || s.section == _section)
        .where((s) => s.matches(_search.text))
        .toList();
    return WebPanel(
      expand: true,
      title: '${students.length} students',
      trailing: [
        if (sections.isNotEmpty)
          WebSegments(
            keyPrefix: 'section',
            options: [
              ('', 'All sections'),
              for (final s in sections.take(6)) (s, s),
            ],
            selected: _section,
            onSelect: (id) => setState(() => _section = id),
          ),
      ],
      child: WebTable(
        scrollable: true,
        emptyText: 'No students found.',
        columns: const [
          WebColumn('Student', flex: 3),
          WebColumn('Section'),
          WebColumn('Level', flex: 2),
          WebColumn('Points'),
          WebColumn('Tasks', flex: 2),
          WebColumn('Last synced'),
        ],
        rows: [
          for (final s in students)
            WebTableRow(
              key: ValueKey('student-${s.userId}'),
              onTap: () => _openStudent(s),
              cells: [
                WebCell(
                  s.characterName.isEmpty ? 'No character' : s.characterName,
                  detail: [
                    if (s.fullName.isNotEmpty) s.fullName,
                    if (s.email.isNotEmpty) s.email,
                  ].join(' · '),
                  strong: true,
                ),
                WebCell(s.section.isEmpty ? '—' : s.section),
                WebCell('Level ${s.level}', detail: s.currentPlace),
                WebCell('${s.totalScore}'),
                _progressCell(s.tasksDone, s.totalTasks),
                WebCell(webDate(s.updatedAt)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _progressCell(int done, int total) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$done / $total', style: webText(14, color: WebColors.lav)),
      const SizedBox(height: 5),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 6,
          color: WebColors.green,
          backgroundColor: WebColors.ink,
        ),
      ),
    ],
  );

  Widget _studentPage(StudentSummary s) {
    final exp = s.tasksDone * PlayerStats.expPerTask;
    Widget info(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: webText(13.5, color: WebColors.muted)),
          ),
          Expanded(child: SelectableText(value, style: webText(14.5))),
        ],
      ),
    );
    final profile = WebPanel(
      title: 'Profile',
      trailing: [
        WebButton(
          key: const ValueKey('student-edit'),
          label: 'Edit',
          icon: Icons.edit_outlined,
          compact: true,
          onPressed: () => _editStudent(s),
        ),
        WebButton(
          key: const ValueKey('student-remove'),
          label: 'Remove',
          icon: Icons.delete_outline,
          compact: true,
          style: WebButtonStyle.danger,
          onPressed: () => _removeStudent(s),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          info('Character', s.characterName.isEmpty ? '—' : s.characterName),
          info('Full name', s.fullName.isEmpty ? '—' : s.fullName),
          info('Section', s.section.isEmpty ? '—' : s.section),
          info('Email', s.email.isEmpty ? '—' : s.email),
          info('Last synced', webDate(s.updatedAt)),
          info('Account ID', s.userId),
        ],
      ),
    );
    final levels = WebPanel(
      title: 'Progress by level',
      child: Column(
        children: [for (final story in storyLevels) _levelRow(s, story)],
      ),
    );
    final journey = _journeyPanel(s);
    final tasks = WebPanel(
      title: 'Every task',
      subtitle: 'Score and number of tries for each task',
      child: WebTable(
        emptyText: 'This student has not synced any progress yet.',
        columns: const [
          WebColumn('Level · task', flex: 2),
          WebColumn('Place', flex: 2),
          WebColumn('Status'),
          WebColumn('Wrong'),
          WebColumn('Tries'),
        ],
        rows: [
          for (final t in s.tasks)
            WebTableRow(
              key: ValueKey('task-${t.level}-${t.task}'),
              cells: [
                WebCell('Level ${t.level} · Task ${t.task}', strong: true),
                WebCell(t.place),
                WebBadge(
                  t.done ? 'Done' : (t.attempts > 0 ? 'Trying' : 'Not started'),
                  color: t.done
                      ? WebColors.green
                      : (t.attempts > 0 ? WebColors.gold : WebColors.muted),
                ),
                WebCell('${t.wrongAnswers}'),
                WebCell('${t.attempts}'),
              ],
            ),
        ],
      ),
    );
    final activity = WebPanel(
      title: 'Activity history',
      child: _openActivity == null
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: WebColors.gold),
              ),
            )
          : _activityTable(_openActivity!.take(50).toList(), withName: false),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 1100;
        final statWidth = wide
            ? (box.maxWidth - 4 * 18) / 5
            : (box.maxWidth - 18) / 2;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: WebButton(
                  key: const ValueKey('student-back'),
                  label: 'All students',
                  icon: Icons.arrow_back,
                  style: WebButtonStyle.quiet,
                  onPressed: () => setState(() => _open = null),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [
                  for (final (icon, label, value) in [
                    (Icons.stairs_outlined, s.currentPlace, 'Level ${s.level}'),
                    (Icons.stars_outlined, 'Points', '${s.totalScore}'),
                    (Icons.bolt, 'EXP', '$exp'),
                    (
                      Icons.task_alt,
                      'Tasks done',
                      '${s.tasksDone} / ${s.totalTasks}',
                    ),
                    (Icons.replay, 'Tries in total', '${s.attempts}'),
                  ])
                    SizedBox(
                      width: statWidth,
                      child: WebStatCard(
                        icon: icon,
                        label: label,
                        value: value,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: profile),
                    const SizedBox(width: 18),
                    Expanded(flex: 3, child: levels),
                  ],
                )
              else ...[
                profile,
                const SizedBox(height: 18),
                levels,
              ],
              const SizedBox(height: 18),
              journey,
              const SizedBox(height: 18),
              tasks,
              const SizedBox(height: 18),
              activity,
            ],
          ),
        );
      },
    );
  }

  /// Everything else the game records: play time, sessions, the story so
  /// far, distance walked, final tests and the finished game.
  Widget _journeyPanel(StudentSummary s) {
    final j = s.journey;
    final story = s.story;
    String yes(bool value) => value ? 'Yes' : 'Not yet';
    final items = <(IconData, String, String)>[
      (Icons.timer_outlined, 'Play time', formatPlayTime(j.playSeconds)),
      (Icons.login, 'Times played', '${j.sessions}'),
      (Icons.event_available, 'First played', webDate(j.firstPlayedAt)),
      (Icons.history, 'Last played', webDate(j.lastPlayedAt)),
      (
        Icons.school_outlined,
        'Tutorial',
        story.tutorialCompleted
            ? (story.tutorialSkipped ? 'Skipped' : 'Done')
            : 'Not yet',
      ),
      (
        Icons.directions_bus_outlined,
        'Bus ride to town',
        yes(story.busRideSeen),
      ),
      (Icons.waving_hand_outlined, 'Met Mia', yes(story.metMia)),
      (
        Icons.fact_check_outlined,
        'Final tests passed',
        '${s.levelsDone.length} / ${storyLevels.length}',
      ),
      (
        Icons.place_outlined,
        'Last place',
        _mapLabel(j.lastMapName ?? story.lastMap),
      ),
      (Icons.directions_walk, 'Tiles walked', '${j.tilesWalked}'),
      (Icons.door_front_door_outlined, 'Doors entered', '${j.doorsEntered}'),
      (Icons.forum_outlined, 'People talked to', '${j.peopleTalkedTo}'),
      (Icons.computer, 'Computers used', '${j.puzzlesOpened}'),
      (
        Icons.flight_takeoff,
        'Finished the game',
        j.gameFinished ? webDate(j.gameFinishedAt) : 'Not yet',
      ),
      (Icons.movie_outlined, 'Watched the ending', yes(j.endingWatched)),
    ];
    return WebPanel(
      key: const ValueKey('student-journey'),
      title: 'Journey',
      subtitle: 'Recorded by the game and synced while the student plays',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (icon, label, value) in items)
            SizedBox(
              width: 210,
              child: Row(
                children: [
                  Icon(icon, size: 20, color: WebColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: webText(12.5, color: WebColors.muted),
                        ),
                        Text(
                          value,
                          key: ValueKey('journey-$label'),
                          style: webText(15, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _mapLabel(String? map) => switch (map) {
    null => '—',
    MapNames.town => 'Town',
    MapNames.airport => 'Airport grounds',
    MapNames.airportTerminal => 'Airport terminal',
    MapNames.busStation => 'Bus terminal',
    MapNames.library => 'Library',
    MapNames.hotel => 'Hotel',
    MapNames.clinic => 'Clinic',
    MapNames.waterStation => 'Water station',
    MapNames.store => 'Sari-sari store',
    MapNames.schoolInterior => 'Campus',
    MapNames.tutorialRoom => 'Bedroom (start)',
    MapNames.miaRoom || MapNames.legacyMiaRoom => "Mia's house",
    _ => map.replaceAll('_', ' '),
  };

  Widget _levelRow(StudentSummary s, StoryLevel story) {
    final tasks = s.tasks.where((t) => t.level == story.number).toList();
    final done = tasks.where((t) => t.done).length;
    final score = s.levelPoints(story.number);
    final (label, color) = !story.available
        ? ('Coming soon', WebColors.muted)
        : (tasks.isNotEmpty && done == tasks.length) || story.number < s.level
        ? ('Done', WebColors.green)
        : story.number == s.level
        ? ('Playing', WebColors.gold)
        : ('Locked', WebColors.muted);
    return Padding(
      key: ValueKey('level-${story.number}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              '${story.number}',
              style: webText(16, weight: FontWeight.w700, color: color),
            ),
          ),
          SizedBox(
            width: 170,
            child: Text(
              story.place,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: webText(14),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: tasks.isEmpty ? 0 : done / tasks.length,
                minHeight: 9,
                color: color == WebColors.muted ? WebColors.lineHi : color,
                backgroundColor: WebColors.ink,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              tasks.isEmpty ? '—' : '$done/${tasks.length}',
              textAlign: TextAlign.right,
              style: webText(13.5, color: WebColors.lav),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              '$score pts',
              textAlign: TextAlign.right,
              style: webText(13.5, color: WebColors.lav),
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(width: 108, child: WebBadge(label, color: color)),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- Activity

  static const _progressTypes = {
    ActivityType.tasksCompleted,
    ActivityType.scoreChanged,
    ActivityType.levelComplete,
    ActivityType.levelUnlocked,
    ActivityType.rankUp,
    ActivityType.progressSynced,
  };

  static const _signInTypes = {ActivityType.signIn, ActivityType.signOut};

  String _groupOf(String type) => _signInTypes.contains(type)
      ? 'signins'
      : (_progressTypes.contains(type) ? 'progress' : 'account');

  Widget _activityTable(List<ActivityEntry> entries, {bool withName = true}) =>
      WebTable(
        scrollable: withName,
        emptyText: 'No activity yet.',
        columns: [
          const WebColumn('When', flex: 2),
          if (withName) const WebColumn('Student', flex: 2),
          const WebColumn('What happened', flex: 4),
          const WebColumn('Kind'),
        ],
        rows: [
          for (final (i, a) in entries.indexed)
            WebTableRow(
              key: ValueKey('activity-$i'),
              onTap: withName
                  ? () {
                      final s = _students
                          ?.where((s) => s.userId == a.userId)
                          .firstOrNull;
                      if (s != null) _openStudent(s);
                    }
                  : null,
              cells: [
                WebCell(
                  webDate(a.createdAt),
                  detail: a.createdAt == null
                      ? null
                      : '${a.createdAt!.hour.toString().padLeft(2, '0')}:'
                            '${a.createdAt!.minute.toString().padLeft(2, '0')}'
                            '${a.platform.isEmpty ? '' : ' · ${a.platform}'}',
                ),
                if (withName) WebCell(_nameOf(a.userId), strong: true),
                WebCell(a.title, detail: a.detail, strong: true),
                switch (_groupOf(a.type)) {
                  'signins' => const WebBadge('Sign-in', color: WebColors.lav),
                  'progress' => const WebBadge(
                    'Progress',
                    color: WebColors.green,
                  ),
                  _ => const WebBadge('Account', color: WebColors.gold),
                },
              ],
            ),
        ],
      );

  Widget _adminLogTable(List<AdminLogEntry> entries) => WebTable(
    scrollable: true,
    emptyText: 'No admin actions yet.',
    columns: const [
      WebColumn('When', flex: 2),
      WebColumn('Admin', flex: 3),
      WebColumn('What they did', flex: 4),
    ],
    rows: [
      for (final (i, e) in entries.indexed)
        WebTableRow(
          key: ValueKey('admin-log-$i'),
          cells: [
            WebCell(
              webDate(e.at),
              detail: e.at == null
                  ? null
                  : '${e.at!.hour.toString().padLeft(2, '0')}:'
                        '${e.at!.minute.toString().padLeft(2, '0')}',
            ),
            WebCell(e.admin),
            WebCell(
              AdminAction.label(e.action),
              detail: e.detail,
              strong: true,
            ),
          ],
        ),
    ],
  );

  Widget _activityPage() {
    final showLog = _activityFilter == 'admin';
    final log = _adminLog
        .where(
          (e) => _matches([e.admin, e.detail, AdminAction.label(e.action)]),
        )
        .toList();
    final entries = _activity!
        .where(
          (a) =>
              _activityFilter == 'all' || _groupOf(a.type) == _activityFilter,
        )
        .where((a) => _matches([a.title, a.detail, _nameOf(a.userId), a.type]))
        .toList();
    return WebPanel(
      expand: true,
      title: showLog
          ? 'Latest ${log.length} admin actions'
          : 'Latest ${entries.length} events',
      subtitle: showLog
          ? 'Saved with every edit, removal, backup and restore.'
          : 'Records can be added by the game but never edited.',
      trailing: [
        WebSegments(
          keyPrefix: 'activity',
          options: const [
            ('all', 'All'),
            ('signins', 'Sign-ins'),
            ('progress', 'Progress'),
            ('account', 'Account'),
            ('admin', 'Admin'),
          ],
          selected: _activityFilter,
          onSelect: (id) => setState(() => _activityFilter = id),
        ),
      ],
      child: showLog ? _adminLogTable(log) : _activityTable(entries),
    );
  }

  // -------------------------------------------------------------- Reports

  Widget _reportsPage() {
    final reports = _reports!
        .where((r) => _reportFilter == 'all' || !r.isDone)
        .where(
          (r) => _matches([r.category, r.message, r.email, _nameOf(r.userId)]),
        )
        .toList();
    return WebPanel(
      expand: true,
      title: '${_reports!.where((r) => !r.isDone).length} open reports',
      trailing: [
        WebSegments(
          keyPrefix: 'reports',
          options: const [('open', 'Open'), ('all', 'All')],
          selected: _reportFilter,
          onSelect: (id) => setState(() => _reportFilter = id),
        ),
      ],
      child: WebTable(
        scrollable: true,
        emptyText: 'No open reports.',
        columns: const [
          WebColumn('Problem', flex: 3),
          WebColumn('From', flex: 2),
          WebColumn('Status'),
          WebColumn('', width: 160),
        ],
        rows: [
          for (final r in reports)
            WebTableRow(
              key: ValueKey('report-${r.id}'),
              cells: [
                WebCell(
                  r.message,
                  detail: '${r.category} · ${webDate(r.createdAt)}',
                  strong: true,
                ),
                WebCell(
                  _nameOf(r.userId),
                  detail: [
                    r.email,
                    r.platform,
                  ].where((x) => x.isNotEmpty).join(' · '),
                ),
                WebBadge(
                  r.isDone ? 'Done' : 'Open',
                  color: r.isDone ? WebColors.green : WebColors.gold,
                ),
                r.isDone
                    ? WebButton(
                        key: ValueKey('reopen-${r.id}'),
                        label: 'Reopen',
                        compact: true,
                        onPressed: () => _do(
                          () => _repo.setReportStatus(r.id, 'new'),
                          'Report reopened.',
                        ),
                      )
                    : WebButton(
                        key: ValueKey('done-${r.id}'),
                        label: 'Mark done',
                        icon: Icons.check,
                        compact: true,
                        onPressed: () => _do(
                          () => _repo.setReportStatus(r.id, 'done'),
                          'Report marked done.',
                        ),
                      ),
              ],
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- Backup

  Widget _backupReminder() {
    final last = _lastBackupAt;
    return Container(
      key: const ValueKey('backup-reminder'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WebColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: WebColors.gold.withValues(alpha: 0.6)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(Icons.warning_amber_rounded, color: WebColors.gold),
          Text(
            last == null
                ? 'No backup has been made yet.'
                : 'Last backup was ${backupAge(last, DateTime.now())}.',
            style: webText(15, weight: FontWeight.w700),
          ),
          Text(
            'Make one every $backupIntervalDays days.',
            style: webText(14, color: WebColors.lav),
          ),
          WebButton(
            key: const ValueKey('backup-now'),
            label: 'Back up now',
            icon: Icons.download,
            compact: true,
            style: WebButtonStyle.primary,
            onPressed: () => setState(() => _tab = AdminTab.backup),
          ),
        ],
      ),
    );
  }

  Widget _backupPage() {
    final last = _lastBackupAt;
    Widget step(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.check_circle, color: WebColors.green, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: webText(14.5, color: WebColors.lav)),
          ),
        ],
      ),
    );
    final download = WebPanel(
      title: 'Download a backup',
      subtitle: 'A file with every player\'s data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          step('Profiles, readable progress and the full game saves'),
          step('Activity history, ranks and problem reports'),
          step('Keep the file somewhere safe, e.g. Google Drive'),
          if (_backupChecked) ...[
            const SizedBox(height: 4),
            Text(
              last == null
                  ? 'Last backup: never'
                  : 'Last backup: ${webDate(last)} '
                        '(${backupAge(last, DateTime.now())})',
              key: const ValueKey('backup-last'),
              style: webText(
                14,
                weight: FontWeight.w700,
                color: backupOverdue(last, DateTime.now())
                    ? WebColors.gold
                    : WebColors.green,
              ),
            ),
          ],
          const SizedBox(height: 12),
          WebButton(
            key: const ValueKey('backup-download'),
            label: _busyBackup ? 'Working…' : 'Download backup',
            icon: Icons.download,
            style: WebButtonStyle.primary,
            onPressed: _busyBackup ? null : _downloadBackup,
          ),
          if (_lastBackup != null) ...[
            const SizedBox(height: 12),
            Text(_lastBackup!, style: webText(14, color: WebColors.green)),
          ],
        ],
      ),
    );
    final restore = WebPanel(
      title: 'Restore from a backup',
      subtitle: 'If player data was lost or changed by mistake',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          step('Pick a backup file you downloaded here'),
          step('You see what it holds before anything changes'),
          step(
            'Players\' phones also keep their own save and upload it again '
            'when they come online',
          ),
          const SizedBox(height: 12),
          WebButton(
            key: const ValueKey('backup-restore'),
            label: _busyBackup ? 'Working…' : 'Restore from file',
            icon: Icons.settings_backup_restore,
            onPressed: _busyBackup ? null : _restoreBackup,
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 1000;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: download),
                    const SizedBox(width: 18),
                    Expanded(child: restore),
                  ],
                )
              else ...[
                download,
                const SizedBox(height: 18),
                restore,
              ],
              const SizedBox(height: 18),
              WebPanel(
                title: 'Automatic daily backups',
                child: Text(
                  'Make a backup here at least once a week; the Overview '
                  'reminds you when one is due. Firebase can also '
                  'back up every day by itself, but only after billing (Blaze '
                  'plan) is turned on for the project; the steps are in '
                  'docs/BACKUP_AND_ADMIN.md.',
                  style: webText(14.5, color: WebColors.lav),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
