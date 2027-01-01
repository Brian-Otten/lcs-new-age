import 'dart:convert';
import 'dart:ui' show Color;

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_rules.dart';
import 'package:lcs_new_age/gamestate/gameplay_ini.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/world_layout.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/gameplay_ini_source.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/interface_options.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

String _fit(String text, int width) =>
    text.length <= width ? text : '${text.substring(0, width - 3)}...';

Future<CampaignPreset?> campaignOptions({bool editDefaults = false}) async {
  final List<(String, String, Color)> gameWorldChoices = [
    (
      "The Times They Are a-Changin'",
      "The country is beginning to slide into far-right authoritarianism.",
      yellow,
    ),
    (
      "The End of the World as We Know It",
      "Liberalism is already forgotten.  Is it too late to fight back?",
      red,
    ),
  ];
  final List<(String, String, Color)> ccsChoices = [
    ("Clear Blue Skies", "The CCS will never appear.", lightGreen),
    (
      "Bad Blood",
      "A rival CCS will form eventually and grow stronger over time.",
      yellow,
    ),
    (
      "We Didn't Start The Fire",
      "The CCS starts active and extremely strong.",
      red,
    ),
  ];
  final List<(String, String, Color)> initiativeChoices = [
    (
      "Power to the People",
      "Team initiative: Your squad attacks first in each round.",
      yellow,
    ),
    (
      "Welcome to the Jungle",
      "Zipper initiative: Teams take turns attacking one at a time.",
      red,
    ),
  ];

  final choices = [gameWorldChoices, ccsChoices, initiativeChoices];
  final quick = RuleGroup.quick.rules;
  const groups = CampaignSection.values;
  CampaignPreset preset;
  String? status;
  try {
    preset = await CampaignPreset.loadDefaults();
  } on FormatException {
    preset = CampaignPreset();
    status = 'Saved defaults are invalid. Using standard rules.';
  }

  // Keep the draft independent of the file. Saving title defaults must not
  // turn a temporary INI override into a permanent personal preference.
  Map<Rule, int> overrides = const {};
  String? warning;
  try {
    final source = await readGameplayIni();
    if (source != null) {
      overrides = parseGameplayIni(
        source,
        onLegacyJuice: () {
          warning =
              'Old Juice entries ignored in gameplay.ini. Use 5 for Juice settings.';
        },
      );
    }
  } on FormatException catch (error) {
    warning = 'Ignored gameplay.ini - ${error.message}';
  } catch (_) {
    warning = 'Could not read gameplay.ini. Using the selected preset.';
  }
  GameRules previewRules() => preset.rules.copy()..applyOverrides(overrides);

  while (true) {
    erase();
    setColor(lightGreen);
    mvaddstrCenter(
      0,
      editDefaults ? 'GAMEPLAY DEFAULTS' : 'NEW GAME   /   GAMEPLAY OPTIONS',
    );
    for (int i = 0; i < quick.length; i++) {
      final rule = quick[i];
      final key = String.fromCharCode(Key.a + i).toUpperCase();
      final (title, description, color) = choices[i][preset.rules[rule]];
      final y = 2 + i * 2;
      addOptionText(y, 3, key, '$key - ${rule.label}');
      mvaddstrc(y, 36, color, title);
      mvaddstrc(y + 1, 7, midGray, description);
      registerMouseRegion(y, 3, 74, 2, key);
    }

    mvaddstrc(9, 3, white, 'Campaign rules');
    final changes = menuRules.keys
        .where((r) => preset.rules[r] != r.standard)
        .length;
    addOptionText(9, 26, 'T', 'T - Find a rule');
    addOptionText(9, 49, 'V', 'V - Changed rules ($changes)');
    void category(int y, int x, String key, String title, int count) {
      addOptionText(y, x, key, '$key - $title');
      if (count > 0) addstrc(lightGreen, ' ($count)');
      registerMouseRegion(y, x, 35, 1, key);
    }

    for (int i = 0; i < groups.length; i++) {
      final group = groups[i];
      final count = group.rules
          .where((r) => preset.rules[r] != r.standard)
          .length;
      // Preserve the original four shortcuts and their mouse positions.
      final (y, x) = switch (group) {
        CampaignSection.start => (10, 3),
        CampaignSection.founder => (11, 3),
        CampaignSection.growth => (10, 42),
        CampaignSection.difficulty => (11, 42),
        CampaignSection.juice => (12, 3),
      };
      category(y, x, '${i + 1}', group.label, count);
    }
    mvaddstrc(13, 3, white, 'Campaign setup');
    addOptionText(13, 26, 'I', 'I - Import preset');
    addOptionText(13, 49, 'E', 'E - Export preset');
    category(14, 3, 'D', 'Campaign scenarios', 0);
    category(14, 42, 'R', 'Reset choices', 0);
    category(16, 3, 'L', 'Starting laws', preset.laws.length);
    category(16, 42, 'P', 'Public opinion', preset.opinion.length);
    category(17, 3, 'S', 'Founder skills', preset.skills.length);
    category(17, 42, 'G', 'Starting gear', preset.supplies.length);
    category(18, 3, 'Q', 'Childhood answers', preset.answers.length);
    category(18, 42, 'W', 'Home and transport', preset.locationChanges);
    mvaddstrc(
      20,
      3,
      warning != null
          ? yellow
          : overrides.isEmpty
          ? midGray
          : lightGreen,
      _fit(
        warning ??
            (overrides.isEmpty
                ? 'Advanced settings are in gameplay.ini. Reopen this menu after editing.'
                : 'gameplay.ini overrides ${overrides.length} advanced ${overrides.length == 1 ? "rule" : "rules"} in every preset.'),
        75,
      ),
    );
    mvaddstrc(
      21,
      3,
      status == null ? midGray : yellow,
      _fit(
        status ??
            (editDefaults
                ? 'Applies to future games only. Existing campaigns keep their own rules.'
                : 'These choices apply to this campaign. Set defaults in Options at the title.'),
        75,
      ),
    );
    addOptionText(
      23,
      3,
      'Enter',
      editDefaults ? 'Enter - Save defaults' : 'Enter - Continue',
    );
    addOptionText(23, 49, 'Esc', 'Esc - Cancel');

    final key = await getKey();
    status = null;
    if (key >= Key.a && key < Key.a + quick.length) {
      final rule = quick[key - Key.a];
      preset.rules[rule] = (preset.rules[rule] + 1) % (rule.max + 1);
    } else if (key >= Key.num1 && key < Key.num1 + groups.length) {
      await _editRules(preset, groups[key - Key.num1]);
    } else {
      switch (key) {
        case Key.t:
        case Key.v:
          await _findRules(
            preset,
            (r) => r.group == RuleGroup.quick
                ? choices[quick.indexOf(r)][preset.rules[r]].$1
                : _displayRule(r, preset.rules[r]),
            changedOnly: key == Key.v,
          );
        case Key.d:
          final selected = await _selectScenario(preset);
          if (selected != null) {
            preset = selected;
            status =
                'Scenario loaded. You can still edit your starting choices.';
          }
        case Key.l:
          await _list<Law>(
            'Starting laws',
            Law.values,
            (law) => law.label,
            (law) => preset.laws[law]?.label ?? 'Climate',
            preset.laws.containsKey,
            (law) async {
              final current = preset.laws[law];
              if (current == DeepAlignment.values.last) {
                preset.laws.remove(law);
              } else {
                preset.laws[law] =
                    DeepAlignment.values[(current?.index ?? -1) + 1];
              }
            },
            hint:
                'Select to cycle. Climate follows your starting political climate.',
          );
        case Key.p:
          await _overrides(
            'Public opinion',
            View.issues,
            preset.opinion,
            (v) => v.label,
            (v) => v.name,
            'Set initial public support for this issue as a percentage. Reset to follow the starting climate.',
            100,
            followClimate: true,
          );
        case Key.s:
          await _overrides(
            'Founder skills',
            Skill.values,
            preset.skills,
            (s) => s.displayName,
            (s) => s.name,
            'Initial skill level before answering the childhood questions.',
            CampaignPreset.maxSkill,
          );
        case Key.g:
          final items = CampaignPreset.supplyTypes.toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );
          final names = {for (final item in items) item.idName: item.name};
          await _overrides(
            'Starting gear',
            names.keys.toList(),
            preset.supplies,
            (id) => names[id]!,
            (id) => id,
            'Quantity placed at the first safehouse. Choose ammunition separately. Zero removes the item from the preset.',
            CampaignPreset.maxStack,
          );
        case Key.q:
          final rules = previewRules();
          await _list<OriginQuestion>(
            'Childhood answers',
            originQuestions.values.toList(),
            (q) => q.prompt,
            (q) {
              final id = preset.answers[q.id];
              if (id == null) return 'Ask at creation';
              final answer = q.answers.firstWhere((a) => a.id == id);
              return _fit(renderOriginText(answer.text, rules: rules), 22);
            },
            (q) => preset.answers.containsKey(q.id),
            (q) => _chooseOrigin(q, preset, rules),
            hint:
                'Preselected answers skip their question during character creation.',
          );
        case Key.w:
          await _home(preset);
        case Key.i:
          try {
            final file = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['json'],
              withData: true,
              dialogTitle: 'Import gameplay preset',
            );
            if (file == null) continue;
            final bytes = file.files.single.bytes;
            if (bytes == null) {
              throw const FormatException('Cannot read this file.');
            }
            final imported = CampaignPreset.decode(utf8.decode(bytes));
            if (await _confirm(
              'Replace these choices with the imported preset?',
            )) {
              preset = imported;
              status =
                  'Preset loaded. You can still edit your starting choices.';
            }
          } on FormatException catch (error) {
            status = 'Import failed. ${error.message}';
          } catch (_) {
            status = 'Could not open the preset. Your choices are unchanged.';
          }
        case Key.e:
          try {
            await FileSaver.instance.saveFile(
              name: 'new-age-rules.json',
              bytes: utf8.encode(preset.encode(effectiveRules: previewRules())),
            );
            status = 'Exported gameplay preset.';
          } catch (_) {
            status = 'Could not export the preset.';
          }
        case Key.r:
          if (await _confirm(
            overrides.isEmpty
                ? 'Reset every choice to the standard game?'
                : 'Reset choices and keep gameplay.ini overrides?',
          )) {
            preset = CampaignPreset();
          }
        case Key.escape:
          return null;
        case Key.enter:
          if (!editDefaults) {
            preset.rules.applyOverrides(overrides);
            return preset;
          }
          try {
            if (await preset.saveDefaults()) return preset;
          } catch (_) {
            // Keep the draft available for retry or export.
          }
          status = 'Could not save defaults. Retry or export your preset.';
      }
    }
  }
}

