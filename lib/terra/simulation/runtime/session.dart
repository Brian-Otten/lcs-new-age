// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// All effects at the boundary between the campaign and the host.
/// A terminal client can run the exact same game without Flutter or a browser.
abstract class SimulationHost {
  /// A headless host can inspect gamelog.txt. A browser without a log viewer
  /// only needs the message currently being assembled for the next prompt.
  bool get keepGameLog => true;
  void frame(Uint8List cells, int cursor);
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) =>
      frame(cells, cursor);
  Future<int> readKey();
  int poll() => -1;
  Future<void> persist(Map<String, Uint8List> snapshot);
  Future<void> sleep(Duration duration) => Future<void>.delayed(duration);
  void music(String? file) {}
  void volume(double value) {}
  void log(String message) {}
}

final class _Exit {
  const _Exit(this.code);
  final int code;
}

abstract class _Session {
  _Session(
    this.host,
    this.content, {
    Map<String, Uint8List> restored = const {},
    this.initialSeed,
  }) : _files = Map.of(restored),
       _previous = Map.of(restored) {
    rng = CampaignRandom(initialSeed);
    music = _Soundtrack(this);
  }

  final SimulationHost host;
  final Map<String, Uint8List> content;
  final int? initialSeed;
  late CampaignRandom rng;
  late final _Soundtrack music;
  final screen = _Screen();
  late final gameLog = GameLog(keepHistory: host.keepGameLog);
  final xmlLog = GameLog(lineBreaks: 1);

  final Map<String, Uint8List> _files;
  Map<String, Uint8List> _previous;
  static const _persistent = {'saveTV3.0.dat', 'score.dat', 'TVRecord.txt'};
  bool _dirty = false;
  bool _started = false;
  final _builtins = <String, Weapon>{};
  Armor? _naked;
  late _Pictures bigLetters, newsTops, newsPic;

  /// Expose copies for headless tests and external campaign backups.
  Uint8List? readFile(String path) {
    final name = _basename(path);
    if (name == 'gamelog.txt') return _bytes(gameLog.text);
    if (name == 'xmllog') return _bytes(xmlLog.text);
    final data = _files[name] ?? content[name];
    return data == null ? null : Uint8List.fromList(data);
  }

  String _basename(String path) =>
      path.replaceFirst(RegExp(r'^(?:\./|/home/web_user/\.lcs/|/)'), '');

  String readText(String path) {
    final data = content[_basename(path)];
    if (data == null) {
      throw FormatException('Missing Terra Vitae data file $path.');
    }
    // Data in the original game uses one byte per character, including
    // CP437 names. Preserve bytes through XML and the 40705 save writer.
    return latin1.decode(data);
  }

  GameFile? openFile(String path, String mode) {
    final name = _basename(path);
    if (!_persistent.contains(name)) throw ArgumentError.value(path, 'path');
    if (mode.startsWith('r') && !_files.containsKey(name)) return null;
    // Opening the monthly record for append also creates it when a
    // standalone legacy campaign is imported without a companion record.
    if (mode.startsWith('a') && !_files.containsKey(name)) {
      _replace(name, Uint8List(0));
    }
    return GameFile(
      mode.startsWith('w') ? null : _files[name],
      (data) => _replace(name, data),
    );
  }

  void _replace(String name, Uint8List data) {
    _files[name] = data;
    _dirty = true;
  }

  void deleteFile(String path) {
    final name = _basename(path);
    if (_files.remove(name) != null) _dirty = true;
  }

  Future<void> checkpoint() async {
    if (!_dirty) return;
    if (_persistent.any((name) => !_sameBytes(_previous[name], _files[name]))) {
      final next = Map<String, Uint8List>.of(_files);
      // Do not resume a turn if the storage transaction was rejected.
      await host.persist(next);
      _previous = next;
    }
    _dirty = false;
  }

  Never endGame([int code = 0]) => throw _Exit(code);

  int pageUp = 91;
  int pageDown = 93;
  int move(int y, int x) => screen.move(y, x);
  int erase() => screen.erase();

  int addChar(int value, [GameLog? log]) {
    log?.record(String.fromCharCode(value & 255));
    return screen.add(value);
  }

