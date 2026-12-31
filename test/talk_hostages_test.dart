import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/talk/talk_in_combat.dart';

import 'test_support.dart';

class _Negotiation extends Console {
  _Negotiation(String choice) : keys = ['b', ' ', ' ', choice, ' ', ' ', ' '];
  final List<String> keys;
  final lines = <String>[];

  @override
  Future<String> getkey() async => keys.removeAt(0);

  @override
  void addstr(String s, {String? mouseClickKey}) {
    lines.add(s);
    super.addstr(s, mouseClickKey: mouseClickKey);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature officer;
  late Creature speaker;
  late Creature other;
  late Creature firstHostage;
  late Creature secondHostage;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.site;
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    activeSite = sites.first;
    squads.add(Squad());
    activeSquad = squads.single;
    // Officers with 70 blood or less back off before the negotiation.
    // A randomly generated cop can have a maximum below that threshold.
    officer = Creature()
      ..typeId = CreatureTypeIds.cop
      ..align = Alignment.conservative
      ..rawAttributes[Attribute.strength] = 12
      ..rawAttributes[Attribute.wisdom] = 12
      ..blood = 100;
    encounter.add(officer);
    Creature carrier(Creature hostage) => Creature()
      ..squad = activeSquad
      ..align = Alignment.liberal
      ..equippedWeapon = Weapon('WEAPON_44_REVOLVER')
      ..prisoner = hostage;
    firstHostage = Creature()..align = Alignment.conservative;
    secondHostage = Creature()..align = Alignment.conservative;
    speaker = carrier(firstHostage);
    other = carrier(secondHostage);
  });

  test('an officer at 70 blood backs off without a negotiation', () async {
    final negotiation = _Negotiation('a');
    console = negotiation;
    officer.blood = 70;

    await talkInCombat(speaker, officer);

    expect(encounter, isEmpty);
    expect(negotiation.keys.first, 'a');
    expect(speaker.prisoner, same(firstHostage));
    expect(firstHostage.alive, isTrue);
    expect(other.prisoner, same(secondHostage));
    expect(stats.kills, 0);
  });

  for (final censored in [false, true]) {
    test('only the executed hostage dies (censorship: $censored)', () async {
      final negotiation = _Negotiation('a');
      console = negotiation;
      laws[Law.freeSpeech] = censored
          ? DeepAlignment.archConservative
          : DeepAlignment.liberal;

      await talkInCombat(speaker, officer);

      expect(firstHostage.alive, isFalse);
      expect(stats.kills, 1);
      expect(speaker.prisoner, isNull);
      expect(other.prisoner, same(secondHostage));
      expect(secondHostage.alive, isTrue);
      expect(negotiation.lines, contains(censored ? '"[No!] ' : '"Fuck! '));
    });
  }

  test(
    'trading releases living hostages and preserves bystanders and casualties',
    () async {
      console = _Negotiation('b');
      final bystander = Creature()..align = Alignment.liberal;
      final casualty = Creature()
        ..align = Alignment.conservative
        ..alive = false;
      encounter.addAll([bystander, casualty]);

      await talkInCombat(speaker, officer);

      expect(encounter, [bystander, casualty]);
      expect(speaker.prisoner, isNull);
      expect(other.prisoner, isNull);
      expect(firstHostage.alive, isTrue);
      expect(secondHostage.alive, isTrue);
      expect(stats.kills, 0);
    },
  );
}
