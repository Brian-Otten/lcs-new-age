// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// Terra Vitae 3.0.2 save format. Structure packing and field widths below
/// also cover the original 32-bit files and the previous browser release.
extension _CampaignStorage on TerraSimulation {
  Future<void> saveGame(String name) async {
    final io = _Archive.write();
    _campaign(io);
    _replace(name, io.bytes);
    await checkpoint();
  }

  int loadGame() {
    final file = _files['saveTV3.0.dat'];
    if (file == null) return 0;
    _campaign(_Archive.read(file));
    return 1;
  }

  void _campaign(_Archive io) {
    if (io.i32(version) != version) {
      throw const FormatException(
        'This campaign needs a different version of Terra Vitae.',
      );
    }
    // Restore the stream before constructing any objects. Constructors
    // such as Recruitment consume draws even when loading existing people.
    io.ints(rng.words, unsigned: true);
    mode = io.i16(mode);
    winCondition = io.i16(winCondition);
    fieldSkillRate = io.i16(fieldSkillRate);
    movieFrequency = io.i16(movieFrequency);
    movieDetails = io.i16(movieDetails);
    day = io.i32(day);
    month = io.i32(month);
    year = io.i32(year);
    if (io.reading &&
        (year < 2009 ||
            year > 9999 ||
            month < 1 ||
            month > 12 ||
            day < 1 ||
            day > monthDay())) {
      throw const FormatException(
        'Invalid campaign date. Restore a verified backup.',
      );
    }
    execTerm = io.i16(execTerm);
    presParty = io.i16(presParty);
    amendNum = io.i32(amendNum);
    multipleCityMode = io.flag(multipleCityMode);
    termLimits = io.flag(termLimits);
    reaganified = io.flag(reaganified);
    stalinized = io.flag(stalinized);
    deagle = io.flag(deagle);
    m249 = io.flag(m249);
    noTermLimit = io.flag(noTermLimit);
    noCourtPurge = io.flag(noCourtPurge);
    stalinMode = io.flag(stalinMode);
    statRecruits = io.i32(statRecruits);
    statDead = io.i32(statDead);
    statKills = io.i32(statKills);
    statKidnappings = io.i32(statKidnappings);
    statBuys = io.i32(statBuys);
    statBurns = io.i32(statBurns);
    endGameState = io.i8(endGameState);
    ccsExposure = io.i8(ccsExposure);
    ccsKills = io.i8(ccsKills);
    necState = io.i8(necState);
    // The historic file stores SKILLNUM bytes from an array of 32-bit
    // counters. Widening the block would shift the rest of every 40705 save.
    for (int i = 0; i < SKILLNUM ~/ 4; i++) {
      necDefeats[i] = io.i32(necDefeats[i]);
    }
    final last = io.i16(necDefeats[SKILLNUM ~/ 4]);
    if (io.reading) necDefeats[SKILLNUM ~/ 4] = last & 0xffff;
    terraVitaeHealth = io.i32(terraVitaeHealth);
    terraVitaeJuice = io.i32(terraVitaeJuice);
    wildernessHealth = io.i32(wildernessHealth);
    vivianPinesSpawned = io.i32(vivianPinesSpawned);
    io.ints(supervillainsexposed);
    nextVehicleId = io.i32(nextVehicleId);
    curCreatureId = io.i32(curCreatureId);
    nextSquadId = io.i32(nextSquadId);
    policeHeat = io.i32(policeHeat);
    offendedCorps = io.i32(offendedCorps);
    offendedCia = io.i32(offendedCia);
    offendedAmradio = io.i32(offendedAmradio);
    offendedCablenews = io.i32(offendedCablenews);
    offendedFiremen = io.i32(offendedFiremen);
    offendedChurch = io.i32(offendedChurch);
    offendedSuperheroes = io.i32(offendedSuperheroes);
    offendedSupercriminals = io.i32(offendedSupercriminals);
    offendedMafia = io.i32(offendedMafia);
    offendedGangs = io.i32(offendedGangs);
    offendedTerravitae = io.i32(offendedTerravitae);
    offendedMurderers = io.i32(offendedMurderers);
    contractedGangs = io.i32(contractedGangs);
    contractedMafia = io.i32(contractedMafia);
    contractedIca = io.i32(contractedIca);
    engenderedTerravitae = io.i32(engenderedTerravitae);
    corpsVersusTv = io.i32(corpsVersusTv);
    io.ints(attorneySeed, unsigned: true);
    io.text(localCityName, 80);
    lcsCherryBusted = io.i8(lcsCherryBusted);
    ccsCherryBusted = io.i8(ccsCherryBusted);
    io.text(slogan, 80);
    ledger.funds = io.i32(ledger.funds);
    io.ints(ledger.income);
    io.ints(ledger.expense);
    ledger.totalIncome = io.i32(ledger.totalIncome);
    ledger.totalExpense = io.i32(ledger.totalExpense);
    io.ints(ledger.dailyIncome);
    io.ints(ledger.dailyExpense);
    partyStatus = io.i16(partyStatus);
    for (final table in [attitude, laws, house, senate, court]) {
      io.ints(table, width: 2);
    }
    for (final name in courtName) {
      io.text(name, 80);
    }
    io.ints(executive, width: 1);
    for (final name in execName) {
      io.text(name, 80);
    }
    io.text(oldPresidentName, 80);

    io.records(locations, () => Location(this), (site) => _location(io, site));
    io.xmlList(
      vehicles,
      (record) => Vehicle.fromXml(this, record),
      (v) => v.showXml(),
    );
    _people(io);
    io.ints(publicInterest, width: 2);
    io.ints(backgroundLiberalInfluence);
    encounterWarnings = io.flag(encounterWarnings);
    final enabled = io.flag(music.isEnabled());
    if (io.reading) music.enableIf(enabled);
    io.records(children, Child.new, (child) {
      child.sire = io.i32(child.sire);
      child.bearer = io.i32(child.bearer);
      child.gestation = io.i32(child.gestation);
      child.birthdayDay = io.i32(child.birthdayDay);
      child.birthdayMonth = io.i32(child.birthdayMonth);
      child.age = io.i32(child.age);
      io.ints(child.naturalattributes);
    });
    _culture(io);
    _civilWar(io);
    _extensions(io);
    if (io.reading) {
      // A load can run more than once. Empty the animal's equipment slots
      // into one real inventory so a later save cannot duplicate the items.
      for (final animal in pool.where((p) => p.isAnimal)) {
        final team = squads.where((s) => s.squad.contains(animal)).firstOrNull;
        final base = [
          animal.base,
          animal.location,
        ].where((id) => id >= 0 && id < locations.length).firstOrNull;
        final loot =
            team?.loot ??
            (base == null ? locations.firstOrNull?.loot : locations[base].loot);
        if (loot != null) animal.dropWeaponsAndClips(loot);
      }
      vehicles.removeWhere(
        (vehicle) => vehicleTypeIndex(vehicle.vtypeidname()) < 0,
      );
    }
  }

