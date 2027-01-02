import 'dart:math';

import 'package:collection/collection.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/basemode/plan_site_visit.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/aging.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/solo_activities.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/daily/shopsnstuff.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/compound.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/advance_month.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/debug_flags.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/utils/month_wait.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';

Future<void> advanceDay() async {
  ledger.resetDailyAmounts();
  for (Creature p in pool) {
    p.carId = null;
  }
  if (!disbanding) {
    moveSquadlessToBases();
    await _tendHostages();
    await advanceSquads();
  }
  await soloActivities(disbanding);
  if (!disbanding) await dailyHealing();
  await dispersalCheck();
  await collectRent();
  await meetWithPotentialRecruits();
  if (!disbanding) await doDates();
  await advanceRosterDay();
  await runNewsCycle();
  cleanGoneSquads();
  await siegeTurn();
  await siegeCheck();
  cleanGoneSquads();
  await winCheck();
}

Future<void> _tendHostages() async {
  // Make a copy to allow sessions to be removed during the loop
  for (InterrogationSession intr in interrogationSessions.toList()) {
    if (pool.any((c) => c.id == intr.hostageId)) {
      await tendHostage(intr);
    } else {
      interrogationSessions.remove(intr);
    }
  }
}

void moveSquadlessToBases() {
  for (Creature c in pool) {
    if (c.squad != null || !c.isActiveLiberal) continue;
    final location = c.location;
    var base = c.base;
    if (base == null || (location != base && base.siege.underSiege)) {
      // Members returning without a location may still have a home city.
      final city = location?.city ?? base?.city;
      base = city == null
          ? sites.firstWhereOrNull((l) => l.type == SiteType.homelessEncampment)
          : findSiteInSameCity(city, SiteType.homelessEncampment);
      c.base = base;
    }
    if (base != null) c.location = base;
  }
}

Future<void> advanceSquads() async {
  List<Vehicle> vehiclesInUse = [];
  for (Squad s in squads) {
    // A ransom pickup can remove the last member before today's trips.
    // Empty squads are removed during the normal end-of-day cleanup.
    if (s.members.isEmpty) continue;
    final visiting = s.activity.type == ActivityType.visit;
    final site = visiting ? s.activity.location : null;
    if (visiting && site == null) {
      // A stale saved destination should not cancel individual orders.
      await showMessage("${s.name} couldn't find its planned destination.");
      s.activity = Activity.none();
      continue;
    }
    int fare = 0;
    if (site != null) {
      if (site.isClosed || site.siege.underSiege) {
        await showMessage(
          "${s.name} decided ${site.name} was too hot to risk.",
        );
        s.activity = Activity(ActivityType.none);
        continue;
      }
      // Earlier squads may already have spent the money available at planning
      // time. Check the fare before reserving vehicles or training drivers.
      fare = site.cityId == s.members.first.base?.cityId
          ? 0
          : s.members.length * intercityTicketPrice;
      if (fare > 0 && ledger.funds < fare) {
        await showMessage(
          "${s.name} couldn't afford to travel to ${site.name}.",
        );
        s.activity = Activity.none();
        continue;
      }
      await _carUpSquad(s, vehiclesInUse);
      if (site.area != s.site?.area && s.members.first.car == null) {
        await showMessage(
          "${s.name} didn't have a car to get to ${site.name}.",
        );
        s.activity = Activity(ActivityType.none);
        continue;
      }
    }
    // Keep individual orders until the squad can actually carry out its plan.
    if (s.activity.type != ActivityType.none) {
      for (Creature c in s.members) {
        if (c.activity.type != ActivityType.none &&
            c.activity.type != s.activity.type) {
          await showMessage(
            "${c.name} acted with ${s.name} instead of ${c.activity.description}.",
          );
        }
        c.activity = s.activity;
      }
    }
    if (site != null) {
      if (site != s.members.first.base) {
        for (Creature driver in s.members.where(
          (m) => m.car != null && m.isDriver,
        )) {
          driver.train(Skill.driving, gameState.rules[Rule.drivingXp]);
        }
      }
      if (fare > 0) {
        ledger.subtractFunds(fare, Expense.travel);
        await showMessage("${s.name} paid $fare to travel to ${site.name}.");
      }
      await _squadDepart(s, site);
      s.activity = Activity(ActivityType.none);
      for (Creature c in s.members) {
        c.activity = Activity(ActivityType.visit);
      }
    }
  }
}

