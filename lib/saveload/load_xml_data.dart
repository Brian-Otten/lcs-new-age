import 'package:flutter/services.dart';
import 'package:lcs_new_age/content/content_catalog.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/creature_type_xml.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/engine/installation.dart';
import 'package:lcs_new_age/items/ammo_type.dart';
import 'package:lcs_new_age/items/ammo_type_xml.dart';
import 'package:lcs_new_age/items/armor_upgrade.dart';
import 'package:lcs_new_age/items/armor_upgrade_xml.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/clothing_type_xml.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/items/flag_type_xml.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/loot_type_xml.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/items/weapon_type_xml.dart';
import 'package:lcs_new_age/sitemode/shop.dart';
import 'package:lcs_new_age/sitemode/shop_xml.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_tabscript.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';
import 'package:lcs_new_age/vehicles/vehicle_type_xml.dart';

void loadingFeedback(String fileName) {
  erase();
  mvaddstr(8, 2, "Loading Liberal Crime Squad...");
  mvaddstr(10, 2, "File: $fileName");
  refresh();
}

Future<void> loadXmlData() async {
  loadingFeedback("sitemaps.txt");
  oldMapMode = !(await readConfigFile("assets/maps/sitemaps.txt"));
  final catalog = await ContentCatalog.load(
    rootBundle.loadString,
    readBytes: (path) async {
      final data = await rootBundle.load(path);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    },
    pack: installation.pack,
    onFile: loadingFeedback,
  );
  for (final element in catalog.entries) {
    final typeName = element.localName;
    final id = element.getAttribute(typeName == 'shop' ? 'name' : 'idname')!;
    switch (typeName) {
      case 'shop':
        parseShop(shopTypes[id] ?? Shop(id), element);
      case 'clothingtype':
        parseClothingType(
          clothingTypes[id] ?? ClothingType(id),
          element,
          (parent) => catalog.lookup('clothingtype', parent)!,
        );
      case 'armorupgrade':
        parseArmorUpgrade(armorUpgrades[id] ?? ArmorUpgrade(id), element);
      case 'loottype':
        parseLootType(lootTypes[id] ?? LootType(id), element);
      case 'flagtype':
        parseFlagType(flagTypes[id] ?? FlagType(id), element);
      case 'creaturetype':
        parseCreatureType(creatureTypes[id] ?? CreatureType(id), element);
      case 'weapontype':
        parseWeaponType(weaponTypes[id] ?? WeaponType(id), element);
      case 'vehicletype':
        parseVehicleType(vehicleTypes[id] ?? VehicleType(id), element);
      case 'ammotype':
        parseAmmoType(ammoTypes[id] ?? AmmoType(id), element);
      default:
        throw StateError('Missing loader for $typeName');
    }
  }
  installMapOverrides(catalog.maps);
}
