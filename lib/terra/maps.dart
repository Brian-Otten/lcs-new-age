import 'package:flutter/services.dart';
import 'package:lcs_new_age/content/map_document.dart';

/// The simulation reads the supplied CSV files directly. The standalone
/// editor uses this same set, including the blank Plaza and Reservation layers.
Future<Map<String, MapDocument>> loadTerraMaps(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final pattern = RegExp(
    r'^terra/art/mapCSV_([a-zA-Z_]+)[0-9]*_(Tiles|Specials)\.csv$',
  );
  final grouped = <String, List<(String, List<int>)>>{};
  for (final path in manifest.listAssets()..sort()) {
    final match = pattern.firstMatch(path);
    if (match == null) continue;
    final bytes = await bundle.load(path);
    (grouped[match[1]!] ??= []).add((
      path.split('/').last,
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    ));
  }
  return Map.unmodifiable({
    for (final entry in grouped.entries)
      entry.key: MapDocument.fromFiles(entry.value, terraVitae: true),
  });
}
