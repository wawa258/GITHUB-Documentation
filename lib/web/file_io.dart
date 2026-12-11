/// Saving and opening backup files from the admin website.
///
/// Works in the browser; elsewhere (tests, phones) it reports that it is not
/// available.
library;

export 'file_io_stub.dart' if (dart.library.js_interop) 'file_io_web.dart';
