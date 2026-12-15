# Codenect database design (ERD)

Codenect keeps data in two places:

- **Cloud Firestore** is the online database. It holds accounts, each player's readable progress, the ranks, the activity log and problem reports. The administrator sees all of it on the admin website.
- **SQLite on the phone** is the offline database. It holds the game save, so a player who has signed in once can keep playing without internet.

When the phone is online, the two are synced. This happens when the player signs in, **while the player plays** (a few seconds after every save on the phone), after every game session, after a profile change, and again whenever the phone reconnects to the internet:

- `CloudSaveSyncService` uploads or downloads the whole SQLite save as `users/{uid}/gameSave/current`.
- `_PlayerGate._syncProgress` writes the readable progress (`users/{uid}.progress`) and the rank entry (`leaderboard/{uid}`).
- The live sync during play listens to `GameState.progressSaved` and runs 4 seconds after the last save (`liveSyncDelay` in `lib/login_page.dart`). To keep Firestore reads low, it skips the rank check, which reads up to 200 leaderboard documents.

## 1. Firestore (online)

```mermaid
erDiagram
    USER ||--o| GAME_SAVE : "has one"
    USER ||--o| GAME_PROGRESS : "has one (legacy lobby data)"
    USER ||--o{ ACTIVITY : "logs"
    USER ||--o{ REPORT : "sends"
    USER ||--o| LEADERBOARD_ENTRY : "is ranked as"
    USER ||--o| REMOVED_ACCOUNT : "may be"
    USER ||--o| ADMIN : "may be"
    ADMIN ||--o| BACKUP_LOG : "updates"

    USER {
        string uid PK "users/{uid} (Firebase Auth id)"
        map player "name, fullName, section, gender, skin, hairLength, hairColor, outfit"
        string playerName
        string email
        map progress "readable progress, see below"
        timestamp privacyAcceptedAt
        timestamp editedByAdminAt "set when the admin edits the profile"
    }
    ADMIN {
        string uid PK "admins/{uid}, made in the Firebase console only"
        string name
    }
    BACKUP_LOG {
        string id PK "adminMeta/backup"
        timestamp lastBackupAt "when the admin last downloaded a backup"
        int students
        int activity
        int reports
    }
    REMOVED_ACCOUNT {
        string uid PK "removedAccounts/{uid}, written by the admin"
        timestamp removedAt
    }
    GAME_SAVE {
        string id PK "users/{uid}/gameSave/current"
        string hash "detects changes for syncing"
        map data "every SQLite progress table, exported"
        int schema
        timestamp updatedAt
    }
    GAME_PROGRESS {
        string id PK "users/{uid}/gameProgress/current"
        int level
        int experience
        int points
        array completedQuestIds
    }
    ACTIVITY {
        string id PK "users/{uid}/activity/{auto}"
        string type "sign_in, level_complete, score_changed, rank_up, ..."
        string title
        string detail
        string platform
        timestamp createdAt
    }
    REPORT {
        string id PK "reports/{auto}"
        string userId FK
        string email
        string category
        string message
        string platform
        string status "new or done (set by the admin)"
        timestamp createdAt
        timestamp handledAt
    }
    LEADERBOARD_ENTRY {
        string uid PK "leaderboard/{uid}"
        string characterName "no real names shown to other players"
        string section
        int points
        int level
        int tasksDone
        int wrongAnswers "tie-break 1: fewer wins"
        int pointsReachedAt "ms since epoch; tie-break 2: earlier wins"
        timestamp updatedAt
    }
```

### The `progress` map on `users/{uid}`

You can read this in the Firebase console without opening the save file. It is made by `progressDocument()` in `lib/services/progress_cloud_service.dart`.

| Field | Meaning |
|---|---|
| `level` | current level, 1 to 10 |
| `place` | building of the current level |
| `points`, `maxPoints` | points by `PointsRules` (`lib/data/points_rules.dart`): 100 for the tutorial, and 100 per finished level minus 10 per wrong answer in it (never below 0). `maxPoints` is 1,100 |
| `wrongAnswers` | wrong answers in all tasks (failed checks plus wrong lines tapped in find-the-bug tasks) |
| `exp` | 100 EXP per finished task |
| `tasksDone`, `totalTasks` | finished tasks out of all tasks |
| `levelsDone` | list of finished levels, e.g. `[1, 2, 3]` |
| `finalTestsPassed` | how many levels' final tests are passed |
| `gameFinished` | `true` once Level 10 is finished |
| `levels` | one entry per level (`"1"`…`"10"`): `place`, `done`, `available`, `tasksDone`, `totalTasks`, `score` |
| `tasks` | one entry per task: `level`, `task`, `place`, `status`, `done`, `score`, `attempts` |
| `story` | `tutorialCompleted`, `tutorialSkipped`, `busRideSeen`, `metMia`, `lastMap` |
| `journey` | `playSeconds`, `sessions`, `tilesWalked`, `doorsEntered`, `peopleTalkedTo`, `puzzlesOpened`, `lastMap`, `firstPlayedAt`, `lastPlayedAt`, `gameFinished`, `gameFinishedAt`, `endingWatched` (dates as ISO-8601 text) |
| `updatedAt` | when the phone last synced |

