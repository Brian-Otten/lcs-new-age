// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension _GameplayMenu on TerraSimulation {
  Future<void> _ruleList(
    Map<String, int> draft, {
    RuleSection? section,
    bool changedOnly = false,
    bool legacyOrder = false,
  }) async {
    const size = 14;
    const click = 1000; // Mouse selections cannot be mistaken for search text.
    final find = section == null;
    final all = (section?.rules ?? CampaignRule.values).toList();
    if (legacyOrder) all.sort((a, b) => a.attribute!.compareTo(b.attribute!));
    var typing = find && !changedOnly;
    var query = '';
    var page = 0;
    while (true) {
      final words = query.split(' ').where((s) => s.isNotEmpty);
      final exact = <CampaignRule>[],
          named = <CampaignRule>[],
          related = <CampaignRule>[];
      for (final r in all) {
        if (changedOnly && !r.changed(draft)) continue;
        final name = '${r.name} ${r.label}'.toLowerCase();
        if (query.trim() == r.name.toLowerCase() ||
            query.trim() == r.label.toLowerCase()) {
          exact.add(r);
        } else if (words.every(name.contains)) {
          named.add(r);
        } else if (words.every(
          '$name ${r.section.label} ${r.help}'.toLowerCase().contains,
        )) {
          related.add(r);
        }
      }
      final matches = [...exact, ...named, ...related];
      final pages = math.max(1, (matches.length + size - 1) ~/ size);
      page = page.clamp(0, pages - 1);
      final visible = matches.skip(page * size).take(size).toList();
      erase();
      setColor(COLOR_GREEN, COLOR_BLACK, true);
      textAt(
        1,
        3,
        section?.label.toUpperCase() ??
            (changedOnly ? 'CHANGED MENU RULES' : 'FIND A MENU RULE'),
      );
      setColor(COLOR_WHITE, COLOR_BLACK);
      if (find) {
        textAt(1, 58, '${matches.length} of ${all.length} rules');
        textAt(2, 3, 'Search   ');
        setColor(typing ? COLOR_YELLOW : COLOR_WHITE, COLOR_BLACK, true);
        addText(typing ? '${query}_' : query);
        if (!typing) markChoice(2, 3, 73, Key.t);
      }
      setColor(COLOR_WHITE, COLOR_BLACK);
      textAt(
        3,
        3,
        typing
            ? 'Type a name or ID. Press Enter to select by letter, or click a match.'
            : 'Choose a letter to edit. Green values differ from standard.',
      );
      if (visible.isEmpty) {
        textAt(
          8,
          6,
          changedOnly && query.isEmpty
              ? 'All rules have their standard values.'
              : 'No matches.',
        );
      }
      for (final (i, r) in visible.indexed) {
        final row = 5 + i;
        setColor(typing ? COLOR_BLACK : COLOR_GREEN, COLOR_BLACK, true);
        textAt(row, 3, String.fromCharCode(65 + i));
        setColor(COLOR_WHITE, COLOR_BLACK);
        textAt(row, 7, r.label);
        if (find) {
          setColor(COLOR_BLACK, COLOR_BLACK, true);
          textAt(row, 36, r.section.label);
        }
        final value = r.display(r.value(draft));
        final changed = r.changed(draft);
        setColor(changed ? COLOR_GREEN : COLOR_WHITE, COLOR_BLACK, true);
        textAt(row, 76 - value.length, value);
        markChoice(row, 3, 74, typing ? click + i : Key.a + i);
      }
      if (pages > 1) {
        _option(20, 3, '[', 'Previous');
        _option(20, 21, ']', 'Next');
        textAt(20, 41, 'Page ${page + 1} of $pages');
      }
      if (find) {
        if (typing) {
          _option(22, 3, 'Enter', 'Select', enabled: visible.isNotEmpty);
          _option(22, 21, 'Backspace', 'Erase');
        } else {
          _option(22, 3, 'T', 'Search');
          _option(22, 21, 'R', 'Clear search', enabled: query.isNotEmpty);
        }
        _option(22, 41, 'Tab', changedOnly ? 'All rules' : 'Changes only');
      } else if (section == RuleSection.juice) {
        final n = RuleSection.advanced.rules
            .where((r) => r.changed(draft))
            .length;
        _option(17, 3, 'X', n == 0 ? 'Advanced Juice' : 'Advanced Juice ($n)');
        setColor(COLOR_BLACK, COLOR_BLACK, true);
        textAt(
          19,
          3,
          'Juice ranks stay fixed. Each activity has its own reward limit.',
        );
      }
      _option(22, 65, 'Esc', 'Back');
      final key = await getKey();
      if (key == ESC || (!typing && _confirm(key))) return;
      if (section == RuleSection.juice && key == Key.x) {
        await _ruleList(draft, section: RuleSection.advanced);
      } else if (find && key == Key.tab) {
        changedOnly = !changedOnly;
        page = 0;
      } else if (key == 91 || key == pageUp) {
        page = (page - 1) % pages;
      } else if (key == 93 || key == pageDown) {
        page = (page + 1) % pages;
      } else if (typing && key >= click && key < click + visible.length) {
        await _editRule(draft, visible[key - click]);
      } else if (typing) {
        if ((key == 10 || key == Key.enter) && visible.isNotEmpty) {
          typing = false;
        } else if (key == Key.backspace && query.isNotEmpty) {
          query = query.substring(0, query.length - 1);
          page = 0;
        } else if (key >= 32 && key <= 126 && query.length < 60) {
          query += String.fromCharCode(key);
          page = 0;
        }
      } else if (key >= Key.a && key < Key.a + visible.length) {
        await _editRule(draft, visible[key - Key.a]);
      } else if (find && key == Key.t) {
        typing = true;
      } else if (find && key == Key.r) {
        query = '';
        page = 0;
      }
    }
  }

  void _ruleHelp(CampaignRule rule) {
    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true);
    textAt(2, 5, rule.label);
    setColor(COLOR_BLACK, COLOR_BLACK, true);
    textAt(3, 5, rule.name);
    setColor(COLOR_WHITE, COLOR_BLACK);
    var line = '', row = 5;
    for (final word in rule.help.split(' ')) {
      if (line.length + word.length > 68) {
        textAt(row++, 5, line);
        line = '';
      }
      line = line.isEmpty ? word : '$line $word';
    }
    textAt(row, 5, line);
  }

  Future<void> _editRule(Map<String, int> draft, CampaignRule rule) async {
    var value = rule.value(draft);
    void apply(int n) {
      if (n == rule.standard) {
        draft.remove(rule.id);
      } else {
        draft[rule.id] = n;
      }
    }

    if (rule == CampaignRule.attributeSkillXp ||
        rule == CampaignRule.raidSkillUps) {
      _ruleHelp(rule);
      _option(12, 5, 'A', 'Off (standard)');
      _option(14, 5, 'B', 'On');
      textAt(value == 1 ? 14 : 12, 30, '< Current');
      _option(21, 5, 'Esc', 'Cancel');
      while (true) {
        final key = await getKey();
        if (key == ESC) return;
        if (key == Key.a || key == Key.b) {
          apply(key == Key.a ? 0 : 1);
          return;
        }
      }
    }
    if (rule == CampaignRule.capitalAllowed) {
      apply(1 - value);
      return;
    }
    String? typed;
    while (true) {
      final current = typed == null ? value : int.tryParse(typed);
      final valid = current != null && rule.accepts(current);
      _ruleHelp(rule);
      textAt(10, 5, 'Value    ');
      setColor(valid ? COLOR_GREEN : COLOR_RED, COLOR_BLACK, true);
      addText(typed == null ? rule.display(value) : '${typed}_');
      setColor(COLOR_WHITE, COLOR_BLACK);
      textAt(10, 33, 'Standard   ${rule.display(rule.standard)}');
      if (!valid) setColor(COLOR_RED, COLOR_BLACK, true);
      textAt(12, 5, 'Type a whole number from ${rule.min} to ${rule.max}.');
      _option(15, 5, '-', 'Decrease');
      markChoice(15, 5, 12, KEY_DOWN);
      _option(15, 26, '+', 'Increase');
      _option(15, 49, 'R', 'Reset value');
      _option(17, 5, 'Left', 'Subtract 10');
      _option(17, 26, 'Right', 'Add 10');
      _option(17, 49, 'Backspace', 'Erase');
      if (rule.min < 0) _option(19, 5, 'S', 'Change sign');
      _option(21, 5, 'Enter', 'Apply', enabled: valid);
      _option(21, 49, 'Esc', 'Cancel');
      final key = await getKey();
      if (key == ESC) return;
      if (_confirm(key) && valid) {
        apply(current);
        return;
      }
      if (key == Key.r) {
        value = rule.standard;
        typed = null;
      } else if (key == Key.s && rule.min < 0) {
        final s = typed ?? '$value';
        typed = s.startsWith('-') ? s.substring(1) : '-$s';
      } else if (key == Key.minus && rule.min < 0 && (typed ?? '').isEmpty) {
        typed = '-';
      } else if (key >= Key.num0 && key <= Key.num9) {
        if ((typed?.length ?? 0) < 8) {
          typed = '${typed ?? ''}${String.fromCharCode(key)}';
        }
      } else if (key == Key.backspace) {
        typed ??= '$value';
        if (typed.isNotEmpty) typed = typed.substring(0, typed.length - 1);
      } else {
        final delta = switch (key) {
          Key.minus || KEY_DOWN => -1,
          Key.plus || KEY_UP => 1,
          KEY_LEFT => -10,
          KEY_RIGHT => 10,
          _ => 0,
        };
        if (delta != 0) {
          value = ((current ?? rule.min) + delta).clamp(rule.min, rule.max);
          typed = null;
        }
      }
    }
  }
}
