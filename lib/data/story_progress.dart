import 'map_object_ids.dart';

/// One level of the story, and where in town it happens.
class StoryLevel {
  const StoryLevel({
    required this.number,
    required this.place,
    required this.goHint,
    this.available = true,
  });

  final int number;

  /// Where the level takes place, e.g. "Mia's House".
  final String place;

  /// What the quest journal tells the player to do in town.
  final String goHint;

  /// False for levels that are not in the game yet.
  final bool available;
}

/// The levels in the order they must be played, 1 to 10.
const storyLevels = [
  StoryLevel(
    number: 1,
    place: "Mia's House",
    goHint: "Find Mia's house in town and talk to Mia.",
  ),
  StoryLevel(
    number: 2,
    place: 'School',
    goHint: 'Go to the school on the campus and talk to Mr. Cruz.',
  ),
  StoryLevel(
    number: 3,
    place: 'Clinic',
    goHint: 'Go to the clinic on the campus and talk to Dr. Reyes.',
  ),
  StoryLevel(
    number: 4,
    place: 'School',
    goHint: 'Go back to the school and talk to Ms. Santos.',
  ),
  StoryLevel(
    number: 5,
    place: 'Library',
    goHint: 'Go to the library on the campus and talk to Mrs. Garcia.',
  ),
  StoryLevel(
    number: 6,
    place: 'Water Station',
    goHint: 'Go to the water station near the town hall and talk to Mang Tony.',
  ),
  StoryLevel(
    number: 7,
    place: 'Sari-Sari Store',
    goHint: 'Go to the sari-sari store and talk to Aling Nena.',
  ),
  StoryLevel(
    number: 8,
    place: 'Hotel',
    goHint:
        'Take the road south to the airport, enter the hotel and talk to '
        'Ms. Villanueva.',
  ),
  StoryLevel(
    number: 9,
    place: 'Bus Terminal',
    goHint: 'Go to the bus station north of the town and talk to Mang Rodel.',
  ),
  StoryLevel(
    number: 10,
    place: 'Airport',
    goHint:
        'Take the road south to the airport, enter the terminal and talk to '
        'Captain Lim.',
  ),
];

/// The level at which each door on the town (and airport) map opens. Doors
/// of a later level stay locked until every level before it is finished.
const storyDoorLevels = <String, int>{
  MapObjectIds.door1: 1,
  MapObjectIds.schoolDoor: 2,
  MapObjectIds.clinicDoor: 3,
  MapObjectIds.libraryDoor: 5,
  MapObjectIds.waterStationDoor: 6,
  MapObjectIds.door3: 7,
  MapObjectIds.airportRoad: 8,
  MapObjectIds.hotelDoor: 8,
  MapObjectIds.busStationDoor: 9,
  MapObjectIds.airportTerminalDoor: 10,
};

StoryLevel storyLevel(int number) =>
    storyLevels.firstWhere((level) => level.number == number);

/// The message on a door that is still locked, telling the player where to
/// go instead.
String lockedStoryDoorMessage({required int doorLevel, required int current}) {
  final place = storyLevel(doorLevel).place;
  final now = storyLevel(current);
  return '$place opens at Level $doorLevel. Finish Level $current first: '
      '${now.goHint}';
}
