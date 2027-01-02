/* monthly - hold trial on a liberal */
import 'dart:math';

import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/criminal_code.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

enum TrialOutcome { retrial, acquittal, guilty, lenience }

Future<void> trial(Creature g) async {
  final rules = gameState.rules;
  TrialOutcome trialOutcome;

  // If their old base is no longer under LCS control, wander back to the
  // homeless camp instead.
  if (g.base?.controller != SiteController.lcs) {
    g.base = findSiteInSameCity(
      g.base?.city ?? g.site?.city,
      SiteType.homelessEncampment,
    );
  }

  erase();
  mvaddstrc(1, 1, white, g.name);
  addstr(" is standing trial.");
  await acknowledge();

  setColor(lightGray);
  int weakEvidencePenalty = 0;

  if (!g.isCriminal) {
    // Some token nothing charge
    final crime = criminalCode.fallback.random;
    criminalize(g, crime);
    weakEvidencePenalty = rules[Rule.weakEvidence];
  }

  int typenum = 0, scarefactor = 0;
  // *JDS* Scarefactor is the severity of the case against you; if you're a really
  // nasty person with a wide variety of major charges against you, then scarefactor
  // can get up there

  for (var c in g.wantedForCrimes.entries.where((e) => e.value > 0)) {
    typenum++;
    scarefactor += sqrt(crimeHeat(c.key) * c.value).round();
  }

  //CHECK FOR SLEEPERS
  Creature? sleeperjudge;
  Creature? sleeperlawyer;
  int maxsleeperskill = 0;
  for (Creature p in pool.where(
    (p) => p.alive && p.sleeperAgent && p.location?.city == g.location?.city,
  )) {
    if (p.type.id == CreatureTypeIds.conservativeJudge ||
        p.type.id == CreatureTypeIds.liberalJudge) {
      if (p.infiltration * 100 >= lcsRandom(100)) sleeperjudge = p;
    }
    if (p.type.id == CreatureTypeIds.lawyer) {
      if (p.skill(Skill.law) + p.skill(Skill.persuasion) >= maxsleeperskill) {
        sleeperlawyer = p;
        maxsleeperskill = p.skill(Skill.law) + p.skill(Skill.persuasion);
      }
    }
  }

  //STATE CHARGES
  setColor(lightGray);
  move(3, 1);
  if (sleeperjudge != null) {
    addstr(
      "Sleeper ${sleeperjudge.name} reads the charges, trying to hide a smile:",
    );
  } else {
    addstr("The judge reads the charges:");
  }

  String charges = "The defendant, ${g.properName}, is charged with ";

  Future<void> listCrime(Crime crime) async {
    typenum--;
    if (g.wantedForCrimes[crime]! > 0) {
      if (g.wantedForCrimes[crime]! > 1) {
        charges += "${g.wantedForCrimes[crime]!} counts of ";
      }
      charges += crime.chargedWith;
    }
    if (typenum > 1) charges += ", ";
    if (typenum == 1) charges += " and ";
    if (typenum == 0) charges += ".";
    setColor(red);
    addparagraph(5, 1, charges);
    await acknowledge();
  }

  for (var c in g.wantedForCrimes.entries.where((e) => e.value > 0)) {
    await listCrime(c.key);
  }

  int y = console.y - 1;

  if (g.confessions > 0) {
    move(y += 2, 1);
    if (g.confessions > 1) {
      if (sleeperjudge != null) {
        addstr(
          "The judge has blocked ${g.confessions} ex-LCS members from testifying against ${g.name}.",
        );
        g.confessions = 0;
      } else {
        addstr(
          "${g.confessions} former LCS members will testify against ${g.name}.",
        );
      }
    } else {
      if (sleeperjudge != null) {
        addstr(
          "The judge has blocked an ex-LCS member from testifying against ${g.name}.",
        );
        g.confessions = 0;
      } else {
        addstr("A former LCS member will testify against ${g.name}.");
      }
    }

    await acknowledge();
  }

  //CHOOSE DEFENSE
  mvaddstrc(y + 2, 1, lightGray, "How will you conduct the defense?");

  y += 4;
  addOptionText(y++, 1, "A", "A - Use a court-appointed attorney.");
  addOptionText(y++, 1, "B", "B - Defend self!");
  addOptionText(y++, 1, "C", "C - Plead guilty.");
  final attorneyFee = gameState.rules[Rule.attorneyFee];
  addOptionText(
    y++,
    1,
    "D",
    "D - Pay \$$attorneyFee to hire Elite Liberal Attorney ${uniqueCreatures.aceLiberalAttorney.name}",
    enabledWhen: ledger.funds >= attorneyFee,
  );
  if (sleeperlawyer != null) {
    addOptionText(
      y++,
      1,
      "E",
      "E - Accept sleeper ${sleeperlawyer.name}'s offer to assist pro bono",
    );
  }
  mvaddstrc(++y, 5, lightGray, "Your relevant skills if you defend yourself: ");
  mvaddstr(++y, 5, "Law: ${g.skill(Skill.law)}");
  mvaddstr(y, 25, "Persuasion: ${g.skill(Skill.persuasion)}");
  if (sleeperlawyer != null) {
    mvaddstr(++y, 5, "${sleeperlawyer.name}'s relevant skills: ");
    mvaddstr(++y, 5, "Law: ${sleeperlawyer.skill(Skill.law)}");
    mvaddstr(y, 25, "Persuasion: ${sleeperlawyer.skill(Skill.persuasion)}");
  }

  int defense;
  int c;
  String? attorneyname;
  while (true) {
    c = await getKey();
    if (c == Key.a) {
      defense = 0;
      break;
    }
    if (c == Key.b) {
      defense = 1;
      break;
    }
    if (c == Key.c) {
      defense = 2;
      break;
    }
    if (c == Key.d && ledger.funds >= attorneyFee) {
      ledger.subtractFunds(attorneyFee, Expense.legalFees);
      defense = 3;
      attorneyname = uniqueCreatures.aceLiberalAttorney.name;
      break;
    }
    if (c == Key.e && sleeperlawyer != null) {
      defense = 4;
      attorneyname = sleeperlawyer.name;
      break;
    }
  }

  //TRIAL
  if (defense != 2) {
    int prosecution = 0;
    erase();

    mvaddstrc(1, 1, white, g.name);
    addstr(" is standing trial.");

    //TRIAL MESSAGE
    mvaddstrc(3, 1, lightGray, "The trial proceeds.  Jury selection is first.");

    await acknowledge();

    //JURY MAKEUP MESSAGE
    setColor(lightGray);
    move(5, 1);
    int jury =
        lcsRandom(rules[Rule.juryRange] + 1) -
        (rules[Rule.juryMood] * politics.publicMood()) ~/
            100; // Political leanings of the population determine your jury
    if (sleeperjudge != null) jury -= rules[Rule.sleeperJudgeBias];
    if (defense == 3) // Hired ace attorney
    {
      if (!rules.chance(Rule.nemesisChance)) {
        addstr(
          "$attorneyname ensures the jury is stacked in ${g.name}'s favor!",
        );

        if (jury > 0) jury = 0;
        jury -= rules[Rule.aceBias];
      } else {
        setColor(red);
        addstr(
          "$attorneyname's CONSERVATIVE ARCH-NEMESIS will represent the prosecution!!!",
        );

        jury = 0;
        prosecution += rules[Rule.nemesisBonus]; // DUN DUN DUN!!
      }
    } else if (jury <= -29) {
      setColor(lightGreen);
      switch (lcsRandom(4)) {
        case 0:
          addstr("${g.name}'s best friend from childhood on the jury.");
        case 1:
          addstr("The jury is Flaming Liberal.");
        case 2:
          addstr("A few of the jurors are closet Socialists.");
        case 3:
          addstr(
            "One of the jurors flashes a SECRET LIBERAL HAND SIGNAL when no one is looking.",
          );
      }
    } else if (jury <= -15) {
      addstr("The jury is fairly Liberal.");
    } else if (jury < 15) {
      addstr("The jury is quite moderate.");
    } else if (jury < 29) {
      addstr("The jury is a bit Conservative.");
    } else {
      setColor(yellow);
      switch (lcsRandom(4)) {
        case 0:
          addstr(
            "Such a collection of Conservative jurors has never before been assembled.",
          );
        case 1:
          addstr("One of the accepted jurors is a Conservative activist.");
        case 2:
          addstr("A few of the jurors are members of the KKK.");
        case 3:
          addstr("The jury is frighteningly Conservative.");
      }
    }

    await acknowledge();

    //PROSECUTION MESSAGE
    // *JDS* The bigger your record, the stronger the evidence
    prosecution +=
        rules[Rule.evidenceBase] +
        lcsRandom(rules[Rule.evidenceSpread] + 1) +
        scarefactor +
        (rules[Rule.testimonyWeight] * g.confessions) -
        weakEvidencePenalty;
    if (sleeperjudge != null) prosecution >>= 1;
    if (defense == 3) prosecution -= rules[Rule.aceEvidence];

    setColor(lightGray);
    move(7, 1);

    if (prosecution <= 0) {
      addstr("The police seem to have confused ${g.name} with someone else.");
    } else if (prosecution <= 25) {
      addstr("The accusations against ${g.name} are largely baseless.");
    } else if (prosecution <= 50) {
      addstr("The prosecution's case seems pretty fragile.");
    } else if (prosecution <= 75) {
      addstr("The prosecution gives a standard presentation.");
    } else if (prosecution <= 125) {
      addstr("The prosecution's case is solid.");
    } else if (prosecution <= 175) {
      addstr("The prosecution makes an airtight case.");
    } else {
      addstr("The volume of evidence is overwhelming and incredibly damning.");
    }

    await acknowledge();

    jury += lcsRandom(prosecution ~/ 2 + 1) + prosecution ~/ 2;

    //DEFENSE MESSAGE
    setColor(lightGray);
    move(9, 1);

    int defensepower = 0;
    if (defense == 0 || defense == 3 || defense == 4) {
      if (defense == 0) {
        // Court-appointed attorney
        Creature attorney = Creature.fromId(CreatureTypeIds.lawyer);
        defensepower =
            lcsRandom(rules[Rule.lawyerRoll] + 1) +
            (attorney.skill(Skill.law) + attorney.skill(Skill.persuasion)) *
                rules[Rule.publicLawyerSkill];
      } else if (defense == 3) {
        // Ace Liberal attorney
        defensepower =
            lcsRandom(rules[Rule.lawyerRoll] + 1) + rules[Rule.aceLawyerSkill];
      } else if (defense == 4) {
        // Sleeper attorney
        defensepower =
            lcsRandom(rules[Rule.lawyerRoll] + 1) +
            (sleeperlawyer!.skill(Skill.law) +
                    sleeperlawyer.skill(Skill.persuasion)) *
                rules[Rule.sleeperLawyerSkill];
        sleeperlawyer.train(Skill.law, prosecution);
        sleeperlawyer.train(Skill.persuasion, prosecution);
      }

      if (defensepower <= 15) {
        addstr("The defense attorney rarely showed up.");
      } else if (defensepower <= 25) {
        addstr("The defense is pathetic.");
      } else if (defensepower <= 50) {
        addstr("The defense is lackluster.");
      } else if (defensepower <= 75) {
        addstr("Defense arguments are pretty good.");
      } else if (defensepower <= 100) {
        addstr("The defense is really slick.");
      } else if (defensepower <= 145) {
        if (prosecution < 100) {
          addstr("The defense makes the prosecution look like amateurs.");
        } else {
          addstr("The defense is extremely compelling.");
        }
      } else {
        if (prosecution < 100) {
          addstr(
            "$attorneyname's arguments make several of the jurors stand up ",
          );
          mvaddstr(
            10,
            1,
            "and shout \"NOT GUILTY!\" before deliberations even began.",
          );
          if (defense == 4) {
            addjuice(
              sleeperlawyer!,
              rules[Rule.legendLawJuice],
              rules[Rule.lawJuiceCap],
            );
          }
        } else {
          addstr(attorneyname!);
          addstr(" conducts an incredible defense.");
        }
      }
    }
    if (defense == 1) {
      // Self-defense; generally worse than a lawyer, but if you're a rockstar
      // maybe you can pull it off
      defensepower =
          (g.skill(Skill.persuasion) + g.skill(Skill.law)) *
              rules[Rule.defendantSkill] +
          lcsRandom(rules[Rule.defendantRoll] + 1);

      // Persuasion alone won't save you if you legally bungled it
      if (g.skill(Skill.law) < rules[Rule.selfLawNeed]) {
        defensepower -= rules[Rule.selfLawPenalty];
      }

      g.train(Skill.persuasion, prosecution);
      g.train(Skill.law, prosecution);

      addstr(g.name);
      if (defensepower <= 0) {
        addstr(" just makes ${g.gender.himselfHerself} look guilty.");
      } else if (defensepower <= 25) {
        addstr("'s case really sucks.");
      } else if (defensepower <= 50) {
        addstr(" does all right, but makes some mistakes.");
      } else if (defensepower <= 75) {
        addstr("'s arguments are pretty good.");
      } else if (defensepower <= 100) {
        addstr(" works the jury very well.");
      } else if (defensepower <= 150) {
        addstr(" makes a very powerful case.");
      } else {
        addstr(" has the jury, judge, and prosecution crying for freedom.");
        addjuice(
          g,
          rules[Rule.legendLawJuice],
          rules[Rule.lawJuiceCap],
        ); // That shit is legend
      }
    }
    await acknowledge();
    mvaddstrc(12, 1, lightGray, "The jury leaves to consider the case.");
    await acknowledge();
    erase();
    mvaddstrc(1, 1, lightGray, "The jury has returned from deliberations.");
    await acknowledge();

    //HUNG JURY
    if (defensepower == jury) {
      mvaddstrc(3, 1, yellow, "But they can't reach a verdict!");
      await acknowledge();

      //RE-TRY
      if (rules.chance(Rule.retrialChance) ||
          scarefactor >= rules[Rule.retrialSeverity] ||
          g.confessions > 0) {
        mvaddstrc(5, 1, lightGray, "The case will be re-tried next month.");
        trialOutcome = TrialOutcome.retrial;

        await acknowledge("${g.name} faces a retrial next month.");
      }
      //NO RE-TRY
      else {
        mvaddstrc(
          5,
          1,
          lightGray,
          "The prosecution declines to re-try the case.",
        );
        trialOutcome = TrialOutcome.acquittal;

        await acknowledge("The prosecution dropped ${g.name}'s case.");
      }
    }
    //ACQUITTAL!
    else if (defensepower > jury) {
      mvaddstrc(3, 1, lightGreen, "NOT GUILTY!");
      await acknowledge("${g.name} was acquitted.");

      trialOutcome = TrialOutcome.acquittal;

      // Juice sleeper
      if (defense == 4) {
        addjuice(sleeperlawyer!, rules[Rule.lawJuice], rules[Rule.lawJuiceCap]);
      }
      // Juice for self-defense
      if (defense == 1) {
        addjuice(g, rules[Rule.lawJuice], rules[Rule.lawJuiceCap]);
      }
    }
    //LENIENCE
    else //Guilty
    {
      // Juice for getting convicted of something :)
      addjuice(g, rules[Rule.lawJuice], rules[Rule.lawJuiceCap]);

      // Check for lenience; sleeper judge will always be merciful
      if (defensepower * 100 >= jury * rules[Rule.trialLeniency] ||
          sleeperjudge != null) {
        trialOutcome = TrialOutcome.lenience;
      } else {
        trialOutcome = TrialOutcome.guilty;
      }
    }
  }
  //GUILTY PLEA
  else {
    erase();
    mvaddstrc(1, 1, lightGray, "The court accepts the plea.");

    await acknowledge();

    // Check for lenience; sleeper judge will always be merciful
    if (sleeperjudge != null || rules.chance(Rule.pleaLeniency)) {
      trialOutcome = TrialOutcome.lenience;
    } else {
      trialOutcome = TrialOutcome.guilty;
    }
  }

  // Keep the defendant at the arrest city's court for local sleepers and
  // retrials. Use their home city for release or sentencing as before.
  if (trialOutcome != TrialOutcome.retrial) {
    g.location = g.base;
    // An escapee's execution countdown isn't a fixed prison term. Apply
    // abolition before either verdict resumes the previous sentence.
    if (await commuteAbolishedDeathSentence(g)) erase();
  }

  if (trialOutcome == TrialOutcome.guilty ||
      trialOutcome == TrialOutcome.lenience) {
    await penalize(g, trialOutcome == TrialOutcome.lenience);
  }

  if (trialOutcome == TrialOutcome.acquittal) {
    // Credit the month in court only against a fixed prison term.
    // Negative values count consecutive life sentences.
    if (g.sentence > 0 && !g.deathPenalty) g.sentence--;
    if (g.sentence == 0) {
      mvaddstrc(5, 1, lightGreen, g.name);
      addstr(" is free!");
    } else {
      mvaddstrc(5, 1, lightGray, g.name);
      addstr(
        " will be returned to prison to resume ${g.gender.hisHer} earlier sentence.",
      );
      if (g.deathPenalty) {
        g.sentence = rules[Rule.deathWait];
        mvaddstr(7, 1, _executionSchedule(g.sentence));
      }
    }
    await acknowledge(
      g.sentence == 0
          ? '${g.name} is free.'
          : '${g.name} will resume an earlier sentence.',
    );
  }

  finishTrial(g, trialOutcome);
}

