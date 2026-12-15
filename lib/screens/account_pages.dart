import 'package:flutter/material.dart';

import '../create_player_screen.dart';
import '../services/account_service.dart';
import '../services/offline_game_progress_store.dart';
import '../services/progress_report_service.dart';
import '../ui/animated_codenect_background.dart';

const _ink = Color(0xFF0D0620);
const _gold = Color(0xFFFFC933);
const _lav = Color(0xFFC6ADFF);
const _line = Color(0xFF4A3278);
const _lineHi = Color(0xFF8F6BFF);
const _panel = Color(0xFF24145C);
const _row = Color(0xFF2F1B50);
const _red = Color(0xFFFF7A7A);
const _green = Color(0xFF8BE6B0);

/// The signed-in account, for the lobby's profile and notifications pages.
class LobbyAccount {
  const LobbyAccount({
    required this.userId,
    required this.service,
    required this.onProfileSaved,
    this.email,
    this.emailVerified = true,
    this.usesPassword = true,
  });

  final String userId;
  final String? email;

  /// False for Google / Facebook sign-ins, whose password is managed there.
  final bool usesPassword;

  /// False for email accounts that haven't clicked the verification link.
  final bool emailVerified;
  final AccountService service;

  /// Called with the edited character after it was saved.
  final ValueChanged<PlayerConfig> onProfileSaved;
}

/// The privacy and security rules every player agrees to.
const privacyRules = [
  (
    'Your account',
    'Keep your password to yourself. Never share it, even with friends. '
        'Log out when you use a phone that is not yours.',
  ),
  (
    'What we save',
    'Your email, character name, full name, section and game progress. '
        'They are used only for the game. The Codenect admin can see your '
        'progress to help you and keep the game safe.',
  ),
  (
    'Where it is kept',
    'On your phone (so you can play offline) and in Firebase, which sends it '
        'over a secure connection and keeps a backup.',
  ),
  (
    'Who can see it',
    'Only you, while signed in. Other players can never open your account '
        'or your progress.',
  ),
  (
    'Something wrong?',
    'If you think someone used your account, change your password and use '
        'Report a problem in your profile right away.',
  ),
  (
    'Your choice',
    'You can edit your details or delete your account and all its data at '
        'any time from your profile.',
  ),
];

Widget _dialogFrame({
  required String title,
  required Widget child,
  required List<Widget> actions,
  IconData icon = Icons.person_outline,
}) => Dialog(
  backgroundColor: _panel,
  insetPadding: const EdgeInsets.all(14),
  shape: const RoundedRectangleBorder(
    side: BorderSide(color: _lineHi, width: 1.5),
    borderRadius: BorderRadius.zero,
  ),
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: _gold, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: px(10, Colors.white))),
            ],
          ),
          const SizedBox(height: 14),
          Flexible(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: actions,
          ),
        ],
      ),
    ),
  ),
);

Widget _dialogButton(
  String label, {
  required VoidCallback? onPressed,
  bool primary = false,
  bool danger = false,
  Key? key,
}) => SizedBox(
  height: 40,
  child: TextButton(
    key: key,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: primary ? (danger ? _red : _gold) : Colors.transparent,
      foregroundColor: primary ? _ink : _lav,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: primary ? Colors.transparent : _lineHi),
        borderRadius: BorderRadius.zero,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
    ),
    child: Text(label.toUpperCase(), style: px(7, primary ? _ink : _lav)),
  ),
);

InputDecoration _inputDecoration(String label, {String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: inter(11, _lav, ls: 0.5),
      hintStyle: inter(12, const Color(0xFF9A8DD0), w: FontWeight.w500, ls: 0),
      filled: true,
      fillColor: _ink,
      isDense: true,
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _line, width: 1.5),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _gold, width: 1.5),
      ),
    );

