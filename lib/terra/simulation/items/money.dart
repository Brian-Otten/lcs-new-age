// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Money extends Item {
  Money(super.game, int amount) {
    storedAmount = amount;
  }

  Money.fromXml(TerraSimulation game, String inputXml)
    : super.fromXml(game, inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      if (xml.getTagName() == "amount") {
        storedAmount = parseInt(xml.getData());
      }
    }
  }

  Money.copy(TerraSimulation game, Money other) : super.copy(game, other) {
    storedAmount = other.storedAmount;
  }

  int storedAmount = 0;

  @override
  Money? clone() {
    return Money.copy(game, this);
  }

  @override
  String getName() {
    return typeName();
  }

  @override
  int getFencevalue() {
    return storedAmount * storedNumber;
  }

  @override
  bool isMoney() {
    return true;
  }

  int getAmount() {
    return storedAmount;
  }

  void setAmount(int amount) {
    storedAmount = amount;
  }

  void addAmount(int amount) {
    storedAmount += amount;
  }

  void takeAllFrom(Money more) {
    storedAmount += more.storedAmount;
    more.storedAmount = 0;
  }

  void flatten() {
    storedAmount = storedAmount * storedNumber;
    storedNumber = 1;
  }

  @override
  String showXml() {
    final xml = XmlRecord();
    xml.addElem("money", null, 0);
    xml.intoElem();
    addBaseValues(xml);
    xml.addElem("amount", storedAmount.toString(), 0);
    return xml.getDoc();
  }

  @override
  Money? split(int number) {
    flatten();
    if (number > storedAmount) {
      number = storedAmount;
    }
    final Money? newi = clone();
    newi!.storedAmount = number;
    storedAmount -= number;
    return newi;
  }

  @override
  bool merge(Item i) {
    flatten();
    if (i.isMoney() && isSameType(i)) {
      final Money m = i as Money;
      m.flatten();
      takeAllFrom(m);
      m.setNumber(0);
      return true;
    } else {
      return false;
    }
  }

  @override
  bool sortCompareSpecial(Item? other) {
    return other != null && !other.isMoney();
  }

  @override
  String equipTitle() {
    return "\$$storedAmount";
  }
}
