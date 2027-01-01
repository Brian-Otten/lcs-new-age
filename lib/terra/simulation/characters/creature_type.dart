// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class CreatureType {
  CreatureType(this.game, String xmlstring) {
    storedAge = Interval(game);
    storedAttributePoints = Interval(game);
    storedAttributes = List<Interval>.generate(
      7,
      (_) => Interval(game),
      growable: false,
    );
    storedInfiltration = Interval(game);
    storedJuice = Interval(game);
    storedMoney = Interval(game);
    storedSkills = List<Interval>.generate(
      34,
      (_) => Interval(game),
      growable: false,
    );
    storedAge = Interval.range(game, 18, 57);
    storedAlignmentPublicMood = true;
    storedAttributePoints = Interval.single(game, 40);
    storedGenderLiberal = GENDER_RANDOM;
    storedGenderConservative = GENDER_RANDOM;
    storedInfiltration = Interval.single(game, 0);
    storedJuice = Interval.single(game, 0);
    storedMoney = Interval.range(game, 20, 40);
    for (int i = 0; i < ATTNUM; i++) {
      storedAttributes[i].setInterval(1, 10);
    }
    storedId = game.creatureTypeCount++;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    storedAimPreference = AIM_PREFERENCE_HEART;
    storedIdname = xml.getAttrib("idname");
    if (storedIdname.isEmpty) {
      storedIdname = "LACKS IDNAME $storedId";
      game.xmlLog.log("Creature type $storedId lacks idname.");
    }
    storedType = game.creaturetypeStringToEnum(storedIdname);
    xml.intoElem();
    // Loop over all the elements inside the creaturetype element.
    while (xml.findElem(null)) {
      final element = xml.getTagName();
      if (element == "alignment") {
        final alignment = xml.getData();
        if (alignment == "PUBLIC MOOD") {
          storedAlignmentPublicMood = true;
        } else if (alignment == "LIBERAL") {
          storedAlignment = ALIGN_LIBERAL;
          storedAlignmentPublicMood = false;
        } else if (alignment == "MODERATE") {
          storedAlignment = ALIGN_MODERATE;
          storedAlignmentPublicMood = false;
        } else if (alignment == "CONSERVATIVE") {
          storedAlignment = ALIGN_CONSERVATIVE;
          storedAlignmentPublicMood = false;
        } else {
          game.xmlLog.log("Invalid alignment for $storedIdname: $alignment");
        }
      } else if (element == "age") {
        final age = xml.getData();
        if (age == "DOGYEARS") {
          storedAge.setInterval(2, 6);
        } else if (age == "CHILD") {
          storedAge.setInterval(7, 10);
        } else if (age == "TEENAGER") {
          storedAge.setInterval(14, 17);
        } else if (age == "YOUNGADULT") {
          storedAge.setInterval(18, 35);
        } else if (age == "MATURE") {
          storedAge.setInterval(20, 59);
        } else if (age == "GRADUATE") {
          storedAge.setInterval(26, 59);
        } else if (age == "MIDDLEAGED") {
          storedAge.setInterval(35, 59);
        } else if (age == "SENIOR") {
          storedAge.setInterval(65, 94);
        } else {
          game.assignInterval(storedAge, age, storedIdname, element);
        }
      } else if (element == "attribute_points") {
        game.assignInterval(
          storedAttributePoints,
          xml.getData(),
          storedIdname,
          element,
        );
      } else if (element == "attributes") {
        while (xml.findChildElem(null)) {
          final attribute = game.attributeStringToEnum(xml.getChildTagName());
          if (attribute != -1) {
            game.assignInterval(
              storedAttributes[attribute],
              xml.getChildData(),
              storedIdname,
              element,
            );
          } else {
            game.xmlLog.log(
              "Unknown attribute in $storedIdname: ${xml.getTagName()}",
            );
          }
        }
      } else if (element == "juice") {
        game.assignInterval(storedJuice, xml.getData(), storedIdname, element);
      } else if (element == "gender") {
        final gender = game.genderStringToEnum(xml.getData());
        if (gender != -1 && gender != GENDER_WHITEMALEPATRIARCH) {
          storedGenderLiberal = storedGenderConservative = gender;
        } else {
          game.xmlLog.log("Invalid gender for $storedIdname: ${xml.getData()}");
        }
      } else if (element == "infiltration") {
        game.assignInterval(
          storedInfiltration,
          xml.getData(),
          storedIdname,
          element,
        );
      } else if (element == "money") {
        game.assignInterval(storedMoney, xml.getData(), storedIdname, element);
      } else if (element == "skills") {
        while (xml.findChildElem(null)) {
          final skill = game.skillStringToEnum(xml.getChildTagName());
          if (skill != -1) {
            game.assignInterval(
              storedSkills[skill],
              xml.getChildData(),
              storedIdname,
              element,
            );
          } else {
            game.xmlLog.log(
              "Unknown skill for $storedIdname: ${xml.getChildTagName()}",
            );
          }
        }
      } else if (element == "armor") {
        if (game.armorTypeIndex(xml.getData()) != -1) {
          storedArmortypes.add(xml.getData());
        } else {
          game.xmlLog.log(
            "Invalid armor type for $storedIdname: ${xml.getData()}",
          );
        }
      } else if (element == "weapon") {
        storedWeaponsAndClips.add(
          WeaponsAndClips.fromXml(game, xml, storedIdname),
        );
      } else if (element == "aim_pref") {
        if (xml.getData() == "HEART") {
          storedAimPreference = AIM_PREFERENCE_HEART;
        }
        if (xml.getData() == "HEAD") {
          storedAimPreference = AIM_PREFERENCE_HEAD;
        } else {
          game.xmlLog.log("Bad aiming preference for $storedIdname: $element");
        }
      } else if (element == "encounter_name") {
        storedEncounterName = xml.getData();
      } else if (element == "type_name") {
        storedTypeName = xml.getData();
      } else {
        game.xmlLog.log("Unknown element for $storedIdname: $element");
      }
    }
    if (storedTypeName.isEmpty) {
      game.xmlLog.log("type_name not defined for $storedIdname.");
      storedTypeName = "UNDEFINED";
    }
    // If no weapon type has been given then use WEAPON_NONE.
    if (storedWeaponsAndClips.isEmpty) {
      storedWeaponsAndClips.add(
        WeaponsAndClips(game, "WEAPON_NONE", 1, "NONE", 0),
      );
    }
    // If no armor type has been given then use ARMOR_NONE.
    if (storedArmortypes.isEmpty) {
      storedArmortypes.add("ARMOR_NONE");
    }
  }

  final TerraSimulation game;
  int storedAimPreference = 0;
  String storedIdname = '';
  int storedId = 0;
  int storedType = 0;
  List<WeaponsAndClips> storedWeaponsAndClips = <WeaponsAndClips>[];
  List<String> storedArmortypes = <String>[];
  String storedTypeName = '';
  String storedEncounterName = '';
  late Interval storedAge;
  bool storedAlignmentPublicMood = false;
  int storedAlignment = 0;
  late Interval storedAttributePoints;
  late List<Interval> storedAttributes;
  int storedGenderLiberal = 0;
  int storedGenderConservative = 0;
  late Interval storedInfiltration;
  late Interval storedJuice;
  late Interval storedMoney;
  late List<Interval> storedSkills;

  String getIdname() {
    return storedIdname;
  }

  int getId() {
    return storedId;
  }

  int getType() {
    return storedType;
  }

  void makeCreature(Creature cr) {
    cr.typeIdname = storedIdname;
    cr.align = getAlignment();
    cr.age = storedAge.roll();
    cr.juice = storedJuice.roll();
    cr.genderLiberal = cr.genderConservative = rollGender();
    cr.infiltration = rollInfiltration();
    cr.money = storedMoney.roll();
    cr.name.setText(getEncounterName());
    for (int i = 0; i < SKILLNUM; i++) {
      cr.setSkill(i, storedSkills[i].roll());
    }
    giveArmor(cr);
    giveWeapon(cr);
  }

  int getAlignment() {
    if (storedAlignmentPublicMood) {
      final mood = game.publicMood(-1);
      int a = ALIGN_CONSERVATIVE;
      if (game.rng.draw(100) < mood) {
        a++;
      }
      if (game.rng.draw(100) < mood) {
        a++;
      }
      return a;
    } else {
      return storedAlignment;
    }
  }

  int rollGender() {
    final gender = game.rng.draw(2) + 1;
    switch (storedGenderLiberal) {
      case GENDER_NEUTRAL:
        return GENDER_NEUTRAL;
      case GENDER_MALE:
        return GENDER_MALE;
      case GENDER_FEMALE:
        return GENDER_FEMALE;
      case GENDER_MALE_BIAS:
        if (game.laws[LAW_WOMEN] == -2 ||
            game.laws[LAW_WOMEN] == -1 && game.rng.draw(25) != 0 ||
            game.laws[LAW_WOMEN] == 0 && game.rng.draw(10) != 0 ||
            game.laws[LAW_WOMEN] == 1 && game.rng.draw(4) != 0) {
          return GENDER_MALE;
        }
        continue fallThrough0To4;
      fallThrough0To4:
      case GENDER_FEMALE_BIAS:
        if (game.laws[LAW_WOMEN] == -2 ||
            game.laws[LAW_WOMEN] == -1 && game.rng.draw(25) != 0 ||
            game.laws[LAW_WOMEN] == 0 && game.rng.draw(10) != 0 ||
            game.laws[LAW_WOMEN] == 1 && game.rng.draw(4) != 0) {
          return GENDER_FEMALE;
        }
    }
    return gender;
  }

  double rollInfiltration() {
    return float32(storedInfiltration.roll().toDouble() / 100.0);
  }

  String getEncounterName() {
    if (storedEncounterName.isNotEmpty) {
      return storedEncounterName;
    } else {
      return getTypeName();
    }
  }

  String getTypeName() {
    switch (storedType) {
      case CREATURE_WORKER_SERVANT:
        if (game.laws[LAW_LABOR] == -2 && game.laws[LAW_CORPORATE] == -2) {
          return "Slave";
        }
      case CREATURE_WORKER_JANITOR:
        if (game.laws[LAW_LABOR] == 2) {
          return "Custodian";
        }
      case CREATURE_WORKER_SWEATSHOP:
        if (game.laws[LAW_LABOR] == 2 && game.laws[LAW_IMMIGRATION] == 2) {
          return "Migrant Worker";
        }
      case CREATURE_CARSALESMAN:
        if (game.laws[LAW_WOMEN] == -2) {
          return "Car Salesman";
        }
      case CREATURE_FIREFIGHTER:
        if (game.laws[LAW_FREESPEECH] == -2) {
          return "Fireman";
        }
      case CREATURE_TERRAVITAE_SPOUSE:
        if (storedGenderLiberal == GENDER_FEMALE) {
          return "Terra Vitae Wife";
        } else {
          return "Terra Vitae Husband";
        }
    }
    return storedTypeName;
  }

  void giveWeapon(Creature cr) {
    if (cr.isAnimal) return;
    final wc = game.rng.pick(storedWeaponsAndClips);
    if (wc.weapontype == "CIVILIAN") {
      giveWeaponCivilian(cr);
    } else if (wc.weapontype != "WEAPON_NONE") {
      final w = Weapon(
        game,
        game.weaponTypes[game.weaponTypeIndex(wc.weapontype)],
        wc.numberWeapons.roll(),
      );
      w.setNumber(math.min(w.getNumber(), 10));
      while (!w.empty()) {
        cr.giveWeapon(w, null);
      }
      if (wc.cliptype != "NONE") {
        final n = wc.numberClips.roll();
        cr.takeClipsByType(game.clipTypes[game.clipTypeIndex(wc.cliptype)], n);
        cr.reload(false);
      }
    }
  }

  void giveWeaponCivilian(Creature cr) {
    if (game.laws[LAW_GUNCONTROL] == -1 && game.rng.draw(30) == 0) {
      cr.giveWeaponType(
        game.weaponTypes[game.weaponTypeIndex("WEAPON_REVOLVER_38")],
        null,
      );
      cr.takeClipsByType(game.clipTypes[game.clipTypeIndex("CLIP_38")], 4);
      cr.reload(false);
    } else if (game.laws[LAW_GUNCONTROL] == -2) {
      if (game.rng.draw(10) == 0) {
        cr.giveWeaponType(
          game.weaponTypes[game.weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
          null,
        );
        cr.takeClipsByType(game.clipTypes[game.clipTypeIndex("CLIP_9")], 4);
        cr.reload(false);
      } else if (game.rng.draw(9) == 0) {
        cr.giveWeaponType(
          game.weaponTypes[game.weaponTypeIndex("WEAPON_SEMIPISTOL_45")],
          null,
        );
        cr.takeClipsByType(game.clipTypes[game.clipTypeIndex("CLIP_45")], 4);
        cr.reload(false);
      }
    }
  }

  void giveArmor(Creature cr) {
    final str = game.rng.pick(storedArmortypes);
    if (str != "ARMOR_NONE") {
      cr.giveArmorType(game.armorTypes[game.armorTypeIndex(str)], null);
    }
  }
}

