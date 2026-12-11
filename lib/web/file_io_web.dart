import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [text] as a file named [fileName].
Future<void> downloadTextFile(String fileName, String text) async {
  final blob = web.Blob(
    [text.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body!.append(link);
  link.click();
  link.remove();
  web.URL.revokeObjectURL(url);
}

/// Lets the user pick a text file; returns its text, or null if cancelled.
Future<String?> pickTextFile({String accept = '.json'}) {
  final done = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept;
  input.onchange = ((web.Event _) {
    final file = input.files?.item(0);
    if (file == null) {
      done.complete(null);
      return;
    }
    file.text().toDart.then(
      (text) => done.complete(text.toDart),
      onError: done.completeError,
    );
  }).toJS;
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!done.isCompleted) done.complete(null);
    }).toJS,
  );
  input.click();
  return done.future;
}
