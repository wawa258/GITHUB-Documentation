import 'dart:ui';

import 'l1_t1_dialogue.dart' show DialogueLine;
import 'map_object_ids.dart' show MapNames;

/// Interaction ids for townsfolk start with this, e.g. `townsfolk:carla`.
const townsfolkObjectPrefix = 'townsfolk:';

/// Where a townsperson lives and walks around.
enum TownArea {
  town,
  campus,
  busStation,
  townHall,
  airport,
  school,
  clinic,
  library,
  store,
  hotel,
  waterStation,
  busTerminal,
  airportTerminal,
}

/// The map each area is on.
const townAreaMaps = <TownArea, String>{
  TownArea.town: MapNames.town,
  TownArea.campus: MapNames.town,
  TownArea.busStation: MapNames.town,
  TownArea.townHall: MapNames.town,
  TownArea.airport: MapNames.airport,
  TownArea.school: MapNames.schoolInterior,
  TownArea.clinic: MapNames.clinic,
  TownArea.library: MapNames.library,
  TownArea.store: MapNames.store,
  TownArea.hotel: MapNames.hotel,
  TownArea.waterStation: MapNames.waterStation,
  TownArea.busTerminal: MapNames.busStation,
  TownArea.airportTerminal: MapNames.airportTerminal,
};

/// Everyone who lives on [mapName].
Iterable<TownspersonInfo> townsfolkOn(String mapName) =>
    townsfolk.where((person) => townAreaMaps[person.area] == mapName);

/// What a townsperson does, which picks the small talk they share.
enum TownRole { student, staff, resident }

class TownspersonInfo {
  const TownspersonInfo({
    required this.id,
    required this.name,
    required this.role,
    required this.area,
    required this.home,
    this.speed = 42,
    this.wanderRadius = 14,
    this.talkable = true,
    this.chatty = true,
    this.talks = const [],
    this.route,
  });

  /// Also the sprite sheet name in `assets/sprites/townsfolk/`.
  final String id;
  final String name;
  final TownRole role;
  final TownArea area;

  /// Where their feet start, in map pixels (32 px tiles).
  final Offset home;

  /// Walking speed in pixels per second (the player walks at 90).
  final double speed;

  /// How far from home they wander, in 16 px cells.
  final int wanderRadius;

  /// Whether the player can talk to them.
  final bool talkable;

  /// Whether they stop to chat with other townsfolk.
  final bool chatty;

  /// What they say to the player, one conversation per talk, in turn.
  final List<List<DialogueLine>> talks;

  /// A loop they follow instead of wandering (feet positions).
  final List<Offset>? route;

  String get objectId => '$townsfolkObjectPrefix$id';
  String get spritePath => 'townsfolk/$id.png';
}

