class MapNames {
  const MapNames._();

  static const tutorialRoom = 'room';
  static const town = 'town';
  static const miaRoom = 'room_1_task_1';
  static const schoolInterior = 'school_interior';
  static const clinic = 'Clinic_map';
  static const library = 'Library_map';
  static const store = 'Store_map';
  static const waterStation = 'water_station';
  static const airport = 'Airport_map';
  static const hotel = 'hotel_map';
  static const busStation = 'bus_station_sample_map';
  static const airportTerminal = 'Airport_inside_map';
  static const legacyMiaRoom = 'Room_1 for task 1';
}

class MapObjectIds {
  const MapObjectIds._();

  static const spawnPoint = 'spawn_point';
  static const miaRoomSpawn = 'player_spawn';
  static const townSpawn = 'player_spawn';
  static const tutorialPc = 'tutorial_PC';
  static const tutorialExit = 'exit_tutorial';
  static const miaPc = 'laptop_interact';
  static const miaNpc = 'mia_interact';
  static const miaExit = 'room_exit';
  static const schoolSpawn = 'spawn_point';
  static const schoolExit = 'exit_school';
  static const schoolTeacher1 = 'school_npc_teacher_1';
  static const schoolTeacher2 = 'school_npc_teacher_2';
  static const schoolPrincipal = 'school_npc_principal';
  static const schoolPc = 'Mr. Cruz PC';
  static const schoolPcLevel4 = 'Ms. Santos PC';
  static const schoolTeacherCharacter = 'Mr. Cruz';
  static const schoolTeacherLevel4Character = 'Ms. Santos';
  static const door1 = 'door_1';
  static const door2 = 'door_store';
  static const door3 = 'door_3';
  static const door4 = 'door_4';
  static const playerDoor = 'player_door';
  static const schoolDoor = 'school_door';
  static const libraryDoor = 'library_door';
  static const libraryExit = 'library_exit';
  static const clinicDoor = 'clinic_door';
  static const clinicExit = 'exit _door';
  static const clinicNpc = 'Mr.Cruz interact Area';
  static const clinicDoctorCharacter = 'Dr. Reyes';
  static const clinicComputer = 'computer';

  /// The exit door object every small interior map uses.
  static const interiorExit = 'exit _door';
  static const waterStationDoor = 'water_station_door';
  static const airportRoad = 'airport_map_road';
  static const waterStationSpawn = 'player_spawn_point';
  static const hotelDoor = 'hotel_door';
  static const airportTerminalDoor = 'airport_door';
  static const airportTownRoad = 'town_road';
  static const libraryPc = 'PC_interact for level 5';
  static const storePc = 'PC-interact_area';
  static const hotelPc = 'PC_interact_area';
  static const waterStationPc = 'PC_interact_area';
  static const libraryNpc = 'Mrs.Garcia_interact';
  static const waterStationNpc = 'interact_area for Mang_tony';
  static const waterStationNpcCharacter = 'Mang Tony';
  static const storeNpc = 'Aling Nena interact_area';
  static const storeNpcCharacter = 'Aling Nena';
  static const hotelNpc = ' Ms. Villanueva';
  static const busStationDoor = 'bus_station_door';
  static const busStationPc = 'PC_interact_area';
  static const busStationNpc = 'Mang Rodel';
  static const airportTerminalPc = 'PC_interact_area';
  static const airportTerminalNpc = 'Captain Lim';

  /// The boarding gate in the terminal: after the last level the player
  /// walks into it and the ending plays.
  static const endingDoor = 'DOOR-for the ending';
}

/// Computers whose task is not connected yet. They show a short message.
const idleComputerMessage = 'There is no task on this computer yet.';

enum MapTriggerAction {
  tutorialPc,
  tutorialExit,
  miaPc,
  miaNpc,
  schoolPc,
  schoolNpc,
  clinicPc,
  clinicNpc,
  buildingPc,
  buildingNpc,
  townDoor,
  lockedDoor,
  miaExit,

  /// The boarding gate that ends the game ([MapObjectIds.endingDoor]).
  endingDoor,

  /// A computer without a task yet: shows [MapTriggerDefinition.lockedMessage].
  idlePc,
}

class MapObjectMapDefinition {
  const MapObjectMapDefinition({
    required this.spawnObjectId,
    required this.objectIds,
  });

