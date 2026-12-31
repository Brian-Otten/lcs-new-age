import 'dart:convert';

import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_rules.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The starting overrides are applied once, then the world itself and its
/// ongoing GameRules are persisted in the normal campaign save.
class CampaignPreset {
  CampaignPreset();

  factory CampaignPreset.decode(String source) {
    final data = jsonDecode(source);
    if (data is! Map<String, dynamic> ||
        data['format'] != 1 ||
        data['rules'] is! Map<String, dynamic>) {
      throw const FormatException('Expected a version 1 gameplay preset.');
    }
    const fields = {
      'format',
      'rules',
      'laws',
      'opinion',
      'skills',
      'supplies',
      'answers',
    };
    for (final key in data.keys) {
      if (!fields.contains(key)) throw FormatException('Unknown field $key.');
    }

    final preset = CampaignPreset();
    void read<T>(
      String field,
      Map<String, T> keys,
      void Function(T, Object?) apply,
    ) {
      if (!data.containsKey(field)) return;
      final entries = data[field];
      if (entries is! Map<String, dynamic>) {
        throw FormatException('Expected an object for $field.');
      }
      for (final entry in entries.entries) {
        final key = keys[entry.key];
        if (key == null) {
          throw FormatException('Unknown $field key ${entry.key}.');
        }
        apply(key, entry.value);
      }
    }

    int number(String key, Object? value, int min, int max) {
      if (value is int && value >= min && value <= max) return value;
      throw FormatException('$key must be a whole number from $min to $max.');
    }

    read('rules', Rule.values.asNameMap(), (rule, value) {
      preset.rules[rule] = number(rule.name, value, rule.min, rule.max);
    });
    read('laws', Law.values.asNameMap(), (law, value) {
      final level = DeepAlignment.values.asNameMap()[value];
      if (level == null) {
        throw FormatException('Unknown law level for ${law.name}.');
      }
      preset.laws[law] = level;
    });
    read('opinion', View.issues.asNameMap(), (issue, value) {
      preset.opinion[issue] = number(issue.name, value, 0, 100);
    });
    read('skills', Skill.values.asNameMap(), (skill, value) {
      preset.skills[skill] = number(skill.name, value, 0, maxSkill);
    });
    read('supplies', {for (final item in supplyTypes) item.idName: item}, (
      item,
      value,
    ) {
      preset.supplies[item.idName] = number(item.idName, value, 1, maxStack);
    });
    read('answers', originQuestions, (question, id) {
      if (id is! String || !question.answers.any((a) => a.id == id)) {
        throw FormatException('Unknown answer for ${question.id}.');
      }
      preset.answers[question.id] = id;
    });
    return preset;
  }

  static const maxSkill = 20;
  static const maxStack = 99;
  static const _preferenceKey = 'newGamePreset';
  static Iterable<ItemType> get supplyTypes => itemTypes.values.where(
    (item) => !item.isMoney && !item.idName.endsWith('_NONE'),
  );

  final rules = GameRules();
  final laws = <Law, DeepAlignment>{};
  final opinion = <View, int>{};
  final skills = <Skill, int>{};
  final supplies = <String, int>{};
  final answers = <String, String>{};

  String encode() => const JsonEncoder.withIndent('  ').convert({
    'format': 1,
    'rules': rules.toJson(),
    'laws': {for (final e in laws.entries) e.key.name: e.value.name},
    'opinion': {for (final e in opinion.entries) e.key.name: e.value},
    'skills': {for (final e in skills.entries) e.key.name: e.value},
    'supplies': supplies,
    if (answers.isNotEmpty) 'answers': answers,
  });

  static Future<CampaignPreset> loadDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    final source = prefs.get(_preferenceKey);
    return source is String ? CampaignPreset.decode(source) : CampaignPreset();
  }

  Future<bool> saveDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_preferenceKey, encode());
  }
}
