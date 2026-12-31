// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Siege {
  Siege() {
    siegetype = -1;
    timeuntillocated = -1;
    timeuntilcorps = -1;
    timeuntilcia = -1;
    timeuntilccs = -1;
    timeuntilfiremen = -1;
    timeuntilsuperheroes = -1;
    timeuntilsupercriminals = -1;
    timeuntilsupervillains = -1;
    timeuntilmafia = -1;
    timeuntilgangs = -1;
    timeuntilterravitae = -1;
    timeuntilassassins = -1;
    timeuntilmurderers = -1;
    timeuntilsportsteams = -1;
    timeuntilrevolutionaries = -1;
  }

  Siege.copy(Siege other) {
    siege = other.siege;
    orgID = other.orgID;
    siegetype = other.siegetype;
    underattack = other.underattack;
    attacktime = other.attacktime;
    kills = other.kills;
    tanks = other.tanks;
    escalationstate = other.escalationstate;
    lightsOff = other.lightsOff;
    camerasOff = other.camerasOff;
    timeuntillocated = other.timeuntillocated;
    timeuntilcorps = other.timeuntilcorps;
    timeuntilcia = other.timeuntilcia;
    timeuntilccs = other.timeuntilccs;
    timeuntilfiremen = other.timeuntilfiremen;
    timeuntilsuperheroes = other.timeuntilsuperheroes;
    timeuntilsupercriminals = other.timeuntilsupercriminals;
    timeuntilsupervillains = other.timeuntilsupervillains;
    supervillaintypeattacking = other.supervillaintypeattacking;
    timeuntilmafia = other.timeuntilmafia;
    timeuntilgangs = other.timeuntilgangs;
    timeuntilterravitae = other.timeuntilterravitae;
    timeuntilassassins = other.timeuntilassassins;
    timeuntilmurderers = other.timeuntilmurderers;
    timeuntilsportsteams = other.timeuntilsportsteams;
    timeuntilrevolutionaries = other.timeuntilrevolutionaries;
  }

  int siege = 0;
  // Puzz:  Temporary siege thing for organizations
  int orgID = 0;
  int siegetype = 0;
  int underattack = 0;
  int attacktime = 0;
  int kills = 0;
  int tanks = 0;
  int escalationstate = 0;
  int lightsOff = 0;
  int camerasOff = 0;
  int timeuntillocated = 0;
  int timeuntilcorps = 0;
  int timeuntilcia = 0;
  int timeuntilccs = 0;
  int timeuntilfiremen = 0;
  int timeuntilsuperheroes = 0;
  int timeuntilsupercriminals = 0;
  int timeuntilsupervillains = 0;
  int supervillaintypeattacking = 0;
  int timeuntilmafia = 0;
  int timeuntilgangs = 0;
  int timeuntilterravitae = 0;
  int timeuntilassassins = 0;
  int timeuntilmurderers = 0;
  int timeuntilsportsteams = 0;
  int timeuntilrevolutionaries = 0;
}

class SiteBlock {
  SiteBlock();
  SiteBlock.copy(SiteBlock other) {
    special = other.special;
    flag = other.flag;
    siegeflag = other.siegeflag;
  }

  int special = 0;
  int flag = 0;
  int siegeflag = 0;
}

class SiteChange {
  SiteChange();

  SiteChange.at(int storedX, int storedY, int storedZ, int storedFlag) {
    x = storedX;
    y = storedY;
    z = storedZ;
    flag = storedFlag;
  }

  SiteChange.copy(SiteChange other) {
    x = other.x;
    y = other.y;
    z = other.z;
    flag = other.flag;
  }

  int x = 0;
  int y = 0;
  int z = 0;
  int flag = 0;
}

class Location {
  Location(this.game);

  // Locations - Construct a new location with the specified parameters
  Location.ofType(this.game, int storedType, int storedParent) {
    type = storedType;
    city = -1;
    parent = storedParent;
    renting = RENTING_NOCONTROL;
    needcar = 0;
    if (parent != -1) {
      needcar = game.locations[parent].needcar;
      mapped = game.locations[parent].mapped;
      area = game.locations[parent].area;
      city = game.locations[parent].city;
    }
    if (city < 0 && game.multipleCityMode) {
      city = type;
    }
    game.initLocation(this);
  }

  final TerraSimulation game;
  FixedText name = FixedText(40);
  // Generated residential labels can exceed the old 20-byte field.
  // Keep the full label in memory. The save format still uses 20 bytes.
  FixedText shortname = FixedText(40);
  int type = 0;
  int city = 0;
  int area = 0;
  int parent = 0;
  int id = 0;
  List<Item> loot = <Item>[];
  List<SiteChange> changes = <SiteChange>[];
  int renting = 0;
  int newrental = 0;
  int needcar = 0;
  int closed = 0;
  bool hidden = false;
  bool mapped = false;
  bool upgradable = false;
  int highsecurity = 0;
  Siege siege = Siege();
  int heat = 0;
  int heatProtection = 0;
  int compoundWalls = 0;
  int compoundStores = 0;
  int frontBusiness = 0;
  int armyController = 0;
  FixedText frontName = FixedText(40);
  FixedText frontShortname = FixedText(20);
  bool haveflag = false;
  List<int> mapSeed = List<int>.filled(4, 0);

  bool canBeUpgraded() {
    return upgradable;
  }

  bool trapped() {
    return compoundWalls & COMPOUND_TRAPS != 0;
  }

  bool isLcsSafehouse() {
    return renting >= 0;
  }

  bool isCcsSafehouse() {
    return renting == RENTING_CCS;
  }

  bool isCity() {
    return type == city;
  }

  Location? addchild(int storedType) {
    final newloc = Location.ofType(
      game,
      storedType,
      game.findLocation(type, city),
    );
    game.locations.add(newloc);
    return newloc;
  }

  void init() {
    haveflag = false;
    newrental = 0;
    heat = 0;
    heatProtection = 0;
    closed = 0;
    mapped = false;
    highsecurity = 0;
    game.rng.branch(mapSeed);
    changes.clear();
    compoundWalls = 0;
    compoundStores = 0;
    frontBusiness = -1;
    armyController = -1;
  }

