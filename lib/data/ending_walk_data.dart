/// What happens around the end of the game: finding the boarding gate after
/// the last level, and walking around town once everything is finished.
library;

import 'l1_t1_dialogue.dart';
import 'map_object_ids.dart';

/// Shown on the boarding gate while Level 10 isn't finished.
const gateClosedMessage =
    "This is the boarding gate. It opens when you finish Captain Lim's tasks.";

/// Where to go after the last level, by map. The gold arrows on the floor
/// lead to the same place ([boardingRoute]).
const boardingHints = <String, String>{
  MapNames.airportTerminal:
      'Your plane is ready! Follow the gold arrows and walk into the '
      'boarding gate.',
  MapNames.airport:
      'Your plane is waiting. Follow the gold arrows into the terminal.',
  MapNames.town:
      'Your plane is waiting. Follow the gold arrows down the road to the '
      'airport.',
};
const boardingElsewhereHint =
    'Your plane is waiting at the airport. Follow the gold arrows outside.';

String boardingHintOn(String mapName) =>
    boardingHints[mapName] ?? boardingElsewhereHint;

const boardingGuideTitle = 'Board your plane';

/// The door on each map that brings the player closer to the boarding gate.
const boardingRoute = <String, String>{
  MapNames.airportTerminal: MapObjectIds.endingDoor,
  MapNames.airport: MapObjectIds.airportTerminalDoor,
  MapNames.town: MapObjectIds.airportRoad,
  MapNames.miaRoom: MapObjectIds.miaExit,
  MapNames.schoolInterior: MapObjectIds.schoolExit,
  MapNames.clinic: MapObjectIds.clinicExit,
  MapNames.library: MapObjectIds.libraryExit,
  MapNames.store: MapObjectIds.interiorExit,
  MapNames.waterStation: MapObjectIds.interiorExit,
  MapNames.hotel: MapObjectIds.interiorExit,
  MapNames.busStation: MapObjectIds.interiorExit,
};

// ------------------------------------------------- walking around, no tasks

const freeWalkHint = 'Free walk: go anywhere and talk to anyone.';
const freeWalkTitle = 'Free walk';
const freeWalkDescription =
    'You finished the game, so there are no more missions. Every door is '
    'open. Tap MENU to go back to the lobby.';
const freeWalkComputerMessage =
    'The program on this computer is finished. You wrote it!';
const freeWalkGateMessage = 'No flight today. Enjoy your walk around town!';

/// What the people you helped say when you visit them after the game.
const freeWalkTalk = <String, DialogueLine>{
  MapNames.miaRoom: DialogueLine(
    speaker: 'Mia',
    text:
        'You came back! My task list still works perfectly. I use it every '
        'single day.',
  ),
  MapNames.schoolInterior: DialogueLine(
    speaker: 'Ms. Santos',
    text:
        'Welcome back! Attendance and grades take minutes now, thanks to you.',
  ),
  MapNames.clinic: DialogueLine(
    speaker: 'Dr. Reyes',
    text:
        'Good to see you. The waiting room is calm and nobody is booked twice.',
  ),
  MapNames.library: DialogueLine(
    speaker: 'Mrs. Garcia',
    text: 'Every book is where it should be. Stay and read as long as you like.',
  ),
  MapNames.waterStation: DialogueLine(
    speaker: 'Mang Tony',
    text: 'The water bills are right every month now. Salamat, my friend!',
  ),
  MapNames.store: DialogueLine(
    speaker: 'Aling Nena',
    text: 'My shelves never run empty by surprise anymore. Come in, look around!',
  ),
  MapNames.hotel: DialogueLine(
    speaker: 'Ms. Villanueva',
    text: 'Welcome to the hotel. Your reservation program never double-books.',
  ),
  MapNames.busStation: DialogueLine(
    speaker: 'Mang Rodel',
    text: 'The seats are all in order and the buses leave on time. Safe travels!',
  ),
  MapNames.airportTerminal: DialogueLine(
    speaker: 'Captain Lim',
    text: 'There is our programmer! The skies are yours whenever you are ready.',
  ),
};
