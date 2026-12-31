import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Alignment nonConservativeAlignment() {
  if (oneIn(2)) return Alignment.moderate;
  return Alignment.liberal;
}

/// Keep the existing prisoner background roll isolated. It currently rolls a
/// separate character and does not change the original prisoner's identity.
void rollPrisonerBackground(Creature cr) {
  // Prisoners should not be "prisoners" after recruiting them,
  // they should be some brand of criminal
  if (oneIn(10)) {
    // Thief
    cr = Creature.fromId(CreatureTypeIds.thief);
  } else {
    cr = Creature.fromId(
      [
        CreatureTypeIds.bum,
        CreatureTypeIds.gangMember,
        CreatureTypeIds.crackhead,
        CreatureTypeIds.sexWorker,
        CreatureTypeIds.teenager,
        CreatureTypeIds.highschoolDropout,
      ].random,
    );
  }

  CreatureType crtype = creatureTypes[CreatureTypeIds.prisoner]!;
  crtype.randomWeaponFor(cr);
  cr.giveClothingType(crtype.randomArmor?.idName ?? "");
  cr.money = crtype.money.roll();
  cr.juice = crtype.juice.roll();
  cr.name = crtype.randomEncounterName;
  if (cr.align == Alignment.conservative) {
    cr.align = nonConservativeAlignment();
  }
}
