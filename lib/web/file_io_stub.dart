/// Downloads [text] as a file named [fileName]. Browser only.
Future<void> downloadTextFile(String fileName, String text) async =>
    throw UnsupportedError('Downloading files works on the website only.');

/// Lets the user pick a text file; returns its text, or null if cancelled.
Future<String?> pickTextFile({String accept = '.json'}) async =>
    throw UnsupportedError('Opening files works on the website only.');
