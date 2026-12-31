// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class ClipType extends ItemType {
  ClipType(TerraSimulation game, String xmlstring) : super(game, xmlstring) {
    storedAmmo = 1;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final element = xml.getTagName();
      if (element == "ammo") {
        storedAmmo = parseInt(xml.getData());
      }
    }
  }

  int storedAmmo = 0;

  @override
  bool isClip() {
    return true;
  }

  int getAmmoamount() {
    return storedAmmo;
  }
}
