import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

Map<String, EncounterBackground> encounterBackgrounds = const {};

/// Keep the encounter's label, uniform and status while borrowing a recruitable
/// profession. Only resolve one level, even when two profiles name each other.
class EncounterBackground {
  EncounterBackground._(this._picks, this._alternatives);
  final List<({List<String> types, int? chance})> _picks;
  final List<Alignment> _alternatives;

  static Map<String, EncounterBackground> read(
    Map<String, XmlElement> rows,
    Set<String> creatures,
  ) {
    final result = <String, EncounterBackground>{};
    final alignments = Alignment.values.asNameMap();
    for (final entry in rows.entries) {
      final id = entry.key;
      final row = entry.value;
      if (!creatures.contains(id)) {
        throw FormatException('Unknown encounter type "$id" in backgrounds.');
      }
      checkAttributes(row, const {'idname', 'replaceConservative'});
      checkContainer(row);
      final alternatives = <Alignment>[];
      if (row.getAttribute('replaceConservative') != null) {
        final choices = xmlLabel(row, 'replaceConservative', 64);
        for (final name in choices.split(RegExp(r'\s+'))) {
          final value = alignments[name];
          if (value == null ||
              value == Alignment.conservative ||
              alternatives.contains(value)) {
            throw FormatException(
              'Invalid replacement alignment "$name" on $id.',
            );
          }
          alternatives.add(value);
        }
      }
      final picks = <({List<String> types, int? chance})>[];
      for (final child in row.childElements) {
        if (child.localName != 'pick' || child.childElements.isNotEmpty) {
          throw const FormatException(
            'Expected an empty <pick> in a background.',
          );
        }
        checkAttributes(child, const {'type', 'oneIn'});
        checkContainer(child);
        if (picks.isNotEmpty && (picks.last.chance ?? 1) == 1) {
          throw FormatException(
            'Unreachable pick after a guaranteed pick on $id.',
          );
        }
        final types = xmlLabel(child, 'type', 4096).split(RegExp(r'\s+'));
        for (final type in types) {
          if (!creatures.contains(type)) {
            throw FormatException(
              'Unknown creature "$type" in background $id.',
            );
          }
        }
        final chance = child.getAttribute('oneIn') == null
            ? null
            : xmlInt(child, 'oneIn', 1, 1000000);
        picks.add((types: types, chance: chance));
      }
      result[id] = EncounterBackground._(picks, alternatives);
    }
    return result;
  }

  CreatureType choose(CreatureType original) {
    for (final pick in _picks) {
      if (pick.chance != null && !oneIn(pick.chance!)) continue;
      final types = pick.types;
      return creatureTypes[types.length == 1 ? types.first : types.random]!;
    }
    return original;
  }

  Alignment adjust(Alignment current) {
    if (current != Alignment.conservative || _alternatives.isEmpty) {
      return current;
    }
    return _alternatives.length == 1
        ? _alternatives.first
        : _alternatives.random;
  }
}