  // Optional trailers follow the original armies. Never infer the rules of
  // a restored game from the current title screen preferences.
  void _extensions(_Archive io) {
    const mission = 0x3143454e; // NEC1
    const gameplay = 0x314c5552; // RUL1
    if (!io.reading) {
      const split = SKILLNUM ~/ 4;
      if (necDefeats[split] >> 16 != 0 ||
          necDefeats.skip(split + 1).any((n) => n != 0)) {
        io.i32(mission);
        _missionProgress(io);
      }
      final values = rules.saved;
      if (values.isNotEmpty) {
        io.i32(gameplay);
        io.writeString(jsonEncode(values));
      }
      return;
    }
    rules = CampaignRules();
    if (io.remaining == 0) return;
    var marker = io.i32();
    if (marker == mission) {
      _missionProgress(io);
      if (io.remaining == 0) return;
      marker = io.i32();
    }
    if (marker != gameplay || io.remaining > 4096) {
      throw const FormatException('Unknown campaign extension.');
    }
    final values = jsonDecode(io.readString('rules'));
    if (io.remaining != 0 || values is! Map<String, dynamic>) {
      throw const FormatException('Invalid campaign rules.');
    }
    // Update 2 could store this override alongside still-active rules.
    if (values.containsKey('juiceRewardCap')) {
      final old = values.remove('juiceRewardCap');
      if (old is! int || old < -1 || old > 1000) {
        throw const FormatException(
          'Invalid campaign rule for the legacy Juice limit.',
        );
      }
    }
    final valid = {
      for (final r in CampaignRule.values)
        if (r.persistent) r.id: r,
    };
    for (final entry in values.entries) {
      if (valid[entry.key]?.accepts(entry.value) != true) {
        throw const FormatException('Unknown or invalid campaign rule.');
      }
    }
    rules = CampaignRules(values.cast<String, int>());
  }

