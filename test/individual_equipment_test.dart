import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async {
    if (keys.isEmpty) throw this;
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature first;
  late Creature second;
  late Squad original;
  late int nextId;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.base;
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    original = Squad();
    squads.add(original);
    Creature recruit() {
      final person = Creature()
        ..align = Alignment.liberal
        ..base = sites.first
        ..location = sites.first
        ..squad = original;
      pool.add(person);
      return person;
    }

    first = recruit();
    second = recruit();
    activeSquad = original;
    activeSquadMember = second;
    nextId = gameState.nextSquadId;
  });
  void checkContext() {
    expect(squads, [original]);
    expect(activeSquad, same(original));
    expect(activeSquadMember, same(second));
    expect(gameState.nextSquadId, nextId);
  }

  test(
    'individual equipment uses the safehouse without consuming a squad ID',
    () async {
      sites.first.loot.add(Weapon('WEAPON_22_REVOLVER'));
      console = _Input(['a', 'Enter']);
      await equipLiberal(first);
      expect(first.weapon.typeName, 'WEAPON_22_REVOLVER');
      expect(sites.first.loot, isEmpty);
      expect(original.members, [first, second]);
      expect(first.squad, same(original));
      checkContext();
    },
  );

  test(
    'an interrupted equipment visit restores the squad and selected member',
    () async {
      final input = _Input([]);
      console = input;
      await expectLater(equipLiberal(first), throwsA(same(input)));
      expect(original.members, [first, second]);
      checkContext();
    },
  );

  test('a lone member returns to location view after equipment', () async {
    activeSquad = null;
    first.squad = null;
    console = _Input(['Enter']);
    await equipLiberal(first);
    expect(activeSquad, isNull);
    expect(first.squad, isNull);
    expect(squads, [original]);
    expect(gameState.nextSquadId, nextId);
  });
}
