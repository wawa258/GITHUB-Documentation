# CodeNect Prototype UI Gallery

These are screenshots rendered from the current Flutter UI components. Admin
screens use synthetic demonstration data; no real player account was used.
The town gameplay map is not included because the local capture renderer
showed a black world layer rather than a valid map screenshot.

## Figure 8. Player Sign-In

![Player sign-in screen](./screens/01-sign-in.png)

- **Purpose:** Let returning players sign in.
- **User action:** Enter an email and password, or choose Google or Facebook.
- **Expected response:** The app validates the input and signs the player in, or
  displays an error if sign-in cannot be completed.

## Figure 9. Create Account

![Create account screen](./screens/02-create-account.png)

- **Purpose:** Let a new player create an account.
- **User action:** Choose a sign-in method or enter an email and password.
- **Expected response:** The app creates the account and continues to player
  profile setup.

## Figure 10. Player Profile Setup

![Player profile setup screen](./screens/03-profile-setup.png)

- **Purpose:** Collect the player’s character name, full name, optional section,
  and character appearance.
- **User action:** Enter profile details, choose appearance options, and select
  **Start Adventure**.
- **Expected response:** The app validates and saves the profile, then opens the
  game.

## Figure 11. Privacy and Security Consent

![Privacy and security consent dialog](./screens/03a-privacy-consent.png)

- **Purpose:** Explain the game’s privacy and account-safety information before
  the player agrees.
- **User action:** Review the notice and choose **I Agree** or **Cancel**.
- **Expected response:** Agreement allows setup to continue; cancellation
  prevents the consent step from completing.

## Figure 12. Player Lobby

![Player lobby screen](./screens/04-player-lobby.png)

- **Purpose:** Show the player’s current level, points, and next mission.
- **User action:** Start the adventure or open a player section such as
  wardrobe or rankings.
- **Expected response:** The selected game or player page opens.

## Figure 13. Mission Selection

![Mission selection screen](./screens/05-mission-selection.png)

- **Purpose:** Show the available levels and the player’s current mission.
- **User action:** Select the current level and choose **Enter the Town**.
- **Expected response:** The game opens the town; locked levels cannot be
  started.

## Figure 14. NPC Dialogue

![NPC dialogue overlay](./screens/06-npc-dialogue.png)

- **Purpose:** Show story dialogue between the player and an NPC.
- **User action:** Tap the dialogue or press Space/Enter to continue; use Escape
  to close or pause as available.
- **Expected response:** The next dialogue line appears, or the dialogue ends
  and the game continues to the related task.

*This screenshot captures the dialogue component on its own. In gameplay, it
appears over the game world.*

## Figure 15. Drag the Answer Task

![Drag the Answer task screen](./screens/08-drag-the-answer.png)

- **Purpose:** Let the player complete missing parts of a C code file.
- **User action:** Drag or tap code chips into the numbered blanks and select
  **Check Answer**.
- **Expected response:** The app checks the completed code and shows explanatory
  feedback.

## Figure 16. Correct Answer Feedback

![Correct answer and explanation](./screens/08a-correct-answer.png)

- **Purpose:** Explain why a correct task answer works.
- **User action:** Review the completed code and explanation, then select
  **Done**.
- **Expected response:** The task is marked complete and the player receives
  task EXP.

## Figure 17. Incorrect Answer Feedback

![Incorrect answer and explanation](./screens/08b-incorrect-answer.png)

- **Purpose:** Explain why an answer is wrong and allow another try.
- **User action:** Review the explanation and select **Try Again**.
- **Expected response:** The task returns to an answerable state; the wrong
  answer is counted in progress and affects points according to the game rules.

## Figure 18. Predict the Output Task

![Predict the Output task screen](./screens/09-predict-the-output.png)

- **Purpose:** Let the player predict what a C code example prints.
- **User action:** Select an output choice and submit it.
- **Expected response:** The app checks the selected output and provides
  explanatory feedback.

## Figure 19. Find the Bug Task

![Find the Bug task screen](./screens/10-find-the-bug.png)

- **Purpose:** Let the player identify a faulty code line and its fix.
- **User action:** Select the suspected line, then choose a proposed fix.
- **Expected response:** The app explains whether the selected line and fix are
  correct.