The admin website shows `story` and `journey` in the **Journey** panel of each student's page, and counts `gameFinished` on the Overview ("Finished the game").

### Who can read and write (from `firestore.rules`)

| Path | Read | Write |
|---|---|---|
| `users/{uid}` (profile + `progress`) | owner, admin | owner (cannot set a `role`), admin |
| `users/{uid}/gameSave`, `gameProgress` | owner, admin | owner, admin |
| `users/{uid}/activity` | owner, admin (also across all players) | owner can add only, dated by the server (no edits; deleted only with the whole account), admin |
| `leaderboard/{uid}` | any signed-in player | owner, within limits (points 0–100000, level 1–10, tasks 0–200), admin |
| `removedAccounts/{uid}` | that player, admin | admin only, within 10 minutes of typing the password |
| `reports` | admin | any signed-in player can create. The admin can only change `status`. Nobody can delete. |
| `adminMeta/backup` | admin | admin |
| `adminLog/{auto}` | admin | admin can add only, under their own account. Nobody can edit or delete. |
| `admins/{uid}` | that admin | nobody (Firebase console only) |
| anything else | nobody | nobody |

A player listed in `removedAccounts` can no longer write anything.

## 2. SQLite on the phone (offline)

File: `codenect_game_progress.db`, managed by `OfflineGameProgressStore`, schema version 31. Every table is keyed by `user_id`, so several accounts can share a phone.

```mermaid
erDiagram
    ACCOUNT_CACHE ||--o{ ACTIVITY_LOG : "user_id"
    ACCOUNT_CACHE ||--o| GAME_FLOW_PROGRESS : "user_id"
    ACCOUNT_CACHE ||--o| TASK_PROGRESS : "user_id (Level 1)"
    ACCOUNT_CACHE ||--o| LEVEL_TWO_TASK_PROGRESS : "user_id"
    ACCOUNT_CACHE ||--o| LEVEL_THREE_TASK_PROGRESS : "user_id"
    ACCOUNT_CACHE ||--o| LEVEL_FOUR_TASK_PROGRESS : "user_id (tasks 1-5, one table each)"
    ACCOUNT_CACHE ||--o{ BUILDING_TASK_PROGRESS : "user_id (Levels 5-10)"
    ACCOUNT_CACHE ||--o| GAME_PROGRESS : "user_id"
    ACCOUNT_CACHE ||--o| PLAYER_JOURNEY : "user_id"

    ACCOUNT_CACHE {
        text user_id PK
        text email
        text player_json "character, so the game opens offline"
        text synced_hash "last save synced with the cloud"
        text signed_in_at
    }
    ACTIVITY_LOG {
        int id PK
        text user_id FK
        text type
        text title
        text detail
        text created_at
        int read "notification read flag"
    }
    GAME_FLOW_PROGRESS {
        text user_id PK
        int tutorial_completed
        int bus_video_seen
        int intro_dialogue_seen
        int tutorial_choice_made
        int tutorial_skipped
        text last_map_name
        text updated_at
    }
    TASK_PROGRESS {
        text user_id PK
        int completed
        int score
        int attempts
        int taskN_completed "tasks 2-5"
        int taskN_score
        int taskN_attempts
    }
    LEVEL_TWO_TASK_PROGRESS {
        text user_id PK
        int completed
        int test_completed
        int score
        int attempts
    }
    LEVEL_THREE_TASK_PROGRESS {
        text user_id PK
        int completed
        int test_completed
        int score
        int attempts
    }
    LEVEL_FOUR_TASK_PROGRESS {
        text user_id PK
        int completed
        int test_completed
        int score
        int attempts
    }
    BUILDING_TASK_PROGRESS {
        text user_id PK
        text puzzle_id PK "e.g. a Level 5-10 building task"
        int completed
        int intro_seen
        int test_completed
        int score
        int attempts
        int wrong_clicks
        text updated_at
    }
    PLAYER_JOURNEY {
        text user_id PK
        int play_seconds
        int sessions
        int tiles_walked
        int doors_entered
        int people_talked_to
        int puzzles_opened
        text last_map_name
        text first_played_at
        text last_played_at
        text game_finished_at "Level 10 done"
        int ending_watched "ending video watched to the end"
        text updated_at
    }
    APP_SETTINGS {
        text key PK "music_on, sound_on"
        text value
    }
    GAME_PROGRESS {
        text user_id PK
        int level
        int experience
        int points
        text completed_quest_ids
        text updated_at
    }
```

`activity_log`, `account_cache` and `app_settings` (this device's music and sound switches) stay on the phone and are never uploaded as part of the save. `player_journey` is part of the save. `JourneyTracker` (`lib/services/journey_tracker.dart`) writes it every 30 seconds of play and when the player leaves the game. Activity is sent separately to `users/{uid}/activity`.

## 3. How the game's numbers are worked out

The lobby and the ranks use the same numbers. `PlayerStatsService` reads them from the SQLite tables above.

| Shown as | Source |
|---|---|
| Level | the first level, 1 to 10, whose last task is not finished |
| Points | `PointsRules`, worked out again from the saved tasks each time, so an attempt is never counted twice |
| EXP | 100 per finished task |
| Ranks | `leaderboard/` (all players), sorted by points, then fewer wrong answers, then who reached those points first, then name |
