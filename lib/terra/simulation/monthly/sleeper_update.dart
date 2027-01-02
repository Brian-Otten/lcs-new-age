// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthlySleeperUpdateRules on TerraSimulation {
  Future<void> sleeperEffect(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    if (disbanding != 0) {
      cr.activity.type = ACTIVITY_SLEEPER_LIBERAL;
    }
    int infiltrate = 1;
    switch (cr.activity.type) {
      case ACTIVITY_SLEEPER_LIBERAL:
        await sleeperInfluence(cr, clearformess, canseethings, libpower);
        cr.infiltration = float32(cr.infiltration - 0.0199999996);
      case ACTIVITY_SLEEPER_EMBEZZLE:
        await sleeperEmbezzle(cr, clearformess, canseethings, libpower);
      case ACTIVITY_SLEEPER_STEAL:
        await sleeperSteal(cr, clearformess, canseethings, libpower);
        infiltrate = 0;
      case ACTIVITY_SLEEPER_RECRUIT:
        await sleeperRecruit(cr, clearformess, canseethings, libpower);
      case ACTIVITY_SLEEPER_MARRY:
        await sleeperMarry(cr, clearformess, canseethings, libpower);
      case ACTIVITY_SLEEPER_SPY:
        await sleeperSpy(cr, clearformess, canseethings, libpower);
      case ACTIVITY_SLEEPER_SCANDAL:
        sleeperScandal(cr, clearformess, canseethings, libpower);
      case ACTIVITY_NONE:
      case ACTIVITY_SLEEPER_JOINLCS:
      default:
        break;
    }
    if (infiltrate != 0) {
      cr.infiltration = float32(
        cr.infiltration +
            float32(
              float32(rng.draw(8).toDouble() * 0.00999999977) - 0.0199999996,
            ),
      );
    }
    if (cr.infiltration >= 1.0) {
      cr.infiltration = 1.0;
    }
    if (cr.infiltration <= 0.0) {
      cr.infiltration = 0.0;
    }
  }

  Future<void> sleeperInfluence(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    int power =
        cr.getAttribute(
          ATTRIBUTE_CHARISMA,
          true,
          juiceContext: CampaignRule.juiceSleeperPercent,
        ) +
        cr.getAttribute(
          ATTRIBUTE_HEART,
          true,
          juiceContext: CampaignRule.juiceSleeperPercent,
        ) +
        cr.getAttribute(
          ATTRIBUTE_INTELLIGENCE,
          true,
          juiceContext: CampaignRule.juiceSleeperPercent,
        ) +
        cr.getSkill(SKILL_PERSUASION);
    int i = 0;
    int j = 0;
    int lobbyPower = 0;
    final genrelist = List<int>.filled(19, 0);
    final transferpower = List<int>.filled(38, 0);
    for (i = 0; i < GENRENUM; i++) {
      genrelist[i] = 0;
    }
    for (i = 0; i < VIEWNUM; i++) {
      transferpower[i] = 0;
    }
    // Profession specific skills
    switch (cr.type) {
      case CREATURE_CRITIC_ART:
        power += cr.getSkill(SKILL_WRITING);
        continue fallThrough0To1;
      fallThrough0To1:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
        power += cr.getSkill(SKILL_ART);
      case CREATURE_CRITIC_MUSIC:
        power += cr.getSkill(SKILL_WRITING);
        continue fallThrough0To3;
      fallThrough0To3:
      case CREATURE_MUSICIAN:
        power += cr.getSkill(SKILL_MUSIC);
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
        power += cr.getSkill(SKILL_WRITING);
      case CREATURE_JUDGE_CONSERVATIVE:
        power += cr.getSkill(SKILL_WRITING);
        continue fallThrough0To6;
      fallThrough0To6:
      case CREATURE_LAWYER:
        power += cr.getSkill(SKILL_LAW);
      case CREATURE_SCIENTIST_LABTECH:
      case CREATURE_SCIENTIST_EMINENT:
      case CREATURE_GRADUATESTUDENT:
      case CREATURE_COLLEGESTUDENT:
        power += cr.getSkill(SKILL_SCIENCE);
      case CREATURE_CORPORATE_CEO:
      case CREATURE_CORPORATE_MANAGER:
        power += cr.getSkill(SKILL_BUSINESS);
      case CREATURE_PRIEST:
      case CREATURE_NUN:
        power += cr.getSkill(SKILL_RELIGION);
      case CREATURE_EDUCATOR:
        power += cr.getSkill(SKILL_PSYCHOLOGY);
        continue fallThrough0To11;
      fallThrough0To11:
      case CREATURE_GROOM:
      case CREATURE_BRIDE:
        power += cr.getSkill(SKILL_SEDUCTION);
      case CREATURE_TEACHER:
      case CREATURE_YOGAINSTRUCTOR:
        power += cr.getSkill(SKILL_TEACHING);
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
        power += cr.getSkill(SKILL_POWERS) + cr.getSkill(SKILL_MAGIC);
      case CREATURE_ATHLETE:
      case CREATURE_CHEERLEADER:
        power += cr.getSkill(SKILL_DODGE);
      default:
        break;
    }
    // Lobby power is independent of super-ness for sleepers
    lobbyPower = power;
    adjustLobbyInfluence(cr.type, lobbyPower ~/ 10);
    // Adjust power for super sleepers
    switch (cr.type) {
      case CREATURE_CORPORATE_CEO:
      case CREATURE_POLITICIAN:
      case CREATURE_SCIENTIST_EMINENT:
        power *= 20;
      case CREATURE_DEATHSQUAD:
      case CREATURE_EDUCATOR:
      case CREATURE_MILITARYOFFICER:
        power *= 6;
      case CREATURE_ACTOR:
      case CREATURE_DIRECTOR:
      case CREATURE_GANGUNIT:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
        power *= 4;
      case CREATURE_COLLEGESTUDENT:
        power *= 1;
      default:
        power *= 2;
    }
    power = float32(power.toDouble() * cr.infiltration).truncate();
    switch (cr.type) {
      case CREATURE_RADIOPERSONALITY:
        changePublicOpinion(VIEW_AMRADIO, 1, 1, 100);
        for (int i = 0; i < VIEWNUM - 4; i++) {
          transferpower[i] += power * (100 - attitude[VIEW_AMRADIO]) ~/ 100;
        }
      case CREATURE_NEWSANCHOR:
        changePublicOpinion(VIEW_CABLENEWS, 1, 1, 100);
        for (int i = 0; i < VIEWNUM - 4; i++) {
          transferpower[i] += power * (100 - attitude[VIEW_CABLENEWS]) ~/ 100;
        }
      case CREATURE_PRIEST:
      case CREATURE_NUN:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_PSYCHOLOGIST:
      case CREATURE_MUSICIAN:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_ACTOR:
      case CREATURE_TEACHER:
      case CREATURE_DIRECTOR:
        transferpower[VIEW_WOMEN] += power;
        transferpower[VIEW_SEXUALFREEDOM] += power;
        transferpower[VIEW_CIVILRIGHTS] += power;
        transferpower[VIEW_GAY] += power;
        transferpower[VIEW_FREESPEECH] += power;
        transferpower[VIEW_DRUGS] += power;
        transferpower[VIEW_IMMIGRATION] += power;
        transferpower[VIEW_RELIGION] += power;
        genrelist[GENRE_NOIR]++;
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_HAIRSTYLIST:
        transferpower[VIEW_ATHLETICS] += power;
        transferpower[VIEW_WOMEN] += power;
        transferpower[VIEW_SEXUALFREEDOM] += power;
        genrelist[GENRE_PORNOGRAPHY]++;
      case CREATURE_AMATEURMAGICIAN:
        transferpower[VIEW_RELIGION] += power;
        genrelist[GENRE_FANTASY]++;
      case CREATURE_JUDGE_CONSERVATIVE:
        transferpower[VIEW_JUSTICES] += power;
        transferpower[VIEW_FREESPEECH] += power;
        transferpower[VIEW_INTELLIGENCE] += power;
        continue fallThrough2To6;
      fallThrough2To6:
      case CREATURE_LAWYER:
        transferpower[VIEW_POLICEBEHAVIOR] += power;
        transferpower[VIEW_DEATHPENALTY] += power;
        transferpower[VIEW_GUNCONTROL] += power;
        transferpower[VIEW_DRUGS] += power;
        genrelist[GENRE_DRAMA]++;
      case CREATURE_SCIENTIST_EMINENT:
        transferpower[VIEW_POLLUTION] += power;
        continue fallThrough2To8;
      fallThrough2To8:
      case CREATURE_SCIENTIST_LABTECH:
        transferpower[VIEW_NUCLEARPOWER] += power;
        continue fallThrough2To9;
      fallThrough2To9:
      case CREATURE_GRADUATESTUDENT:
        transferpower[VIEW_ANIMALRESEARCH] += power;
        continue fallThrough2To10;
      fallThrough2To10:
      case CREATURE_COLLEGESTUDENT:
        transferpower[VIEW_GENETICS] += power;
        transferpower[VIEW_BIODIVERSITY] += power;
        genrelist[GENRE_SCIFI]++;
      case CREATURE_CORPORATE_CEO:
        transferpower[VIEW_CEOSALARY] += power;
        continue fallThrough2To12;
      fallThrough2To12:
      case CREATURE_CORPORATE_MANAGER:
        transferpower[VIEW_WOMEN] += power;
        transferpower[VIEW_TAXES] += power;
        transferpower[VIEW_CORPORATECULTURE] += power;
        transferpower[VIEW_SWEATSHOPS] += power;
        transferpower[VIEW_POLLUTION] += power;
        transferpower[VIEW_CIVILRIGHTS] += power;
        transferpower[VIEW_BIODIVERSITY] += power;
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_SPY]++;
      case CREATURE_BANK_MANAGER:
      case CREATURE_LANDLORD:
        transferpower[VIEW_TAXES] += power;
        transferpower[VIEW_CEOSALARY] += power;
        genrelist[GENRE_NOIR]++;
      case CREATURE_OFFICEWORKER:
      case CREATURE_WORKER_SECRETARY:
        transferpower[VIEW_CORPORATECULTURE] += power;
        transferpower[VIEW_SWEATSHOPS] += power;
        genrelist[GENRE_DRAMA]++;
        genrelist[GENRE_PORNOGRAPHY]++;
      case CREATURE_DEATHSQUAD:
        transferpower[VIEW_DEATHPENALTY] += power;
        continue fallThrough2To16;
      fallThrough2To16:
      case CREATURE_SWAT:
      case CREATURE_COP:
      case CREATURE_GANGUNIT:
        transferpower[VIEW_POLICEBEHAVIOR] += power;
        transferpower[VIEW_DRUGS] += power;
        transferpower[VIEW_TORTURE] += power;
        transferpower[VIEW_GUNCONTROL] += power;
        transferpower[VIEW_PRISONS] += power;
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_NOIR]++;
        genrelist[GENRE_WESTERN]++;
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONGUARD:
      case CREATURE_PRISONER:
        transferpower[VIEW_POLICEBEHAVIOR] += power;
        transferpower[VIEW_DEATHPENALTY] += power;
        transferpower[VIEW_DRUGS] += power;
        transferpower[VIEW_TORTURE] += power;
        transferpower[VIEW_PRISONS] += power;
        genrelist[GENRE_DRAMA]++;
        genrelist[GENRE_MARTIALARTS]++;
        genrelist[GENRE_SCIFI]++;
      case CREATURE_SECRET_SERVICE:
        transferpower[VIEW_INTELLIGENCE] += power;
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_SPY]++;
      case CREATURE_AGENT:
        transferpower[VIEW_INTELLIGENCE] += power;
        transferpower[VIEW_TORTURE] += power;
        transferpower[VIEW_PRISONS] += power;
        transferpower[VIEW_FREESPEECH] += power;
        genrelist[GENRE_SPY]++;
        genrelist[GENRE_WAR]++;
      case CREATURE_MERC:
        transferpower[VIEW_GUNCONTROL] += power;
        genrelist[GENRE_WAR]++;
      case CREATURE_SOLDIER:
      case CREATURE_VETERAN:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_MILITARYOFFICER:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER:
        transferpower[VIEW_MILITARY] += power;
        transferpower[VIEW_UNITEDNATIONS] += power;
        transferpower[VIEW_TORTURE] += power;
        transferpower[VIEW_GAY] += power;
        transferpower[VIEW_WOMEN] += power;
        transferpower[VIEW_PATRIOTISM] += power;
        genrelist[GENRE_WAR]++;
      case CREATURE_WORKER_SWEATSHOP:
        transferpower[VIEW_IMMIGRATION] += power;
        transferpower[VIEW_SWEATSHOPS] += power;
        genrelist[GENRE_DRAMA]++;
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_ATHLETE:
      case CREATURE_FOOTBALLCOACH:
      case CREATURE_CHEERLEADER:
        transferpower[VIEW_SEXUALFREEDOM] += power;
        continue fallThrough2To24;
      fallThrough2To24:
      case CREATURE_MARTIALARTIST:
        transferpower[VIEW_ATHLETICS] += power;
        genrelist[GENRE_MARTIALARTS]++;
        genrelist[GENRE_NOIR]++;
      case CREATURE_AMERINDIAN_POLICE:
        transferpower[VIEW_POLICEBEHAVIOR] += power;
        transferpower[VIEW_AMERINDIANS] += power;
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_WESTERN]++;
      case CREATURE_AMERINDIAN_SHAMAN:
        transferpower[VIEW_RELIGION] += power;
        genrelist[GENRE_FANTASY]++;
        genrelist[GENRE_WESTERN]++;
        continue fallThrough2To27;
      fallThrough2To27:
      case CREATURE_AMERINDIAN_CITIZEN:
        transferpower[VIEW_AMERINDIANS] += power;
        genrelist[GENRE_WESTERN]++;
        genrelist[GENRE_DRAMA]++;
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAIDOFHONOR:
        transferpower[VIEW_SEXUALFREEDOM] += power;
        transferpower[VIEW_GAY] += power;
        transferpower[VIEW_WOMEN] += power;
        genrelist[GENRE_ROMANCE]++;
        genrelist[GENRE_PORNOGRAPHY]++;
      case CREATURE_MAFIA_DON:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAFIA_YOYIMBO:
        transferpower[VIEW_ELECTIONS] += power;
        transferpower[VIEW_DRUGS] += power;
        transferpower[VIEW_GUNCONTROL] += power;
        genrelist[GENRE_NOIR]++;
      case CREATURE_TERRAVITAE_SPOUSE:
        transferpower[VIEW_WOMEN] += power;
        genrelist[GENRE_ROMANCE]++;
        genrelist[GENRE_PORNOGRAPHY]++;
        genrelist[GENRE_SPY]++;
        genrelist[GENRE_SUPERHERO]++;
      case CREATURE_TERRAVITAE_STUDENT:
        transferpower[VIEW_ATHLETICS] += power;
        genrelist[GENRE_SPY]++;
        genrelist[GENRE_SCIFI]++;
        genrelist[GENRE_SPACEOPERA]++;
      case CREATURE_MUTANT:
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_SUPERMINION:
        transferpower[VIEW_SUPERHUMANS] += power;
        genrelist[GENRE_SUPERHERO]++;
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_GENETIC:
      case CREATURE_GUARDDOG:
      case CREATURE_BUM:
      case CREATURE_CRACKHEAD:
      case CREATURE_TANK:
      case CREATURE_HIPPIE:
      case CREATURE_WORKER_FACTORY_UNION:
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_TERRAVITAE_AGENT:
      case CREATURE_TERRAVITAE_LEADER:
        return;
      case CREATURE_POLITICIAN:
        {
          final a = rng.draw(VIEWNUM - 6);
          int b = rng.draw(VIEWNUM - 6);
          while (b == a) {
            b = rng.draw(VIEWNUM - 6);
          }
          int c = rng.draw(VIEWNUM - 6);
          while (c == a || c == b) {
            c = rng.draw(VIEWNUM - 6);
          }
          transferpower[a] += power;
          transferpower[b] += power;
          transferpower[c] += power;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_WAR]++;
        }
      case CREATURE_FIREFIGHTER:
        if (laws[LAW_FREESPEECH] == -2) {
          transferpower[VIEW_FREESPEECH] += power;
          genrelist[GENRE_SCIFI]++;
          break;
        }
        continue fallThrough2To36;
      fallThrough2To36:
      default:
        transferpower[rng.draw(transferpower.length)] += power;
    }
    // Transfer the liberal power adjustment to background liberal power
    for (i = 0; i < VIEWNUM; i++) {
      libpower[i] += transferpower[i];
    }
    // Movie time!
    for (i = 0; i < GENRENUM; i++) {
      if (genrelist[i] != 0) {
        for (j = 0; j < VIEWNUM; j++) {
          await checkMovieInspiration(
            libpower[j] ~/ 20,
            i,
            j,
            -1,
            ALIGN_ELITELIBERAL,
            INSPIRATION_SLEEPERADVOCACY,
            cr.id,
            canseethings,
          );
        }
      }
    }
  }

  Future<void> sleeperSpy(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    final homes = findHomelessShelterFor(cr);
    if (rng.draw(100).toDouble() > float32(100.0 * cr.infiltration)) {
      cr.juice += rules.juiceChange(-1);
      if (cr.juice < -2) {
        erase();
        move(6, 1);
        addText("Sleeper ", gameLog);
        addText(cr.name, gameLog);
        addText(" has been caught snooping around.", gameLog);
        gameLog.newline();
        move(8, 1);
        addText("The Liberal is now homeless and jobless...", gameLog);
        gameLog.nextMessage();
        await getKey();
        removeSquadInfo(cr);
        cr.location = homes;
        cr.base = homes;
        cr.dropWeaponsAndClips(null);
        cr.activity.type = ACTIVITY_NONE;
        cr.flag &= ~CREATUREFLAG_SLEEPER;
        if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
          // Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
          for (int i = 0; i.toUnsigned(32) < pool.length; i++) {
            if (pool[i].id == cr.hireId) {
              await checkForSexualCrimes(pool[i], cr, upperF);
            }
          }
        }
      }
      return;
    }
    // Improves juice, as confidence improves
    const ceiling = 100;
    if (cr.juice < ceiling) {
      cr.juice = math.min(ceiling, cr.juice + rules.juiceChange(10));
    }
    locations[cr.base].mapped = true;
    bool pause = false;
    switch (cr.type) {
      case CREATURE_SECRET_SERVICE:
      case CREATURE_AGENT:
      case CREATURE_POLITICIAN:
        // Agents can leak intelligence files to you
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(laws[LAW_PRIVACY] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_SECRETDOCUMENTS")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked secret intelligence files.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("They are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_DEATHSQUAD:
      case CREATURE_SWAT:
      case CREATURE_COP:
      case CREATURE_GANGUNIT:
        // Cops can leak police files to you
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(laws[LAW_POLICEBEHAVIOR] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_POLICERECORDS")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked secret police records.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("They are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_CORPORATE_CEO:
        // Can leak corporate files to you
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(laws[LAW_CORPORATE] + 3) != 0 &&
              cr.type != CREATURE_CORPORATE_CEO) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_CORPFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked secret corporate documents.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("They are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONGUARD:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(laws[LAW_POLICEBEHAVIOR] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_PRISONFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked internal prison records.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("They are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_NEWSANCHOR:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          // More likely to leak these documents the more restrictive
          // free speech is -- because the more free the society, the
          // less any particular action the media takes seems scandalous
          if (rng.draw(laws[LAW_FREESPEECH] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_CABLENEWSFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked proof of systemic Cable News bias.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("The papers are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_RADIOPERSONALITY:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          // More likely to leak these documents the more restrictive
          // free speech is -- because the more free the society, the
          // less any particular action the media takes seems scandalous
          if (rng.draw(laws[LAW_FREESPEECH] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_AMRADIOFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked proof of systemic AM Radio bias.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("The papers are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_SCIENTIST_LABTECH:
      case CREATURE_SCIENTIST_EMINENT:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(laws[LAW_ANIMALRESEARCH] + 3) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_RESEARCHFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked internal animal research reports.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("They are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_JUDGE_CONSERVATIVE:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(5) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_JUDGEFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has leaked proof of corruption in the judiciary.", gameLog);
          gameLog.newline();
          move(7, 1);
          addText("The papers are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_MAFIA_DON:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (rng.draw(5) != 0) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_MAFIAFILES")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(
            " has leaked documents describing crimes by the Mafia.",
            gameLog,
          );
          gameLog.newline();
          move(7, 1);
          addText("The papers are stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
        }
      case CREATURE_CCS_ARCHCONSERVATIVE:
        if (locations[homes].siege.siege == 0 && canseethings != 0) {
          if (ccsExposure >= CCSEXPOSURE_LCSGOTDATA) {
            break;
          }
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_CCS_BACKERLIST")],
            1,
          );
          locations[homes].loot.add(it);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(
            " has leaked a list of the CCS's government backers.",
            gameLog,
          );
          gameLog.newline();
          move(7, 1);
          addText("The disk is stashed at the homeless shelter.", gameLog);
          gameLog.nextMessage();
          pause = true;
          ccsExposure = CCSEXPOSURE_LCSGOTDATA;
        }
    }
    if (pause) {
      await acknowledge(screen.text(6, 9));
    }
  }

  Future<void> sleeperEmbezzle(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    if (rng.draw(100).toDouble() > float32(100.0 * cr.infiltration)) {
      cr.juice += rules.juiceChange(-1);
      if (cr.juice < -2) {
        erase();
        move(6, 1);
        addText("Sleeper ", gameLog);
        addText(cr.name, gameLog);
        addText(" has been arrested while embezzling funds.", gameLog);
        gameLog.nextMessage();
        await getKey();
        cr.crimesSuspected[LAWFLAG_COMMERCE]++;
        removeSquadInfo(cr);
        cr.location = findPoliceStation(cr.workLocation);
        cr.dropWeaponsAndClips(null);
        cr.activity.type = ACTIVITY_NONE;
        cr.flag &= ~CREATUREFLAG_SLEEPER;
        if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
          // Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
          for (int i = 0; i.toUnsigned(32) < pool.length; i++) {
            if (pool[i].id == cr.hireId) {
              await checkForSexualCrimes(pool[i], cr, upperA);
            }
          }
        }
      }
      return;
    }
    // Improves juice, as confidence improves
    const ceiling = 100;
    if (cr.juice < ceiling) {
      cr.juice = math.min(ceiling, cr.juice + rules.juiceChange(10));
    }
    int income = 0;
    switch (cr.type) {
      case CREATURE_CORPORATE_CEO:
        income = float32(50000.0 * cr.infiltration).truncate();
      case CREATURE_SCIENTIST_EMINENT:
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_BANK_MANAGER:
      case CREATURE_POLITICIAN:
        income = float32(5000.0 * cr.infiltration).truncate();
      default:
        income = float32(500.0 * cr.infiltration).truncate();
    }
    ledger.addFunds(income, INCOME_EMBEZZLEMENT);
  }

  Future<void> sleeperSteal(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    if (rng.draw(100).toDouble() > float32(100.0 * cr.infiltration)) {
      cr.juice += rules.juiceChange(-1);
      if (cr.juice < -2) {
        erase();
        move(6, 1);
        addText("Sleeper ", gameLog);
        addText(cr.name, gameLog);
        addText(" has been arrested while stealing things.", gameLog);
        gameLog.nextMessage();
        await getKey();
        cr.crimesSuspected[LAWFLAG_THEFT]++;
        removeSquadInfo(cr);
        cr.location = findPoliceStation(cr.workLocation);
        cr.dropWeaponsAndClips(null);
        cr.activity.type = ACTIVITY_NONE;
        cr.flag &= ~CREATUREFLAG_SLEEPER;
        if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
          // Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
          for (int i = 0; i.toUnsigned(32) < pool.length; i++) {
            if (pool[i].id == cr.hireId) {
              await checkForSexualCrimes(pool[i], cr, upperA);
            }
          }
        }
      }
      return;
    }
    // Improves juice, as confidence improves
    const ceiling = 100;
    if (cr.juice < ceiling) {
      cr.juice = math.min(ceiling, cr.juice + rules.juiceChange(10));
    }
    cr.infiltration = float32(
      cr.infiltration -
          float32(
            float32(rng.draw(10).toDouble() * 0.00999999977) - 0.0199999996,
          ),
    );
    String item = '';
    final shelter = locations[findHomelessShelterFor(cr)];
    int numberOfItems = rng.draw(10) + 1;
    int itemindex = -1;
    int numberofxmlfails = 0;
    while (numberOfItems-- != 0) {
      switch (locations[cr.location].type) {
        case SITE_RESIDENTIAL_TENEMENT:
          if (rng.draw(3) == 0) {
            item = "LOOT_KIDART";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_DIRTYSOCK";
          } else {
            item = "LOOT_FAMILYPHOTO";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_RESIDENTIAL_APARTMENT:
          if (rng.draw(5) == 0) {
            item = "LOOT_CELLPHONE";
          } else if (rng.draw(4) == 0) {
            item = "LOOT_SILVERWARE";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_TRINKET";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_CHEAPJEWELERY";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
          if (rng.draw(10) == 0) {
            item = "LOOT_EXPENSIVEJEWELERY";
          } else if (rng.draw(5) == 0) {
            item = "LOOT_CELLPHONE";
          } else if (rng.draw(4) == 0) {
            item = "LOOT_SILVERWARE";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_PDA";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_CHEAPJEWELERY";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_LABORATORY_COSMETICS:
        case SITE_INDUSTRY_NUCLEAR:
        case SITE_LABORATORY_GENETIC:
          if (rng.draw(5) == 0) {
            item = "LOOT_RESEARCHFILES";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_LABEQUIPMENT";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_COMPUTER";
          } else if (rng.draw(5) == 0) {
            item = "LOOT_PDA";
          } else if (rng.draw(5) == 0) {
            item = "LOOT_CHEMICAL";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_GOVERNMENT_COURTHOUSE:
          if (rng.draw(5) == 0) {
            item = "LOOT_JUDGEFILES";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_CELLPHONE";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_PDA";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_GOVERNMENT_PRISON:
          item = "WEAPON_SHANK";
          itemindex = weaponTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Weapon(this, weaponTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_BUSINESS_BANK:
        case SITE_GOVERNMENT_FIRESTATION:
          if (rng.draw(2) != 0) {
            item = "LOOT_TRINKET";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_INDUSTRY_SWEATSHOP:
          item = "LOOT_FINECLOTH";
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_INDUSTRY_POLLUTER:
          item = "LOOT_CHEMICAL";
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_CORPORATE_HEADQUARTERS:
          if (rng.draw(5) == 0) {
            item = "LOOT_CORPFILES";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_CELLPHONE";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_PDA";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_CORPORATE_HOUSE:
          if (rng.draw(8) == 0) {
            item = "LOOT_TRINKET";
          } else if (rng.draw(7) == 0) {
            item = "LOOT_WATCH";
          } else if (rng.draw(6) == 0) {
            item = "LOOT_PDA";
          } else if (rng.draw(5) == 0) {
            item = "LOOT_CELLPHONE";
          } else if (rng.draw(4) == 0) {
            item = "LOOT_SILVERWARE";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_CHEAPJEWELERY";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_FAMILYPHOTO";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_MEDIA_AMRADIO:
          if (rng.draw(5) == 0) {
            item = "LOOT_AMRADIOFILES";
          } else if (rng.draw(4) == 0) {
            item = "LOOT_MICROPHONE";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_PDA";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_CELLPHONE";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_MEDIA_CABLENEWS:
          if (rng.draw(5) == 0) {
            item = "LOOT_CABLENEWSFILES";
          } else if (rng.draw(4) == 0) {
            item = "LOOT_MICROPHONE";
          } else if (rng.draw(3) == 0) {
            item = "LOOT_PDA";
          } else if (rng.draw(2) == 0) {
            item = "LOOT_CELLPHONE";
          } else {
            item = "LOOT_COMPUTER";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
        case SITE_GOVERNMENT_POLICESTATION:
          if (rng.draw(3) == 0) {
            if (rng.draw(4) == 0) {
              item = "WEAPON_SMG_MP5";
            } else if (rng.draw(3) == 0) {
              item = "WEAPON_SEMIPISTOL_45";
            } else if (rng.draw(2) == 0) {
              item = "WEAPON_SHOTGUN_PUMP";
            } else {
              item = "WEAPON_SEMIRIFLE_AR15";
            }
            itemindex = weaponTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Weapon(this, weaponTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          } else if (rng.draw(2) == 0) {
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                rng.draw(5) == 0) {
              item = "ARMOR_DEATHSQUADBODYARMOR";
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                rng.draw(4) == 0) {
              item = "ARMOR_DEATHSQUADUNIFORM";
            } else if (rng.draw(3) == 0) {
              item = "ARMOR_POLICEUNIFORM";
            } else if (rng.draw(2) == 0) {
              item = "ARMOR_SWATARMOR";
            } else {
              item = "ARMOR_POLICEARMOR";
            }
            itemindex = armorTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Armor(this, armorTypes[itemindex], 1, 1));
            } else {
              numberofxmlfails++;
            }
          } else {
            if (rng.draw(5) == 0) {
              item = "LOOT_POLICERECORDS";
            } else if (rng.draw(3) == 0) {
              item = "LOOT_CELLPHONE";
            } else if (rng.draw(2) == 0) {
              item = "LOOT_PDA";
            } else {
              item = "LOOT_COMPUTER";
            }
            itemindex = lootTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          }
        case SITE_GOVERNMENT_ARMYBASE:
          if (rng.draw(3) == 0) {
            if (rng.draw(3) != 0) {
              item = "WEAPON_AUTORIFLE_M16";
            } else {
              item = "WEAPON_CARBINE_M4";
            }
            itemindex = weaponTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Weapon(this, weaponTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          } else if (rng.draw(2) == 0) {
            item = "ARMOR_ARMYARMOR";
            itemindex = armorTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Armor(this, armorTypes[itemindex], 1, 1));
            } else {
              numberofxmlfails++;
            }
          } else {
            if (rng.draw(5) == 0) {
              item = "LOOT_SECRETDOCUMENTS";
            } else if (rng.draw(3) == 0) {
              item = "LOOT_CELLPHONE";
            } else if (rng.draw(2) == 0) {
              item = "LOOT_CHEMICAL";
            } else {
              item = "LOOT_SILVERWARE";
            }
            itemindex = lootTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          }
        case SITE_GOVERNMENT_WHITE_HOUSE:
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
        case SITE_EVIL_SUPERVILLAIN:
          if (rng.draw(3) == 0) {
            if (rng.draw(4) == 0) {
              item = "WEAPON_SMG_MP5";
            } else if (rng.draw(3) == 0) {
              item = "WEAPON_AUTORIFLE_M16";
            } else if (rng.draw(2) == 0) {
              item = "WEAPON_SHOTGUN_PUMP";
            } else {
              item = "WEAPON_CARBINE_M4";
            }
            itemindex = weaponTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Weapon(this, weaponTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          } else if (rng.draw(2) == 0) {
            item = "ARMOR_BLACKSUIT";
            itemindex = armorTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Armor(this, armorTypes[itemindex], 1, 1));
            } else {
              numberofxmlfails++;
            }
          } else {
            if (rng.draw(5) == 0) {
              item = "LOOT_SECRETDOCUMENTS";
            } else if (rng.draw(3) == 0) {
              item = "LOOT_CELLPHONE";
            } else if (rng.draw(2) == 0) {
              item = "LOOT_PDA";
            } else {
              item = "LOOT_COMPUTER";
            }
            itemindex = lootTypeIndex(item);
            if (itemindex > -1) {
              shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
            } else {
              numberofxmlfails++;
            }
          }
        case SITE_MEDIA_MOVIES:
          switch (rng.draw(5)) {
            case 0:
              item = "LOOT_CELLPHONE";
            case 1:
              item = "LOOT_PDA";
            case 2:
              item = "LOOT_COMPUTER";
            case 3:
              item = "LOOT_MICROPHONE";
            case 4:
              item = "LOOT_WATCH";
          }
          itemindex = lootTypeIndex(item);
          if (itemindex > -1) {
            shelter.loot.add(Loot(this, lootTypes[itemindex], 1));
          } else {
            numberofxmlfails++;
          }
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(6, 1);
    addText("Sleeper ", gameLog);
    addText(cr.name, gameLog);
    addText(" has dropped a package off at the homeless shelter.", gameLog);
    gameLog.nextMessage();
    if (numberofxmlfails > 0) {
      move(8, 1);
      setColor(COLOR_RED, COLOR_BLUE, true, false);
      addText("Items not found in XML files led to ", xmlLog);
      move(9, 1);
      addText(numberofxmlfails, xmlLog);
      addText(" lost stolen items! ", xmlLog);
      move(11, 1);
      setColor(COLOR_RED, COLOR_GREEN, true, false);
      addText(
        "Contact the mod author (or DevTeam if playing the vanilla game) at once!",
        xmlLog,
      );
      xmlLog.nextMessage();
    }
    await getKey();
  }

  void sleeperScandal(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) {
    // Add content here!
    return;
  }

  Future<void> sleeperRecruit(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    if (subordinatesLeft(cr) != 0) {
      await prepareencounter(locations[cr.workLocation].type, 0);
      for (int e = 0; e < 18; e++) {
        if (!encounters[e].exists) {
          break;
        }
        if (encounters[e].workLocation == cr.workLocation || rng.draw(5) == 0) {
          if (encounters[e].align != 1 && rng.draw(5) != 0) {
            continue;
          }
          final recruit = Creature.copy(this, encounters[e]);
          await liberalize(recruit, false);
          recruit.nameCreature();
          recruit.hireId = cr.id;
          if (recruit.infiltration > cr.infiltration) {
            recruit.infiltration = cr.infiltration;
          }
          recruit.flag |= CREATUREFLAG_SLEEPER;
          recruit.location = recruit.base = recruit.workLocation;
          locations[recruit.workLocation].mapped = true;
          locations[recruit.workLocation].hidden = false;
          pool.add(recruit);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has recruited a new ", gameLog);
          addText(recruit.getTypeName(), gameLog);
          addText(".", gameLog);
          gameLog.newline();
          move(8, 1);
          addText(recruit.name, gameLog);
          addText(" looks forward serving the Liberal cause!", gameLog);
          gameLog.nextMessage();
          await acknowledge(
            "${cr.name} recruited ${recruit.name} (${recruit.getTypeName()}) as a sleeper.",
          );
          await seekRecruitSpouse(recruit, 1, 10);
          if (subordinatesLeft(cr) == 0) {
            cr.activity.type = ACTIVITY_NONE;
          }
          statRecruits++;
          break;
        }
      }
    }
    return;
  }

  Future<void> sleeperMarry(
    Creature cr,
    Value<int> clearformess,
    int canseethings,
    List<int> libpower,
  ) async {
    int likesmen = 0;
    int likeswomen = 0;
    int p = 0;
    int isgay = 0;
    int isstraight = 0;
    int isbi = 0;
    if (loveSlavesLeft(cr) != 0) {
      for (p = 0; p.toUnsigned(32) < pool.length; p++) {
        if (cr.hireId == pool[p].id && cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
          if (pool[p].genderLiberal == GENDER_MALE) {
            likesmen = 1;
          } else if (pool[p].genderLiberal == GENDER_FEMALE) {
            likeswomen = 1;
          }
        }
      }
      if (cr.id.remainder(20) == 0) {
        isgay = 1;
      } else if (cr.id.remainder(10) == 0) {
        isbi = 1;
      } else {
        isstraight = 1;
      }
      if (cr.genderLiberal != GENDER_MALE) {
        if (isstraight != 0) {
          likesmen = 1;
        } else if (isgay != 0) {
          likeswomen = 1;
        }
      }
      if (cr.genderLiberal != GENDER_FEMALE) {
        if (isstraight != 0) {
          likeswomen = 1;
        } else if (isgay != 0) {
          likesmen = 1;
        }
      }
      if (isbi != 0) {
        likesmen = 1;
        likeswomen = 1;
      }
      for (int e = 0; e < 6; e++) {
        await prepareencounter(locations[cr.workLocation].type, e);
        if (!encounters[e].exists) {
          break;
        }
        if (encounters[e].workLocation == cr.workLocation || rng.draw(3) == 0) {
          if (encounters[e].align != 1 && rng.draw(6) != 0) {
            continue;
          }
          // Sexual orientation
          if (encounters[e].genderLiberal == GENDER_MALE && likesmen == 0) {
            continue;
          }
          if (encounters[e].genderLiberal == GENDER_FEMALE && likeswomen == 0) {
            continue;
          }
          final spouse = Creature.copy(this, encounters[e]);
          await liberalize(spouse, false);
          spouse.hireId = cr.id;
          spouse.genderLiberal = spouse.genderConservative =
              encounters[e].genderLiberal;
          spouse.nameCreature();
          if (spouse.infiltration > cr.infiltration) {
            spouse.infiltration = cr.infiltration;
          }
          spouse.flag |= CREATUREFLAG_SLEEPER;
          spouse.flag |= CREATUREFLAG_LOVESLAVE;
          spouse.location = spouse.base = spouse.workLocation;
          locations[spouse.workLocation].mapped = true;
          locations[spouse.workLocation].hidden = false;
          pool.add(spouse);
          erase();
          move(6, 1);
          addText("Sleeper ", gameLog);
          addText(cr.name, gameLog);
          addText(" has married a new ", gameLog);
          addText(spouse.getTypeName(), gameLog);
          addText(".", gameLog);
          gameLog.newline();
          move(8, 1);
          addText(spouse.name, gameLog);
          addText(" looks forward serving the Liberal cause!", gameLog);
          gameLog.nextMessage();
          await acknowledge(
            "${cr.name} married ${spouse.name}, a new sleeper.",
          );
          await checkMovieInspiration(
            checkDateForMovieProbability(cr, spouse, 1),
            await getDatingMovieGenre(1, 3, true, true, cr, spouse),
            await getMovieViewForCreature(cr),
            await getMovieViewForCreature(spouse),
            ALIGN_ELITELIBERAL,
            INSPIRATION_DATING,
            -1,
            canseethings,
          );
          await seekRecruitSpouse(spouse, 1, 10);
          if (loveSlavesLeft(cr) == 0) {
            cr.activity.type = ACTIVITY_NONE;
          }
          statRecruits++;
          break;
        }
      }
    }
    return;
  }
}