  final String spawnObjectId;
  final Set<String> objectIds;
}

class MapTriggerDefinition {
  const MapTriggerDefinition({
    required this.mapName,
    required this.objectId,
    required this.action,
    this.targetMap,
    this.targetSpawnObjectId,
    this.targetDoorId,
    this.lockedMessage,
  });

  final String mapName;
  final String objectId;
  final MapTriggerAction action;
  final String? targetMap;
  final String? targetSpawnObjectId;
  final String? targetDoorId;
  final String? lockedMessage;
}

const mapObjectMaps = <String, MapObjectMapDefinition>{
  MapNames.tutorialRoom: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.tutorialPc,
      MapObjectIds.tutorialExit,
    },
  ),
  MapNames.miaRoom: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.miaRoomSpawn,
    objectIds: <String>{
      MapObjectIds.miaRoomSpawn,
      MapObjectIds.miaPc,
      MapObjectIds.miaNpc,
      MapObjectIds.miaExit,
    },
  ),
  MapNames.schoolInterior: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.schoolSpawn,
    objectIds: <String>{
      MapObjectIds.schoolSpawn,
      MapObjectIds.schoolExit,
      MapObjectIds.schoolPc,
      MapObjectIds.schoolPcLevel4,
      MapObjectIds.schoolTeacherCharacter,
      MapObjectIds.schoolTeacherLevel4Character,
    },
  ),
  MapNames.clinic: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.clinicExit,
      MapObjectIds.clinicNpc,
      MapObjectIds.clinicDoctorCharacter,
      MapObjectIds.clinicComputer,
    },
  ),
  MapNames.library: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.libraryExit,
      MapObjectIds.libraryPc,
      MapObjectIds.libraryNpc,
    },
  ),
  MapNames.store: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.interiorExit,
      MapObjectIds.storePc,
      MapObjectIds.storeNpc,
      MapObjectIds.storeNpcCharacter,
    },
  ),
  MapNames.waterStation: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.waterStationSpawn,
    objectIds: <String>{
      MapObjectIds.waterStationSpawn,
      MapObjectIds.interiorExit,
      MapObjectIds.waterStationPc,
      MapObjectIds.waterStationNpc,
      MapObjectIds.waterStationNpcCharacter,
    },
  ),
  MapNames.hotel: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.interiorExit,
      MapObjectIds.hotelPc,
      MapObjectIds.hotelNpc,
    },
  ),
  MapNames.busStation: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.interiorExit,
      MapObjectIds.busStationPc,
      MapObjectIds.busStationNpc,
    },
  ),
  MapNames.airportTerminal: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.interiorExit,
      MapObjectIds.airportTerminalPc,
      MapObjectIds.airportTerminalNpc,
      MapObjectIds.endingDoor,
    },
  ),
  MapNames.airport: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.spawnPoint,
    objectIds: <String>{
      MapObjectIds.spawnPoint,
      MapObjectIds.hotelDoor,
      MapObjectIds.airportTerminalDoor,
      MapObjectIds.airportTownRoad,
    },
  ),
  MapNames.town: MapObjectMapDefinition(
    spawnObjectId: MapObjectIds.townSpawn,
    objectIds: <String>{
      MapObjectIds.townSpawn,
      MapObjectIds.door1,
      MapObjectIds.door2,
      MapObjectIds.door3,
      MapObjectIds.playerDoor,
      MapObjectIds.schoolDoor,
      MapObjectIds.libraryDoor,
      MapObjectIds.clinicDoor,
      MapObjectIds.waterStationDoor,
      MapObjectIds.airportRoad,
      MapObjectIds.busStationDoor,
    },
  ),
};

