import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/teaching.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _CountingSite extends Site {
  _CountingSite(super.type, [super.city, super.district]);
  int reads = 0;
  @override
  String get idString {
    reads++;
    return super.idString;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  test(
    'class enrollment checks a location once for the whole roster',
    () async {
      gameState = GameState();
      final city = City('Home', 'H', '');
      final away = City('Away', 'A', '');
      cities.addAll([city, away]);
      final district = city.addDistrict('A', 'A');
      final home = _CountingSite(SiteType.homelessEncampment, city, district);
      district.sites.add(home);
      district.addSites([SiteType.policeStation, SiteType.universityHospital]);
      final police = district.sites[1];
      final hospital = district.sites[2];
      Creature member(Location place) {
        final person = Creature()
          ..align = Alignment.liberal
          ..location = place;
        pool.add(person);
        return person;
      }

      final teacher = member(home)
        ..rawSkill[Skill.dodge] = 5
        ..activity = Activity(ActivityType.teachFighting);
      final enrolled = [
        for (var i = 0; i < 20; i++) member(home),
        member(city),
        member(district),
        member(police)..sleeperAgent = true,
      ];
      final excluded = [member(away), member(police), member(hospital)];
      ledger.forceSetFunds(100);
      expect(teacher.site, same(home));
      home.reads = 0;

      await doActivityTeach([teacher]);

      expect(home.reads, 1);
      expect(teacher.skillXP(Skill.teaching), enrolled.length);
      expect(
        enrolled.map((p) => p.skillXP(Skill.dodge)),
        everyElement(greaterThan(0)),
      );
      expect(excluded.map((p) => p.skillXP(Skill.dodge)), everyElement(0));
      expect(ledger.funds, 0);
    },
  );
}
