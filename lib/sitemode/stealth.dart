import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/conversion.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/difficulty.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/disguise_rules.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

export 'package:lcs_new_age/sitemode/disguise_rules.dart'
    show DisguiseQuality, disguiseQuality, disguisesite;

/* checks if your liberal activity is noticed */
Future<void> noticeCheck({
  int difficulty = Difficulty.average,
  Creature? exclude,
  bool includeModerates = true,
  bool includeLiberals = false,
}) async {
  if (siteAlarm) return;

  int sneak = -1;

  Creature? sneaker;
  for (Creature p in activeSquad!.livingMembers) {
    int take10 = p.skillRoll(Skill.stealth, take10: true);
    if (sneaker == null || take10 < sneak) {
      sneak = take10;
      sneaker = p;
    }
  }
  if (sneaker == null) return;
  for (Creature e in encounter) {
    if (e.align == Alignment.liberal && !includeLiberals) continue;
    if (e.align == Alignment.moderate && !includeModerates) continue;
    //Prisoners shouldn't shout for help.
    if (e.name == "Prisoner" ||
        e == exclude ||
        sneaker.skillCheck(Skill.stealth, difficulty)) {
      continue;
    } else {
      clearMessageArea();

      mvaddstrc(9, 1, red, "${e.name} observes your Liberal activity ");
      move(10, 1);
      if (e.align == Alignment.conservative) {
        addstr("and lets forth a piercing Conservative alarm cry!");
      } else {
        addstr("and shouts for help!");
      }

      siteAlarm = true;

      await getKey();

      break;
    }
  }
}

/* checks if your liberal behavior/attack alienates anyone */
Future<bool> alienationCheck(bool evenIfNoWitnesses) async {
  if (activeSiteUnderSiege || activeSite?.controller == SiteController.ccs) {
    return false;
  }

  bool alienate = false;
  bool alienatebig = false;

  SiteAlienation oldSiteAlienation = siteAlienated;

  List<Creature> noticer = [];
  for (Creature e in encounter) {
    // Prisoners should never be alienated by your crimes, as
    // they're happy to have you attacking their place of holding
    if (e.name == "Prisoner" || e.type.id == CreatureTypeIds.prisoner) continue;

    if (e.alive &&
        (e.align == Alignment.moderate || e.align == Alignment.liberal)) {
      noticer.add(e);
    }
  }

  if (noticer.isNotEmpty || evenIfNoWitnesses) {
    for (Creature n in noticer) {
      if (n.align == Alignment.liberal) {
        alienatebig = true;
      } else {
        alienate = true;
      }
      conservatize(n);
      n.nonCombatant = true;
    }

    if (evenIfNoWitnesses) alienatebig = false;

    if (oldSiteAlienation.index < siteAlienated.index) {
      clearMessageArea();
      setColor(yellow);
      move(9, 1);
      if (siteAlienated == SiteAlienation.alienatedModerates) {
        addstr("We've alienated the masses here!");
      } else {
        addstr("We've alienated absolutely everyone here!");
      }

      siteAlarm = true;

      for (Creature e in encounter) {
        if (e.align != Alignment.conservative) {
          if (e.align == Alignment.moderate || alienatebig) {
            conservatize(e);
          }
        }
      }

      printEncounter();

      await getKey();
    }
  }

  return alienate;
}

