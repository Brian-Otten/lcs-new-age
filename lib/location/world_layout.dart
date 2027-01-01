import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site_profile.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:xml/xml.dart';

Map<String, CityPlan> worldCities = const {};

typedef CityPlan = ({
  String id,
  String name,
  String description,
  String hospital,
  String hospitalShort,
  List<DistrictPlan> districts,
});

typedef DistrictPlan = ({
  String id,
  String name,
  String short,
  bool outOfTown,
  List<SiteType> sites,
});

/// Resolve inheritance against the entire proposed catalog. Do this before
/// creating a City or Site so a bad mod cannot allocate IDs or consume RNG.
Map<String, CityPlan> readWorld(
  Map<String, XmlElement> rows,
  Map<SiteType, SiteProfile> profiles,
) {
  final cache = <String, CityPlan>{};
  final stack = <String>{};
  final types = SiteType.values.asNameMap();
  final districtId = RegExp(r'^[A-Za-z0-9_.-]{1,48}$');
  CityPlan resolve(String code) {
    final previous = cache[code];
    if (previous != null) return previous;
    if (stack.length >= 24 || !stack.add(code)) {
      throw FormatException('Circular or excessive city inheritance at $code.');
    }
    final row = rows[code];
    if (row == null) throw FormatException('Unknown base city $code.');
    if (code.length > 6) {
      throw FormatException('City code $code is longer than 6 characters.');
    }
    checkAttributes(row, const {
      'idname',
      'base',
      'enabled',
      'name',
      'description',
      'hospital',
      'hospitalShort',
    });
    checkContainer(row);
    final parent = row.getAttribute('base');
    final base = parent == null ? null : resolve(parent);
    final districts = {
      for (final d in base?.districts ?? <DistrictPlan>[]) d.id: d,
    };
    final changed = <String>{};
    for (final d in row.childElements) {
      if (d.localName != 'district' || d.childElements.isNotEmpty) {
        throw FormatException('Expected a district in $code.');
      }
      checkContainer(d);
      checkAttributes(d, const {
        'id',
        'short',
        'name',
        'sites',
        'outOfTown',
        'enabled',
      });
      final key = d.getAttribute('id') ?? '';
      if (!districtId.hasMatch(key) || !changed.add(key)) {
        throw FormatException('Invalid or duplicate district "$key" in $code.');
      }
      final prior = districts[key];
      if (!xmlBool(d, 'enabled', or: true)) {
        if (prior == null && d.getAttribute('sites') == null) {
          throw FormatException('Unknown district $key in $code.');
        }
        districts.remove(key);
        continue;
      }
      final raw = d.getAttribute('sites');
      final sites = raw == null
          ? prior?.sites
          : raw.trim().split(RegExp(r'\s+')).map((id) {
              final type = types[id];
              if (type == null || type.index >= SiteType.downtown.index) {
                throw FormatException('Unknown site "$id" in $code/$key.');
              }
              return type;
            }).toList();
      if (sites == null || sites.isEmpty || sites.length > 48) {
        throw FormatException('Expected 1 to 48 sites in $code/$key.');
      }
      districts[key] = (
        id: key,
        name: xmlLabel(d, 'name', 36, or: prior?.name),
        short: xmlLabel(d, 'short', 22, or: prior?.short),
        outOfTown: xmlBool(d, 'outOfTown', or: prior?.outOfTown ?? false),
        sites: List<SiteType>.unmodifiable(sites),
      );
    }
    if (districts.isEmpty || districts.length > 24) {
      throw FormatException('Expected 1 to 24 districts in $code.');
    }
    stack.remove(code);
    return cache[code] = (
      id: code,
      name: xmlLabel(row, 'name', 25, or: base?.name),
      description: xmlLabel(row, 'description', 50, or: base?.description),
      hospital: xmlLabel(
        row,
        'hospital',
        36,
        or: base?.hospital ?? 'University Hospital',
      ),
      hospitalShort: xmlLabel(
        row,
        'hospitalShort',
        15,
        or: base?.hospitalShort ?? 'Hospital',
      ),
      districts: List<DistrictPlan>.unmodifiable(districts.values),
    );
  }

  final result = <String, CityPlan>{};
  final world = <SiteType>{};
  int count = 0;
  for (final entry in rows.entries) {
    final city = resolve(entry.key);
    if (!xmlBool(entry.value, 'enabled', or: true)) continue;
    final local = city.districts.expand((d) => d.sites);
    final available = local.toSet();
    for (final type in const [
      SiteType.homelessEncampment,
      SiteType.policeStation,
      SiteType.courthouse,
      SiteType.prison,
      SiteType.universityHospital,
    ]) {
      if (!available.contains(type)) {
        throw FormatException('${city.id} requires a ${type.xmlId}.');
      }
    }
    if (!available.any((t) => profiles[t]!.startingBase)) {
      throw FormatException('${city.id} needs a starting base.');
    }
    world.addAll(available);
    count += local.length;
    result[city.id] = city;
  }
  if (result.isEmpty || result.length > 24 || count > 1000) {
    throw const FormatException(
      'Expected 1 to 24 cities with at most 1000 sites total.',
    );
  }
  for (final type in const [SiteType.ceoHouse, SiteType.whiteHouse]) {
    if (!world.contains(type)) {
      throw FormatException('The world needs a ${type.xmlId}.');
    }
  }
  if (!world.any((type) => profiles[type]!.ccsBase)) {
    throw const FormatException('The world needs at least one CCS base.');
  }
  return Map.unmodifiable(result);
}