/// Roads, sidewalks, plazas, lawns and floors the townsfolk walk on, in map
/// pixels (32 px tiles). Collision boxes inside them still block the way.
const townWalkAreas = <TownArea, List<Rect>>{
  TownArea.campus: [
    Rect.fromLTRB(475, 1185, 895, 1245),
    Rect.fromLTRB(475, 1245, 1435, 1315),
    Rect.fromLTRB(475, 1245, 525, 1530),
    Rect.fromLTRB(475, 1480, 970, 1530),
    Rect.fromLTRB(895, 1055, 965, 1530),
    Rect.fromLTRB(975, 1070, 1255, 1245),
    Rect.fromLTRB(1390, 1245, 1435, 1500),
    Rect.fromLTRB(1210, 1470, 1435, 1500),
    Rect.fromLTRB(1340, 1250, 1500, 1470),
    Rect.fromLTRB(975, 1345, 1180, 1530),
    Rect.fromLTRB(530, 1360, 690, 1495),
    Rect.fromLTRB(410, 1060, 475, 1540),
  ],
  TownArea.town: [
    Rect.fromLTRB(300, 960, 1565, 1040),
    Rect.fromLTRB(300, 610, 380, 1560),
    Rect.fromLTRB(1475, 610, 1565, 1040),
    Rect.fromLTRB(380, 795, 1475, 865),
    Rect.fromLTRB(735, 660, 810, 960),
    Rect.fromLTRB(1045, 660, 1130, 960),
    Rect.fromLTRB(735, 605, 1130, 660),
    Rect.fromLTRB(760, 560, 1470, 610),
  ],
  TownArea.busStation: [
    Rect.fromLTRB(0, 255, 640, 292),
    Rect.fromLTRB(640, 0, 680, 292),
    Rect.fromLTRB(0, 380, 830, 445),
    Rect.fromLTRB(765, 0, 830, 445),
    Rect.fromLTRB(285, 410, 385, 560),
  ],
  TownArea.townHall: [
    Rect.fromLTRB(1020, 185, 1570, 330),
    Rect.fromLTRB(1465, 330, 1570, 560),
    Rect.fromLTRB(965, 335, 1465, 400),
  ],
  TownArea.airport: [
    Rect.fromLTRB(228, 0, 328, 290),
    Rect.fromLTRB(100, 290, 250, 390),
    Rect.fromLTRB(100, 290, 195, 605),
    Rect.fromLTRB(100, 505, 600, 605),
    Rect.fromLTRB(600, 330, 825, 635),
    Rect.fromLTRB(90, 145, 228, 195),
  ],
  TownArea.school: [
    // Hallway, both classrooms and their doorways. The office stays quiet.
    Rect.fromLTRB(32, 415, 928, 608),
    Rect.fromLTRB(32, 96, 320, 320),
    Rect.fromLTRB(130, 318, 190, 420),
    Rect.fromLTRB(640, 96, 928, 320),
    Rect.fromLTRB(738, 318, 798, 420),
  ],
  TownArea.clinic: [
    Rect.fromLTRB(34, 160, 478, 222),
    Rect.fromLTRB(384, 222, 448, 322),
    Rect.fromLTRB(195, 322, 478, 478),
    Rect.fromLTRB(34, 445, 478, 478),
  ],
  TownArea.library: [
    Rect.fromLTRB(32, 125, 160, 195),
    Rect.fromLTRB(350, 125, 480, 195),
    Rect.fromLTRB(32, 195, 480, 610),
  ],
  TownArea.store: [
    Rect.fromLTRB(32, 125, 320, 160),
    Rect.fromLTRB(32, 160, 478, 470),
  ],
  TownArea.hotel: [
    Rect.fromLTRB(255, 95, 478, 478),
    Rect.fromLTRB(32, 320, 478, 478),
  ],
  TownArea.waterStation: [Rect.fromLTRB(32, 222, 478, 478)],
  // The waiting hall; the ticket office behind the counter stays quiet.
  TownArea.busTerminal: [
    Rect.fromLTRB(64, 125, 448, 480),
    Rect.fromLTRB(448, 224, 706, 480),
  ],
  // Waiting hall, the walkway to the gates and the check-in hall. Captain
  // Lim's office stays quiet.
  TownArea.airportTerminal: [
    Rect.fromLTRB(258, 125, 704, 348),
    Rect.fromLTRB(700, 256, 740, 320),
    Rect.fromLTRB(736, 96, 926, 604),
    Rect.fromLTRB(700, 512, 740, 576),
    Rect.fromLTRB(32, 478, 704, 604),
  ],
};