/// Shows the privacy and security rules. With [askToAgree], the player
/// must tap I AGREE; returns whether they did.
Future<bool> showPrivacySecurityDialog(
  BuildContext context, {
  bool askToAgree = false,
}) async {
  final agreed = await showDialog<bool>(
    context: context,
    barrierDismissible: !askToAgree,
    builder: (context) => _dialogFrame(
      title: 'PRIVACY & SECURITY',
      icon: Icons.shield_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (heading, text) in privacyRules) ...[
            Text(heading, style: inter(12, _gold, ls: 0.3)),
            const SizedBox(height: 4),
            Text(
              text,
              style: inter(12, Colors.white, w: FontWeight.w500, ls: 0),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
      actions: askToAgree
          ? [
              _dialogButton(
                'Cancel',
                onPressed: () => Navigator.of(context).pop(false),
              ),
              _dialogButton(
                'I agree',
                key: const ValueKey('privacy-agree'),
                primary: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ]
          : [
              _dialogButton(
                'Close',
                primary: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
    ),
  );
  return agreed ?? false;
}

/// Edits the character name, full name and section. Returns the saved
/// player, or null when nothing was saved.
Future<PlayerConfig?> showEditProfileDialog(
  BuildContext context, {
  required PlayerConfig player,
  required LobbyAccount account,
}) => showDialog<PlayerConfig>(
  context: context,
  builder: (context) => _EditProfileDialog(player: player, account: account),
);

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.player, required this.account});

  final PlayerConfig player;
  final LobbyAccount account;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final _name = TextEditingController(text: widget.player.name);
  late final _fullName = TextEditingController(text: widget.player.fullName);
  late final _section = TextEditingController(text: widget.player.section);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _fullName.dispose();
    _section.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = widget.player;
    final updated = PlayerConfig(
      _name.text.trim(),
      p.gender,
      p.skin,
      p.hairLength,
      p.hairColor,
      p.outfit,
      fullName: _fullName.text.trim().replaceAll(RegExp(r'\s+'), ' '),
      section: _section.text.trim(),
    );
    final problem = validateProfile(
      name: updated.name,
      fullName: updated.fullName,
      section: updated.section,
    );
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.account.service.updateProfile(
      widget.account.userId,
      updated,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(updated);
    widget.account.onProfileSaved(updated);
  }

  @override
  Widget build(BuildContext context) => _dialogFrame(
    title: 'EDIT PROFILE',
    icon: Icons.edit_outlined,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('edit-name'),
          controller: _name,
          style: inter(13, Colors.white, w: FontWeight.w500, ls: 0),
          decoration: _inputDecoration('Character name'),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('edit-full-name'),
          controller: _fullName,
          style: inter(13, Colors.white, w: FontWeight.w500, ls: 0),
          decoration: _inputDecoration('Full name'),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('edit-section'),
          controller: _section,
          style: inter(13, Colors.white, w: FontWeight.w500, ls: 0),
          decoration: _inputDecoration('Section (optional)'),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 10),
          Text(error, style: inter(11, _red, ls: 0)),
        ],
      ],
    ),
    actions: [
      _dialogButton(
        'Cancel',
        onPressed: _saving ? null : () => Navigator.of(context).pop(),
      ),
      _dialogButton(
        _saving ? 'Saving...' : 'Save',
        key: const ValueKey('edit-save'),
        primary: true,
        onPressed: _saving ? null : _save,
      ),
    ],
  );
}

/// Lets the player report a bug or a security problem.
Future<void> showReportProblemDialog(
  BuildContext context, {
  required LobbyAccount account,
}) => showDialog<void>(
  context: context,
  builder: (context) => _ReportDialog(account: account),
);

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.account});

  final LobbyAccount account;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _message = TextEditingController();
  String _category = reportCategories.first;
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.account.service.sendReport(
      userId: widget.account.userId,
      email: widget.account.email,
      category: _category,
      message: _message.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you. Your report was sent to the team.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _dialogFrame(
    title: 'REPORT A PROBLEM',
    icon: Icons.report_gmailerrorred_outlined,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tell us about a bug, or anything that looks unsafe, like someone '
          'else using your account.',
          style: inter(12, _lav, w: FontWeight.w500, ls: 0),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final category in reportCategories)
              ChoiceChip(
                label: Text(
                  category,
                  style: inter(
                    11,
                    category == _category ? _ink : Colors.white,
                    ls: 0,
                  ),
                ),
                selected: category == _category,
                selectedColor: _gold,
                backgroundColor: _row,
                showCheckmark: false,
                side: const BorderSide(color: _line),
                shape: const RoundedRectangleBorder(),
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('report-message'),
          controller: _message,
          maxLines: 4,
          maxLength: 1000,
          style: inter(13, Colors.white, w: FontWeight.w500, ls: 0),
          decoration: _inputDecoration(
            'What happened?',
            hint: 'Describe the problem',
          ),
        ),
        if (_error case final error?)
          Text(error, style: inter(11, _red, ls: 0)),
      ],
    ),
    actions: [
      _dialogButton(
        'Cancel',
        onPressed: _sending ? null : () => Navigator.of(context).pop(),
      ),
      _dialogButton(
        _sending ? 'Sending...' : 'Send report',
        key: const ValueKey('report-send'),
        primary: true,
        onPressed: _sending ? null : _send,
      ),
    ],
  );
}

