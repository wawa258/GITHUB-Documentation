// Reads single fields of records that players' phones wrote.
//
// A record can hold anything a modified app put there. These never throw, so
// one broken record cannot stop the admin website or the ranks from loading.

/// [value] if it is text (cut to [max] characters), else [or].
String textField(Object? value, {String or = '', int max = 1000}) {
  if (value is! String) return or;
  if (value.length <= max) return value;
  // Cut between characters, never inside an emoji.
  return String.fromCharCodes(value.runes.take(max));
}

/// [value] as a whole number, or null if it is not a (finite) number.
int? intField(Object? value) =>
    value is num && value.isFinite ? value.toInt() : null;

/// A time stored as milliseconds since 1970, or null if it is not one.
DateTime? millisField(Object? value) {
  final millis = intField(value);
  if (millis == null || millis.abs() > 8640000000000000) return null;
  return DateTime.fromMillisecondsSinceEpoch(millis);
}