  // The legacy 40705 header ends halfway through the ninth counter. Older
  // readers stop after the armies. Append only the missing part, and only
  // when necessary, so ordinary saves still match the original byte for byte.
  void _missionProgress(_Archive io) {
    const split = SKILLNUM ~/ 4;
    if (io.reading) {
      if (io.remaining < (SKILLNUM - split) * 4) {
        throw const FormatException('Invalid secret mission progress.');
      }
      final high = io.i32();
      if (high < 0 || high > 0x7fff) {
        throw const FormatException('Invalid secret mission count.');
      }
      necDefeats[split] |= high << 16;
    } else {
      io.i32(necDefeats[split] >> 16);
    }
    for (var i = split + 1; i < SKILLNUM; i++) {
      necDefeats[i] = io.i32(necDefeats[i]);
      if (necDefeats[i] < 0) {
        throw const FormatException('Invalid secret mission count.');
      }
    }
  }

  void _inventory(_Archive io, List<Item> items) {
    if (!io.reading) consolidateLoot(items);
    io.xmlList(
      items,
      (text) =>
          createItem(text) ??
          (throw const FormatException('Unknown item in saved inventory.')),
      (item) => item.showXml(),
    );
    if (io.reading) {
      items.removeWhere((item) {
        final id = item.getItemtypename();
        return switch (item) {
          Loot() => lootTypeIndex(id) < 0,
          Clip() => clipTypeIndex(id) < 0,
          Weapon() => weaponTypeIndex(id) < 0,
          Armor() => armorTypeIndex(id) < 0,
          _ => false,
        };
      });
      consolidateLoot(items);
    }
  }

  void _location(_Archive io, Location site) {
    _inventory(io, site.loot);
    io.records(site.changes, SiteChange.new, (change) {
      change.x = io.i8(change.x);
      change.y = io.i8(change.y);
      change.z = io.i8(change.z);
      io.pad(1);
      change.flag = io.i32(change.flag);
    });
    io.text(site.name, 40);
    io.text(site.shortname, 20, terminate: true);
    site.type = io.i8(site.type);
    site.city = io.i32(site.city);
    site.area = io.i32(site.area);
    site.parent = io.i32(site.parent);
    site.id = io.i32(site.id);
    site.renting = io.i32(site.renting);
    site.newrental = io.i8(site.newrental);
    site.needcar = io.i8(site.needcar);
    site.closed = io.i32(site.closed);
    site.hidden = io.flag(site.hidden);
    site.mapped = io.flag(site.mapped);
    site.upgradable = io.flag(site.upgradable);
    site.highsecurity = io.i32(site.highsecurity);
    _siege(io, site.siege);
    site.heat = io.i32(site.heat);
    site.heatProtection = io.i32(site.heatProtection);
    site.compoundWalls = io.i32(site.compoundWalls);
    site.compoundStores = io.i32(site.compoundStores);
    site.frontBusiness = io.i8(site.frontBusiness);
    site.armyController = io.i32(site.armyController);
    io.text(site.frontName, 40);
    io.text(site.frontShortname, 20);
    site.haveflag = io.flag(site.haveflag);
    io.ints(site.mapSeed, unsigned: true);
    if (io.reading) _restoreLabel(site);
  }

