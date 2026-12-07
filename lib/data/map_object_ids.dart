class MapNames {
  const MapNames._();

  static const tutorialRoom = 'room';
  static const town = 'town';
  static const miaRoom = 'room_1_task_1';
  static const schoolInterior = 'school_interior';
  static const clinic = 'Clinic_map';
  static const library = 'Library_map';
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
  static const schoolTeacherCharacter = 'Mr. Cruz';
  static const schoolTeacherLevel4Character = 'Ms. Santos';
  static const door1 = 'door_1';
  static const door2 = 'door_2';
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
}

enum MapTriggerAction {
  tutorialPc,
  tutorialExit,
  miaPc,
  miaNpc,
  schoolPc,
  schoolNpc,
  clinicPc,
  clinicNpc,
  townDoor,
  lockedDoor,
  miaExit,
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
    objectIds: <String>{MapObjectIds.spawnPoint, MapObjectIds.libraryExit},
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
    action: MapTriggerAction.lockedDoor,
    lockedMessage: 'This door is locked for now.',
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
