// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonMiscRules on TerraSimulation {
  void sexdesc(FixedText str) {
    str.setText("");
    switch (rng.draw(4)) {
      case 0:
        str.append("DTE");
      case 1:
        str.append("ND");
      case 2:
        str.append("NS");
      case 3:
        str.append("VGL");
      default:
        str.append("FOO");
    }
  }

  void sexwho(FixedText str) {
    str.setText("");
    switch (rng.draw(35)) {
      case 0:
        str.append("BB");
      case 1:
        str.append("BBC");
      case 2:
        str.append("BF");
      case 3:
        str.append("BHM");
      case 4:
        str.append("BiF");
      case 5:
        str.append("BiM");
      case 6:
        str.append("BBW");
      case 7:
        str.append("BMW");
      case 8:
        str.append("CD");
      case 9:
        str.append("DWF");
      case 10:
        str.append("DWM");
      case 11:
        str.append("FTM");
      case 12:
        str.append("GAM");
      case 13:
        str.append("GBM");
      case 14:
        str.append("GF");
      case 15:
        str.append("GG");
      case 16:
        str.append("GHM");
      case 17:
        str.append("GWC");
      case 18:
        str.append("GWF");
      case 19:
        str.append("GWM");
      case 20:
        str.append("MBC");
      case 21:
        str.append("MBiC");
      case 22:
        str.append("MHC");
      case 23:
        str.append("MTF");
      case 24:
        str.append("MWC");
      case 25:
        str.append("SBF");
      case 26:
        str.append("SBM");
      case 27:
        str.append("SBiF");
      case 28:
        str.append("SBiM");
      case 29:
        str.append("SSBBW");
      case 30:
        str.append("SWF");
      case 31:
        str.append("SWM");
      case 32:
        str.append("TG");
      case 33:
        str.append("TS");
      case 34:
        str.append("TV");
      default:
        str.append("BAR");
    }
  }

  void sexseek(FixedText str) {
    str.setText("");
    switch (rng.draw(2)) {
      case 0:
        str.append("ISO");
      case 1:
        str.append("LF");
      default:
        str.append("BAZ");
    }
  }

  void sextype(FixedText str) {
    str.setText("");
    switch (rng.draw(14)) {
      case 0:
        str.append("225");
      case 1:
        str.append("ATM");
      case 2:
        str.append("BDSM");
      case 3:
        str.append("CBT");
      case 4:
        str.append("BJ");
      case 5:
        str.append("DP");
      case 6:
        str.append("D/s");
      case 7:
        str.append("GB");
      case 8:
        str.append("HJ");
      case 9:
        str.append("OTK");
      case 10:
        str.append("PNP");
      case 11:
        str.append("TT");
      case 12:
        str.append("SWS");
      case 13:
        str.append("W/S");
      default:
        str.append("LOL");
    }
  }

  void chooseLetterOrNumber(FixedText str, int type) {
    str.setText("");
    if (type == 1) {
      final randChar = (Key.a + rng.draw(26)).toSigned(8);
      addText(randChar);
    } else if (type == 2) {
      final randNum = rng.draw(10);
      addText(randNum);
    } else if (type == 3) {
      if (rng.draw(36) > 25) {
        final randNum = rng.draw(10);
        addText(randNum);
      } else {
        final randChar = (Key.a + rng.draw(26)).toSigned(8);
        addText(randChar);
      }
    } else {
      addText("-ERR-");
    }
  }

  void plate(FixedText str) {
    str.setText("");
    switch (rng.draw(8)) {
      case 0:
        // CT,WA
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        str.append(" ");
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
      case 1:
        // CT,MA
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 1);
        str.append(" ");
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 2:
        // NH
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        str.append(" ");
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 3:
        // PA, NY, MI, MD
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        str.append(" ");
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 4:
        // School Buses.
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 5:
        // Trucks, etc.
        chooseLetterOrNumber(str, 1);
        str.append(" ");
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 6:
        // CT, MA
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        str.append(" ");
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
      case 7:
        // VT, MD
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        chooseLetterOrNumber(str, 1);
        str.append(" ");
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
        chooseLetterOrNumber(str, 2);
    }
  }

  String stateName(int i) {
    if (i < 0 || i >= STATETERRITORYDISTRICTNUM) {
      i = rng.draw(50);
    }
    switch (i) {
      case 0:
        return "Alabama";
      case 1:
        return "Alaska";
      case 2:
        return "Arkansas";
      case 3:
        return "Arizona";
      case 4:
        return "California";
      case 5:
        return "Colorado";
      case 6:
        return "Connecticut";
      case 7:
        return "Delaware";
      case 8:
        return "Florida";
      case 9:
        return "Georgia";
      case 10:
        return "Hawaii";
      case 11:
        return "Idaho";
      case 12:
        return "Illinois";
      case 13:
        return "Indiana";
      case 14:
        return "Iowa";
      case 15:
        return "Kansas";
      case 16:
        return "Kentucky";
      case 17:
        return "Louisiana";
      case 18:
        return "Maine";
      case 19:
        return "Maryland";
      case 20:
        return "Massachusetts";
      case 21:
        return "Michigan";
      case 22:
        return "Minnesota";
      case 23:
        return "Mississippi";
      case 24:
        return "Missouri";
      case 25:
        return "Montana";
      case 26:
        return "Nebraska";
      case 27:
        return "Nevada";
      case 28:
        return "New Hampshire";
      case 29:
        return "New Jersey";
      case 30:
        return "New Mexico";
      case 31:
        return "New York";
      case 32:
        return "North Carolina";
      case 33:
        return "North Dakota";
      case 34:
        return "Ohio";
      case 35:
        return "Oklahoma";
      case 36:
        return "Oregon";
      case 37:
        return "Pennsylvania";
      case 38:
        return "Rhode Island";
      case 39:
        return "South Carolina";
      case 40:
        return "South Dakota";
      case 41:
        return "Tennessee";
      case 42:
        return "Texas";
      case 43:
        return "Utah";
      case 44:
        return "Vermont";
      case 45:
        return "Virginia";
      case 46:
        return "Washington";
      case 47:
        return "West Virginia";
      case 48:
        return "Wisconsin";
      case 49:
        return "Wyoming";
      case 50:
        return "American Samoa";
      case 51:
        return "Guam";
      case 52:
        return "Northern Marianas";
      case 53:
        return "Puerto Rico";
      case 54:
        return "U.S. Virgin Islands";
      case 55:
        return "District of Columbia";
      default:
        return "Hohoq";
    }
  }

  void romanNumeral(int amendNum) {
    while (amendNum >= 1000) {
      amendNum -= 1000;
      addChar(upperM);
    }
    if (amendNum >= 900) {
      amendNum -= 900;
      addChar(upperC);
      addChar(upperM);
    }
    if (amendNum >= 500) {
      amendNum -= 500;
      addChar(upperD);
    }
    if (amendNum >= 400) {
      amendNum -= 400;
      addChar(upperC);
      addChar(upperD);
    }
    while (amendNum >= 100) {
      amendNum -= 100;
      addChar(upperC);
    }
    if (amendNum >= 90) {
      amendNum -= 90;
      addChar(upperX);
      addChar(upperC);
    }
    if (amendNum >= 50) {
      amendNum -= 50;
      addChar(upperL);
    }
    if (amendNum >= 40) {
      amendNum -= 40;
      addChar(upperX);
      addChar(upperL);
    }
    while (amendNum >= 10) {
      amendNum -= 10;
      addChar(upperX);
    }
    if (amendNum >= 9) {
      amendNum -= 9;
      addChar(upperI);
      addChar(upperX);
    }
    if (amendNum >= 5) {
      amendNum -= 5;
      addChar(upperV);
    }
    if (amendNum >= 4) {
      amendNum -= 4;
      addChar(upperI);
      addChar(upperV);
    }
    while (amendNum >= 1) {
      amendNum -= 1;
      addChar(upperI);
    }
  }
}
