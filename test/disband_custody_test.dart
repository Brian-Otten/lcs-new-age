import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState()..disbanding = true;
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.homelessEncampment,
      SiteType.policeStation,
      SiteType.courthouse,
      SiteType.prison,
    ]);
  });

  test('a detainee without a home uses the local camp as a future base', () async {
    final member = Creature()
      ..align = Alignment.liberal
      ..location = sites.last
      ..sentence = 6
      ..hidingDaysLeft = -1;
    pool.add(member);
    await dispersalCheck();
    expect(member.base, same(sites.first));
    expect(member.location, same(sites.last));
  });

  for (final site in [
    SiteType.policeStation,
    SiteType.courthouse,
    SiteType.prison,
  ]) {
    test('disbanding and returning keeps a member at ${site.name}', () async {
      final custody = sites.firstWhere((s) => s.type == site);
      final leader = Creature()
        ..align = Alignment.liberal
        ..hidingDaysLeft = -1
        ..base = sites.first
        ..location = sites.first;
      final detainee = Creature()
        ..align = Alignment.liberal
        ..boss = leader
        ..hidingDaysLeft = -1
        ..base = sites.first
        ..location = custody;
      if (site == SiteType.prison) {
        detainee.sentence = 6;
      } else {
        detainee.wantedForCrimes[Crime.theft] = 1;
      }
      pool.addAll([leader, detainee]);
      await dispersalCheck();
      expect(leader.location, isNull);
      expect(detainee.site, same(custody));

      disbanding = false;
      await dispersalCheck();
      detainee.hidingDaysLeft = 0;
      moveSquadlessToBases();
      expect(leader.location, same(sites.first));
      expect(detainee.site, same(custody));
      expect(detainee.isActiveLiberal, isFalse);
      if (site == SiteType.prison) {
        expect(detainee.sentence, 6);
      } else {
        expect(detainee.wantedForCrimes[Crime.theft], 1);
      }
    });
  }
}
