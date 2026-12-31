// ignore_for_file: constant_identifier_names

import 'package:lcs_new_age/location/location_type.dart';

// The runtime, editor and command-line validator use the same dimensions and names.
const MAPX = 70;
const MAPY = 23;
const MAPZ = 10;

String dameMapNameForSiteType(SiteType type) => switch (type) {
  SiteType.tenement => "ApartmentIndustrial",
  SiteType.apartment => "ApartmentUniversity",
  SiteType.upscaleApartment => "ApartmentDowntown",
  SiteType.warehouse => "Warehouse",
  SiteType.homelessEncampment => "HomelessCamp",
  SiteType.drugHouse => "CrackHouse",
  SiteType.barAndGrill => "BarAndGrill",
  SiteType.bombShelter => "BombShelter",
  SiteType.bunker => "Bunker",
  SiteType.cosmeticsLab => "CosmeticsLab",
  SiteType.geneticsLab => "GeneticsLab",
  SiteType.policeStation => "PoliceStation",
  SiteType.courthouse => "Courthouse",
  SiteType.prison => "Prison",
  SiteType.intelligenceHQ => "IntelligenceHQ",
  SiteType.armyBase => "ArmyBase",
  SiteType.fireStation => "FireStation",
  SiteType.sweatshop => "Sweatshop",
  SiteType.dirtyIndustry => "Factory",
  SiteType.corporateHQ => "CorporateHQ",
  SiteType.ceoHouse => "CEOHouse",
  SiteType.amRadioStation => "RadioStation",
  SiteType.cableNewsStation => "CableNews",
  SiteType.juiceBar => "JuiceBar",
  SiteType.internetCafe => "InternetCafe",
  SiteType.latteStand => "LatteStand",
  SiteType.veganCoOp => "VeganCoOp",
  SiteType.publicPark => "Park",
  SiteType.bank => "Bank",
  SiteType.nuclearPlant => "NuclearPlant",
  SiteType.whiteHouse => "WhiteHouse",
  _ => "",
};

final Map<String, SiteType> siteForMap = {
  for (final site in SiteType.values)
    if (dameMapNameForSiteType(site).isNotEmpty)
      dameMapNameForSiteType(site): site,
};