Future<void> _carUpSquad(Squad squad, List<Vehicle> vehiclesInUse) async {
  List<Vehicle> desiredVehicles = squad.members
      .map((c) => c.preferredCar)
      .nonNulls
      .toSet()
      .toList();
  for (Vehicle v in desiredVehicles) {
    if (vehiclesInUse.contains(v)) {
      await showMessage("${squad.name} couldn't use the ${v.fullName()}.");
    }
  }
  desiredVehicles.removeWhere((v) => vehiclesInUse.contains(v));
  if (desiredVehicles.isEmpty) return;

  // Use the same fallback eligibility as a driver change during a chase.
  bool canDrive(Creature c) => c.alive && !c.body.fullParalysis;
  int score(Creature c) =>
      c.skillRoll(Skill.driving, take10: true, healthMod: true);
  final assigned = <Vehicle>[];
  for (Vehicle v in desiredVehicles) {
    final riders = squad.members.where((c) => c.preferredCar == v).toList();
    final preferred = riders.where((c) => c.preferredDriver && c.canWalk);
    var driver =
        maxBy(preferred, score) ?? maxBy(riders.where(canDrive), score);
    if (driver == null) {
      // Try an unassigned teammate before leaving this car for another squad.
      driver = maxBy(
        squad.members.where(
          (c) =>
              c.carId == null &&
              !desiredVehicles.contains(c.preferredCar) &&
              canDrive(c),
        ),
        score,
      );
      if (driver == null) continue;
      riders.add(driver);
    }
    vehiclesInUse.add(v);
    assigned.add(v);
    for (final c in riders) {
      c.carId = v.id;
      c.isDriver = c == driver;
    }
  }

  // Put people without assigned cars into random cars as passengers
  for (Creature c in squad.members.where((m) => m.carId == null)) {
    if (assigned.isNotEmpty) c.carId = assigned.random.id;
    c.isDriver = false;
  }
}

Future<void> advanceRosterDay() async {
  // A local calendar day can last 23 or 25 hours. Repeating or skipping
  // the first of a month also repeats or skips the monthly update.
  gameState.date = DateTime(year, month, day + 1);
  members:
  for (Creature c in pool) {
    c.stunned = 0;
    c.daysSinceJoined++;
    if (!c.alive) {
      c.daysSinceDeath++;
      continue;
    }
    final rules = gameState.rules;
    for (
      int i = rules[Rule.agingStart];
      i < c.age;
      i += rules[Rule.agingStep]
    ) {
      if (rules.chance(Rule.agingDays)) {
        if (c.health > 1) {
          c.permanentHealthDamage = c.permanentHealthDamage + 1;
        } else {
          c.die();
          await showMessageOrLog(
            "${c.name} has passed away at the age of ${c.age}.",
          );
          if (canSeeThings) {
            await showMessage(
              "Their Heart finally gave out.  The Liberal will be missed.",
            );
          }
          continue members;
        }
      }
    }
    if (isBirthday(c.birthDate, date)) {
      if (!disbanding && canSeeThings) {
        await activityNotice("${c.name} is now ${c.age} years old.");
      }
      if (!c.type.animal) {
        if (c.age == 13) {
          c.type = creatureTypes[CreatureTypeIds.teenager]!;
        } else if (c.age == 18) {
          c.type = creatureTypes[CreatureTypeIds.politicalActivist]!;
        }
      }
    }
    final blood = c.blood;
    final maxBlood = c.maxBlood;
    if (blood < maxBlood) {
      c.blood = min(blood + gameState.rules[Rule.baseHealing], maxBlood);
    }
    if (c.hidingDaysLeft > 0) {
      if (--c.hidingDaysLeft == 0) {
        if (c.base?.siege.underSiege == true) {
          c.hidingDaysLeft = 1;
        } else {
          if (!c.imprisoned) {
            c.location = c.base;
          }
          await activityNotice("${c.name} regains contact with the LCS.");
        }
      }
    }
    if (c.missing && !c.kidnapped) {
      if (lcsRandom(rules[Rule.missingSpread]) + rules[Rule.missingDelay] <
          c.daysSinceJoined) {
        c.kidnapped = true;
        NewsStory.prepare(NewsStories.kidnapReport).cr = c;
      }
    }
    c.skillUp();
  }
}