  String getName(int storedShortname, bool includeCity) {
    String str = '';
    if (!game.multipleCityMode) {
      includeCity = false;
    }
    if (storedShortname >= 1 && type != city || storedShortname >= 2) {
      if (frontBusiness != -1) {
        str = frontShortname.toString();
      } else {
        str = shortname.toString();
      }
    } else {
      if (frontBusiness != -1) {
        str = frontName.toString();
      } else {
        str = name.toString();
      }
    }
    if (includeCity && type != city) {
      final cityName = game.locations[game.findLocation(city, city)].getName(
        (storedShortname + 2).toSigned(8),
        false,
      );
      if (str == "Downtown") {
        return "$str $cityName";
      }
      if (str == "University District" ||
          str == "U-District" ||
          str == "Industrial District" ||
          str == "I-District" ||
          str == "Shopping" ||
          str == "Outskirts" ||
          str == "Seaport Area" ||
          str == "Seaport" ||
          str == "Outskirts & Orange County") {
        return "$cityName $str";
      }
      if (str == "City Outskirts") {
        return "$cityName Outskirts";
      }
      if (str == "Arlington") {
        return str + (storedShortname < 0 ? ", Virginia" : ", VA");
      }
      if (str == "Hollywood" || str == "Greater Hollywood") {
        return str + (storedShortname < 0 ? ", California" : ", CA");
      }
      if (str == "Manhattan" ||
          str == "Manhattan Island" ||
          str == "Brooklyn & Queens" ||
          str == "Long Island" ||
          str == "The Bronx") {
        return str + (storedShortname < 0 ? ", New York" : ", NY");
      }
      str += ", $cityName";
    }
    return str;
  }

  String cityDescription() {
    if (game.initanycityname == 0) {
      for (int i = 0; i < 400; i++) {
        game.anyCityName[i] = 0;
      }
    }
    switch (type) {
      case SITE_CITY_SEATTLE:
        return "Birthplace of the LCS.";
      case SITE_CITY_LOS_ANGELES:
        return "Hollywood and Trade.";
      case SITE_CITY_NEW_YORK:
        return "Wall Street and Big Media.";
      case SITE_CITY_WASHINGTON_DC:
        return "The Nation's Capital.";
      case SITE_CITY_CHICAGO:
        return "Mafia Headquarters.";
      case SITE_CITY_DETROIT:
        return "Murder Capital of America.";
      case SITE_CITY_ATLANTA:
        return "The Pride of the South.";
      case SITE_CITY_MIAMI:
        return "A Tropical Paradise.";
      case SITE_CITY_NOCITY:
        return "Rural America.";
      default:
        return "";
    }
  }

  bool canBeFortified() {
    if (!upgradable) {
      return false;
    }
    switch (type) {
      case SITE_OUTDOOR_BUNKER:
      case SITE_BUSINESS_BARANDGRILL:
        return false;
      default:
        return !fortified();
    }
  }

  bool fortified() {
    switch (type) {
      case SITE_OUTDOOR_BUNKER:
        return true;
      default:
        return compoundWalls & COMPOUND_BASIC != 0;
    }
  }

  bool canBeTrapped() {
    if (!upgradable) {
      return false;
    }
    return !trapped();
  }

  bool canInstallTanktraps() {
    if (!upgradable) {
      return false;
    }
    switch (type) {
      case SITE_BUSINESS_BARANDGRILL:
      case SITE_OUTDOOR_BUNKER:
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return false;
      default:
        return !tankTraps();
    }
  }

  bool tankTraps() {
    switch (type) {
      case SITE_OUTDOOR_BUNKER:
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return true;
      default:
        return compoundWalls & COMPOUND_TANKTRAPS != 0;
    }
  }

  bool canHaveBusinessfront() {
    if (!upgradable) {
      return false;
    }
    switch (type) {
      case SITE_BUSINESS_BARANDGRILL:
      case SITE_OUTDOOR_BUNKER:
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return false;
      default:
        return !hasBusinessFront();
    }
  }

  bool hasBusinessFront() {
    return frontBusiness != -1 || type == SITE_BUSINESS_BARANDGRILL;
  }

  bool bombResistant() {
    return type == SITE_RESIDENTIAL_BOMBSHELTER ||
        type == SITE_EVIL_SUPERVILLAIN;
  }

  bool partOfJusticeSystem() {
    return type == SITE_GOVERNMENT_POLICESTATION ||
        type == SITE_GOVERNMENT_COURTHOUSE ||
        type == SITE_GOVERNMENT_PRISON;
  }

  bool duplicatelocation() {
    for (int l = 0; l < game.locations.length; l++) {
      if (game.locations[l] == this) {
        continue;
      }
      if (type != SITE_RESIDENTIAL_SHELTER &&
          game.locations[l].name.toString().compareTo(name.toString()) == 0) {
        return true;
      }
      if (game.locations[l].frontBusiness != -1 &&
          frontBusiness != -1 &&
          game.locations[l].frontShortname.toString().compareTo(
                frontShortname.toString(),
              ) ==
              0) {
        return true;
      }
    }
    return false;
  }

  void updateHeatProtection() {
    int l = 0;
    for (l = 0; l < game.locations.length; l++) {
      if (game.locations[l] == this) {
        break;
      }
    }
    if (l == game.locations.length) {
      heatProtection = 0;
      return;
    }
    heatProtection = 0;
    for (int p = 0; p < game.pool.length; p++) {
      if (game.pool[p].location != l) {
        continue;
      }
      if (!game.pool[p].alive) {
        continue;
      }
    }
    // Determine how effective your current safehouse
    // is at keeping the police confused
    switch (game.locations[l].type) {
      case SITE_INDUSTRY_WAREHOUSE:
        if (game.locations[l].frontBusiness != -1) {
          heatProtection += 12;
        } else {
          heatProtection += 0;
        }
      case SITE_RESIDENTIAL_SHELTER:
        heatProtection += 0;
      case SITE_RESIDENTIAL_TENEMENT:
        heatProtection += 4;
      case SITE_RESIDENTIAL_APARTMENT:
        heatProtection += 8;
      case SITE_RESIDENTIAL_BOMBSHELTER:
      case SITE_OUTDOOR_BUNKER:
      case SITE_BUSINESS_BARANDGRILL:
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        heatProtection += 12;
    }
    if (game.laws[LAW_FLAGBURNING] == -2 && game.locations[l].haveflag) {
      heatProtection += 6;
    } else if (game.laws[LAW_FLAGBURNING] != -2 && game.locations[l].haveflag) {
      heatProtection += 2;
    } else if (game.laws[LAW_FLAGBURNING] == -2 &&
        !game.locations[l].haveflag) {
      heatProtection -= 2;
    }
    if (heatProtection < 0) {
      heatProtection = 0;
    }
    heatProtection *= 5;
    if (heatProtection > 95) {
      heatProtection = 95;
    }
  }

