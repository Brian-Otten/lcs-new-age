// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension RunCampaign on TerraSimulation {
  /// One session ends when the player leaves or the host rejects a write.
  /// A new session gets a new set of initial conditions, even in one isolate.
  Future<void> run() => _run(null);

  Future<void> _run(Map<String, int>? newGame) async {
    if (_started) throw StateError('Campaign is already running.');
    _started = true;
    try {
      gameLog.log('\n\n\n---------- PROGRAM STARTED ----------\n\n\n');
      music.play(MUSIC_TITLEMODE);
      loadGraphics();
      _readOptions();
      oldMapMode = readMapConfig() ? 0 : 1;
      if (oldMapMode != 0) {
        addText(
          'Failed to load sitemaps.txt! Reverting to old map mode.',
          gameLog,
        );
        gameLog.nextMessage();
        await getKey();
      }
      _startCountry();
      _loadTypes();
      loaded = loadGame();
      _loadPreferences();
      if (newGame == null) {
        await titleScreen();
      } else {
        rng.draw(32);
        await _playCampaign(newGame);
      }
    } on _Exit catch (exit) {
      if (exit.code != 0) {
        throw StateError('Terra Vitae stopped (code ${exit.code}).');
      }
    } finally {
      music.play(MUSIC_OFF);
    }
    refresh();
    await checkpoint();
  }

  void _readOptions() {
    if (!content.containsKey('init.txt')) return;
    for (final line in const LineSplitter().convert(readText('init.txt'))) {
      final setting = line.toLowerCase().replaceAll(RegExp(r'[ \t]'), '');
      switch (setting) {
        case 'pagekeys=azerty':
          pageUp = 46;
          pageDown = 47;
        case 'pagekeys=brackets':
          pageUp = 91;
          pageDown = 93;
        case 'pagekeys=page':
          pageUp = -61;
          pageDown = -55;
        case 'autosave=off' ||
            'autosave=false' ||
            'autosave=0' ||
            'autosave=no':
          autosave = false;
      }
    }
  }

  void _startCountry() {
    const slogans = [
      'To Rogues and Revolution!',
      'Hell yes, LCS!',
      'Striking high, standing tall!',
      'Revolution never comes with a warning!',
      'True Liberal Justice!',
      "Laissez ain't fair!",
      'This is a slogan!',
    ];
    slogan.setText(rng.draw(20) == 0 ? rng.pick(slogans) : 'We need a slogan!');
    activeSortingChoice.fillRange(0, activeSortingChoice.length, SORTING_NONE);
    for (int view = 0; view < attitude.length; view++) {
      attitude[view] = 30 + rng.draw(25);
    }
    attitude[VIEW_LIBERALCRIMESQUAD] = 0;
    attitude[VIEW_LIBERALCRIMESQUADPOS] = 5;

    for (final id in const [
      LAW_SEXUALFREEDOM,
      LAW_GAY,
      LAW_FLAGBURNING,
      LAW_WOMEN,
      LAW_CIVILRIGHTS,
      LAW_RELIGION,
    ]) {
      laws[id] = 1;
    }
    for (final id in const [
      LAW_ANIMALRESEARCH,
      LAW_POLICEBEHAVIOR,
      LAW_PRIVACY,
      LAW_DEATHPENALTY,
      LAW_NUCLEARPOWER,
      LAW_POLLUTION,
      LAW_GUNCONTROL,
      LAW_DRUGS,
      LAW_MILITARY,
      LAW_UNITEDNATIONS,
      LAW_TORTURE,
      LAW_BIODIVERSITY,
      LAW_AMERINDIANS,
      LAW_SUPERHUMANS,
    ]) {
      laws[id] = -1;
    }
    for (int s = 0; s < senate.length; s++) {
      senate[s] = switch (s) {
        < 25 => -2,
        < 60 => -1,
        < 80 => 0,
        < 95 => 1,
        _ => 2,
      };
    }
    for (int h = 0; h < house.length; h++) {
      house[h] = switch (h) {
        < 50 => -2,
        < 250 => -1,
        < 350 => 0,
        < 400 => 1,
        _ => 2,
      };
    }
    // The 3.0.2 court starts with no centrist justices.
    for (int c = 0; c < court.length; c++) {
      court[c] = switch (c) {
        < 3 => -2,
        < 5 => -1,
        < 8 => 1,
        _ => 2,
      };
      do {
        generateName(
          courtName[c],
          court[c] == -2 ? GENDER_WHITEMALEPATRIARCH : GENDER_NEUTRAL,
        );
      } while (courtName[c].length > 20);
    }
    for (int e = 0; e < executive.length; e++) {
      executive[e] = -2;
      generateName(execName[e], GENDER_WHITEMALEPATRIARCH);
    }
    rng.branch(attorneySeed);
    localCityName.setText(cityName());
  }

  void _loadTypes() {
    Iterable<xml.XmlElement> table(String name) => xml.XmlDocument.parse(
      readText('art/$name.xml'),
    ).rootElement.childElements;
    // Loading order determines IDs, weapon clip dependencies and mask defaults.
    for (final row in table('vehicles')) {
      vehicleTypes.add(VehicleType(this, row.toXmlString()));
    }
    for (final row in table('clips')) {
      clipTypes.add(ClipType(this, row.toXmlString()));
    }
    for (final row in table('weapons')) {
      weaponTypes.add(WeaponType(this, row.toXmlString()));
    }
    for (final row in table('armors')) {
      armorTypes.add(ArmorType(this, row.toXmlString()));
    }
    final masks = table('masks');
    final baseName = masks
        .firstWhere((e) => e.name.local == 'default')
        .innerText;
    final id = armorTypeIndex(baseName);
    if (id < 0) {
      throw FormatException('Unknown default armor $baseName in masks.xml');
    }
    for (final row in masks.where((e) => e.name.local == 'masktype')) {
      armorTypes.add(
        ArmorType.inherited(this, armorTypes[id], row.toXmlString()),
      );
    }
    for (final row in table('loot')) {
      lootTypes.add(LootType(this, row.toXmlString()));
    }
    // Append natural attacks without changing any existing item IDs.
    final animalSkills = <String, xml.XmlElement>{};
    for (final row in table('animals')) {
      final weapon = WeaponType(this, row.toXmlString());
      if (weaponTypeIndex(weapon.idname()) >= 0 ||
          weapon.getAttacks().isEmpty ||
          weapon.getAttacks().any((a) => a.usesAmmo || a.thrown)) {
        throw FormatException('Invalid natural weapon: ${weapon.idname()}');
      }
      weaponTypes.add(weapon);
      final skills = row.getElement('skills');
      if (skills != null) {
        animalSkills[skills.getAttribute('creature')!] = skills;
      }
    }
    for (final row in table('creatures')) {
      // An explicit creature patch takes precedence over species defaults.
      final skills = animalSkills[row.getAttribute('idname')];
      if (skills != null && row.getElement('skills') == null) {
        row.children.add(skills.copy());
      }
      creatureTypes.add(CreatureType(this, row.toXmlString()));
    }
  }

  Weapon _builtin(String name) => _builtins.putIfAbsent(
    name,
    () => Weapon(this, weaponTypes[weaponTypeIndex(name)], 1),
  );
  Weapon weaponNone() => _builtin('WEAPON_NONE');
  Weapon weaponMagic() => _builtin('WEAPON_MAGIC');
  Weapon weaponPowers() => _builtin('WEAPON_POWERS');
  Weapon weaponSuit() => _builtin('WEAPON_BATTLESUIT');
  Armor armorNone() =>
      _naked ??= Armor(this, armorTypes[armorTypeIndex('ARMOR_NONE')], 1, 1);

  /// Roll a d6 per three points, then one d3 or d5 for any remainder.
  /// Preserve the order of the first three slots and the original swaps.
  int rollCheck(int skill) {
    final dice = skill ~/ 3;
    final roll = [0, 0, 0];
    final partial = skill.remainder(3);
    for (int i = 0; i <= dice; i++) {
      int current = i < dice
          ? rng.draw(6) + 1
          : partial != 0
          ? rng.draw(partial * 2 + 1) + 1
          : 0;
      if (i < 3) {
        roll[i] = current;
      } else {
        for (int j = 0; j < 3; j++) {
          if (current > roll[j]) {
            final previous = roll[j];
            roll[j] = current;
            current = previous;
          }
        }
      }
    }
    return roll[0] + roll[1] + roll[2];
  }
}
