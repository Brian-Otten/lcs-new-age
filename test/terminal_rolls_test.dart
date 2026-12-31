import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/dice.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'y';
}

class _Hacker extends Fake implements Creature {
  _Hacker(this.score, {this.alive = true});

  final int score;
  @override
  final bool alive;
  int rolls = 0;
  int attempts = 0;
  int experience = 0;

  @override
  int skillRoll(
    Skill skill, {
    Dice dice = Dice.r2d6,
    bool take10 = false,
    bool healthMod = false,
    bool advantage = false,
  }) {
    expect(skill, Skill.computers);
    return rolls++ == 0 ? score : 0;
  }

  @override
  bool skillCheck(
    Skill skill,
    int difficulty, {
    bool take10 = false,
    bool healthMod = false,
  }) {
    expect(skill, Skill.computers);
    attempts++;
    return false;
  }

  @override
  void train(Skill skill, int experience) {
    expect(skill, Skill.computers);
    this.experience += experience;
  }
}

void main() {
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final previous = currentTile.special;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      currentTile.special = previous;
    });
    gameState = GameState();
    console = _Input();
    squads.add(Squad());
    activeSquad = squads.single;
    currentTile.special = TileSpecial.insuranceClaimsTerminal;
  });

  test(
    'each available hacker rolls once before the winner attempts the override',
    () async {
      final first = _Hacker(10);
      final best = _Hacker(20);
      final last = _Hacker(15);
      squad.addAll([first, best, last]);

      await specialInsuranceClaimsTerminal();

      expect([first.rolls, best.rolls, last.rolls], [1, 1, 1]);
      expect([first.attempts, best.attempts, last.attempts], [0, 1, 0]);
      expect([first.experience, best.experience, last.experience], [0, 20, 0]);
      expect(currentTile.special, TileSpecial.none);
    },
  );

  test('ties still favor the last eligible squad member', () async {
    final first = _Hacker(10);
    final last = _Hacker(10);
    final dead = _Hacker(20, alive: false);
    squad.addAll([first, last, dead]);

    await specialInsuranceClaimsTerminal();

    expect(dead.rolls, 0);
    expect([first.attempts, last.attempts, dead.attempts], [0, 1, 0]);
  });

  test('the terminal remains available if no one can operate it', () async {
    final dead = _Hacker(10, alive: false);
    squad.add(dead);

    await specialInsuranceClaimsTerminal();

    expect(dead.attempts, 0);
    expect(currentTile.special, TileSpecial.insuranceClaimsTerminal);
  });

  test('a lone hacker goes straight to the difficulty check', () async {
    final only = _Hacker(10);
    squad.add(only);

    await specialInsuranceClaimsTerminal();

    expect(only.rolls, 0);
    expect(only.attempts, 1);
    expect(only.experience, 20);
  });
}
