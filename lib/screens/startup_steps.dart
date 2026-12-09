import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../create_player_screen.dart' show kSpritePath;
import '../data/map_object_ids.dart';
import 'game_loading_screen.dart';

/// Images the title, login, lobby and character screens show first.
const startupImages = [
  'assets/images/codenect_background_layers/scene-base.webp',
  'assets/images/codenect_background_layers/cloud-a.webp',
  'assets/images/codenect_background_layers/cloud-b.webp',
  'assets/images/codenect_background_layers/cloud-cd.webp',
  'assets/images/codenect_background_layers/cloud-e.webp',
  'assets/images/codenect_background_layers/cloud-f.webp',
  'assets/images/codenect_background_layers/tree-left.webp',
  'assets/images/codenect_background_layers/tree-right.webp',
  'assets/images/preview-panel.png',
  '${kSpritePath}codenect_m_body.png',
  '${kSpritePath}codenect_m_hair.png',
  '${kSpritePath}codenect_m_back.png',
  '${kSpritePath}codenect_f_body.png',
  '${kSpritePath}codenect_f_hair.png',
  '${kSpritePath}codenect_f_back.png',
];

/// The real work done while the loading screen is up.
List<LoadingStep> startupSteps({required Future<void> Function() services}) => [
  LoadingStep('STARTING SERVICES', (_, _) => services(), weight: 3),
  LoadingStep('LOADING FONTS', (_, _) => _loadFonts()),
  LoadingStep('LOADING ARTWORK', _loadImages, weight: 2),
  LoadingStep('PREPARING THE TOWN', (_, _) => _loadTownMap()),
];

Future<void> _loadFonts() async {
  GoogleFonts.pressStart2p();
  GoogleFonts.inter();
  GoogleFonts.jetBrainsMono();
  try {
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 8));
  } on Object {
    // Offline or slow: the screens fall back to the default font.
  }
}

Future<void> _loadImages(BuildContext context, LoadingReport report) async {
  for (var index = 0; index < startupImages.length; index++) {
    if (!context.mounted) return;
    // A missing picture should not stop the game from starting.
    await precacheImage(
      AssetImage(startupImages[index]),
      context,
      onError: (_, _) {},
    );
    report((index + 1) / startupImages.length);
  }
}

Future<void> _loadTownMap() async {
  try {
    // Kept in the asset bundle's cache for the game's first map load.
    await rootBundle.loadString(
      'assets/maps/${tiledMapFileName(MapNames.town)}',
    );
  } on Object {
    // The game reports a missing map itself.
  }
}
