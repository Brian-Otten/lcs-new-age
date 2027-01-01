// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

const _interfaceKeys = {
  'warnings',
  'mouse',
  'pages',
  'font',
  'panelSize',
  'music',
  'lighter',
};
final _limits = <String, (int, int)>{
  for (final name in _interfaceKeys) name: (0, 1),
  'pages': (0, 2),
  'font': (14, 32),
  'panelSize': (0, PanelSize.values.length - 1),
  for (final rule in CampaignRule.values) rule.id: (rule.min, rule.max),
  for (int i = 0; i < SKILLNUM; i++) 'skill$i': (0, 50),
  for (int i = 0; i < LAWNUM; i++) 'law$i': (-2, 2),
  for (int i = 0; i < VIEWNUM - 4; i++) 'opinion$i': (0, 100),
  for (int i = 0; i < _childhood.length; i++) 'answer$i': (0, 4),
};

extension _TitleOptions on TerraSimulation {
  void _loadPreferences() {
    // Invalid settings must never prevent access to a saved campaign.
    try {
      final values = jsonDecode(host.preferences);
      if (values is Map<String, dynamic>) {
        for (final entry in _limits.entries) {
          final value = values[entry.key];
          if (value is int &&
              value >= entry.value.$1 &&
              value <= entry.value.$2) {
            _preferences[entry.key] = value;
          }
        }
      }
    } on FormatException {
      host.log('Ignoring unreadable preferences.');
    }
    if (_preferences['pages'] case final choice?) _setPages(choice);
    // Older saves remember their own warning and music switches.
    if (loaded == 0) {
      encounterWarnings = _preferences['warnings'] == 1;
      if (_preferences['music'] == 0) music.enableIf(false);
    }
    host.titleAction('font', '${_preferences['font'] ?? 16}');
    host.titleAction('panel', _panelSize.name);
  }

  PanelSize get _panelSize => PanelSize.values[_preferences['panelSize'] ?? 0];

  void _setPages(int choice) {
    pageUp = [91, 46, -61][choice];
    pageDown = [93, 47, -55][choice];
  }

  Future<void> _savePreferences() async {
    if (await host.savePreferences(jsonEncode(_preferences))) return;
    erase();
    setColor(COLOR_YELLOW, COLOR_BLACK, true);
    _center(
      11,
      'Could not save options. These changes apply to this session only.',
    );
    _option(14, 4, 'Enter', 'Continue');
    await getKey();
  }

