import 'dart:io';

/// Opens (and closes) a connection to Firebase's server: true when it works.
///
/// Being on Wi-Fi or mobile data is not enough (a Wi-Fi without internet,
/// a sign-in page, no signal), so this really connects.
Future<bool> canReachInternet({
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    final socket = await Socket.connect(
      'firestore.googleapis.com',
      443,
      timeout: timeout,
    );
    socket.destroy();
    return true;
  } on Object {
    return false;
  }
}