Future<void> _squadDepart(Squad s, Site site) async {
  if (s.members.isEmpty) return;
  Site? base =
      s.members.first.base ??
      s.site ??
      findSiteInSameCity(site.city, SiteType.homelessEncampment);
  if (base == null) {
    debugPrint(
      "Squad has no base to return to and no homeless camp found. Canceling departure.",
    );
    return;
  }
  if (s.members.first.base == site) {
    await showMessage("${s.name} looks around ${site.name}.");
  } else {
    await showMessage("${s.name} has arrived at ${site.name}.");
  }
  int c = Key.t;

  if (site.controller == SiteController.lcs && s.members.first.base != site) {
    List<SiteType> raidableSafehouses = [
      SiteType.tenement,
      SiteType.apartment,
      SiteType.upscaleApartment,
    ];
    if (!raidableSafehouses.contains(site.type)) {
      c = Key.s;
    } else {
      eraseLine(8);
      mvaddstrc(8, 1, white, "Why is the squad here?   ");
      addInlineOptionText("S", "S - Safe House");
      addstr("   ");
      addInlineOptionText("T", "T - Trouble");
      addstr("   ");
      addInlineOptionText("B", "B - Both");
      do {
        c = await getKey();
      } while (c != Key.s && c != Key.b && c != Key.t);
    }
  }
  activeSquad = s;
  switch (site.type) {
    case SiteType.departmentStore:
      await deptstore(site);
    case SiteType.oubliette:
      await oubliette(site);
    case SiteType.pawnShop:
      await pawnshop(site);
    case SiteType.carDealership:
      await dealership(site);
    case SiteType.armsDealer:
      await armsdealer(site);
    case SiteType.universityHospital:
    case SiteType.clinic:
      activeSquad = s;
      await hospital(site);
      locatesquad(s, base);
    default:
      if (c == Key.s || c == Key.b) {
        for (var c in s.members) {
          c.base = site;
        }
        base = site;
      }
      if (c == Key.t || c == Key.b) {
        sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
          ..loc = site;
        await siteMode(site);
      }
  }
  s.activity.type = ActivityType.none;

  for (Creature c in s.members) {
    c.location = c.base;
    c.car?.locationId = c.site?.id;
  }
}

enum DispersalTypes {
  safe,
  bossSafe,
  noContact,
  bossInPrison,
  hiding,
  bossInHiding,
  abandonLCS,
}

