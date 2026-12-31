import 'package:lcs_new_age/creature/conversion.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/creature_variants.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/encounter_tables.dart';
import 'package:lcs_new_age/sitemode/siege_units.dart';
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
      // XML may specify a minimum larger than the space behind a sweep.
      if (addToExisting && encounter.length >= ENCMAX) break;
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

Future<bool> addsiegeencounter(int type) async => switch (type) {
  SIEGEFLAG_UNIT || SIEGEFLAG_UNIT_DAMAGED => siegeUnits.add(
    heavy: false,
    damaged: type == SIEGEFLAG_UNIT_DAMAGED,
  ),
  SIEGEFLAG_HEAVYUNIT => siegeUnits.add(heavy: true, damaged: false),
  _ => true,
};

/* siege - makes sure that a besieging attacker is armed and conservative */
void ensureIsArmed(Creature enemy) => creatureVariants['besieger']!(enemy);

void fillEncounter(String creature, int num) {
  for (int i = 0; i < num; i++) {
    encounter.add(Creature.fromId(creature));
  }
}