/// Asks the player to confirm, then deletes the account.
Future<void> showDeleteAccountDialog(
  BuildContext context, {
  required LobbyAccount account,
}) => showDialog<void>(
  context: context,
  builder: (context) => _DeleteAccountDialog(account: account),
);

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.account});

  final LobbyAccount account;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _confirm = TextEditingController();
  String? _error;
  bool _deleting = false;

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_confirm.text.trim().toUpperCase() != 'DELETE') {
      setState(() => _error = 'Type DELETE to confirm.');
      return;
    }
    setState(() {
      _deleting = true;
      _error = null;
    });
    final error = await widget.account.service.deleteAccount(
      widget.account.userId,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _deleting = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => _dialogFrame(
    title: 'DELETE ACCOUNT',
    icon: Icons.delete_outline,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'This removes your account, your character and all your progress, '
          'online and on this phone. It cannot be undone.',
          style: inter(12, Colors.white, w: FontWeight.w500, ls: 0),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('delete-confirm'),
          controller: _confirm,
          style: inter(13, Colors.white, w: FontWeight.w500, ls: 0),
          decoration: _inputDecoration('Type DELETE to confirm'),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 8),
          Text(error, style: inter(11, _red, ls: 0)),
        ],
      ],
    ),
    actions: [
      _dialogButton(
        'Cancel',
        onPressed: _deleting ? null : () => Navigator.of(context).pop(),
      ),
      _dialogButton(
        _deleting ? 'Deleting...' : 'Delete forever',
        key: const ValueKey('delete-account-confirm'),
        primary: true,
        danger: true,
        onPressed: _deleting ? null : _delete,
      ),
    ],
  );
}

/// The player's activity history, newest first (the Notifications page).
class ActivityList extends StatelessWidget {
  const ActivityList({super.key, required this.records});

  final List<ActivityRecord> records;

  static IconData iconFor(String type) => type.startsWith('announcement')
      ? Icons.campaign_outlined
      : switch (type) {
          ActivityType.signIn => Icons.login,
          ActivityType.signOut => Icons.logout,
          ActivityType.accountCreated => Icons.celebration_outlined,
          ActivityType.profileUpdated => Icons.edit_outlined,
          ActivityType.passwordReset => Icons.key_outlined,
          ActivityType.emailVerification => Icons.mark_email_read_outlined,
          ActivityType.reportSent => Icons.report_gmailerrorred_outlined,
          ActivityType.progressSynced => Icons.cloud_done_outlined,
          ActivityType.tasksCompleted => Icons.task_alt,
          ActivityType.scoreChanged => Icons.stars_outlined,
          ActivityType.levelComplete => Icons.military_tech_outlined,
          ActivityType.levelUnlocked => Icons.lock_open,
          ActivityType.rankUp => Icons.emoji_events_outlined,
          ActivityType.lookChanged => Icons.checkroom,
          _ => Icons.notifications_none,
        };

  static String when(DateTime at) {
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return '${at.year}-${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => ListView.separated(
    itemCount: records.length,
    separatorBuilder: (_, _) => const SizedBox(height: 6),
    itemBuilder: (context, index) {
      final r = records[index];
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: _row,
          border: Border.all(color: r.read ? _row : _lineHi),
        ),
        child: Row(
          children: [
            Icon(iconFor(r.type), color: r.read ? _lav : _gold, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: inter(12, Colors.white, ls: 0)),
                  if (r.detail.isNotEmpty)
                    Text(
                      r.detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: inter(10.5, _lav, w: FontWeight.w500, ls: 0),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(when(r.at), style: inter(10, _lav, w: FontWeight.w500, ls: 0)),
          ],
        ),
      );
    },
  );
}

/// The progress report: totals, and every task with search and filters.
class ProgressReportPage extends StatefulWidget {
  const ProgressReportPage({
    super.key,
    required this.userId,
    required this.playerName,
    this.service,
  });

  final String userId;
  final String playerName;
  final ProgressReportService? service;

  @override
  State<ProgressReportPage> createState() => _ProgressReportPageState();
}