/* squad members with no chain of command lose contact */
Future<void> dispersalCheck() async {
  //NUKE DISPERSED SQUAD MEMBERS WHOSE MASTERS ARE NOT AVAILABLE
  if (pool.isNotEmpty) {
    // *JDS* I'm documenting this algorithm carefully because it
    // took me awhile to figure out what exactly was going on here.
    //
    // dispersal_status tracks whether each person has a secure chain of command.
    //
    // if dispersal_status == NOCONTACT, no confirmation of contact has been made
    // if dispersal_status == BOSSSAFE, confirmation that THEY are safe is given,
    //    but it is still needed to check whether their subordinates
    //    can reach them.
    // if dispersal_status == SAFE, confirmation has been made that this squad
    //    member is safe, and their immediate subordinates have also
    //    checked.
    //
    // The way the algorithm works, everyone starts at dispersal_status = NOCONTACT.
    // Then we start at the top of the chain of command and walk
    // down it slowly, marking people BOSSSAFE and then SAFE as we sweep
    // down the chain. If someone is dead or in an unreachable state,
    // they block progression down the chain to their subordinates,
    // preventing everyone who requires contact with that person
    // from being marked safe. After everyone reachable has been
    // reached and marked safe, all remaining squad members are nuked.
    Map<Creature, DispersalTypes> dispersalStatus = Map.fromEntries(
      pool.map((e) => MapEntry(e, DispersalTypes.noContact)),
    );

    bool promotion;
    do {
      promotion = false;
      for (int i = pool.length - 1; i >= 0; i--) {
        Creature p = pool[i];
        // If member has no boss (founder level), mark
        // them dispersal_status = BOSSSAFE, using them as a starting point
        // at the top of the chain.
        if (p.hireId == null) {
          if (!disbanding) {
            dispersalStatus[p] = DispersalTypes.bossSafe;
            if (p.hidingDaysLeft < 0) {
              p.hidingDaysLeft = 0;
            }
          } else {
            dispersalStatus[p] = DispersalTypes.bossInHiding;
          }
        }
        // If they're dead, mark them dispersal_status = SAFE, so they
        // don't ever have their subordinates checked
        // and aren't lost themselves (they're a corpse,
        // corpses don't lose contact)
        if (!p.alive && !disbanding) {
          dispersalStatus[p] = DispersalTypes.safe;
          //Attempt to promote their subordinates
          if (await promoteSubordinates(p) != null) promotion = true;

          if (p.site?.controller != SiteController.lcs) {
            pool.remove(p);
          }
        }
      }
    } while (promotion);

    // Promotions can change who reports to whom. Build the index only once
    // they are complete, preserving roster order for rolls to return home.
    final subordinates = <int, List<Creature>>{};
    for (final member in pool) {
      final boss = member.hireId;
      if (boss != null) (subordinates[boss] ??= []).add(member);
    }

    bool changed;

    do // while(changed)
    {
      changed = false;

      bool inprison;

      // Go through the entire pool to locate people at dispersal_status = BOSSSAFE,
      // so we can verify that their subordinates can reach them.
      for (int i = pool.length - 1; i >= 0; i--) {
        Creature p = pool[i];
        if (!p.alive) continue;
        if (p.site?.type == SiteType.prison && !p.sleeperAgent) {
          inprison = true;
        } else {
          inprison = false;
        }

        // If your boss is in hiding
        if (dispersalStatus[p] == DispersalTypes.bossInHiding) {
          dispersalStatus[p] = DispersalTypes.hiding;
          for (final member in subordinates[p.id] ?? const <Creature>[]) {
            if (!member.alive) continue;
            dispersalStatus[member] = DispersalTypes.bossInHiding;
            changed = true;
          }
        }
        // If in prison or unreachable due to a member of the command structure
        // above being in prison
        else if ((dispersalStatus[p] == DispersalTypes.bossSafe && inprison) ||
            dispersalStatus[p] == DispersalTypes.bossInPrison) {
          DispersalTypes dispersalval = DispersalTypes.safe;
          if (p.seduced &&
              (p.location != p.boss?.location) &&
              (p.typeId != CreatureTypeIds.lawyer || !p.sleeperAgent)) {
            // Recruited by seduction loses juice when not in prison
            // with their lover
            p.juice += gameState.rules.juiceChange(
              -gameState.rules[Rule.juiceSeparationLoss],
            );
            if (p.juice < -50) dispersalval = DispersalTypes.abandonLCS;
          }
          dispersalStatus[p] = dispersalval; // Guaranteed contactable in prison

          // Find all subordinates
          for (final member in subordinates[p.id] ?? const <Creature>[]) {
            if (!member.alive) continue;
            dispersalStatus[member] = inprison
                ? DispersalTypes.bossInPrison
                : DispersalTypes.bossSafe;
            changed = true;
          }
        }
        // Otherwise, if they're reachable
        else if (dispersalStatus[p] == DispersalTypes.bossSafe && !inprison) {
          for (final p2 in subordinates[p.id] ?? const <Creature>[]) {
            // Protect them from being dispersed -- their boss is
            // safe. Their own subordinates will then be considered
            // in the next loop iteration.
            dispersalStatus[p2] = DispersalTypes.bossSafe;
            // If they're hiding indefinitely and their boss isn't
            // hiding at all, then have them discreetly return in a
            // couple of weeks
            if (p2.hidingDaysLeft < 0 && p.hidingDaysLeft == 0) {
              p2.hidingDaysLeft =
                  lcsRandom(gameState.rules[Rule.returnSpread]) +
                  gameState.rules[Rule.returnDelay];
            }
            changed = true; // Take note that another iteration is needed.
          }
          // Now that we've dealt with this person's subordinates, mark
          // them so that we don't look at them again in this loop.
          dispersalStatus[p] = DispersalTypes.safe;
        }
      }
    } while (changed); // If another iteration is needed, continue the loop.

    // After checking through the entire command structure, proceed
    // to nuke all squad members who are unable to make contact with
    // the LCS.
    for (int i = pool.length - 1; i >= 0; i--) {
      Creature p = pool[i];
      if (dispersalStatus[p] == DispersalTypes.noContact ||
          dispersalStatus[p] == DispersalTypes.hiding ||
          dispersalStatus[p] == DispersalTypes.abandonLCS) {
        erase();

        if (!disbanding) {
          // Dispersals still interrupt as normal, but also leave a record in
          // the time-passing log so the outcome stays visible while blind.
          if (p.hidingDaysLeft == 0 &&
              dispersalStatus[p] == DispersalTypes.hiding) {
            mvaddstrc(
              8,
              1,
              white,
              "${p.name} lost touch with the Liberal Crime Squad.",
            );
            await getKey();
            mvaddstrc(9, 1, lightGreen, "The Liberal has gone into hiding...");
            await getKey();
            logBlindEvent("${p.name} lost touch with the Liberal Crime Squad.");
          } else if (dispersalStatus[p] == DispersalTypes.abandonLCS) {
            mvaddstrc(8, 1, white, "${p.name} abandoned the LCS.");
            await getKey();
            logBlindEvent("${p.name} abandoned the LCS.");
          } else if (dispersalStatus[p] == DispersalTypes.noContact) {
            mvaddstrc(
              8,
              1,
              white,
              "${p.name} lost touch with the Liberal Crime Squad.",
            );
            await getKey();
            logBlindEvent("${p.name} lost touch with the Liberal Crime Squad.");
          }
        }

        p.squad = null;
        if (dispersalStatus[p] == DispersalTypes.noContact ||
            dispersalStatus[p] == DispersalTypes.abandonLCS) {
          pool.remove(p);
        } else {
          if (!p.sleeperAgent) {
            //Sleepers end up in camp otherwise.
            p.base = findSiteInSameCity(
              p.base?.city ?? p.location?.city,
              SiteType.homelessEncampment,
            );
          }
          // Hiding breaks contact, but does not release a detainee.
          if (!p.imprisoned) p.location = null;
          p.activity.type = ActivityType.none;
          p.hidingDaysLeft = -1; // Hide indefinitely
        }
      }
    }
  }

  //MUST DO AN END OF GAME CHECK HERE BECAUSE OF DISPERSAL
  await checkForDefeat(Ending.dispersed);

  cleanGoneSquads();
}

