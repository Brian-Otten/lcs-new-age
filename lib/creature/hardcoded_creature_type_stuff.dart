import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Alignment nonConservativeAlignment() {
  if (oneIn(2)) return Alignment.moderate;
  return Alignment.liberal;
}

// A prison uniform and the encounter label mask a recruitable background.
// Choose it before assigning skills, without rolling a second character.
CreatureType prisonerBackground() {
  final id = oneIn(10)
      ? CreatureTypeIds.thief
      : const [
          CreatureTypeIds.bum,
          CreatureTypeIds.gangMember,
          CreatureTypeIds.crackhead,
          CreatureTypeIds.sexWorker,
          CreatureTypeIds.teenager,
          CreatureTypeIds.highschoolDropout,
        ].random;
  return creatureTypes[id]!;
}
