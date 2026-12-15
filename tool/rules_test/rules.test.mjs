// Tests of firestore.rules, run in the Firestore emulator (never the live
// project). From this folder:  npm install && npm test
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, orderBy,
  query, serverTimestamp, setDoc, Timestamp, updateDoc, writeBatch, limit,
} from 'firebase/firestore';

const rulesFile =
  process.env.RULES_FILE ?? new URL('../../firestore.rules', import.meta.url);

let env;
const now = () => Math.floor(Date.now() / 1000);
const as = (uid, claims = {}) =>
  env.authenticatedContext(uid, { auth_time: now(), ...claims }).firestore();
const seed = (write) =>
  env.withSecurityRulesDisabled((ctx) => write(ctx.firestore()));

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-codenect',
    firestore: { rules: readFileSync(rulesFile, 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await seed((db) => setDoc(doc(db, 'admins/boss'), { name: 'Boss' }));
});

// ---- Exactly what the phone app writes -----------------------------------

const player = () => ({
  name: 'Ana', gender: 1, skin: 0, hairLength: 1, hairColor: 2, outfit: 3,
  fullName: 'Ana Santos', section: 'Rizal',
});
const progress = () => ({
  level: 2, place: 'School', points: 190, maxPoints: 1100, wrongAnswers: 1,
  exp: 60, tasksDone: 6, totalTasks: 50, levelsDone: [1], finalTestsPassed: 1,
  gameFinished: false,
  journey: {
    playSeconds: 60, sessions: 1, tilesWalked: 10, doorsEntered: 1,
    peopleTalkedTo: 1, puzzlesOpened: 1, lastMap: 'town',
    firstPlayedAt: '2026-12-01T00:00:00.000', gameFinishedAt: null,
    gameFinished: false, endingWatched: false,
  },
  story: {
    tutorialCompleted: true, tutorialSkipped: false, busRideSeen: true,
    metMia: true, lastMap: null,
  },
  levels: { 1: { place: 'Home', done: true, tasksDone: 5, score: 100 } },
  tasks: [{
    level: 1, task: 1, place: 'Home', status: 'done', done: true,
    attempts: 2, wrongAnswers: 1,
  }],
  updatedAt: serverTimestamp(),
});
const profile = () => ({
  player: player(), playerName: 'Ana', email: 'ana@school.ph',
  progress: progress(),
});
const signInProfile = () => ({
  providerIds: ['password'], lastLoginAt: serverTimestamp(),
  email: 'ana@school.ph', createdAt: serverTimestamp(),
  signedUpAt: serverTimestamp(),
});
const activity = () => ({
  type: 'sign_in', title: 'Signed in', detail: 'Opened on this device.',
  platform: 'android', createdAt: serverTimestamp(),
});
const rank = () => ({
  characterName: 'Ana', section: 'Rizal', points: 190, level: 2, tasksDone: 6,
  wrongAnswers: 1, pointsReachedAt: 1796000000000,
  updatedAt: serverTimestamp(),
});
const report = () => ({
  userId: 'ana', email: 'ana@school.ph', category: 'Bug or crash',
  message: 'The door in level 1 did not open.', platform: 'android',
  status: 'new', createdAt: serverTimestamp(),
});
const merge = { merge: true };

describe('the phone app can still save', () => {
  test('sign-in profile, then progress, then a profile edit', async () => {
    const ref = doc(as('ana'), 'users/ana');
    await assertSucceeds(setDoc(ref, signInProfile(), merge));
    await assertSucceeds(setDoc(ref, profile(), merge));
    await assertSucceeds(
      setDoc(ref, { player: player(), playerName: 'Ana' }, merge));
  });
  test('a profile the admin edited', async () => {
    await seed((db) => setDoc(doc(db, 'users/ana'), {
      ...profile(), editedByAdminAt: serverTimestamp(), editedByAdmin: 'boss',
    }));
    await assertSucceeds(setDoc(doc(as('ana'), 'users/ana'), profile(), merge));
  });
  test('an account without an email', async () => {
    const { email, ...rest } = profile();
    await assertSucceeds(setDoc(doc(as('ana'), 'users/ana'), rest, merge));
  });
  test('the full game save (JSON text)', async () => {
    await assertSucceeds(setDoc(doc(as('ana'), 'users/ana/gameSave/current'), {
      hash: 'abc-12', data: '{"tasks":[{"id":1}]}', schema: 1,
      updatedAt: serverTimestamp(),
    }));
  });
  test('quest progress', async () => {
    await assertSucceeds(setDoc(
      doc(as('ana'), 'users/ana/gameProgress/current'),
      { level: 1, experience: 10, points: 5, completedQuestIds: [1],
        updatedAt: serverTimestamp() }, merge));
  });
  test('activity, rank and a report', async () => {
    const db = as('ana');
    await assertSucceeds(setDoc(doc(db, 'users/ana/activity/a1'), activity()));
    await assertSucceeds(setDoc(doc(db, 'leaderboard/ana'), rank()));
    await assertSucceeds(setDoc(doc(db, 'reports/r1'), report()));
    const { email, ...noEmail } = report();
    await assertSucceeds(setDoc(doc(db, 'reports/r2'), noEmail));
  });
});

