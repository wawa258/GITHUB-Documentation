import 'package:flutter/material.dart';

import '../data/tutorial_data.dart';
import 'computer_widgets.dart';

class ExitBlockedPopup extends StatelessWidget {
  const ExitBlockedPopup({
    super.key,
    required this.completedCount,
    required this.onClose,
  });

  final int completedCount;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final neverStarted = completedCount == 0;
    final title = neverStarted
        ? 'GO TO THE COMPUTER FIRST'
        : 'FINISH THE LESSONS FIRST';
    final message = neverStarted
        ? 'Use the computer by the desk and learn the C lessons before you leave.'
        : 'You have finished $completedCount of ${allLessons.length} lessons. '
              'Complete them all on the computer to leave.';

    return Material(
      color: Colors.black54,
      child: SafeArea(
        child: Center(
          child: ComputerMessageDialog(
            title: title,
            message: message,
            icon: Icons.lock_outline,
            action: 'OK',
            onPressed: onClose,
          ),
        ),
      ),
    );
  }
}