  int charAt(int y, int x, int value, [GameLog? log]) {
    if (move(y, x) == ERR) return ERR;
    return addChar(value, log);
  }

  int addText(Object value, [GameLog? log]) {
    final text = value.toString();
    log?.record(text);
    int status = ERR;
    for (final byte in text.codeUnits) {
      status = screen.add(byte);
    }
    return status;
  }

  int textAt(int y, int x, Object value, [GameLog? log]) {
    if (move(y, x) == ERR) return ERR;
    return addText(value, log);
  }

  void setColor(
    int foreground,
    int background, [
    bool bright = false,
    bool blink = false,
  ]) {
    screen.foreground = (foreground & 7) + (bright ? 8 : 0);
    screen.background = (background & 7) + (blink ? 8 : 0);
  }

  // Choices are attached by the menu, never inferred from names, dialogue
  // or other player-controlled text. Clip to one row of the terminal.
  void markChoice(int y, int x, int width, int keyCode) {
    if (y < 0 || y >= _Screen.height || width <= 0) return;
    final start = x.clamp(0, _Screen.width);
    final end = (x + width).clamp(0, _Screen.width);
    if (start >= end) return;
    final offset = y * _Screen.width;
    final keys = screen.choices ??= Int16List(_Screen.width * _Screen.height);
    keys.fillRange(offset + start, offset + end, keyCode);
    screen.dirty = true;
  }

  int refresh() {
    if (screen.dirty || screen.cursor) {
      host.menuFrame(
        Uint8List.fromList(screen.cells),
        screen.cursor ? screen.y * _Screen.width + screen.x : -1,
        screen.cursor ? null : screen.choices,
      );
      screen.dirty = false;
    }
    return OK;
  }

  int showCursor(bool visible) {
    final old = screen.cursor;
    screen.cursor = visible;
    screen.dirty = true;
    return old ? 1 : 0;
  }

  int _pageKey(int c) => switch (c) {
    -61 => pageUp,
    -55 => pageDown,
    _ => c,
  };

  int translateKey(int code, {bool preserveCase = false}) {
    int c = switch (code) {
      -6 || 0x1fa => Key.num0,
      -50 || 0x1ce => 46,
      -53 || 0x1cb => 10,
      -47 || 0x1d1 => Key.plus,
      -48 || 0x1d0 => Key.minus,
      -49 || 0x1cf => 42,
      -54 || 0x1ca => 47,
      _ => code,
    };
    if (preserveCase) return c;
    if (pageUp == 46) {
      const azerty = {
        59: 46,
        58: 47,
        38: Key.num1,
        0x82: Key.num2,
        34: Key.num3,
        39: Key.num4,
        40: Key.num5,
        45: Key.num6,
        0x8a: Key.num7,
        95: Key.num8,
        0x87: Key.num9,
        0x85: Key.num0,
      };
      c = azerty[c] ?? c;
    }
    return lowerChar(c);
  }

  Future<int> _readRaw() async {
    refresh();
    await checkpoint();
    final key = await host.readKey();
    if (screen.choices != null) {
      screen.choices = null;
      screen.dirty = true;
    }
    return key;
  }

  Future<int> readKey() async => _pageKey(await _readRaw());

  int checkKey({bool preserveCase = false}) {
    var last = -1;
    while (true) {
      final code = host.poll();
      if (code == -1) return last;
      last = translateKey(_pageKey(code), preserveCase: preserveCase);
    }
  }

  Future<int> getKey() async {
    refresh();
    checkKey();
    return translateKey(await readKey());
  }

  Future<void> waitForContinue() async {
    while (true) {
      if (await getKey() == Key.c) return;
    }
  }

  Future<int> getKeyCaseSensitive() async {
    refresh();
    checkKey();
    return translateKey(await readKey(), preserveCase: true);
  }

