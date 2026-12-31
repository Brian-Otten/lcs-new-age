// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CampaignFileRules on TerraSimulation {
  Item? createItem(String inputXml) {
    Item? it;
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    final itemclass = xml.getTagName();
    if (itemclass == "clip") {
      it = Clip.fromXml(this, inputXml);
    } else if (itemclass == "weapon") {
      it = Weapon.fromXml(this, inputXml);
    } else if (itemclass == "armor") {
      it = Armor.fromXml(this, inputXml);
    } else if (itemclass == "loot") {
      it = Loot.fromXml(this, inputXml);
    } else if (itemclass == "money") {
      it = Money.fromXml(this, inputXml);
    }
    return it;
  }

  Future<void> resetGame() async {
    deleteFile("saveTV3.0.dat");
    await checkpoint();
  }
}
