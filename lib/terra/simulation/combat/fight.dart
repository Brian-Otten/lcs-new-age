// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CombatFightRules on TerraSimulation {
  void awardKillJuice(Creature attacker, Creature target) {
    if (target.align != -attacker.align) {
      final penalty = rules[CampaignRule.juiceKillPenalty];
      addJuice(
        attacker,
        -(penalty == -1 ? 5 + target.juice ~/ 20 : penalty),
        -50,
      );
      return;
    }
    const major = {
      CREATURE_CORPORATE_CEO,
      CREATURE_POLITICIAN,
      CREATURE_RADIOPERSONALITY,
      CREATURE_NEWSANCHOR,
      CREATURE_SCIENTIST_EMINENT,
      CREATURE_JUDGE_CONSERVATIVE,
      CREATURE_MILITARYOFFICER,
      CREATURE_CCS_ARCHCONSERVATIVE,
      CREATURE_MAFIA_DON,
      CREATURE_TERRAVITAE_LEADER,
      CREATURE_SUPERVILLAIN,
      CREATURE_TANK,
    };
    final bonus =
        major.contains(target.type) || target.animalGloss == ANIMALGLOSS_TANK;
    addJuice(
      attacker,
      rules[CampaignRule.juiceKillBase] +
          rules.scale(CampaignRule.juiceKillTargetPercent, target.juice ~/ 20) +
          (bonus ? rules[CampaignRule.juiceMajorKillBonus] : 0),
      1000,
    );
  }

  bool igniteAttackTile() {
    final tile = levelMap[locx][locy][locz];
    const blocked =
        SITEBLOCK_FIRE_END |
        SITEBLOCK_FIRE_PEAK |
        SITEBLOCK_FIRE_START |
        SITEBLOCK_DEBRIS;
    if (tile.flag & blocked != 0) return false;
    tile.flag |= SITEBLOCK_FIRE_START;
    return true;
  }

  Future<void> youAttack(int playerAimChoice) async {
    foughtThisRound = 1;
    final wasalarm = siteAlarm;
    int realaimingpreference = 0;
    switch (playerAimChoice) {
      case Key.f:
        realaimingpreference = AIM_PREFERENCE_HEART;
      case Key.h:
        realaimingpreference = AIM_PREFERENCE_HEAD;
      case 0:
        break;
      default:
        realaimingpreference = AIM_PREFERENCE_LIMBS;
    }
    playerAttack = true;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (!activeSquad!.squad[p]!.alive) {
        continue;
      }
      final superEnemies = <int>[];
      final dangerousEnemies = <int>[];
      final enemies = <int>[];
      final nonEnemies = <int>[];
      for (int e = 0; e < ENCMAX; e++) {
        if (encounters[e].alive && encounters[e].exists) {
          if (encounters[e].enemy()) {
            if (encounters[e].animalGloss == ANIMALGLOSS_TANK &&
                encounters[e].stunned == 0) {
              superEnemies.add(e);
            } else if ((encounters[e].isArmed() ||
                    encounters[e].type == CREATURE_COP &&
                        encounters[e].align == ALIGN_MODERATE ||
                    encounters[e].type == CREATURE_SCIENTIST_EMINENT ||
                    encounters[e].type == CREATURE_JUDGE_LIBERAL ||
                    encounters[e].type == CREATURE_JUDGE_CONSERVATIVE ||
                    encounters[e].type == CREATURE_CORPORATE_CEO ||
                    encounters[e].type == CREATURE_POLITICIAN ||
                    encounters[e].type == CREATURE_RADIOPERSONALITY ||
                    encounters[e].type == CREATURE_NEWSANCHOR ||
                    encounters[e].type == CREATURE_MILITARYOFFICER ||
                    encounters[e].specialAttack != -1) &&
                encounters[e].blood >= 40 &&
                encounters[e].stunned == 0) {
              dangerousEnemies.add(e);
            } else {
              enemies.add(e);
            }
          } else {
            nonEnemies.add(e);
          }
        }
      }
      if (superEnemies.length + dangerousEnemies.length + enemies.length == 0) {
        return;
      }
      int target = 0;
      // If there are "super enemies", shoot at one of them unless we're using a persuasion-based attack
      if (superEnemies.isNotEmpty &&
          (activeSquad!.squad[p]!.type != CREATURE_SCIENTIST_EMINENT &&
                  activeSquad!.squad[p]!.type != CREATURE_JUDGE_LIBERAL &&
                  activeSquad!.squad[p]!.type != CREATURE_JUDGE_CONSERVATIVE &&
                  activeSquad!.squad[p]!.type != CREATURE_CORPORATE_CEO &&
                  activeSquad!.squad[p]!.type != CREATURE_POLITICIAN &&
                  activeSquad!.squad[p]!.type != CREATURE_RADIOPERSONALITY &&
                  activeSquad!.squad[p]!.type != CREATURE_NEWSANCHOR &&
                  activeSquad!.squad[p]!.type != CREATURE_MILITARYOFFICER &&
                  activeSquad!.squad[p]!.type != CREATURE_TERRAVITAE_LEADER &&
                  !activeSquad!.squad[p]!.getWeapon().hasMusicalAttack() ||
              !activeSquad!.squad[p]!.getWeapon().hasMusicalAttack() &&
                  activeSquad!.squad[p]!.isArmed())) {
        target = rng.pick(superEnemies);
      } else if (dangerousEnemies.isNotEmpty) {
        target = rng.pick(dangerousEnemies);
      } else if (enemies.isNotEmpty) {
        target = rng.pick(enemies);
      } else {
        target = rng.pick(superEnemies);
      }
      int mistake = 0;
      // 1% chance to accidentally hit bystanders
      if (nonEnemies.isNotEmpty && rng.draw(100) == 0) {
        target = rng.pick(nonEnemies);
        mistake = 1;
      }
      final actual = Value<int>(0);
      final beforeblood = encounters[target].blood;
      if (encounters[target].align == 1) {
        mistake = 1;
      }
      if (playerAimChoice != 0) {
        await attack(
          activeSquad!.squad[p]!,
          encounters[target],
          mistake,
          actual,
          realaimingpreference,
          false,
        );
      } else {
        await attack(
          activeSquad!.squad[p]!,
          encounters[target],
          mistake,
          actual,
          activeSquad!.squad[p]!.getAimPreference(),
          false,
        );
      }
      if (actual.value != 0) {
        if (mistake != 0) {
          await alienationCheck(mistake);
          siteStory!.crime.add(CRIME_ATTACKED_MISTAKE);
          siteCrime += 10;
        } else {
          siteCrime += 3;
          addJuice(activeSquad!.squad[p]!, 1, 200);
        }
        siteStory!.crime.add(CRIME_ATTACKED);
        // Charge with assault if first strike
        if (siteAlarm != 0 &&
            (wasalarm == 0 ||
                beforeblood > encounters[target].blood && beforeblood == 100)) {
          if (!activeSquad!.squad[p]!.isArmed()) {
            criminalize(activeSquad!.squad[p]!, LAWFLAG_ASSAULT);
          } else {
            criminalize(activeSquad!.squad[p]!, LAWFLAG_ARMEDASSAULT);
          }
        }
      }
      if (!encounters[target].alive) {
        deleteEncounter(target, 1);
        if (mistake == 0) {
          for (int p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] == null) {
              continue;
            }
            if (!activeSquad!.squad[p]!.alive) {
              continue;
            }
            addJuice(activeSquad!.squad[p]!, 5, 500);
          }
        }
      }
    }
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists &&
          encounters[e].alive &&
          encounters[e].enemy()) {
        siteAlarm = 1;
        break;
      }
    }
    // COVER FIRE
    if (locations[curSite].siege.siege != 0) {
      for (int p = 0; p < pool.length; p++) {
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].align != 1) {
          continue;
        }
        if (pool[p].squadId != -1) {
          continue;
        }
        if (pool[p].location != curSite) {
          continue;
        }
        if (pool[p].getWeapon().getAttack(true, false, false) != null) {
          int conf = 0;
          if (pool[p].getWeapon().getAmmoamount() > 0) {
            conf = 1;
          }
          if (pool[p].getWeapon().getAttack(true, false, false)!.usesAmmo) {
            if (pool[p].canReload()) {
              conf = 1;
            }
          }
          if (conf != 0) {
            final goodtarg = <int>[];
            final badtarg = <int>[];
            for (int e = 0; e < ENCMAX; e++) {
              if (encounters[e].alive && encounters[e].exists) {
                if (encounters[e].enemy()) {
                  goodtarg.add(e);
                } else {
                  badtarg.add(e);
                }
              }
            }
            if (goodtarg.isEmpty) {
              continue;
            }
            int target = rng.pick(goodtarg);
            int mistake = 0;
            if (badtarg.isNotEmpty && rng.draw(10) == 0) {
              target = rng.pick(badtarg);
              mistake = 1;
            }
            final actual = Value<int>(0);
            if (playerAimChoice != 0) {
              await attack(
                pool[p],
                encounters[target],
                mistake,
                actual,
                realaimingpreference,
                false,
              );
            } else {
              await attack(
                pool[p],
                encounters[target],
                mistake,
                actual,
                pool[p].getAimPreference(),
                false,
              );
            }
            if (actual.value != 0) {
              if (mistake != 0) {
                await alienationCheck(mistake);
                siteStory!.crime.add(CRIME_ATTACKED_MISTAKE);
                siteCrime += 10;
              }
              if (!pool[p].isArmed()) {
                criminalize(pool[p], LAWFLAG_ASSAULT);
              } else {
                criminalize(pool[p], LAWFLAG_ARMEDASSAULT);
              }
            }
            if (!encounters[target].alive) {
              deleteEncounter(target, 1);
            }
          }
        }
      }
    }
  }

  Future<void> enemyAttack() async {
    const List<String> escapeCrawling = <String>[
      " crawls off moaning...",
      " crawls off whimpering...",
      " crawls off trailing blood...",
      " crawls off screaming...",
      " crawls off crying...",
      " crawls off sobbing...",
      " crawls off whispering...",
      " crawls off praying...",
      " crawls off cursing...",
    ];
    const List<String> escapeRunning = <String>[
      " makes a break for it!",
      " escapes crying!",
      " runs away!",
      " gets out of there!",
      " runs hollering!",
      " bolts out of there!",
      " runs away screaming!",
    ];
    foughtThisRound = 1;
    playerAttack = false;
    bool armed = false;
    for (int i = 0; i < 6; i++) {
      if (activeSquad!.squad[i] == null) {
        break;
      }
      if (activeSquad!.squad[i]!.isArmed()) {
        armed = true;
      }
    }
    int e2 = 0;
    int e = 0;
    final printed = Value<int>(0);
    for (e = 0; e < ENCMAX; e++) {
      if (!encounters[e].exists) {
        continue;
      }
      if (!encounters[e].alive) {
        continue;
      }
      if (siteAlarm == 1 &&
          encounters[e].type == CREATURE_BOUNCER &&
          encounters[e].align != ALIGN_LIBERAL) {
        conservatise(encounters[e]);
      }
      if (encounters[e].enemy()) {
        encounters[e].cantBluff = 2;
      }
      if (mode != GAMEMODE_CHASECAR) {
        // (a) Non-Conservative, and not recently converted via music or some other mechanism
        // (b) Conservative, no juice, unarmed, non-tank/animal, enemy is armed, and fails a morale check based in part on injury level
        // (c) Conservative, and lost more than 55% blood
        // (d) There's a fire, they are not firefighters, and they fail a random check
        // Encountered creatures will never flee if they are tanks, animals, or so hurt they can't move
        int fire = 0;
        if (mode == GAMEMODE_SITE) {
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_START != 0 ||
              levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_END != 0) {
            fire = 1;
          } else if (levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK !=
              0) {
            fire = 2;
          }
        }
        final courage = rules.scale(
          CampaignRule.juiceCouragePercent,
          encounters[e].juice,
        );
        if ((!encounters[e].enemy() ||
                    courage == 0 &&
                        !encounters[e].isArmed() &&
                        armed &&
                        encounters[e].blood < 70 + rng.draw(61)) &&
                encounters[e].flag & CREATUREFLAG_CONVERTED == 0 ||
            encounters[e].blood < 45 && courage < 200 ||
            fire * rng.draw(5) >= 3 &&
                encounters[e].type != CREATURE_FIREFIGHTER) {
          if (encounters[e].animalGloss == ANIMALGLOSS_NONE) {
            if (incapacitated(encounters[e], 0, printed) == 0) {
              if (printed.value != 0) {
                printParty();
                if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
                  printchaseencounter();
                } else {
                  printencounter();
                }
                await getKey();
              }
              clearMessageArea(true);
              move(16, 1);
              addText(encounters[e].name, gameLog);
              if (encounters[e].wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF !=
                      0 ||
                  encounters[e].wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF !=
                      0 ||
                  encounters[e].wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF !=
                      0 ||
                  encounters[e].wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF !=
                      0 ||
                  encounters[e].blood < 45) {
                addText(rng.pick(escapeCrawling), gameLog);
              } else {
                addText(rng.pick(escapeRunning), gameLog);
              }
              gameLog.newline();
              deleteEncounter(e, 0);
              e--;
              printParty();
              if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
                printchaseencounter();
              } else {
                printencounter();
              }
              await getKey();
            }
            continue;
          }
        }
      }
      final goodtarg = <int>[];
      final badtarg = <int>[];
      if (encounters[e].enemy()) {
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null) {
            if (activeSquad!.squad[p]!.alive) {
              goodtarg.add(p);
            }
          }
        }
      } else {
        for (e2 = 0; e2 < ENCMAX; e2++) {
          if (!encounters[e2].exists) {
            continue;
          }
          if (!encounters[e2].alive) {
            continue;
          }
          if (encounters[e2].align != -1) {
            continue;
          }
          goodtarg.add(e2);
        }
      }
      for (e2 = 0; e2 < ENCMAX; e2++) {
        if (!encounters[e2].exists) {
          continue;
        }
        if (!encounters[e2].alive) {
          continue;
        }
        if (encounters[e2].enemy()) {
          continue;
        }
        badtarg.add(e2);
      }
      if (goodtarg.isEmpty) {
        continue;
      }
      int target = rng.pick(goodtarg);
      int canmistake = 1;
      int encnum = 0;
      for (e2 = 0; e2 < ENCMAX; e2++) {
        if (encounters[e2].exists) {
          encnum++;
        }
      }
      if ((encounters[e].type == CREATURE_SCIENTIST_EMINENT ||
              encounters[e].type == CREATURE_JUDGE_LIBERAL ||
              encounters[e].type == CREATURE_JUDGE_CONSERVATIVE ||
              encounters[e].type == CREATURE_CORPORATE_CEO ||
              encounters[e].type == CREATURE_POLITICIAN ||
              encounters[e].type == CREATURE_RADIOPERSONALITY ||
              encounters[e].type == CREATURE_NEWSANCHOR ||
              encounters[e].type == CREATURE_MILITARYOFFICER) &&
          encnum < ENCMAX) {
        canmistake = 0;
      }
      final actual = Value<int>(0);
      if (canmistake != 0) {
        if (encounters[e].enemy()) {
          if (activeSquad!.squad[target]!.prisoner != null &&
              rng.draw(2) == 0) {
            await attack(
              encounters[e],
              activeSquad!.squad[target]!.prisoner!,
              1,
              actual,
              encounters[e].getAimPreference(),
              false,
            );
            if (!activeSquad!.squad[target]!.prisoner!.alive) {
              if (activeSquad!.squad[target]!.prisoner!.squadId == -1) {
                clearMessageArea(true);
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(16, 1);
                addText(activeSquad!.squad[target]!.name, gameLog);
                addText(" drops ", gameLog);
                addText(activeSquad!.squad[target]!.prisoner!.name, gameLog);
                addText("'s body.", gameLog);
                gameLog.newline();
                final prisonerType = activeSquad!.squad[target]!.prisoner!.type;
                if (prisonerType == CREATURE_CORPORATE_CEO ||
                    prisonerType == CREATURE_POLITICIAN ||
                    prisonerType == CREATURE_RADIOPERSONALITY ||
                    prisonerType == CREATURE_NEWSANCHOR ||
                    prisonerType == CREATURE_SCIENTIST_EMINENT ||
                    prisonerType == CREATURE_JUDGE_CONSERVATIVE ||
                    prisonerType == CREATURE_MILITARYOFFICER) {
                  siteCrime += 30;
                }
                makeLoot(activeSquad!.squad[target]!.prisoner!, groundLoot);
                await getKey();
                activeSquad!.squad[target]!.prisoner = null;
              }
            }
            continue;
          }
        }
        if (rng.draw(10) == 0 && badtarg.isNotEmpty) {
          target = rng.pick(badtarg);
          if (encounters[target].flag & CREATUREFLAG_CONVERTED != 0) {
            await attack(
              encounters[e],
              encounters[target],
              0,
              actual,
              encounters[e].getAimPreference(),
              false,
            );
          } else {
            await attack(
              encounters[e],
              encounters[target],
              1,
              actual,
              encounters[e].getAimPreference(),
              false,
            );
          }
          if (!encounters[target].alive) {
            deleteEncounter(target, 1);
            // Compaction moved our attacker one slot back.
            if (target < e) e--;
          }
          continue;
        }
      }
      if (encounters[e].enemy()) {
        await attack(
          encounters[e],
          activeSquad!.squad[target]!,
          0,
          actual,
          encounters[e].getAimPreference(),
          false,
        );
      } else {
        await attack(
          encounters[e],
          encounters[target],
          0,
          actual,
          encounters[e].getAimPreference(),
          false,
        );
      }
    }
  }

  Future<void> attack(
    Creature a,
    Creature t,
    int mistake,
    Value<int> actual,
    int aimchoice,
    bool forceMelee,
  ) async {
    actual.value = 0;
    final str = FixedText(200);
    // Terra Vitae mod: choosing to aim at a certain location increases odds of hitting
    int anatdifficulty = 0;
    if (aimchoice == AIM_PREFERENCE_LIMBS) {
      anatdifficulty = 2;
    } else if (aimchoice == AIM_PREFERENCE_HEART) {
      anatdifficulty = 3;
    } else {
      anatdifficulty = 5;
    }
    // Terra Vitae mod: check to see if target is the founder for plot armor.
    int istargetfounder = 0;
    // Standard founder
    if (t.squadId != -1 && t.hireId == -1) {
      istargetfounder = 1;
    } else if (t.type == CREATURE_TERRAVITAE_LEADER) {
      istargetfounder = 1;
    } else if (t.squadId != -1 && t.juice >= 100) {
      int p = 0;
      for (p = 0; p < pool.length; p++) {
        if (t.hireId == pool[p].id) {
          break;
        }
      }
      if (pool[p].hireId == -1) {
        istargetfounder = 1;
      }
    }
    clearMessageArea(false);
    if (playerAttack) {
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    } else {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
    }
    // INCAPACITATED
    final incaprint = Value<int>(0);
    a.forceinc = 0;
    if (incapacitated(a, 0, incaprint) != 0) {
      if (incaprint.value != 0) {
        printParty();
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        await getKey();
      }
      a.forceinc = 1;
      return;
    }
    // SPECIAL ATTACK!
    int encnum = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists) {
        encnum++;
      }
    }
    if (!forceMelee &&
        (a.type == CREATURE_COP && a.align == ALIGN_MODERATE && a.enemy() ||
            a.type == CREATURE_SCIENTIST_EMINENT ||
            a.type == CREATURE_JUDGE_LIBERAL ||
            a.type == CREATURE_JUDGE_CONSERVATIVE ||
            a.type == CREATURE_CORPORATE_CEO && rng.draw(2) != 0 ||
            a.type == CREATURE_POLITICIAN ||
            a.type == CREATURE_RADIOPERSONALITY ||
            a.type == CREATURE_NEWSANCHOR ||
            a.type == CREATURE_MILITARYOFFICER ||
            a.getWeapon().hasMusicalAttack()) &&
        (a.getWeapon().hasMusicalAttack() || !a.isArmed() || a.align != 1)) {
      if (a.align == 1 || encnum < ENCMAX) {
        await specialAttack(a, t, actual);
        return;
      }
    }
    // RELOAD
    if ((a.willReload(mode == GAMEMODE_CHASECAR, forceMelee) ||
            a.hasThrownWeapon && a.extraThrowingWeapons.isNotEmpty) &&
        !forceMelee) {
      if (a.willReload(mode == GAMEMODE_CHASECAR, forceMelee)) {
        a.reload(false);
        str.setText(a.name.toString());
        str.append(" reloads.");
      } else if (a.hasThrownWeapon && a.extraThrowingWeapons.isNotEmpty) {
        a.readyAnotherThrowingWeapon();
        str.setText(a.name.toString());
        str.append(" readies another ");
        str.append(a.getWeapon().getName());
        str.append(".");
      }
      move(16, 1);
      addText(str, gameLog);
      gameLog.newline();
      printParty();
      if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
        printchaseencounter();
      } else {
        printencounter();
      }
      await getKey();
      return;
    } else if (a.hasThrownWeapon) {
      a.hasThrownWeapon = false;
    }
    Attack? attackUsed;
    attackUsed = a.getWeapon().getAttack(
      mode == GAMEMODE_CHASECAR,
      forceMelee,
      forceMelee || !a.canReload(),
    );
    if (attackUsed == null) {
      return;
    }
    bool melee = true;
    if (attackUsed.ranged) {
      melee = false;
    }
    bool sneakAttack = false;
    str.setText(a.name.toString());
    str.append(" ");
    if (mistake != 0) {
      str.append("MISTAKENLY ");
    }
    if (!a.isArmed()) {
      if (a.animalGloss == 0) {
        if (rng.draw(a.getSkill(SKILL_HANDTOHAND) + 1) == 0) {
          str.append("punches");
        } else if (rng.draw(a.getSkill(SKILL_HANDTOHAND)) == 0) {
          str.append("swings at");
        } else if (rng.draw(a.getSkill(SKILL_HANDTOHAND) - 1) == 0) {
          str.append("grapples with");
        } else if (rng.draw(a.getSkill(SKILL_HANDTOHAND) - 2) == 0) {
          str.append("kicks");
        } else if (rng.draw(a.getSkill(SKILL_HANDTOHAND) - 3) == 0) {
          str.append("strikes at");
        } else if (rng.draw(a.getSkill(SKILL_HANDTOHAND) - 4) == 0) {
          str.append("jump kicks");
        } else {
          str.append("gracefully strikes at");
        }
      } else {
        if (a.specialAttack == ATTACK_CANNON) {
          str.append("fires a 120mm shell at");
          melee = false;
        } else if (a.specialAttack == ATTACK_FLAME) {
          str.append("breathes fire at");
        } else if (a.specialAttack == ATTACK_SUCK) {
          str.append("stabs");
        } else {
          str.append("bites");
        }
      }
    } else {
      if (attackUsed.canBackstab && a.align == ALIGN_LIBERAL && mistake == 0) {
        if (t.cantBluff < 1 && siteAlarm < 1) {
          sneakAttack = true;
          str.append("sneaks up on");
          if (siteAlarmTimer > 10 || siteAlarmTimer < 0) {
            siteAlarmTimer = 10;
          }
          t.cantBluff = 2;
        }
      }
      if (!sneakAttack) {
        str.append(attackUsed.attackDescription);
        siteAlarm = 1;
      }
    }
    str.append(" ");
    str.append(t.name.toString());
    if (aimchoice == AIM_PREFERENCE_LIMBS) {
      if (t.type == CREATURE_TANK) {
        str.append("'s treads");
      } else {
        str.append("'s legs");
      }
    } else if (aimchoice == AIM_PREFERENCE_HEART) {
      if (t.type == CREATURE_TANK) {
        str.append("'s front");
      } else {
        str.append("'s chest");
      }
    } else {
      if (t.type == CREATURE_TANK) {
        str.append("'s turret");
      } else {
        str.append("'s head");
      }
    }
    move(16, 1);
    addText(str, gameLog);
    str.setText("");
    if (a.isArmed() && !a.isAnimal && !attackUsed.thrown) {
      str.append(" with a ");
      str.append(a.getWeapon().getNameVariant(1));
    }
    str.append("!");
    addText(str, gameLog);
    gameLog.newline();
    await getKey();
    if (playerAttack) {
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    } else {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
    }
    str.setText(a.name.toString());
    int bonus = 0;
    // SKILL EFFECTS
    final wsk = attackUsed.skill;
    // Basic roll
    final aroll = Value<int>(a.skillRoll(wsk));
    final droll = Value<int>(t.skillRoll(SKILL_DODGE) ~/ 2);
    // Founders are better dodgers
    if (istargetfounder != 0) {
      droll.value = t.skillRoll(SKILL_DODGE) * 3 ~/ 4;
    }
    if (sneakAttack) {
      droll.value = t.attributeRoll(ATTRIBUTE_WISDOM) ~/ 2;
      aroll.value += a.skillRoll(SKILL_STEALTH);
      a.train(wsk, 10, 99);
    } else {
      t.train(SKILL_DODGE, aroll.value * 2, 99);
      a.train(wsk, droll.value * 2 + 5, 99);
    }
    // Hostages interfere with attack
    if (t.prisoner != null) {
      bonus -= rng.draw(10);
    }
    if (a.prisoner != null) {
      aroll.value -= rng.draw(10);
    }
    // Injured people suck at attacking, are like fish in a barrel to attackers
    healthModRoll(aroll, a);
    healthModRoll(droll, t);
    // If in a foot chance, double the debilitating effect of injuries
    if (mode == GAMEMODE_CHASEFOOT) {
      healthModRoll(aroll, a);
      healthModRoll(droll, t);
    }
    // Prevent negative rolls
    if (aroll.value < 0) {
      aroll.value = 0;
    }
    if (droll.value < 0) {
      droll.value = 0;
    }
    // Weapon accuracy bonuses and penalties
    bonus += attackUsed.accuracyBonus;
    // USE BULLETS
    int bursthits = 0;
    int thrownweapons = 0;
    if (!a.isArmed()) {
      // Martial arts multi-strikes
      bursthits = 1 + rng.draw(a.getSkill(SKILL_HANDTOHAND) ~/ 3 + 1);
      if (bursthits > 5) {
        bursthits = 5;
      }
      if (a.animalGloss != 0) {
        bursthits = 1;
      }
    } else {
      int nofire = 0;
      if (mode == GAMEMODE_SITE &&
          rng.draw(100) < attackUsed.fire.chanceCausesDebris) {
        final change = SiteChange.at(locx, locy, locz, SITEBLOCK_DEBRIS);
        locations[curSite].changes.add(SiteChange.copy(change));
      }
      // Battlesuit, magic, and powers have a chance of not causing fires if the user is skilled enough. Other weapons cause fires because the LCS might want to.
      if (wsk == SKILL_BATTLESUIT ||
          wsk == SKILL_MAGIC ||
          wsk == SKILL_POWERS) {
        if (a.skillRoll(wsk) >= DIFFICULTY_CHALLENGING) {
          nofire = 1;
        }
      }
      // Now, fire
      if (mode == GAMEMODE_SITE &&
          rng.draw(100) < attackUsed.fire.chance &&
          nofire == 0) {
        // Fire!
        // Enemy fire breath can ignite a site without framing the squad.
        if (igniteAttackTile() && playerAttack) {
          siteCrime += 3;
          addJuice(a, 5, 500);
          criminalizeParty(LAWFLAG_ARSON);
          siteStory!.crime.add(CRIME_ARSON);
        }
      }
      for (int i = 0; i < attackUsed.numberAttacks; i++) {
        if (attackUsed.usesAmmo) {
          if (a.getWeapon().getAmmoamount() > 0) {
            a.getWeapon().decreaseAmmo(1);
          } else {
            break;
          }
        } else if (attackUsed.thrown) {
          if (a.countWeapons() - thrownweapons > 0) {
            thrownweapons++;
          } else {
            break;
          }
        }
        if (sneakAttack) {
          bursthits = 1;
          break;
        }
        // Each shot in a burst is increasingly less likely to hit
        if (aroll.value + bonus - i * attackUsed.successiveAttacksDifficulty >
            droll.value) {
          bursthits++;
        }
      }
    }
    // HIT!
    if (aroll.value + bonus > droll.value + anatdifficulty + istargetfounder) {
      if (sneakAttack) {
        str.append(" stabs the ");
      } else {
        str.append(" hits the ");
      }
      int w = 0;
      bool canhit = false;
      for (w = 0; w < BODYPARTNUM; w++) {
        if (t.wound[w] & WOUND_CLEANOFF == 0 &&
            t.wound[w] & WOUND_NASTYOFF == 0) {
          canhit = true;
          break;
        }
      }
      do {
        int maxw = 0;
        int minw = 0;
        if (aimchoice == AIM_PREFERENCE_LIMBS) {
          if (mode == GAMEMODE_CHASECAR) {
            maxw = 12;
            minw = 8;
          } else {
            maxw = 9;
            minw = 0;
          }
        } else if (aimchoice == AIM_PREFERENCE_HEART) {
          maxw = 12;
          if (mode == GAMEMODE_CHASECAR) {
            minw = 8;
          } else {
            if (aroll.value + bonus > droll.value + 4 &&
                    aimchoice != AIM_PREFERENCE_LIMBS ||
                mode == GAMEMODE_CHASECAR) {
              minw = 4;
            }
            if (aroll.value + bonus > droll.value + 8 &&
                (t.wound[BODYPART_HEAD] & (WOUND_CLEANOFF | WOUND_NASTYOFF) ==
                        0 ||
                    t.wound[BODYPART_BODY] &
                            (WOUND_CLEANOFF | WOUND_NASTYOFF) ==
                        0)) {
              minw = 8;
            }
            if (sneakAttack) {
              minw = 8;
              maxw = 11;
            }
          }
        } else if (aimchoice == AIM_PREFERENCE_HEAD) {
          maxw = 12;
          if (aroll.value + bonus > droll.value + 3 &&
                  aimchoice != AIM_PREFERENCE_LIMBS ||
              mode == GAMEMODE_CHASECAR) {
            minw = 4;
          }
          if (aroll.value + bonus > droll.value + 6 &&
              (t.wound[BODYPART_HEAD] & (WOUND_CLEANOFF | WOUND_NASTYOFF) ==
                      0 ||
                  t.wound[BODYPART_BODY] & (WOUND_CLEANOFF | WOUND_NASTYOFF) ==
                      0)) {
            minw = 8;
          }
          if (sneakAttack) {
            minw = 10;
          }
          if (aroll.value + bonus > droll.value + 10 &&
              t.wound[BODYPART_HEAD] & (WOUND_CLEANOFF | WOUND_NASTYOFF) == 0) {
            minw = 12;
          }
        }
        w = minw + rng.draw(1 + (maxw - minw));
        switch (w) {
          case 12:
            w = BODYPART_HEAD;
          case 11:
          case 10:
          case 9:
          case 8:
            w = BODYPART_BODY;
          case 7:
          case 3:
            w = BODYPART_ARM_RIGHT;
          case 6:
          case 2:
            w = BODYPART_ARM_LEFT;
          case 5:
          case 1:
            w = BODYPART_LEG_RIGHT;
          case 4:
          case 0:
            w = BODYPART_LEG_LEFT;
        }
      } while ((t.wound[w] & WOUND_CLEANOFF != 0 ||
              t.wound[w] & WOUND_NASTYOFF != 0) &&
          canhit);
      if (t.animalGloss == ANIMALGLOSS_TANK) {
        switch (w) {
          case BODYPART_HEAD:
            str.append("turret");
          case BODYPART_BODY:
            str.append("front");
          case BODYPART_ARM_RIGHT:
            str.append("right side");
          case BODYPART_ARM_LEFT:
            str.append("left side");
          case BODYPART_LEG_RIGHT:
            str.append("right tread");
          case BODYPART_LEG_LEFT:
            str.append("left tread");
        }
      } else if (t.animalGloss == ANIMALGLOSS_ANIMAL) {
        switch (w) {
          case BODYPART_HEAD:
            str.append("head");
          case BODYPART_BODY:
            str.append("body");
          case BODYPART_ARM_RIGHT:
            str.append("right front leg");
          case BODYPART_ARM_LEFT:
            str.append("left front leg");
          case BODYPART_LEG_RIGHT:
            str.append("right rear leg");
          case BODYPART_LEG_LEFT:
            str.append("left rear leg");
        }
      } else {
        switch (w) {
          case BODYPART_HEAD:
            str.append("head");
          case BODYPART_BODY:
            str.append("body");
          case BODYPART_ARM_RIGHT:
            str.append("right arm");
          case BODYPART_ARM_LEFT:
            str.append("left arm");
          case BODYPART_LEG_RIGHT:
            if (mode != GAMEMODE_CHASECAR) {
              str.append("right leg");
            } else {
              str.append("car");
              aroll.value = -20;
            }
          case BODYPART_LEG_LEFT:
            if (mode != GAMEMODE_CHASECAR) {
              str.append("left leg");
            } else {
              str.append("car");
              aroll.value = -20;
            }
        }
      }
      // show multiple hits
      if (bursthits > 1 && a.isArmed()) {
        str.append(", ");
        if (!a.isArmed()) {
          str.append("striking");
        } else {
          str.append(attackUsed.hitDescription);
        }
        switch (bursthits) {
          case 1:
            break;
          case 2:
            str.append(" twice");
          case 3:
            str.append(" three times");
          case 4:
            str.append(" four times");
          case 5:
            str.append(" five times");
          default:
            str.append(" $bursthits times");
        }
      } else if (attackUsed.alwaysDescribeHit) {
        str.append(", ");
        str.append(attackUsed.hitDescription);
      }
      final damtype = Value<int>(0);
      final damamount = Value<int>(0);
      int strengthmin = 1;
      int strengthmax = 1;
      int severtype = -1;
      int damagearmor = 0;
      int armorpiercing = 0;
      if (!a.isArmed()) {
        strengthmin = 5;
        strengthmax = 10;
        while (bursthits != 0) {
          damamount.value +=
              rng.draw(5 + a.getSkill(SKILL_HANDTOHAND)) +
              1 +
              a.getSkill(SKILL_HANDTOHAND);
          bursthits--;
        }
        if (a.animalGloss == 0) {
          damtype.value |= WOUND_BRUISED;
        } else {
          if (a.specialAttack == ATTACK_CANNON) {
            damamount.value = rng.draw(5000) + 5000;
            armorpiercing = 20;
            damtype.value |= WOUND_BURNED;
            damtype.value |= WOUND_TORN;
            damtype.value |= WOUND_SHOT;
            damtype.value |= WOUND_BLEEDING;
            strengthmin = 0;
            strengthmax = 0;
          } else if (a.specialAttack == ATTACK_FLAME) {
            damtype.value |= WOUND_BURNED;
          } else if (a.specialAttack == ATTACK_SUCK) {
            damtype.value |= WOUND_CUT;
          } else {
            damtype.value |= WOUND_TORN;
          }
          severtype = WOUND_NASTYOFF;
        }
      } else {
        if (attackUsed.bruises) {
          damtype.value |= WOUND_BRUISED;
        }
        if (attackUsed.cuts) {
          damtype.value |= WOUND_CUT;
        }
        if (attackUsed.burns) {
          damtype.value |= WOUND_BURNED;
        }
        if (attackUsed.tears) {
          damtype.value |= WOUND_TORN;
        }
        if (attackUsed.shoots) {
          damtype.value |= WOUND_SHOT;
        }
        if (attackUsed.bleeding) {
          damtype.value |= WOUND_BLEEDING;
        }
        strengthmin = attackUsed.strengthMin;
        strengthmax = attackUsed.strengthMax;
        severtype = attackUsed.severtype;
        int localRandom = attackUsed.randomDamage;
        int fixed = attackUsed.fixedDamage;
        if (sneakAttack) {
          fixed += 100;
        }
        if (bursthits >= attackUsed.critical.hitsRequired &&
            rng.draw(100) < attackUsed.critical.chance) {
          if (attackUsed.critical.randomDamageDefined) {
            localRandom = attackUsed.critical.randomDamage;
          }
          if (attackUsed.critical.fixedDamageDefined) {
            fixed = attackUsed.critical.fixedDamage;
          }
          if (attackUsed.critical.severtypeDefined) {
            severtype = attackUsed.critical.severtype;
          }
        }
        while (bursthits > 0) {
          damamount.value += rng.draw(localRandom) + fixed;
          bursthits--;
        }
        damagearmor = attackUsed.damagesArmor ? 1 : 0;
        armorpiercing = attackUsed.armorpiercing;
      }
      final mod = Value<int>(0);
      if (strengthmax > strengthmin) {
        // Melee attacks: Maximum strength bonus, minimum
        // strength to deliver full damage
        int strength = a.attributeRoll(ATTRIBUTE_STRENGTH);
        if (strength > strengthmax) {
          strength = (strengthmax + strength) ~/ 2;
        }
        mod.value += strength - strengthmin;
        armorpiercing += (strength - strengthmin) ~/ 4;
      }
      // SKILL BONUS FOR GOOD ROLL
      mod.value += aroll.value - droll.value;
      // DO THE HEALTH MOD ON THE WOUND
      mod.value -= t.attributeRoll(ATTRIBUTE_HEALTH);
      // Health and poor accuracy will only avoid critical hits, not stop low-damage attacks
      if (mod.value < 0) {
        mod.value = 0;
      }
      damageMod(
        t,
        damtype,
        damamount,
        w,
        armorpiercing,
        mod,
        bypassPercent: attackUsed.armorPenetration,
      );
      // Anatomy happens after armor reduces damage
      switch (w) {
        case BODYPART_HEAD:
          damamount.value += damamount.value ~/ 2;
        case BODYPART_BODY:
          damamount.value += damamount.value ~/ 4;
        case BODYPART_ARM_RIGHT:
        case BODYPART_ARM_LEFT:
          damamount.value ~/= 2;
        case BODYPART_LEG_RIGHT:
        case BODYPART_LEG_LEFT:
          damamount.value -= damamount.value ~/ 4;
      }
      // Scientific knowledge acts as magic defense
      if (wsk == SKILL_MAGIC) {
        damamount.value += 5 - t.getSkill(SKILL_SCIENCE);
        if (damamount.value < 0) {
          damamount.value = 0;
        }
      }
      if (mode == GAMEMODE_CHASECAR &&
          (w == BODYPART_LEG_LEFT || w == BODYPART_LEG_RIGHT)) {
        damamount.value = 0;
      }
      if (damamount.value > 0) {
        Creature? target;
        if (t.squadId != -1 &&
            istargetfounder == -1 &&
            (damamount.value > t.blood || damamount.value >= 10) &&
            (w == BODYPART_HEAD || w == BODYPART_BODY)) {
          // Oh Noes!!!! Find a liberal to jump in front of the bullet!!!
          for (int i = 0; i < 6; i++) {
            if (activeSquad!.squad[i] == null) {
              break;
            }
            if (activeSquad!.squad[i] == t) {
              break;
            }
            if (activeSquad!.squad[i]!.getAttribute(ATTRIBUTE_HEART, true) >
                    8 &&
                activeSquad!.squad[i]!.getAttribute(ATTRIBUTE_AGILITY, true) >
                    4) {
              target = activeSquad!.squad[i];
              clearMessageArea(true);
              setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              move(16, 1);
              addText(target!.name, gameLog);
              if (!t.alive) {
                addText(" misguidedly", gameLog);
              } else {
                addText(" heroically", gameLog);
              }
              addText(" shields ", gameLog);
              addText(t.name, gameLog);
              if (!t.alive) {
                addText("'s corpse", gameLog);
              }
              addText("!", gameLog);
              gameLog.newline();
              addJuice(target, 10, 1000);
              await getKey();
              break;
            }
          }
        }
        target ??= t;

        target.wound[w] |= damtype.value;
        int severamount = 100;
        switch (w) {
          case BODYPART_HEAD:
            severamount = 100;
          case BODYPART_BODY:
            severamount = 1000;
          case BODYPART_ARM_RIGHT:
            severamount = 200;
          case BODYPART_ARM_LEFT:
            severamount = 200;
          case BODYPART_LEG_RIGHT:
            severamount = 400;
          case BODYPART_LEG_LEFT:
            severamount = 400;
        }
        if (severtype != -1 && damamount.value >= severamount) {
          target.wound[w] |= severtype;
        }
        if (w != BODYPART_HEAD &&
            w != BODYPART_BODY &&
            target.blood - damamount.value <= 0 &&
            target.blood > 0) {
          do {
            if (rng.draw(100) < attackUsed.noDamageReductionForLimbsChance) {
              break;
            } else {
              damamount.value >>= 1;
            }
          } while (target.blood - damamount.value <= 0);
        }
        if (damagearmor != 0) {
          armorDamage(target.getArmor(), w, damamount.value);
        }
        final bloodBefore = target.blood;
        target.blood -= damamount.value;
        attackUsed.applyHitEffects(a, target, bloodBefore);
        levelMap[locx][locy][locz].flag |= SITEBLOCK_BLOODY;
        if (target.wound[BODYPART_HEAD] & WOUND_CLEANOFF != 0 ||
            target.wound[BODYPART_BODY] & WOUND_CLEANOFF != 0 ||
            target.wound[BODYPART_HEAD] & WOUND_NASTYOFF != 0 ||
            target.wound[BODYPART_BODY] & WOUND_NASTYOFF != 0 ||
            target.blood <= 0) {
          if (w == BODYPART_HEAD &&
                  target.wound[BODYPART_HEAD] & WOUND_NASTYOFF != 0 ||
              w == BODYPART_BODY &&
                  target.wound[BODYPART_BODY] & WOUND_NASTYOFF != 0) {
            bloodBlast(target.getArmor());
          }
          final alreadydead = !target.alive ? 1 : 0;
          if (alreadydead == 0) {
            await target.die();
            target.setLiberalDeath(LIBERALDEATH_COMBAT_GENERAL);
            if (target.type == CREATURE_TERRAVITAE_LEADER) {
              if (w == BODYPART_HEAD) {
                newsStories.add(
                  tvLeaderDiesStory(target, TVDEATH_COMBAT_SHOT_HEAD)!,
                );
              } else {
                newsStories.add(
                  tvLeaderDiesStory(target, TVDEATH_COMBAT_SHOT_HEART)!,
                );
              }
            } else if (target.type == CREATURE_MAFIA_DON) {
              if (target.align == ALIGN_CONSERVATIVE) {
                offendedMafia++;
              }
              factionArmyWeakening(SIEGE_MAFIA, 1);
            }
            awardKillJuice(a, target);
            if (target.squadId != -1) {
              if (target.align == 1) {
                statDead++;
              }
            } else if (target.enemy() &&
                (t.animalGloss != ANIMALGLOSS_ANIMAL ||
                    laws[LAW_ANIMALRESEARCH] == 2)) {
              statKills++;
              if (locations[curSite].siege.siege != 0) {
                locations[curSite].siege.kills++;
              }
              if (locations[curSite].siege.siege != 0 &&
                  t.animalGloss == ANIMALGLOSS_TANK) {
                locations[curSite].siege.tanks--;
              }
              if (locations[curSite].renting == RENTING_CCS) {
                if (target.type == CREATURE_CCS_ARCHCONSERVATIVE) {
                  ccsBossKills++;
                }
                ccsSiegeKills++;
              }
              if (locations[curSite].type == SITE_EVIL_SUPERVILLAIN) {
                if (target.type == CREATURE_SUPERVILLAIN) {
                  supervillainKills++;
                }
              }
            }
            if (target.squadId == -1 &&
                (target.animalGloss != ANIMALGLOSS_ANIMAL ||
                    laws[LAW_ANIMALRESEARCH] == 2) &&
                !sneakAttack) {
              siteCrime += 10;
              siteStory!.crime.add(CRIME_KILLEDSOMEBODY);
              if (a.squadId != -1) {
                criminalizeParty(LAWFLAG_MURDER);
                await checkMurdererOffense(LAWFLAG_MURDER);
              }
            }
          }
          if (w == BODYPART_HEAD &&
              target.wound[BODYPART_HEAD] & WOUND_CLEANOFF != 0) {
            str.append(" CUTTING IT OFF!");
          } else if (w == BODYPART_BODY &&
              target.wound[BODYPART_BODY] & WOUND_CLEANOFF != 0) {
            str.append(" CUTTING IT IN HALF!");
          } else if (w == BODYPART_HEAD &&
              target.wound[BODYPART_HEAD] & WOUND_NASTYOFF != 0) {
            str.append(" BLOWING IT APART!");
          } else if (w == BODYPART_BODY &&
              target.wound[BODYPART_BODY] & WOUND_NASTYOFF != 0) {
            str.append(" BLOWING IT IN HALF!");
          } else {
            str.append(attackUsed.hitPunctuation);
          }
          move(17, 1);
          if (playerAttack) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          }
          addText(str, gameLog);
          gameLog.newline();
          await getKey();
          if (alreadydead == 0) {
            await severLoot(t, groundLoot);
            clearMessageArea(true);
            addDeathMessage(target);
            await getKey();
            if (target.prisoner != null) {
              await freehostage(t, 1);
            }
          }
        } else {
          if (target.wound[w] & WOUND_CLEANOFF != 0) {
            str.append(" CUTTING IT OFF!");
          } else if (target.wound[w] & WOUND_NASTYOFF != 0) {
            str.append(" BLOWING IT OFF!");
          } else {
            str.append(attackUsed.hitPunctuation);
          }
          if (target.wound[w] & WOUND_NASTYOFF != 0) {
            bloodBlast(target.getArmor());
          }
          if (playerAttack) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          }
          move(17, 1);
          addText(str, gameLog);
          gameLog.newline();
          printParty();
          if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
            printchaseencounter();
          } else {
            printencounter();
          }
          await getKey();
          // SPECIAL WOUNDS
          if (target.wound[w] & (WOUND_CLEANOFF | WOUND_NASTYOFF) == 0 &&
              target.animalGloss == 0) {
            int heavydam = 0;
            int breakdam = 0;
            int pokedam = 0;
            if (damamount.value >= 12) {
              if (damtype.value & WOUND_SHOT != 0) {
                heavydam = 1;
              }
              if (damtype.value & WOUND_BURNED != 0) {
                heavydam = 1;
              }
              if (damtype.value & WOUND_TORN != 0) {
                heavydam = 1;
              }
              if (damtype.value & WOUND_CUT != 0) {
                heavydam = 1;
              }
            }
            if (damamount.value >= 10) {
              if (damtype.value & WOUND_SHOT != 0) {
                pokedam = 1;
              }
              if (damtype.value & WOUND_TORN != 0) {
                pokedam = 1;
              }
              if (damtype.value & WOUND_CUT != 0) {
                pokedam = 1;
              }
            }
            if (damtype.value & WOUND_BRUISED != 0 && damamount.value >= 50) {
              breakdam = 1;
            }
            if (damtype.value & WOUND_SHOT != 0 && damamount.value >= 50) {
              breakdam = 1;
            }
            if (damtype.value & WOUND_TORN != 0 && damamount.value >= 50) {
              breakdam = 1;
            }
            if (damtype.value & WOUND_CUT != 0 && damamount.value >= 50) {
              breakdam = 1;
            }
            if (w == BODYPART_HEAD) {
              clearMessageArea(true);
              if (playerAttack) {
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              } else {
                setColor(COLOR_RED, COLOR_BLACK, true, false);
              }
              switch (rng.draw(7)) {
                case 0:
                  if ((target.special[SPECIALWOUND_RIGHTEYE] != 0 ||
                          target.special[SPECIALWOUND_LEFTEYE] != 0 ||
                          target.special[SPECIALWOUND_NOSE] != 0) &&
                      heavydam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s face is blasted off!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("'s face is burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s face is torn off!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("'s face is cut away!", gameLog);
                    } else {
                      addText("'s face is removed!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_RIGHTEYE] = 0;
                    target.special[SPECIALWOUND_LEFTEYE] = 0;
                    target.special[SPECIALWOUND_NOSE] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
                case 1:
                  if (target.special[SPECIALWOUND_TEETH] > 0) {
                    int teethminus = rng.draw(TOOTHNUM) + 1;
                    if (teethminus > target.special[SPECIALWOUND_TEETH]) {
                      teethminus = target.special[SPECIALWOUND_TEETH];
                    }
                    move(16, 1);
                    if (teethminus > 1) {
                      if (teethminus == target.special[SPECIALWOUND_TEETH]) {
                        addText("All ", gameLog);
                      }
                      addText(teethminus, gameLog);
                      addText(" of ", gameLog);
                      addText(target.name, gameLog);
                      addText("'s teeth are ", gameLog);
                    } else if (target.special[SPECIALWOUND_TEETH] > 1) {
                      addText("One of ", gameLog);
                      addText(target.name, gameLog);
                      addText("'s teeth is ", gameLog);
                    } else {
                      addText(target.name, gameLog);
                      addText("'s last tooth is ", gameLog);
                    }
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("shot out!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("gouged out!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("cut out!", gameLog);
                    } else {
                      addText("knocked out!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_TEETH] -= teethminus;
                  }
                case 2:
                  if (target.special[SPECIALWOUND_RIGHTEYE] != 0 &&
                      heavydam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s right eye is blasted out!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("'s right eye is burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s right eye is torn out!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("'s right eye is poked out!", gameLog);
                    } else {
                      addText("'s right eye is removed!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_RIGHTEYE] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 3:
                  if (target.special[SPECIALWOUND_LEFTEYE] != 0 &&
                      heavydam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s left eye is blasted out!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("'s left eye is burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s left eye is torn out!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("'s left eye is poked out!", gameLog);
                    } else {
                      addText("'s left eye is removed!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_LEFTEYE] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 4:
                  if (target.special[SPECIALWOUND_TONGUE] != 0 &&
                      heavydam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s tongue is blasted off!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("'s tongue is burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s tongue is torn out!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("'s tongue is cut off!", gameLog);
                    } else {
                      addText("'s tongue is removed!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_TONGUE] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 5:
                  if (target.special[SPECIALWOUND_NOSE] != 0 && heavydam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s nose is blasted off!", gameLog);
                    } else if (damtype.value & WOUND_BURNED != 0) {
                      addText("'s nose is burned away!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s nose is torn off!", gameLog);
                    } else if (damtype.value & WOUND_CUT != 0) {
                      addText("'s nose is cut off!", gameLog);
                    } else {
                      addText("'s nose is removed!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_NOSE] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 6:
                  if (target.special[SPECIALWOUND_NECK] != 0 && breakdam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s neck bones are shattered!", gameLog);
                    } else {
                      addText("'s neck is broken!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_NECK] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
              }
            }
            if (w == BODYPART_BODY) {
              clearMessageArea(true);
              if (playerAttack) {
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              } else {
                setColor(COLOR_RED, COLOR_BLACK, true, false);
              }
              switch (rng.draw(11)) {
                case 0:
                  if (target.special[SPECIALWOUND_UPPERSPINE] != 0 &&
                      breakdam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s upper spine is shattered!", gameLog);
                    } else {
                      addText("'s upper spine is broken!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_UPPERSPINE] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
                case 1:
                  if (target.special[SPECIALWOUND_LOWERSPINE] != 0 &&
                      breakdam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s lower spine is shattered!", gameLog);
                    } else {
                      addText("'s lower spine is broken!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_LOWERSPINE] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
                case 2:
                  if (target.special[SPECIALWOUND_RIGHTLUNG] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s right lung is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s right lung is torn!", gameLog);
                    } else {
                      addText("'s right lung is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_RIGHTLUNG] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
                case 3:
                  if (target.special[SPECIALWOUND_LEFTLUNG] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s left lung is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s left lung is torn!", gameLog);
                    } else {
                      addText("'s left lung is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_LEFTLUNG] = 0;
                    if (target.blood > 20) {
                      target.blood = 20;
                    }
                  }
                case 4:
                  if (target.special[SPECIALWOUND_HEART] != 0 && pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s heart is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s heart is torn!", gameLog);
                    } else {
                      addText("'s heart is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_HEART] = 0;
                    if (target.blood > 3) {
                      target.blood = 3;
                    }
                  }
                case 5:
                  if (target.special[SPECIALWOUND_LIVER] != 0 && pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s liver is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s liver is torn!", gameLog);
                    } else {
                      addText("'s liver is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_LIVER] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 6:
                  if (target.special[SPECIALWOUND_STOMACH] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s stomach is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s stomach is torn!", gameLog);
                    } else {
                      addText("'s stomach is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_STOMACH] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 7:
                  if (target.special[SPECIALWOUND_RIGHTKIDNEY] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s right kidney is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s right kidney is torn!", gameLog);
                    } else {
                      addText("'s right kidney is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_RIGHTKIDNEY] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 8:
                  if (target.special[SPECIALWOUND_LEFTKIDNEY] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s left kidney is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s left kidney is torn!", gameLog);
                    } else {
                      addText("'s left kidney is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_LEFTKIDNEY] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 9:
                  if (target.special[SPECIALWOUND_SPLEEN] != 0 &&
                      pokedam != 0) {
                    move(16, 1);
                    addText(target.name, gameLog);
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("'s spleen is blasted!", gameLog);
                    } else if (damtype.value & WOUND_TORN != 0) {
                      addText("'s spleen is torn!", gameLog);
                    } else {
                      addText("'s spleen is punctured!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_SPLEEN] = 0;
                    if (target.blood > 50) {
                      target.blood = 50;
                    }
                  }
                case 10:
                  if (target.special[SPECIALWOUND_RIBS] > 0 && breakdam != 0) {
                    int ribminus = rng.draw(RIBNUM) + 1;
                    if (ribminus > target.special[SPECIALWOUND_RIBS]) {
                      ribminus = target.special[SPECIALWOUND_RIBS];
                    }
                    move(16, 1);
                    if (ribminus > 1) {
                      if (ribminus == target.special[SPECIALWOUND_RIBS]) {
                        addText("All ", gameLog);
                      }
                      addText(ribminus, gameLog);
                      addText(" of ", gameLog);
                      addText(target.name, gameLog);
                      addText("'s ribs are ", gameLog);
                    } else if (target.special[SPECIALWOUND_RIBS] > 1) {
                      addText("One of ", gameLog);
                      addText(target.name, gameLog);
                      addText("'s rib is ", gameLog);
                    } else {
                      addText(target.name, gameLog);
                      addText("'s last unbroken rib is ", gameLog);
                    }
                    if (damtype.value & WOUND_SHOT != 0) {
                      addText("shot apart!", gameLog);
                    } else {
                      addText("broken!", gameLog);
                    }
                    gameLog.newline();
                    await getKey();
                    target.special[SPECIALWOUND_RIBS] -= ribminus;
                  }
              }
            }
            await severLoot(target, groundLoot);
          }
        }
      } else {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        str.append(" to no effect.");
        move(17, 1);
        addText(str, gameLog);
        gameLog.newline();
        printParty();
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        await getKey();
      }
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      if (melee && canCounterMelee(t, droll.value - aroll.value)) {
        str.setText(t.name.toString());
        str.append(" knocks the blow aside and counters!");
        move(17, 1);
        addText(str, gameLog);
        gameLog.newline();
        await getKey();
        playerAttack = !playerAttack;
        final actualDummy = Value<int>(0);
        await attack(t, a, 0, actualDummy, t.getAimPreference(), true);
        playerAttack = !playerAttack;
      } else {
        if (sneakAttack) {
          str.setText(t.name.toString());
          switch (rng.draw(4)) {
            case 0:
              str.append(" notices at the last moment!");
            case 1:
              str.append(" wasn't born yesterday!");
            case 2:
              str.append(" spins and blocks the attack!");
            default:
              str.append(" jumps back and cries out in alarm!");
          }
          siteAlarm = 1;
        } else if (t.skillCheck(SKILL_DODGE, DIFFICULTY_AVERAGE)) {
          str.setText(t.name.toString());
          switch (rng.draw(4)) {
            case 0:
              str.append(" gracefully dives to avoid the attack!");
            case 1:
              str.append(" does the Matrix-dodge!");
            case 2:
              str.append(" leaps for cover!");
            default:
              str.append(" avoids the attack with no difficulty at all!");
          }
        } else {
          str.append(" misses.");
        }
        move(17, 1);
        addText(str, gameLog);
        gameLog.newline();
        printParty();
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        await getKey();
      }
    }
    for (; thrownweapons > 0; thrownweapons--) {
      if (a.hasThrownWeapon) {
        a.readyAnotherThrowingWeapon();
      }
      a.dropWeapon(null);
    }
    actual.value = 1;
    return;
  }

  void healthModRoll(Value<int> aroll, Creature a) {
    if (a.special[SPECIALWOUND_RIGHTEYE] != 1) {
      aroll.value -= rng.draw(2);
    }
    if (a.special[SPECIALWOUND_LEFTEYE] != 1) {
      aroll.value -= rng.draw(2);
    }
    if (a.special[SPECIALWOUND_RIGHTEYE] != 1 &&
        a.special[SPECIALWOUND_LEFTEYE] != 1) {
      aroll.value -= rng.draw(20);
    }
    if (a.special[SPECIALWOUND_RIGHTLUNG] != 1) {
      aroll.value -= rng.draw(8);
    }
    if (a.special[SPECIALWOUND_LEFTLUNG] != 1) {
      aroll.value -= rng.draw(8);
    }
    if (a.special[SPECIALWOUND_HEART] != 1) {
      aroll.value -= rng.draw(10);
    }
    if (a.special[SPECIALWOUND_LIVER] != 1) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_STOMACH] != 1) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_RIGHTKIDNEY] != 1) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_LEFTKIDNEY] != 1) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_SPLEEN] != 1) {
      aroll.value -= rng.draw(4);
    }
    if (a.special[SPECIALWOUND_LOWERSPINE] != 1) {
      aroll.value -= rng.draw(100);
    }
    if (a.special[SPECIALWOUND_UPPERSPINE] != 1) {
      aroll.value -= rng.draw(200);
    }
    if (a.special[SPECIALWOUND_NECK] != 1) {
      aroll.value -= rng.draw(300);
    }
    if (a.special[SPECIALWOUND_RIBS] < RIBNUM) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_RIBS] < RIBNUM ~/ 2) {
      aroll.value -= rng.draw(5);
    }
    if (a.special[SPECIALWOUND_RIBS] == 0) {
      aroll.value -= rng.draw(5);
    }
  }

  bool canCounterMelee(Creature defender, int missMargin) =>
      missMargin > 10 &&
      defender.blood > 70 &&
      (defender.animalGloss == ANIMALGLOSS_NONE || defender.isAnimal) &&
      defender.isArmed() &&
      defender.getWeapon().getAttack(false, true, true) != null;

  void damageMod(
    Creature t,
    Value<int> damtype,
    Value<int> damamount,
    int hitlocation,
    int armorpenetration,
    Value<int> mod, {
    int bypassPercent = 0,
  }) {
    int armor = t.getArmor().getArmor(hitlocation);
    if (t.animalGloss == ANIMALGLOSS_TANK) {
      if (damtype.value != WOUND_BURNED) {
        armor = 15;
      } else {
        armor = 10;
      }
    }
    armor -= t.getArmor().getQuality() - 1;
    if (t.getArmor().isDamaged()) {
      armor -= 1;
    }
    if (armor < 0) {
      armor = 0;
    }
    armor -= armor * bypassPercent ~/ 100;
    final mod2 = armor + rng.draw(armor + 1) - armorpenetration;
    if (mod2 > 0) {
      mod.value -= mod2 * 2;
    }
    if (mod.value > 10) {
      mod.value = 10;
    }
    if (mod.value <= -8) {
      damamount.value >>= 6;
    } else if (mod.value <= -6) {
      damamount.value >>= 5;
    } else if (mod.value <= -4) {
      damamount.value >>= 4;
    } else if (mod.value <= -3) {
      damamount.value >>= 3;
    } else if (mod.value <= -2) {
      damamount.value >>= 2;
    } else if (mod.value <= -1) {
      damamount.value >>= 1;
    } else if (mod.value >= 0) {
      damamount.value = float32(
        damamount.value.toDouble() *
            float32(1.0 + float32(0.200000003 * mod.value.toDouble())),
      ).truncate();
    }
    // Firefighter's bunker gear reduces fire damage by 3/4
    if (damtype.value & WOUND_BURNED != 0 && t.getArmor().hasFireprotection()) {
      // Damaged gear isn't as effective as undamaged gear
      if (t.getArmor().isDamaged()) {
        damamount.value >>= 1;
      } else {
        damamount.value >>= 2;
      }
    }
    if (damamount.value < 0) {
      damamount.value = 0;
    }
  }

  Future<void> specialAttack(Creature a, Creature t, Value<int> actual) async {
    const s = "";
    const List<String> judgeDebate = <String>[
      "debates the death penalty with",
      "debates gay rights with",
      "debates free speech with",
      "debates the Second Amendment with",
    ];
    const List<String> conservativeCeoDebate = <String>[
      "explains the derivatives market to",
      "justifies voodoo economics to",
      "extols the Reagan presidency to",
      "argues about tax cuts with",
      "explains Conservative philosophy to",
      "extends a dinner invitation to",
      "offers a VP position to",
      "shows a \$1000 bill to",
      "debates fiscal policy with",
      "offers stock options to",
    ];
    const List<String> otherCeoDebate = <String>[
      "debates fiscal policy with",
      "derides voodoo economics to",
      "dismisses the Reagan presidency to",
      "argues about tax cuts with",
      "explains Liberal philosophy to",
    ];
    const List<String> conservativePoliticianDebate = <String>[
      "debates the death penalty with",
      "debates gay rights with",
      "debates free speech with",
      "debates the Second Amendment with",
      "justifies voodoo economics to",
      "extols the Reagan presidency to",
      "argues about tax cuts with",
      "explains Conservative philosophy to",
      "extends a dinner invitation to",
      "debates fiscal policy with",
      "chats warmly with",
      "smiles at",
    ];
    const List<String> otherPoliticianDebate = <String>[
      "debates the death penalty with",
      "debates gay rights with",
      "debates free speech with",
      "debates the Second Amendment with",
      "derides voodoo economics to",
      "dismisses the Reagan presidency to",
      "argues about tax cuts with",
      "explains Liberal philosophy to",
      "extends a dinner invitation to",
      "debates fiscal policy with",
      "chats warmly with",
      "smiles at",
    ];
    const List<String> mediaDebate = <String>[
      "winks at",
      "smiles at",
      "smirks at",
      "chats warmly with",
      "yells slogans at",
    ];
    const List<String> militaryDebate = <String>[
      "recites the Pledge of Allegiance to",
      "debates national security with",
      "debates terrorism with",
      "preaches about veterans to",
      "explains military spending to",
    ];
    const List<String> policeDebate = <String>[
      "reasons with ",
      "promises a fair trial to ",
      "offers a kind ear to ",
      "urges cooperation from ",
      "offers a hug to ",
      "suggests counseling to ",
      "gives a teddy bear to ",
    ];
    int resist = 0;
    final str = FixedText(200);
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    str.setText(a.name.toString());
    str.append(" ");
    int attack = 0;
    if (a.align != 1) {
      attack =
          a.attributeRoll(ATTRIBUTE_WISDOM) +
          t.getAttribute(ATTRIBUTE_WISDOM, false);
    } else if (a.align == 1) {
      attack =
          a.attributeRoll(ATTRIBUTE_HEART) +
          t.getAttribute(ATTRIBUTE_HEART, false);
    }
    switch (a.type) {
      case CREATURE_JUDGE_CONSERVATIVE:
      case CREATURE_JUDGE_LIBERAL:
        str.append(rng.pick(judgeDebate));
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist = t.skillRoll(SKILL_LAW) + t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist = t.skillRoll(SKILL_LAW) + t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.skillRoll(SKILL_LAW);
      case CREATURE_SCIENTIST_EMINENT:
        switch (rng.draw(3)) {
          case 0:
            str.append("debates scientific ethics with");
          case 1:
            if (a.align == -1) {
              str.append("explains the benefits of research to");
            } else {
              str.append("explains ethical research to");
            }
          case 2:
            str.append("discusses the scientific method with");
        }
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist =
              t.skillRoll(SKILL_SCIENCE) + t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist =
              t.skillRoll(SKILL_SCIENCE) + t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.skillRoll(SKILL_SCIENCE);
      case CREATURE_POLITICIAN:
        if (a.align == -1) {
          str.append(rng.pick(conservativePoliticianDebate));
        } else {
          str.append(rng.pick(otherPoliticianDebate));
        }
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist = t.skillRoll(SKILL_LAW) + t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist = t.skillRoll(SKILL_LAW) + t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.skillRoll(SKILL_LAW);
      case CREATURE_CORPORATE_CEO:
        if (a.align == -1) {
          str.append(rng.pick(conservativeCeoDebate));
        } else {
          str.append(rng.pick(otherCeoDebate));
        }
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist =
              t.skillRoll(SKILL_BUSINESS) + t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist =
              t.skillRoll(SKILL_BUSINESS) + t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.skillRoll(SKILL_BUSINESS);
      case CREATURE_RADIOPERSONALITY:
      case CREATURE_NEWSANCHOR:
        str.append(rng.pick(mediaDebate));
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist = t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist = t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.attributeRoll(ATTRIBUTE_CHARISMA);
      case CREATURE_MILITARYOFFICER:
        str.append(rng.pick(militaryDebate));
        str.append(" ");
        str.append(t.name.toString());
        str.append("!");
        if (t.align == 1) {
          resist = t.attributeRoll(ATTRIBUTE_HEART);
        } else {
          resist = t.attributeRoll(ATTRIBUTE_WISDOM);
        }
        attack += a.attributeRoll(ATTRIBUTE_CHARISMA);
      case CREATURE_COP:
        if (a.enemy()) {
          str.append(rng.pick(policeDebate));
          str.append(t.name.toString());
          str.append("!");
          resist = t.attributeRoll(ATTRIBUTE_HEART);
          attack += a.skillRoll(SKILL_PERSUASION);
          break;
        }
        continue fallThrough0To7;
      fallThrough0To7:
      default:
        if (a.getWeapon().hasMusicalAttack() || a.type == CREATURE_COP) {
          switch (rng.draw(5)) {
            case 0:
              str.append("plays a song for");
            case 1:
              str.append("sings to");
            case 2:
              if (a.getWeapon().hasMusicalAttack()) {
                str.append("strums the ");
                str.append(a.getWeapon().getName());
              } else {
                str.append("blows a harmonica");
              }
              str.append(" at");
            case 3:
              if (a.align == 1) {
                str.append("plays protest songs at");
              } else {
                str.append("plays country songs at");
              }
            case 4:
              str.append("rocks out at");
          }
          str.append(" ");
          str.append(t.name.toString());
          str.append("!");
          attack = a.skillRoll(SKILL_MUSIC);
          if (t.align == 1) {
            resist = t.attributeRoll(ATTRIBUTE_HEART);
          } else {
            resist = t.attributeRoll(ATTRIBUTE_WISDOM);
          }
          if (resist > 0) {
            a.train(SKILL_MUSIC, rng.draw(resist) + 1, 99);
          } else {
            a.train(SKILL_MUSIC, 1, 99);
          }
        }
    }
    move(16, 1);
    addText(str, gameLog);
    gameLog.newline();
    if (t.animalGloss == ANIMALGLOSS_TANK ||
        t.animalGloss == ANIMALGLOSS_ANIMAL && laws[LAW_ANIMALRESEARCH] != 2 ||
        a.enemy() && t.flag & CREATUREFLAG_BRAINWASHED != 0) {
      move(17, 1);
      addText("$s${t.name} is immune to the attack!", gameLog);
    } else if (a.align == t.align) {
      move(17, 1);
      addText("$s${t.name} already agrees with ${a.name}.");
    } else if (attack > resist) {
      t.stunned += (attack - resist) ~/ 4;
      if (a.enemy()) {
        if (t.juice > 100) {
          move(17, 1);
          addText("$s${t.name} loses juice!", gameLog);
          addJuice(t, -50, 100);
        } else if (rng.draw(15) > t.getAttribute(ATTRIBUTE_WISDOM, true) ||
            t.getAttribute(ATTRIBUTE_WISDOM, true) <
                t.getAttribute(ATTRIBUTE_HEART, true)) {
          move(17, 1);
          addText("$s${t.name} is tainted with Wisdom!", gameLog);
          t.adjustAttribute(ATTRIBUTE_WISDOM, 1);
        } else if (t.align == ALIGN_LIBERAL &&
            t.flag & CREATUREFLAG_LOVESLAVE != 0) {
          move(17, 1);
          addText("$s${t.name} can't bear to leave!", gameLog);
        } else {
          if (a.align == -1) {
            move(17, 1);
            addText("$s${t.name} is turned Conservative", gameLog);
            t.stunned = 0;
            if (t.prisoner != null) {
              await freehostage(t, 0);
            }
            addText("!", gameLog);
          } else {
            move(17, 1);
            addText("$s${t.name} doesn't want to fight anymore", gameLog);
            t.stunned = 0;
            if (t.prisoner != null) {
              await freehostage(t, 0);
            }
            addText("!", gameLog);
          }
          for (int e = 0; e < ENCMAX; e++) {
            if (!encounters[e].exists) {
              encounters[e].copyFrom(t);
              encounters[e].exists = true;
              if (a.align == -1) {
                conservatise(encounters[e]);
              }
              encounters[e].cantBluff = 2;
              encounters[e].squadId = -1;
              break;
            }
          }
          bool flipstart = false;
          for (int p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] == t) {
              await activeSquad!.squad[p]!.die();
              activeSquad!.squad[p]!.setLiberalDeath(LIBERALDEATH_CONVERTED);
              if (activeSquad!.squad[p]!.type == CREATURE_TERRAVITAE_LEADER) {
                newsStories.add(
                  tvLeaderDiesStory(activeSquad!.squad[p], TVDEATH_CONVERTED)!,
                );
              }
              activeSquad!.squad[p]!.location = -1;
              activeSquad!.squad[p] = null;
              flipstart = true;
            }
            if (flipstart && p < 5) {
              activeSquad!.squad[p] = activeSquad!.squad[p + 1];
            }
          }
          if (flipstart) {
            activeSquad!.squad[5] = null;
          }
        }
      } else {
        if (t.juice >= 100) {
          move(17, 1);
          addText("$s${t.name} seems less badass!", gameLog);
          addJuice(t, -50, 99);
        } else if (!t.attributeCheck(ATTRIBUTE_HEART, DIFFICULTY_AVERAGE) ||
            t.getAttribute(ATTRIBUTE_HEART, true) <
                t.getAttribute(ATTRIBUTE_WISDOM, true)) {
          move(17, 1);
          addText("$s${t.name}'s Heart swells!", gameLog);
          t.adjustAttribute(ATTRIBUTE_HEART, 1);
        } else {
          move(17, 1);
          addText("$s${t.name} has turned Liberal!", gameLog);
          t.stunned = 0;
          await liberalize(t, true);
          t.infiltration = float32(t.infiltration / 2.0);
          t.flag |= CREATUREFLAG_CONVERTED;
          t.cantBluff = 0;
        }
      }
    } else {
      move(17, 1);
      addText("$s${t.name} remains strong.", gameLog);
    }
    gameLog.newline();
    printParty();
    if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
      printchaseencounter();
    } else {
      printencounter();
    }
    await getKey();
    return;
  }

  Future<void> severLoot(Creature cr, List<Item> loot) async {
    int armok = 2;
    if (cr.wound[BODYPART_ARM_RIGHT] & WOUND_NASTYOFF != 0 ||
        cr.wound[BODYPART_ARM_RIGHT] & WOUND_CLEANOFF != 0) {
      armok--;
    }
    if (cr.wound[BODYPART_ARM_LEFT] & WOUND_NASTYOFF != 0 ||
        cr.wound[BODYPART_ARM_LEFT] & WOUND_CLEANOFF != 0) {
      armok--;
    }
    if (cr.special[SPECIALWOUND_NECK] != 1) {
      armok = 0;
    }
    if (cr.special[SPECIALWOUND_UPPERSPINE] != 1) {
      armok = 0;
    }
    if (!cr.isUnarmed() && armok == 0) {
      clearMessageArea(true);
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The ", gameLog);
      addText(cr.getWeapon().getNameVariant(1), gameLog);
      addText(" slips from", gameLog);
      move(17, 1);
      addText(cr.name, gameLog);
      addText("'s grasp.", gameLog);
      gameLog.newline();
      await getKey();
      if (mode == GAMEMODE_SITE) {
        cr.dropWeaponsAndClips(loot);
      } else {
        cr.dropWeaponsAndClips(null);
      }
    }
    if ((cr.wound[BODYPART_BODY] & WOUND_CLEANOFF != 0 ||
                cr.wound[BODYPART_BODY] & WOUND_NASTYOFF != 0) &&
            cr.getArmor().covers(BODYPART_BODY) ||
        cr.wound[BODYPART_HEAD] & WOUND_NASTYOFF != 0 &&
            cr.getArmor().isMask()) {
      clearMessageArea(true);
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(16, 1);
      addText(cr.name, gameLog);
      addText("'s ", gameLog);
      addText(cr.getArmor().getName(), gameLog);
      addText(" has been destroyed.", gameLog);
      gameLog.newline();
      await getKey();
      cr.strip(null);
    }
  }

  void armorDamage(Armor armor, int bp, int damamount) {
    if (armor.covers(bp) && rng.draw(armor.getDurability()) < damamount) {
      if (armor.isDamaged()) {
        armor.decreaseQuality(
          rng.draw(armor.getDurability()) <
                  rng.draw(damamount) ~/ armor.getQuality()
              ? 1
              : 0,
        );
      } else {
        armor.setDamaged(true);
      }
    }
  }

  void bloodBlast(Armor? armor) {
    // GENERAL
    if (armor != null) {
      armor.setBloody(true);
    }
    if (mode != GAMEMODE_SITE) {
      return;
    }
    levelMap[locx][locy][locz].flag |= SITEBLOCK_BLOODY2;
    // HIT EVERYTHING
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (rng.draw(2) == 0) {
        activeSquad!.squad[p]!.getArmor().setBloody(true);
      }
    }
    for (int e = 0; e < ENCMAX; e++) {
      if (!encounters[e].exists) {
        continue;
      }
      if (rng.draw(2) == 0) {
        encounters[e].getArmor().setBloody(true);
      }
    }
    // REFRESH THE SCREEN
    printsitemap(locx, locy, locz);
    refresh();
  }

  void deleteEncounter(int e, int loot) {
    // MAKE GROUND LOOT
    if (mode != GAMEMODE_SITE) {
      loot = 0;
    }
    if (loot != 0) {
      makeLoot(encounters[e], groundLoot);
    }
    // BURY IT
    for (int en = e; en < ENCMAX; en++) {
      if (!encounters[en].exists) {
        break;
      }
      if (en < ENCMAX - 1) {
        encounters[en].copyFrom(encounters[en + 1]);
      }
    }
    encounters[ENCMAX - 1].exists = false;
  }

  void makeLoot(Creature cr, List<Item> loot) {
    cr.dropWeaponsAndClips(loot);
    cr.strip(loot);
    if (cr.money > 0 && mode == GAMEMODE_SITE) {
      loot.add(Money(this, cr.money));
      cr.money = 0;
    }
  }

  Future<void> captureCreature(Creature t, {int? arrestSite}) async {
    t.activity.type = ACTIVITY_NONE;
    t.dropWeaponsAndClips(null);
    final clothes = Armor(
      this,
      armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
      1,
      1,
    );
    t.giveArmor(clothes, null);
    await freehostage(t, 2);
    if (t.prisoner != null) {
      t.prisoner = null;
    }
    if (t.flag & CREATUREFLAG_JUSTESCAPED != 0) {
      t.location = curSite;
      if (siteType == SITE_GOVERNMENT_PRISON ||
          siteType == SITE_GOVERNMENT_COURTHOUSE) {
        final prisoner = Armor(
          this,
          armorTypes[armorTypeIndex("ARMOR_PRISONER")],
          1,
          1,
        );
        t.giveArmor(prisoner, null);
      }
      if (siteType == SITE_GOVERNMENT_PRISON) {
        // Clear criminal record?
        t.heat = 0;
        for (int i = 0; i < LAWFLAGNUM; i++) {
          t.crimesSuspected[i] = 0;
        }
      }
    } else {
      t.location = findPoliceStation(arrestSite ?? curSite);
    }
    t.squadId = -1;
  }

  int incapacitated(Creature a, int noncombat, Value<int> printed) {
    printed.value = 0;
    if (a.animalGloss == ANIMALGLOSS_TANK) {
      if (a.blood <= 20 ||
          a.blood <= 50 && (rng.draw(2) != 0 || a.forceinc != 0)) {
        a.forceinc = 0;
        if (noncombat != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The ", gameLog);
          addText(a.name, gameLog);
          switch (rng.draw(3)) {
            case 0:
              addText(" smokes...", gameLog);
            case 1:
              addText(" smolders.", gameLog);
            case 2:
              addText(" burns...", gameLog);
          }
          gameLog.newline();
          printed.value = 1;
        }
        return 1;
      }
      return 0;
    }
    if (a.animalGloss == ANIMALGLOSS_ANIMAL) {
      if (a.stunned > 0) {
        if (noncombat != 0) a.stunned--;
        return 1;
      }
      if (a.blood <= 20 ||
          a.blood <= 50 && (rng.draw(2) != 0 || a.forceinc != 0)) {
        a.forceinc = 0;
        if (noncombat != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The ", gameLog);
          addText(a.name);
          switch (rng.draw(3)) {
            case 0:
              addText(" yelps in pain...", gameLog);
            case 1:
              if (laws[LAW_FREESPEECH] == -2) {
                addText(" [makes a stinky].", gameLog);
              } else {
                addText(" soils the floor.", gameLog);
              }
            case 2:
              addText(" yowls pitifully...", gameLog);
          }
          gameLog.newline();
          printed.value = 1;
        }
        return 1;
      }
      return 0;
    }
    if (a.blood <= 20 ||
        a.blood <= 50 && (rng.draw(2) != 0 || a.forceinc != 0)) {
      a.forceinc = 0;
      if (noncombat != 0) {
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(a.name);
        switch (rng.draw(54)) {
          case 0:
            addText(" desperately cries out to Jesus.");
          case 1:
            if (laws[LAW_FREESPEECH] == -2) {
              addText(" [makes a stinky].");
            } else {
              addText(" soils the floor.");
            }
          case 2:
            addText(" whimpers in a corner.");
          case 3:
            addText(" begins to weep.");
          case 4:
            addText(" vomits.");
          case 5:
            addText(" chortles...");
          case 6:
            addText(" screams in pain.");
          case 7:
            addText(" asks for mother.");
          case 8:
            addText(" prays softly...");
          case 9:
            addText(" clutches at the wounds.");
          case 10:
            addText(" reaches out and moans.");
          case 11:
            addText(" hollers in pain.");
          case 12:
            addText(" groans in agony.");
          case 13:
            addText(" begins hyperventilating.");
          case 14:
            addText(" shouts a prayer.");
          case 15:
            addText(" coughs up blood.");
          case 16:
            if (mode != GAMEMODE_CHASECAR) {
              addText(" stumbles against a wall.");
            } else {
              addText(" leans against the door.");
            }
          case 17:
            addText(" begs for forgiveness.");
          case 18:
            addText(" shouts \"Why have you forsaken me?\"");
          case 19:
            addText(" murmurs \"Why Lord?   Why?\"");
          case 20:
            addText(" whispers \"Am I dead?\"");
          case 21:
            if (laws[LAW_FREESPEECH] == -2) {
              addText(" [makes a mess], moaning.");
            } else {
              addText(" pisses on the floor, moaning.");
            }
          case 22:
            addText(" whispers incoherently.");
          case 23:
            if (a.special[SPECIALWOUND_RIGHTEYE] != 0 &&
                a.special[SPECIALWOUND_LEFTEYE] != 0) {
              addText(" stares off into space.");
            } else if (a.special[SPECIALWOUND_RIGHTEYE] != 0 ||
                a.special[SPECIALWOUND_LEFTEYE] != 0) {
              addText(" stares into space with one empty eye.");
            } else {
              addText(" stares out with hollow sockets.");
            }
          case 24:
            addText(" cries softly.");
          case 25:
            addText(" yells until the scream cracks dry.");
          case 26:
            if (a.special[SPECIALWOUND_TEETH] > 1) {
              addText("'s teeth start chattering.");
            } else if (a.special[SPECIALWOUND_TEETH] == 1) {
              addText("'s tooth starts chattering.");
            } else {
              addText("'s gums start chattering.");
            }
          case 27:
            addText(" starts shaking uncontrollably.");
          case 28:
            addText(" looks strangely calm.");
          case 29:
            addText(" nods off for a moment.");
          case 30:
            addText(" starts drooling.");
          case 31:
            addText(" seems lost in memories.");
          case 32:
            addText(" shakes with fear.");
          case 33:
            addText(" murmurs \"I'm so afraid...\"");
          case 34:
            addText(" cries \"It can't be like this...\"");
          case 35:
            if (a.age < 20 && a.animalGloss == 0) {
              addText(" cries \"Mommy!\"");
            } else {
              switch (a.type) {
                case CREATURE_GENETIC:
                  addText(" murmurs \"What about my offspring?\"");
                case CREATURE_GUARDDOG:
                  addText(" murmurs \"What about my puppies?\"");
                default:
                  addText(" murmurs \"What about my children?\"");
              }
            }
          case 36:
            addText(" shudders quietly.");
          case 37:
            addText(" yowls pitifully.");
          case 38:
            addText(" begins losing faith in God.");
          case 39:
            addText(" muses quietly about death.");
          case 40:
            addText(" asks for a blanket.");
          case 41:
            addText(" shivers softly.");
          case 42:
            if (laws[LAW_FREESPEECH] == -2) {
              addText(" [makes a mess].");
            } else {
              addText(" vomits up a clot of blood.");
            }
          case 43:
            if (laws[LAW_FREESPEECH] == -2) {
              addText(" [makes a mess].");
            } else {
              addText(" spits up a cluster of bloody bubbles.");
            }
          case 44:
            addText(" pleads for mercy.");
          case 45:
            addText(" quietly asks for coffee.");
          case 46:
            addText(" looks resigned.");
          case 47:
            addText(" scratches at the air.");
          case 48:
            addText(" starts to giggle uncontrollably.");
          case 49:
            addText(" wears a look of pain.");
          case 50:
            addText(" questions God.");
          case 51:
            addText(" whispers \"Mama baby.  Baby loves mama.\"");
          case 52:
            addText(" asks for childhood toys frantically.");
          case 53:
            addText(" murmurs \"But I go to church...\"");
        }
        printed.value = 1;
      }
      return 1;
    } else if (a.stunned != 0) {
      if (noncombat != 0) {
        a.stunned--;
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(a.name, gameLog);
        switch (rng.draw(11)) {
          case 0:
            addText(" seems hesitant.", gameLog);
          case 1:
            addText(" is caught in self-doubt.", gameLog);
          case 2:
            addText(" looks around uneasily.", gameLog);
          case 3:
            addText(" begins to weep.", gameLog);
          case 4:
            addText(" asks \"Is this right?\"", gameLog);
          case 5:
            addText(" asks for guidance.", gameLog);
          case 6:
            addText(" is caught in indecision.", gameLog);
          case 7:
            addText(" feels numb.", gameLog);
          case 8:
            addText(" prays softly.", gameLog);
          case 9:
            addText(" searches for the truth.", gameLog);
          case 10:
            addText(" tears up.", gameLog);
        }
        gameLog.newline();
        printed.value = 1;
      }
      return 1;
    }
    if (a.special[SPECIALWOUND_NECK] == 2 ||
        a.special[SPECIALWOUND_UPPERSPINE] == 2) {
      if (noncombat == 0) {
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(a.name, gameLog);
        switch (rng.draw(5)) {
          case 0:
            addText(" looks on with authority.", gameLog);
          case 1:
            addText(" waits patiently.", gameLog);
          case 2:
            addText(" sits in thought.", gameLog);
          case 3:
            addText(" breathes slowly.", gameLog);
          case 4:
            addText(" considers the situation.", gameLog);
        }
        gameLog.newline();
        printed.value = 1;
      }
      return 1;
    }
    return 0;
  }

  void addDeathMessage(Creature cr) {
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    move(16, 1);
    final str = FixedText(200);
    if (cr.wound[BODYPART_HEAD] & WOUND_CLEANOFF != 0 ||
        cr.wound[BODYPART_HEAD] & WOUND_NASTYOFF != 0) {
      str.setText(cr.name.toString());
      switch (rng.draw(4)) {
        case 0:
          str.append(" reaches once where there ");
          addText(str, gameLog);
          move(17, 1);
          if (mode != GAMEMODE_CHASECAR) {
            addText("is no head, and falls.", gameLog);
          } else {
            addText("is no head, and slumps over.", gameLog);
          }
        case 1:
          if (mode != GAMEMODE_CHASECAR) {
            str.append(" stands headless for a ");
          } else {
            str.append(" sits headless for a ");
          }
          addText(str, gameLog);
          move(17, 1);
          addText("moment then crumples over.", gameLog);
        case 2:
          str.append(" squirts ");
          if (laws[LAW_FREESPEECH] == -2) {
            str.append("[red water]");
          } else {
            str.append("blood");
          }
          str.append(" out of the ");
          addText(str, gameLog);
          move(17, 1);
          if (mode != GAMEMODE_CHASECAR) {
            addText("neck and runs down the hall.", gameLog);
          } else {
            addText("neck and falls to the side.", gameLog);
          }
        case 3:
          str.append(" sucks a last breath through ");
          addText(str, gameLog);
          move(17, 1);
          addText("the neck hole, then is quiet.", gameLog);
      }
    } else if (cr.wound[BODYPART_BODY] & WOUND_CLEANOFF != 0 ||
        cr.wound[BODYPART_BODY] & WOUND_NASTYOFF != 0) {
      str.setText(cr.name.toString());
      switch (rng.draw(2)) {
        case 0:
          str.append(" breaks into pieces.");
        case 1:
          str.append(" falls apart and is dead.");
      }
      addText(str, gameLog);
    } else {
      str.setText(cr.name.toString());
      switch (rng.draw(11)) {
        case 0:
          str.append(" cries out one last time ");
          addText(str, gameLog);
          move(17, 1);
          addText("then is quiet.", gameLog);
        case 1:
          str.append(" gasps a last breath and ");
          addText(str, gameLog);
          move(17, 1);
          if (laws[LAW_FREESPEECH] == -2) {
            addText("[makes a mess].", gameLog);
          } else {
            addText("soils the floor.", gameLog);
          }
        case 2:
          str.append(" murmurs quietly, breathing softly. ");
          addText(str, gameLog);
          move(17, 1);
          addText("Then all is silent.", gameLog);
        case 3:
          str.append(" shouts \"FATHER!  Why have you ");
          addText(str, gameLog);
          move(17, 1);
          addText("forsaken me?\" and dies in a heap.", gameLog);
        case 4:
          str.append(" cries silently for mother, ");
          addText(str, gameLog);
          move(17, 1);
          addText("breathing slowly, then not at all.", gameLog);
        case 5:
          str.append(" breathes heavily, coughing up ");
          addText(str, gameLog);
          move(17, 1);
          addText("blood...  then is quiet.", gameLog);
        case 6:
          str.append(" silently drifts away, and ");
          addText(str, gameLog);
          move(17, 1);
          addText("is gone.", gameLog);
        case 7:
          str.append(" sweats profusely, murmurs ");
          addText(str, gameLog);
          move(17, 1);
          if (laws[LAW_FREESPEECH] == -2) {
            addText("something [good] about Jesus, and dies.", gameLog);
          } else {
            addText("something about Jesus, and dies.", gameLog);
          }
        case 8:
          str.append(" whines loudly, voice crackling, ");
          addText(str, gameLog);
          move(17, 1);
          addText("then curls into a ball, unmoving.", gameLog);
        case 9:
          str.append(" shivers silently, whispering ");
          addText(str, gameLog);
          move(17, 1);
          addText("a prayer, then all is still.", gameLog);
        case 10:
          str.append(" speaks these final words: ");
          addText(str, gameLog);
          move(17, 1);
          switch (cr.align) {
            case ALIGN_LIBERAL:
            case ALIGN_ELITELIBERAL:
              addText(slogan, gameLog);
            case ALIGN_MODERATE:
              addText("\"A plague on both your houses...\"", gameLog);
            default:
              addText("\"Better dead than liberal...\"", gameLog);
          }
      }
    }
    gameLog.newline();
  }

  void autoPromote(int loc) {
    if (activeSquad == null) {
      return;
    }
    if (squadAlive(activeSquad) == 6) return;
    int conf = 0;
    for (int p = 0; p < 6; p++) {
      conf = 0;
      if (activeSquad!.squad[p] == null) {
        conf = 1;
      } else if (!activeSquad!.squad[p]!.alive) {
        conf = 1;
      }
      if (conf != 0) {
        for (int pl = 0; pl < pool.length; pl++) {
          if (pool[pl].location != loc) {
            continue;
          }
          if (pool[pl].alive && pool[pl].squadId == -1 && pool[pl].align == 1) {
            if (activeSquad!.squad[p] != null) {
              activeSquad!.squad[p]!.squadId = -1;
            }
            activeSquad!.squad[p] = pool[pl];
            activeSquad!.squad[p]!.squadId = activeSquad!.id;
            break;
          }
        }
      }
    }
  }
}
