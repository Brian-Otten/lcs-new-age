import 'dart:collection';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _CountingRoster extends ListBase<Creature> {
  _CountingRoster(this.members);
  final List<Creature> members;
  int reads = 0;
  @override
  int get length => members.length;
  @override
  set length(int value) => members.length = value;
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
  setUp(() => gameState = GameState());

  test(
    'direct reports roll in pool order without one scan per member',
    () async {
      final founder = Creature()..align = Alignment.liberal;
      final members = List.generate(
        40,
        (_) => Creature()
          ..align = Alignment.liberal
          ..boss = founder
          ..hidingDaysLeft = -1,
      );
      final roster = _CountingRoster([founder, ...members]);
      gameState.lcs.pool = roster;
      reseedRNG(seed: 7);
      await dispersalCheck();
      expect(roster.reads, lessThan(10 * roster.length));
      final rng = Random(7);
      for (final member in members) {
        expect(member.hidingDaysLeft, rng.nextInt(10) + 3);
      }
      expect(nextRngSeed, rng.nextInt(0x7fffffff));
    },
  );

  test(
    'prison status reaches only direct reports and is refreshed each day',
    () async {
      final city = City('Test', 'T', '');
      cities.add(city);
      city.addDistrict('A', 'A').addSites([SiteType.prison]);
      final founder = Creature()
        ..align = Alignment.liberal
        ..location = sites.single;
      final partner = Creature()
        ..align = Alignment.liberal
        ..boss = founder
        ..seduced = true;
      final next = Creature()
        ..align = Alignment.liberal
        ..boss = partner
        ..seduced = true;
      pool.addAll([founder, partner, next]);
      await dispersalCheck();
      expect(partner.juice, -1);
      expect(next.juice, 0);
      next.boss = founder;
      await dispersalCheck();
      expect(partner.juice, -2);
      expect(next.juice, -1);
    },
  );
}
