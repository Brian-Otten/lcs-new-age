import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/criminal_code.dart';

enum Crime {
  treason,
  terrorism,
  murder,
  kidnapping,
  bankRobbery,
  arson,
  flagBurning,
  unlawfulSpeech,
  drugDistribution,
  escapingPrison,
  aidingEscape,
  juryTampering,
  racketeering,
  extortion,
  embezzlement,
  assault,
  grandTheftAuto,
  theft,
  prostitution,
  illegalEntry,
  harboring,
  cyberTerrorism,
  dataTheft,
  cyberVandalism,
  creditCardFraud,
  unlawfulBurial,
  breakingAndEntering,
  vandalism,
  resistingArrest,
  disturbingThePeace,
  publicNudity,
  loitering;

  String get wantedFor => criminalCode[this].wantedFor;
  String get chargedWith => criminalCode[this].chargedWith;
}

class CrimeData {
  CrimeData({
    required this.crime,
    required this.perpetrators,
    required this.key,
  });

  final Crime crime;
  final String key;
  final List<Creature> perpetrators;
}

void criminalize(Creature creature, Crime crime, {double heatMultiplier = 1}) {
  creature.criminalize(crime, heatMultiplier: heatMultiplier);
}

void addPotentialCrime(
  Iterable<Creature> creatures,
  Crime crime, {
  String reasonKey = "",
}) {
  final pending = gameState.potentialCrimes;
  if (reasonKey.isNotEmpty) {
    final index = pending.indexWhere(
      (c) => c.crime == crime && c.key == reasonKey,
    );
    if (index >= 0) {
      final participants = pending[index].perpetrators;
      final previousCount = participants.length;
      for (final creature in creatures) {
        if (!participants.contains(creature)) participants.add(creature);
      }
      // Preserve the order in which the game applies charges and heat.
      if (participants.length != previousCount) {
        pending.add(pending.removeAt(index));
      }
      return;
    }
  }
  pending.add(
    CrimeData(crime: crime, perpetrators: creatures.toList(), key: reasonKey),
  );
}

void clearPotentialCrimes() {
  gameState.potentialCrimes.clear();
}

void commitPotentialCrimes() {
  final pending = gameState.potentialCrimes;
  int murderCounts = 0, assaultCounts = 0, kidnappingCounts = 0;
  bool hasTerrorism = false;
  for (final incident in pending) {
    switch (incident.crime) {
      case Crime.murder:
        murderCounts++;
      case Crime.assault:
        assaultCounts++;
      case Crime.kidnapping:
        kidnappingCounts++;
      case Crime.terrorism:
        hasTerrorism = true;
      default:
        break;
    }
  }
  final rules = gameState.rules;
  final violenceScore =
      murderCounts +
      (assaultCounts - murderCounts) ~/ rules[Rule.assaultDivisor] +
      kidnappingCounts * rules[Rule.kidnapViolence];
  if (violenceScore > rules[Rule.violenceLimit] && !hasTerrorism) {
    final allPerpetrators = pending.expand((c) => c.perpetrators).toSet();
    criminalizeAll(allPerpetrators, Crime.terrorism);
  }
  for (final incident in pending) {
    criminalizeAll(incident.perpetrators, incident.crime);
  }
  pending.clear();
}

void criminalizeAll(
  Iterable<Creature> creatures,
  Crime crime, {
  bool splitHeat = false,
}) {
  for (var creature in creatures) {
    creature.criminalize(
      crime,
      heatMultiplier: splitHeat ? 1 / creatures.length : 1,
    );
  }
}

int crimeHeat(Crime crime) =>
    gameState.rules.scale(Rule.chargeHeat, criminalCode[crime].heat);
