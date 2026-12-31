import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/inject_service_worker.dart';

void main() {
  test(
    'injection is repeatable and replaces only the two generated constants',
    () {
      final template = File('web/sw.js').readAsStringSync();
      for (final separator in ['\n', '\r\n']) {
        final code = template
            .replaceAll('\r\n', '\n')
            .replaceAll('\n', separator);
        const old = '{"old":"123"}';
        const next = '{"a":"341","nested/path":"af"}';
        final first = renderWorker(code, old, 'bad1');
        expect(first, contains("const VERSION = 'bad1';"));
        expect(first, contains('const RESOURCES = $old;'));
        expect(renderWorker(first, old, 'bad1'), first);
        final updated = renderWorker(first, next, 'cafe');
        expect(updated, renderWorker(code, next, 'cafe'));
        expect(updated, isNot(contains(old)));
        expect(updated, isNot(contains('bad1')));
      }
    },
  );

  test('reject an unknown script or a partially written worker', () {
    for (final script in [
      'void 0;',
      '$manifestPlaceholder\n',
      "const VERSION = '123';\n$manifestPlaceholder",
    ]) {
      expect(() => renderWorker(script, '{}', 'b'), throwsFormatException);
    }
  });
}
