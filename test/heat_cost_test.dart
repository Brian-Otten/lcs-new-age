import 'dart:collection';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'test_support.dart';

class _Laws extends MapBase<Law, DeepAlignment> {
  final valuesByLaw = Map.of(laws);
  final reads = <Object?>[];
  @override
  DeepAlignment? operator [](Object? key) {
    reads.add(key);
    return valuesByLaw[key];
  }

  @override
  void operator []=(Law key, DeepAlignment value) => valuesByLaw[key] = value;
  @override
  void clear() => valuesByLaw.clear();
  @override
  Iterable<Law> get keys => valuesByLaw.keys;
  @override
  DeepAlignment? remove(Object? key) => valuesByLaw.remove(key);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final original = gameState;
    addTearDown(() => gameState = original);
    gameState = GameState();
  });

  test('heat only checks laws for outstanding offenses', () {
    final member = Creature()..heat = 3;
    final counted = _Laws();
    politics.laws = counted;
    for (int i = 0; i < 100; i++) {
      expect(member.heat, 3);
    }
    expect(counted.reads, isEmpty);
    member.wantedForCrimes[Crime.unlawfulSpeech] = 4;
    laws[Law.freeSpeech] = DeepAlignment.archConservative;
    expect(member.heat, 5);
    expect(counted.reads, [Law.freeSpeech]);
    laws[Law.freeSpeech] = DeepAlignment.liberal;
    expect(member.heat, 3);
    expect(counted.reads, [Law.freeSpeech, Law.freeSpeech]);
  });

  test('the heat floor follows each offense count and law change', () {
    final member = Creature();
    for (final (index, crime) in Crime.values.indexed) {
      member.wantedForCrimes[crime] = index % 4;
    }
    for (final policy in DeepAlignment.values) {
      laws[Law.flagBurning] = policy;
      laws[Law.freeSpeech] = policy;
      for (final stored in [0, 5, 100]) {
        member.heat = stored;
        final total = member.wantedForCrimes.entries.fold<int>(
          0,
          (sum, entry) => sum + crimeHeat(entry.key) * entry.value,
        );
        expect(member.heat, max(sqrt(total).ceil(), stored));
      }
    }
    member.heat = 0;
    member.wantedForCrimes = {Crime.treason: 1};
    expect(member.heat, 10);
    member.wantedForCrimes.clear();
    expect(member.heat, 0);
  });
}
