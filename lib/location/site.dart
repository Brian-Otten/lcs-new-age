import 'dart:math';

import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/compound.dart';
import 'package:lcs_new_age/location/district.dart';
import 'package:lcs_new_age/location/location.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

part 'site.g.dart';

// Site construction and naming can stop at the first match. Read the live
// district lists, including any locations added during world generation.
Iterable<District> get _worldDistricts => cities.expand((city) => city.districts);

@JsonSerializable(ignoreUnannotated: true, constructor: '_restore')
class Site extends Location {
  Site(this.type, [City? city, District? district])
    : name = type.name,
      shortName = type.shortName,
      cityId = city?.id ?? cities.firstOrNull?.id ?? -1,
      districtId = district?.id ?? _worldDistricts.firstOrNull?.id ?? -1,
      id = gameState.nextSiteId++,
      mapseed = nextRngSeed {
    if (type == SiteType.homelessEncampment || type == SiteType.warehouse) {
      controller = SiteController.lcs;
    }
    if (discreet) hidden = true;
    initSiteName(this);
  }

  // Loading a save should neither allocate a live ID nor roll a new site
  // name and map seed just to overwrite them with the stored values.
  Site._restore({
    required this.type,
    required this.id,
    required this.cityId,
    required this.districtId,
    required this.name,
    required this.shortName,
    required this.mapseed,
  });
  factory Site.fromJson(Map<String, dynamic> json) => _$SiteFromJson(json);
  Map<String, dynamic> toJson() => _$SiteToJson(this);
  @JsonKey()
  SiteType type;
  @JsonKey()
  Siege siege = Siege();
  @JsonKey()
  SiteController controller = SiteController.unaligned;
  @JsonKey()
  int rent = 0;
  @JsonKey()
  bool newRental = false;
  @JsonKey()
  int heat = 0;
  @JsonKey(defaultValue: 0)
  int extraHeatFromRuralMobs = 0;
  @JsonKey(defaultValue: 0)
  int extraHeatFromCorps = 0;
  @JsonKey(defaultValue: 0)
  int extraHeatFromCIA = 0;
  @JsonKey(defaultValue: 0)
  int extraHeatFromCCS = 0;
  int get extraHeatFromCCSTarget {
    if (!ccsActive || !lcsInPublicEye) return 0;
    int ccsReach = ccsState.index;
    if (!city.sites.any((s) => s.controller == SiteController.ccs)) {
      ccsReach -= 2;
    }
    if (ccsReach < 0) ccsReach = 0;
    int target =
        ccsReach *
        creaturesPresent.where((e) => e.isCriminal && e.isActiveLiberal).length;
    if ([
      SiteType.barAndGrill,
      SiteType.bombShelter,
      SiteType.bunker,
    ].contains(type)) {
      target *= 3;
    }
    return target;
  }

  @JsonKey()
  bool hasFlag = false;
  @JsonKey(defaultValue: 'FLAG_US')
  String flyingFlagId = 'FLAG_US';
  FlagType? get flyingFlag => hasFlag ? flagTypes[flyingFlagId] : null;
  @JsonKey(includeToJson: true, includeFromJson: true, defaultValue: false)
  bool _businessFront = false;
  bool get businessFront {
    if (type == SiteType.barAndGrill) {
      return true;
    }
    return _businessFront;
  }

  set businessFront(bool value) {
    _businessFront = value;
    if (!value) {
      // Older saves stored the alias in the site's own short name.
      if (frontName != null && frontShortName == null) {
        shortName = type.shortName;
      }
      frontName = null;
      frontShortName = null;
    }
  }
  @JsonKey()
  int closed = 0;
  bool get isClosed => closed > 0;
  @JsonKey()
  int highSecurity = 0;
  bool get hasHighSecurity => highSecurity > 0;
  @JsonKey()
  bool hidden = false;
  @JsonKey()
  bool mapped = false;
  @JsonKey()
  int id;
  @JsonKey()
  int cityId;
  @override
  City get city => cities.firstWhere((c) => c.id == cityId);
  @JsonKey()
  int districtId;
  District get district => _worldDistricts.firstWhere((d) => d.id == districtId);
  @JsonKey()
  Compound compound = Compound();
  @JsonKey()
  List<Item> loot = [];
  @JsonKey()
  int mapseed;
  @JsonKey()
  List<SiteTileChange> changes = [];

