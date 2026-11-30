import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 340,
                maxHeight: MediaQuery.sizeOf(context).height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ComputerColors.purpleBackground,
                    border: Border.all(
                      color: ComputerColors.purpleBorder,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pressStart2p(
                          color: Colors.white,
                          fontSize: 9,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFD8CEF8),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 38,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onClose,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A7BFF),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'OK',
                            style: GoogleFonts.pressStart2p(fontSize: 8),
                          ),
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
    );
  }
}
