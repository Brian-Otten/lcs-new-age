import 'dart:math';

import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/basemode/disbanding.dart';
import 'package:lcs_new_age/basemode/liberal_agenda.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/congress.dart';
import 'package:lcs_new_age/politics/elections.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/supreme_court.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/utils/month_wait.dart';

void updateCcsStrength() {
  final months = gameState.rules[Rule.ccsEscalationMonths];
  bool timedEscalation(int years) =>
      months > 0 &&
      !date.isBefore(
        DateTime(
          gameStartDate.year + years,
          gameStartDate.month,
          gameStartDate.day,
        ),
      ) &&
      oneIn(months);

  if (canSeeThings) {
    switch (ccsState) {
      case CCSStrength.inHiding:
        if (politics.publicMood() > gameState.rules[Rule.ccsActiveMood] ||
            timedEscalation(gameState.rules[Rule.ccsActiveYears]) ||
            ccsAggressive) {
          assignCCSBases();
          ccsState = CCSStrength.active;
          if (!ccsInPublicEye) {
            publicOpinion[View.ccsHated] = politics.publicMood();
          }
        }
      case CCSStrength.active:
        if (politics.publicMood() > gameState.rules[Rule.ccsAttackMood] ||
            timedEscalation(gameState.rules[Rule.ccsAttackYears]) ||
            ccsAggressive) {
          ccsState = CCSStrength.attacks;
        }
      case CCSStrength.attacks:
        if (politics.publicMood() > gameState.rules[Rule.ccsSiegeMood] ||
            timedEscalation(gameState.rules[Rule.ccsSiegeYears]) ||
            ccsAggressive) {
          ccsState = CCSStrength.sieges;
        }
      default:
        break;
    }
  }
}

Future<void> advanceMonth() async {
  var oldlaw = Map.fromEntries(laws.entries);
  updateCcsStrength();

  //CLEAR RENT EXEMPTIONS
  for (Site l in sites) {
    l.newRental = false;
  }

  // Check for game over
  await checkForDefeat();
  await dispersalCheck();

  if (!disbanding) {
    //DO SPECIAL EDITIONS
    LootType? loot = await chooseSpecialEdition();

    if (loot != null) {
      await printNews(loot);
    }
  }

  Map<View, int> libpower = {for (var view in View.values) view: 0};

  //STORIES STALE EVEN IF NOT PRINTED
  final retention = gameState.rules[Rule.interestRetention];
  politics.publicInterest.updateAll((_, value) => value * retention ~/ 100);

  final conspower =
      (300 -
          publicOpinion[View.amRadio]! * 1.5 -
          publicOpinion[View.cableNews]! * 1.5) *
      (gameState.rules[Rule.mediaPressure] / 100);

  await updateSleepers(libpower);

  //Manage graffiti
  for (Site l in sites) // Check each location
  {
    for (int c = l.changes.length - 1; c >= 0; c--) // Each change to the map
    {
      if (l.changes[c].flag == SITEBLOCK_GRAFFITI ||
          l.changes[c].flag == SITEBLOCK_GRAFFITI_CCS ||
          l.changes[c].flag ==
              SITEBLOCK_GRAFFITI_OTHER) // Find changes that refer specifically to graffiti
      {
        // Purge graffiti from more secure sites
        if (securityable(l.type) > 0) {
          l.changes.removeAt(c);
        } else {
          // Some occasional changes to graffiti in less secure sites
          if (l.controller == SiteController.ccs) {
            l.changes[c].flag = SITEBLOCK_GRAFFITI_CCS; // Convert to CCS tags
          } else if (l.controller == SiteController.lcs) {
            l.changes[c].flag = SITEBLOCK_GRAFFITI; // Convert to LCS tags
          } else {
            if (oneIn(10)) {
              l.changes[c].flag =
                  SITEBLOCK_GRAFFITI_OTHER; // Convert to other tags
            }
            if (oneIn(10) && ccsActive) {
              l.changes[c].flag = SITEBLOCK_GRAFFITI_CCS; // Convert to CCS tags
            }
            if (oneIn(30)) {
              l.changes.removeAt(c); // Clean up
            }
          }
        }
      }
    }
  }

  //PUBLIC OPINION NATURAL MOVES
  final influenceRetention = gameState.rules[Rule.influenceRetention] / 100;
  for (View v in View.values) {
    // Liberal essays add their power to the effect of sleepers
    libpower.update(v, (i) => i + (politics.backgroundInfluence[v] ?? 0));
    politics.backgroundInfluence[v] =
        ((politics.backgroundInfluence[v] ?? 0) * influenceRetention).round();

    if (v == View.lcsKnown) continue;
    //if(v==View.POLITICALVIOLENCE)
    //{
    //   changePublicOpinion(View.POLITICALVIOLENCE,-1,0);
    //   continue;
    //}
    if (v != View.amRadio && v != View.cableNews) {
      double balance = libpower[v]! - conspower;

      // Heavy randomization -- balance of power just biases the roll
      double roll = balance + lcsRandom(400) - 200;

      // If +/-50 to either side, that side wins the tug-of-war
      if (roll.abs() >= 50) {
        if (roll < 0) {
          changePublicOpinion(v, -1);
        } else if (roll > 0) {
          changePublicOpinion(v, 1);
        }
      }
    }
    // AM Radio and Cable News popularity slowly shift to reflect public
    // opinion over time -- if left unchecked, their subtle influence
    // on society will become a self-perpetuating Conservative nightmare!
    else if (v == View.amRadio || v == View.cableNews) {
      // If the public is much more liberal than the media, slowly shift
      // away from watching Conservative media
      if (politics.publicMood() - 20 > publicOpinion[v]!) {
        changePublicOpinion(v, 1);
      }
      // When disbanding and public opinion is very liberal, don't allow
      // the Conservative media to gain traction (it's just annoying)
      if (politics.publicMood() > 90 && disbanding) continue;
      // Otherwise, slowly shift in favor of Conservative media
      if (politics.publicMood() - 10 < publicOpinion[v]!) {
        changePublicOpinion(v, -1);
      }
    }
  }

  _trainRelationships();

  //SUPREME COURT
  if (month == 6) {
    await supremeCourt();
  }

  //CONGRESS
  await congress();

  //ELECTIONS
  if (month == 11) {
    await elections();
  }

  //DID YOU WIN?
  await winCheck();

  //CONTROL LONG DISBANDS
  if (disbanding && year - disbandTime >= 50) {
    await defeatMessages(
      "The Liberal Crime Squad is now just a memory.",
      "The last LCS members have all been hunted down.",
      "They will never see the utopia they dreamed of...",
      gentle:
          "The Liberal Crime Squad faded into history, its work unfinished.",
    );
    HighScore yourScore = await saveHighScore(Ending.disbandLoss);
    await deleteSaveGame();
    await viewHighScores(yourScore);
    endGame();
  }

  //UPDATE THE WORLD IN CASE THE LAWS HAVE CHANGED
  renameBuildingsAfterLawChanges(laws, oldlaw);
  final wait = MonthWait.current;
  if (wait != null) {
    for (final entry in laws.entries) {
      if (entry.value != oldlaw[entry.key]) {
        wait.note('${entry.key.label} law changed to ${entry.value.label}.');
      }
    }
  }

  //THE SYSTEM!
  final custodyEnding = await advanceCustody();
  await checkForDefeat(custodyEnding ?? Ending.executed);

  //DISPERSAL CHECK
  await dispersalCheck();

  //FUND REPORTS
  if (canSeeThings && MonthWait.current == null) await fundReport(false);
  ledger.resetMonthlyAmounts();
  if (clearScreenOnNextMessage) erase();
}