bool _isToggle(Rule rule) =>
    rule.group != RuleGroup.quick && rule.min == 0 && rule.max == 1;

String _displayRule(Rule rule, int value) {
  if (rule == Rule.juiceRewardCap && value == -1) return 'Per activity';
  if (rule == Rule.capitalAllowed) return value == 1 ? 'Allowed' : 'Disabled';
  if (_isToggle(rule)) return value == 1 ? 'On' : 'Off';
  return rule.display(value);
}

Future<void> _editRules(CampaignPreset preset, CampaignSection group) =>
    _list<Rule>(
      group.label,
      group.rules,
      (r) => r.label,
      (r) => _displayRule(r, preset.rules[r]),
      (r) => preset.rules[r] != r.standard,
      (r) => _editRule(preset, r),
    );

Future<void> _editRule(CampaignPreset preset, Rule r) async {
  if (r == Rule.attributeSkillXp || r == Rule.raidSkillUps) {
    final result = await _growthToggle(r, preset.rules[r]);
    if (result != null) preset.rules[r] = result;
    return;
  }
  if (_isToggle(r)) {
    preset.rules[r] = 1 - preset.rules[r];
    return;
  }
  final result = await _number(
    r.label,
    r.help,
    r.name,
    preset.rules[r],
    r.min,
    r.max,
    r.standard,
    (value) => _displayRule(r, value),
  );
  if (result != null) preset.rules[r] = result;
}