void finishTrial(Creature g, TrialOutcome trialOutcome) {
  switch (trialOutcome) {
    case TrialOutcome.retrial:
      // The same case must reach the courthouse again next month, even
      // if the defendant has an earlier sentence to serve.
      g.location = findSiteInSameCity(g.site?.city, SiteType.courthouse);
      if (!canSeeThings) {
        logBlindEvent("${g.name}'s trial was hung and will be re-tried.");
      }
      return;
    case TrialOutcome.acquittal:
      if (g.sentence == 0) {
        logBlindEvent("${g.name} was acquitted and set free.");
      } else {
        logBlindEvent(
          "${g.name} was acquitted but returns to prison to serve time.",
        );
      }
    case TrialOutcome.guilty:
    case TrialOutcome.lenience:
      if (g.deathPenalty) {
        logBlindEvent("${g.name} was sentenced to death.");
      } else if (g.sentence < 0) {
        logBlindEvent("${g.name} was sentenced to life in prison.");
      } else if (g.sentence == 0) {
        logBlindEvent("${g.name} was sentenced to time served and set free.");
      } else if (g.sentence >= gameState.rules[Rule.annualThreshold]) {
        logBlindEvent(
          "${g.name} was sentenced to ${g.sentence ~/ 12} year${g.sentence < 24 ? "" : "s"} in prison.",
        );
      } else {
        logBlindEvent(
          "${g.name} was sentenced to ${g.sentence} "
          "month${g.sentence > 1 ? "s" : ""} in prison.",
        );
      }
  }

  // Only a final verdict clears the case.
  g.wantedForCrimes.updateAll((_, _) => 0);
  g.heat = 0;
  g.confessions = 0;
  if (g.sentence != 0) {
    imprison(g);
  } else {
    g.giveArmor(Clothing("CLOTHING_CLOTHES"), null);
  }
}

