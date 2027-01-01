import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/dice.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/hostages/lovebomb.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = console;
    addTearDown(() {
      console = old;
      reseedRNG();
    });
    console = _AutoConsole();
    gameState = GameState();
  });

  for (final plan in [Technique.talk, Technique.props]) {
    for (final (outfit, deficit, succeeds) in [
      ('CLOTHING_NONE', 5, false),
      ('CLOTHING_LABCOAT', 5, true),
      ('CLOTHING_LABCOAT', 6, false),
      ('CLOTHING_DEATHSQUADUNIFORM', 7, true),
      ('CLOTHING_DEATHSQUADUNIFORM', 8, false),
    ]) {
      test('${plan.name}: $outfit at a $deficit point deficit', () async {
        final lead = Creature()..equippedClothing = Clothing(outfit);
        lead.rawSkill[Skill.psychology] = 5;
        final target = Creature()
          ..birthDate = DateTime(gameState.date.year - 30)
          ..juice = 0;
        target.rawAttributes[Attribute.wisdom] = 10;
        expect(target.attribute(Attribute.wisdom), 10);
        final session = InterrogationSession(target.id);
        session.techniques[plan] = true;

        // Match resistance to the unmodified roll. A +6 coat beats a
        // five-point deficit, but tying resistance still fails.
        reseedRNG(seed: 42);
        final roll = Dice.r2d6.roll();
        target.daysSinceJoined = 10;
        target.rawSkill[Skill.business] =
            roll + deficit + (plan == Technique.props ? 10 : 0);
        reseedRNG(seed: 42);
        await handleLoveBombing(session, lead, target, 2);

        expect(target.rawAttributes[Attribute.wisdom], succeeds ? 9 : 10);
      });
    }
  }
}