// Report the last fatal event. Only checkForDefeat can decide if play ends.
Future<Ending?> advanceCustody() async {
  Ending? ending;
  for (int i = pool.length - 1; i >= 0; i--) {
    Creature p = pool[i];
    if (disbanding) break;

    if (!p.alive) continue;
    if (p.sleeperAgent) continue;
    if (p.site?.type == SiteType.policeStation) {
      if (p.missing) {
        await showMessageOrLog(
          "Cops re-polluted ${p.name}'s mind with Conservatism!",
          color: purple,
        );
        p.squad = null;
        pool.remove(p);
        continue;
      } else if ((p.wantedForCrimes[Crime.illegalEntry] ?? 0) > 0 &&
          laws[Law.immigration] != DeepAlignment.eliteLiberal) {
        bool execute =
            laws[Law.deathPenalty] == DeepAlignment.archConservative &&
            laws[Law.immigration] == DeepAlignment.archConservative;
        if (execute) ending = Ending.executed;
        await showMessageOrLog(
          "${p.name} has been handed over to ICE and ${execute ? "executed" : "deported"}!",
          color: purple,
        );

        p.squad = null;
        pool.remove(p);
        continue;
      } else {
        //TRY TO GET RACKETEERING CHARGE
        int maxCopStrength = switch (laws[Law.policeReform]) {
          DeepAlignment.archConservative => 200,
          DeepAlignment.conservative => 150,
          DeepAlignment.liberal => 75,
          DeepAlignment.eliteLiberal => 50,
          _ => 100,
        };

        int copstrength = min(maxCopStrength, 10 * p.heat);

        if (laws[Law.deathPenalty] == DeepAlignment.archConservative) {
          copstrength = 200;
        }

        if (copstrength > 200) copstrength = 200;

        int libstrength =
            gameState.rules.scale(Rule.juiceLoyaltyPercent, p.juice) +
            (p.attribute(Attribute.heart) * 5) -
            (p.attribute(Attribute.wisdom) * 5) +
            (p.skill(Skill.psychology) * 5) +
            (p.skill(Skill.law) * 5);

        if (p.brainwashed) libstrength = 0;

        if (libstrength < 0) libstrength = 0;

        //Confession check
        if ((lcsRandom(copstrength) > libstrength) && (p.hireId != null)) {
          // p breaks under the pressure and tells the cops everything
          applyConfession(p);

          String headline = p.brainwashed
              ? "${p.name} reverted to Conservatism in police custody!"
              : "${p.name} broke under pressure and ratted you out!";
          if (canSeeThings) {
            erase();
            mvaddstrc(8, 1, white, headline);

            await getKey();

            mvaddstrc(
              9,
              1,
              white,
              "The traitor will testify in court, and safehouses may be compromised.",
            );

            await getKey();
          } else {
            logBlindEvent(headline);
          }
          p.squad = null;
          pool.remove(p);
          continue; //no trial for this person; skip to next person
        }

        final moveNotice = "${p.name} is moved to the courthouse for trial.";
        final wait = MonthWait.current;
        if (wait == null) {
          await showMessageOrLog(moveNotice);
        } else {
          wait.note(moveNotice);
        }

        p.location = findSiteInSameCity(p.site!.city, SiteType.courthouse);
        Clothing prisoner = Clothing("CLOTHING_PRISONER");
        p.giveArmor(prisoner, null);
      }
    } else if (p.site?.type == SiteType.courthouse) {
      await trial(p);
    } else if (p.site?.type == SiteType.prison) {
      await prison(p);
      if (!p.alive) {
        ending = p.deathPenalty ? Ending.executed : Ending.prison;
      }
    }
  }

  clearDeceasedPrisoners();
  return ending;
}