/// Chairs and stools drawn without collision boxes, which people should
/// still walk around.
const townExtraObstacles = <TownArea, List<Rect>>{
  TownArea.school: [
    Rect.fromLTRB(70, 225, 92, 252),
    Rect.fromLTRB(198, 225, 220, 252),
    Rect.fromLTRB(70, 290, 92, 316),
    Rect.fromLTRB(198, 290, 220, 316),
    Rect.fromLTRB(165, 98, 188, 126),
    Rect.fromLTRB(678, 225, 700, 252),
    Rect.fromLTRB(806, 225, 828, 252),
    Rect.fromLTRB(678, 290, 700, 316),
    Rect.fromLTRB(806, 290, 828, 316),
    Rect.fromLTRB(773, 98, 796, 126),
  ],
  TownArea.library: [
    Rect.fromLTRB(102, 293, 120, 311),
    Rect.fromLTRB(166, 327, 184, 345),
    Rect.fromLTRB(71, 359, 89, 377),
    Rect.fromLTRB(134, 391, 152, 409),
    Rect.fromLTRB(358, 293, 376, 311),
    Rect.fromLTRB(422, 327, 440, 345),
    Rect.fromLTRB(327, 359, 345, 377),
    Rect.fromLTRB(391, 391, 409, 409),
  ],
};

