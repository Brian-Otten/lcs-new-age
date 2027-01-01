import 'package:lcs_new_age/gamestate/game_rules.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:xml/xml.dart';

/// XML and the JSON preset importer share validation. In particular custom
/// supplies, vehicles, origin answers and bases resolve in the same import.
Map<String, CampaignScenario> readScenarios(
  Map<String, XmlElement> gameplay,
  Map<String, XmlElement> scenarios,
  PresetDefinitions definitions,
) {
  final defaults = <String, int>{};
  final rules = Rule.values.asNameMap();
  for (final entry in gameplay.entries) {
    final row = entry.value;
    checkAttributes(row, const {'idname', 'value'});
    checkContainer(row);
    if (retiredJuiceRules.contains(entry.key)) continue;
    final rule = rules[entry.key];
    if (rule == null || row.childElements.isNotEmpty) {
      throw FormatException('Unknown or malformed gameplay rule ${entry.key}.');
    }
    defaults[rule.name] = xmlInt(row, 'value', rule.min, rule.max);
  }
  if (!scenarios.containsKey('default') || scenarios.length > 128) {
    throw const FormatException(
      'Provide up to 128 scenarios including default.',
    );
  }
  final result = <String, CampaignScenario>{};
  for (final entry in scenarios.entries) {
    try {
      final row = entry.value;
      checkContainer(row);
      const fields = ['city', 'base', 'vehicle', 'maps'];
      checkAttributes(row, const {
        'idname',
        'name',
        'description',
        'upgrades',
        ...fields,
      });
      final name = xmlLabel(row, 'name', 42, or: entry.key);
      final description = row.getAttribute('description') == null
          ? ''
          : xmlLabel(row, 'description', 72);
      final data = <String, dynamic>{
        'format': 1,
        'rules': <String, dynamic>{...defaults},
        for (final field in fields)
          if (row.getAttribute(field) case final value?) field: value,
        if (row.getAttribute('upgrades') case final upgrades?)
          'upgrades': upgrades.trim().isEmpty
              ? <String>[]
              : upgrades.trim().split(RegExp(r'\s+')),
      };
      final keys = <String>{};
      for (final child in row.childElements) {
        final tag = child.localName;
        final field = switch (tag) {
          'rule' => 'rules',
          'law' => 'laws',
          'opinion' => 'opinion',
          'skill' => 'skills',
          'supply' => 'supplies',
          'answer' => 'answers',
          _ => throw FormatException('Unknown scenario entry <$tag>.'),
        };
        checkAttributes(child, const {'idname', 'value'});
        checkContainer(child);
        final id = xmlLabel(child, 'idname', 96);
        if (!keys.add('$field.$id') || child.childElements.isNotEmpty) {
          throw FormatException('Invalid or duplicate $field.$id.');
        }
        final values =
            data.putIfAbsent(field, () => <String, dynamic>{})
                as Map<String, dynamic>;
        values[id] = tag == 'law' || tag == 'answer'
            ? xmlLabel(child, 'value', 96)
            : xmlInt(child, 'value', -99999999, 99999999);
      }
      final preset = CampaignPreset.fromData(data, definitions: definitions);
      result[entry.key] = CampaignScenario(name, description, preset.encode());
    } on FormatException catch (error) {
      throw FormatException('Scenario ${entry.key}: ${error.message}');
    }
  }
  return Map.unmodifiable(result);
}