  void rename(String storedName, String storedShortname) {
    name.setText(storedName);
    shortname.setText(storedShortname);
  }

  void getloot(List<Item> loot) {
    for (int l = loot.length - 1; l >= 0; l--) {
      if (loot[l].isMoney()) {
        final Money? m = loot[l] as Money?;
        game.ledger.addFunds(m!.getAmount(), INCOME_THIEVERY);
      } else {
        this.loot.add(loot[l]);
      }
    }
    loot.clear();
  }

  bool lcsRenting() {
    int i = 0;
    if (renting >= 0) {
      return true;
    } else if (renting == RENTING_TERRAVITAE) {
      if (game.engenderedTerravitae != 0) {
        return true;
      }
      for (i = 0; i.toUnsigned(32) < game.pool.length; i++) {
        if (game.pool[i].align == ALIGN_LIBERAL &&
            game.pool[i].type == CREATURE_TERRAVITAE_LEADER) {
          return true;
        }
      }
    }
    // If we've gotten here...
    return false;
  }
}

extension WorldRules on TerraSimulation {
  int findSiteIndexInSameCityFor(int siteType, Creature cr) {
    return findSiteIndexInSameCity(siteType, cr.location);
  }

  int findPoliceStation(int siteIndex) {
    return findSiteIndexInSameCity(SITE_GOVERNMENT_POLICESTATION, siteIndex);
  }

  int findPoliceStationFor(Creature cr) {
    return findPoliceStation(cr.location);
  }

  int findClinic(int siteIndex) {
    return findSiteIndexInSameCity(SITE_HOSPITAL_CLINIC, siteIndex);
  }

  int findClinicFor(Creature cr) {
    return findClinic(cr.location);
  }

  int findHomelessShelter(int siteIndex) {
    return findSiteIndexInSameCity(SITE_RESIDENTIAL_SHELTER, siteIndex);
  }

  int findHomelessShelterFor(Creature cr) {
    return findHomelessShelter(cr.location);
  }

  int findCourthouse(int siteIndex) {
    return findSiteIndexInSameCity(SITE_GOVERNMENT_COURTHOUSE, siteIndex);
  }

  int findCourthouseFor(Creature cr) {
    return findCourthouse(cr.location);
  }

  int findHospital(int siteIndex) {
    return findSiteIndexInSameCity(SITE_HOSPITAL_UNIVERSITY, siteIndex);
  }

  int findHospitalFor(Creature cr) {
    return findHospital(cr.location);
  }

  // Finds a location with the corresponding type and returns
  // its index in the location array
  int findLocation(int type, int city) {
    if (!multipleCityMode) {
      city = -1;
    }
    for (int i = 0; i < locations.length; i++) {
      if (locations[i].type == type &&
          (locations[i].city == city || city == -1)) {
        return i;
      }
    }
    return -1;
  }

  int findlocationId(int id) {
    for (int i = 0; i < locations.length; i++) {
      if (locations[i].id == id) {
        return i;
      }
    }
    return -1;
  }

