// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class VehicleType {
  VehicleType(this.game, String xmlstring) {
    storedYearStartcurrent = true;
    storedDisplaycolor = true;
    storedLongname = "UNDEFINED";
    storedShortname = "UNDEF";
    storedStealDifficultytofind = 1;
    storedAvailableatshop = true;
    storedPrice = 1234;
    storedSleeperprice = 1111;
    storedId = game.vehicleTypeCount++;
    final xmlfile = XmlRecord();
    xmlfile.setDoc(xmlstring);
    xmlfile.findElem(null);
    storedIdname = xmlfile.getAttrib("idname");
    if (storedIdname == "") {
      storedIdname = "LACKS IDNAME $storedId";
    }
    xmlfile.intoElem();
    while (xmlfile.findElem(null)) {
      String element = xmlfile.getTagName();
      if (element == "year") {
        xmlfile.intoElem();
        while (xmlfile.findElem(null)) {
          element = xmlfile.getTagName();
          if (element == "start_at_current_year") {
            final b = game.parseBool(xmlfile.getData());
            if (b == 1) {
              storedYearStartcurrent = true;
            } else if (b == 0) {
              storedYearStartcurrent = false;
            }
          } else if (element == "start_at_year") {
            storedYearStart = parseInt(xmlfile.getData());
          } else if (element == "add_random_up_to_current_year") {
            final b = game.parseBool(xmlfile.getData());
            if (b == 1) {
              storedYearRandomuptocurrent = true;
            } else if (b == 0) {
              storedYearRandomuptocurrent = false;
            }
          } else if (element == "add_random") {
            storedYearAddrandom = parseInt(xmlfile.getData());
          } else if (element == "add") {
            storedYearAdd = parseInt(xmlfile.getData());
          }
        }
        xmlfile.outOfElem();
      } else if (element == "colors") {
        xmlfile.intoElem();
        while (xmlfile.findElem(null)) {
          element = xmlfile.getTagName();
          if (element == "color") {
            storedColor.add(xmlfile.getData());
          } else if (element == "display_color") {
            final b = game.parseBool(xmlfile.getData());
            if (b == 1) {
              storedDisplaycolor = true;
            } else if (b == 0) {
              storedDisplaycolor = false;
            }
          }
        }
        xmlfile.outOfElem();
      } else if (element == "drivebonus") {
        storedDrivebonus = parseInt(xmlfile.getData());
      } else if (element == "longname") {
        storedLongname = xmlfile.getData();
      } else if (element == "shortname") {
        storedShortname = xmlfile.getData();
        if (storedShortname.length > 7) {
          storedShortname = resizeText(storedShortname, 7, 0);
        }
      } else if (element == "stealing") {
        xmlfile.intoElem();
        while (xmlfile.findElem(null)) {
          element = xmlfile.getTagName();
          if (element == "difficulty_to_find") {
            storedStealDifficultytofind = parseInt(xmlfile.getData());
          } else if (element == "juice") {
            storedStealJuice = parseInt(xmlfile.getData());
          } else if (element == "extra_heat") {
            storedStealExtraheat = parseInt(xmlfile.getData());
          } else if (element == "sense_alarm_chance") {
            storedSensealarmchance = parseInt(xmlfile.getData());
          } else if (element == "touch_alarm_chance") {
            storedTouchalarmchance = parseInt(xmlfile.getData());
          }
        }
        xmlfile.outOfElem();
      } else if (element == "available_at_dealership") {
        final b = game.parseBool(xmlfile.getData());
        if (b == 1) {
          storedAvailableatshop = true;
        } else if (b == 0) {
          storedAvailableatshop = false;
        }
      } else if (element == "price") {
        storedPrice = parseInt(xmlfile.getData());
      } else if (element == "sleeperprice") {
        storedSleeperprice = parseInt(xmlfile.getData());
      }
    }
    if (storedColor.isEmpty) {
      storedColor.add("Translucent");
    }
  }

  final TerraSimulation game;
  String storedIdname = '';
  int storedId = 0;
  bool storedYearStartcurrent = false;
  int storedYearStart = 0;
  bool storedYearRandomuptocurrent = false;
  int storedYearAddrandom = 0;
  int storedYearAdd = 0;
  List<String> storedColor = <String>[];
  bool storedDisplaycolor = false;
  String storedLongname = '';
  String storedShortname = '';
  int storedDrivebonus = 0;
  int storedStealDifficultytofind = 0;
  int storedStealJuice = 0;
  int storedStealExtraheat = 0;
  int storedSensealarmchance = 0;
  int storedTouchalarmchance = 0;
  bool storedAvailableatshop = false;
  int storedPrice = 0;
  int storedSleeperprice = 0;

  String idname() {
    return storedIdname;
  }

  int id() {
    return storedId;
  }

  List<String> color() {
    return storedColor;
  }

  bool displayscolor() {
    return storedDisplaycolor;
  }

  String longname() {
    return storedLongname;
  }

  String shortname() {
    return storedShortname;
  }

  int drivebonus() {
    return storedDrivebonus;
  }

  int stealDifficultytofind() {
    return storedStealDifficultytofind;
  }

  int stealJuice() {
    return storedStealJuice;
  }

  int stealExtraheat() {
    return storedStealExtraheat;
  }

  int sensealarmchance() {
    return storedSensealarmchance;
  }

  int touchalarmchance() {
    return storedTouchalarmchance;
  }

  bool availableatshop() {
    return storedAvailableatshop;
  }

  int price() {
    return storedPrice;
  }

  int sleeperprice() {
    return storedSleeperprice;
  }

  int makeyear() {
    int myear = 0;
    if (storedYearStartcurrent) {
      myear = game.year;
    } else {
      myear = storedYearStart;
    }
    if (storedYearRandomuptocurrent) {
      myear += game.rng.draw(game.year - storedYearStart + 1);
    }
    if (storedYearAddrandom > 0) {
      myear += game.rng.draw(storedYearAddrandom);
    } else if (storedYearAddrandom < 0) {
      myear -= game.rng.draw(-storedYearAddrandom);
    }
    myear += storedYearAdd;
    return myear;
  }
}