## Figure 20. Level 1 Final Test

![Level 1 final test screen](./screens/11-level-one-final-test.png)

- **Purpose:** Let the player test the completed Level 1 program in the game’s
  simulated terminal.
- **User action:** Select **Run Program** and complete the checklist by entering
  the requested menu choices.
- **Expected response:** The test displays program output and records the
  checklist steps; completing the test finishes the level.

## Figure 21. Player Profile

![Player profile screen](./screens/12-player-profile.png)

- **Purpose:** Show the player’s character and a summary of their journey.
- **User action:** Review the profile and progress summary.
- **Expected response:** The screen shows the current level, completed tasks,
  and total points.

## Figure 22. Points

![Player points screen](./screens/13-points.png)

- **Purpose:** Explain the player’s points and how they were earned.
- **User action:** Review tutorial and level point totals.
- **Expected response:** The app displays the player’s points and level scoring
  information.

## Figure 23. Notifications

![Player notifications screen](./screens/14-notifications.png)

- **Purpose:** Show recent game and account activity messages.
- **User action:** Open the notification page and review the entries.
- **Expected response:** The app shows available notifications or an empty
  state when there are none.

## Figure 24. Settings

![Player settings screen](./screens/15-settings.png)

- **Purpose:** Provide access to account, privacy, and game settings.
- **User action:** Choose a settings option, review privacy information, or log
  out.
- **Expected response:** The chosen settings page or confirmation appears; log
  out returns the player to sign-in.

## Figure 25. Wardrobe

![Character wardrobe screen](./screens/16-wardrobe.png)

- **Purpose:** Let the player customize their character’s appearance.
- **User action:** Choose available skin, hair, and outfit options.
- **Expected response:** The preview updates to the selected look and the
  appearance can be saved.

## Figure 26. Player Rankings

![Player rankings screen](./screens/17-rankings.png)

- **Purpose:** Show players ranked by points.
- **User action:** Review the ranking list or filter it by section.
- **Expected response:** The list displays character names and ranking details
  for the selected section.

## Figure 27. Administrator Sign-In

![Administrator sign-in screen](./screens/18-admin-sign-in.png)

- **Purpose:** Provide sign-in to the separate administrator website.
- **User action:** Enter the administrator’s email and password.
- **Expected response:** Authorized administrator accounts proceed to the
  website; other accounts are denied access.

## Figure 28. Administrator Overview

![Administrator overview screen](./screens/19-admin-overview.png)

- **Purpose:** Summarize student progress and administrator actions.
- **User action:** Review the overview or open a section from the navigation.
- **Expected response:** The website displays the available student, progress,
  ranking, activity, report, and backup information.

## Figure 29. Administrator Student List

![Administrator student list](./screens/20-admin-student-list.png)

- **Purpose:** Let the administrator find and review student records.
- **User action:** Search for a student or filter the list by section.
- **Expected response:** The list updates to show matching student records.

## Figure 30. Administrator Student Progress

![Administrator student progress screen](./screens/21-admin-student-progress.png)

- **Purpose:** Show one student’s profile and progress through the levels and
  tasks.
- **User action:** Review task progress or select the available profile
  management action.
- **Expected response:** The website displays level status, task completion,
  attempts, and wrong-answer information.

## Figure 31. Administrator Activity

![Administrator activity screen](./screens/22-admin-activity.png)

- **Purpose:** Let the administrator review recorded activity.
- **User action:** Search or filter the activity list.
- **Expected response:** Matching activity entries appear, or the page shows an
  empty state.

## Figure 32. Administrator Problem Reports

![Administrator problem reports screen](./screens/23-admin-reports.png)

- **Purpose:** Let the administrator review reports submitted by players.
- **User action:** Review open or handled reports and update a report’s status
  when appropriate.
- **Expected response:** The website shows matching reports or an empty state.

## Figure 33. Administrator Backup and Restore

![Administrator backup and restore screen](./screens/24-admin-backup.png)

- **Purpose:** Allow the administrator to export a backup or restore data from a
  backup file.
- **User action:** Choose **Download Backup** or select a backup file to
  restore.
- **Expected response:** The website downloads the backup or displays its
  contents before restoring it.

