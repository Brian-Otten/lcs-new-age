import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/solo_activities.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  Creature tailor() {
    final member = Creature()
      ..align = Alignment.liberal
      ..base = home
      ..location = home
      ..rawSkill[Skill.tailoring] = 10
      ..activity = Activity(
        ActivityType.makeClothing,
        idString: 'CLOTHING_CLOTHES',
      );
    pool.add(member);
    return member;
  }

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([SiteType.homelessEncampment]);
    home = sites.single..siege.activeSiegeType = SiegeType.police;
    ledger.forceSetFunds(100);
  });

  for (final lightsOff in [false, true]) {
    test(
      'a siege blocks buying missing cloth with lightsOff=$lightsOff',
      () async {
        home.siege.lightsOff = lightsOff;
        final member = tailor();
        await soloActivities(false);
        expect(member.activity.type, ActivityType.none);
        expect(home.loot, isEmpty);
        expect(ledger.funds, 100);
      },
    );
  }

  test('cut power blocks sewing even when cloth is available', () async {
    home.siege.lightsOff = true;
    final cloth = Loot(LootTypeIds.recycledCloth);
    home.loot.add(cloth);
    final member = tailor();
    await soloActivities(false);
    expect(member.activity.type, ActivityType.none);
    expect(home.loot.single, same(cloth));
    expect(ledger.funds, 100);
  });

  test('only one tailor can use the last cloth during a siege', () async {
    home.loot.add(Loot(LootTypeIds.recycledCloth));
    tailor();
    final second = tailor();
    await soloActivities(false);
    expect(second.activity.type, ActivityType.none);
    expect(home.loot.single.typeName, 'CLOTHING_CLOTHES');
    expect(ledger.funds, 95);
  });

  test('normal supply purchases still work outside a siege', () async {
    home.siege.activeSiegeType = SiegeType.none;
    tailor();
    await soloActivities(false);
    expect(home.loot.single.typeName, 'CLOTHING_CLOTHES');
    expect(ledger.funds, 90);
  });
}