  Future<void> enterName(
    int y,
    int x,
    FixedText out,
    int length,
    String fallback, {
    bool cancelOnEscape = false,
  }) async {
    if (length <= 0) return;
    refresh();
    showCursor(true);
    move(y, x);
    final bytes = <int>[];
    while (true) {
      final c = await _readRaw();
      if (cancelOnEscape && c == ESC) {
        showCursor(false);
        out.setText('');
        return;
      }
      if (c == 10 || c == Key.enter) break;
      if (c == Key.backspace || c == 127 || c == 263) {
        if (bytes.isNotEmpty) {
          bytes.removeLast();
          final index = x + bytes.length;
          final line = y + index ~/ _Screen.width;
          final column = index % _Screen.width;
          charAt(line, column, Key.space);
          move(line, column);
        }
      } else if (c >= 32 && c <= 255 && bytes.length < length - 1) {
        bytes.add(c);
        addChar(c);
      }
    }
    showCursor(false);
    final value = bytes.isEmpty ? fallback : String.fromCharCodes(bytes);
    out.setText(value.substring(0, math.min(value.length, length - 1)));
  }

  final _clock = Stopwatch()..start();
  int _deadline = 0;
  void alarmSet(int ms) =>
      _deadline = _clock.elapsedMilliseconds + math.max(0, ms);
  Future<void> alarmWait() {
    final left = _deadline - _clock.elapsedMilliseconds;
    _deadline = 0;
    return host.sleep(Duration(milliseconds: math.max(0, left)));
  }

  Future<void> pauseMs(int ms) {
    alarmSet(ms);
    refresh();
    return alarmWait();
  }

  int pickChar(Object text) {
    final value = text.toString();
    final index = rng.draw(value.length);
    return value.isEmpty ? 0 : value.codeUnitAt(index);
  }
}

bool _sameBytes(Uint8List? a, Uint8List? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Uint8List _bytes(String s) => Uint8List.fromList(s.codeUnits);

/// 80 by 25, three bytes per terminal cell, exactly as consumed by TerraConsole.
final class _Screen {
  _Screen() {
    erase();
  }

  static const width = 80;
  static const height = 25;
  final cells = Uint8List(width * height * 3);
  Int16List? choices;
  int x = 0, y = 0;
  int foreground = 7, background = 0;
  bool dirty = true, cursor = false;

  int erase() {
    choices = null;
    for (int i = 0; i < cells.length; i += 3) {
      cells[i] = Key.space;
      cells[i + 1] = COLOR_WHITE;
      cells[i + 2] = COLOR_BLACK;
    }
    x = y = 0;
    dirty = true;
    return OK;
  }

  int move(int row, int column) {
    if (row < 0 || column < 0 || row >= height || column >= width) return ERR;
    x = column;
    y = row;
    return OK;
  }

  int add(int byte) {
    choices?[y * width + x] = 0;
    final i = (y * width + x) * 3;
    cells[i] = byte;
    cells[i + 1] = foreground;
    cells[i + 2] = background;
    dirty = true;
    if (++x == width) {
      if (y == height - 1) {
        x = width - 1;
        return ERR;
      }
      x = 0;
      y++;
    }
    return OK;
  }
}

final class GameLog {
  GameLog({this.lineBreaks = 2, bool keepHistory = true})
    : _history = keepHistory ? StringBuffer() : null;
  final int lineBreaks;
  final _pending = StringBuffer();
  final StringBuffer? _history;
  String get text => _history?.toString() ?? '';
  void record(Object part) => _pending.write(part);
  bool hasMessage() => _pending.isNotEmpty;
  void newline() {
    _history?.writeln(_pending);
    _pending.clear();
  }

  void nextMessage() {
    if (_history != null) log(_pending.toString());
    _pending.clear();
  }

  bool log(String value) {
    if (_history == null) return true;
    _history.write(value);
    for (int i = 1; i <= lineBreaks; i++) {
      if (!value.endsWith('\n' * i)) _history.write('\n');
    }
    return true;
  }
}

/// Output becomes persistent only after the same boundaries as the original
/// campaign (flush or close followed by a checkpoint).
final class GameFile {
  GameFile(Uint8List? existing, this._commit) {
    if (existing != null) _buffer.add(existing);
  }

  final void Function(Uint8List) _commit;
  final _buffer = BytesBuilder(copy: false);
  bool _closed = false;
  int write(String text) {
    if (_closed) throw StateError('File already closed');
    _buffer.add(_bytes(text));
    return text.length;
  }

  void flush() {
    if (!_closed) _commit(_buffer.toBytes());
  }

  void close() {
    flush();
    _closed = true;
  }
}
