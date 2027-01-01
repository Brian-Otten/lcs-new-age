// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

// Struct to hold all values related to an attack performable by the weapon type.
class Attack {
  Attack(this.game, String xmlstring) {
    priority = 1;
    ammotype = "UNDEF";
    attackDescription = "assaults";
    hitDescription = "striking";
    hitPunctuation = ".";
    skill = SKILL_CLUB;
    numberAttacks = 1;
    strengthMin = 5;
    strengthMax = 10;
    randomDamage = 1;
    fixedDamage = 1;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      String element = xml.getTagName();
      if (element == "priority") {
        priority = parseInt(xml.getData());
      } else if (element == "ranged") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          ranged = true;
        } else if (b == 0) {
          ranged = false;
        }
      } else if (element == "thrown") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          thrown = true;
        } else if (b == 0) {
          thrown = false;
        }
      } else if (element == "can_backstab") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          canBackstab = true;
        } else if (b == 0) {
          canBackstab = false;
        }
      } else if (element == "ammotype") {
        ammotype = xml.getData();
        usesAmmo = true;
      } else if (element == "attack_description") {
        attackDescription = xml.getData();
      } else if (element == "hit_description") {
        hitDescription = xml.getData();
      } else if (element == "always_describe_hit") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          alwaysDescribeHit = true;
        } else if (b == 0) {
          alwaysDescribeHit = false;
        }
      } else if (element == "hit_punctuation") {
        hitPunctuation = xml.getData();
      } else if (element == "skill") {
        final s = game.skillStringToEnum(xml.getData());
        if (s != -1) {
          skill = s;
        }
      } else if (element == "accuracy_bonus") {
        accuracyBonus = parseInt(xml.getData());
      } else if (element == "number_attacks") {
        numberAttacks = parseInt(xml.getData());
      } else if (element == "successive_attacks_difficulty") {
        successiveAttacksDifficulty = parseInt(xml.getData());
      } else if (element == "strength_min") {
        strengthMin = parseInt(xml.getData());
      } else if (element == "strength_max") {
        strengthMax = parseInt(xml.getData());
      } else if (element == "random_damage") {
        randomDamage = parseInt(xml.getData());
      } else if (element == "fixed_damage") {
        fixedDamage = parseInt(xml.getData());
      } else if (element == "bruises") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          bruises = true;
        } else if (b == 0) {
          bruises = false;
        }
      } else if (element == "tears") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          tears = true;
        } else if (b == 0) {
          tears = false;
        }
      } else if (element == "cuts") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          cuts = true;
        } else if (b == 0) {
          cuts = false;
        }
      } else if (element == "burns") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          burns = true;
        } else if (b == 0) {
          burns = false;
        }
      } else if (element == "shoots") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          shoots = true;
        } else if (b == 0) {
          shoots = false;
        }
      } else if (element == "bleeding") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          bleeding = true;
        } else if (b == 0) {
          bleeding = false;
        }
      } else if (element == "severtype") {
        final s = game.severtypeStringToEnum(xml.getData());
        if (s != -1) {
          severtype = s;
        }
      } else if (element == "damages_armor") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          damagesArmor = true;
        } else if (b == 0) {
          damagesArmor = false;
        }
      } else if (element == "stun_chance") {
        stunChance = parseInt(xml.getData()).clamp(0, 100);
      } else if (element == "armor_penetration") {
        armorPenetration = parseInt(xml.getData()).clamp(0, 100);
      } else if (element == "blood_drain_percent") {
        bloodDrainPercent = parseInt(xml.getData()).clamp(0, 100);
      } else if (element == "armorpiercing") {
        armorpiercing = parseInt(xml.getData());
      } else if (element == "no_damage_reduction_for_limbs_chance") {
        noDamageReductionForLimbsChance = parseInt(xml.getData());
      } else if (element == "critical") {
        xml.intoElem();
        while (xml.findElem(null)) {
          element = xml.getTagName();
          if (element == "chance") {
            critical.chance = parseInt(xml.getData());
          } else if (element == "hits_required") {
            critical.hitsRequired = parseInt(xml.getData());
          } else if (element == "random_damage") {
            critical.randomDamage = parseInt(xml.getData());
            critical.randomDamageDefined = true;
          } else if (element == "fixed_damage") {
            critical.fixedDamage = parseInt(xml.getData());
            critical.fixedDamageDefined = true;
          } else if (element == "severtype") {
            final s = game.severtypeStringToEnum(xml.getData());
            if (s != -1) {
              critical.severtype = s;
              critical.severtypeDefined = true;
            }
          }
        }
        xml.outOfElem();
      } else if (element == "fire") {
        xml.intoElem();
        while (xml.findElem(null)) {
          element = xml.getTagName();
          if (element == "chance") {
            fire.chance = parseInt(xml.getData());
          } else if (element == "chance_causes_debris") {
            fire.chanceCausesDebris = parseInt(xml.getData());
          }
        }
        xml.outOfElem();
      }
    }
    if (!bruises && !tears && !cuts && !burns && !shoots) {
      bruises = true;
    }
  }

  final TerraSimulation game;
  int priority = 0;
  bool ranged = false;
  bool thrown = false;
  String ammotype = '';
  bool usesAmmo = false;
  String attackDescription = '';
  String hitDescription = '';
  bool alwaysDescribeHit = false;
  bool canBackstab = false;
  String hitPunctuation = '';
  int skill = 0;
  int accuracyBonus = 0;
  int numberAttacks = 0;
  int successiveAttacksDifficulty = 0;
  int strengthMin = 0;
  int strengthMax = 0;
  int randomDamage = 0;
  int fixedDamage = 0;
  bool bruises = false;
  bool tears = false;
  bool cuts = false;
  bool burns = false;
  bool shoots = false;
  bool bleeding = false;
  int severtype = 0;
  bool damagesArmor = false;
  int armorpiercing = 0;
  int stunChance = 0;
  int armorPenetration = 0;
  int bloodDrainPercent = 0;

  void applyHitEffects(Creature attacker, Creature target, int bloodBefore) {
    if (!target.alive ||
        bloodBefore <= 0 ||
        target.blood >= bloodBefore ||
        target.animalGloss == ANIMALGLOSS_TANK ||
        target.type == CREATURE_TANK) {
      return;
    }
    if (stunChance > 0 && target.blood > 0 && game.rng.draw(100) < stunChance) {
      target.stunned = math.max(target.stunned, 1);
    }
    if (bloodDrainPercent > 0 && attacker.alive && attacker != target) {
      final lost = bloodBefore - math.max(0, target.blood);
      attacker.blood = math.min(
        100,
        attacker.blood + lost * bloodDrainPercent ~/ 100,
      );
    }
  }

  int noDamageReductionForLimbsChance = 0;
  CriticalHit critical = CriticalHit();
  FireEffect fire = FireEffect();
}