String _executionSchedule(int months) {
  final delay = switch (months) {
    1 => 'one month',
    3 => 'three months',
    _ => '$months months',
  };
  return 'The execution is scheduled to occur $delay from now.';
}

/* monthly - sentence a liberal */
Future<void> penalize(Creature g, bool lenient) async {
  mvaddstrc(3, 1, red, "GUILTY!");

  await acknowledge();

  int oldsentence = g.sentence;
  bool olddeathPenalty = g.deathPenalty;
  final rules = gameState.rules;
  final result = criminalCode.sentence(g.wantedForCrimes, lenient: lenient);
  g.deathPenalty = result.death;
  g.sentence = result.sentence;
  //MENTION LENIENCY
  if (lenient) {
    mvaddstrc(
      5,
      1,
      lightGray,
      "During sentencing, the judge grants some leniency.",
    );

    await acknowledge();
  }

  //MENTION SENTENCE
  if (olddeathPenalty) {
    g.deathPenalty = true;
    g.sentence = rules[Rule.deathWait];
    mvaddstrc(7, 1, red, g.properName);
    addstr(", your previous death sentence will be carried out.");

    await getKey();

    mvaddstrc(9, 1, lightGray, _executionSchedule(g.sentence));

    await getKey();
  } else if (g.deathPenalty) {
    g.sentence = rules[Rule.deathWait];
    setColor(yellow, background: darkRed);
    mvaddstr(7, 1, g.properName);
    addstr(", you are sentenced to DEATH!");

    await getKey();

    mvaddstrc(9, 1, lightGray, _executionSchedule(g.sentence));

    await getKey();
  }
  // Don't give a time-limited sentence if they already have a life sentence.
  else if ((g.sentence >= 0 && oldsentence < 0) ||
      (g.sentence == 0 && oldsentence > 0)) {
    g.sentence = oldsentence;
    mvaddstrc(7, 1, lightGray, g.properName);
    addstr(", the court sees no need to add to your existing sentence.");
    mvaddstr(
      8,
      1,
      "You will be returned to prison to resume serving your time.",
    );

    await acknowledge("${g.name} was convicted with no additional time.");
  } else if (g.sentence == 0) {
    mvaddstrc(7, 1, lightGray, g.properName);
    addstr(", you are sentenced to time served.  You are free to go.");

    await acknowledge("${g.name} was sentenced to time served.");
  } else {
    if (g.sentence >= rules[Rule.annualThreshold]) {
      g.sentence -= g.sentence % 12;
    }

    mvaddstrc(7, 1, lightGray, g.properName);
    addstr(", you are sentenced to ");
    if (g.sentence > rules[Rule.lifeThreshold]) {
      g.sentence ~/= -rules[Rule.lifeThreshold];
    }

    if (g.sentence <= -1) {
      if (g.sentence < -1) {
        addstr("${-g.sentence} consecutive life terms in prison");

        // Don't bother saying this if the convicted already has one or
        // more life sentences. Makes the 'consecutively' and 'concurrently'
        // statements later easier to tack on.
        if (oldsentence >= 0) {
          addstr(".");

          await acknowledge();

          mvaddstr(9, 1, "Have a nice day, ");
          addstr(g.properName);
        }
      } else {
        addstr("life in prison");
      }
    } else if (g.sentence >= gameState.rules[Rule.annualThreshold]) {
      addstr("${g.sentence ~/ 12} year${g.sentence < 24 ? "" : "s"} in prison");
    } else {
      addstr("${g.sentence} month");
      if (g.sentence > 1) addstr("s");
      addstr(" in prison");
    }

    // Mash together compatible sentences.
    if ((g.sentence > 0 && oldsentence > 0) ||
        (g.sentence < 0 && oldsentence < 0)) {
      addstr(",");
      move(8, 1);
      if (lenient) {
        if (oldsentence.abs() > g.sentence.abs()) {
          g.sentence = oldsentence;
        }
        addstr("to be served concurrently with your existing sentence.");
      } else {
        g.sentence += oldsentence;
        addstr("to be served consecutively with your existing sentence.");
      }
    } else {
      addstr(".");
    }

    await getKey();
  }
}
