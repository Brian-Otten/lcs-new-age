import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:lcs_new_age/content/map_format.dart';

/// One site as exported by the map editor. The entire document is checked
/// before any tile on the live grid is changed.
class MapDocument {
  MapDocument._(this.name, this.tiles, this.specials, this.terraVitae);

  factory MapDocument.fromZip(List<int> bytes, {bool terraVitae = false}) {
    if (bytes.length > _maxZipBytes) {
      throw const FormatException(
        'Map ZIP exceeds the size of a complete site.',
      );
    }
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (archive.length > 2 * MAPZ) {
        throw const FormatException('Too many files for one site.');
      }
      final files = <(String, List<int>)>[];
      for (final entry in archive) {
        if (!entry.isFile ||
            entry.size > _maxCsvBytes ||
            !_filename.hasMatch(entry.name)) {
          throw FormatException('Unexpected map entry: ${entry.name}');
        }
        final data = entry.content as List<int>;
        if (data.length != entry.size || getCrc32(data) != entry.crc32) {
          throw FormatException('Damaged map data: ${entry.name}');
        }
        files.add((entry.name, data));
      }
      return MapDocument.fromFiles(files, terraVitae: terraVitae);
    } on FormatException {
      rethrow;
    } catch (error) {
      throw FormatException('Cannot open map ZIP: $error');
    }
  }

  /// A file picker accepts either one ZIP or the extracted CSV files.
  factory MapDocument.fromFiles(Iterable<(String, List<int>)> files,
      {bool terraVitae = false}) {
    String? base;
    final tiles = <int, String>{};
    final specials = <int, String>{};
    for (final (name, bytes) in files) {
      final match = _filename.firstMatch(name);
      if (match == null || bytes.length > _maxCsvBytes) {
        throw FormatException('Expected an editor CSV file, got $name');
      }
      base ??= match[1]!;
      if (base != match[1]) {
        throw FormatException(
          'Choose just one site. $name does not match $base.',
        );
      }
      final suffix = match[2]!;
      final floor = suffix.isEmpty ? 1 : int.tryParse(suffix);
      if (floor == null ||
          floor < 1 ||
          floor > MAPZ ||
          (suffix.isNotEmpty && (floor == 1 || floor.toString() != suffix))) {
        throw FormatException('Invalid floor number in $name');
      }
      final isTile = match[3]!.toLowerCase() == 'tiles';
      final target = isTile ? tiles : specials;
      if (target.containsKey(floor - 1)) {
        throw FormatException('Duplicate map layer: $name');
      }
      final data = utf8.decode(bytes);
      // The supplied Plaza and Reservation have intentional empty layers.
      if (!(terraVitae && !isTile && data.isEmpty)) {
        _validateGrid(name, data, isTile, terraVitae);
      }
      target[floor - 1] = data;
    }
    if (base == null || tiles.isEmpty) {
      throw const FormatException(
        'Select a map ZIP or a pair of Tiles and Specials files.',
      );
    }
    for (int z = 0; z < tiles.length; z++) {
      if (!tiles.containsKey(z) || !specials.containsKey(z)) {
        throw FormatException('$base needs both layers for floor ${z + 1}.');
      }
    }
    if (specials.length != tiles.length) {
      throw FormatException('$base contains an unmatched Specials layer.');
    }
    return MapDocument._(
      base,
      Map.unmodifiable(tiles),
      Map.unmodifiable(specials),
      terraVitae,
    );
  }

  final String name;
  final bool terraVitae;
  final Map<int, String> tiles;
  final Map<int, String> specials;

  static final _filename = RegExp(
    r'^mapCSV_([a-z][a-z0-9_-]*?)([0-9]*)_(Tiles|Specials)\.csv$',
    caseSensitive: false,
  );
  static const _maxCsvBytes = MAPX * MAPY * 16;
  static const _maxZipBytes = _maxCsvBytes * MAPZ * 2 + 65536;

  static void _validateGrid(String name, String data, bool isTile, bool terraVitae) {
    final rows = const LineSplitter().convert(data);
    if (rows.length != MAPY) {
      throw FormatException('$name needs $MAPY rows, found ${rows.length}.');
    }
    for (var y = 0; y < MAPY; y++) {
      final cells = rows[y].split(',');
      if (cells.length != MAPX) {
        throw FormatException('$name row ${y + 1} needs $MAPX columns.');
      }
      for (var x = 0; x < MAPX; x++) {
        final value = int.tryParse(cells[x].trim());
        // Stock DAME Church includes two legacy specials that the original
        // New Age reader treats as empty. Keep that behavior on import.
        if (value == null ||
            value < 0 ||
            (isTile ? value > 11 : terraVitae ? value > 55 : value > 42 && value != 46 && value != 51)) {
          throw FormatException(
            '$name has an invalid value at row ${y + 1}, column ${x + 1}.',
          );
        }
      }
    }
  }

  Uint8List toZip() {
    final archive = Archive();
    for (var z = 0; z < tiles.length; z++) {
      final suffix = z == 0 ? '' : (z + 1).toString();
      void add(String kind, String data) {
        final bytes = utf8.encode(data);
        archive.addFile(
          ArchiveFile('mapCSV_$name${suffix}_$kind.csv', bytes.length, bytes),
        );
      }

      add('Tiles', tiles[z]!);
      add('Specials', specials[z]!);
    }
    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) throw StateError('Could not encode the map ZIP.');
    return Uint8List.fromList(encoded);
  }
}