class WeaponType extends ItemType {
  WeaponType(TerraSimulation game, String xmlstring) : super(game, xmlstring) {
    storedShortname = "UNDEF";
    storedCanThreatenHostages = true;
    storedProtectsAgainstKidnapping = true;
    storedLegality = 2;
    storedBashstrengthmod = 1.0;
    storedSuspicious = true;
    storedSize = 15;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final element = xml.getTagName();
      if (element == "shortname") {
        storedShortname = xml.getData();
        storedShortnameDefined = true;
      } else if (element == "shortname_future") {
        storedShortnameFuture = xml.getData();
        storedShortnameFutureDefined = true;
      } else if (element == "name_sub_1") {
        storedNameSub1 = xml.getData();
        storedNameSub1Defined = true;
      } else if (element == "name_sub_2") {
        storedNameSub2 = xml.getData();
        storedNameSub2Defined = true;
      } else if (element == "name_future_sub_1") {
        storedNameFutureSub1 = xml.getData();
        storedNameFutureSub1Defined = true;
      } else if (element == "name_future_sub_2") {
        storedNameFutureSub2 = xml.getData();
        storedNameFutureSub2Defined = true;
      } else if (element == "shortname_sub_1") {
        storedShortnameSub1 = xml.getData();
        storedShortnameSub1Defined = true;
      } else if (element == "shortname_sub_2") {
        storedShortnameSub2 = xml.getData();
        storedShortnameSub2Defined = true;
      } else if (element == "shortname_future_sub_1") {
        storedShortnameFutureSub1 = xml.getData();
        storedShortnameFutureSub1Defined = true;
      } else if (element == "shortname_future_sub_2") {
        storedShortnameFutureSub2 = xml.getData();
        storedShortnameFutureSub2Defined = true;
      } else if (element == "can_take_hostages") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCanTakeHostages = true;
        } else if (b == 0) {
          storedCanTakeHostages = false;
        }
      } else if (element == "threatening") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedThreatening = true;
        } else if (b == 0) {
          storedThreatening = false;
        }
      } else if (element == "can_threaten_hostages") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCanThreatenHostages = true;
        } else if (b == 0) {
          storedCanThreatenHostages = false;
        }
      } else if (element == "protects_against_kidnapping") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedProtectsAgainstKidnapping = true;
        } else if (b == 0) {
          storedProtectsAgainstKidnapping = false;
        }
      } else if (element == "musical_attack") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedMusicalAttack = true;
        } else if (b == 0) {
          storedMusicalAttack = false;
        }
      } else if (element == "instrument") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedInstrument = true;
        } else if (b == 0) {
          storedInstrument = false;
        }
      } else if (element == "graffiti") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCanGraffiti = true;
        } else if (b == 0) {
          storedCanGraffiti = false;
        }
      } else if (element == "legality") {
        storedLegality = parseInt(xml.getData());
      } else if (element == "bashstrengthmod") {
        storedBashstrengthmod = parseInt(xml.getData()).toDouble() / 100.0;
      } else if (element == "auto_break_locks") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedAutoBreakLock = true;
        } else if (b == 0) {
          storedAutoBreakLock = false;
        }
      } else if (element == "suspicious") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedSuspicious = true;
        } else if (b == 0) {
          storedSuspicious = false;
        }
      } else if (element == "size") {
        storedSize = parseInt(xml.getData());
      } else if (element == "attack") {
        final attack = Attack(game, xml.getSubDoc());
        int i = 0;
        for (
          i = 0;
          i < storedAttacks.length &&
              attack.priority >= storedAttacks[i].priority;
          i++
        ) {}
        storedAttacks.insert(i, attack);
      }
    }
    if (!storedShortnameDefined) {
      if (usesAmmo() && name().length <= 9 || name().length <= 14) {
        storedShortname = name();
      }
    } else {
      if (storedShortname.length > 9 && usesAmmo()) {
        storedShortname = resizeText(storedShortname, 9, 0);
      } else if (storedShortname.length > 14) {
        storedShortname = resizeText(storedShortname, 14, 0);
      }
    }
  }

  String storedNameSub1 = '';
  String storedNameSub2 = '';
  bool storedNameSub1Defined = false;
  bool storedNameSub2Defined = false;
  String storedNameFutureSub1 = '';
  String storedNameFutureSub2 = '';
  bool storedNameFutureSub1Defined = false;
  bool storedNameFutureSub2Defined = false;
  String storedShortname = '';
  String storedShortnameFuture = '';
  bool storedShortnameDefined = false;
  bool storedShortnameFutureDefined = false;
  String storedShortnameSub1 = '';
  String storedShortnameSub2 = '';
  bool storedShortnameSub1Defined = false;
  bool storedShortnameSub2Defined = false;
  String storedShortnameFutureSub1 = '';
  String storedShortnameFutureSub2 = '';
  bool storedShortnameFutureSub1Defined = false;
  bool storedShortnameFutureSub2Defined = false;
  bool storedCanTakeHostages = false;
  bool storedThreatening = false;
  bool storedCanThreatenHostages = false;
  bool storedProtectsAgainstKidnapping = false;
  bool storedMusicalAttack = false;
  bool storedInstrument = false;
  int storedLegality = 0;
  double storedBashstrengthmod = 0;
  bool storedSuspicious = false;
  int storedSize = 0;
  bool storedCanGraffiti = false;
  bool storedAutoBreakLock = false;
  List<Attack> storedAttacks = <Attack>[];

  @override
  bool isWeapon() {
    return true;
  }

  // Returns if the weapon type can be used to take hostages without causing
  // alarm.
  bool canTakeHostages() {
    return storedCanTakeHostages;
  }

  // Returns if the weapon type can be used to threaten landlords.
  bool isThreatening() {
    return storedThreatening;
  }

  bool canThreatenHostages() {
    return storedCanThreatenHostages;
  }

  bool protectsAgainstKidnapping() {
    return storedProtectsAgainstKidnapping;
  }

  // Returns if the weapon will use a musical attack in combat.
  bool hasMusicalAttack() {
    return storedMusicalAttack;
  }

  // Returns whether the weapon type is considered an instrument when fund
  // raising with music.
  bool isInstrument() {
    return storedInstrument;
  }

  // Returns the most liberal gun control law for the weapon to be legal.
  // -2, -1, 0, 1 and 2 for C+, C, M, L and L+ respectively. -3 always illegal.
  int getLegality() {
    return storedLegality;
  }

  // Returns the bash bonus provided by the weapon type.
  double getBashstrengthmod() {
    return storedBashstrengthmod;
  }

  bool isSuspicious() {
    return storedSuspicious;
  }

  // Returns the size of the weapon type. Used for concealment under clothes.
  int getSize() {
    return storedSize;
  }

  // Gives a reference to the vector of all possible attacks made by the
  // weapon type.
  List<Attack> getAttacks() {
    return storedAttacks;
  }

  // Checks if the given clip type is used by any of the weapon's attacks.
  bool acceptsClipType(ClipType c) {
    return acceptsAmmoName(c.getIdname());
  }

  // Returns if the weapon type should always succeed breaking locks.
  bool autoBreaksLocks() {
    return storedAutoBreakLock;
  }

  // Returns if the weapon type can be used to make graffiti.
  bool canGraffiti() {
    return storedCanGraffiti;
  }

  @override
  String getName([int subtype = 0]) {
    if (subtype == 0) {
      return super.getName();
    } else if (subtype == 1) {
      if (storedNameFutureSub1Defined && game.year >= 2100) {
        return storedNameFutureSub1;
      } else if (storedNameSub1Defined) {
        return storedNameSub1;
      } else {
        return super.getName();
      }
    } else if (subtype == 2) {
      if (storedNameFutureSub2Defined && game.year >= 2100) {
        return storedNameFutureSub2;
      } else if (storedNameSub2Defined) {
        return storedNameSub2;
      } else {
        return super.getName();
      }
    } else {
      return super.getName();
    }
  }

  String getShortname(int subtype) {
    if (subtype > 2) {
      return storedShortname;
    } else if (subtype == 1) {
      if (storedShortnameFutureSub1Defined && game.year >= 2100) {
        return storedShortnameFutureSub1;
      } else if (game.year >= 2100 &&
          storedNameFutureSub1Defined &&
          storedNameFutureSub1.length <= 14) {
        return storedNameFutureSub1;
      } else if (storedShortnameSub1Defined) {
        return storedShortnameSub1;
      } else if (storedNameSub1Defined && storedNameSub1.length <= 14) {
        return storedNameSub1;
      }
    } else if (subtype == 2) {
      if (storedShortnameFutureSub2Defined && game.year >= 2100) {
        return storedShortnameFutureSub2;
      } else if (game.year >= 2100 &&
          storedNameFutureSub2Defined &&
          storedNameFutureSub2.length <= 14) {
        return storedNameFutureSub2;
      } else if (storedShortnameSub2Defined) {
        return storedShortnameSub2;
      } else if (storedNameSub2Defined && storedNameSub2.length <= 14) {
        return storedNameSub2;
      }
    }
    if (storedShortnameFutureDefined && game.year >= 2100) {
      return storedShortnameFuture;
    } else if (game.year >= 2100 &&
        nameFutureDefined() &&
        nameFuture().length <= 14) {
      return nameFuture();
    } else {
      return storedShortname;
    }
  }

  bool usesAmmo() {
    for (int i = 0; i < storedAttacks.length; i++) {
      if (storedAttacks[i].usesAmmo) {
        return true;
      }
    }
    return false;
  }

  bool acceptsAmmoName(String clipname) {
    for (int i = 0; i < storedAttacks.length; i++) {
      if (storedAttacks[i].ammotype == clipname) {
        return true;
      }
    }
    return false;
  }

  bool isRanged() {
    for (int i = 0; i < storedAttacks.length; i++) {
      if (storedAttacks[i].ranged) {
        return true;
      }
    }
    return false;
  }

  bool isThrowable() {
    for (int i = 0; i < storedAttacks.length; i++) {
      if (storedAttacks[i].thrown) {
        return true;
      }
    }
    return false;
  }

  bool isLegal() {
    return storedLegality >= game.laws[LAW_GUNCONTROL];
  }
}

class CriticalHit {
  CriticalHit() {
    hitsRequired = 1;
    randomDamage = 1;
    fixedDamage = 1;
  }

  int chance = 0;
  int hitsRequired = 0;
  int randomDamage = 0;
  bool randomDamageDefined = false;
  int fixedDamage = 0;
  bool fixedDamageDefined = false;
  int severtype = 0;
  bool severtypeDefined = false;
}

class FireEffect {
  FireEffect();

  int chance = 0;
  int chanceCausesDebris = 0;
}
