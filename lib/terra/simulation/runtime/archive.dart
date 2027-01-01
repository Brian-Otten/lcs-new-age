// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// Binary primitives shared by the save and score files. A field in a
/// schema is visited once, in exactly the same order for reading and writing.
/// 3.0.2 used 32-bit longs, little endian, even in the browser edition.
final class _Archive {
  _Archive.read(Uint8List bytes)
    : reading = true,
      _data = ByteData.sublistView(bytes);
  _Archive.write() : reading = false, _data = ByteData(128 * 1024);

  final bool reading;
  ByteData _data;
  int _cursor = 0;

  Uint8List get bytes => Uint8List.sublistView(_data, 0, _cursor);
  int get remaining => _data.lengthInBytes - _cursor;

  int _reserve(int width) {
    if (width < 0 || (reading && width > remaining)) {
      throw const FormatException(
        'Incomplete campaign data. Restore a verified backup.',
      );
    }
    final start = _cursor;
    if (width > remaining) {
      final bigger = Uint8List(
        math.max(start + width, _data.lengthInBytes * 2),
      );
      bigger.setAll(0, bytes);
      _data = ByteData.sublistView(bigger);
    }
    _cursor += width;
    return start;
  }

  int i8([int v = 0]) {
    final p = _reserve(1);
    if (reading) return _data.getInt8(p);
    _data.setInt8(p, v);
    return v;
  }

  int i16([int v = 0]) {
    final p = _reserve(2);
    if (reading) return _data.getInt16(p, Endian.little);
    _data.setInt16(p, v, Endian.little);
    return v;
  }

  int i32([int v = 0]) {
    final p = _reserve(4);
    if (reading) return _data.getInt32(p, Endian.little);
    _data.setInt32(p, v, Endian.little);
    return v;
  }

  int u32([int v = 0]) {
    final p = _reserve(4);
    if (reading) return _data.getUint32(p, Endian.little);
    _data.setUint32(p, v, Endian.little);
    return v;
  }

  double f32([double v = 0]) {
    final p = _reserve(4);
    if (reading) return _data.getFloat32(p, Endian.little);
    _data.setFloat32(p, v, Endian.little);
    return v;
  }

  bool flag([bool v = false]) => i8(v ? 1 : 0) != 0;

  void pad(int length) {
    _reserve(length);
  }

  void ints(List<int> data, {int width = 4, bool unsigned = false}) {
    final visit = switch (width) {
      1 => i8,
      2 => i16,
      _ => unsigned ? u32 : i32,
    };
    for (int i = 0; i < data.length; i++) {
      data[i] = visit(data[i]);
    }
  }

  void text(
    FixedText data,
    int width, {
    bool terminate = false,
    bool trim = false,
  }) {
    final offset = _reserve(width);
    final buffer = Uint8List.sublistView(_data, offset, offset + width);
    if (reading) {
      if (data.bytes.length < width) data.bytes = Uint8List(width);
      data.bytes.setRange(0, width, buffer);
      if (data.bytes.length > width) data.bytes[width] = 0;
    } else {
      final length = math.min(width, trim ? data.length : data.bytes.length);
      buffer.setRange(0, length, data.bytes);
      if (terminate) buffer[width - 1] = 0;
    }
  }

  String readXml() => readString('XML');

  String readString(String field) {
    final length = i32();
    if (length < 0 || length > remaining) {
      throw FormatException(
        'Incomplete campaign $field. Restore a verified backup.',
      );
    }
    final offset = _reserve(length);
    return latin1.decode(Uint8List.sublistView(_data, offset, offset + length));
  }

  void writeXml(String text) => writeString(text);

  void writeString(String text) {
    final length = i32(text.length);
    final offset = _reserve(length);
    Uint8List.sublistView(
      _data,
      offset,
      offset + length,
    ).setAll(0, text.codeUnits);
  }

  /// Every serialized element has at least one 32-bit field. Check the
  /// count before allocating even if a restored file has the right version.
  int count(int size) {
    final n = i32(size);
    if (reading && (n < 0 || n > remaining ~/ 4)) {
      throw const FormatException(
        'Invalid campaign list length. Restore a verified backup.',
      );
    }
    return n;
  }

  void records<T>(List<T> list, T Function() create, void Function(T) visit) {
    final n = count(list.length);
    if (reading) {
      list.clear();
      for (int i = 0; i < n; i++) {
        final item = create();
        visit(item);
        list.add(item);
      }
    } else {
      for (final item in list) {
        visit(item);
      }
    }
  }

  void xmlList<T>(
    List<T> list,
    T Function(String) parse,
    String Function(T) serialize,
  ) {
    final n = count(list.length);
    if (reading) {
      list.clear();
      for (int i = 0; i < n; i++) {
        list.add(parse(readXml()));
      }
    } else {
      for (final item in list) {
        writeXml(serialize(item));
      }
    }
  }
}

extension _HighScoreStorage on TerraSimulation {
  void loadHighScores() {
    for (final score in scores) {
      score.valid = 0;
    }
    final file = _files['score.dat'];
    // A header and five 124-byte records. Ignore a damaged high-score
    // table without preventing players from opening a healthy campaign.
    if (file == null || file.length < 36 + 124 * SCORENUM) return;
    final io = _Archive.read(file);
    if (io.i32() < lowestloadscoreversion) return;
    _highScores(io);
  }

  void writeHighScores() {
    final io = _Archive.write();
    io.i32(version);
    _highScores(io);
    _replace('score.dat', io.bytes);
  }

  void _highScores(_Archive io) {
    ustatRecruits = io.i32(ustatRecruits);
    ustatDead = io.i32(ustatDead);
    ustatKills = io.i32(ustatKills);
    ustatKidnappings = io.i32(ustatKidnappings);
    ustatFunds = io.i32(ustatFunds);
    ustatSpent = io.i32(ustatSpent);
    ustatBuys = io.i32(ustatBuys);
    ustatBurns = io.i32(ustatBurns);
    for (final entry in scores) {
      entry.valid = io.i8(entry.valid);
      entry.endtype = io.i8(entry.endtype);
      io.text(entry.slogan, 80);
      io.pad(2);
      entry.month = io.i32(entry.month);
      entry.year = io.i32(entry.year);
      entry.statRecruits = io.i32(entry.statRecruits);
      entry.statKidnappings = io.i32(entry.statKidnappings);
      entry.statDead = io.i32(entry.statDead);
      entry.statKills = io.i32(entry.statKills);
      entry.statFunds = io.i32(entry.statFunds);
      entry.statSpent = io.i32(entry.statSpent);
      entry.statBuys = io.i32(entry.statBuys);
      entry.statBurns = io.i32(entry.statBurns);
    }
  }
}