  // Older saves could have a residence label extending over the following
  // type and city bytes. Repair only exact prefixes of the two known forms.
  void _restoreLabel(Location site) {
    if (!site.name.bytes.contains(0)) {
      throw const FormatException('Invalid location name in campaign.');
    }
    final full = site.name.toString();
    final stored = site.shortname.toString();
    final overflow = stored.length >= 20;
    for (final (suffix, abbr, type) in const [
      (' Condominiums', ' Condos', SITE_RESIDENTIAL_APARTMENT_UPSCALE),
      (' Apartments', ' Apts', SITE_RESIDENTIAL_APARTMENT),
    ]) {
      if (!full.endsWith(suffix) || full.length <= suffix.length) continue;
      final label = full.substring(0, full.length - suffix.length) + abbr;
      if (label.length < 20 || label.length >= 40) continue;
      if (stored != label.substring(0, overflow ? 20 : 19)) continue;
      final legacyType = label.length == 20 ? 0 : label.codeUnitAt(20);
      if (site.type != type && (!overflow || site.type != legacyType)) continue;
      if (overflow &&
          label.length >= 24 &&
          site.parent >= 0 &&
          site.parent < locations.length &&
          (site.city & 255) == 0) {
        site.city = locations[site.parent].city;
      }
      site.type = type;
      site.shortname.setText(label);
      return;
    }
    if (site.type < 0 || site.type >= SITENUM || overflow) {
      throw const FormatException(
        'Invalid location type or short name in campaign.',
      );
    }
  }

  void _siege(_Archive io, Siege s) {
    s.siege = io.i8(s.siege);
    io.pad(3);
    s.orgID = io.i32(s.orgID);
    s.siegetype = io.i16(s.siegetype);
    s.underattack = io.i8(s.underattack);
    io.pad(1);
    s.attacktime = io.i32(s.attacktime);
    s.kills = io.i16(s.kills);
    s.tanks = io.i16(s.tanks);
    s.escalationstate = io.i16(s.escalationstate);
    s.lightsOff = io.i8(s.lightsOff);
    s.camerasOff = io.i8(s.camerasOff);
    s.timeuntillocated = io.i16(s.timeuntillocated);
    s.timeuntilcorps = io.i16(s.timeuntilcorps);
    s.timeuntilcia = io.i16(s.timeuntilcia);
    s.timeuntilccs = io.i16(s.timeuntilccs);
    s.timeuntilfiremen = io.i16(s.timeuntilfiremen);
    s.timeuntilsuperheroes = io.i16(s.timeuntilsuperheroes);
    s.timeuntilsupercriminals = io.i16(s.timeuntilsupercriminals);
    s.timeuntilsupervillains = io.i16(s.timeuntilsupervillains);
    s.supervillaintypeattacking = io.i16(s.supervillaintypeattacking);
    s.timeuntilmafia = io.i16(s.timeuntilmafia);
    s.timeuntilgangs = io.i16(s.timeuntilgangs);
    s.timeuntilterravitae = io.i16(s.timeuntilterravitae);
    s.timeuntilassassins = io.i16(s.timeuntilassassins);
    s.timeuntilmurderers = io.i16(s.timeuntilmurderers);
    s.timeuntilsportsteams = io.i16(s.timeuntilsportsteams);
    s.timeuntilrevolutionaries = io.i16(s.timeuntilrevolutionaries);
  }