const mapTriggerRegistry = <MapTriggerDefinition>[
  MapTriggerDefinition(
    mapName: MapNames.tutorialRoom,
    objectId: MapObjectIds.tutorialPc,
    action: MapTriggerAction.tutorialPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.tutorialRoom,
    objectId: MapObjectIds.tutorialExit,
    action: MapTriggerAction.tutorialExit,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.door1,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.miaRoom,
    targetSpawnObjectId: MapObjectIds.miaRoomSpawn,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.door2,
    action: MapTriggerAction.lockedDoor,
    lockedMessage: 'This door is locked for now.',
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.door3,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.store,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.store,
    objectId: MapObjectIds.interiorExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.door3,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.waterStationDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.waterStation,
    targetSpawnObjectId: MapObjectIds.waterStationSpawn,
  ),
  MapTriggerDefinition(
    mapName: MapNames.waterStation,
    objectId: MapObjectIds.interiorExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.waterStationDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.airportRoad,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.airport,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airport,
    objectId: MapObjectIds.airportTownRoad,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.airportRoad,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airport,
    objectId: MapObjectIds.hotelDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.hotel,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.hotel,
    objectId: MapObjectIds.interiorExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.airport,
    targetDoorId: MapObjectIds.hotelDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airport,
    objectId: MapObjectIds.airportTerminalDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.airportTerminal,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airportTerminal,
    objectId: MapObjectIds.interiorExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.airport,
    targetDoorId: MapObjectIds.airportTerminalDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airportTerminal,
    objectId: MapObjectIds.endingDoor,
    action: MapTriggerAction.endingDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airportTerminal,
    objectId: MapObjectIds.airportTerminalPc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.airportTerminal,
    objectId: MapObjectIds.airportTerminalNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.busStationDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.busStation,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.busStation,
    objectId: MapObjectIds.interiorExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.busStationDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.busStation,
    objectId: MapObjectIds.busStationPc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.busStation,
    objectId: MapObjectIds.busStationNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.library,
    objectId: MapObjectIds.libraryPc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.library,
    objectId: MapObjectIds.libraryNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.store,
    objectId: MapObjectIds.storePc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.store,
    objectId: MapObjectIds.storeNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.waterStation,
    objectId: MapObjectIds.waterStationPc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.waterStation,
    objectId: MapObjectIds.waterStationNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.hotel,
    objectId: MapObjectIds.hotelPc,
    action: MapTriggerAction.buildingPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.hotel,
    objectId: MapObjectIds.hotelNpc,
    action: MapTriggerAction.buildingNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.playerDoor,
    action: MapTriggerAction.lockedDoor,
    lockedMessage: 'This door is locked for now.',
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.schoolDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.schoolInterior,
    targetSpawnObjectId: MapObjectIds.schoolSpawn,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.libraryDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.library,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.library,
    objectId: MapObjectIds.libraryExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.libraryDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.town,
    objectId: MapObjectIds.clinicDoor,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.clinic,
    targetSpawnObjectId: MapObjectIds.spawnPoint,
  ),
  MapTriggerDefinition(
    mapName: MapNames.clinic,
    objectId: MapObjectIds.clinicExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.clinicDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.miaRoom,
    objectId: MapObjectIds.miaPc,
    action: MapTriggerAction.miaPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.miaRoom,
    objectId: MapObjectIds.miaNpc,
    action: MapTriggerAction.miaNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.miaRoom,
    objectId: MapObjectIds.miaExit,
    action: MapTriggerAction.miaExit,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.door1,
  ),
  MapTriggerDefinition(
    mapName: MapNames.schoolInterior,
    objectId: MapObjectIds.schoolExit,
    action: MapTriggerAction.townDoor,
    targetMap: MapNames.town,
    targetDoorId: MapObjectIds.schoolDoor,
  ),
  MapTriggerDefinition(
    mapName: MapNames.schoolInterior,
    objectId: MapObjectIds.schoolPc,
    action: MapTriggerAction.schoolPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.schoolInterior,
    objectId: MapObjectIds.schoolPcLevel4,
    action: MapTriggerAction.schoolPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.schoolInterior,
    objectId: MapObjectIds.schoolTeacherCharacter,
    action: MapTriggerAction.schoolNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.schoolInterior,
    objectId: MapObjectIds.schoolTeacherLevel4Character,
    action: MapTriggerAction.schoolNpc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.clinic,
    objectId: MapObjectIds.clinicComputer,
    action: MapTriggerAction.clinicPc,
  ),
  MapTriggerDefinition(
    mapName: MapNames.clinic,
    objectId: MapObjectIds.clinicNpc,
    action: MapTriggerAction.clinicNpc,
  ),
];

String tiledMapFileName(String mapName) => mapName == MapNames.town
    ? 'town_new.tmx'
    : mapName.endsWith('.tmx')
    ? mapName
    : '$mapName.tmx';