/* checks if conservatives see through your disguise */
Future<void> disguisecheck(int timer) async {
  final rules = gameState.rules;
  WeaponCheckResult weapon = WeaponCheckResult.ok;
  DisguiseQuality disguise = DisguiseQuality.inconspicuous;
  int partysize = squad.length;
  Creature? squaddieThatBlewIt;
  bool forcecheck = false, spotted = false;
  //List<int> weaponar = [0];

  // Only start to penalize the player's disguise/stealth checks after the first turn.
  timer--;

  for (Creature c in squad) {
    if (c.indecent) forcecheck = true;
    WeaponCheckResult thisweapon = weaponCheck(c);
    if (thisweapon.index > weapon.index) weapon = thisweapon;
    DisguiseQuality thisdisguise = disguiseQuality(c);
    if (thisdisguise.index > disguise.index) disguise = thisdisguise;
  }

  // Nothing suspicious going on here
  if (!siteAlarm &&
      siteAlarmTimer != 0 &&
      timer == 0 &&
      weapon == WeaponCheckResult.ok &&
      disguise != DisguiseQuality.alarming &&
      disguise != DisguiseQuality.disturbing &&
      disguise != DisguiseQuality.unusual &&
      !forcecheck) {
    if ((!disguisesite(activeSite!.type) &&
            !levelMap[locx][locy][locz].restricted) ||
        disguise == DisguiseQuality.inconspicuous) {
      if (disguisesite(activeSite!.type) ||
          levelMap[locx][locy][locz].restricted) {
        for (Creature c in squad) {
          c.train(Skill.disguise, rules[Rule.uniformPractice]);
        }
      }
      return;
    }
  }

  bool noticed = false;
  List<Creature> noticer = [];
  for (Creature e in encounter) {
    if (e.type.id == CreatureTypeIds.prisoner || e.name == "Prisoner") continue;
    if (e.alive && e.isEnemy) {
      noticer.add(e);
    }
  }

  if (noticer.isNotEmpty) {
    Creature n;
    do {
      n = noticer.random;
      noticer.remove(n);

      int stealthDifficulty =
          n.type.seeThroughStealth + rules[Rule.enemyStealth];
      int disguiseDifficulty =
          n.type.seeThroughDisguise + rules[Rule.enemyDisguise];

      // Increase difficulty if Conservatives suspicious...
      if (siteAlarmTimer == 0) {
        stealthDifficulty += rules[Rule.suspicionPenalty];
        disguiseDifficulty += rules[Rule.suspicionPenalty];
      }
      // Sneaking with a party is hard
      stealthDifficulty += (partysize - 1) * rules[Rule.partyStealthPenalty];
      // Sneaking past a bloody scene with suspicious conservatives present
      // is also quite hard
      if (currentTile.megaBloody) {
        stealthDifficulty += rules[Rule.megaBloodyPenalty];
      } else if (currentTile.bloody) {
        stealthDifficulty += rules[Rule.bloodyPenalty];
      }

      // Make the attempt!
      for (Creature c in squad) {
        // Try to sneak.
        if (!spotted) {
          int result = c.skillRoll(Skill.stealth);
          result -= timer * rules[Rule.loiterPenalty];
          if (result < stealthDifficulty) spotted = true;
        }
      }

      List<Creature> spottedSquad = [];
      if (spotted) {
        spottedSquad = squad.where((c) {
          bool blewIt =
              weaponCheck(c) == WeaponCheckResult.suspicious &&
              !(politics.laws[Law.gunControl] ==
                  DeepAlignment.archConservative);

          int penalty = disguiseQuality(c).penalty;
          int result = c.skillRoll(Skill.disguise) + penalty;
          result -= timer * rules[Rule.loiterPenalty];
          if (result < disguiseDifficulty) blewIt = true;
          return blewIt;
        }).toList();
        if (spottedSquad.isNotEmpty) {
          squaddieThatBlewIt = spottedSquad.random;
          noticed = true;
        }

        if (noticed) break;
      }
    } while (noticer.isNotEmpty);

    // Give feedback on the Liberal Performance
    if (!spotted) {
      for (Creature c in squad) {
        c.train(Skill.stealth, rules[Rule.stealthPractice]);
      }

      if (timer == 0) {
        setColor(lightBlue);
        move(9, 1);

        if (partysize > 1) {
          addstr("The squad");
        } else {
          addstr(squad[0].name);
        }
        addstr(" fades into the shadows.");

        await getKey();
      }
    } else {
      for (Creature p in squad) {
        if (disguiseQuality(p).penalty > -50) {
          p.train(Skill.disguise, rules[Rule.disguisePractice]);
        }
      }

      if (squaddieThatBlewIt != null && oneIn(2)) {
        mvaddstrc(9, 1, yellow, squaddieThatBlewIt.name);
        addstr(
          [
            " coughs.",
            " accidentally mumbles the slogan.",
            " paces uneasily.",
            " stares at the Conservatives.",
            " laughs nervously.",
            " fidgets.",
            " whistles.",
            " mutters incomprehensibly.",
            " exhales loudly.",
            " comments loudly on the weather.",
          ].random,
        );

        await getKey();
      } else if (!noticed) {
        /*
        setColor(lightBlue);
        move(9, 1);

        if (partysize > 1) {
          addstr("The squad");
        } else {
          addstr(squad[0].name);
        }
        addstr(" acts natural.");

        await getKey();
        */
      }
    }

    if (!noticed) return;

    clearMessageArea();

    mvaddstrc(9, 1, red, n.name);
    if (siteAlarmTimer != 0 &&
        [
          WeaponCheckResult.ok,
          WeaponCheckResult.inCharacter,
        ].contains(weapon) &&
        disguise != DisguiseQuality.alarming &&
        !n.type.dog) {
      if (disguises.immediateAlarm(siteType) && currentTile.restricted) {
        siteAlarm = true;

        addstr(" shouts in alarm at the squad's Liberal Trespassing!");
      } else {
        addstr(" looks at the Squad suspiciously.");

        int time;

        time =
            rules[Rule.suspicionTime] +
            lcsRandom(rules[Rule.suspicionSpread] + 1) -
            n.attribute(Attribute.intelligence) -
            n.attribute(Attribute.wisdom);

        if (time < 1) time = 1;

        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        } else {
          final loss = rules[Rule.suspicionLoss];
          if (siteAlarmTimer > loss) siteAlarmTimer -= loss;
          if (siteAlarmTimer <= loss) siteAlarmTimer = 0;
        }
      }
    } else {
      if (weapon != WeaponCheckResult.ok &&
          weapon != WeaponCheckResult.inCharacter &&
          !n.type.dog &&
          !(politics.laws[Law.gunControl] == DeepAlignment.archConservative)) {
        addstr(" takes one look at the Squad's equipment");
      } else if (disguise == DisguiseQuality.alarming && !n.type.dog) {
        addstr(" takes one look at the Squad's equipment");
      } else {
        addstr(" looks at the Squad with Intolerance");
      }
      move(10, 1);
      if (n.type.dog) {
        addstr("and launches into angry Conservative barking!");
      } else if (n.align == Alignment.conservative) {
        addstr("and lets forth a piercing Conservative alarm cry!");
      } else {
        addstr("and shouts for help!");
      }

      siteAlarm = true;
    }

    await getKey();
  }
}

enum WeaponCheckResult { ok, inCharacter, suspicious }

WeaponCheckResult weaponCheck(Creature creature, {bool metalDetector = false}) {
  bool suspicious = creature.weapon.type.suspicious;
  bool concealed =
      creature.weaponIsConcealed ||
      (politics.laws[Law.gunControl] == DeepAlignment.archConservative &&
          creature.weapon.type.isAGun);
  bool inCharacter = creature.weaponIsInCharacter;
  if (disguiseQuality(creature).lowQuality) inCharacter = false;
  if (suspicious) {
    if (concealed && !metalDetector) {
      return WeaponCheckResult.ok;
    } else if (inCharacter) {
      return WeaponCheckResult.inCharacter;
    } else {
      return WeaponCheckResult.suspicious;
    }
  }
  return WeaponCheckResult.ok;
}