Future<int?> _growthToggle(Rule rule, int value) async {
  final (description, detail) = rule == Rule.attributeSkillXp
      ? (
          'XP gain is affected by attributes.',
          'A score of 3 gives half XP, 6 gives normal XP and 12 doubles it.',
        )
      : (
          'New levels count on the next roll, even in the same raid.',
          'There is no per-raid limit. The attribute cap still applies.',
        );
  while (true) {
    erase();
    mvaddstrc(2, 5, lightGreen, rule.label);
    mvaddstrc(3, 5, midGray, rule.name);
    mvaddstrc(5, 5, lightGray, description);
    mvaddstrc(6, 5, lightGray, detail);
    addOptionText(10, 5, 'Space', 'Space - Toggle');
    mvaddstrc(
      10,
      22,
      value == 1 ? lightGreen : white,
      '[ ${_displayRule(rule, value)} ]',
    );
    registerMouseRegion(10, 5, 24, 1, ' ');
    mvaddstrc(
      10,
      33,
      midGray,
      'Standard   ${_displayRule(rule, rule.standard)}',
    );
    addOptionText(10, 55, 'R', 'R - Reset value');
    addOptionText(21, 5, 'Enter', 'Enter - Apply');
    addOptionText(21, 49, 'Esc', 'Esc - Cancel');
    switch (await getKey()) {
      case Key.space:
        value = 1 - value;
      case Key.r:
        value = rule.standard;
      case Key.enter:
        return value;
      case Key.escape:
        return null;
    }
  }
}

