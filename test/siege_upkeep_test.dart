import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'test_support.dart';

class _Laws extends MapView<Law, DeepAlignment> {
  _Laws(super.map);
  int reads = 0;
  @override
  DeepAlignment? operator [](Object? key) {
    reads++;
    return super[key];
  }
}

class _Roster extends ListBase<Creature> {
  _Roster(this.members);
  final List<Creature> members;
  int reads = 0;
  @override
  int get length => members.length;
  @override
  set length(int n) => members.length = n;
  @override
  Creature operator [](int index) {
    reads++;
    return members[index];
  }

  @override
  void operator []=(int index, Creature value) => members[index] = value;
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState();
  });

  test('daily upkeep reads four laws once and scans the team once', () async {
    final readings = _Laws(laws);
    politics.laws = readings;
    final roster = _Roster(List.generate(40, (_) => Creature()));
    gameState.lcs.pool = roster;
    await siegeCheck();
    expect((readings.reads, roster.reads), (4, roster.length));
  });

  test(
    'changes to the law apply to members without a base on the next day',
    () async {
      final person = Creature();
      pool.add(person);
      const cases = {
        Law.flagBurning: Crime.flagBurning,
        Law.drugs: Crime.drugDistribution,
        Law.immigration: Crime.illegalEntry,
        Law.freeSpeech: Crime.unlawfulSpeech,
      };
      for (final entry in cases.entries) {
        laws[entry.key] = DeepAlignment.archConservative;
        person.wantedForCrimes[entry.value] = 2;
      }
      person.wantedForCrimes[Crime.theft] = 1;
      await siegeCheck();
      for (final entry in cases.entries) {
        expect(person.wantedForCrimes[entry.value], 2);
        laws[entry.key] = DeepAlignment.eliteLiberal;
      }
      await siegeCheck();
      for (final crime in cases.values) {
        expect(person.wantedForCrimes[crime], 0);
      }
      expect(person.wantedForCrimes[Crime.theft], 1);
    },
  );
}
