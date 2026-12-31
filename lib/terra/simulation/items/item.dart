// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

abstract class Item {
  Item(this.game) {
    storedNumber = 1;
  }

  Item.fromType(this.game, ItemType seed, int number) {
    storedNumber = number;
    itemTypeName = seed.getIdname();
    itemTypeId = seed.getId();
  }

  Item.fromXml(this.game, String inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "itemtypename") {
        itemTypeName = xml.getData();
      } else if (tag == "itemtypeid") {
        itemTypeId = parseInt(xml.getData());
      } else if (tag == "number") {
        storedNumber = parseInt(xml.getData());
      }
    }
  }

  Item.copy(this.game, Item other) {
    storedNumber = other.storedNumber;
    itemTypeName = other.itemTypeName;
    itemTypeId = other.itemTypeId;
  }

  final TerraSimulation game;
  int storedNumber = 0;
  String itemTypeName = '';
  int itemTypeId = 0;

  String showXml();

  String equipTitle();

  Item? clone();

  Item? split(int number);

  bool merge(Item i);

  bool sortCompareSpecial(Item? other);

  bool isSameType(Item i) {
    return itemTypeName == i.itemTypeName;
  }

  bool isWeapon() {
    return false;
  }

  bool isArmor() {
    return false;
  }

  bool isClip() {
    return false;
  }

  bool isLoot() {
    return false;
  }

  bool isMoney() {
    return false;
  }

  String getName();

  int getFencevalue();

  bool isGoodForSale() {
    return true;
  }

  void setNumber(int number) {
    storedNumber = number;
  }

  void increaseNumber(int increase) {
    storedNumber += increase;
  }

  void decreaseNumber(int decrease) {
    storedNumber -= decrease;
  }

  int getNumber() {
    return storedNumber;
  }

  bool empty() {
    return storedNumber <= 0;
  }

  String getItemtypename() {
    return itemTypeName;
  }

  int getItemtypeid() {
    return itemTypeId;
  }

  String typeName() {
    return itemTypeName;
  }

  int typeId() {
    return itemTypeId;
  }

  void addBaseValues(XmlRecord xml) {
    xml.addElem("itemtypename", itemTypeName, 0);
    xml.addElem("itemtypeid", itemTypeId, 0);
    xml.addElem("number", storedNumber.toString(), 0);
  }

  static bool sortCompare(Item? b, Item? a) {
    if (a!.isWeapon() && !b!.isWeapon()) {
      return false;
    } else if (!a.isWeapon() && b!.isWeapon()) {
      return true;
    } else if (a.isArmor() && !b!.isArmor()) {
      return false;
    } else if (!a.isArmor() && b!.isArmor()) {
      return true;
    } else if (a.isClip() && !b!.isClip()) {
      return false;
    } else if (!a.isClip() && b!.isClip()) {
      return true;
    } else if (a.isLoot() && !b!.isLoot()) {
      return false;
    } else if (!a.isLoot() && b!.isLoot()) {
      return true;
    } else {
      return a.sortCompareSpecial(b);
    }
  }

  String aan() {
    switch (getName().codeUnitAt(0)) {
      case Key.a:
      case upperA:
      case Key.e:
      case upperE:
      case Key.i:
      case upperI:
      case Key.o:
      case upperO:
      case Key.u:
      case upperU:
        return "an";
      default:
        return "a";
    }
  }
}
