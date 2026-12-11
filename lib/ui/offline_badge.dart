import 'package:flutter/material.dart';

import '../services/connection_status.dart';

/// A small "offline" icon shown while the game can't reach the internet,
/// instead of a message that keeps covering the screen. Tap it for the
/// explanation.
class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key, this.status});

  final ConnectionStatus? status;

  static const explanation =
      "You're playing offline. Your progress is saved on this phone and "
      "syncs to your account when you're back online.";

  @override
  Widget build(BuildContext context) {
    final offline = (status ?? ConnectionStatus.instance).offline;
    return ValueListenableBuilder<bool>(
      valueListenable: offline,
      builder: (context, isOffline, _) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: !isOffline
            ? const SizedBox.shrink(key: ValueKey('online'))
            : Tooltip(
                key: const ValueKey('offline-badge'),
                message: explanation,
                triggerMode: TooltipTriggerMode.tap,
                showDuration: const Duration(seconds: 4),
                child: Semantics(
                  label: 'Offline mode',
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xE6160B2D),
                      border: Border.all(
                        color: const Color(0xFFFFC933),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off,
                          size: 16,
                          color: Color(0xFFFFC933),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'OFFLINE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