describe('a player cannot break the admin panel', () => {
  const bad = {
    'level as text': { progress: { ...progress(), level: 'two' } },
    'tasks as text': { progress: { ...progress(), tasks: 'x' } },
    'progress as text': { progress: 'x' },
    'player as text': { player: 'x' },
    'name as number': { player: { ...player(), name: 5 } },
    'full name as list': { player: { ...player(), fullName: [] } },
    'huge section': { player: { ...player(), section: 'x'.repeat(5000) } },
    'email as number': { email: 1 },
  };
  for (const [what, change] of Object.entries(bad)) {
    test(`profile: ${what}`, () => assertFails(
      setDoc(doc(as('ana'), 'users/ana'), { ...profile(), ...change })));
  }
  for (const key of ['type', 'detail', 'platform', 'title']) {
    test(`activity: ${key} as number`, () => assertFails(setDoc(
      doc(as('ana'), 'users/ana/activity/a1'), { ...activity(), [key]: 7 })));
  }
  for (const key of ['category', 'platform', 'email', 'createdAt']) {
    test(`report: ${key} as number`, () => assertFails(setDoc(
      doc(as('ana'), 'reports/r1'), { ...report(), [key]: 7 })));
  }
  test('report: already marked done, or with extra fields', async () => {
    const ref = doc(as('ana'), 'reports/r1');
    await assertFails(setDoc(ref, { ...report(), status: 'done' }));
    await assertFails(setDoc(ref, { ...report(), extra: 1 }));
  });
  for (const key of ['section', 'wrongAnswers', 'pointsReachedAt']) {
    test(`rank: ${key} as a map`, () => assertFails(setDoc(
      doc(as('ana'), 'leaderboard/ana'), { ...rank(), [key]: {} })));
  }
});

describe('activity history is a trustworthy record', () => {
  const old = Timestamp.fromDate(new Date('2020-01-01'));
  const future = Timestamp.fromDate(new Date('2099-01-01'));
  beforeEach(() => seed(async (db) => {
    await setDoc(doc(db, 'users/ana'), profile());
    await setDoc(doc(db, 'users/ana/activity/a1'), activity());
    await setDoc(doc(db, 'users/ana/activity/a2'), activity());
  }));
  test('dates cannot be chosen', async () => {
    const ref = doc(as('ana'), 'users/ana/activity/new');
    await assertFails(setDoc(ref, { ...activity(), createdAt: old }));
    await assertFails(setDoc(ref, { ...activity(), createdAt: future }));
    const { createdAt, ...undated } = activity();
    await assertFails(setDoc(ref, undated));
  });
  test('entries cannot be edited', () => assertFails(
    updateDoc(doc(as('ana'), 'users/ana/activity/a1'), { title: 'x' })));
  test('entries cannot be deleted', () => assertFails(
    deleteDoc(doc(as('ana'), 'users/ana/activity/a1'))));
  test('entries go together with the whole account', async () => {
    const db = as('ana');
    const batch = writeBatch(db);
    batch.delete(doc(db, 'users/ana'));
    batch.delete(doc(db, 'users/ana/activity/a1'));
    await assertSucceeds(batch.commit());
    // More entries than fit in one batch follow in the next.
    await assertSucceeds(deleteDoc(doc(db, 'users/ana/activity/a2')));
  });
  test('a full batch of 500 deletes is allowed', async () => {
    await seed(async (db) => {
      const b = writeBatch(db);
      for (let i = 0; i < 499; i++) {
        b.set(doc(db, `users/ana/activity/n${i}`), activity());
      }
      await b.commit();
    });
    const db = as('ana');
    const batch = writeBatch(db);
    batch.delete(doc(db, 'users/ana'));
    for (let i = 0; i < 499; i++) {
      batch.delete(doc(db, `users/ana/activity/n${i}`));
    }
    await assertSucceeds(batch.commit());
  });
});