/// Search only the in-game controls. Mouse targets use distinct
/// codes so clicking a result while typing never inserts its shortcut letter.
Future<void> _findRules(
  CampaignPreset preset,
  String Function(Rule) display, {
  required bool changedOnly,
}) async {
  const size = 15;
  const click = 0xe100;
  int page = 0;
  bool typing = !changedOnly;
  String query = '';
  final search = {
    for (final r in menuRules.keys)
      r: '${r.name} ${r.label} ${menuRules[r]} ${r.help}'.toLowerCase(),
  };
  while (true) {
    final words = query.split(' ').where((s) => s.isNotEmpty).toList();
    bool changed(Rule r) => preset.rules[r] != r.standard;
    // Prefer exact IDs and labels over incidental matches in help text.
    final exact = <Rule>[];
    final named = <Rule>[];
    final related = <Rule>[];
    for (final r in menuRules.keys) {
      if (changedOnly && !changed(r)) continue;
      if (!words.every(search[r]!.contains)) continue;
      if (r.name.toLowerCase() == query.trim() ||
          r.label.toLowerCase() == query.trim()) {
        exact.add(r);
      } else if (words.every('${r.name} ${r.label}'.toLowerCase().contains)) {
        named.add(r);
      } else {
        related.add(r);
      }
    }
    final results = [...exact, ...named, ...related];
    final pages = (results.length + size - 1) ~/ size;
    if (page >= pages) page = pages > 0 ? pages - 1 : 0;
    final visible = results.skip(page * size).take(size).toList();
    erase();
    mvaddstrc(
      0,
      3,
      lightGreen,
      changedOnly ? 'CHANGED MENU RULES' : 'FIND A MENU RULE',
    );
    mvaddstrc(0, 58, midGray, '${results.length} of ${menuRules.length} rules');
    mvaddstrc(2, 3, lightGray, 'Search   ');
    addstrc(typing ? yellow : white, typing ? '${query}_' : query);
    if (!typing) registerMouseRegion(2, 3, 68, 1, 'T');
    mvaddstrc(
      3,
      3,
      midGray,
      typing
          ? 'Find a menu setting by name or ID. Press Enter or click a match.'
          : 'Choose a letter to edit. Green values differ from standard.',
    );
    if (results.isEmpty) {
      mvaddstrc(
        8,
        6,
        midGray,
        changedOnly && query.isEmpty
            ? 'All rules have their standard values.'
            : 'No matches. For advanced settings, edit gameplay.ini.',
      );
    }
    for (int i = 0; i < visible.length; i++) {
      final r = visible[i];
      final key = String.fromCharCode(Key.a + i).toUpperCase();
      mvaddstrc(5 + i, 2, typing ? midGray : blue, key);
      mvaddstrc(5 + i, 5, lightGray, _fit(r.label, 35));
      if (r.group != RuleGroup.quick) {
        mvaddstrc(5 + i, 41, midGray, _fit(menuRules[r]!, 23));
      }
      final value = _fit(display(r), r.group == RuleGroup.quick ? 37 : 13);
      mvaddstrc(
        5 + i,
        78 - value.length,
        changed(r) ? lightGreen : white,
        value,
      );
      registerMouseRegion(5 + i, 2, 76, 1, String.fromCharCode(click + i));
    }
    if (pages > 1) addPageButtons(y: 21, x: 3, current: page + 1, max: pages);
    if (typing) {
      addOptionText(
        23,
        3,
        'Enter',
        'Enter - Select',
        enabledWhen: results.isNotEmpty,
      );
      addOptionText(23, 21, 'Backspace', 'Backspace - Erase');
    } else {
      addOptionText(23, 3, 'T', 'T - Search');
      addOptionText(
        23,
        21,
        'R',
        'R - Clear search',
        enabledWhen: query.isNotEmpty,
      );
    }
    addOptionText(
      23,
      41,
      'Tab',
      changedOnly ? 'Tab - All rules' : 'Tab - Changes only',
    );
    addOptionText(23, 65, 'Esc', 'Esc - Back');
    final key = await getKey();
    if (key == Key.escape) return;
    if (key == Key.tab) {
      changedOnly = !changedOnly;
      page = 0;
    } else if (isPageUp(key)) {
      if (pages > 1) page = (page - 1) % pages;
    } else if (isPageDown(key)) {
      if (pages > 1) page = (page + 1) % pages;
    } else if ((key >= click && key < click + visible.length) ||
        (!typing && key >= Key.a && key < Key.a + visible.length)) {
      final rule = visible[key >= click ? key - click : key - Key.a];
      if (rule.group == RuleGroup.quick) {
        preset.rules[rule] = (preset.rules[rule] + 1) % (rule.max + 1);
      } else {
        await _editRule(preset, rule);
      }
    } else if (typing) {
      if (key == Key.enter && visible.isNotEmpty) {
        typing = false;
      } else if (key == Key.backspace && query.isNotEmpty) {
        query = query.substring(0, query.length - 1);
        page = 0;
      } else if (key >= 32 && key <= 126 && query.length < 60) {
        query += String.fromCharCode(key);
        page = 0;
      }
    } else if (key == Key.t) {
      typing = true;
    } else if (key == Key.r) {
      query = '';
      page = 0;
    } else if (isBackKey(key)) {
      return;
    }
  }
}

