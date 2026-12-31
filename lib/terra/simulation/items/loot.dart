// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Loot extends Item {
  Loot(super.game, LootType super.seed, super.number) : super.fromType();

  Loot.fromXml(super.game, super.inputXml) : super.fromXml();

  Loot.copy(super.game, Loot super.other) : super.copy();

  @override
  Loot? clone() {
    return Loot.copy(game, this);
  }

  @override
  bool isLoot() {
    return true;
  }

  @override
  String showXml() {
    final xml = XmlRecord();
    xml.addElem("loot", null, 0);
    xml.intoElem();
    addBaseValues(xml);
    return xml.getDoc();
  }

  @override
  Loot? split(int number) {
    if (number > storedNumber) {
      number = storedNumber;
    }
    final Loot? newi = clone();
    newi!.storedNumber = number;
    storedNumber -= number;
    return newi;
  }

  @override
  bool merge(Item i) {
    if (isStackable() && i.isLoot() && isSameType(i)) {
      increaseNumber(i.getNumber());
      i.setNumber(0);
      return true;
    }
    return false;
  }

  @override
  bool sortCompareSpecial(Item? other) {
    if (other != null) {
      final thisi = game.lootTypeIndex(typeName());
      final otheri = game.lootTypeIndex(other.getItemtypename());
      if (thisi < otheri || otheri == -1) {
        return false;
      } else if (thisi > otheri && otheri != -1) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  @override
  String equipTitle() {
    return game.lootTypes[game.lootTypeIndex(typeName())].getName();
  }

  @override
  String getName() {
    return game.lootTypes[game.lootTypeIndex(typeName())].getName();
  }

  @override
  int getFencevalue() {
    return game.lootTypes[game.lootTypeIndex(typeName())].getFencevalue();
  }

  bool isStackable() {
    return game.lootTypes[game.lootTypeIndex(typeName())].isStackable();
  }

  bool noQuickFencing() {
    return game.lootTypes[game.lootTypeIndex(typeName())].noQuickFencing();
  }

  bool isCloth() {
    return game.lootTypes[game.lootTypeIndex(typeName())].isCloth();
  }
}
