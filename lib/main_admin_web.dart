import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'web/admin_web_app.dart';

/// reCAPTCHA Enterprise site key registered for the web app in
/// Firebase console → App Check. Site keys are public by design.
const recaptchaEnterpriseSiteKey = '6LdnIUQuAAAAAFtXEkl9InyMZpWLPX65bu7592Y2';

/// The Codenect admin website. Build and publish it with:
///
///   flutter build web -t lib/main_admin_web.dart -o build/admin_web
///   firebase deploy --only hosting
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check proves requests come from this website, not a copied config.
  await FirebaseAppCheck.instance.activate(
    providerWeb: ReCaptchaEnterpriseProvider(recaptchaEnterpriseSiteKey),
  );
  runApp(AdminWebApp(backend: FirebaseAdminWebBackend()));
}