  @JsonKey()
  @override
  String name;
  @JsonKey()
  String shortName;
  @JsonKey()
  String? frontName;
  @JsonKey()
  String? frontShortName;

  bool get upgradable {
    switch (type) {
      case SiteType.warehouse:
      case SiteType.barAndGrill:
      case SiteType.bombShelter:
      case SiteType.bunker:
      case SiteType.drugHouse:
        return true;
      default:
        return false;
    }
  }

  bool get discreet {
    if (type == SiteType.bombShelter || type == SiteType.bunker) {
      return true;
    }
    return false;
  }

  void rename(String name, String shortName) {
    this.name = name;
    this.shortName = shortName;
  }

  @override
  int get area => district.area;

  bool get isPartOfTheJusticeSystem =>
      type == SiteType.policeStation ||
      type == SiteType.courthouse ||
      type == SiteType.prison;
  bool get isSafehouse => controller == SiteController.lcs;

  bool get chargesRent =>
      type == SiteType.tenement ||
      type == SiteType.apartment ||
      type == SiteType.upscaleApartment;

  @override
  String getName({bool short = false, bool includeCity = false}) {
    String fullName = short
        ? (frontShortName ?? shortName)
        : (frontName ?? name);
    if (includeCity && multipleCityMode) {
      return '$fullName, ${city.getName(short: true)}';
    } else {
      return fullName;
    }
  }

  Iterable<Creature> get creaturesPresent =>
      pool.where((element) => element.locationId == idString);

  int get numberEating => creaturesPresent
      .where((e) => e.alive && e.align == Alignment.liberal)
      .length;

  ({int eaters, int days}) get foodSupply {
    final eaters = numberEating;
    return (eaters: eaters, days: (compound.rations / max(eaters, 1)).round());
  }

  int get foodDaysLeft => foodSupply.days;

  int get heatProtection {
    int protection = 15;
    if (type == SiteType.homelessEncampment) protection = 3;
    if (type == SiteType.tenement) protection = 30;
    if (type == SiteType.apartment) protection = 60;
    if (type == SiteType.upscaleApartment || discreet || businessFront) {
      protection = 80;
    }
    int flagSecrecy = flagSecrecyWhenFlying(flyingFlag);
    if (flagSecrecy > 0) protection += flagSecrecy;
    return protection.clamp(0, 95);
  }

  @override
  String get idString => "Site$id";

  @override
  void init() {
    mapseed = nextRngSeed;
    hasFlag = false;
    newRental = false;
    heat = 0;
    closed = 0;
    mapped = false;
    highSecurity = 0;
    changes.clear();
    compound = Compound();
    businessFront = false;

    initSiteName(this);
  }

  bool isDuplicateLocation() {
    return _worldDistricts.any(
      (district) => district.sites.any((site) => site != this && site.name == name),
    );
  }

  /* add all items from a list to a location, and deal with money properly */
  void addLootAndProcessMoney(List<Item> loot) {
    List<Item> lootCopy = loot.toList();
    loot.clear();
    for (Item l in lootCopy) {
      if (l is Money) {
        ledger.addFunds(l.stackSize, Income.thievery);
      } else {
        // Empty squad inventory into base inventory
        this.loot.add(l);
      }
    }
  }
}

enum SiteController { lcs, ccs, unaligned }

Site? findSiteInSameCity(City? city, SiteType type) =>
    city?.sites.firstWhereOrNull((e) => e.type == type);

