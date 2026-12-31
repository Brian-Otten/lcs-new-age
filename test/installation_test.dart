import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/installation.dart';

void main() {
  test('each installation has a distinct database and preference prefix', () {
    final installs = [
      Installation(''),
      Installation('lab'),
      Installation('lab_two'),
      Installation('preview'),
    ];
    final databases = installs.map((p) => p.database).toSet();
    expect(databases, hasLength(installs.length));
    expect(databases, isNot(contains('lcs_new_age')));
    final prefixes = installs.map((p) => p.preferencePrefix);
    for (final prefix in prefixes) {
      expect(prefix.startsWith('flutter.'), isFalse);
      expect(prefixes.where((key) => key.startsWith(prefix)), [prefix]);
    }
    expect(
      installs.map((p) => p.exportPrefix).toSet(),
      hasLength(installs.length),
    );
  });

  test('a pack name has the same meaning on Windows and the web', () {
    for (final name in ['../bad', 'A', 'a/b', 'a.b', 'a:b', 'a\n', 'x' * 49]) {
      expect(() => Installation(name), throwsFormatException, reason: name);
    }
    expect(Installation('lab_v2-a').pack, 'lab_v2-a');
  });
}
