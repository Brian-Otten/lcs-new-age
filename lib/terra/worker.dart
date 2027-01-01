/// Browser entry point for the same Dart campaign that runs in VM tests.
/// The worker owns the entire world. The UI only sends keys and receives
/// completed terminal frames, sound commands, and changes of session state.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:lcs_new_age/terra/simulation.dart';

@JS('runTerra')
external set _runTerra(JSFunction start);

@JS('Object.keys')
external JSArray<JSString> _keys(JSObject obj);

extension type _Bridge(JSObject _) implements JSObject {
  external JSNumber? get seed;
  external JSString? get preferences;
  external JSBoolean? get hasArchives;
  external JSNumber? get modCount;
  external JSFunction? get titleAction;
  external JSPromise<JSBoolean> savePreferences(String json);
  external void frame(JSUint8Array bytes, int position, JSInt16Array? choices);
  external JSPromise<JSNumber> read();
  external int poll();
  external JSPromise<JSAny?> persist(JSObject files);
  external JSPromise<JSAny?> sleep(int milliseconds);
  external void music(String? file);
  external void volume(double value);
  external void log(String message);
  external JSFunction? get inspect;
}

Map<String, Uint8List> _files(JSObject source) => {
  for (final key in _keys(source).toDart)
    key.toDart: source.getProperty<JSUint8Array>(key).toDart,
};

final class _WorkerHost extends SimulationHost {
  _WorkerHost(this.bridge);
  final _Bridge bridge;

  @override
  bool get keepGameLog => bridge.inspect != null;

  @override
  String get preferences => bridge.preferences?.toDart ?? '{}';

  @override
  bool get hasArchives => bridge.hasArchives?.toDart ?? false;

  @override
  int get modCount => bridge.modCount?.toDartInt ?? 0;

  @override
  void titleAction(String action, [String value = '']) =>
      bridge.titleAction?.callAsFunction(bridge, action.toJS, value.toJS);

  @override
  Future<bool> savePreferences(String json) async =>
      (await bridge.savePreferences(json).toDart).toDart;

  @override
  void frame(Uint8List cells, int cursor) => menuFrame(cells, cursor, null);

  @override
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) =>
      bridge.frame(cells.toJS, cursor, choices?.toJS);

  @override
  Future<int> readKey() async => (await bridge.read().toDart).toDartInt;

  @override
  int poll() => bridge.poll();

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {
    final files = JSObject();
    for (final entry in snapshot.entries) {
      files.setProperty(entry.key.toJS, entry.value.toJS);
    }
    await bridge.persist(files).toDart;
  }

  @override
  Future<void> sleep(Duration duration) async {
    await bridge.sleep(duration.inMilliseconds).toDart;
  }

  @override
  void music(String? file) => bridge.music(file);

  @override
  void volume(double value) => bridge.volume(value);

  @override
  void log(String message) => bridge.log(message);
}

Future<void> _play(JSObject input, JSObject restored, _Bridge bridge) async {
  final files = _files(input);
  final game = TerraSimulation(
    _WorkerHost(bridge),
    files,
    initialSeed: bridge.seed?.toDartInt,
    restored: _files(restored),
  );
  // The headless harness inspects the XML logs and injects edited map
  // layers between turns. The game worker does not install this callback.
  final inspect = bridge.inspect;
  if (inspect != null) {
    JSUint8Array? read(String path) => game.readFile(path)?.toJS;
    void replaceLayer(String path, JSUint8Array bytes) {
      if (!RegExp(r'^/?art/mapCSV_[\w .-]+\.csv$').hasMatch(path) ||
          path.contains('..')) {
        throw ArgumentError.value(path, 'path');
      }
      files[path.replaceFirst(RegExp(r'^/'), '')] = bytes.toDart;
    }

    inspect.callAsFunction(bridge, read.toJS, replaceLayer.toJS);
  }
  await game.run();
}

// Returning a diagnostic across the JS boundary also handles a rejected
// browser storage promise. Such a rejection can carry a native DOMException
// which cannot be re-boxed as a Dart exception by Future.toJS.
Future<JSString?> _session(
  JSObject files,
  JSObject saves,
  _Bridge bridge,
) async {
  try {
    await _play(files, saves, bridge);
    return null;
  } catch (error, stack) {
    if (error is FormatException) return error.message.toJS;
    bridge.log(stack.toString());
    return error.toString().toJS;
  }
}

void main() {
  _runTerra = ((JSObject files, JSObject saves, _Bridge bridge) => _session(
    files,
    saves,
    bridge,
  ).toJS).toJS;
}