void initSiteName(Site loc) {
  // NOTE: make sure to keep code here matching code in updateworld_laws() in
  // monthly.cpp for when names are changed
  switch (loc.type) {
    case SiteType.policeStation:
      if (deathSquadsActive) {
        loc.rename("Death Squad HQ", "Death HQ");
      } else {
        loc.rename("Police Station", "Police");
      }
    case SiteType.courthouse:
      if (laws[Law.deathPenalty] == DeepAlignment.archConservative) {
        loc.rename("Halls of Ultimate Judgment", "Judge Hall");
      } else {
        loc.rename("Courthouse", "Courthouse");
      }
    case SiteType.fireStation:
      if (noProfanity) {
        loc.rename("Fireman HQ", "Fire HQ");
        loc.hidden = false;
      } else {
        loc.rename("Fire Station", "Fire Dept.");
        loc.hidden = true;
      }
    case SiteType.prison:
      if (laws[Law.prisons] == DeepAlignment.archConservative) {
        const adjective = ["Happy", "Cheery", "Quiet", "Green", "Nectar"];
        const noun = ["Valley", "Meadow", "Hills", "Glade", "Forest"];
        loc.name = "${adjective.random} ${noun.random} Forced Labor Camp";
        loc.shortName = "Joycamp";
      } else {
        loc.name = "${lastName(Gender.whiteMalePatriarch)} Prison";
        loc.shortName = "Prison";
      }
    case SiteType.universityHospital:
      switch (loc.cityId) {
        case 1: // Seattle
          loc.name = "UW Medical Center";
          loc.shortName = "UW Medical";
        case 2: // New York
          loc.name = "NewYork-Presbyterian Hospital";
          loc.shortName = "NYP Hospital";
        case 3: // Los Angeles
          loc.name = "LA General Medical Center";
          loc.shortName = "LA General";
        case 4: // Washington DC
          loc.name = "MedStar Washington";
          loc.shortName = "MedStar";
        default: // It is a mystery
          loc.name = "University Hospital";
          loc.shortName = "Hospital";
      }
    case SiteType.nursingHome:
      const adjective = [
        "Happy",
        "Gentle",
        "Quiet",
        "Radiant",
        "Loving",
        "Tender",
        "Joyful",
      ];
      const noun = [
        "Journey",
        "Moments",
        "Compass",
        "Touch",
        "Oasis",
        "Care",
        "Reflections",
      ];
      loc.name = "${adjective.random} ${noun.random} Nursing Home";
      loc.shortName = "NursingHome";
    case SiteType.insuranceOffice:
      const adjective = ["United", "Human", "Blue", "First", "Golden"];
      const noun = ["Cross", "Health", "Care", "Life", "Well"];
      loc.name = "${adjective.random} ${noun.random} Insurance";
      loc.shortName = "Insurance";
    case SiteType.nuclearPlant:
      if (laws[Law.nuclearPower] == DeepAlignment.eliteLiberal) {
        loc.rename("Nuclear Waste Center", "Nuclear");
      } else {
        loc.rename("Nuclear Power Plant", "Nuclear");
      }
    case SiteType.intelligenceHQ:
      if (nineteenEightyFour) {
        loc.rename("Ministry of Love", "Miniluv");
      } else {
        loc.rename("Intelligence HQ", "Int. HQ");
      }
    case SiteType.armyBase:
      if (nineteenEightyFour) {
        loc.rename("Ministry of Peace", "Minipax");
      } else {
        loc.name = "${lastName(Gender.whiteMalePatriarch)} Army Base";
        loc.shortName = "Army Base";
      }
    case SiteType.pawnShop:
      String name = lastName();
      if (laws[Law.gunControl] == DeepAlignment.eliteLiberal) {
        loc.name = "$name's Pawnshop";
      } else {
        loc.name = "$name Pawn & Gun";
      }
      loc.shortName = "Pawnshop";
    case SiteType.ceoHouse:
      if (corporateFeudalism) {
        loc.rename("CEO Castle", "CEO Castle");
      } else {
        loc.rename("CEO Mansion", "CEO House");
      }
    case SiteType.warehouse:
      const adjectives = ["Abandoned", "Forgotten", "Old", "Haunted"];
      const buildings = [
        ("Meat Plant", "Meat Plant"),
        ("Warehouse", "Warehouse"),
        ("Paper Mill", "Paper Mill"),
        ("Schoolhouse", "School"),
        ("Motel", "Old Motel"),
        ("Bus Garage", "Bus Garage"),
        ("Steel Plant", "Steel Plant"),
        ("Church", "Old Church"),
        ("Toy Factory", "Toymakers"),
        ("Train Station", "Station"),
        ("Auto Plant", "Auto Plant"),
        ("Textile Mill", "Textile Mill"),
        ("Cannery", "Cannery"),
        ("Office Building", "Offices"),
        ("Brewery", "Brewery"),
        ("Clinic", "Old Clinic"),
        ("Library", "Library"),
        ("Museum", "Museum"),
        ("Restaurant", "Restaurant"),
      ];
      do {
        final adjective = adjectives.random;
        final (building, shortName) = buildings.random;
        loc.name = "$adjective $building";
        loc.shortName = shortName;
      } while (loc.isDuplicateLocation());
    case SiteType.dirtyIndustry:
      switch (lcsRandom(5)) {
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
    case SiteType.upscaleApartment:
      do {
        String name = lastName();
        loc.shortName = "Condos";
        loc.name = "$name Condominiums";
      } while (loc.isDuplicateLocation());
    case SiteType.apartment:
      do {
        String name = lastName();
        loc.shortName = "Apartment";
        loc.name = "$name Apartments";
      } while (loc.isDuplicateLocation());
    case SiteType.tenement:
      do {
        String name;
        do {
          name = lastName();
        } while (name.length > 7);
        loc.name = "$name St. Housing Projects";
        loc.shortName = "Projects";
      } while (loc.isDuplicateLocation());
    case SiteType.geneticsLab:
      loc.name = "${lastName()} Genetics";
      loc.shortName = "Genetics";
    case SiteType.cosmeticsLab:
      loc.name = "${lastName()} Cosmetics";
      loc.shortName = "Cosmetics";
    case SiteType.carDealership:
      String name = firstName(Gender.whiteMalePatriarch);
      loc.name = "$name's Used Cars";
      loc.shortName = "Car Dealer";
    case SiteType.departmentStore:
      loc.name = "${lastName()}'s Department Store";
      loc.shortName = "Dept. Store";
    case SiteType.sweatshop:
      loc.name = "${lastName()} Garment Makers";
      loc.shortName = "Sweatshop";
    case SiteType.drugHouse:
      if (loc.controller == SiteController.lcs) {
        String name = loc.name.split(" ").first;
        loc.name = "$name St. Safehouse";
        loc.shortName = "Safehouse";
      } else {
        do {
          String name = lastName();
          loc.name = "$name St. ";
          if (laws[Law.drugs] == DeepAlignment.eliteLiberal) {
            switch (lcsRandom(4)) {
              case 0:
                loc.name += "Recreational Drugs Center";
                loc.shortName = "Drug Shop";
              case 1:
                loc.name += "Cannabis Lounge";
                loc.shortName = "Pot Lounge";
              case 2:
                loc.name += "Marijuana Dispensary";
                loc.shortName = "Dispensary";
            }
          } else {
            loc.name += "Drug House";
            loc.shortName = "Drug House";
          }
        } while (loc.isDuplicateLocation());
      }
    case SiteType.juiceBar:
      const adj = ["Natural", "Harmonious", "Restful", "Healthy", "New You"];
      const noun = ["Diet", "Methods", "Plan", "Orange", "Carrot"];
      loc.name = "${adj.random} ${noun.random} Juice Bar";
      loc.shortName = "Juice Bar";
    case SiteType.veganCoOp:
      const veggie = ["Asparagus", "Tofu", "Broccoli", "Radish", "Eggplant"];
      const noun = ["Forest", "Rainbow", "Garden", "Farm", "Meadow"];
      loc.name = "${veggie.random} ${noun.random} Vegan Co-op";
      loc.shortName = "Vegan";
    case SiteType.internetCafe:
      const adj = ["Electric", "Wired", "Nano", "Micro", "Techno"];
      const noun = ["Panda", "Troll", "Latte", "Unicorn", "Pixie"];
      loc.name = "${adj.random} ${noun.random} Internet Cafe";
      loc.shortName = "Net Cafe";
    case SiteType.latteStand:
      const adj = ["Frothy", "Milky", "Caffeine", "Morning", "Evening"];
      const noun = ["Mug", "Cup", "Jolt", "Wonder", "Express"];
      loc.name = "${adj.random} ${noun.random} Latte Stand";
      loc.shortName = "Latte";
    case SiteType.publicPark:
      loc.name = "${lastName()} Park";
      loc.shortName = "Park";
    case SiteType.barAndGrill:
      if (loc.controller == SiteController.lcs) {
        loc.name = "Vegan Bar & Grill";
        loc.shortName = "Vegan Bar";
      } else {
        loc.name = "Desert Eagle Bar & Grill";
        loc.shortName = "Deagle Bar";
      }
    case SiteType.bunker:
      if (loc.controller == SiteController.lcs) {
        loc.name = "Liberation Bunker";
        loc.shortName = "Bunker";
      } else {
        loc.name = "Robert E. Lee Bunker";
        loc.shortName = "Bunker";
      }
    default:
      break;
  }
}