class _ProgressReportPageState extends State<ProgressReportPage> {
  late final Future<List<ReportRow>> _rows =
      (widget.service ?? ProgressReportService()).load(widget.userId);
  final _search = TextEditingController();
  TaskStatus? _status;
  int? _level;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String statusLabel(TaskStatus status) => switch (status) {
    TaskStatus.done => 'Done',
    TaskStatus.inProgress => 'In progress',
    TaskStatus.notStarted => 'Not started',
  };

  static Color statusColor(TaskStatus status) => switch (status) {
    TaskStatus.done => _green,
    TaskStatus.inProgress => _gold,
    TaskStatus.notStarted => _lav,
  };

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

  Widget _stat(String value, String label) => Expanded(
    child: Container(
      color: _row,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: inter(18, _gold, ls: 0)),
          Text(label, style: inter(9.5, _lav, w: FontWeight.w500, ls: 0)),
        ],
      ),
    ),
  );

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
                    key: const ValueKey('report-back'),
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
                top: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress report',
                      style: inter(17, Colors.white, ls: 0),
                    ),
                    Text(
                      widget.playerName,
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
                  child: FutureBuilder<List<ReportRow>>(
                    future: _rows,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Could not load your progress. Please try again.',
                            style: inter(12, _red, ls: 0),
                          ),
                        );
                      }
                      final rows = snapshot.data;
                      if (rows == null) {
                        return const Center(
                          child: CircularProgressIndicator(color: _gold),
                        );
                      }
                      return _body(rows);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _body(List<ReportRow> rows) {
    final summary = ReportSummary(rows);
    final levels = rows.map((r) => r.level).toSet().toList()..sort();
    final shown = rows
        .where(
          (r) =>
              (_status == null || r.status == _status) &&
              (_level == null || r.level == _level) &&
              r.matches(_search.text),
        )
        .toList();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 230,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('SUMMARY', style: px(7, _lav)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _stat('${summary.done}/${summary.total}', 'Tasks done'),
                  const SizedBox(width: 6),
                  _stat('${summary.levelsCompleted}', 'Levels done'),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _stat('${summary.wrongAnswers}', 'Wrong answers'),
                  const SizedBox(width: 6),
                  _stat('${summary.accuracy}%', 'Accuracy'),
                ],
              ),
              const SizedBox(height: 8),
              ClipRect(
                child: LinearProgressIndicator(
                  value: summary.total == 0 ? 0 : summary.done / summary.total,
                  minHeight: 8,
                  color: _gold,
                  backgroundColor: _row,
                ),
              ),
              const Spacer(),
              Text(
                'Accuracy = tasks done per attempt.',
                style: inter(9.5, _lav, w: FontWeight.w500, ls: 0),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 36,
                child: TextField(
                  key: const ValueKey('report-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: inter(12, Colors.white, w: FontWeight.w500, ls: 0),
                  decoration:
                      _inputDecoration(
                        'Search',
                        hint: 'Place, level or task',
                      ).copyWith(
                        prefixIcon: const Icon(
                          Icons.search,
                          color: _lav,
                          size: 18,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chip('All', _status == null, () {
                      setState(() => _status = null);
                    }),
                    for (final status in TaskStatus.values)
                      _chip(
                        statusLabel(status),
                        _status == status,
                        () => setState(() => _status = status),
                        key: ValueKey('report-filter-${status.name}'),
                      ),
                    const SizedBox(width: 8),
                    _chip('All levels', _level == null, () {
                      setState(() => _level = null);
                    }),
                    for (final level in levels)
                      _chip(
                        'L$level',
                        _level == level,
                        () => setState(() => _level = level),
                        key: ValueKey('report-level-$level'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks match your search.',
                          style: inter(12, _lav, ls: 0),
                        ),
                      )
                    : ListView.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final r = shown[index];
                          return Container(
                            key: ValueKey('report-row-${r.level}-${r.task}'),
                            color: _row,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.title,
                                        style: inter(11.5, Colors.white, ls: 0),
                                      ),
                                      Text(
                                        r.place,
                                        style: inter(
                                          10,
                                          _lav,
                                          w: FontWeight.w500,
                                          ls: 0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${r.wrongAnswers} wrong · ${r.attempts} tries',
                                  style: inter(
                                    10,
                                    _lav,
                                    w: FontWeight.w500,
                                    ls: 0,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 78,
                                  child: Text(
                                    statusLabel(r.status),
                                    textAlign: TextAlign.right,
                                    style: inter(
                                      10.5,
                                      statusColor(r.status),
                                      ls: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
