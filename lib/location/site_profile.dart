import 'package:flutter/services.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:xml/xml.dart';

Map<SiteType, SiteProfile> siteProfiles = const {};

Set<String> mapAssetNames(Set<String> assets) {
  final tiles = RegExp(r'^assets/maps/mapCSV_([a-zA-Z_]+)_Tiles\.csv$');
  return {
    for (final path in assets)
      if (tiles.firstMatch(path) case final match?)
        if (assets.contains('assets/maps/mapCSV_${match[1]}_Specials.csv'))
          match[1]!,
  };
}

/// The standalone editor starts without loading the rest of the game.
/// The in-game editor always uses the currently published mod selection.
Future<void> ensureEditorProfiles() async {
  if (siteProfiles.isNotEmpty) return;
  final rows = <XmlKey, XmlElement>{};
  final xml = await rootBundle.loadString('assets/xml/sites.xml');
  readTable(rows, XmlDocument.parse(xml).rootElement);
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  if (siteProfiles.isEmpty) {
    siteProfiles = readSiteProfiles(
      XmlCatalog(rows).rows('sites'),
      mapAssetNames(assets.listAssets().toSet()),
    );
  }
}

/// Policy for a kind of site. Current owners, timers, damage, names and
/// inventory are still part of the individual location in the campaign.
class SiteProfile {
  const SiteProfile({
    this.security = 0,
    this.protection = 15,
    this.frontProtection = 80,
    this.securityDecayOneIn = 1,
    this.reopenOneIn = 2,
    this.securityDays = 60,
    this.closedDays = 7,
    this.scatterLoot = true,
    this.lootOneIn = 10,
    this.graffiti = 0,
    this.graffitiRestricted = false,
    this.graffitiFloors = 1,
    this.startingBase = false,
    this.ccsBase = false,
    this.ccsCanCapture = false,
    this.claimable = false,
    this.upgradable = false,
    this.crimeResponse = true,
    this.reportsCrime = true,
    this.discreet = false,
    this.front = false,
    this.mapped = false,
    this.map = '',
    this.template,
    this.name,
    this.shortName,
  });

  factory SiteProfile.read(XmlElement row, Set<String> maps) {
    checkContainer(row);
    checkAttributes(row, const {
      'idname',
      'security',
      'protection',
      'frontProtection',
      'securityDecayOneIn',
      'reopenOneIn',
      'securityDays',
      'closedDays',
      'scatterLoot',
      'lootOneIn',
      'graffiti',
      'graffitiRestricted',
      'graffitiFloors',
      'startingBase',
      'ccsBase',
      'ccsCanCapture',
      'claimable',
      'upgradable',
      'crimeResponse',
      'reportsCrime',
      'discreet',
      'front',
      'mapped',
      'map',
      'template',
      'name',
      'shortName',
    });
    if (row.childElements.isNotEmpty) {
      throw const FormatException('Site properties must be attributes.');
    }
    final start = xmlBool(row, 'startingBase', or: false);
    final ccs = xmlBool(row, 'ccsBase', or: false);
    if (start && ccs) {
      throw const FormatException('A site cannot start under both factions.');
    }
    final template = row.getAttribute('template');
    if (template != null &&
        !RegExp(r'^[A-Za-z0-9_]{1,48}$').hasMatch(template)) {
      throw const FormatException('Invalid map template name.');
    }
    final map =
        row.getAttribute('map') ?? (maps.contains(template) ? template! : '');
    if (map.isNotEmpty && !maps.contains(map)) {
      throw FormatException(
        'Unknown map "$map". Available maps: ${maps.join(", ")}.',
      );
    }
    return SiteProfile(
      security: xmlInt(row, 'security', 0, 2, or: 0),
      protection: xmlInt(row, 'protection', 0, 95, or: 15),
      frontProtection: xmlInt(row, 'frontProtection', 0, 95, or: 80),
      securityDecayOneIn: xmlInt(row, 'securityDecayOneIn', 1, 1000, or: 1),
      reopenOneIn: xmlInt(row, 'reopenOneIn', 0, 1000, or: 2),
      securityDays: xmlInt(row, 'securityDays', 0, 3650, or: 60),
      closedDays: xmlInt(row, 'closedDays', 0, 3650, or: 7),
      scatterLoot: xmlBool(row, 'scatterLoot', or: true),
      lootOneIn: xmlInt(row, 'lootOneIn', 1, 1000, or: 10),
      graffiti: xmlInt(row, 'graffiti', 0, 500, or: 0),
      graffitiRestricted: xmlBool(row, 'graffitiRestricted', or: false),
      graffitiFloors: xmlInt(row, 'graffitiFloors', 1, 10, or: 1),
      startingBase: start,
      ccsBase: ccs,
      ccsCanCapture: xmlBool(row, 'ccsCanCapture', or: false),
      claimable: xmlBool(row, 'claimable', or: false),
      upgradable: xmlBool(row, 'upgradable', or: false),
      crimeResponse: xmlBool(row, 'crimeResponse', or: true),
      reportsCrime: xmlBool(row, 'reportsCrime', or: true),
      discreet: xmlBool(row, 'discreet', or: false),
      front: xmlBool(row, 'front', or: false),
      mapped: xmlBool(row, 'mapped', or: false),
      map: map,
      template: template,
      name: row.getAttribute('name') == null ? null : xmlLabel(row, 'name', 36),
      shortName: row.getAttribute('shortName') == null
          ? null
          : xmlLabel(row, 'shortName', 15),
    );
  }

  final int security, protection, frontProtection;
  final int lootOneIn, graffiti, graffitiFloors;
  final bool scatterLoot, graffitiRestricted;
  final int securityDecayOneIn, reopenOneIn, securityDays, closedDays;
  final bool startingBase, ccsBase, ccsCanCapture, claimable, upgradable;
  final bool crimeResponse, reportsCrime, discreet, front, mapped;
  final String map;
  final String? name, shortName, template;
}

Map<SiteType, SiteProfile> readSiteProfiles(
  Map<String, XmlElement> rows,
  Set<String> maps,
) {
  final types = SiteType.values.asNameMap();
  final result = <SiteType, SiteProfile>{};
  for (final entry in rows.entries) {
    final type = types[entry.key];
    if (type == null) throw FormatException('Unknown site ${entry.key}.');
    result[type] = SiteProfile.read(entry.value, maps);
  }
  return Map.unmodifiable(result);
}