class WeaponsAndClips {
  WeaponsAndClips(
    this.game,
    String weapon,
    int weapons,
    String clip,
    int clips,
  ) {
    numberWeapons = Interval(game);
    numberClips = Interval(game);
    weapontype = weapon;
    numberWeapons = Interval.single(game, weapons);
    cliptype = clip;
    numberClips = Interval.single(game, clips);
  }

  WeaponsAndClips.fromXml(this.game, XmlRecord xml, String owner) {
    numberWeapons = Interval(game);
    numberClips = Interval(game);
    numberWeapons = Interval.single(game, 1);
    cliptype = "APPROPRIATE";
    numberClips = Interval.single(game, 4);
    weapontype = xml.getData();
    // Read in values.
    if (weapontype.isEmpty) {
      while (xml.findChildElem(null)) {
        final element = xml.getChildTagName();
        if (element == "type") {
          weapontype = xml.getChildData();
        } else if (element == "number_weapons") {
          game.assignInterval(
            numberWeapons,
            xml.getChildData(),
            owner,
            element,
          );
        } else if (element == "cliptype") {
          cliptype = xml.getChildData();
        } else if (element == "number_clips") {
          game.assignInterval(numberClips, xml.getChildData(), owner, element);
        } else {
          game.xmlLog.log("Unknown element for weapon in $owner: $element");
        }
      }
    }
    // Check values.
    if (weapontype != "CIVILIAN") {
      if (game.weaponTypeIndex(weapontype) == -1) {
        game.xmlLog.log("Invalid weapon type for $owner: $weapontype");
        weapontype = "WEAPON_NONE";
        cliptype = "NONE";
      } else {
        final attacks = game.weaponTypes[game.weaponTypeIndex(weapontype)]
            .getAttacks();
        // Find a usable clip type for the weapon.
        if (cliptype == "APPROPRIATE") {
          cliptype = "NONE";
          for (int i = 0; i < attacks.length; i++) {
            if (attacks[i].usesAmmo) {
              cliptype = attacks[i].ammotype;
              break;
            }
          }
        } else if (game.clipTypeIndex(cliptype) != -1) {
          int i = 0;
          for (
            i = 0;
            i < attacks.length && cliptype != attacks[i].ammotype;
            i++
          ) {}
          if (i == attacks.length) {
            game.xmlLog.log(
              "In $owner, ${cliptype}can not be used by $weapontype.",
            );
            cliptype = "NONE";
          }
        } else {
          game.xmlLog.log("Invalid clip type for $owner: $cliptype");
          cliptype = "NONE";
        }
      }
    }
  }

  final TerraSimulation game;
  String weapontype = '';
  late Interval numberWeapons;
  String cliptype = '';
  late Interval numberClips;
}

extension CreatureTypeRules on TerraSimulation {
  // Assign a value to an Interval from a string or log error.
  void assignInterval(Interval i, String value, String owner, String element) {
    if (!i.parseInterval(value)) {
      xmlLog.log("Invalid interval for $element in $owner: $value");
    }
  }
}
