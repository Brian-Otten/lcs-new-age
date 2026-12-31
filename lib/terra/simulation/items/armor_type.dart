// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class ArmorType extends ItemType {
  ArmorType(TerraSimulation game, String xmlstring) : super(game, xmlstring) {
    storedCanGetBloody = true;
    storedCanGetDamaged = true;
    storedCoverBody = true;
    storedCoverArms = true;
    storedCoverLegs = true;
    storedShortname = "UNDEF";
    storedShortnameFuture = "UNDEF";
    storedProfessionalism = 2;
    storedConcealWeaponsize = 5;
    storedDescription = "UNDEF";
    storedQualityLevels = 4;
    storedDurability = 10;
    _readArmor(xmlstring);
  }

  ArmorType.inherited(TerraSimulation game, ArmorType base, String xmlstring)
    : super.inherited(game, base, xmlstring) {
    storedMakeDifficulty = base.storedMakeDifficulty;
    storedMakePrice = base.storedMakePrice;
    storedDeathsquadLegality = base.storedDeathsquadLegality;
    storedCanGetBloody = base.storedCanGetBloody;
    storedCanGetDamaged = base.storedCanGetDamaged;
    storedStealthValue = base.storedStealthValue;
    storedArmorBody = base.storedArmorBody;
    storedArmorHead = base.storedArmorHead;
    storedArmorLimbs = base.storedArmorLimbs;
    storedFireprotection = base.storedFireprotection;
    storedCoverHead = base.storedCoverHead;
    storedCoverBody = base.storedCoverBody;
    storedCoverArms = base.storedCoverArms;
    storedCoverLegs = base.storedCoverLegs;
    storedConcealFace = base.storedConcealFace;
    storedShortname = base.storedShortname;
    storedShortnameFuture = base.storedShortnameFuture;
    storedShortnameDefined = base.storedShortnameDefined;
    storedShortnameFutureDefined = base.storedShortnameFutureDefined;
    storedInterrogationBasepower = base.storedInterrogationBasepower;
    storedInterrogationAssaultbonus = base.storedInterrogationAssaultbonus;
    storedInterrogationDrugbonus = base.storedInterrogationDrugbonus;
    storedProfessionalism = base.storedProfessionalism;
    storedConcealWeaponsize = base.storedConcealWeaponsize;
    storedMask = base.storedMask;
    storedSurpriseMask = base.storedSurpriseMask;
    storedDescription = base.storedDescription;
    storedQualityLevels = base.storedQualityLevels;
    storedDurability = base.storedDurability;
    _readArmor(xmlstring);
  }

  int storedMakeDifficulty = 0;
  int storedMakePrice = 0;
  bool storedDeathsquadLegality = false;
  bool storedCanGetBloody = false;
  bool storedCanGetDamaged = false;
  int storedStealthValue = 0;
  int storedArmorBody = 0;
  int storedArmorHead = 0;
  int storedArmorLimbs = 0;
  bool storedFireprotection = false;
  bool storedCoverHead = false;
  bool storedCoverBody = false;
  bool storedCoverArms = false;
  bool storedCoverLegs = false;
  bool storedConcealFace = false;
  String storedShortname = '';
  String storedShortnameFuture = '';
  bool storedShortnameDefined = false;
  bool storedShortnameFutureDefined = false;
  int storedInterrogationBasepower = 0;
  int storedInterrogationAssaultbonus = 0;
  int storedInterrogationDrugbonus = 0;
  int storedProfessionalism = 0;
  int storedConcealWeaponsize = 0;
  // For masks:
  bool storedMask = false;
  bool storedSurpriseMask = false;
  String storedDescription = '';
  int storedQualityLevels = 0;
  int storedDurability = 0;

  @override
  bool isArmor() {
    return true;
  }

  int getMakeDifficulty() {
    return storedMakeDifficulty;
  }

  int getMakePrice() {
    return storedMakePrice;
  }

  int getQualityLevels() {
    return storedQualityLevels;
  }

  int getDurability() {
    return storedDurability;
  }

  // Returns if making the armor should only be possible when death penalty
  // and police behavior laws are arch-conservative, ie when death squads
  // roam.
  bool deathsquadLegality() {
    return storedDeathsquadLegality;
  }

  bool canGetBloody() {
    return storedCanGetBloody;
  }

  bool canGetDamaged() {
    return storedCanGetDamaged;
  }

  bool hasFireprotection() {
    return storedFireprotection;
  }

  // Returns if the armor type conceals the wearer's face. (Not actually used anywhere.)
  bool concealsFace() {
    return storedConcealFace;
  }

  // Returns the stealth bonus given by the armor
  int getStealthValue() {
    return storedStealthValue;
  }

  int getInterrogationBasepower() {
    return storedInterrogationBasepower;
  }

  int getInterrogationAssaultbonus() {
    return storedInterrogationAssaultbonus;
  }

  int getInterrogationDrugbonus() {
    return storedInterrogationDrugbonus;
  }

  // Returns value for professional appearance. Used when soliciting donations.
  int getProfessionalism() {
    return storedProfessionalism;
  }

  // Returns the largest weapon size concealed by the armor type.
  int getWeaponsizeConcealment() {
    return storedConcealWeaponsize;
  }

  // Checks if the armor type conceals the given weapon.
  bool concealsWeaponType(WeaponType weapon) {
    return concealsWeaponsize(weapon.getSize());
  }

  // For masks:
  bool isMask() {
    return storedMask;
  }

  bool isSurpriseMask() {
    return storedSurpriseMask;
  }

  String getDescription() {
    return storedDescription;
  }

  void _readArmor(String xmlstring) {
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      String element = xml.getTagName();
      if (element == "make_difficulty") {
        storedMakeDifficulty = parseInt(xml.getData());
      } else if (element == "make_price") {
        storedMakePrice = parseInt(xml.getData());
      } else if (element == "deathsquad_legality") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedDeathsquadLegality = true;
        } else if (b == 0) {
          storedDeathsquadLegality = false;
        }
      } else if (element == "can_get_bloody") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCanGetBloody = true;
        } else if (b == 0) {
          storedCanGetBloody = false;
        }
      } else if (element == "can_get_damaged") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCanGetDamaged = true;
        } else if (b == 0) {
          storedCanGetDamaged = false;
        }
      } else if (element == "armor") {
        xml.intoElem();
        while (xml.findElem(null)) {
          element = xml.getTagName();
          if (element == "body") {
            storedArmorBody = parseInt(xml.getData());
          } else if (element == "head") {
            storedArmorHead = parseInt(xml.getData());
          } else if (element == "limbs") {
            storedArmorLimbs = parseInt(xml.getData());
          } else if (element == "fireprotection") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedFireprotection = true;
            } else if (b == 0) {
              storedFireprotection = false;
            }
          }
        }
        xml.outOfElem();
      } else if (element == "body_covering") {
        xml.intoElem();
        while (xml.findElem(null)) {
          element = xml.getTagName();
          if (element == "body") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedCoverBody = true;
            } else if (b == 0) {
              storedCoverBody = false;
            }
          } else if (element == "head") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedCoverHead = true;
            } else if (b == 0) {
              storedCoverHead = false;
            }
          } else if (element == "arms") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedCoverArms = true;
            } else if (b == 0) {
              storedCoverArms = false;
            }
          } else if (element == "legs") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedCoverLegs = true;
            } else if (b == 0) {
              storedCoverLegs = false;
            }
          } else if (element == "conceals_face") {
            final b = game.parseBool(xml.getData());
            if (b == 1) {
              storedConcealFace = true;
            } else if (b == 0) {
              storedConcealFace = false;
            }
          }
        }
        xml.outOfElem();
      } else if (element == "shortname") {
        storedShortname = xml.getData();
        storedShortnameDefined = true;
        if (storedShortname.length > 14) {
          storedShortname = resizeText(storedShortname, 14, 0);
        }
      } else if (element == "interrogation") {
        xml.intoElem();
        while (xml.findElem(null)) {
          if (element == "basepower") {
            storedInterrogationBasepower = parseInt(xml.getData());
          } else if (element == "assaultbonus") {
            storedInterrogationAssaultbonus = parseInt(xml.getData());
          } else if (element == "drugbonus") {
            storedInterrogationDrugbonus = parseInt(xml.getData());
          }
        }
        xml.outOfElem();
      } else if (element == "professionalism") {
        storedProfessionalism = parseInt(xml.getData());
      } else if (element == "conceal_weapon_size") {
        storedConcealWeaponsize = parseInt(xml.getData());
      } else if (element == "stealth_value") {
        storedStealthValue = parseInt(xml.getData());
      } else if (element == "mask") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedMask = true;
        } else if (b == 0) {
          storedMask = false;
        }
      } else if (element == "surprise") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedSurpriseMask = true;
        } else if (b == 0) {
          storedSurpriseMask = false;
        }
      } else if (element == "description") {
        storedDescription = xml.getData();
      } else if (element == "qualitylevels") {
        storedQualityLevels = math.max(1, parseInt(xml.getData()));
      } else if (element == "durability") {
        storedDurability = math.max(0, parseInt(xml.getData()));
      }
    }
    if (!storedShortnameDefined && name().length <= 14) {
      storedShortname = name();
    }
  }

  int getArmor(int bodypart) {
    if (covers(bodypart)) {
      switch (bodypart) {
        case BODYPART_HEAD:
          return storedArmorHead;
        case BODYPART_BODY:
          return storedArmorBody;
        case BODYPART_ARM_RIGHT:
        case BODYPART_ARM_LEFT:
          return storedArmorLimbs;
        case BODYPART_LEG_RIGHT:
        case BODYPART_LEG_LEFT:
          return storedArmorLimbs;
      }
    }
    return 0;
  }

  bool covers(int bodypart) {
    switch (bodypart) {
      case BODYPART_HEAD:
        return storedCoverHead;
      case BODYPART_BODY:
        return storedCoverBody;
      case BODYPART_ARM_RIGHT:
      case BODYPART_ARM_LEFT:
        return storedCoverArms;
      case BODYPART_LEG_RIGHT:
      case BODYPART_LEG_LEFT:
        return storedCoverLegs;
    }
    return false;
  }

  String getShortname() {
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

  bool concealsWeaponsize(int weaponsize) {
    return storedConcealWeaponsize >= weaponsize;
  }
}