const townsfolk = <TownspersonInfo>[
  // ----------------------------------------------------------- campus
  TownspersonInfo(
    id: 'student_paolo',
    name: 'Benz',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(600, 1288),
    talks: [
      [
        DialogueLine(speaker: 'Benz', text: 'Hi! Are you new in town?'),
        DialogueLine(
          speaker: 'You',
          text: 'Kind of. I help people here with coding tasks.',
        ),
        DialogueLine(
          speaker: 'Benz',
          text: 'Cool! The library has computers you can practice on.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Benz',
          text:
              'Tip: read the error message slowly. It usually tells you '
              'what went wrong.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_bea',
    name: 'Claire',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(1144, 1176),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Claire',
          text:
              'Our teacher says every big program starts with one small '
              'step.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Claire',
          text: 'I am saving up for a laptop so I can code at home!',
        ),
        DialogueLine(speaker: 'You', text: 'Good luck! You can do it.'),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_miguel',
    name: 'John Micheal',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(1144, 1288),
    speed: 50,
    talkable: false,
  ),
  TownspersonInfo(
    id: 'student_kaye',
    name: 'Allaine',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(1064, 1192),
    speed: 46,
    talkable: false,
  ),
  TownspersonInfo(
    id: 'student_andrea',
    name: 'Bianca',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(1416, 1368),
    speed: 38,
    talks: [
      [
        DialogueLine(
          speaker: 'Bianca',
          text: 'I like debugging. It feels like solving a mystery!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Bianca',
          text:
              'Psst... the school computers get busy before class. Come '
              'early!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_jomar',
    name: 'Johnly',
    role: TownRole.student,
    area: TownArea.campus,
    home: Offset(936, 1400),
    speed: 52,
    talks: [
      [
        DialogueLine(
          speaker: 'Johnly',
          text: 'Whew, P.E. just ended. I am so tired!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Johnly',
          text:
              'Coding is like basketball. You get better the more you '
              'practice!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'teacher_ramos',
    name: 'Sir. Hane Some',
    role: TownRole.staff,
    area: TownArea.campus,
    home: Offset(1304, 1272),
    speed: 34,
    wanderRadius: 10,
    talks: [
      [
        DialogueLine(
          speaker: 'Sir. Hane Some',
          text: 'Welcome to our campus. Learning never stops here!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Sir. Hane Some',
          text: 'A good programmer asks good questions. Never be shy to ask.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'teacher_lopez',
    name: "Ma'am Badiang",
    role: TownRole.staff,
    area: TownArea.campus,
    home: Offset(696, 1224),
    speed: 34,
    wanderRadius: 12,
    talks: [
      [
        DialogueLine(
          speaker: "Ma'am Badiang",
          text: 'Name your variables clearly. Future you will thank you!',
        ),
      ],
      [
        DialogueLine(
          speaker: "Ma'am Badiang",
          text:
              'The library is a quiet place to practice. It has books and '
              'computers.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'guard_ben',
    name: 'Kuya Kit',
    role: TownRole.staff,
    area: TownArea.campus,
    home: Offset(936, 1096),
    speed: 32,
    wanderRadius: 5,
    talks: [
      [
        DialogueLine(
          speaker: 'Kuya Kit',
          text: 'Good day! The campus is open. Walk safely, okay?',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kuya Kit',
          text: 'Ten years guarding this gate, and never a boring day!',
        ),
      ],
    ],
  ),
  // ------------------------------------------------------------- town
  TownspersonInfo(
    id: 'aling_rosa',
    name: 'Inday Gretsin',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(1256, 824),
    speed: 30,
    wanderRadius: 7,
    talks: [
      [
        DialogueLine(
          speaker: 'Inday Gretsin',
          text:
              'Hello, dear! The sari-sari store has snacks for hungry '
              'coders.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Inday Gretsin',
          text: 'Mia buys coffee every morning. That girl works so hard!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'mang_tonyo',
    name: 'Lolo Matnyl',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(904, 1000),
    speed: 26,
    wanderRadius: 10,
    talks: [
      [
        DialogueLine(
          speaker: 'Lolo Matnyl',
          text: 'Back in my day, one computer filled a whole room!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Lolo Matnyl',
          text: 'Take your time, young one. Slow steps still reach far.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'carla',
    name: 'Shane',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(600, 1000),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Shane',
          text: 'I am on my way to the water station to pay my bill.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Shane',
          text: 'Have you seen the town hall? It is up on the hill.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'nico',
    name: 'Hervill',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(1096, 760),
    speed: 48,
    talks: [
      [
        DialogueLine(speaker: 'Hervill', text: 'Wanna race? ...'),
        DialogueLine(
          speaker: 'Hervill',
          text: 'Just kidding! I am waiting for my mom.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Hervill',
          text: 'When I grow up, I will make my own video game!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'jun',
    name: 'Jun',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(776, 824),
    speed: 70,
    talkable: false,
    chatty: false,
    route: [
      Offset(776, 824),
      Offset(792, 632),
      Offset(1096, 632),
      Offset(1096, 824),
    ],
  ),
  TownspersonInfo(
    id: 'lea',
    name: 'Alfieya',
    role: TownRole.resident,
    area: TownArea.town,
    home: Offset(344, 904),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Alfieya',
          text: 'The bus station is up north. Is that how you got here?',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Alfieya',
          text:
              'My son Hervill wants to learn coding. Maybe you can teach him!',
        ),
      ],
    ],
  ),
  // ------------------------------------------------- bus station
  TownspersonInfo(
    id: 'mang_lito',
    name: 'Mang Lito',
    role: TownRole.resident,
    area: TownArea.busStation,
    home: Offset(424, 408),
    speed: 34,
    wanderRadius: 10,
    talks: [
      [
        DialogueLine(
          speaker: 'Mang Lito',
          text: 'I drive the town bus. I brought you here, remember?',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Mang Lito',
          text:
              'A bus follows its route stop by stop, just like a program '
              'runs line by line.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'ate_joy',
    name: 'Ate Joy',
    role: TownRole.resident,
    area: TownArea.busStation,
    home: Offset(520, 264),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Ate Joy',
          text:
              'I am waiting for the bus to the city. I start a new job '
              'tomorrow!',
        ),
        DialogueLine(speaker: 'You', text: 'Congratulations!'),
      ],
      [
        DialogueLine(
          speaker: 'Ate Joy',
          text: 'I packed a list of everything I need. Lists keep me calm.',
        ),
      ],
    ],
  ),
  // ---------------------------------------------------- town hall
  TownspersonInfo(
    id: 'maam_celia',
    name: "Ma'am Celia",
    role: TownRole.resident,
    area: TownArea.townHall,
    home: Offset(1272, 200),
    speed: 34,
    wanderRadius: 12,
    talks: [
      [
        DialogueLine(
          speaker: "Ma'am Celia",
          text: 'I keep the town records. Thousands of names and dates!',
        ),
      ],
      [
        DialogueLine(
          speaker: "Ma'am Celia",
          text:
              'If our records were on a computer, I could find anything in '
              'seconds.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'kapitan_dado',
    name: 'Kapitan Dado',
    role: TownRole.resident,
    area: TownArea.townHall,
    home: Offset(1496, 296),
    speed: 30,
    wanderRadius: 12,
    talks: [
      [
        DialogueLine(
          speaker: 'Kapitan Dado',
          text: 'Welcome to our town hall! My door is always open.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kapitan Dado',
          text:
              'I hear you are helping our people with computers. Thank '
              'you!',
        ),
      ],
    ],
  ),
  // ------------------------------------------------------ airport
  TownspersonInfo(
    id: 'tito_ramon',
    name: 'Tito Ramon',
    role: TownRole.resident,
    area: TownArea.airport,
    home: Offset(424, 568),
    speed: 32,
    talks: [
      [
        DialogueLine(
          speaker: 'Tito Ramon',
          text: 'My flight is delayed. Good thing I brought a book.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Tito Ramon',
          text:
              'Airports run on schedules and computers. One small bug and '
              'everyone waits!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'ate_mae',
    name: 'Ate Mae',
    role: TownRole.resident,
    area: TownArea.airport,
    home: Offset(152, 456),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Ate Mae',
          text: 'This is my first time flying. I am so excited!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Ate Mae',
          text: 'I checked my ticket three times. Better safe than sorry!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'officer_lim',
    name: 'Officer Lim',
    role: TownRole.resident,
    area: TownArea.airport,
    home: Offset(504, 536),
    speed: 30,
    wanderRadius: 6,
    talks: [
      [
        DialogueLine(
          speaker: 'Officer Lim',
          text: 'The terminal is open. Captain Lim is waiting inside.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Officer Lim',
          text: 'Safety first! Every bag gets checked before it flies.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'kuya_noel',
    name: 'Kuya Noel',
    role: TownRole.resident,
    area: TownArea.airport,
    home: Offset(696, 456),
    speed: 48,
    talkable: false,
  ),
  // ------------------------------------------------------- school
  TownspersonInfo(
    id: 'student_ella',
    name: 'Ella',
    role: TownRole.student,
    area: TownArea.school,
    home: Offset(168, 200),
    speed: 36,
    talks: [
      [
        DialogueLine(
          speaker: 'Ella',
          text: 'Class starts soon. I hope we code something fun today!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Ella',
          text: 'I sit in front so I can see the board clearly.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_gab',
    name: 'Gab',
    role: TownRole.student,
    area: TownArea.school,
    home: Offset(104, 168),
    speed: 42,
    talks: [
      [
        DialogueLine(
          speaker: 'Gab',
          text: 'I forgot my homework at home... again.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Gab',
          text: 'Mr. Cruz says mistakes are how we learn. I learn a LOT.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_rina',
    name: 'Rina',
    role: TownRole.student,
    area: TownArea.school,
    home: Offset(776, 200),
    speed: 36,
    talks: [
      [
        DialogueLine(
          speaker: 'Rina',
          text: 'This is Class 2. We are learning about loops this week.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Rina',
          text: 'Loops are like singing the chorus of a song again and again!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'student_paul',
    name: 'Paul',
    role: TownRole.student,
    area: TownArea.school,
    home: Offset(296, 504),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Paul',
          text: 'The office is where the teachers work. Knock first!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Paul',
          text: 'Those trophies? Our school won the regional quiz bee!',
        ),
      ],
    ],
  ),
  // ------------------------------------------------------- clinic
  TownspersonInfo(
    id: 'nurse_liza',
    name: 'Nurse Liza',
    role: TownRole.resident,
    area: TownArea.clinic,
    home: Offset(296, 184),
    speed: 38,
    talks: [
      [
        DialogueLine(
          speaker: 'Nurse Liza',
          text: 'Dr. Reyes is at the front desk. I take care of the ward.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Nurse Liza',
          text: 'Drink water and sleep well. Healthy coders think better!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'lola_ising',
    name: 'Lola Ising',
    role: TownRole.resident,
    area: TownArea.clinic,
    home: Offset(344, 408),
    speed: 22,
    wanderRadius: 8,
    talks: [
      [
        DialogueLine(
          speaker: 'Lola Ising',
          text: 'I am here for my check-up. My knees are not young anymore!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Lola Ising',
          text: 'You remind me of my grandson. He likes computers too.',
        ),
      ],
    ],
  ),
  // ------------------------------------------------------ library
  TownspersonInfo(
    id: 'kyla',
    name: 'Kyla',
    role: TownRole.resident,
    area: TownArea.library,
    home: Offset(88, 296),
    speed: 34,
    talks: [
      [
        DialogueLine(
          speaker: 'Kyla',
          text:
              'Shh... I am reading about the first computers. So '
              'interesting!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kyla',
          text: 'Mrs. Garcia knows where every single book is. Amazing!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'dan',
    name: 'Dan',
    role: TownRole.resident,
    area: TownArea.library,
    home: Offset(424, 520),
    speed: 36,
    talks: [
      [
        DialogueLine(
          speaker: 'Dan',
          text: 'I come here to study. It is the quietest place in town.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Dan',
          text:
              'Books are sorted by number. Sorting makes finding things '
              'easy!',
        ),
      ],
    ],
  ),
  // -------------------------------------------------------- store
  TownspersonInfo(
    id: 'tita_baby',
    name: 'Tita Baby',
    role: TownRole.resident,
    area: TownArea.store,
    home: Offset(200, 280),
    speed: 32,
    talks: [
      [
        DialogueLine(
          speaker: 'Tita Baby',
          text: 'I always bring a shopping list. I never forget the eggs!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Tita Baby',
          text: 'Aling Nena gives the best discounts in town.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'kuya_jerome',
    name: 'Kuya Jerome',
    role: TownRole.resident,
    area: TownArea.store,
    home: Offset(344, 408),
    speed: 40,
    talks: [
      [
        DialogueLine(
          speaker: 'Kuya Jerome',
          text: 'Just buying snacks for the basketball game later!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kuya Jerome',
          text: 'I can never decide which chips to buy. Too many choices!',
        ),
      ],
    ],
  ),
  // -------------------------------------------------------- hotel
  TownspersonInfo(
    id: 'mr_tan',
    name: 'Mr. Tan',
    role: TownRole.resident,
    area: TownArea.hotel,
    home: Offset(376, 296),
    speed: 32,
    talks: [
      [
        DialogueLine(
          speaker: 'Mr. Tan',
          text: 'I am here on a business trip. This hotel is very comfy.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Mr. Tan',
          text:
              'My company builds apps. Maybe you will work with us one '
              'day!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'bellboy_rex',
    name: 'Rex',
    role: TownRole.resident,
    area: TownArea.hotel,
    home: Offset(296, 440),
    speed: 44,
    talks: [
      [
        DialogueLine(
          speaker: 'Rex',
          text: 'Welcome to the hotel! Need help with your bags?',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Rex',
          text: 'Ms. Villanueva runs this place. She is strict, but kind.',
        ),
      ],
    ],
  ),
  // ------------------------------------------------ water station
  TownspersonInfo(
    id: 'aling_merly',
    name: 'Aling Merly',
    role: TownRole.resident,
    area: TownArea.waterStation,
    home: Offset(200, 296),
    speed: 28,
    talks: [
      [
        DialogueLine(
          speaker: 'Aling Merly',
          text: 'I am here to pay our water bill. The line is long today!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Aling Merly',
          text:
              'Mang Tony counts every bill by hand. A computer could help '
              'him!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'kuya_arnel',
    name: 'Kuya Arnel',
    role: TownRole.resident,
    area: TownArea.waterStation,
    home: Offset(408, 360),
    speed: 38,
    talks: [
      [
        DialogueLine(
          speaker: 'Kuya Arnel',
          text: 'Our bill went down this month. I fixed the leaking pipe!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kuya Arnel',
          text: 'Save water, everyone! Turn off the tap while brushing.',
        ),
      ],
    ],
  ),
  // ------------------------------------------------ bus terminal
  TownspersonInfo(
    id: 'mang_berto',
    name: 'Mang Berto',
    role: TownRole.resident,
    area: TownArea.busTerminal,
    home: Offset(330, 300),
    speed: 30,
    wanderRadius: 10,
    talks: [
      [
        DialogueLine(
          speaker: 'Mang Berto',
          text:
              'I ride to the province every Friday. Forty seats, always full!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Mang Berto',
          text:
              'Mang Rodel keeps the seat list on his computer. Maybe you can '
              'help him with it.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'ate_lyn',
    name: 'Ate Lyn',
    role: TownRole.student,
    area: TownArea.busTerminal,
    home: Offset(600, 420),
    speed: 38,
    talks: [
      [
        DialogueLine(
          speaker: 'Ate Lyn',
          text: 'I am going home to visit my lola. I got a window seat!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Ate Lyn',
          text:
              'Row 1, seat 3. Or is it row 0? Programmers count from zero, '
              'right?',
        ),
      ],
    ],
  ),
  // -------------------------------------------- airport terminal
  TownspersonInfo(
    id: 'kuya_dennis',
    name: 'Kuya Dennis',
    role: TownRole.resident,
    area: TownArea.airportTerminal,
    home: Offset(480, 300),
    speed: 34,
    talks: [
      [
        DialogueLine(
          speaker: 'Kuya Dennis',
          text: 'My flight to Cebu leaves soon. I hope my seat is not taken!',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Kuya Dennis',
          text:
              'Captain Lim is in the office on the left. He knows everything '
              'about this airport.',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'sir_ramil',
    name: 'Sir Ramil',
    role: TownRole.staff,
    area: TownArea.airportTerminal,
    home: Offset(830, 420),
    speed: 40,
    wanderRadius: 12,
    talks: [
      [
        DialogueLine(
          speaker: 'Sir Ramil',
          text: 'The gates are up this walkway. Please follow the arrows.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Sir Ramil',
          text: 'Every ticket and seat is saved in a file. No file, no flight!',
        ),
      ],
    ],
  ),
  TownspersonInfo(
    id: 'ate_carmi',
    name: 'Ate Carmi',
    role: TownRole.staff,
    area: TownArea.airportTerminal,
    home: Offset(560, 540),
    speed: 36,
    talks: [
      [
        DialogueLine(
          speaker: 'Ate Carmi',
          text: 'Welcome to the terminal! Check-in is at the counters.',
        ),
      ],
      [
        DialogueLine(
          speaker: 'Ate Carmi',
          text:
              'I am a flight attendant. I check that every seat number is '
              'right before we fly.',
        ),
      ],
    ],
  ),
];

/// Small talk two townsfolk share in speech bubbles. Lines alternate,
/// starting with the first speaker.
const _studentChats = [
  ['Did you finish the quiz?', 'Almost! Loops are hard.'],
  ["Let's code after class!", 'At the library?', 'Yes! See you there.'],
  ['I fixed my first bug!', 'Nice! What was it?', 'A typo, haha.'],
  ['Lunch at the canteen?', "Yes, I'm so hungry!"],
  ['Have you seen my pen?', "It's behind your ear!"],
  ['Group project later?', "Yup. I'll bring snacks."],
];

const townChats = <TownArea, List<List<String>>>{
  TownArea.campus: _studentChats,
  TownArea.school: _studentChats,
  TownArea.town: [
    ['Nice weather today!', 'Perfect for a walk.'],
    ['Have you seen Mia?', "She's busy coding again."],
    ['Fresh bread at the store!', "I'll buy some later."],
    ['Water bill is due soon.', 'Thanks for reminding me!'],
    ["How's your family?", 'All good, thank you!'],
    ['Heard about the new lab?', 'At the school? Cool!'],
  ],
  TownArea.busStation: [
    ['Is the next bus on time?', 'In ten minutes, I think.'],
    ['Where are you headed?', 'Visiting my family!'],
    ['Got your ticket?', 'Right here in my bag.'],
  ],
  TownArea.townHall: [
    ['The mayor is busy today.', 'Lots of papers to sign!'],
    ['Fiesta is next month!', "I can't wait!"],
    ['Did you file the permit?', 'Yes, this morning.'],
  ],
  TownArea.airport: [
    ['What time is your flight?', 'Three o\'clock.'],
    ['First time flying?', "Yes! I'm a bit nervous."],
    ['Need help with your bags?', 'Yes, thank you!'],
    ['Is the terminal open?', 'Yes, go on in!'],
  ],
  TownArea.clinic: [
    ['How are you feeling?', 'Much better, thanks.'],
    ['Time for your check-up.', 'Okay, coming!'],
  ],
  TownArea.library: [
    ['Shh... this is a library.', 'Oops, sorry!'],
    ['Found a good book?', 'Yes, about robots!'],
  ],
  TownArea.store: [
    ['Any fresh eggs today?', 'Yes, near the counter.'],
    ['Rice went up again.', 'Oh no, really?'],
  ],
  TownArea.hotel: [
    ['Nice hotel, isn\'t it?', 'Very comfy beds!'],
    ['Checking out today?', 'Tomorrow morning.'],
  ],
  TownArea.waterStation: [
    ['Long line today, huh?', "It's the due date."],
    ['How much is your bill?', 'Less than last month!'],
  ],
  TownArea.busTerminal: [
    ['Where are you going?', 'Back to the province!'],
    ['Is the bus late again?', 'Only ten minutes.'],
  ],
  TownArea.airportTerminal: [
    ['Which gate is our flight?', 'Gate 2, I think.'],
    ['Did you check in?', 'Yes, seat 12A!'],
  ],
};

/// Small talk when a teacher or guard is in it; they speak first.
const townStaffChats = [
  ['Good morning! Ready?', 'Good morning po!'],
  ["Don't forget your homework.", "I won't po!"],
  ["Walk, don't run, okay?", 'Sorry po!'],
  ["How's your project?", 'It works now!', 'Great job!'],
  ['The lab opens after lunch.', 'Thank you po!'],
];

/// Things townsfolk say to themselves now and then.
const townSoloLines = <TownArea, List<String>>{
  TownArea.campus: ["Hmm, what's next?", 'So many lessons!', 'Where is my ID?'],
  TownArea.school: [
    'Is it recess yet?',
    'Hmm, my notes...',
    'Almost class time!',
  ],
  TownArea.town: ['What a nice day.', 'La la la~', 'Hmm...'],
  TownArea.busStation: ['Where is that bus?', 'Hmm...', 'Almost time!'],
  TownArea.townHall: ['So many papers...', 'What a nice day.', 'Hmm...'],
  TownArea.airport: [
    'Where is gate 2?',
    'Hmm, my ticket...',
    'So many planes!',
  ],
  TownArea.clinic: ['Hmm...', 'Feeling better.', 'Next patient!'],
  TownArea.library: ['Shh...', 'Hmm, this one!', 'Page 42...'],
  TownArea.store: ['Eggs, rice, milk...', 'Hmm, so cheap!', 'What else?'],
  TownArea.hotel: ['Nice place.', 'Hmm, room 204...', 'So comfy!'],
  TownArea.waterStation: [
    'Long line...',
    'Hmm, my receipt.',
    'Almost my turn!',
  ],
  TownArea.busTerminal: [
    'Where is my ticket?',
    'Hmm, bus 7...',
    'Almost time!',
  ],
  TownArea.airportTerminal: ['Gate 2...', 'Hmm, my passport.', 'So exciting!'],
};
