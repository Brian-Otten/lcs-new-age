// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

bool _confirm(int key) => key == 10 || key == Key.enter || key == Key.space;

extension StartTitleScreenRules on TerraSimulation {
  void _center(int row, String text) =>
      textAt(row, (80 - text.length) ~/ 2, text);

  void _option(
    int row,
    int x,
    String key,
    String label, {
    bool enabled = true,
  }) {
    final code = switch (key) {
      'Enter' => 10,
      'Esc' => ESC,
      'Left' => KEY_LEFT,
      'Right' => KEY_RIGHT,
      'Tab' => Key.tab,
      'Backspace' => Key.backspace,
      _ => key.toLowerCase().codeUnitAt(0),
    };
    setColor(enabled ? COLOR_GREEN : COLOR_BLACK, COLOR_BLACK, true);
    textAt(row, x, key);
    if (enabled) setColor(COLOR_WHITE, COLOR_BLACK);
    addText(' - $label');
    if (enabled) markChoice(row, x, key.length + 3 + label.length, code);
  }

  void _drawTitle(bool hasScores, bool hasSaves) {
    erase();
    setColor(COLOR_BLACK, COLOR_WHITE);
    textAt(0, 0, ' ' * 80);
    for (int y = 1; y < 23; y++) {
      textAt(y, 0, '  ');
      textAt(y, 78, '  ');
    }
    textAt(23, 0, ' ' * 80);
    textAt(23, 3, 'O then G for defaults    /    Esc to quit');
    markChoice(23, 33, 11, ESC);
    textAt(23, 64, 'Version 3.0.2');
    setColor(COLOR_WHITE, COLOR_BLACK);
    for (final row in [8, 16]) {
      textAt(row, 2, '\xc4' * 76);
    }
    _center(24, '(click the game window to give it keyboard focus)');
    setColor(COLOR_GREEN, COLOR_BLACK, true);
    _center(2, 'LIBERAL CRIME SQUAD: TERRA VITAE');
    setColor(COLOR_CYAN, COLOR_BLACK, true);
    textAt(2, 45, 'TERRA VITAE');
    setColor(COLOR_BLACK, COLOR_BLACK, true);
    _center(
      4,
      'Terra Vitae by SlatersQuest | New Age by Ashley S. Fox | AI-made fork',
    );
    _center(5, 'Original game by Tarn Adams, Bay 12 Games');
    _center(6, 'With thanks to the Liberal Crime Squad community');
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    _center(10, 'Select an Option to Pursue your Liberal Agenda');
    _option(
      12,
      10,
      'C',
      loaded == 0 ? 'Continue Last Game' : 'Continue as ',
      enabled: loaded != 0,
    );
    if (loaded != 0) {
      final name = pool.isEmpty ? 'Unknown' : pool.first.name.toString();
      final short = name.substring(0, math.min(21, name.length));
      setColor(COLOR_GREEN, COLOR_BLACK, true);
      addText(short);
      markChoice(12, 26, short.length, Key.c);
    }
    _option(12, 48, 'L', 'Load & Manage Saves', enabled: hasSaves);
    _option(13, 10, 'N', 'Start a New Game');
    _option(13, 48, 'I', 'Import a Save');
    _option(14, 10, 'H', 'View High Scores', enabled: hasScores);
    _option(14, 48, 'V', 'View Changelog');
    _option(15, 10, 'O', 'Gameplay Options');
    _option(15, 48, 'M', 'XML Mods (${host.modCount} on)');
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(17, 4, 'Universal Liberal Statistics');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(18, 4, 'Total Liberals Recruited: ${ustatRecruits + statRecruits}');
    textAt(19, 4, 'Total Liberals Martyred: ${ustatDead + statDead}');
    textAt(20, 4, 'Total Conservatives Killed: ${ustatKills + statKills}');
    textAt(21, 4, 'Total Kidnappings: ${ustatKidnappings + statKidnappings}');
    textAt(18, 46, 'Funds Taxed: ${ustatFunds + ledger.totalIncome}');
    textAt(19, 46, 'Funds Spent: ${ustatSpent + ledger.totalExpense}');
    if (loaded != 0) {
      setColor(COLOR_CYAN, COLOR_BLACK, true);
      textAt(21, 46, 'Saved ${getMonth(month, false)} $day, $year');
    }
  }

