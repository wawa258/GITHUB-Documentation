/// In the browser the page itself came from the internet; Firebase reports
/// its own errors there.
Future<bool> canReachInternet({
  Duration timeout = const Duration(seconds: 5),
}) async => true;