Future<CampaignPreset?> _selectScenario(CampaignPreset draft) async {
  final list = campaignScenarios.values.toList();
  if (list.isEmpty) return null;
  final current = draft.encode();
  const size = 7;
  final pages = (list.length + size - 1) ~/ size;
  int page = 0;
  while (true) {
    final visible = list.skip(page * size).take(size).toList();
    erase();
    mvaddstrc(0, 3, lightGreen, 'CAMPAIGN SCENARIOS');
    mvaddstrc(
      2,
      3,
      lightGray,
      'Pick a starting point, then edit your choices. Green matches your draft.',
    );
    for (final (i, item) in visible.indexed) {
      final y = 4 + 2 * i;
      final key = String.fromCharCode(Key.a + i).toUpperCase();
      mvaddstrc(y, 3, blue, '$key - ');
      addstrc(item.source == current ? lightGreen : white, item.name);
      mvaddstrc(y + 1, 7, midGray, item.description);
      registerMouseRegion(y, 3, 74, 2, key);
    }
    if (pages > 1) addPageButtons(y: 19, x: 3, current: page + 1, max: pages);
    mvaddstrc(
      21,
      3,
      midGray,
      'To add scenarios, open XML Mods at the title screen.',
    );
    addBackButton(y: 23, x: 3);
    final key = await getKey();
    if (isBackKey(key)) return null;
    if (pages > 1 && isPageUp(key)) page = (page - 1) % pages;
    if (pages > 1 && isPageDown(key)) page = (page + 1) % pages;
    if (key >= Key.a && key < Key.a + visible.length) {
      final choice = visible[key - Key.a];
      if (choice.source == current) return null;
      if (await _confirm('Replace this draft with ${choice.name}?')) {
        return choice.create();
      }
    }
  }
}

