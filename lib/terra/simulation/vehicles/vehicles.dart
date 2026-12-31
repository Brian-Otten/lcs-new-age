// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Vehicle {
  Vehicle(this.game, VehicleType seed) {
    init(seed, game.rng.pick(seed.color()), seed.makeyear());
  }

  Vehicle.custom(this.game, VehicleType seed, String color, int myear) {
    init(seed, color, myear);
  }

  Vehicle.fromXml(this.game, String inputXml) {
    final xml = XmlRecord();
    xml.setDoc(inputXml);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "vtypeidname") {
        storedVtypeidname = xml.getData();
      } else if (tag == "vtypeid") {
        storedVtypeid = parseInt(xml.getData());
      } else if (tag == "color") {
        storedColor = xml.getData();
      } else if (tag == "heat") {
        storedHeat = parseInt(xml.getData());
      } else if (tag == "location") {
        storedLocation = parseInt(xml.getData());
      } else if (tag == "myear") {
        storedMyear = parseInt(xml.getData());
      } else if (tag == "id") {
        storedId = parseInt(xml.getData());
      }
    }
  }

  final TerraSimulation game;
  String storedVtypeidname = '';
  int storedVtypeid = 0;
  String storedColor = '';
  int storedHeat = 0;
  int storedLocation = 0;
  int storedMyear = 0;
  int storedId = 0;

  int getHeat() {
    return storedHeat;
  }

  void addHeat(int heat) {
    storedHeat += heat;
  }

  int getLocation() {
    return storedLocation;
  }

  void setLocation(int newLocation) {
    storedLocation = newLocation;
  }

  String vtypeidname() {
    return storedVtypeidname;
  }

  int vtypeid() {
    return storedVtypeid;
  }

  String color() {
    return storedColor;
  }

  bool displayscolor() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .displayscolor();
  }

  int myear() {
    return storedMyear;
  }

  int id() {
    return storedId;
  }

  int drivebonus() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .drivebonus();
  }

  String longname() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .longname();
  }

  String shortname() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .shortname();
  }

  int stealDifficultytofind() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .stealDifficultytofind();
  }

  int stealJuice() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .stealJuice();
  }

  int stealExtraheat() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .stealExtraheat();
  }

  int sensealarmchance() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .sensealarmchance();
  }

  int touchalarmchance() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .touchalarmchance();
  }

  bool availableatshop() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .availableatshop();
  }

  int price() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)].price();
  }

  int sleeperprice() {
    return game.vehicleTypes[game.vehicleTypeIndex(storedVtypeidname)]
        .sleeperprice();
  }

  String showXml() {
    final xml = XmlRecord();
    xml.addElem("vehicle", null, 0);
    xml.intoElem();
    xml.addElem("vtypeidname", storedVtypeidname, 0);
    xml.addElem("vtypeid", storedVtypeid.toString(), 0);
    xml.addElem("color", storedColor, 0);
    xml.addElem("heat", storedHeat.toString(), 0);
    xml.addElem("location", storedLocation.toString(), 0);
    xml.addElem("myear", storedMyear.toString(), 0);
    xml.addElem("id", storedId.toString(), 0);
    return xml.getDoc();
  }

  void init(VehicleType seed, String color, int myear) {
    storedId = game.nextVehicleId++;
    storedHeat = 0;
    storedLocation = -1;
    storedVtypeidname = seed.idname();
    storedVtypeid = seed.id();
    storedColor = color;
    storedMyear = myear;
  }

  void stopRidingMe() {
    for (int p = 0; p < game.pool.length; p++) {
      if (game.pool[p].carId == storedId) {
        game.pool[p].carId = -1;
      }
    }
  }

  void stopPreferringMe() {
    for (int p = 0; p < game.pool.length; p++) {
      if (game.pool[p].prefCarid == storedId) {
        game.pool[p].prefCarid = -1;
      }
    }
  }

  String fullname(bool halffull) {
    String s = '';
    int words = 0;
    if (storedHeat != 0) {
      s = "Stolen ";
      words++;
    }
    if (displayscolor()) {
      s += "$storedColor ";
      words++;
    }
    if (storedMyear != -1 && words < 2) {
      s += "$storedMyear ";
    }
    if (halffull) {
      s += shortname();
    } else {
      s += longname();
    }
    return s;
  }
}
