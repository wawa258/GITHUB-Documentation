# Backup, recovery and admin setup

These steps are for the person who manages the Firebase project `codenect-mobile`. You need the [Firebase CLI](https://firebase.google.com/docs/cli), signed in with the project owner's account (`firebase login`).

The project is on the free **Spark** plan. Two things need the paid **Blaze** plan, and are marked below: automatic scheduled backups, and fully deleting a player's sign-in (Firebase Auth) account from the website.

## 1. Publish the security rules

The rules in `firestore.rules` protect every collection. Publish them after any change:

```sh
firebase deploy --only firestore:rules,firestore:indexes --project codenect-mobile
```

Test them first. This runs in the Firebase emulators on your computer and never touches the live project (it needs Node.js and Java):

```sh
cd tool/rules_test
npm install
npm test
```

To check that they are published, open Firebase console → Firestore Database → Rules. The rules should start with `rules_version = '2';` and include the `match /removedAccounts/{uid}` block.

## 2. The admin website

The administrator uses a website, not the phone app. If the admin account signs in on a phone, the app only shows the website link.

- Address: **https://codenect-mobile.web.app** (also `https://codenect-mobile.firebaseapp.com`)
- There is no sign-up. Only accounts listed in Firestore `admins/` can open the panel. Anyone else who signs in sees "Admin only".

**What the admin can do:**

| Tab | What it shows / does |
|---|---|
| Overview | number of players, players per level, top players, open reports, and a reminder when a backup is due |
| Students | every player, with search and a section filter. Opening a player shows their level, points, EXP, progress for each level, every task (status, score, attempts) and their activity history. **Edit** changes the character name, full name and section. **Remove** deletes the player's data and blocks the account. |
| Activity | sign-ins, progress and account changes from all players. The **Admin** filter shows what each administrator did. |
| Reports | problem and security reports from players; **Mark done** / **Reopen** |
| Backup | download a full backup file, or restore one |

**Sign-in protection:**

- The sign-in ends when the browser tab is closed, and after 15 minutes without mouse, touch or keyboard activity.
- Removing a student and restoring a backup ask for the password again. For removals the Firestore rules check this too: the password must have been typed in the last 10 minutes.
- Every edit, removal, backup download and restore is saved in `adminLog/` with the administrator's email and the time. Nobody can change or delete an entry.

**Build and publish the website** (Firebase Hosting). When both the rules and the website changed, publish the rules first (step 1), then the website straight after:

```sh
flutter build web -t lib/main_admin_web.dart -o build/admin_web --release
firebase deploy --only hosting --project codenect-mobile
```

**Security headers.** `firebase.json` sends a Content-Security-Policy and other security headers with every page. The policy allows three small inline scripts that the Firebase packages add, by their `sha256-` hashes. **After updating the Firebase packages**, test on a preview channel before going live:

```sh
firebase hosting:channel:deploy check --expires 1d --project codenect-mobile
```

Open the preview link in Chrome and look at the console (F12). Wait until it shows all three lines `Initializing Firebase firebase_core`, `firebase_firestore` and `firebase_auth`; each package adds its script only when it starts. If it says *"Executing inline script violates the following Content Security Policy directive"*, copy the `sha256-...` value it prints into `script-src` in `firebase.json` and deploy the preview again. When the console shows no violations, deploy live.

To try it on your computer first:

```sh
flutter run -d chrome -t lib/main_admin_web.dart
```

**Add another administrator** (Firebase console only):

1. Firebase console → Authentication → **Add user** with the person's email and a password.
2. Copy that account's **User UID**.
3. Firestore → collection `admins` → add a document whose ID is that UID, with a field `name` (string).
4. The person signs in on the website. The **Admin panel** opens.

**Removing a player.** Removing writes `removedAccounts/{uid}` first, then deletes the player's profile, progress, save, activity and rank. On their next online sign-in the phone shows "This account was removed by the Codenect admin." and forgets the offline copy. The rules stop a removed account from writing anything. The sign-in account itself stays in Firebase Authentication until you delete it there (Authentication → the user → Delete account), because deleting it from the website needs Cloud Functions (**Blaze**).

## 3. Backups

**From the website (works on the free plan).** Admin website → **Backup** → **Download backup** saves a `codenect-backup-YYYY-MM-DD.json` file with:

- every player's profile and progress, save, lobby data and activity
- the ranks
- problem reports

Keep the file somewhere safe, for example a private drive folder. Download a new one at least weekly, and before every update. The website records each download (`adminMeta/backup`) and shows **Last backup** on the Backup tab. When 7 days pass without a backup, the Overview shows a **Back up now** reminder.

**Automatic daily backups (Blaze plan).** After upgrading the project to Blaze, install the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) and run once:

```sh
gcloud config set project codenect-mobile
gcloud firestore backups schedules create --database='(default)' --recurrence=daily --retention=7d
gcloud firestore backups schedules create --database='(default)' --recurrence=weekly --day-of-week=SUN --retention=8w
```

## 4. Restore after a problem

**From a website backup file:** Admin website → **Backup** → **Restore from file**, choose the `.json` file and confirm. Documents in the file are written back (merged). Documents that are not in the file are left as they are.

**From a scheduled backup (Blaze):** a restore always goes into a **new** database, so the live game keeps running while you check it.

```sh
gcloud firestore backups list
gcloud firestore databases restore --source-backup=BACKUP_NAME --destination-database=restore-check
```

Check `restore-check` in the console, then copy the needed documents back into `(default)`.

**Players are also protected on their phones.** Each phone keeps its own SQLite copy of the player's save. If the cloud copy is lost, the next time that player opens the game online, the save and readable progress are uploaded again.

## 5. App Check

App Check makes Firebase check that requests come from the real Codenect app or website, not from someone who copied the project settings.

- **Website:** reCAPTCHA Enterprise, site key in `lib/main_admin_web.dart` (`recaptchaEnterpriseSiteKey`). The key allows `codenect-mobile.web.app` and `codenect-mobile.firebaseapp.com`. reCAPTCHA does not work on preview channel addresses unless you add them to the key.
- **Android app:** Play Integrity in release builds, the debug provider in debug builds (`lib/main.dart`, `_activateAppCheck`). Play Integrity only verifies apps **installed from Google Play**.

**Enforcement is off** (Firebase console → App Check → APIs). Only press **Enforce** for Cloud Firestore when:

1. the App Check chart shows nearly all requests as **verified**, and
2. players install the game from Google Play. A directly installed APK cannot pass Play Integrity, so its players would be locked out.

If you enforce and something breaks, press **Unenforce** on the same page; it takes effect within minutes.

## 6. Turn on Google and Facebook sign-in

In Firebase console → Authentication → Sign-in method:

- **Google**: enable it. For Android, add the app's SHA-1 and SHA-256 fingerprints under Project settings. Get them with:

  ```sh
  cd android && ./gradlew signingReport
  ```

  Then download the new `google-services.json`.
- **Facebook**: create an app at developers.facebook.com. Paste its App ID and App secret into Firebase. Then copy Firebase's OAuth redirect URI back into the Facebook app settings.

## 7. Review activity and reports

- **Score changes, level ups, sign-ins, profile changes**: admin website → Activity, or Firestore → `users/{uid}/activity`. Players can add entries but never edit, backdate or delete them (except by deleting their whole account). An entry is still what the player's app reported: points are worked out on the phone, so a modified app can report false progress.
- **Problem reports from players**: admin website → Reports, or Firestore → `reports`.

## 8. Security checklist before a release

- [ ] `flutter pub outdated`, then update packages that have security fixes.
- [ ] `flutter analyze` and `flutter test` pass.
- [ ] Rules tests pass (`npm test` in `tool/rules_test`).
- [ ] Rules deployed (step 1) and website deployed (step 2).
- [ ] A fresh backup downloaded (step 3).
- [ ] App Check chart checked (step 5); enforce only if the conditions there are met.
- [ ] Release build tested on a real phone: `flutter build apk --release`.