  void initLocation(Location loc) {
    loc.init();
    int namecount = 1;
    final str = FixedText(80);
    switch (loc.type) {
      case SITE_CITY_MOBILE:
        loc.rename("Mobile", "AL");
      case SITE_CITY_ANCHORAGE:
        loc.rename("Anchorage", "AK");
      case SITE_CITY_LITTLE_ROCK:
        loc.rename("Little Rock", "AR");
      case SITE_CITY_PHOENIX:
        loc.rename("Phoenix", "AZ");
      case SITE_CITY_LOS_ANGELES:
        loc.rename("Los Angeles", "CA");
      case SITE_CITY_DENVER:
        loc.rename("Denver", "CO");
      case SITE_CITY_NEW_HAVEN:
        loc.rename("New Haven", "CT");
      case SITE_CITY_WILMINGTON:
        loc.rename("Wilmington", "DE");
      case SITE_CITY_MIAMI:
        loc.rename("Maimi", "FL");
      case SITE_CITY_ATLANTA:
        loc.rename("Atlanta", "GA");
      case SITE_CITY_HONOLULU:
        loc.rename("Honolulu", "HI");
      case SITE_CITY_BOISE:
        loc.rename("Boise", "ID");
      case SITE_CITY_CHICAGO:
        loc.rename("Chicago", "IL");
      case SITE_CITY_INDIANAPOLIS:
        loc.rename("Indianapolis", "IN");
      case SITE_CITY_DES_MOINES:
        loc.rename("Des Moines", "IA");
      case SITE_CITY_WICHITA:
        loc.rename("Witchita", "KS");
      case SITE_CITY_LOUISVILLE:
        loc.rename("Kentucky", "KY");
      case SITE_CITY_NEW_ORLEANS:
        loc.rename("New Orleans", "LA");
      case SITE_CITY_AUGUSTA:
        loc.rename("Augusta", "ME");
      case SITE_CITY_BALTIMORE:
        loc.rename("Baltimore", "MD");
      case SITE_CITY_BOSTON:
        loc.rename("Boston", "MA");
      case SITE_CITY_SAINT_LOUIS:
        loc.rename("Saint Louis", "MO");
      case SITE_CITY_DETROIT:
        loc.rename("Detroit", "MI");
      case SITE_CITY_MINNEAPOLIS:
        loc.rename("Minneapolis", "MN");
      case SITE_CITY_JACKSON:
        loc.rename("Jackson", "MS");
      case SITE_CITY_HELENA:
        loc.rename("Helena", "MT");
      case SITE_CITY_LINCOLN:
        loc.rename("Lincoln", "NE");
      case SITE_CITY_LAS_VEGAS:
        loc.rename("Las Vegas", "NV");
      case SITE_CITY_CONCORD:
        loc.rename("Concord", "NH");
      case SITE_CITY_ALBUQUERQUE:
        loc.rename("Albuquerque", "NM");
      case SITE_CITY_NEW_YORK:
        loc.rename("New York City", "NY");
      case SITE_CITY_CHARLOTTE:
        loc.rename("Charlotte", "NC");
      case SITE_CITY_BISMARCK:
        loc.rename("Bismarck", "ND");
      case SITE_CITY_CINCINNATI:
        loc.rename("Cincinnati", "OH");
      case SITE_CITY_OKLAHOMA:
        loc.rename("Oklahoma City", "OK");
      case SITE_CITY_PORTLAND:
        loc.rename("Portland", "OR");
      case SITE_CITY_PHILADELPHIA:
        loc.rename("Philadelphia", "PA");
      case SITE_CITY_PROVIDENCE:
        loc.rename("Providence", "RI");
      case SITE_CITY_CHARLESTON:
        loc.rename("Charleston", "SC");
      case SITE_CITY_SIOUX_FALLS:
        loc.rename("Sioux Falls", "SD");
      case SITE_CITY_MEMPHIS:
        loc.rename("Memphis", "TN");
      case SITE_CITY_HOUSTON:
        loc.rename("Houston", "TX");
      case SITE_CITY_SALT_LAKE:
        loc.rename("Salt Lake City", "UT");
      case SITE_CITY_BURLINGTON:
        loc.rename("Burlington", "VT");
      case SITE_CITY_SEATTLE:
        loc.rename("Seattle", "WA");
      case SITE_CITY_MORGANTOWN:
        loc.rename("Morgantown", "WV");
      case SITE_CITY_MILWAUKEE:
        loc.rename("Milwaukee", "WI");
      case SITE_CITY_CASPER:
        loc.rename("Casper", "WY");
      case SITE_CITY_PAGO_PAGO:
        loc.rename("Pago Pago", "AS");
      case SITE_CITY_DEDEDO:
        loc.rename("Dededo", "GU");
      case SITE_CITY_SAIPAN:
        loc.rename("Saipan", "MP");
      case SITE_CITY_SAN_JUAN:
        loc.rename("San Juan", "PR");
      case SITE_CITY_CHARLOTTE_AMALIE:
        loc.rename("Charlotte Amalie", "VI");
      case SITE_CITY_WASHINGTON_DC:
        loc.rename("Washington", "DC");
      case SITE_CITY_NOCITY:
        loc.rename("Rural America", "Rural");
      case SITE_DOWNTOWN:
        loc.rename("Downtown", "Downtown");
      case SITE_UDISTRICT:
        loc.rename("University District", "U-District");
      case SITE_COMMERCIAL:
        loc.rename("Shopping", "Shopping");
      case SITE_INDUSTRIAL:
        loc.rename("Industrial District", "I-District");
      case SITE_OUTOFTOWN:
        loc.rename("City Outskirts", "Outskirts");
      case SITE_TRAVEL:
        loc.rename("Travel", "Travel");
      case SITE_GOVERNMENT_POLICESTATION:
        if (laws[LAW_POLICEBEHAVIOR] == -2 && laws[LAW_DEATHPENALTY] == -2) {
          loc.rename("Death Squad HQ", "Death Squad HQ");
        } else {
          loc.rename("Police Station", "Police Station");
        }
      case SITE_GOVERNMENT_COURTHOUSE:
        if (laws[LAW_DEATHPENALTY] == -2) {
          loc.rename("Halls of Ultimate Judgment", "Judge Hall");
        } else {
          loc.rename("Courthouse", "Courthouse");
        }
      case SITE_GOVERNMENT_FIRESTATION:
        if (laws[LAW_FREESPEECH] == -2) {
          loc.rename("Fireman HQ", "Fireman HQ");
          loc.hidden = false;
        } else {
          loc.rename("Fire Station", "Fire Station");
          loc.hidden = true;
        }
      case SITE_GOVERNMENT_PRISON:
        if (laws[LAW_PRISONS] == -2) {
          switch (rng.draw(5)) {
            case 0:
              loc.name.setText("Happy");
            case 1:
              loc.name.setText("Cheery");
            case 2:
              loc.name.setText("Quiet");
            case 3:
              loc.name.setText("Green");
            case 4:
              loc.name.setText("Nectar");
          }
          loc.name.append(" ");
          switch (rng.draw(5)) {
            case 0:
              loc.name.append("Valley");
            case 1:
              loc.name.append("Meadow");
            case 2:
              loc.name.append("Hills");
            case 3:
              loc.name.append("Glade");
            case 4:
              loc.name.append("Forest");
          }
          loc.name.append(" Forced Labor Camp");
          loc.shortname.setText("Joycamp");
        } else {
          lastName(loc.name, true);
          loc.name.append(" Prison");
          loc.shortname.setText("Prison");
        }
      case SITE_INDUSTRY_NUCLEAR:
        if (laws[LAW_NUCLEARPOWER] == 2) {
          loc.rename("Nuclear Waste Center", "NWaste Center");
        } else {
          loc.rename("Nuclear Power Plant", "NPower Plant");
        }
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        if (laws[LAW_PRIVACY] == -2 && laws[LAW_POLICEBEHAVIOR] == -2) {
          loc.rename("Ministry of Love", "Miniluv");
        } else {
          loc.rename("Intelligence HQ", "Int. HQ");
        }
      case SITE_GOVERNMENT_ARMYBASE:
        if (laws[LAW_MILITARY] == -2) {
          loc.rename("Ministry of Peace", "Minipax");
        } else {
          lastName(loc.name, true);
          loc.name.append(" Army Base");
          loc.shortname.setText("Army Base");
        }
      case SITE_GOVERNMENT_WHITE_HOUSE:
        loc.rename("White House", "White House");
      case SITE_CORPORATE_HEADQUARTERS:
        loc.rename("Corporate HQ", "Corp. HQ");
      case SITE_BUSINESS_BANK:
        loc.rename("American Bank Corp", "Bank");
      case SITE_BUSINESS_PAWNSHOP:
        lastName(loc.name, true);
        if (laws[LAW_GUNCONTROL] == ALIGN_ELITELIBERAL) {
          loc.name.append("'s Pawnshop");
        } else {
          loc.name.append(" Pawn & Gun");
        }
        loc.shortname.setText("Pawnshop");
      case SITE_CORPORATE_HOUSE:
        if (laws[LAW_CORPORATE] == -2 && laws[LAW_TAX] == -2) {
          loc.rename("CEO Castle", "CEO Castle");
        } else {
          loc.rename("CEO Residence", "CEO House");
        }
      case SITE_RESIDENTIAL_SHELTER:
        loc.rename("Homeless Shelter", "Shelter");
      case SITE_INDUSTRY_WAREHOUSE:
        do {
          loc.name.setText("Abandoned ");
          switch (rng.draw(10)) {
            case 0:
              loc.name.append("Meat Plant");
              loc.shortname.setText("Meat Plant");
            case 1:
              loc.name.append("Warehouse");
              loc.shortname.setText("Warehouse");
            case 2:
              loc.name.append("Paper Mill");
              loc.shortname.setText("Paper Mill");
            case 3:
              loc.name.append("Cement Factory");
              loc.shortname.setText("Cement");
            case 4:
              loc.name.append("Fertilizer Plant");
              loc.shortname.setText("Fertilizer");
            case 5:
              loc.name.append("Drill Factory");
              loc.shortname.setText("Drill");
            case 6:
              loc.name.append("Steel Plant");
              loc.shortname.setText("Steel");
            case 7:
              loc.name.append("Packing Plant");
              loc.shortname.setText("Packing");
            case 8:
              loc.name.append("Toy Factory");
              loc.shortname.setText("Toy");
            case 9:
              loc.name.append("Building Site");
              loc.shortname.setText("Building");
          }
        } while (loc.duplicatelocation());
      case SITE_INDUSTRY_POLLUTER:
        switch (rng.draw(5)) {
          case 0:
            loc.rename("Aluminum Factory", "Alum Fact");
          case 1:
            loc.rename("Plastic Factory", "Plast Fact");
          case 2:
            loc.rename("Oil Refinery", "Refinery");
          case 3:
            loc.rename("Auto Plant", "Auto Plant");
          case 4:
            loc.rename("Chemical Factory", "Chem Fact");
        }
      case SITE_MEDIA_CABLENEWS:
        loc.rename("Cable News Station", "News Station");
      case SITE_MEDIA_AMRADIO:
        loc.rename("AM Radio Station", "Radio Station");
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        do {
          lastName(loc.name, true);
          loc.shortname.setText(formatText("%s Condos", [loc.name]));
          loc.name.append(" Condominiums");
        } while (loc.duplicatelocation());
      case SITE_RESIDENTIAL_APARTMENT:
        do {
          lastName(loc.name, true);
          loc.shortname.setText(formatText("%s Apts", [loc.name]));
          loc.name.append(" Apartments");
        } while (loc.duplicatelocation());
      case SITE_RESIDENTIAL_TENEMENT:
        do {
          do {
            lastName(loc.name, true);
          } while (loc.name.length > 7);
          loc.name.append(" St. Housing Projects");
          loc.shortname.setText("Projects");
        } while (loc.duplicatelocation());
      case SITE_HOSPITAL_UNIVERSITY:
        loc.rename("The University Hospital", "U Hospital");
      case SITE_HOSPITAL_CLINIC:
        loc.rename("The Free Clinic", "Clinic");
      case SITE_LABORATORY_GENETIC:
        lastName(loc.name, true);
        loc.name.append(" Genetics");
        loc.shortname.setText("Genetics Lab");
      case SITE_LABORATORY_COSMETICS:
        lastName(loc.name, true);
        loc.name.append(" Cosmetics");
        loc.shortname.setText("Cosmetics Lab");
      case SITE_BUSINESS_CARDEALERSHIP:
        generateName(loc.name, GENDER_WHITEMALEPATRIARCH);
        loc.name.append("'s Used Cars");
        loc.shortname.setText("Used Cars");
      case SITE_BUSINESS_DEPTSTORE:
        lastName(loc.name, true);
        loc.name.append("'s Department Store");
        loc.shortname.setText("Dept. Store");
      case SITE_BUSINESS_HALLOWEEN:
        loc.rename("The Oubliette", "Oubliette");
      case SITE_INDUSTRY_SWEATSHOP:
        lastName(loc.name, true);
        loc.name.append(" Garment Makers");
        loc.shortname.setText("Sweatshop");
      case SITE_BUSINESS_CRACKHOUSE:
        do {
          lastName(loc.name, true);
          loc.name.append(" St. ");
          if (laws[LAW_DRUGS] == 2) {
            switch (rng.draw(4)) {
              case 0:
                loc.name.append("Recreational Drugs Center");
                loc.shortname.setText("Drugs Center");
              case 1:
                loc.name.append("Coffee House");
                loc.shortname.setText("Coffee House");
              case 2:
                loc.name.append("Cannabis Lounge");
                loc.shortname.setText("Cannabis Lounge");
              case 3:
                loc.name.append("Marijuana Dispensary");
                loc.shortname.setText("Dispensary");
            }
          } else {
            loc.name.append("Crack House");
            loc.shortname.setText("Crack House");
          }
        } while (loc.duplicatelocation());
      case SITE_BUSINESS_JUICEBAR:
        loc.name.setText("");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Natural");
          case 1:
            loc.name.append("Harmonious");
          case 2:
            loc.name.append("Restful");
          case 3:
            loc.name.append("Healthy");
          case 4:
            loc.name.append("New You");
        }
        loc.name.append(" ");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Diet");
          case 1:
            loc.name.append("Methods");
          case 2:
            loc.name.append("Plan");
          case 3:
            loc.name.append("Orange");
          case 4:
            loc.name.append("Carrot");
        }
        loc.name.append(" Juice Bar");
        loc.shortname.setText("Juice Bar");
      case SITE_BUSINESS_VEGANCOOP:
        loc.name.setText("");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Asparagus");
          case 1:
            loc.name.append("Tofu");
          case 2:
            loc.name.append("Broccoli");
          case 3:
            loc.name.append("Radish");
          case 4:
            loc.name.append("Eggplant");
        }
        loc.name.append(" ");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Forest");
          case 1:
            loc.name.append("Rainbow");
          case 2:
            loc.name.append("Garden");
          case 3:
            loc.name.append("Farm");
          case 4:
            loc.name.append("Meadow");
        }
        loc.name.append(" Vegan Co-op");
        loc.shortname.setText("Vegan Co-op");
      case SITE_BUSINESS_INTERNETCAFE:
        loc.name.setText("");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Electric");
          case 1:
            loc.name.append("Wired");
          case 2:
            loc.name.append("Nano");
          case 3:
            loc.name.append("Micro");
          case 4:
            loc.name.append("Techno");
        }
        loc.name.append(" ");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Panda");
          case 1:
            loc.name.append("Troll");
          case 2:
            loc.name.append("Latte");
          case 3:
            loc.name.append("Unicorn");
          case 4:
            loc.name.append("Pixie");
        }
        loc.name.append(" Internet Cafe");
        loc.shortname.setText("Net Cafe");
      case SITE_BUSINESS_CIGARBAR:
        lastName(str, true);
        loc.name.setText("The ");
        loc.name.append(str.toString());
        loc.name.append(" Gentlemen's Club");
        loc.shortname.setText("Cigar Bar");
      case SITE_BUSINESS_LATTESTAND:
        loc.name.setText("");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Frothy");
          case 1:
            loc.name.append("Milky");
          case 2:
            loc.name.append("Caffeine");
          case 3:
            loc.name.append("Morning");
          case 4:
            loc.name.append("Evening");
        }
        loc.name.append(" ");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Mug");
          case 1:
            loc.name.append("Cup");
          case 2:
            loc.name.append("Jolt");
          case 3:
            loc.name.append("Wonder");
          case 4:
            loc.name.append("Express");
        }
        loc.name.append(" Latte Stand");
        loc.shortname.setText("Latte Stand");
      case SITE_OUTDOOR_PUBLICPARK:
        lastName(loc.name, true);
        loc.name.append(" Park");
        loc.shortname.setText("Park");
      case SITE_RESIDENTIAL_BOMBSHELTER:
        loc.rename("Fallout Shelter", "Bomb Shelter");
      case SITE_BUSINESS_BARANDGRILL:
        loc.rename("Desert Eagle Bar & Grill", "Bar & Grill");
      case SITE_OUTDOOR_BUNKER:
        loc.rename("Robert E. Lee Bunker", "Bunker");
      case SITE_BUSINESS_ARMSDEALER:
        loc.rename("Black Market", "Black Market");
      case SITE_LABORATORY_SUPERHERO:
        loc.rename("Superhero Base", "Super Base");
      case SITE_RESIDENTIAL_RESERVATION:
        loc.name.setText(amerindianName(false));
        loc.name.append(" Reservation");
        loc.shortname.setText("Reservation");
      case SITE_RESIDENTIAL_MAFIA:
        lastName(str, true);
        loc.name.setText("Don ");
        loc.name.append(str.toString());
        loc.name.append("'s Mansion");
        loc.shortname.setText("Mafia House");
      case SITE_RESIDENTIAL_TERRAVITAE:
        loc.rename("Vivian Pines' House", "TV House");
      case SITE_BUSINESS_CHURCH:
        loc.name.setText("");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Holy");
          case 1:
            loc.name.append("Sacred");
          case 2:
            loc.name.append("Universal");
          case 3:
            loc.name.append("Personal");
          case 4:
            loc.name.append("Conservative");
        }
        loc.name.append(" Church of ");
        switch (rng.draw(5)) {
          case 0:
            loc.name.append("Peace");
          case 1:
            loc.name.append("Love");
          case 2:
            loc.name.append("Faith");
          case 3:
            loc.name.append("Bigotry");
          case 4:
            loc.name.append("You");
        }
        loc.shortname.setText("Church");
      case SITE_BUSINESS_TERRAVITAE:
        loc.rename("Terra Vitae Office", "TV Office");
      case SITE_OUTDOOR_PLAZA:
        lastName(loc.name, true);
        loc.name.append(" Plaza");
        loc.shortname.setText("Plaza");

      case SITE_OUTDOOR_WILDERNESS:
        loc.rename("Wilderness", "Wilderness");
      case SITE_EVIL_SUPERVILLAIN:
        for (;;) {
          switch (rng.draw(8)) {
            case 0:
              loc.name.setText("Underground Mausoleum");
              loc.shortname.setText("Tomb");
            case 1:
              loc.name.setText("Spacious Sewer");
              loc.shortname.setText("Sewer");
            case 2:
              loc.name.setText("Mysterious Cave Complex");
              loc.shortname.setText("Cave");
            case 3:
              loc.name.setText("Secret Laboratory");
              loc.shortname.setText("SecLab");
            case 4:
              loc.name.setText("Ominous Castle");
              loc.shortname.setText("Castle");
            case 5:
              loc.name.setText("Forgotten Temple");
              loc.shortname.setText("Temple");
            case 6:
              loc.name.setText("Space Rift");
              loc.shortname.setText("Rift");
            case 7:
              loc.name.setText("Black Skyscraper");
              loc.shortname.setText("Skyscraper");
          }
          namecount = 0;
          for (int i = 0; i.toUnsigned(32) < locations.length; i++) {
            if (loc.name.toString().compareTo(locations[i].name.toString()) ==
                0) {
              namecount++;
            }
          }
          if (namecount == 1) {
            break;
          } else if (namecount == 0) {
            break;
          }
        }
      case SITE_MEDIA_MOVIES:
        loc.name.setText("");
        switch (rng.draw(7)) {
          case 0:
            loc.name.append("Columbian Pictures");
          case 1:
            loc.name.append("Warning Bros. Pictures");
          case 2:
            loc.name.append("Walt Kidney Pictures");
          case 3:
            loc.name.append("Galactic Pictures");
          case 4:
            loc.name.append("20th Century Vole");
          case 5:
            loc.name.append("Utmost Pictures");
          case 6:
            loc.name.append("Aeon Productions");
        }
        loc.shortname.setText("Movies");
    }
  }

  Location? findSiteById(int id) {
    for (int i = 0; i < locations.length; i++) {
      if (locations[i].id == id) {
        return locations[i];
      }
    }
    return null;
  }

  Location? findSiteInCity(int siteType, int city) {
    final i = findSiteIndexInCity(siteType, city);
    if (i != -1) {
      return locations[i];
    } else {
      return null;
    }
  }

  int findSiteIndexInCity(int siteType, int city) {
    for (int i = 0; i < locations.length; i++) {
      if (locations[i].type == siteType &&
          (!multipleCityMode || city == -1 || locations[i].city == city)) {
        return i;
      }
    }
    return -1;
  }

  int findGlobalSite(int siteType) {
    int i = 0;
    for (i = 0; i.toUnsigned(32) < locations.length; i++) {
      if (locations[i].type == siteType) {
        return i;
      }
    }
    return -1;
  }

  int findSiteIndexInSameCity(int siteType, int siteIndex) {
    int city = -1;
    if (siteIndex >= 0) {
      city = locations[siteIndex].city;
    }
    return findSiteIndexInCity(siteType, city);
  }

  void makeClassicWorld(bool hasmaps) {
    const Location? city = null;
    Location? district;
    Location? site;
    int id = 0;
    if (city != null) {
      district = city.addchild(SITE_DOWNTOWN);
    } else {
      locations.add(district = Location.ofType(this, SITE_DOWNTOWN, -1));
    }
    district!.id = id++;
    district.area = 0;
    district.mapped = hasmaps;
    site = district.addchild(SITE_OUTDOOR_PLAZA);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT_UPSCALE);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_BANK);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_FIRESTATION);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_MEDIA_AMRADIO);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_MEDIA_CABLENEWS);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_CIGARBAR);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_LATTESTAND);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_BARANDGRILL);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    site.mapped = false;
    site = district.addchild(SITE_BUSINESS_CHURCH);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_LABORATORY_SUPERHERO);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    site = district.addchild(SITE_MEDIA_MOVIES);
    site!.id = id++;
    if (city != null) {
      district = city.addchild(SITE_COMMERCIAL);
    } else {
      locations.add(district = Location.ofType(this, SITE_COMMERCIAL, -1));
    }
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_BUSINESS_DEPTSTORE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_PAWNSHOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_HALLOWEEN);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CARDEALERSHIP);
    site!.id = id++;
    if (city != null) {
      district = city.addchild(SITE_UDISTRICT);
    } else {
      locations.add(district = Location.ofType(this, SITE_UDISTRICT, -1));
    }
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_UNIVERSITY);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_CLINIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_GENETIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_COSMETICS);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_VEGANCOOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_JUICEBAR);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_INTERNETCAFE);
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_TERRAVITAE);
    site!.id = id++;
    site.renting = RENTING_TERRAVITAE;
    if (city != null) {
      district = city.addchild(SITE_INDUSTRIAL);
    } else {
      locations.add(district = Location.ofType(this, SITE_INDUSTRIAL, -1));
    }
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_INDUSTRY_WAREHOUSE);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_MAFIA);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_TENEMENT);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_POLLUTER);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_SWEATSHOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CRACKHOUSE);
    site!.id = id++;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_BOMBSHELTER);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    if (city != null) {
      district = city.addchild(SITE_OUTOFTOWN);
    } else {
      locations.add(district = Location.ofType(this, SITE_OUTOFTOWN, -1));
    }
    district!.id = id++;
    district.area = 1;
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_INTELLIGENCEHQ);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_NUCLEAR);
    site!.id = id++;
    site = district.addchild(SITE_CORPORATE_HEADQUARTERS);
    site!.id = id++;
    site = district.addchild(SITE_CORPORATE_HOUSE);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_ARMYBASE);
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_BUNKER);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    site = district.addchild(SITE_RESIDENTIAL_TERRAVITAE);
    site!.id = id++;
    site.renting = RENTING_TERRAVITAE;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_RESERVATION);
    site!.id = id++;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    if (city != null) {
      district = city.addchild(SITE_TRAVEL);
    } else {
      locations.add(district = Location.ofType(this, SITE_TRAVEL, -1));
    }
    district!.id = id++;
    district.area = 1;
    site = district.addchild(SITE_GOVERNMENT_WHITE_HOUSE);
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_WILDERNESS);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
  }

  void makeWorld(bool hasmaps) {
    if (!multipleCityMode) {
      makeClassicWorld(hasmaps);
      return;
    }
    // MAKE LOCATIONS
    Location? city;
    Location? district;
    Location? site;
    int id = 0;
    // Seattle
    locations.add(city = Location.ofType(this, SITE_CITY_SEATTLE, -1));
    // Seattle
    city.id = id++;
    district = city.addchild(SITE_DOWNTOWN);
    district!.id = id++;
    district.area = 0;
    district.mapped = hasmaps;
    site = district.addchild(SITE_OUTDOOR_PLAZA);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT_UPSCALE);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_BANK);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_GOVERNMENT_FIRESTATION);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_MEDIA_AMRADIO);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_CIGARBAR);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_LATTESTAND);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_DEPTSTORE);
    site!.id = id++;
    site.mapped = hasmaps;
    site = district.addchild(SITE_BUSINESS_BARANDGRILL);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    site.mapped = false;
    site = district.addchild(SITE_BUSINESS_CHURCH);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_SUPERHERO);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    district = city.addchild(SITE_UDISTRICT);
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_UNIVERSITY);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_CLINIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_GENETIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_COSMETICS);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_VEGANCOOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_JUICEBAR);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_INTERNETCAFE);
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_HALLOWEEN);
    site!.id = id++;
    district = city.addchild(SITE_INDUSTRIAL);
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_INDUSTRY_WAREHOUSE);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_TENEMENT);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_POLLUTER);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_SWEATSHOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CRACKHOUSE);
    site!.id = id++;
    site.upgradable = true;
    site = district.addchild(SITE_BUSINESS_PAWNSHOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CARDEALERSHIP);
    site!.id = id++;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    district = city.addchild(SITE_OUTOFTOWN);
    district!.id = id++;
    district.area = 1;
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_INTELLIGENCEHQ);
    site!.id = id++;
    // Site(SITE_INDUSTRY_NUCLEAR)
    site = district.addchild(SITE_CORPORATE_HEADQUARTERS);
    // Site(SITE_INDUSTRY_NUCLEAR)
    site!.id = id++;
    // Site(SITE_CORPORATE_HOUSE)
    site = district.addchild(SITE_GOVERNMENT_ARMYBASE);
    // Site(SITE_CORPORATE_HOUSE)
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_RESERVATION);
    site!.id = id++;
    // New York City
    locations.add(city = Location.ofType(this, SITE_CITY_NEW_YORK, -1));
    // New York City
    city.id = id++;
    district = city.addchild(SITE_DOWNTOWN);
    district!.id = id++;
    district.area = 0;
    district.name.setText("Manhattan Island");
    district.shortname.setText("Manhattan");
    // DistrictProperty(mapped, hasmaps)
    site = district.addchild(SITE_OUTDOOR_PLAZA);
    // DistrictProperty(mapped, hasmaps)
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT_UPSCALE);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_BANK);
    site!.id = id++;
    site = district.addchild(SITE_CORPORATE_HEADQUARTERS);
    site!.id = id++;
    site = district.addchild(SITE_MEDIA_AMRADIO);
    site!.id = id++;
    site = district.addchild(SITE_MEDIA_CABLENEWS);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CIGARBAR);
    site!.id = id++;
    // Site(SITE_CORPORATE_HOUSE)
    site = district.addchild(SITE_GOVERNMENT_INTELLIGENCEHQ);
    // Site(SITE_CORPORATE_HOUSE)
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_DEPTSTORE);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CHURCH);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_SUPERHERO);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    district = city.addchild(SITE_UDISTRICT);
    district!.id = id++;
    district.area = 0;
    district.name.setText("Brooklyn & Queens");
    district.shortname.setText("Long Island");
    site = district.addchild(SITE_INDUSTRY_WAREHOUSE);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_FIRESTATION);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_UNIVERSITY);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_CLINIC);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_JUICEBAR);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_INTERNETCAFE);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_POLLUTER);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_GENETIC);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_ARMYBASE);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_BOMBSHELTER);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    district = city.addchild(SITE_INDUSTRIAL);
    district!.id = id++;
    district.area = 0;
    district.name.setText("The Bronx");
    district.shortname.setText("The Bronx");
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_RESIDENTIAL_TENEMENT);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_POLLUTER);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_SWEATSHOP);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_COSMETICS);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_VEGANCOOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_PAWNSHOP);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_MAFIA);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CARDEALERSHIP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CRACKHOUSE);
    site!.id = id++;
    site.upgradable = true;
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    district = city.addchild(SITE_OUTOFTOWN);
    district!.id = id++;
    district.area = 1;
    site = district.addchild(SITE_INDUSTRY_NUCLEAR);
    site!.id = id++;
    // Los Angeles
    locations.add(city = Location.ofType(this, SITE_CITY_LOS_ANGELES, -1));
    // Los Angeles
    city.id = id++;
    district = city.addchild(SITE_DOWNTOWN);
    district!.id = id++;
    district.area = 0;
    site = district.addchild(SITE_OUTDOOR_PLAZA);
    site!.id = id++;
    // DistrictProperty(mapped, hasmaps)
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    // DistrictProperty(mapped, hasmaps)
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_BANK);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_FIRESTATION);
    site!.id = id++;
    site = district.addchild(SITE_CORPORATE_HEADQUARTERS);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_UNIVERSITY);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_DEPTSTORE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CHURCH);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_SUPERHERO);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    district = city.addchild(SITE_UDISTRICT);
    district!.id = id++;
    district.area = 0;
    district.name.setText("Greater Hollywood");
    district.shortname.setText("Hollywood");
    site = district.addchild(SITE_MEDIA_MOVIES);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_APARTMENT_UPSCALE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_VEGANCOOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_HALLOWEEN);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CIGARBAR);
    site!.id = id++;
    // Site(SITE_MEDIA_CABLENEWS)
    site = district.addchild(SITE_MEDIA_AMRADIO);
    // Site(SITE_MEDIA_CABLENEWS)
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    site = district.addchild(SITE_CORPORATE_HOUSE);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_MAFIA);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_TERRAVITAE);
    site!.id = id++;
    site.renting = RENTING_TERRAVITAE;
    district = city.addchild(SITE_INDUSTRIAL);
    district!.id = id++;
    district.area = 0;
    district.name.setText("Seaport Area");
    district.shortname.setText("Seaport");
    site = district.addchild(SITE_INDUSTRY_WAREHOUSE);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site.upgradable = true;
    site = district.addchild(SITE_RESIDENTIAL_TENEMENT);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_CLINIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_GENETIC);
    site!.id = id++;
    site = district.addchild(SITE_LABORATORY_COSMETICS);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_POLLUTER);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_PAWNSHOP);
    site!.id = id++;
    site = district.addchild(SITE_INDUSTRY_SWEATSHOP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CARDEALERSHIP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CRACKHOUSE);
    site!.id = id++;
    site.upgradable = true;
    district = city.addchild(SITE_OUTOFTOWN);
    district!.id = id++;
    district.area = 1;
    district.name.setText("Outskirts & Orange County");
    site = district.addchild(SITE_RESIDENTIAL_TERRAVITAE);
    site!.id = id++;
    site.renting = RENTING_TERRAVITAE;
    site.upgradable = true;
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    // Site(SITE_GOVERNMENT_INTELLIGENCEHQ)
    site = district.addchild(SITE_INDUSTRY_NUCLEAR);
    // Site(SITE_GOVERNMENT_INTELLIGENCEHQ)
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_ARMYBASE);
    site!.id = id++;
    site = district.addchild(SITE_OUTDOOR_BUNKER);
    site!.id = id++;
    site.renting = RENTING_CCS;
    site.hidden = true;
    site = district.addchild(SITE_RESIDENTIAL_RESERVATION);
    site!.id = id++;
    // Washington, DC
    locations.add(city = Location.ofType(this, SITE_CITY_WASHINGTON_DC, -1));
    // Washington, DC
    city.id = id++;
    district = city.addchild(SITE_DOWNTOWN);
    district!.id = id++;
    district.area = 0;
    district.name.setText("Downtown");
    // DistrictProperty(mapped, hasmaps)
    site = district.addchild(SITE_OUTDOOR_PLAZA);
    // DistrictProperty(mapped, hasmaps)
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_FIRESTATION);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_BANK);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CARDEALERSHIP);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_CHURCH);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_CLINIC);
    site!.id = id++;
    site = district.addchild(SITE_HOSPITAL_UNIVERSITY);
    site!.id = id++;
    site = district.addchild(SITE_BUSINESS_DEPTSTORE);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_LABORATORY_SUPERHERO);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    district = city.addchild(SITE_UDISTRICT);
    district!.id = id++;
    district.area = 0;
    district.name.setText("National Mall");
    district.shortname.setText("Mall");
    site = district.addchild(SITE_OUTDOOR_PUBLICPARK);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_WHITE_HOUSE);
    site!.id = id++;
    district = city.addchild(SITE_OUTOFTOWN);
    district!.id = id++;
    district.area = 1;
    district.name.setText("Arlington");
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_INTELLIGENCEHQ);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_ARMYBASE);
    site!.id = id++;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
    // Outside of any city
    locations.add(city = Location.ofType(this, SITE_CITY_NOCITY, -1));
    // Outside of any city
    city.id = id++;
    district = city.addchild(SITE_OUTOFTOWN);
    district!.id = id++;
    district.area = 1;
    site = district.addchild(SITE_OUTDOOR_WILDERNESS);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_GOVERNMENT_POLICESTATION);
    site!.id = id++;
    site.name.setText("Ranger Station");
    site = district.addchild(SITE_GOVERNMENT_COURTHOUSE);
    site!.id = id++;
    site = district.addchild(SITE_GOVERNMENT_PRISON);
    site!.id = id++;
    site = district.addchild(SITE_RESIDENTIAL_SHELTER);
    site!.id = id++;
    site.renting = RENTING_PERMANENT;
    site = district.addchild(SITE_EVIL_SUPERVILLAIN);
    site!.id = id++;
    site.hidden = true;
    site.mapped = false;
  }
}