  void _heading(String name) {
    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true);
    _center(2, name);
    setColor(COLOR_WHITE, COLOR_BLACK);
  }

  Future<void> _options() async {
    while (true) {
      _heading('GAME OPTIONS');
      _center(4, 'Configure your Liberal Crime Squad experience');
      _option(8, 4, 'I', 'Interface Options');
      _option(9, 4, 'C', 'Content and Tone Options');
      _option(10, 4, 'G', 'Gameplay Defaults for New Games');
      _option(11, 4, 'M', 'XML Mods');
      _option(12, 4, 'E', 'Map Editor');
      _option(14, 4, 'B', 'Back to Title Screen');
      setColor(COLOR_BLACK, COLOR_BLACK, true);
      textAt(17, 4, 'Press N at the title to set up a single campaign.');
      textAt(
        18,
        4,
        'Changing gameplay defaults leaves existing campaigns alone.',
      );
      switch (await getKey()) {
        case Key.b || ESC:
          return;
        case Key.i:
          await _interfaceOptions();
        case Key.c:
          await _toneOptions();
        case Key.g:
          final draft = await _campaignOptions();
          if (draft != null) {
            _preferences.removeWhere(
              (name, _) => !_interfaceKeys.contains(name),
            );
            _preferences.addAll(draft);
            await _savePreferences();
          }
        case Key.m:
          host.titleAction('mods');
        case Key.e:
          host.titleAction('editor');
      }
    }
  }

  String _onOff(bool on) => on ? 'On' : 'Off';

  Future<void> _interfaceOptions() async {
    while (true) {
      _heading('INTERFACE OPTIONS');
      final font = _preferences['font'] ?? 16;
      final mouse = _preferences['mouse'] != 0;
      final pages = [91, 46, -61].indexOf(pageUp);
      _option(5, 4, 'E', 'Encounter Warnings: ${_onOff(encounterWarnings)}');
      textAt(6, 8, 'Pause when you run into people at a site.');
      _option(8, 4, 'M', 'Mouse Input: ${_onOff(mouse)}');
      textAt(9, 8, 'Press M on the keyboard to turn clicks back on.');
      _option(
        11,
        4,
        'P',
        'Page Up/Down Keys: ${['[ and ]', '. and / (AZERTY)', 'PgUp and PgDn'][pages]}',
      );
      textAt(12, 8, 'The physical Page Up and Page Down keys always work.');
      _option(14, 4, 'D', 'Decrease');
      _option(14, 20, 'I', 'Increase Font Size ($font)');
      textAt(
        15,
        8,
        'Range 14 to 32. The console scales down to fit your window.',
      );
      _option(17, 4, 'S', 'Music: ${_onOff(music.isEnabled())}');
      _option(19, 4, 'F', 'Game panel size: ${_panelSize.label}');
      _option(21, 4, 'B', 'Back to Options');
      switch (await getKey()) {
        case Key.b || ESC:
          return;
        case Key.e:
          encounterWarnings = !encounterWarnings;
          _preferences['warnings'] = encounterWarnings ? 1 : 0;
        case Key.m:
          _preferences['mouse'] = mouse ? 0 : 1;
        case Key.p:
          _setPages(_preferences['pages'] = (pages + 1) % 3);
        case Key.f:
          final next = _panelSize.next;
          _preferences['panelSize'] = next.index;
          host.titleAction('panel', next.name);
        case Key.s:
          music.enableIf(!music.isEnabled());
          _preferences['music'] = music.isEnabled() ? 1 : 0;
        case final key when key == Key.d || key == Key.i:
          final next = (font + (key == Key.i ? 1 : -1)).clamp(14, 32);
          _preferences['font'] = next;
          host.titleAction('font', '$next');
        default:
          continue;
      }
      await _savePreferences();
    }
  }

  Future<void> _toneOptions() async {
    while (true) {
      _heading('CONTENT AND TONE');
      _option(6, 4, 'L', 'Lighter Tone: ${_onOff(_lighterTone)}');
      textAt(
        8,
        8,
        'Soften some of the darker childhood stories. The same choices',
      );
      textAt(9, 8, 'grant the same rewards. Other campaign text is unchanged.');
      _option(14, 4, 'B', 'Back to Options');
      switch (await getKey()) {
        case Key.b || ESC:
          return;
        case Key.l:
          _preferences['lighter'] = _lighterTone ? 0 : 1;
          await _savePreferences();
      }
    }
  }

  Map<String, int> _gameplayDefaults() =>
      Map.of(_preferences)
        ..removeWhere((key, _) => _interfaceKeys.contains(key));

  Future<Map<String, int>?> _campaignOptions({
    Map<String, int>? current,
  }) async {
    final defaults = current == null;
    final draft = current == null ? _gameplayDefaults() : Map.of(current);
    while (true) {
      _heading(
        defaults ? 'GAMEPLAY DEFAULTS' : 'NEW GAME   /   GAMEPLAY OPTIONS',
      );
      final count = CampaignRule.values.where((r) => r.changed(draft)).length;
      setColor(COLOR_WHITE, COLOR_BLACK, true);
      textAt(5, 3, 'Campaign rules');
      _option(5, 26, 'T', 'Find a rule');
      _option(5, 49, 'V', 'Changed rules ($count)');
      for (final section in RuleSection.values) {
        if (section == RuleSection.advanced) continue;
        final i = section.index;
        final group = section == RuleSection.juice
            ? section.rules.followedBy(RuleSection.advanced.rules)
            : section.rules;
        final n = group.where((r) => r.changed(draft)).length;
        final x = i == 2 || i == 3 ? 42 : 3;
        final y = i == 4 ? 9 : 7 + i % 2;
        _option(y, x, '${i + 1}', section.label);
        if (n > 0) {
          setColor(COLOR_GREEN, COLOR_BLACK, true);
          addText(' ($n)');
        }
        markChoice(y, x, 35, Key.num1 + i);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true);
      textAt(12, 3, 'Campaign setup');
      void category(int row, int x, String key, String name, String prefix) {
        final n = draft.keys
            .where(
              (id) =>
                  id.startsWith(prefix) &&
                  int.tryParse(id.substring(prefix.length)) != null,
            )
            .length;
        _option(row, x, key, n == 0 ? name : '$name ($n)');
      }

      category(14, 3, 'L', 'Starting laws', 'law');
      category(14, 42, 'P', 'Public opinion', 'opinion');
      category(15, 3, 'S', 'Founder skills', 'skill');
      category(15, 42, 'Q', 'Childhood answers', 'answer');
      _option(17, 3, 'R', 'Reset choices');
      setColor(COLOR_BLACK, COLOR_BLACK, true);
      textAt(
        20,
        3,
        defaults
            ? 'These defaults apply to future games. Choose campaign modes at New Game.'
            : 'These changes apply to this campaign only.',
      );
      _option(22, 3, 'Enter', defaults ? 'Save defaults' : 'Apply changes');
      _option(22, 49, 'Esc', 'Cancel');
      final key = await getKey();
      if (key == ESC) return null;
      if (_confirm(key)) return draft;
      if (key == Key.r) {
        draft.clear();
        continue;
      }
      await _editCampaignChoice(key, draft);
    }
  }

  Future<void> _editCampaignChoice(int key, Map<String, int> draft) async {
    if (key >= Key.num1 && key <= Key.num5) {
      await _ruleList(draft, section: RuleSection.values[key - Key.num1]);
      return;
    }
    switch (key) {
      case Key.t || Key.v:
        await _ruleList(draft, changedOnly: key == Key.v);
      case Key.g:
        // Keep the previous shortcut and attribute order for returning players.
        await _ruleList(draft, section: RuleSection.founder, legacyOrder: true);
      case Key.s:
        await _editChoices(
          draft,
          'skill',
          'Founder skills',
          SKILLNUM,
          Skill.getName,
        );
      case Key.l:
        await _editChoices(draft, 'law', 'Starting laws', LAWNUM, getLaw);
      case Key.p:
        await _editChoices(
          draft,
          'opinion',
          'Public opinion',
          VIEWNUM - 4,
          (i) => getView(i, true),
        );
      case Key.q:
        await _editChoices(
          draft,
          'answer',
          'Childhood answers',
          _childhood.length,
          (i) => _childhood[i].$1,
        );
    }
  }

  Future<void> _editChoices(
    Map<String, int> draft,
    String group,
    String title,
    int count,
    String Function(int) label,
  ) async {
    const size = 15;
    int start = 0;
    while (true) {
      _heading(title.toUpperCase());
      final length = math.min(count - start, size);
      for (int i = 0; i < length; i++) {
        final index = start + i;
        final n = draft['$group$index'];
        final value = switch (group) {
          'answer' => n == null ? 'Ask me' : String.fromCharCode(65 + n),
          'skill' => '${n ?? 0}',
          'opinion' when n != null => '$n%',
          _ => n?.toString() ?? 'Default',
        };
        _option(4 + i, 3, String.fromCharCode(65 + i), label(index));
        if (n != null) setColor(COLOR_CYAN, COLOR_BLACK, true);
        textAt(4 + i, 65, value);
        markChoice(4 + i, 3, 73, Key.a + i);
      }
      setColor(COLOR_BLACK, COLOR_BLACK, true);
      textAt(20, 3, switch (group) {
        'answer' =>
          'Choose an answer to skip that question during character creation.',
        'law' => 'From -2 (Arch-Conservative) to +2 (Elite Liberal).',
        'opinion' =>
          'Set the percentage of public support for the Liberal position.',
        _ => 'Starting values apply before childhood bonuses.',
      });
      if (start > 0) _option(22, 3, '[', 'Previous');
      if (start + size < count) _option(22, 26, ']', 'Next');
      _option(22, 53, 'Esc', 'Back');
      final key = await getKey();
      if (key == ESC || _confirm(key)) return;
      if ((key == 91 || key == pageUp) && start > 0) start -= size;
      if ((key == 93 || key == pageDown) && start + size < count) start += size;
      if (key < Key.a || key >= Key.a + length) continue;
      final index = start + key - Key.a;
      final id = '$group$index';
      if (group == 'answer') {
        while (true) {
          _drawQuestion(index, null, null, preview: CampaignRules(draft));
          final c = await getKey();
          if (c == ESC) break;
          if (c == Key.r) {
            draft.remove(id);
            break;
          }
          if (c >= Key.a && c <= Key.e) {
            draft[id] = c - Key.a;
            break;
          }
        }
      } else {
        final (low, high) = _limits[id]!;
        final value = FixedText(8);
        while (true) {
          _heading(title.toUpperCase());
          textAt(7, 4, label(index));
          textAt(
            9,
            4,
            'Enter a value from $low to $high, or leave blank for the default.',
          );
          textAt(10, 4, 'Esc cancels.');
          await enterName(12, 4, value, 8, 'default', cancelOnEscape: true);
          if (value.length == 0) break;
          if (value.toString() == 'default') {
            draft.remove(id);
            break;
          }
          final number = int.tryParse(value.toString());
          if (number == null || number < low || number > high) continue;
          draft[id] = number;
          break;
        }
      }
    }
  }
}
