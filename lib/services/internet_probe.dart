/// Checks whether this device can really reach the internet (Firebase).
library;

export 'internet_probe_io.dart'
    if (dart.library.js_interop) 'internet_probe_web.dart';
