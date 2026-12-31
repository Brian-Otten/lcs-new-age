// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// A writable, null-terminated CP437 string. Some original records use
/// part of the same field for a marker followed by the name. A slice shares
/// that storage until it needs to grow past the end of the record.
final class FixedText {
  FixedText(int capacity) : bytes = Uint8List(capacity);
  FixedText._(this.bytes);
  FixedText.fromString(String text) : this._(_bytes('$text\x00'));
  FixedText.fromBytes(List<int> data, int capacity)
    : bytes = Uint8List(capacity) {
    bytes.setRange(0, math.min(capacity, data.length), data);
  }

  Uint8List bytes;
  int get length {
    final n = bytes.indexOf(0);
    return n == -1 ? bytes.length : n;
  }

  int operator [](int index) => bytes[index].toSigned(8);
  void operator []=(int index, int value) {
    bytes[index] = value;
  }

  FixedText copy() => FixedText._(Uint8List.fromList(bytes));
  FixedText slice(int start) =>
      FixedText._(Uint8List.sublistView(bytes, start));

  FixedText _write(int offset, Object value) {
    final text = value.toString();
    final end = offset + text.length;
    if (end >= bytes.length) {
      // A long generated caption must never overwrite the next field.
      final grown = Uint8List(math.max(end + 1, 2 * bytes.length));
      grown.setAll(0, bytes);
      bytes = grown;
    }
    bytes.setAll(offset, text.codeUnits);
    bytes[end] = 0;
    return this;
  }

  FixedText setText(Object value) => _write(0, value);
  FixedText append(Object value) => _write(length, value);

  FixedText setPadded(String value, int width) {
    final n = math.min(value.length, width);
    bytes.setRange(0, n, value.codeUnits);
    bytes.fillRange(n, width, 0);
    return this;
  }

  bool contains(String value) => toString().contains(value);
  @override
  String toString() => String.fromCharCodes(bytes, 0, length);
}

int lowerChar(int c) => c >= upperA && c <= upperZ ? c + 32 : c;
int upperChar(int c) => c >= Key.a && c <= Key.z ? c - 32 : c;

final _integerPrefix = RegExp(r'^\s*([+-]?\d+)');
int parseInt(String value) {
  final whole = int.tryParse(value);
  if (whole != null) return whole;
  final part = _integerPrefix.firstMatch(value);
  return part == null ? 0 : int.tryParse(part[1]!) ?? 0;
}

double parseDouble(String value) => double.tryParse(value) ?? 0;

int parseNumber(FixedText text, FixedText rest) {
  final value = text.toString();
  final match = _integerPrefix.firstMatch(value);
  rest.setText(value.substring(match?.end ?? 0));
  if (match == null) return 0;
  final number = match[1]!;
  final result =
      int.tryParse(number) ??
      (number.startsWith('-') ? -2147483648 : 2147483647);
  return result.clamp(-2147483648, 2147483647);
}

/// Terra Vitae's lobby and faction parsers use the newline as a delimiter.
Iterable<String> _dataLines(String data) sync* {
  int index = 0;
  while (index < data.length) {
    final end = data.indexOf('\n', index);
    final next = math.min(index + 8999, end < 0 ? data.length : end + 1);
    yield data.substring(index, next);
    index = next;
  }
}

int compareIgnoringCase(String a, String b) =>
    a.toLowerCase().compareTo(b.toLowerCase());

int comparePrefix(String a, String b, int limit) =>
    textSlice(a, 0, limit).compareTo(textSlice(b, 0, limit));

bool containsAny(Object text, String choices) {
  final value = text.toString();
  return choices.codeUnits.any(
    (code) => value.contains(String.fromCharCode(code)),
  );
}

String textSlice(String value, int start, int count) => value.substring(
  start,
  count < 0 ? value.length : math.min(value.length, start + count),
);

String resizeText(String value, int size, int padding) => value.length > size
    ? value.substring(0, size)
    : value.padRight(size, String.fromCharCode(padding));

final _format = RegExp(r'%(\d*)([dfcs%])');

/// Format specifiers used by the stock record, newspaper and console.
String formatText(String template, List<Object?> values) {
  var index = 0;
  return template.replaceAllMapped(_format, (match) {
    if (match[2] == '%') return '%';
    final value = values[index++];
    final text = switch (match[2]) {
      'c' => String.fromCharCode((value! as int) & 255),
      'f' => (value! as num).toStringAsFixed(6),
      'd' when value is bool => value ? '1' : '0',
      _ => value.toString(),
    };
    return text.padLeft(int.tryParse(match[1]!) ?? 0);
  });
}

const String ruinedName = 'Tattered Rags';
