// Typing the password again must give the admin a token the rules accept.
// The admin website uses the same Firebase JavaScript SDK.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteApp, initializeApp } from 'firebase/app';
import {
  connectAuthEmulator, createUserWithEmailAndPassword, EmailAuthProvider,
  getAuth, reauthenticateWithCredential,
} from 'firebase/auth';
import {
  connectFirestoreEmulator, doc, getFirestore, setDoc, terminate,
} from 'firebase/firestore';

test('a password re-check renews auth_time and allows a removal', async () => {
  const projectId = 'demo-codenect-reauth';
  const env = await initializeTestEnvironment({
    projectId,
    firestore: {
      // A 2-second window here, so the test need not wait 10 minutes.
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url),
        'utf8').replace('< 600000', '< 2000'),
    },
  });
  const app = initializeApp({ projectId, apiKey: 'demo' });
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  const db = getFirestore(app);
  connectFirestoreEmulator(db, '127.0.0.1', 8080);
  const email = `boss${Date.now()}@school.ph`;
  const { user } =
    await createUserWithEmailAndPassword(auth, email, 'secret12');
  await env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), `admins/${user.uid}`), { name: 'Boss' }));

  await new Promise((done) => setTimeout(done, 3500));
  const remove = () => setDoc(doc(db, 'removedAccounts/ben'), { x: 1 });
  // A refreshed token alone does not help: it keeps the old sign-in time.
  await user.getIdToken(true);
  await assert.rejects(remove, { code: 'permission-denied' });
  await assert.rejects(reauthenticateWithCredential(
    user, EmailAuthProvider.credential(email, 'guess')));
  await assert.rejects(remove, { code: 'permission-denied' });

  await reauthenticateWithCredential(
    user, EmailAuthProvider.credential(email, 'secret12'));
  await user.getIdToken(true);
  await remove();

  await terminate(db);
  await deleteApp(app);
  await env.cleanup();
});