void _trainRelationships() {
  // Each seduced recruit links both partners. Count distinct partners as
  // Creature.relationships does, without rescanning the roster per member.
  final roster = {for (final p in pool) p.id: p};
  final partners = <Creature, Set<Creature>>{};
  for (final p in pool) {
    if (!p.seduced) continue;
    final partner = roster[p.hireId];
    if (partner == null) continue;
    (partners[p] ??= <Creature>{}).add(partner);
    (partners[partner] ??= <Creature>{}).add(p);
  }
  for (final entry in partners.entries) {
    entry.key.train(Skill.seduction, entry.value.length * entry.key.health);
  }
}

Future<void> winCheck() async {
  if (politics.laws.values.any((law) => law != DeepAlignment.eliteLiberal)) {
    return;
  }
  if (summarizePoliticalBody(court)[4] <= court.length / 2) return;
  if (summarizePoliticalBody(house)[4] <= house.length / 2) return;
  if (summarizePoliticalBody(senate)[4] <= senate.length / 2) return;
  if (exec.values.any((e) => e != DeepAlignment.eliteLiberal)) return;
  if (ccsActive) return;
  await liberalAgenda(AgendaVibe.liberalVictory);
  final yourScore = await saveHighScore(Ending.victory);
  await deleteSaveGame();
  await viewHighScores(yourScore);
  endGame();
}

void applyConfession(Creature informant) {
  // The boss may already have left the squad earlier this month.
  final boss = informant.boss;
  if (boss != null && boss.alive && boss.site?.type != SiteType.prison) {
    criminalize(boss, Crime.racketeering);
    boss.confessions++;
  }
  informant.base?.heat += 300;
}

void renameBuildingsAfterLawChanges(
  Map<Law, DeepAlignment> law,
  Map<Law, DeepAlignment> oldlaw,
) {
  List<Site>? worldSites;

  void update(
    SiteType siteType,
    List<Law> lawsToCheck,
    DeepAlignment alignment,
  ) {
    final wasActive = lawsToCheck.every((l) => oldlaw[l] == alignment);
    final isActive = lawsToCheck.every((l) => law[l] == alignment);
    if (wasActive == isActive) return;
    for (final site in worldSites ??= sites) {
      if (site.type == siteType && site.controller != SiteController.lcs) {
        initSiteName(site);
      }
    }
  }

  // Match the conditions used by initSiteName.
  update(SiteType.policeStation, [
    Law.policeReform,
    Law.deathPenalty,
  ], DeepAlignment.archConservative);
  update(SiteType.fireStation, [
    Law.freeSpeech,
  ], DeepAlignment.archConservative);
  update(SiteType.courthouse, [
    Law.deathPenalty,
  ], DeepAlignment.archConservative);
  update(SiteType.prison, [Law.prisons], DeepAlignment.archConservative);
  update(SiteType.nuclearPlant, [Law.nuclearPower], DeepAlignment.eliteLiberal);
  update(SiteType.intelligenceHQ, [
    Law.privacy,
    Law.prisons,
    Law.military,
    Law.policeReform,
  ], DeepAlignment.archConservative);
  update(SiteType.armyBase, [
    Law.privacy,
    Law.prisons,
    Law.military,
    Law.policeReform,
  ], DeepAlignment.archConservative);
  update(SiteType.pawnShop, [Law.gunControl], DeepAlignment.eliteLiberal);
  update(SiteType.ceoHouse, [
    Law.corporate,
    Law.taxes,
    Law.labor,
  ], DeepAlignment.archConservative);
  update(SiteType.drugHouse, [Law.drugs], DeepAlignment.eliteLiberal);
}