/* promote a subordinate to maintain chain of command when boss is lost */
Future<Creature?> promoteSubordinates(Creature cr) async {
  Creature? newboss;
  final promoteToFounder = !cr.hasBoss;
  final bigboss = promoteToFounder ? null : cr.boss;
  final requiredJuice = promoteToFounder
      ? gameState.rules[Rule.founderSuccessionJuice]
      : gameState.rules[Rule.promotionJuice];
  Iterable<Creature> subordinates = pool.where((p) => p.hireId == cr.id);
  Iterable<Creature> eligibleSubordinates = subordinates.where(
    (p) =>
        p.alive &&
        p.align == Alignment.liberal &&
        !p.brainwashed &&
        (!p.seduced || p.juice >= gameState.rules[Rule.seducedPromotionJuice]),
  );
  for (Creature candidate in eligibleSubordinates) {
    if (candidate.juice >= requiredJuice &&
        (newboss == null || candidate.juice > newboss.juice)) {
      newboss = candidate;
    }
  }

  //No subordinates or none with sufficient juice to carry on
  if (newboss == null) {
    if (promoteToFounder &&
        subordinates.isNotEmpty) // Disintegration of the LCS
    {
      erase();
      mvaddstrc(8, 1, white, "${cr.name} has died.");
      await getKey();
      mvaddstr(
        10,
        1,
        "There are none left with the courage and conviction to lead....",
      );
      await getKey();
    }
    return null;
  }

  //Chain of command totally destroyed if dead person's boss also dead
  if (bigboss?.alive != true && !promoteToFounder) return null;

  //Promote the new boss
  newboss.hireId = cr.hireId;

  //Order secondary subordinates to follow the new boss
  for (Creature p in subordinates) {
    if (p != newboss && !p.seduced) {
      p.hireId = newboss.id;
    }
  }

  erase();

  if (bigboss != null) {
    // Normal promotion
    mvaddstrc(8, 1, white, "${bigboss.name} has promoted ${newboss.name}");
    mvaddstr(9, 1, "due to the death of ${cr.name}.");
    if (subordinates.isNotEmpty) {
      mvaddstr(11, 1, "${newboss.name} will take over for ");
      addstr("${cr.name} in the command chain.");
    }
    await getKey();
  } else {
    // Founder level promotion
    mvaddstrc(8, 1, white, "${cr.name} has died.");
    await getKey();

    mvaddstr(
      10,
      1,
      "${newboss.name} is the new leader "
      "of the Liberal Crime Squad!",
    );
    await getKey();

    cr.hireId = newboss.id; // Make dead founder not founder.
  }
  return newboss;
}

Map<Site, int> medicalSupportBySite() {
  final medical = <Site, int>{};
  for (Site site in sites) {
    if (site.type == SiteType.universityHospital) {
      medical[site] = gameState.rules[Rule.hospitalSkill];
    } else if (site.controller != SiteController.lcs) {
      medical[site] = gameState.rules[Rule.outsideCareSkill];
    } else {
      medical[site] = 0;
    }
  }

  // foodDaysLeft counts the whole roster. Check only besieged sites and
  // reuse the result until this pass ends, before any patients move.
  final starving = <Site, bool>{};
  for (Creature p in pool) {
    if (!p.alive || p.inHiding || p.sleeperAgent) continue;
    final site = p.site;
    if (site == null) continue;
    final skill = p.skill(Skill.firstAid);
    if (skill <= (medical[site] ?? 0)) continue;
    if (site.siege.underSiege && (starving[site] ??= site.foodDaysLeft < 1)) {
      continue;
    }
    medical[site] = skill;
  }
  return medical;
}