Future<void> _home(CampaignPreset preset) async {
  T next<T>(List<T> options, T current) =>
      options[(options.indexOf(current) + 1) % options.length];
  final vehicles = <String?>[null, ...vehicleTypes.keys];
  final cities = <String?>[null, ...worldCities.keys];
  while (true) {
    erase();
    mvaddstrc(1, 4, lightGreen, 'Home and transport');
    mvaddstrc(
      2,
      4,
      midGray,
      'Select a row to cycle choices. Free upgrades apply to your first base.',
    );
    void option(int row, String name, String value, bool changed) {
      final key = String.fromCharCode(Key.a + row).toUpperCase();
      final y = row + (row < 4 ? 4 : 6);
      addOptionText(y, 4, key, '$key - $name');
      mvaddstrc(y, 36, changed ? lightGreen : white, _fit(value, 40));
      registerMouseRegion(y, 4, 73, 1, key);
    }

    final city = preset.cityPlan;
    option(
      0,
      'City',
      preset.city == null ? '${city.name} (default)' : city.name,
      preset.city != null,
    );
    option(
      1,
      'Starting base',
      preset.base?.profile.name ?? preset.base?.name ?? 'First available',
      preset.base != null,
    );
    option(
      2,
      'Building maps',
      preset.maps.label,
      preset.maps != StartingMaps.normal,
    );
    option(
      3,
      'Extra vehicle',
      vehicleTypes[preset.vehicle]?.longName ?? 'None',
      preset.vehicle != null,
    );
    mvaddstrc(
      9,
      4,
      midGray,
      'Installed upgrades     Solar panels and the AA gun share the roof.',
    );
    for (final u in CompoundUpgrade.values) {
      final enabled = preset.upgrades.contains(u);
      option(u.index + 4, u.label, enabled ? 'Installed' : 'Off', enabled);
    }
    addOptionText(21, 4, 'R', 'R - Reset home and transport');
    addBackButton(y: 23, x: 4);
    final key = await getKey();
    if (isBackKey(key)) return;
    if (key == Key.a) {
      preset.city = next(cities, preset.city);
      if (!preset.availableBases.contains(preset.base)) preset.base = null;
    } else if (key == Key.b) {
      preset.base = next(<SiteType?>[
        null,
        ...preset.availableBases,
      ], preset.base);
    } else if (key == Key.c) {
      preset.maps = next(StartingMaps.values, preset.maps);
    } else if (key == Key.d) {
      preset.vehicle = next(vehicles, preset.vehicle);
    } else if (key == Key.r) {
      preset.city = null;
      preset.base = null;
      preset.maps = StartingMaps.normal;
      preset.vehicle = null;
      preset.upgrades.clear();
    } else if (key >= Key.e && key < Key.e + CompoundUpgrade.values.length) {
      final u = CompoundUpgrade.values[key - Key.e];
      if (preset.upgrades.remove(u)) continue;
      if (u == CompoundUpgrade.solarPanels) {
        preset.upgrades.remove(CompoundUpgrade.aaGun);
      }
      if (u == CompoundUpgrade.aaGun) {
        preset.upgrades.remove(CompoundUpgrade.solarPanels);
      }
      preset.upgrades.add(u);
    }
  }
}

