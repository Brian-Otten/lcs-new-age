// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesStealthRules on TerraSimulation {
  Future<void> noticeCheck(int exclude, int difficulty) async {
    if (siteAlarm != 0) {
      return;
    }
    int sneak = 0;
    int topi = 0;
    for (int i = 0; i < 6; ++i) {
      if (activeSquad!.squad[i] != null &&
          activeSquad!.squad[i]!.getSkill(SKILL_STEALTH) > sneak) {
        sneak = activeSquad!.squad[i]!.getSkill(SKILL_STEALTH);
        topi = i;
      }
    }
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].name.toString().compareTo("Prisoner") == 0 ||
          e == exclude ||
          !encounters[e].exists ||
          activeSquad!.squad[topi]!.skillCheck(SKILL_STEALTH, difficulty)) {
        continue;
      } else {
        clearMessageArea(true);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(16, 1);
        addText(encounters[e].name, gameLog);
        addText(" observes your Liberal activity ", gameLog);
        move(17, 1);
        if (encounters[e].align == ALIGN_CONSERVATIVE) {
          addText("and lets forth a piercing Conservative alarm cry!", gameLog);
        } else {
          addText("and shouts for help!", gameLog);
        }
        gameLog.newline();
        siteAlarm = 1;
        await getKey();
        break;
      }
    }
  }

  Future<int> alienationCheck(int mistake) async {
    if (locations[curSite].siege.siege != 0) {
      return 0;
    }
    int alienate = 0;
    int alienatebig = 0;
    final oldsitealienate = siteAlienate;
    final noticer = <int>[];
    for (int e = 0; e < ENCMAX; e++) {
      // ...but Prisoners are now spawned with a variety of creature
      // types, so we'll go by name instead
      if (encounters[e].name.toString().compareTo("Prisoner") == 0) {
        continue;
      }
      if (encounters[e].exists &&
          encounters[e].alive &&
          (encounters[e].align == 0 ||
              encounters[e].align == 1 && mistake != 0)) {
        noticer.add(e);
      }
    }
    if (noticer.isNotEmpty) {
      int n = 0;
      int an = 0;
      do {
        an = rng.draw(noticer.length);
        n = noticer[an];
        noticer.removeAt(an);
        if (encounters[n].align == 1) {
          alienatebig = 1;
        } else {
          alienate = 1;
        }
      } while (noticer.isNotEmpty);
      if (alienatebig != 0) {
        siteAlienate = 2;
      }
      if (alienate != 0 && siteAlienate != 2) {
        siteAlienate = 1;
      }
      if (oldsitealienate < siteAlienate) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(16, 1);
        if (siteAlienate == 1) {
          addText("We've alienated the masses here!              ", gameLog);
        } else {
          addText(
            "We've alienated absolutely everyone here!               ",
            gameLog,
          );
        }
        gameLog.newline();
        move(17, 1);
        addText("                                                        ");
        siteAlarm = 1;
        for (int i = 0; i < ENCMAX; i++) {
          if (encounters[i].exists &&
              encounters[i].align != ALIGN_CONSERVATIVE) {
            if (encounters[i].align == ALIGN_MODERATE || alienatebig != 0) {
              conservatise(encounters[i]);
            }
          }
        }
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        await getKey();
      }
    }
    return alienate;
  }

  Future<void> disguiseCheck(int timer) async {
    const List<String> blewStealthCheck = <String>[
      " coughs.",
      " accidentally mumbles the slogan.",
      " paces uneasily.",
      " stares at the Conservatives.",
      " laughs nervously.",
    ];
    int weapon = 0;
    final partysize = squadSize(activeSquad);
    int blewIt = -1;
    bool forcecheck = false;
    bool spotted = false;
    // Only start to penalize the player's disguise/stealth checks after the first turn.
    timer--;
    for (int i = 0; i < 6; i++) {
      if (activeSquad!.squad[i] == null) {
        break;
      }
      if (activeSquad!.squad[i]!.isNaked() &&
          activeSquad!.squad[i]!.animalGloss != ANIMALGLOSS_ANIMAL) {
        forcecheck = true;
      }
      if (activeSquad!.squad[i]!.isIndecent()) {
        forcecheck = true;
      }
      final thisweapon = weaponCheck(activeSquad!.squad[i]!, false);
      if (thisweapon > weapon) {
        weapon = thisweapon;
      }
    }
    // Nothing suspicious going on here
    if (siteAlarmTimer == -1 && weapon < 1 && !forcecheck) {
      if (disguiseSite(locations[curSite].type) == 0 &&
          levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED == 0) {
        return;
      }
    }
    int noticed = 0;
    final noticer = <int>[];
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].type == CREATURE_PRISONER) {
        continue;
      }
      if (encounters[e].exists &&
          encounters[e].alive &&
          encounters[e].enemy()) {
        noticer.add(e);
      }
    }
    if (noticer.isNotEmpty) {
      int n = 0;
      int an = 0;
      do {
        an = rng.draw(noticer.length);
        n = noticer[an];
        noticer.removeAt(an);
        int stealthDifficulty = 0;
        int disguiseDifficulty = 0;
        // Determine difficulty based on enemy type
        switch (encounters[n].type) {
          case CREATURE_SWAT:
          case CREATURE_COP:
          case CREATURE_GANGUNIT:
          case CREATURE_DEATHSQUAD:
            stealthDifficulty = DIFFICULTY_EASY;
            disguiseDifficulty = DIFFICULTY_EASY;
          case CREATURE_PRISONGUARD:
          case CREATURE_BOUNCER:
          case CREATURE_SECURITYGUARD:
            stealthDifficulty = DIFFICULTY_AVERAGE;
            disguiseDifficulty = DIFFICULTY_EASY;
          case CREATURE_AGENT:
          case CREATURE_TERRAVITAE_AGENT:
            stealthDifficulty = DIFFICULTY_AVERAGE;
            disguiseDifficulty = DIFFICULTY_AVERAGE;
          case CREATURE_NEWSANCHOR:
          case CREATURE_RADIOPERSONALITY:
          case CREATURE_CORPORATE_CEO:
          case CREATURE_JUDGE_CONSERVATIVE:
          case CREATURE_CCS_ARCHCONSERVATIVE:
          case CREATURE_SCIENTIST_EMINENT:
            stealthDifficulty = DIFFICULTY_EASY;
            disguiseDifficulty = DIFFICULTY_HARD;
          case CREATURE_GUARDDOG:
            stealthDifficulty = DIFFICULTY_HEROIC;
            disguiseDifficulty = DIFFICULTY_AVERAGE;
          case CREATURE_SECRET_SERVICE:
            stealthDifficulty = DIFFICULTY_FORMIDABLE;
            disguiseDifficulty = DIFFICULTY_FORMIDABLE;
          case CREATURE_TERRAVITAE_LEADER:
            stealthDifficulty = DIFFICULTY_FORMIDABLE;
            disguiseDifficulty = DIFFICULTY_HEROIC;
          default:
            stealthDifficulty = DIFFICULTY_VERYEASY;
            disguiseDifficulty = DIFFICULTY_VERYEASY;
        }
        // Increase difficulty if Conservatives suspicious...
        if (siteAlarmTimer == 1) {
          stealthDifficulty += 6;
          disguiseDifficulty += 6;
        } else if (siteAlarmTimer > 1) {
          stealthDifficulty += 3;
          disguiseDifficulty += 3;
        }
        // Sneaking with a party is hard
        stealthDifficulty +=
            rules[CampaignRule.enemyStealth] + (partysize - 1) * 3;
        disguiseDifficulty += rules[CampaignRule.enemyDisguise];
        // Make the attempt!
        for (int i = 0; i < 6; i++) {
          if (activeSquad!.squad[i] == null) {
            break;
          }
          // Try to sneak.
          if (!spotted) {
            int result = activeSquad!.squad[i]!.skillRoll(SKILL_STEALTH);
            result -= timer;
            if (fieldSkillRate == FIELDSKILLRATE_HARD &&
                result + 1 == stealthDifficulty) {
              activeSquad!.squad[i]!.train(SKILL_STEALTH, 10, 99);
            }
            if (result < stealthDifficulty) {
              spotted = true;
            }
          }
          // Spotted! Act casual.
          if (spotted) {
            // Scary weapons are not very casual.
            if (weaponCheck(activeSquad!.squad[i]!, false) == 2) {
              noticed = 1;
              break;
            } else {
              int result = activeSquad!.squad[i]!.skillRoll(SKILL_DISGUISE);
              result -= timer;
              if (fieldSkillRate == FIELDSKILLRATE_HARD &&
                  result + 1 == disguiseDifficulty) {
                activeSquad!.squad[i]!.train(SKILL_DISGUISE, 10, 99);
              }
              if (result < disguiseDifficulty) {
                // That was not very casual, dude.
                if (result < 0) {
                  blewIt = i;
                }
                noticed = 1;
                break;
              }
            }
          }
        }
        if (noticed != 0) {
          break;
        }
      } while (noticer.isNotEmpty);
      // Give feedback on the Liberal Performance
      if (!spotted) {
        for (int i = 0; i < 6; i++) {
          if (activeSquad!.squad[i] == null) {
            break;
          }
          switch (fieldSkillRate) {
            case FIELDSKILLRATE_FAST:
              activeSquad!.squad[i]!.train(SKILL_STEALTH, 40, 99);
            case FIELDSKILLRATE_CLASSIC:
              activeSquad!.squad[i]!.train(SKILL_STEALTH, 10, 99);
            case FIELDSKILLRATE_HARD:
              activeSquad!.squad[i]!.train(SKILL_STEALTH, 0, 99);
          }
        }
        if (timer == 0) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(16, 1);
          if (partysize > 1) {
            addText("The squad", gameLog);
          } else {
            addText(activeSquad!.squad[0]!.name, gameLog);
          }
          addText(" fades into the shadows.", gameLog);
          gameLog.newline();
          await getKey();
        }
      } else {
        if (blewIt == -1) {
          int i = 0;
          for (i = 0; i < 6; i++) {
            if (activeSquad!.squad[i] == null) {
              break;
            }
            if (hasDisguise(activeSquad!.squad[i]!) != 0) {
              switch (fieldSkillRate) {
                case FIELDSKILLRATE_FAST:
                  activeSquad!.squad[i]!.train(SKILL_DISGUISE, 50, 99);
                case FIELDSKILLRATE_CLASSIC:
                  activeSquad!.squad[i]!.train(SKILL_DISGUISE, 10, 99);
                case FIELDSKILLRATE_HARD:
                  activeSquad!.squad[i]!.train(SKILL_DISGUISE, 0, 99);
              }
            }
          }
        }
        if (blewIt != -1 && rng.draw(2) != 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[blewIt]!.name, gameLog);
          addText(rng.pick(blewStealthCheck), gameLog);
          gameLog.newline();
          await getKey();
        } else if (noticed == 0) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(16, 1);
          if (partysize > 1) {
            addText("The squad", gameLog);
          } else {
            addText(activeSquad!.squad[0]!.name, gameLog);
          }
          addText(" acts natural.", gameLog);
          gameLog.newline();
          await getKey();
        }
      }
      if (noticed == 0) {
        return;
      }
      clearMessageArea(true);
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      move(16, 1);
      addText(encounters[n].name, gameLog);
      if (siteAlarmTimer != 0 &&
          weapon < 1 &&
          encounters[n].type != CREATURE_GUARDDOG) {
        if ((siteType == SITE_RESIDENTIAL_TENEMENT ||
                siteType == SITE_RESIDENTIAL_APARTMENT ||
                siteType == SITE_RESIDENTIAL_APARTMENT_UPSCALE ||
                siteType == SITE_RESIDENTIAL_RESERVATION) &&
            levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
          siteAlarm = 1;
          addText(
            " shouts in alarm at the squad's Liberal Trespassing!",
            gameLog,
          );
        } else {
          addText(" looks at the Squad suspiciously.", gameLog);
          int time = 0;
          time =
              20 +
              rng.draw(10) -
              encounters[n].getAttribute(ATTRIBUTE_INTELLIGENCE, true) -
              encounters[n].getAttribute(ATTRIBUTE_WISDOM, true);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          } else {
            if (siteAlarmTimer > 5) {
              siteAlarmTimer -= 5;
            }
            if (siteAlarmTimer <= 5) {
              siteAlarmTimer = 0;
            }
          }
        }
      } else {
        if (weapon != 0 && encounters[n].type != CREATURE_GUARDDOG) {
          addText(" sees the Squad's Liberal Weapons ", gameLog);
          move(17, 1);
          if (encounters[n].align == ALIGN_CONSERVATIVE) {
            addText(
              "and lets forth a piercing Conservative alarm cry!",
              gameLog,
            );
          } else {
            addText("and shouts for help!", gameLog);
          }
          for (int i = 0; i < 6; i++) {
            if (activeSquad!.squad[i] == null) {
              break;
            }
          }
        } else {
          addText(" looks at the Squad with Intolerance ", gameLog);
          move(17, 1);
          if (encounters[n].align == ALIGN_CONSERVATIVE) {
            if (encounters[n].type == CREATURE_GUARDDOG) {
              addText("and launches into angry Conservative barking!", gameLog);
            } else {
              addText(
                "and lets forth a piercing Conservative alarm cry!",
                gameLog,
              );
            }
          } else {
            addText("and shouts for help!", gameLog);
          }
        }
        gameLog.newline();
        siteAlarm = 1;
      }
      await getKey();
    }
  }

  int weaponInCharacter(String wtype, String atype) {
    if (atype == "ARMOR_LABCOAT" && wtype == "WEAPON_SYRINGE") {
      return CREATURE_SCIENTIST_LABTECH;
    }
    if (atype == "ARMOR_BLACKROBE" && wtype == "WEAPON_GAVEL") {
      return CREATURE_JUDGE_LIBERAL;
    }
    if (atype == "ARMOR_SECURITYUNIFORM" &&
        (wtype == "WEAPON_REVOLVER_38" ||
            wtype == "WEAPON_REVOLVER_44" ||
            wtype == "WEAPON_DESERT_EAGLE" ||
            wtype == "WEAPON_SEMIPISTOL_9MM" ||
            wtype == "WEAPON_SEMIPISTOL_45" ||
            wtype == "WEAPON_NIGHTSTICK" ||
            wtype == "WEAPON_MP5_SMG")) {
      return CREATURE_SECURITYGUARD;
    }
    if ((atype == "ARMOR_POLICEUNIFORM" || atype == "ARMOR_POLICEARMOR") &&
        (wtype == "WEAPON_REVOLVER_38" ||
            wtype == "WEAPON_REVOLVER_44" ||
            wtype == "WEAPON_DESERT_EAGLE" ||
            wtype == "WEAPON_SEMIPISTOL_9MM" ||
            wtype == "WEAPON_SEMIPISTOL_45" ||
            wtype == "WEAPON_NIGHTSTICK" ||
            wtype == "WEAPON_SHOTGUN_PUMP")) {
      return CREATURE_COP;
    }
    if (wtype == "WEAPON_SMG_MP5" || wtype == "WEAPON_CARBINE_M4") {
      if (atype == "ARMOR_SWATARMOR") {
        return CREATURE_SWAT;
      } else if (atype == "ARMOR_SECURITYUNIFORM" &&
          laws[LAW_GUNCONTROL] == -2) {
        return CREATURE_SECURITYGUARD;
      } else if (atype == "ARMOR_MILITARY" || atype == "ARMOR_ARMYARMOR") {
        return CREATURE_SOLDIER;
      }
    }
    if (wtype == "WEAPON_AUTORIFLE_M16" || wtype == "WEAPON_SEMIRIFLE_AR15") {
      // Military
      if (atype == "ARMOR_MILITARY" || atype == "ARMOR_ARMYARMOR") {
        return CREATURE_SOLDIER;
      }
      if (atype == "ARMOR_DEATHSQUADUNIFORM") {
        return CREATURE_DEATHSQUAD;
      }
      if (atype == "ARMOR_DEATHSQUADBODYARMOR") {
        return CREATURE_DEATHSQUAD;
      }
    }
    if (wtype == "WEAPON_AXE" && atype == "ARMOR_BUNKERGEAR") {
      return CREATURE_FIREFIGHTER;
    }
    if (wtype == "WEAPON_FLAMETHROWER" &&
        atype == "ARMOR_BUNKERGEAR" &&
        laws[LAW_FREESPEECH] == -2) {
      return CREATURE_FIREFIGHTER;
    }
    if (atype == "ARMOR_PRISONGUARD" &&
        (wtype == "WEAPON_SMG_MP5" ||
            wtype == "WEAPON_SHOTGUN_PUMP" ||
            wtype == "WEAPON_NIGHTSTICK")) {
      return CREATURE_PRISONGUARD;
    }
    if ((atype == "ARMOR_OVERALLS" || atype == "ARMOR_WIFEBEATER") &&
        (wtype == "WEAPON_TORCH" ||
            wtype == "WEAPON_PITCHFORK" ||
            laws[LAW_GUNCONTROL] == -2 && wtype == "WEAPON_SHOTGUN_PUMP")) {
      return CREATURE_HICK;
    }
    if (wtype == "WEAPON_SHANK" && atype == "ARMOR_PRISONER") {
      return CREATURE_PRISONER;
    }
    if (wtype == "WEAPON_CHAIN" &&
        (atype == "ARMOR_WORKCLOTHES" || atype == "ARMOR_HARDHAT")) {
      return CREATURE_WORKER_FACTORY_UNION;
    }
    if (wtype == "WEAPON_CARBINE_M4" && atype == "ARMOR_SEALSUIT") {
      return CREATURE_SEAL;
    }
    return -1;
  }

  int weaponCheck(Creature cr, bool metaldetect) {
    final suspicious = cr.getWeapon().isSuspicious();
    final concealed = cr.weaponIsConcealed();
    int incharacter = weaponInCharacter(
      cr.getWeapon().getItemtypename(),
      cr.getArmor().getItemtypename(),
    );
    // If your disguise is inappropriate to the current location,
    // then being in character isn't sufficient
    if (hasDisguise(cr) == 0) {
      incharacter = -1;
    }
    if (suspicious) {
      if (concealed && !metaldetect) {
        return 0;
      } else if (incharacter >= 0) {
        return 1;
      } else {
        return 2;
      }
    }
    return 0;
  }

  int hasDisguise(Creature cr) {
    int type = -1;
    if (curSite >= 0) {
      type = locations[curSite].type;
    }
    int uniformed = 0;
    if (locations[curSite].siege.siege != 0) {
      switch (locations[curSite].siege.siegetype) {
        case SIEGE_CIA:
        case SIEGE_ICA:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_CORPORATE:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SEALSUIT") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_HICKS:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_CLOTHES") {
              uniformed = 2;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_OVERALLS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WIFEBEATER") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_CCS:
          {
            // CCS has trained in anticipation of this tactic
            // There is no fooling them
            // (They pull this shit all the time in their own sieges)
            uniformed = 0;
            break;
          }
        case SIEGE_CHURCH:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_CLOTHES") {
              uniformed = 2;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_OVERALLS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_MAFIA:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_GANGS:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_CLOTHES") {
              uniformed = 2;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WIFEBEATER") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_SUPERHEROES:
        case SIEGE_SUPERCRIMINALS:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_COSTUME") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_TERRAVITAE:
          {
            if (cr.isNaked()) {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WIFEBEATER") {
              uniformed = 2;
            } else if (cr.getArmor().getItemtypename() == "ARMOR_SWIM") {
              uniformed = 2;
            }
          }
          continue fallThrough0To9;
        fallThrough0To9:
        case SIEGE_MURDERERS:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_CLOTHES") {
              uniformed = 2;
            }
          }
          continue fallThrough0To10;
        fallThrough0To10:
        case SIEGE_REVOLUTIONARYARMY:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
              uniformed = 1;
            }
          }
          continue fallThrough0To11;
        fallThrough0To11:
        case SIEGE_POLICE:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR" &&
                locations[curSite].siege.escalationstate == 0) {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY" &&
                locations[curSite].siege.escalationstate > 0) {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR" &&
                locations[curSite].siege.escalationstate > 0) {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SEALSUIT" &&
                locations[curSite].siege.escalationstate > 0) {
              uniformed = 1;
            }
            break;
          }
        case SIEGE_FIREMEN:
          {
            if (cr.getArmor().getItemtypename() == "ARMOR_BUNKERGEAR") {
              uniformed = 1;
            }
            break;
          }
      }
    } else {
      if ((!cr.isNaked() || cr.animalGloss == ANIMALGLOSS_ANIMAL) &&
          cr.getArmor().getItemtypename() != "ARMOR_HEAVYARMOR") {
        uniformed = 1;
      }
      switch (type) {
        case SITE_INDUSTRY_WAREHOUSE:
        case SITE_RESIDENTIAL_SHELTER:
        case SITE_OUTDOOR_WILDERNESS:
          uniformed = 1;
        case SITE_LABORATORY_COSMETICS:
        case SITE_LABORATORY_GENETIC:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = (locations[curSite].highsecurity != 0 ? 1 : 2)
                  .toSigned(8);
            }
          }
        case SITE_GOVERNMENT_POLICESTATION:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEARMOR") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() ==
                    "ARMOR_DEATHSQUADBODYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
              uniformed = (locations[curSite].highsecurity != 0 ? 1 : 2)
                  .toSigned(8);
            }
          }
        case SITE_GOVERNMENT_WHITE_HOUSE:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SEALSUIT") {
              uniformed = 1;
            }
          }
        case SITE_GOVERNMENT_COURTHOUSE:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKROBE") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEARMOR") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() ==
                    "ARMOR_DEATHSQUADBODYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
              uniformed = (locations[curSite].highsecurity != 0 ? 1 : 2)
                  .toSigned(8);
            }
          }
        case SITE_GOVERNMENT_PRISON:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2) {
              if (cr.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
                uniformed = 1;
              }
            } else if (cr.getArmor().getItemtypename() == "ARMOR_PRISONGUARD") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_PRISONER") {
              uniformed = 1;
            }
          }
        case SITE_GOVERNMENT_ARMYBASE:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SEALSUIT") {
              uniformed = 1;
            }
          }
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
              uniformed = 1;
            }
          }
        case SITE_GOVERNMENT_FIRESTATION:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_BUNKERGEAR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WORKCLOTHES") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_OVERALLS") {
              uniformed = 1;
            }
            if (locations[curSite].highsecurity != 0) {
              if (cr.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM") {
                uniformed = 1;
              }
              if (cr.getArmor().getItemtypename() == "ARMOR_POLICEARMOR") {
                uniformed = 1;
              }
              if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                  laws[LAW_DEATHPENALTY] == -2 &&
                  cr.getArmor().getItemtypename() ==
                      "ARMOR_DEATHSQUADUNIFORM") {
                uniformed = 1;
              }
              if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                  laws[LAW_DEATHPENALTY] == -2 &&
                  cr.getArmor().getItemtypename() ==
                      "ARMOR_DEATHSQUADBODYARMOR") {
                uniformed = 1;
              }
              if (cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
                uniformed = 1;
              }
            }
          }
        case SITE_BUSINESS_BANK:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_POLICEARMOR") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM") {
              uniformed = 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                cr.getArmor().getItemtypename() ==
                    "ARMOR_DEATHSQUADBODYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
              uniformed = (locations[curSite].highsecurity != 0 ? 1 : 2)
                  .toSigned(8);
            }
            if (locations[curSite].highsecurity != 0) {
              if (cr.getArmor().getItemtypename() == "ARMOR_CIVILLIANARMOR") {
                uniformed = 1;
              }
            }
          }
        case SITE_BUSINESS_CIGARBAR:
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
            uniformed = 1;
          }
        case SITE_INDUSTRY_SWEATSHOP:
          uniformed = 0;
          if (cr.isNaked()) {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
            uniformed = 1;
          }
        case SITE_INDUSTRY_POLLUTER:
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_WORKCLOTHES") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_HARDHAT") {
            uniformed = 1;
          }
          if (locations[curSite].highsecurity != 0) {
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = 1;
            }
          }
        case SITE_INDUSTRY_NUCLEAR:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CIVILLIANARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_HARDHAT") {
              uniformed = 1;
            }
          }
        case SITE_CORPORATE_HEADQUARTERS:
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
            uniformed = 1;
          }
        case SITE_CORPORATE_HOUSE:
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_SERVANTUNIFORM") {
            uniformed = 1;
          }
          if (locations[curSite].highsecurity != 0) {
            if (cr.getArmor().getItemtypename() == "ARMOR_MILITARY") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_ARMYARMOR") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SEALSUIT") {
              uniformed = 1;
            }
          }
        case SITE_MEDIA_AMRADIO:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
              uniformed = 1;
            }
          }
        case SITE_MEDIA_CABLENEWS:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
          }
        case SITE_RESIDENTIAL_TENEMENT:
        case SITE_RESIDENTIAL_APARTMENT:
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        case SITE_RESIDENTIAL_RESERVATION:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
          }
        case SITE_BUSINESS_CHURCH:
        case SITE_RESIDENTIAL_MAFIA:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
              uniformed = 1;
            }
          }
        case SITE_BUSINESS_TERRAVITAE:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_COSTUME") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WIFEBEATER") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SWIM") {
              uniformed = 1;
            }
            if (cr.isNaked()) {
              uniformed = 1;
            }
          }
        case SITE_RESIDENTIAL_TERRAVITAE:
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
            uniformed = 0;
            if (cr.getArmor().getItemtypename() == "ARMOR_COSTUME") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_WIFEBEATER") {
              uniformed = 1;
            }
            if (cr.getArmor().getItemtypename() == "ARMOR_SWIM") {
              uniformed = 1;
            }
            if (cr.isNaked()) {
              uniformed = 1;
            }
          }
        case SITE_EVIL_SUPERVILLAIN:
          // You're not uniformed anywhere on this map!
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_BLACKSUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_BLACKDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
            uniformed = 1;
          }
        case SITE_MEDIA_MOVIES:
          uniformed = 0;
          if (cr.getArmor().getItemtypename() == "ARMOR_SECURITYUNIFORM") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_WORKCLOTHES") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVESUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPSUIT") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_EXPENSIVEDRESS") {
            uniformed = 1;
          }
          if (cr.getArmor().getItemtypename() == "ARMOR_CHEAPDRESS") {
            uniformed = 1;
          }
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED == 0) {
            uniformed = 1;
          }
          continue fallThrough1To24;
        fallThrough1To24:
        default:
          break;
      }
    }
    if (uniformed == 0) {
      if (cr.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM") {
        uniformed = 2;
      }
      if (cr.getArmor().getItemtypename() == "ARMOR_POLICEARMOR") {
        uniformed = 2;
      }
      if (laws[LAW_POLICEBEHAVIOR] == -2 &&
          laws[LAW_DEATHPENALTY] == -2 &&
          cr.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM") {
        uniformed = 2;
      }
      if (laws[LAW_POLICEBEHAVIOR] == -2 &&
          laws[LAW_DEATHPENALTY] == -2 &&
          cr.getArmor().getItemtypename() == "ARMOR_DEATHSQUADBODYARMOR") {
        uniformed = 1;
      }
      if (locations[curSite].highsecurity != 0 &&
          cr.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
        uniformed = 2;
      }
      // Loop over adjacent locations to check if fire is anywhere in sight?
      // Or perhaps have a site fire alarm? - Nick
      if ((levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_START != 0 ||
              levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_END != 0 ||
              levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK != 0) &&
          cr.getArmor().getItemtypename() == "ARMOR_BUNKERGEAR") {
        uniformed = 1;
      }
    }
    if (uniformed != 0) {
      final qlmax = cr.getArmor().getQualityLevels();
      final ql =
          cr.getArmor().getQuality() + (cr.getArmor().isDamaged() ? 1 : 0);
      if (ql > qlmax) {
        uniformed = 0;
      } else if ((ql - 1) * 2 > qlmax) {
        uniformed++;
      }
      if (uniformed > 2) {
        uniformed = 0;
      }
    }
    return uniformed;
  }

  int disguiseSite(int type) {
    switch (type) {
      case SITE_LABORATORY_COSMETICS:
      case SITE_LABORATORY_GENETIC:
      case SITE_GOVERNMENT_PRISON:
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
      case SITE_INDUSTRY_SWEATSHOP:
      case SITE_INDUSTRY_POLLUTER:
      case SITE_CORPORATE_HEADQUARTERS:
      case SITE_CORPORATE_HOUSE:
      case SITE_BUSINESS_CIGARBAR:
      case SITE_RESIDENTIAL_TERRAVITAE:
      case SITE_RESIDENTIAL_MAFIA:
        return 1;
    }
    return 0;
  }
}
