import 'package:lcs_new_age/modding/mod_library.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';

/// Record load order and just the IDs that don't exist in an unmodified build.
/// Never embed or automatically install XML from an imported save.
List<Map<String, Object>> modManifest(Iterable<XmlMod> packs) => [
  for (final pack in packs)
    {
      'id': pack.id,
      'revision': pack.checksum,
      'adds': [
        for (final key in pack.records.keys)
          if (!bundledXml.records.containsKey(key) &&
              _persistentTypes.contains(key.table))
            '${key.table}/${key.id}',
      ],
    },
];

const _persistentTypes = {
  'clothes',
  'armorupgrades',
  'ammos',
  'loot',
  'flags',
  'weapons',
  'vehicles',
  'creatures',
};

/// A changed balance is playable with confirmation. A missing definition in
/// inventory is different: old readers substitute a fallback item, which can
/// permanently overwrite the original on autosave. Check before decoding.
class ModCompatibility {
  const ModCompatibility({this.blocked, this.changed = false});

  factory ModCompatibility.check(
    Map<String, dynamic> save, {
    Iterable<XmlMod>? mods,
  }) {
    final active = mods ?? xmlMods.active;
    final recorded = save['xmlMods'] ?? const [];
    const invalid = ModCompatibility(
      blocked: 'Invalid XML mod information. Export the save for recovery.',
    );
    if (recorded is! List) return invalid;
    final now = active.toList();
    bool changed = recorded.length != now.length;
    final missing = <String, String>{};
    final provided = <XmlKey>{for (final m in now) ...m.records.keys};
    for (int i = 0; i < recorded.length; i++) {
      final item = recorded[i];
      if (item is! Map ||
          item['id'] is! String ||
          item['revision'] is! String ||
          item['adds'] is! List) {
        return invalid;
      }
      if (i < now.length &&
          item['id'] == now[i].id &&
          item['revision'] == now[i].checksum) {
        continue;
      }
      changed = true;
      for (final key in item['adds'] as List) {
        if (key is! String) return invalid;
        final parts = key.split('/');
        if (parts.length != 2 || !_persistentTypes.contains(parts.first)) {
          return invalid;
        }
        final ref = (table: parts.first, id: parts.last);
        if (!provided.contains(ref) && !bundledXml.records.containsKey(ref)) {
          missing[ref.id] = item['id'] as String;
        }
      }
    }
    if (missing.isNotEmpty) {
      String? find(Object? value) {
        if (value is String && missing.containsKey(value)) return value;
        if (value is Map) return find(value.values);
        if (value is Iterable) {
          for (final v in value) {
            final match = find(v);
            if (match != null) return match;
          }
        }
        return null;
      }

      for (final field in save.entries) {
        if (field.key == 'xmlMods') continue;
        final match = find(field.value);
        if (match != null) {
          return ModCompatibility(
            blocked: 'Enable ${missing[match]} in XML Mods for $match.',
          );
        }
      }
    }
    return ModCompatibility(changed: changed);
  }

  final String? blocked;
  final bool changed;
}
