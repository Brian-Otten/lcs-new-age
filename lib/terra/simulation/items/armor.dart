// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Armor extends Item {
  Armor(TerraSimulation game, ArmorType seed, int quality, int number)
    : super.fromType(game, seed, number) {
    storedQuality = quality;
  }

  Armor.fromXml(TerraSimulation game, String inputXml)
    : super.fromXml(game, inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "bloody") {
        storedBloody = game.parseBool(xml.getData()) == 1;
      } else if (tag == "damaged") {
        storedDamaged = game.parseBool(xml.getData()) == 1;
      } else if (tag == "quality") {
        storedQuality = parseInt(xml.getData());
      }
    }
  }

  Armor.copy(TerraSimulation game, Armor other) : super.copy(game, other) {
    storedBloody = other.storedBloody;
    storedDamaged = other.storedDamaged;
    storedQuality = other.storedQuality;
  }

  bool storedBloody = false;
  bool storedDamaged = false;
  int storedQuality = 0;

  @override
  Armor? clone() {
    return Armor.copy(game, this);
  }

  @override
  bool isArmor() {
    return true;
  }

  int getQuality() {
    return storedQuality;
  }

  bool isDamaged() {
    return storedDamaged;
  }

  bool isBloody() {
    return storedBloody;
  }

  void cleanAndRepair() {
    storedDamaged = false;
    storedBloody = false;
  }

  @override
  bool isGoodForSale() {
    return !storedBloody && !storedDamaged;
  }

  @override
  String showXml() {
    final xml = XmlRecord();
    xml.addElem("armor", null, 0);
    xml.intoElem();
    addBaseValues(xml);
    xml.addElem("bloody", storedBloody ? "true" : "false", 0);
    xml.addElem("damaged", storedDamaged ? "true" : "false", 0);
    xml.addElem("quality", storedQuality.toString(), 0);
    return xml.getDoc();
  }

  @override
  String equipTitle() {
    return armorTitle(false);
  }

  String armorTitle(bool full) {
    String et = full ? getName() : getShortname();
    if (storedQuality <= getQualityLevels() &&
        (storedBloody || storedDamaged || storedQuality > 1)) {
      et += "[";
      if (storedQuality > 9) {
        et += "X";
      } else if (storedQuality > 1) {
        et += storedQuality.toString();
      }
      if (storedBloody) {
        et += "B";
      }
      if (storedDamaged) {
        et += "D";
      }
      et += "]";
    }
    return et;
  }

  @override
  Armor? split(int number) {
    if (number > storedNumber) {
      number = storedNumber;
    }
    final Armor? newi = clone();
    newi!.storedNumber = number;
    storedNumber -= number;
    return newi;
  }

  @override
  bool merge(Item i) {
    if (i.isArmor() && isSameType(i)) {
      final Armor a = i as Armor;
      if ((storedBloody ? 1 : 0) == (a.storedBloody ? 1 : 0) &&
          (storedDamaged ? 1 : 0) == (a.storedDamaged ? 1 : 0) &&
          storedQuality == a.storedQuality) {
        increaseNumber(a.getNumber());
        a.setNumber(0);
        return true;
      }
    }
    return false;
  }

  bool decreaseQuality(int decrease) {
    storedQuality += decrease;
    if (storedQuality < 1) {
      storedQuality = 1;
    }
    return storedQuality <= getQualityLevels();
  }

  @override
  bool sortCompareSpecial(Item? other) {
    if (other != null) {
      final thisi = game.armorTypeIndex(typeName());
      final otheri = game.armorTypeIndex(other.getItemtypename());
      if (thisi < otheri || otheri == -1) {
        return false;
      } else if (thisi > otheri && otheri != -1) {
        return true;
      } else if (other.isArmor()) {
        final Armor? a = other as Armor?;
        if (storedQuality < a!.storedQuality) {
          return false;
        } else if (storedQuality > a.storedQuality) {
          return true;
        } else if ((storedDamaged ? 1 : 0) != (a.storedDamaged ? 1 : 0)) {
          return storedDamaged;
        } else if ((storedBloody ? 1 : 0) != (a.storedBloody ? 1 : 0)) {
          return storedBloody;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  void setDamaged(bool d) {
    if (canGetDamaged() || !d) {
      storedDamaged = d;
    }
  }

  void setBloody(bool b) {
    if (canGetBloody() || !b) {
      storedBloody = b;
    }
  }

  @override
  String getName() {
    if (storedQuality <= getQualityLevels()) {
      return game.armorTypes[game.armorTypeIndex(typeName())].getName();
    } else {
      return ruinedName;
    }
  }

  String getShortname() {
    if (storedQuality <= getQualityLevels()) {
      return game.armorTypes[game.armorTypeIndex(typeName())].getShortname();
    } else {
      return ruinedName;
    }
  }

  @override
  int getFencevalue() {
    if (storedQuality <= getQualityLevels()) {
      return game.armorTypes[game.armorTypeIndex(typeName())].getFencevalue() ~/
          storedQuality;
    } else {
      return 0;
    }
  }

  int getMakeDifficulty() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getMakeDifficulty();
  }

  int getMakePrice() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getMakePrice();
  }

  bool deathsquadLegality() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .deathsquadLegality();
  }

  bool canGetBloody() {
    return game.armorTypes[game.armorTypeIndex(typeName())].canGetBloody();
  }

  bool canGetDamaged() {
    return game.armorTypes[game.armorTypeIndex(typeName())].canGetDamaged();
  }

  int getArmor(int bodypart) {
    return game.armorTypes[game.armorTypeIndex(typeName())].getArmor(bodypart);
  }

  bool hasFireprotection() {
    return game.armorTypes[game.armorTypeIndex(typeName())].hasFireprotection();
  }

  bool covers(int bodypart) {
    return game.armorTypes[game.armorTypeIndex(typeName())].covers(bodypart);
  }

  bool concealsFace() {
    return game.armorTypes[game.armorTypeIndex(typeName())].concealsFace();
  }

  int getInterrogationBasepower() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .getInterrogationBasepower();
  }

  int getInterrogationAssaultbonus() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .getInterrogationAssaultbonus();
  }

  int getInterrogationDrugbonus() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .getInterrogationDrugbonus();
  }

  int getProfessionalism() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .getProfessionalism();
  }

  int getStealthValue() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getStealthValue();
  }

  int getWeaponsizeConcealment() {
    return game.armorTypes[game.armorTypeIndex(typeName())]
        .getWeaponsizeConcealment();
  }

  bool concealsWeapon(Weapon weapon) {
    return game.armorTypes[game.armorTypeIndex(typeName())].concealsWeaponsize(
      weapon.getSize(),
    );
  }

  bool concealsWeaponType(WeaponType weapon) {
    return game.armorTypes[game.armorTypeIndex(typeName())].concealsWeaponType(
      weapon,
    );
  }

  bool concealsWeaponsize(int weaponsize) {
    return game.armorTypes[game.armorTypeIndex(typeName())].concealsWeaponsize(
      weaponsize,
    );
  }

  bool isMask() {
    return game.armorTypes[game.armorTypeIndex(typeName())].isMask();
  }

  bool isSurpriseMask() {
    return game.armorTypes[game.armorTypeIndex(typeName())].isSurpriseMask();
  }

  String getDescription() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getDescription();
  }

  int getDurability() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getDurability();
  }

  int getQualityLevels() {
    return game.armorTypes[game.armorTypeIndex(typeName())].getQualityLevels();
  }
}