Future<bool> _confirm(String question) async {
  erase();
  mvaddstrc(9, 6, white, question);
  addOptionText(12, 6, 'Y', 'Y - Yes');
  addOptionText(12, 26, 'N', 'N - Keep current settings');
  return await getKey() == Key.y;
}

Future<void> _chooseOrigin(
  OriginQuestion question,
  CampaignPreset preset,
  GameRules rules,
) async {
  String render(String s) => _fit(renderOriginText(s, rules: rules), 75);
  while (true) {
    erase();
    mvaddstrc(1, 2, lightGreen, 'CHILDHOOD   /   ${_fit(question.id, 54)}');
    mvaddstrc(3, 2, white, render(question.prompt));
    for (int i = 0; i < question.answers.length; i++) {
      final a = question.answers[i];
      final k = String.fromCharCode(Key.a + i).toUpperCase();
      final y = 5 + 2 * i;
      final active = preset.answers[question.id] == a.id;
      mvaddstrc(y, 1, blue, '$k -');
      mvaddstrc(y, 5, active ? lightGreen : white, render(a.text));
      mvaddstrc(y + 1, 5, midGray, render(a.summary));
      registerMouseRegion(y, 1, 79, 2, k);
    }
    mvaddstrc(
      18,
      2,
      lightGray,
      'Use a letter to select an answer or keep this question for later.',
    );
    addOptionText(20, 2, 'R', 'R - Ask at creation');
    addBackButton(y: 23, x: 2);
    final key = await getKey();
    if (isBackKey(key)) return;
    if (key == Key.r) {
      preset.answers.remove(question.id);
      return;
    }
    if (key >= Key.a && key < Key.a + question.answers.length) {
      preset.answers[question.id] = question.answers[key - Key.a].id;
      return;
    }
  }
}

Future<void> _list<T>(
  String title,
  List<T> rows,
  String Function(T) label,
  String Function(T) value,
  bool Function(T) changed,
  Future<void> Function(T) edit, {
  String hint =
      'Select a setting to edit it. Green values differ from standard.',
}) async {
  const size = 15;
  final pages = (rows.length + size - 1) ~/ size;
  int page = 0;
  while (true) {
    final visible = rows.skip(page * size).take(size).toList();
    erase();
    mvaddstrc(1, 4, lightGreen, title);
    mvaddstrc(3, 4, midGray, hint);
    for (int i = 0; i < visible.length; i++) {
      final entry = visible[i];
      final key = String.fromCharCode(Key.a + i).toUpperCase();
      mvaddstrc(5 + i, 4, blue, key);
      addstrc(lightGray, ' - ${_fit(label(entry), 46)}');
      mvaddstrc(5 + i, 56, changed(entry) ? lightGreen : white, value(entry));
      registerMouseRegion(5 + i, 4, 73, 1, key);
    }
    if (pages > 1) addPageButtons(y: 21, x: 4, current: page + 1, max: pages);
    addBackButton(y: 23, x: 4);
    final key = await getKey();
    if (isBackKey(key)) return;
    if (pages > 1 && isPageUp(key)) page = (page - 1) % pages;
    if (pages > 1 && isPageDown(key)) page = (page + 1) % pages;
    if (key >= Key.a && key < Key.a + visible.length) {
      await edit(visible[key - Key.a]);
    }
  }
}

