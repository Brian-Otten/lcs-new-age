import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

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
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
      SiteType.courthouse,
    ]);
  });

  test(
    'restore pool and prospect identities without replacing unlinked NPCs',
    () {
      final ceo = Creature()..id = uniqueCreatures.ceo.id;
      final president = Creature()..id = uniqueCreatures.president.id;
      final duplicate = Creature()..id = ceo.id;
      final unlinked = Creature();
      final cached = uniqueCreatures.siteCreatures(sites.last);
      cached['unlinked'] = unlinked;
      cached['linked'] = Creature()..id = ceo.id;
      pool.add(ceo);
      recruitmentSessions.addAll([
        RecruitmentSession(president),
        RecruitmentSession(duplicate),
      ]);

      uniqueCreatures.syncWithPool();

      expect(uniqueCreatures.ceo, same(ceo));
      expect(uniqueCreatures.president, same(president));
      expect(cached['unlinked'], same(unlinked));
      expect(cached['linked'], same(ceo));
    },
  );

  test('restoring many site characters scans the roster at most once', () {
    final members = List.generate(20, (_) => Creature());
    final roster = _CountingRoster(members);
    gameState.lcs.pool = roster;
    final cached = uniqueCreatures.siteCreatures(sites.last);
    for (final member in members) {
      cached[member.id.toString()] = Creature()..id = member.id;
    }

    uniqueCreatures.syncWithPool();

    expect(cached.values, orderedEquals(members));
    expect(roster.reads, lessThanOrEqualTo(members.length));
  });
}
