// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class LootType extends ItemType {
  LootType(TerraSimulation game, String xmlstring) : super(game, xmlstring) {
    storedStackable = true;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final element = xml.getTagName();
      if (element == "stackable") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedStackable = true;
        } else if (b == 0) {
          storedStackable = false;
        }
      } else if (element == "no_quick_fencing") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedNoQuickFencing = true;
        } else if (b == 0) {
          storedNoQuickFencing = false;
        }
      } else if (element == "cloth") {
        final b = game.parseBool(xml.getData());
        if (b == 1) {
          storedCloth = true;
        } else if (b == 0) {
          storedCloth = false;
        }
      }
    }
  }

  bool storedStackable = false;
  bool storedNoQuickFencing = false;
  bool storedCloth = false;

  @override
  bool isLoot() {
    return true;
  }

  // Returns if the loot type should be stacked or not.
  bool isStackable() {
    return storedStackable;
  }

  // Returns if the loot should be skipped when quick fencing all loot.
  bool noQuickFencing() {
    return storedNoQuickFencing;
  }

  // Returns if the loot is usable as cloth when making clothing.
  bool isCloth() {
    return storedCloth;
  }
}
