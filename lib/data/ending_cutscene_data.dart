/// The ending of Codenect: after the last level, the player's character
/// looks back on the journey while their plane takes off from the town
/// airport (assets/videos/airport_night_takeoff.mp4, made by
/// tool/video/make_ending_video.py in the style of the bus intro video).
library;

const endingVideoPath = 'assets/videos/airport_night_takeoff.mp4';

/// One thing the player's character says, shown on top of the video from
/// [start] to [end].
class EndingCaption {
  const EndingCaption(this.text, this.start, this.end);

  final String text;
  final Duration start;
  final Duration end;

  bool showsAt(Duration position) => position >= start && position < end;
}

Duration _s(double seconds) => Duration(milliseconds: (seconds * 1000).round());

/// Timed to the video: the bus ride in, the places helped, the take-off,
/// and last a word about coding.
final endingCaptions = <EndingCaption>[
  EndingCaption(
    "The night I rode that bus into town, I didn't know anyone here.",
    _s(1.0),
    _s(6.0),
  ),
  EndingCaption(
    'Then Mia showed me around, and every place had a problem only code '
    'could fix.',
    _s(6.2),
    _s(11.2),
  ),
  EndingCaption(
    'The school, the clinic, the library, the hotel, the bus terminal... '
    'I helped them all, one bug at a time.',
    _s(11.4),
    _s(16.6),
  ),
  EndingCaption(
    'I made real friends here, and I learned to think like a programmer.',
    _s(16.8),
    _s(21.4),
  ),
  EndingCaption(
    "Now it's time for my next adventure. I'm flying to the place I've "
    'always dreamed of!',
    _s(21.6),
    _s(26.4),
  ),
  EndingCaption(endingLastWords, _s(26.6), _s(32.5)),
];

/// The last thing the player's character says.
const endingLastWords =
    'Code turns ideas into something real. Keep learning, keep building, '
    'and never stop coding!';

/// Letters typed per second in the caption box.
const endingTypingSpeed = 34;

/// The caption showing at [position] of the video, or null.
EndingCaption? endingCaptionAt(Duration position) {
  for (final caption in endingCaptions) {
    if (caption.showsAt(position)) return caption;
  }
  return null;
}

/// How much of [caption] is typed out at [position].
String endingTypedText(EndingCaption caption, Duration position) {
  final elapsed = position - caption.start;
  final letters = (elapsed.inMilliseconds * endingTypingSpeed / 1000).floor();
  final count = letters.clamp(0, caption.text.length);
  return caption.text.substring(0, count);
}
