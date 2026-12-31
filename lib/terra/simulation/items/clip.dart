// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Clip extends Item {
  Clip(super.game, ClipType super.seed, super.number) : super.fromType();

  Clip.fromXml(super.game, super.inputXml) : super.fromXml();

  Clip.copy(super.game, Clip super.other) : super.copy();

  @override
  Clip? clone() {
    return Clip.copy(game, this);
  }

  @override
  bool isClip() {
    return true;
  }

  @override
  String showXml() {
    final xml = XmlRecord();
    xml.addElem("clip", null, 0);
    xml.intoElem();
    addBaseValues(xml);
    return xml.getDoc();
  }

  @override
  Clip? split(int number) {
    if (number > storedNumber) {
      number = storedNumber;
    }
    final Clip? newi = clone();
    newi!.storedNumber = number;
    storedNumber -= number;
    return newi;
  }

  @override
  bool merge(Item i) {
    if (i.isClip() && isSameType(i)) {
      increaseNumber(i.getNumber());
      i.setNumber(0);
      return true;
    }
    return false;
  }

  @override
  bool sortCompareSpecial(Item? other) {
    if (other != null) {
      final thisi = game.clipTypeIndex(typeName());
      final otheri = game.clipTypeIndex(other.getItemtypename());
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
    return game.clipTypes[game.clipTypeIndex(typeName())].getName();
  }

  @override
  String getName() {
    return game.clipTypes[game.clipTypeIndex(typeName())].getName();
  }

  @override
  int getFencevalue() {
    return game.clipTypes[game.clipTypeIndex(typeName())].getFencevalue();
  }

  int getAmmoamount() {
    return game.clipTypes[game.clipTypeIndex(typeName())].getAmmoamount();
  }
}