describe('who can do what', () => {
  beforeEach(() => seed(async (db) => {
    await setDoc(doc(db, 'users/ben'), profile());
    await setDoc(doc(db, 'users/ben/activity/a1'), activity());
    await setDoc(doc(db, 'leaderboard/ben'), rank());
    await setDoc(doc(db, 'reports/r1'), report());
  }));
  test('nobody can make themselves admin', async () => {
    await assertFails(setDoc(doc(as('ana'), 'admins/ana'), { name: 'Ana' }));
    await assertFails(setDoc(doc(as('boss'), 'admins/ana'), { name: 'Ana' }));
  });
  test('players cannot touch others or admin data', async () => {
    const db = as('ana');
    await assertFails(getDoc(doc(db, 'users/ben')));
    await assertFails(setDoc(doc(db, 'users/ben'), profile()));
    await assertFails(deleteDoc(doc(db, 'users/ben')));
    await assertFails(getDocs(collection(db, 'users')));
    await assertFails(getDocs(collection(db, 'reports')));
    await assertFails(getDocs(collectionGroup(db, 'activity')));
    await assertFails(getDocs(collection(db, 'adminLog')));
    await assertFails(setDoc(doc(db, 'removedAccounts/ben'), { x: 1 }));
  });
  test('signed-out visitors see nothing', async () => {
    const db = env.unauthenticatedContext().firestore();
    for (const c of ['users', 'leaderboard', 'reports', 'admins', 'adminLog']) {
      await assertFails(getDocs(collection(db, c)));
    }
  });
  test('a removed player cannot write', async () => {
    await seed((db) => setDoc(doc(db, 'removedAccounts/ana'), { x: 1 }));
    await assertFails(setDoc(doc(as('ana'), 'users/ana'), profile()));
    await assertFails(setDoc(doc(as('ana'), 'leaderboard/ana'), rank()));
  });
  test('the admin loads the whole panel', async () => {
    const db = as('boss');
    await assertSucceeds(getDocs(collection(db, 'users')));
    await assertSucceeds(getDocs(query(collectionGroup(db, 'activity'),
      orderBy('createdAt', 'desc'), limit(200))));
    await assertSucceeds(getDocs(query(collection(db, 'reports'),
      orderBy('createdAt', 'desc'), limit(300))));
    await assertSucceeds(
      updateDoc(doc(db, 'reports/r1'), { status: 'done' }));
  });
  test('the admin restores a backup', async () => {
    const db = as('boss', { auth_time: now() - 3600 });
    const batch = writeBatch(db);
    batch.set(doc(db, 'users/ben'), profile(), merge);
    batch.set(doc(db, 'users/ben/activity/a1'), activity(), merge);
    batch.set(doc(db, 'leaderboard/ben'), rank(), merge);
    batch.set(doc(db, 'reports/r9'), report(), merge);
    await assertSucceeds(batch.commit());
  });
});

describe('admin actions', () => {
  const entry = (over = {}) => ({
    adminUid: 'boss', adminEmail: 'boss@school.ph', action: 'remove_student',
    targetUid: 'ben', detail: 'Ben', at: serverTimestamp(), ...over,
  });
  beforeEach(() => seed((db) => setDoc(doc(db, 'users/ben'), profile())));

  test('removing needs a recent password check', async () => {
    const stale = as('boss', { auth_time: now() - 3600 });
    await assertFails(setDoc(doc(stale, 'removedAccounts/ben'), { x: 1 }));
    await assertFails(deleteDoc(doc(stale, 'users/ben')));
    const fresh = as('boss');
    await assertSucceeds(setDoc(doc(fresh, 'removedAccounts/ben'), { x: 1 }));
    await assertSucceeds(deleteDoc(doc(fresh, 'users/ben')));
  });
  test('edits and removals are saved together with their log entry', async () => {
    const db = as('boss');
    const edit = writeBatch(db);
    edit.update(doc(db, 'users/ben'), {
      'player.name': 'Benny', playerName: 'Benny',
      editedByAdminAt: serverTimestamp(),
    });
    edit.set(doc(db, 'adminLog/e1'), entry({ action: 'edit_student' }));
    await assertSucceeds(edit.commit());
    const block = writeBatch(db);
    block.set(doc(db, 'removedAccounts/ben'), { removedAt: serverTimestamp() });
    block.set(doc(db, 'adminLog/e2'), entry());
    await assertSucceeds(block.commit());
  });
  test('the log says who did it and cannot be changed', async () => {
    const db = as('boss');
    await assertSucceeds(setDoc(doc(db, 'adminLog/l1'), entry()));
    await assertSucceeds(getDocs(collection(db, 'adminLog')));
    await assertFails(updateDoc(doc(db, 'adminLog/l1'), { detail: 'x' }));
    await assertFails(deleteDoc(doc(db, 'adminLog/l1')));
    await assertFails(
      setDoc(doc(db, 'adminLog/l2'), entry({ adminUid: 'other' })));
    await assertFails(setDoc(doc(db, 'adminLog/l3'),
      entry({ at: Timestamp.fromDate(new Date('2020-01-01')) })));
    await assertFails(setDoc(doc(as('ana'), 'adminLog/l4'),
      entry({ adminUid: 'ana' })));
  });
});