Future<void> dailyHealing() async {
  final rules = gameState.rules;
  final roll = rules[Rule.medicalRoll];
  final medical = medicalSupportBySite();
  final injuries = {for (final site in medical.keys) site: 0};

  //HEAL PEOPLE AND TRAIN
  for (Creature p in pool) {
    final hospital = p.hospitalized;
    if (hospital) {
      p.daysHospitalized++;
    } else {
      p.daysHospitalized = 0;
    }
    final billFactor = hospital ? economy.treatment : 0;
    if (!p.alive) continue;
    if (debugVerboseHospitalLogging && hospital) {
      Site? canonical = sites.firstWhereOrNull(
        (s) => s.idString == p.site?.idString,
      );
      List<String> inj = [];
      if (p.body is HumanoidBody) {
        HumanoidBody b = p.body as HumanoidBody;
        if (b.puncturedHeart) inj.add("heart");
        if (b.puncturedRightLung) inj.add("Rlung");
        if (b.puncturedLeftLung) inj.add("Llung");
        if (b.puncturedLiver) inj.add("liver");
        if (b.puncturedStomach) inj.add("stomach");
        if (b.puncturedRightKidney) inj.add("Rkidney");
        if (b.puncturedLeftKidney) inj.add("Lkidney");
        if (b.puncturedSpleen) inj.add("spleen");
        if (b.ribs < b.maxRibs) inj.add("ribs(${b.ribs}/${b.maxRibs})");
        if (b.neck == InjuryState.untreated) inj.add("neck!");
        if (b.upperSpine == InjuryState.untreated) inj.add("upSpine!");
        if (b.lowerSpine == InjuryState.untreated) inj.add("lowSpine!");
      }
      List<String> nasty = p.body.parts
          .where((w) => w.nastyOff)
          .map((w) => w.name)
          .toList();
      debugPrint(
        "[HOSP] ${p.name} day=${p.daysHospitalized} "
        "ct=${clinictime(p)} blood=${p.blood}/${p.maxBlood} "
        "med=${medical[p.site]} canon=${identical(canonical, p.site)} "
        "site=${p.site?.idString}(${p.site?.type.name}) "
        "inj=$inj nasty=$nasty",
      );
    }
    if (clinictime(p) > 0) {
      int damage = 0; // Amount health degrades
      //int release=1;
      bool transfer = false;
      // Give experience to caretakers
      if (p.site != null) {
        injuries[p.site!] = injuries[p.site]! + p.maxBlood - p.blood;
      }
      // Limit treatment until severe injuries have been stabilized.
      final maxHealingProportion =
          1 - (clinictime(p) - 1) * (rules[Rule.injuryHealingPenalty] / 100);
      int maxBlood = (p.maxBlood * maxHealingProportion).round();
      maxBlood = min(maxBlood, p.maxBlood);
      if (p.blood < maxBlood) {
        // Add health
        if (p.site != null) {
          int healing =
              gameState.rules[Rule.careHealing] +
              medical[p.site]! ~/ gameState.rules[Rule.firstAidPerBlood];
          healing = min(healing, maxBlood - p.blood);
          p.blood += healing;
          if (hospital) p.medicalBills += healing * billFactor ~/ 5;
        }
      }
      if (p.alive && p.blood < 0) {
        p.die();
        await showMessageOrLog("${p.name} has died of injuries.");
      }
      for (BodyPart w in p.body.parts) {
        // Limbs blown off
        if (w.nastyOff) {
          // Chance to stabilize/amputate wound
          final difficulty = rules[Rule.amputationDifficulty];
          if (p.site != null &&
              medical[p.site]! + lcsRandom(roll) > difficulty) {
            w.cleanOff = true;
            w.nastyOff = false;
            if (hospital) p.medicalBills += billFactor * 5;
          } else {
            damage += rules[Rule.amputationDamage];
            if (p.site != null && medical[p.site]! + roll - 1 <= difficulty) {
              transfer = true; // Impossible to stabilize
            }
          }
        } else if (w.bleeding > 0) {
          // Bleeding wounds
          // Chance to stabilize wound
          for (int i = w.bleeding; i > 0; i--) {
            if (p.site != null &&
                (medical[p.site] ?? 0) + lcsRandom(roll) >
                    rules[Rule.bleedingDifficulty]) {
              w.bleeding--;
              if (hospital) p.medicalBills += billFactor;
            } else {
              damage += rules[Rule.bleedingDamage];
            }
          }
        }
        // Non-bleeding wounds
        else {
          // Erase wound if almost fully healed, but preserve loss of limbs.
          if (p.blood >= p.maxBlood - rules[Rule.woundHealMargin]) {
            w.heal();
          }
        }
      }
      if (p.body is HumanoidBody) {
        // Handle major injuries
        HumanoidBody body = p.body as HumanoidBody;
        bool handleInjury({
          bool possiblePermanentDamage = true,
          int extraDifficulty = 0,
          int extraBleed = 0,
        }) {
          Site? site = p.site;
          int medicalValue = medical[site] ?? 0;
          if (site != null) {
            injuries[p.site!] = injuries[p.site]! + rules[Rule.traumaWork];
          }
          // Notably, return false if the injury is stabilized, true
          // if it remains untreated.
          final difficulty = rules[Rule.traumaDifficulty] + extraDifficulty;
          if (p.site != null && medicalValue + lcsRandom(roll) > difficulty) {
            if (hospital) {
              p.medicalBills += billFactor * (10 * (extraDifficulty + 1));
            }
            return false; // stabilized
          } else {
            if (possiblePermanentDamage) {
              if (p.site != null &&
                  lcsRandom(rules[Rule.damageRiskRoll]) > medicalValue) {
                p.permanentHealthDamage++;
              }
            }
            damage += rules[Rule.traumaDamage] + extraBleed;
            if (medicalValue + roll - 1 <= difficulty) {
              transfer = true;
            }
            return true;
          }
        }

        // Critical hit wounds
        if (body.puncturedHeart) {
          body.puncturedHeart = handleInjury(
            extraDifficulty: 2,
            extraBleed: 8,
            possiblePermanentDamage: true,
          );
        }
        if (body.puncturedRightLung) {
          body.puncturedRightLung = handleInjury(possiblePermanentDamage: true);
        }
        if (body.puncturedLeftLung) {
          body.puncturedLeftLung = handleInjury(possiblePermanentDamage: true);
        }
        if (body.puncturedLiver) {
          body.puncturedLiver = handleInjury();
        }
        if (body.puncturedStomach) {
          body.puncturedStomach = handleInjury();
        }
        if (body.puncturedRightKidney) {
          body.puncturedRightKidney = handleInjury();
        }
        if (body.puncturedLeftKidney) {
          body.puncturedLeftKidney = handleInjury();
        }
        if (body.puncturedSpleen) {
          body.puncturedSpleen = handleInjury();
        }
        if (body.ribs < body.maxRibs) {
          if (!handleInjury()) {
            body.ribs = body.maxRibs;
          }
        }
        if (body.neck == InjuryState.untreated) {
          body.neck = handleInjury()
              ? InjuryState.untreated
              : InjuryState.treated;
        }
        if (body.upperSpine == InjuryState.untreated) {
          body.upperSpine = handleInjury()
              ? InjuryState.untreated
              : InjuryState.treated;
        }
        if (body.lowerSpine == InjuryState.untreated) {
          body.lowerSpine = handleInjury()
              ? InjuryState.untreated
              : InjuryState.treated;
        }
      }

      // Apply damage
      p.blood -= damage;
      if (p.blood < damage) {
        transfer = true; // Imminent risk of death; force hospital visit
      }
      if (transfer &&
          p.site != null &&
          p.alive &&
          p.align == Alignment.liberal &&
          p.site!.controller == SiteController.lcs &&
          p.site!.type != SiteType.universityHospital) {
        setColor(white);
        mvaddstr(8, 1, "${p.name}'s injuries require professional treatment.");
        p.activity = Activity(ActivityType.clinic);
        await acknowledge("${p.name} needed hospital treatment.");
      }
    }
    // Discharge a hospitalized Liberal as soon as they are fully healed
    // (clinictime 0) -- including when the final point of blood was restored
    // by aging outside this loop, which would otherwise skip the heal block
    // (and this discharge) entirely -- or once they reach the maximum stay.
    if (hospital &&
        p.alive &&
        (clinictime(p) == 0 ||
            p.daysHospitalized >= gameState.rules[Rule.maxHospitalDays])) {
      p.daysHospitalized = 0;
      p.activity = Activity.none();
      if (p.medicalBills > 0) {
        erase();
        setColor(lightGray);
        mvaddstr(6, 1, "${p.name} is being discharged from ${p.site!.name}.");
        mvaddstrx(
          8,
          1,
          "&w${p.name}'s hospital bill comes to &R\$${p.medicalBills}&w.",
        );
        mvaddstrx(9, 1, "The LCS has &G\$${ledger.funds}&w available.");
        addOptionText(
          11,
          1,
          "A",
          "A - Pay the bill.",
          enabledWhen: ledger.funds >= p.medicalBills,
        );
        addOptionText(12, 1, "B", "B - Just leave.");

        while (true) {
          int c = await getKey();
          if (c == Key.a && ledger.funds >= p.medicalBills) {
            ledger.subtractFunds(p.medicalBills, Expense.hospitalBills);
            p.medicalBills = 0;
            break;
          } else if (c == Key.b) {
            break;
          }
        }
      } else {
        await activityNotice(
          "${p.name} has been discharged from ${p.site!.name}.",
        );
      }

      Site? hs = findSiteInSameCity(p.site!.city, SiteType.homelessEncampment);

      if (hs != null &&
          (p.base?.siege.underSiege != false ||
              p.base?.controller != SiteController.lcs)) {
        p.base = hs;
      }

      p.location = p.base;
    }
  }
  //Give experience to medics
  for (Creature p in pool) {
    //If present, qualified to heal, and doing so
    if (p.site != null && p.site!.controller == SiteController.lcs) {
      //Clear activity if their location doesn't have healing work to do
      if ((injuries[p.site] ?? 0) > 0) {
        //Give experience based on work done and current skill
        p.train(
          Skill.firstAid,
          min(
            rules[Rule.medicXpLimit],
            max(injuries[p.site]! ~/ rules[Rule.medicWorkPerXp], 1),
          ),
        );
      }
    }
  }
}

