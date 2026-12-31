/* generates a new siege encounter */
import 'dart:math';

import 'package:lcs_new_age/creature/conversion.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/encounter_tables.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

/* generates a new random encounter */
void prepareEncounter(
  SiteType type,
  bool sec, {
  bool addToExisting = false,
  int? num,
}) {
  if (!addToExisting) encounter.clear();

  final plan = encounters.plan(type, sec, num: num);
  if (plan.weights.isNotEmpty) {
    // Roll the stopping condition on every pass as in the original game.
    final range = plan.max == plan.min ? 0 : plan.max - plan.min + 1;
    for (int n = 0; n < plan.min + lcsRandom(range); n++) {
      final person = Creature.fromId(lcsRandomWeighted(plan.weights));
      if (plan.ccsBase) conservatize(person);
      encounter.add(person);
    }
  }

  // A Liberal (sleeper) landlord runs a friendly building: any security
  // guards they hired should also be Liberals.
  if (activeSite?.controller == SiteController.lcs &&
      (activeSite?.rent ?? 0) <= 0) {
    for (Creature e in encounter) {
      if (e.type.id == CreatureTypeIds.securityGuard) liberalize(e);
    }
  }
}

Future<bool> addsiegeencounter(int type) async {
  int num;
  int freeslots = ENCMAX - encounter.length;

  switch (type) {
    case SIEGEFLAG_UNIT:
    case SIEGEFLAG_UNIT_DAMAGED:
      {
        if (freeslots < 4) return false;

        num = lcsRandom(3) + 4;

        for (int i = 0; i < min(num, freeslots); i++) {
          Creature e;

          if (activeSiteUnderSiege) {
            switch (activeSite!.siege.activeSiegeType) {
              case SiegeType.police:
                if (activeSite!.siege.escalationState ==
                    SiegeEscalation.police) {
                  if (deathSquadsActive) {
                    e = Creature.fromId(CreatureTypeIds.deathSquad);
                  } else {
                    e = Creature.fromId(CreatureTypeIds.swat);
                  }
                } else {
                  if (activeSite!.siege.escalationState.index <
                      SiegeEscalation.bombers.index) {
                    e = Creature.fromId(CreatureTypeIds.soldier);
                  } else {
                    e = Creature.fromId(CreatureTypeIds.seal);
                  }
                }
                ensureIsArmed(e);
              case SiegeType.cia:
                e = Creature.fromId(CreatureTypeIds.agent);
                ensureIsArmed(e);
              case SiegeType.angryRuralMob:
                e = Creature.fromId(
                  lcsRandomWeighted({
                    CreatureTypeIds.angryRuralMob: 9,
                    CreatureTypeIds.neoNazi: 1,
                  }),
                );
                ensureIsArmed(e);
              case SiegeType.corporateMercs:
                e = Creature.fromId(CreatureTypeIds.merc);
                ensureIsArmed(e);
              case SiegeType.medicalDebtCollectors:
                e = Creature.fromId(
                  lcsRandomWeighted({
                    CreatureTypeIds.actuary: 1,
                    CreatureTypeIds.cpa: 1,
                    CreatureTypeIds.claimsAdjuster: 1,
                    CreatureTypeIds.auditor: 1,
                    CreatureTypeIds.officeWorker: 1,
                  }),
                );
                conservatize(e);
                e.giveWeaponAndAmmo("WEAPON_AR15", 4);
              case SiegeType.ccs:
                e = Creature.fromId(CreatureTypeIds.ccsVigilante);
                ensureIsArmed(e);
              default:
                addstr("Siege type ");
                addstr(activeSite!.siege.activeSiegeType.toString());
                addstr(" missing!\n");
                await getKey();
                return false;
            }
          } else {
            switch (siteType) {
              case SiteType.armyBase:
                if (encounter.isEmpty && oneIn(2)) {
                  e = Creature.fromId(CreatureTypeIds.tank);
                } else {
                  e = Creature.fromId(CreatureTypeIds.soldier);
                }
              case SiteType.intelligenceHQ:
                e = Creature.fromId(CreatureTypeIds.agent);
              case SiteType.corporateHQ:
              case SiteType.ceoHouse:
                e = Creature.fromId(CreatureTypeIds.merc);
              case SiteType.amRadioStation:
              case SiteType.cableNewsStation:
                e = Creature.fromId(CreatureTypeIds.angryRuralMob);
              case SiteType.policeStation:
                if (deathSquadsActive) {
                  e = Creature.fromId(CreatureTypeIds.deathSquad);
                } else {
                  e = Creature.fromId(CreatureTypeIds.swat);
                }
              case SiteType.drugHouse:
                e = Creature.fromId(CreatureTypeIds.gangMember);
                e.align = Alignment.conservative;
              default:
                if (activeSite!.controller == SiteController.ccs) {
                  e = Creature.fromId(CreatureTypeIds.ccsVigilante);
                } else if (deathSquadsActive) {
                  e = Creature.fromId(CreatureTypeIds.deathSquad);
                } else {
                  e = Creature.fromId(CreatureTypeIds.swat);
                }
            }
          }

          encounter.add(e);

          if (type == SIEGEFLAG_UNIT_DAMAGED) {
            e.blood -= lcsRandom(50) + 1;
            e.body.parts.random.bleeding = 1;
          }
        }
        break;
      }
    case SIEGEFLAG_HEAVYUNIT:
      {
        if (freeslots < 1) return false;

        num = 1;

        for (int i = 0; i < min(num, freeslots); i++) {
          Creature e = Creature.fromId(CreatureTypeIds.tank);
          encounter.add(e);

          num--;
          if (num == 0) break;
        }
        break;
      }
  }

  return true;
}

/* siege - makes sure that a besieging attacker is armed and conservative */
void ensureIsArmed(Creature enemy) {
  int lightgun = 8, mediumgun = 4, heavygun = 0, randomint = 0;

  //Step one - besiegers conservative
  enemy.align = Alignment.conservative;

  //Now, find out if we need a weapon for this enemy
  if (enemy.equippedWeapon != null) {
    return; //No, already armed!
  } else {
    lightgun = max(0, lightgun - laws[Law.gunControl]!.index + 2);
    mediumgun = max(0, mediumgun - laws[Law.gunControl]!.index + 2);
    heavygun = max(0, heavygun - laws[Law.gunControl]!.index + 2);

    randomint = lcsRandom(lightgun + mediumgun + heavygun);
    if (randomint < lightgun) {
      enemy.giveWeaponAndAmmo(
        ["WEAPON_9MM_HANDGUN", "WEAPON_22_REVOLVER"].random,
        4,
      );
    } else if (randomint < (lightgun + mediumgun)) {
      enemy.giveWeaponAndAmmo(
        [
          "WEAPON_44_REVOLVER",
          "WEAPON_45_HANDGUN",
          "WEAPON_AR15",
          "WEAPON_PUMP_SHOTGUN",
        ].random,
        4,
      );
    } else {
      enemy.giveWeaponAndAmmo(
        ["WEAPON_AK102", "WEAPON_M4", "WEAPON_M7", "WEAPON_MP5"].random,
        4,
      );
    }
  }
}

void fillEncounter(String creature, int num) {
  for (int i = 0; i < num; i++) {
    encounter.add(Creature.fromId(creature));
  }
}