  void _people(_Archive io) {
    final size = io.count(pool.length);
    final first = <int, Creature>{};
    final last = <int, Creature>{};
    for (int i = 0; i < size; i++) {
      final Creature person;
      if (io.reading) {
        person = Creature.fromXml(this, io.readXml());
        pool.add(person);
        first.putIfAbsent(person.id, () => person);
        last[person.id] = person;
      } else {
        person = pool[i];
        io.writeXml(person.showXml());
      }
      if (person.align == -1 && person.alive) {
        final info = person.activity.interrogation ??= Interrogation();
        if (io.reading) {
          person.activity.arg = 0; // Historic pointer, never a portable ID.
        }
        for (int j = 0; j < info.techniques.length; j++) {
          info.techniques[j] = io.flag(info.techniques[j]);
        }
        info.druguse = io.i32(info.druguse);
        final count = io.count(info.rapport.length);
        if (io.reading) {
          for (int j = 0; j < count; j++) {
            final id = io.i32();
            info.rapport[id] = io.f32();
          }
        } else {
          for (final entry in info.rapport.entries) {
            io.i32(entry.key);
            io.f32(entry.value);
          }
        }
      }
    }
    if (io.reading) {
      uniqueCreatures = UniqueCreatures.fromXml(this, io.readXml());
    } else {
      io.writeXml(uniqueCreatures.showXml());
    }
    // Historical duplicate IDs use the last match for squad membership
    // and the first match for a story's subject. Both refer to the pool.
    io.records(squads, Squad.new, (team) {
      io.text(team.name, 40);
      team.activity.type = io.i32(team.activity.type);
      team.activity.arg = io.i32(team.activity.arg);
      team.activity.arg2 = io.i32(team.activity.arg2);
      team.id = io.i32(team.id);
      for (int i = 0; i < team.squad.length; i++) {
        if (io.flag(team.squad[i] != null)) {
          final id = io.i32(team.squad[i]?.id ?? 0);
          if (io.reading) team.squad[i] = last[id];
        }
      }
      _inventory(io, team.loot);
    });
    if (io.flag(activeSquad != null)) {
      final id = io.i32(activeSquad?.id ?? 0);
      if (io.reading) {
        activeSquad = squads.where((team) => team.id == id).firstOrNull;
      }
    }
    io.records(dates, DatingSession.new, (meeting) {
      meeting.macId = io.i32(meeting.macId);
      meeting.timeleft = io.i16(meeting.timeleft);
      meeting.city = io.i32(meeting.city);
      io.xmlList(
        meeting.date,
        (record) => Creature.fromXml(this, record),
        (person) => person.showXml(),
      );
    });
    io.records(recruits, () => Recruitment(this), (entry) {
      entry.recruiterId = io.i32(entry.recruiterId);
      entry.timeleft = io.i16(entry.timeleft);
      entry.level = io.i8(entry.level);
      entry.eagerness1 = io.i8(entry.eagerness1);
      entry.task = io.i8(entry.task);
      if (io.reading) {
        entry.recruit = Creature.fromXml(this, io.readXml());
      } else {
        io.writeXml(entry.recruit!.showXml());
      }
    });
    io.records(newsStories, NewsStory.new, (story) {
      story.type = io.i16(story.type);
      story.view = io.i16(story.view);
      story.politicsLevel = io.i32(story.politicsLevel);
      story.violenceLevel = io.i32(story.violenceLevel);
      story.godeeplong = io.i16(story.godeeplong);
      story.loc = io.i32(story.loc);
      story.priority = io.i32(story.priority);
      story.page = io.i32(story.page);
      story.guardianpage = io.i32(story.guardianpage);
      story.positive = io.i8(story.positive);
      story.siegetype = io.i16(story.siegetype);
      story.deathType = io.i32(story.deathType);
      story.leadersex = io.i32(story.leadersex);
      io.text(story.leaderName, 100);
      io.text(story.attackerArmyName, 100);
      io.text(story.defenderArmyName, 100);
      if (io.reading && story.type == NEWSSTORY_CIVILWAR_BATTLE) {
        // Old, unpublished battles had no priority or page assigned yet.
        story.view = story.godeeplong = story.siegetype = 0;
        story.priority = story.page = story.guardianpage = 0;
        story.deathType = story.leadersex = 0;
        clearValues(story.leaderName);
        for (final name in [story.attackerArmyName, story.defenderArmyName]) {
          name.bytes.fillRange(name.length, name.bytes.length, 0);
        }
      }
      if (io.flag(story.cr != null)) {
        final id = io.i32(story.cr?.id ?? 0);
        if (io.reading) story.cr = first[id];
      }
      final count = io.count(story.crime.length);
      if (io.reading) story.crime = List<int>.filled(count, 0, growable: true);
      io.ints(story.crime);
    });
  }