/* daily - manages too hot timer and when a site map should be re-seeded and renamed */
Future<void> advanceLocations() async {
  //ADVANCE LOCATIONS
  for (Site l in sites) {
    if (l.closed > 0) {
      l.closed--;
      if (l.closed == 0) {
        //Clean up graffiti, patch up walls, restore fire damage
        l.changes.clear();

        //If high security is supported, chance to throw guards everywhere
        final profile = l.type.profile;
        if (profile.security > 0 &&
            profile.reopenOneIn > 0 &&
            oneIn(profile.reopenOneIn)) {
          l.highSecurity = profile.securityDays;
        }
        //Else remodel the location, invalidate maps
        else {
          await initsite(l);
        }
      }
    } else if (l.highSecurity > 0) {
      final decay = l.type.profile.securityDecayOneIn;
      if (decay == 1 || oneIn(decay)) {
        l.highSecurity--;
      }
    }
  }
}

Future<void> collectRent() async {
  if (day == gameState.rules[Rule.rentDay] && !disbanding) {
    final allSites = sites;
    if (allSites.isEmpty) return;

    // A landlord covers their workplace, even if they are staying elsewhere.
    // Resolve those sites once instead of searching the pool at every address.
    final freeRentSites = pool
        .where(
          (p) =>
              p.alive &&
              p.sleeperAgent &&
              p.type.id == CreatureTypeIds.landlord,
        )
        .map((p) => p.workSite)
        .nonNulls
        .toSet();
    for (Site l in allSites) {
      if (freeRentSites.contains(l)) {
        l.controller = SiteController.lcs;
        l.rent = 0;
        continue;
      } else if (l.chargesRent &&
          l.controller == SiteController.lcs &&
          l.rent == 0) {
        l.rent = 100000000000;
      }

      if (l.controller == SiteController.lcs && !l.newRental) {
        // if rent >= 1000000 this means you get should kicked out automatically
        if (ledger.funds >= l.rent && l.rent < 1000000) {
          ledger.subtractFunds(l.rent, Expense.rent);
        } else {
          //EVICTED!!!!!!!!!
          MonthWait.current?.stop('Eviction.');
          await showMessageOrLog(
            "EVICTION NOTICE: ${l.name}.  Possessions dumped on the street.",
          );

          l.controller = SiteController.unaligned;

          Site hs = findSiteInSameCity(l.city, SiteType.homelessEncampment)!;
          //MOVE ALL ITEMS AND SQUAD MEMBERS
          for (Creature p in pool) {
            if (p.location == l) p.location = hs;
            if (p.base == l) p.base = hs;
          }
          hs.addLootAndProcessMoney(l.loot);

          l.compound = Compound();
          l.compound.rations = 0;
          l.businessFront = false;
        }
      }
    }
  }
}