Future<void> _overrides<T>(
  String title,
  List<T> rows,
  Map<T, int> values,
  String Function(T) label,
  String Function(T) id,
  String help,
  int max, {
  bool followClimate = false,
}) {
  final standard = followClimate ? -1 : 0;
  String display(int v) => followClimate ? (v < 0 ? 'Climate' : '$v%') : '$v';
  return _list<T>(
    title,
    rows,
    label,
    (t) => display(values[t] ?? standard),
    values.containsKey,
    (t) async {
      final value = await _number(
        label(t),
        help,
        id(t),
        values[t] ?? standard,
        0,
        max,
        standard,
        display,
      );
      if (value == standard) {
        values.remove(t);
      } else if (value != null) {
        values[t] = value;
      }
    },
  );
}

Future<int?> _number(
  String label,
  String help,
  String id,
  int value,
  int min,
  int max,
  int standard,
  String Function(int) display,
) async {
  String? typed;
  while (true) {
    final current = typed == null ? value : int.tryParse(typed);
    final valid =
        current != null &&
        (current == standard || (current >= min && current <= max));
    erase();
    mvaddstrc(2, 5, lightGreen, _fit(label, 70));
    mvaddstrc(3, 5, midGray, _fit(id, 70));
    setColor(lightGray);
    addparagraph(5, 5, help, x2: 73, y2: 8);
    mvaddstrc(10, 5, white, 'Value   ');
    addstrc(
      valid ? lightGreen : red,
      typed == null ? display(value) : '${typed}_',
    );
    mvaddstrc(10, 33, midGray, 'Standard   ${display(standard)}');
    mvaddstrc(
      12,
      5,
      valid ? lightGray : red,
      'Type a whole number from $min to $max.',
    );
    addOptionText(15, 5, '-', '-  Decrease');
    addOptionText(15, 26, '+', '+  Increase');
    addOptionText(15, 49, 'R', 'R - Reset value');
    addOptionText(17, 5, 'Left', 'Left  - Subtract 10');
    addOptionText(17, 26, 'Right', 'Right - Add 10');
    addOptionText(17, 49, 'Backspace', 'Backspace - Erase');
    if (min < 0) addOptionText(19, 5, 'S', 'S - Change sign');
    addOptionText(21, 5, 'Enter', 'Enter - Apply', enabledWhen: valid);
    addOptionText(21, 49, 'Esc', 'Esc - Cancel');
    final key = await getKey();
    if (key == Key.escape) return null;
    if (key == Key.enter && valid) return current;
    if (key == Key.r) {
      value = standard;
      typed = null;
    } else if (key == Key.s && min < 0) {
      final text = typed ?? '$value';
      typed = text.startsWith('-') ? text.substring(1) : '-$text';
    } else if (key >= Key.num0 && key <= Key.num9) {
      if ((typed?.length ?? 0) < max.toString().length + 1) {
        typed = '${typed ?? ''}${String.fromCharCode(key)}';
      }
    } else if (key == Key.backspace) {
      typed ??= value < min ? '' : '$value';
      if (typed.isNotEmpty) typed = typed.substring(0, typed.length - 1);
    } else {
      final delta = switch (key) {
        Key.minus || Key.downArrow => -1,
        Key.plus || Key.upArrow => 1,
        Key.leftArrow => -10,
        Key.rightArrow => 10,
        _ => 0,
      };
      if (delta != 0) {
        value = ((current ?? min) + delta).clamp(min, max);
        typed = null;
      }
    }
  }
}
