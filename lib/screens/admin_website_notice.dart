import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../create_player_screen.dart' show inter, px;
import '../ui/codenect_stage.dart';

const _gold = Color(0xFFFFC933);
const _lav = Color(0xFFC6ADFF);

/// The address of the Codenect admin website (Firebase Hosting).
const adminWebsiteUrl = 'https://codenect-mobile.web.app';

/// Shown when the admin account signs in on a phone: the admin panel is on
/// the website.
class AdminWebsiteNotice extends StatelessWidget {
  const AdminWebsiteNotice({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => CodenectStage(
    children: [
      Center(
        child: SizedBox(
          width: 460,
          child: stageCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.computer, color: _gold, size: 38),
                const SizedBox(height: 10),
                Text('Admin account', style: inter(16, Colors.white, ls: 0)),
                const SizedBox(height: 8),
                Text(
                  'The admin panel is on the Codenect website. Open it on a '
                  'computer and sign in with this same account.',
                  textAlign: TextAlign.center,
                  style: inter(11.5, _lav, w: FontWeight.w500, ls: 0),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  adminWebsiteUrl,
                  key: const ValueKey('admin-website-url'),
                  style: px(8, _gold),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    stageButton(
                      'Copy link',
                      icon: Icons.copy,
                      primary: true,
                      onPressed: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: adminWebsiteUrl),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Link copied.')),
                          );
                        }
                      },
                    ),
                    stageButton(
                      'Log out',
                      key: const ValueKey('admin-logout'),
                      icon: Icons.logout,
                      onPressed: onSignOut,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
