import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

class _Weights extends MapView<int, num> {
  _Weights(super.map);
  int visits = 0;

  @override
  Iterable<MapEntry<int, num>> get entries sync* {
    for (final entry in super.entries) {
      visits++;
      yield entry;
    }
  }

  @override
  Iterable<num> get values sync* {
    for (final value in super.values) {
      visits++;
      yield value;
    }
  }
}

void main() {
  test('a draw near the end does not restart the scan at every weight', () {
    final weights = _Weights({for (int i = 0; i < 50; i++) i: i == 49 ? 1 : 0});
    expect(lcsRandomWeighted(weights), 49);
    expect(weights.visits, lessThanOrEqualTo(2 * weights.length));
  });

  test('fractional weights preserve insertion order and seeded draws', () {
    final weights = {'b': 0.25, 'c': 0, 'a': 1.5, 'd': 0.25};
    reseedRNG(seed: 14);
    final expected = List.generate(200, (_) {
      final roll = lcsRandomDouble(2);
      return roll < 0.25 ? 'b' : (roll < 1.75 ? 'a' : 'd');
    });
    final next = nextRngSeed;
    reseedRNG(seed: 14);
    expect(List.generate(200, (_) => lcsRandomWeighted(weights)), expected);
    expect(nextRngSeed, next);
  });

  test('all zero weights return the first option without a draw', () {
    reseedRNG(seed: 9);
    final next = nextRngSeed;
    reseedRNG(seed: 9);
    expect(lcsRandomWeighted({'first': 0, 'second': 0}), 'first');
    expect(nextRngSeed, next);
  });
}
