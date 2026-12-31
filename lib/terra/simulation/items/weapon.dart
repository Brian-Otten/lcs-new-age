// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Weapon extends Item {
  Weapon(super.game, WeaponType super.seed, super.number) : super.fromType();

  Weapon.fromXml(TerraSimulation game, String inputXml)
    : super.fromXml(game, inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "loaded_cliptype") {
        storedLoadedCliptype = xml.getData();
      } else if (tag == "ammo") {
        storedAmmo = parseInt(xml.getData());
      }
    }
  }

  Weapon.copy(TerraSimulation game, Weapon other) : super.copy(game, other) {
    storedLoadedCliptype = other.storedLoadedCliptype;
    storedAmmo = other.storedAmmo;
  }

  String storedLoadedCliptype = '';
  int storedAmmo = 0;

  @override
  Weapon? clone() {
    return Weapon.copy(game, this);
  }

  int getAmmoamount() {
    return storedAmmo;
  }

  void decreaseAmmo(int d) {
    storedAmmo -= d;
  }

  String getLoadedCliptypename() {
    return storedLoadedCliptype;
  }

  @override
  bool isWeapon() {
    return true;
  }

  @override
  String showXml() {
    final xml = XmlRecord();
    xml.addElem("weapon", null, 0);
    xml.intoElem();
    addBaseValues(xml);
    xml.addElem("loaded_cliptype", storedLoadedCliptype, 0);
    xml.addElem("ammo", storedAmmo.toString(), 0);
    return xml.getDoc();
  }

  @override
  String equipTitle() {
    String et = getName();
    if (storedAmmo > 0) {
      et += " ($storedAmmo)";
    }
    return et;
  }

  bool reload(Clip clip) {
    if (acceptsClip(clip) && !clip.empty()) {
      storedLoadedCliptype = clip.getItemtypename();
      storedAmmo = clip.getAmmoamount();
      clip.decreaseNumber(1);
      return true;
    } else {
      return false;
    }
  }

  @override
  Weapon? split(int number) {
    if (number > storedNumber) {
      number = storedNumber;
    }
    final Weapon? newi = clone();
    newi!.storedNumber = number;
    storedNumber -= number;
    return newi;
  }

  @override
  bool merge(Item i) {
    if (i.isWeapon() && isSameType(i)) {
      final Weapon w = i as Weapon;
      if (storedLoadedCliptype == w.storedLoadedCliptype &&
              storedAmmo == w.storedAmmo ||
          storedAmmo == 0 && w.storedAmmo == 0) {
        increaseNumber(w.getNumber());
        w.setNumber(0);
        return true;
      }
    }
    return false;
  }

  @override
  bool sortCompareSpecial(Item? other) {
    if (other != null) {
      final thisi = game.weaponTypeIndex(typeName());
      final otheri = game.weaponTypeIndex(other.getItemtypename());
      if (thisi < otheri || otheri == -1) {
        return false;
      } else if (thisi > otheri && otheri != -1) {
        return true;
      } else if (other.isWeapon()) {
        final Weapon? w = other as Weapon?;
        return storedAmmo < w!.storedAmmo;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Attack? getAttack(bool forceRanged, bool forceMelee, bool forceNoReload) {
    final attacks = game.weaponTypes[game.weaponTypeIndex(typeName())]
        .getAttacks();
    for (int i = 0; i < attacks.length; i++) {
      if (forceRanged && !attacks[i].ranged) {
        continue;
      }
      if (forceMelee && attacks[i].ranged) {
        continue;
      }
      if (forceNoReload && attacks[i].usesAmmo && storedAmmo == 0) {
        continue;
      }
      if (attacks[i].usesAmmo &&
          attacks[i].ammotype != storedLoadedCliptype &&
          storedAmmo != 0) {
        continue;
      }
      return attacks[i];
    }
    return null;
  }

  bool acceptsItem(Item c) {
    return c.isClip() &&
        game.weaponTypes[game.weaponTypeIndex(typeName())].acceptsAmmoName(
          c.getItemtypename(),
        );
  }

  @override
  String getName() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getName();
  }

  String getNameVariant(int subtype) {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getName(subtype);
  }

  String getShortname(int subtype) {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getShortname(
      subtype,
    );
  }

  @override
  int getFencevalue() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getFencevalue();
  }

  bool canTakeHostages() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].canTakeHostages();
  }

  bool isThreatening() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isThreatening();
  }

  bool canThreatenHostages() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())]
        .canThreatenHostages();
  }

  bool protectsAgainstKidnapping() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())]
        .protectsAgainstKidnapping();
  }

  bool hasMusicalAttack() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())]
        .hasMusicalAttack();
  }

  bool isInstrument() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isInstrument();
  }

  int getLegality() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getLegality();
  }

  double getBashstrengthmod() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())]
        .getBashstrengthmod();
  }

  bool isSuspicious() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isSuspicious();
  }

  int getSize() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].getSize();
  }

  bool canGraffiti() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].canGraffiti();
  }

  bool usesAmmo() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].usesAmmo();
  }

  bool acceptsClip(Clip c) {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].acceptsAmmoName(
      c.getItemtypename(),
    );
  }

  bool acceptsClipType(ClipType c) {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].acceptsClipType(
      c,
    );
  }

  bool isRanged() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isRanged();
  }

  bool isThrowable() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isThrowable();
  }

  bool autoBreaksLocks() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].autoBreaksLocks();
  }

  bool isLegal() {
    return game.weaponTypes[game.weaponTypeIndex(typeName())].isLegal();
  }
}
