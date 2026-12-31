// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class ItemType {
  ItemType(this.game, String xmlstring) {
    storedName = "UNDEFINED";
    init(xmlstring);
  }

  ItemType.inherited(this.game, ItemType base, String xmlstring) {
    storedIdname = base.storedIdname;
    storedId = base.storedId;
    storedName = base.storedName;
    storedNameFuture = base.storedNameFuture;
    storedNameFutureDefined = base.storedNameFutureDefined;
    storedFencevalue = base.storedFencevalue;
    init(xmlstring);
  }

  final TerraSimulation game;
  String storedIdname = '';
  int storedId = 0;
  String storedName = '';
  String storedNameFuture = '';
  bool storedNameFutureDefined = false;
  int storedFencevalue = 0;

  // Returns the unique (unless someone messed up an xml-file) identifying
  // name of the item type.
  String getIdname() {
    return storedIdname;
  }

  // Return the id number. Id number may not be consistent between a
  // save'n'load if an xml-file has been changed.
  int getId() {
    return storedId;
  }

  // Functions to identify the derived classes.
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

  // Returns the fencevalue.
  int getFencevalue() {
    return storedFencevalue;
  }

  String idname() {
    return storedIdname;
  }

  int id() {
    return storedId;
  }

  String name() {
    return storedName;
  }

  String nameFuture() {
    return storedNameFuture;
  }

  bool nameFutureDefined() {
    return storedNameFutureDefined;
  }

  int fencevalue() {
    return storedFencevalue;
  }

  void init(String xmlstring) {
    storedId = game.itemTypeCount++;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    storedIdname = xml.getAttrib("idname");
    if (storedIdname.isEmpty) {
      storedIdname = "LACKS IDNAME $storedId";
    }
    xml.intoElem();
    while (xml.findElem(null)) {
      final element = xml.getTagName();
      if (element == "name") {
        storedName = xml.getData();
      } else if (element == "name_future") {
        storedNameFuture = xml.getData();
        storedNameFutureDefined = true;
      } else if (element == "fencevalue") {
        storedFencevalue = parseInt(xml.getData());
      }
    }
  }

  String getName() {
    if (storedNameFutureDefined && game.year >= 2100) {
      return storedNameFuture;
    } else {
      return storedName;
    }
  }
}