  void _culture(_Archive io) {
    io.records(films, Movie.new, (film) {
      film.identifier = io.i32(film.identifier);
      film.releasestage = io.i32(film.releasestage);
      film.genre = io.i32(film.genre);
      film.protagonistview = io.i32(film.protagonistview);
      film.antagonistview = io.i32(film.antagonistview);
      film.initialpublicopinion = io.i32(film.initialpublicopinion);
      film.inspirationalignment = io.i32(film.inspirationalignment);
      film.liberalscriptediting = io.i32(film.liberalscriptediting);
      film.directorid = io.i32(film.directorid);
      film.leadid = io.i32(film.leadid);
      film.budget = io.i32(film.budget);
      film.impactalignment = io.i32(film.impactalignment);
      film.impactquality = io.i32(film.impactquality);
      io.text(film.originDescription, 200);
    });
    io.records(movieActors, MovieCharacter.new, (actor) {
      io.text(actor.name, 40, trim: true);
      actor.alignment = io.i32(actor.alignment);
      actor.issue = io.i32(actor.issue);
      actor.gender = io.i32(actor.gender);
      actor.alive = io.i32(actor.alive);
      actor.preferredrole = io.i32(actor.preferredrole);
      actor.genre = io.i32(actor.genre);
      actor.lover = io.i32(actor.lover);
    });
    io.records(lobbies, Lobby.new, (lobby) {
      io.text(lobby.lobbyName, 40);
      io.ints(lobby.lobbyCreatures);
      io.ints(lobby.lobbyLocations);
      io.ints(lobby.lobbyLaws);
      lobby.spectrum = io.i32(lobby.spectrum);
      lobby.alignmentMaxLiberal = io.i32(lobby.alignmentMaxLiberal);
      lobby.alignmentMaxConservative = io.i32(lobby.alignmentMaxConservative);
      lobby.alignmentCurrent = io.i32(lobby.alignmentCurrent);
      lobby.influence = io.i32(lobby.influence);
    });
  }

  void _civilWar(_Archive io) {
    globalDifficultyCounter = io.i32(globalDifficultyCounter);
    civilwarcherry = io.i32(civilwarcherry);
    globalViolenceCounter = io.i32(globalViolenceCounter);
    globalViolenceThreshold = io.i32(globalViolenceThreshold);
    io.records(revolutionaryArmies, RevolutionaryArmy.new, (army) {
      io.text(army.name, 40);
      io.ints(army.laws);
      io.ints(army.creatures);
      io.ints(army.movieViews);
      io.ints(army.missionSkills);
      io.records(army.lobbies, ArmyLobbyUse.new, (use) {
        use.lobbyid = io.i32(use.lobbyid);
        use.direction = io.i32(use.direction);
      });
      if (io.reading &&
          !army.lobbies.every(validArmyLobby) &&
          !recoverArmyLobbies(army)) {
        throw const FormatException(
          'Cannot recover army lobbies. Restore the matching army data.',
        );
      }
      army.lcsAlignment = io.i32(army.lcsAlignment);
      army.ccsAlignment = io.i32(army.ccsAlignment);
      army.churchAlignment = io.i32(army.churchAlignment);
      army.ciaAlignment = io.i32(army.ciaAlignment);
      army.corpAlignment = io.i32(army.corpAlignment);
      army.firemenAlignment = io.i32(army.firemenAlignment);
      army.gangAlignment = io.i32(army.gangAlignment);
      army.amradioAlignment = io.i32(army.amradioAlignment);
      army.cablenewsAlignment = io.i32(army.cablenewsAlignment);
      army.icaAlignment = io.i32(army.icaAlignment);
      army.mafiaAlignment = io.i32(army.mafiaAlignment);
      army.policeAlignment = io.i32(army.policeAlignment);
      army.deathsquadAlignment = io.i32(army.deathsquadAlignment);
      army.superheroAlignment = io.i32(army.superheroAlignment);
      army.supercrookAlignment = io.i32(army.supercrookAlignment);
      army.supervillainAlignment = io.i32(army.supervillainAlignment);
      army.sportsteamAlignment = io.i32(army.sportsteamAlignment);
      army.tvAlignment = io.i32(army.tvAlignment);
      army.murdererAlignment = io.i32(army.murdererAlignment);
      army.strength = io.i32(army.strength);
      army.mapcoverage = io.i32(army.mapcoverage);
    });
  }
}
