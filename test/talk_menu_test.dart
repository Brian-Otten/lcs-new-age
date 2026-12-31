import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  final screens = <String>[];
  @override
  Future<String> getkey() async {
    screens.add(
      buffer
          .map((row) => row.map((cell) => cell.glyph).join())
          .join(' ')
          .replaceAll(RegExp(r'\s+'), ' '),
    );
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.site;
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.bank]);
    activeSite = sites.single;
  });

  for (final (type, controller, option, outcome) in [
    (
      CreatureTypeIds.landlord,
      SiteController.unaligned,
      'Rent a room',
      "I'd like to rent",
    ),
    (
      CreatureTypeIds.landlord,
      SiteController.lcs,
      'Stop renting a room',
      "I'd like to cancel",
    ),
    (
      CreatureTypeIds.merc,
      SiteController.unaligned,
      'Buy weapons',
      'I need a gun',
    ),
    (
      CreatureTypeIds.gangMember,
      SiteController.unaligned,
      'Buy weapons',
      'I need a gun',
    ),
    (
      CreatureTypeIds.bankTeller,
      SiteController.unaligned,
      'Rob the bank',
      'Quietly pass',
    ),
  ]) {
    test('D offers and performs $option for $type', () async {
      final teller = type == CreatureTypeIds.bankTeller;
      final input = _Input(teller ? ['d', 'c'] : ['d', ' ', ' ']);
      console = input;
      activeSite!.controller = controller;
      final speaker = Creature()..typeId = CreatureTypeIds.cop;
      await talkOutsideCombat(speaker, Creature()..typeId = type);
      expect(input.screens.first, contains('D - $option while naked.'));
      expect(input.screens[1], contains(outcome));
      expect(input.keys, isEmpty);
    });
  }

  test(
    'an unavailable option is ignored and scheduled commitments are displayed',
    () async {
      final input = _Input(['d', 'c']);
      console = input;
      activeSite!.controller = SiteController.ccs;
      final speaker = Creature()
        ..name = 'Sam'
        ..align = Alignment.liberal
        ..brainwashed = true;
      pool.add(speaker);
      recruitmentSessions.add(RecruitmentSession(Creature(), speaker));
      datingSessions.add(
        DatingSession(speaker.id, cities.single)
          ..dates.addAll([Creature(), Creature()]),
      );

      expect(
        await talkOutsideCombat(
          speaker,
          Creature()..typeId = CreatureTypeIds.landlord,
        ),
        isFalse,
      );

      expect(input.keys, isEmpty);
      final text = input.screens.first;
      expect(text, isNot(contains('D - ')));
      expect(
        text,
        contains(
          'Sam cannot manage any subordinates, but still has 1 meeting scheduled.',
        ),
      );
      expect(text, contains('and has 2 hot dates lined up.'));
    },
  );
}