  Future<void> titleScreen() async {
    // Preserve the original single title quote draw without consuming more
    // of the campaign stream when a submenu closes.
    if (loaded == 0) rng.draw(32);
    loadHighScores();
    final hasScores = scores.any((score) => score.valid != 0);
    final hasSaves = loaded != 0 || host.hasArchives;
    while (true) {
      _drawTitle(hasScores, hasSaves);
      switch (await getKey()) {
        case ESC:
          endGame();
        case Key.c when loaded != 0:
          await _playCampaign(null);
          return;
        case Key.n:
          final draft = await _newGameModes();
          if (draft == null) continue;
          if (loaded == 0) {
            await _playCampaign(draft);
          } else {
            // Never mix the loaded roster, maps or random stream into a new
            // campaign. The browser archives the old slot at first save.
            final fresh = TerraSimulation(
              host,
              content,
              initialSeed: initialSeed,
              restored: {
                if (_files['score.dat'] case final score?) 'score.dat': score,
              },
            );
            host.titleAction(
              'new',
              pool.isEmpty ? '' : pool.first.name.toString(),
            );
            await fresh._run(draft);
          }
          return;
        case Key.l when hasSaves:
          host.titleAction('saves');
        case Key.i:
          host.titleAction('import');
        case Key.h when hasScores:
          await viewHighScores(MUSIC_OFF);
        case Key.v:
          await _changelog();
        case Key.o:
          await _options();
        case Key.m:
          host.titleAction('mods');
      }
    }
  }

  Future<void> _playCampaign(Map<String, int>? draft) async {
    terraVitaeRecord = openFile('TVRecord.txt', 'ab');
    if (draft != null) {
      await setupNewGame(draft);
      await makeCharacter(draft);
      await recordMonth();
    }
    if (pool.isNotEmpty) {
      host.titleAction('founder', pool.first.name.toString());
    }
    mode = GAMEMODE_BASE;
    await baseMode();
    await saveGame('saveTV3.0.dat');
  }

  Future<void> _changelog() async {
    _heading('TERRA VITAE   /   CHANGELOG   /   UPDATE 3');
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(4, 4, 'Guard dogs and genetic monsters');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(
      5,
      4,
      'Animals use adult stats. New animals start with Hand-to-Hand and Dodge.',
    );
    textAt(
      6,
      4,
      'They wear armor and use nine natural attacks, including melee counters.',
    );
    textAt(
      7,
      4,
      'Rabbits breathe fire, gorillas stun, cows pierce armor and mosquitoes',
    );
    textAt(
      8,
      4,
      'regain blood. Old weapons and ammo return to the squad or base.',
    );
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(10, 4, 'Campaign settings');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(
      11,
      4,
      'N then O then 3: use current attributes for XP or gain skill levels',
    );
    textAt(12, 4, 'during raids and escapes. Both options start off.');
    textAt(
      13,
      4,
      'Menu 5 keeps Juice and combat rewards. Each activity has its own limit.',
    );
    textAt(
      14,
      4,
      'Older saves ignore the global cap and keep your other rules.',
    );
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(16, 4, 'Game panel size');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(17, 4, 'O then I then F: 100%, 150%, 200%, 250% or Fit to Window.');
    textAt(
      18,
      4,
      'The game remembers your choice. See CHANGELOG.md for the full history.',
    );
    _option(21, 4, 'P', 'Previous update');
    _option(22, 4, 'B', 'Back to Title Screen');
    if (await getKey() != Key.p) return;

    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true);
    _center(2, 'TERRA VITAE   /   CHANGELOG');
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(5, 4, 'Main menu and campaign setup');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(
      7,
      4,
      'Start or resume a campaign from the title. Manage saves with L.',
    );
    textAt(8, 4, 'Use O then G for future defaults. N sets up one campaign.');
    textAt(
      10,
      4,
      'From Campaign Modes, press O for Gameplay Options, then 5 for Juice.',
    );
    textAt(
      11,
      4,
      'Use X for Advanced Juice. Find rules with T or review changes with V.',
    );
    textAt(
      9,
      4,
      'Preview stats, skills and starting gear under each childhood answer.',
    );
    setColor(COLOR_WHITE, COLOR_BLACK, true);
    textAt(12, 4, 'Campaign fixes');
    setColor(COLOR_WHITE, COLOR_BLACK);
    textAt(
      14,
      4,
      'Secret mission progress now survives saving across all skills.',
    );
    textAt(
      15,
      4,
      'New civil wars divide exactly 100% of the map among the armies.',
    );
    textAt(
      16,
      4,
      'Fixed succession, restoration costs, movie credits and site rescues.',
    );
    textAt(
      18,
      4,
      'See CHANGELOG.md in the release folder for the full history.',
    );
    _option(22, 4, 'B', 'Back to Title Screen');
    await getKey();
  }
}
