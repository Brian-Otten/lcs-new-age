// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesAdvanceRules on TerraSimulation {
  Future<void> creatureAdvance() async {
    int e = 0;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (!activeSquad!.squad[p]!.alive) {
        continue;
      }
      await advanceCreature(activeSquad!.squad[p]!);
      if (activeSquad!.squad[p]!.prisoner != null) {
        await advanceCreature(activeSquad!.squad[p]!.prisoner!);
        if (!activeSquad!.squad[p]!.prisoner!.alive) {
          if (activeSquad!.squad[p]!.prisoner!.squadId == -1) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.name, gameLog);
            addText(" drops ", gameLog);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText("'s body.", gameLog);
            gameLog.newline();
            makeLoot(activeSquad!.squad[p]!.prisoner!, groundLoot);
            await getKey();
            siteCrime += 10;
            siteStory!.crime.add(CRIME_KILLEDSOMEBODY);
            // <-- might not die from squad's attacks
            await checkMurdererOffense(LAWFLAG_MURDER);
            if (activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_CORPORATE_CEO ||
                activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_RADIOPERSONALITY ||
                activeSquad!.squad[p]!.prisoner!.type == CREATURE_NEWSANCHOR ||
                activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_SCIENTIST_EMINENT ||
                activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_JUDGE_CONSERVATIVE) {
              siteCrime += 30;
            }
            activeSquad!.squad[p]!.prisoner = null;
          }
        }
      }
    }
    if (locations[curSite].siege.siege != 0) {
      for (int p = 0; p < pool.length; p++) {
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].squadId != -1) {
          continue;
        }
        if (pool[p].location != curSite) {
          continue;
        }
        await advanceCreature(pool[p]);
      }
      autoPromote(curSite);
    }
    for (e = 0; e < ENCMAX; e++) {
      if (!encounters[e].exists) {
        continue;
      }
      if (!encounters[e].alive) {
        continue;
      }
      await advanceCreature(encounters[e]);
    }
    if (mode != GAMEMODE_CHASECAR) {
      // TAKE THE INJURED WITH YOU
      await squadgrabImmobile(0);
      // TAKE THE DEAD WITH YOU
      await squadgrabImmobile(1);
    }
    for (e = ENCMAX - 1; e >= 0; e--) {
      if (!encounters[e].exists) {
        continue;
      }
      if (!encounters[e].alive) {
        deleteEncounter(e, 1);
      }
    }
    if (mode == GAMEMODE_SITE) {
      if (siteAlarm != 0 && siteCrime > 10) {
        postAlarmTimer++;
      }
      if (siteAlarmTimer > 0 && siteAlarm == 0 && siteCrime > 5) {
        siteAlarmTimer--;
        if (siteAlarmTimer <= 0) {
          siteAlarmTimer = 0;
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The Squad smells Conservative panic.", gameLog);
          gameLog.newline();
          if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
            printchaseencounter();
          } else {
            printencounter();
          }
          await getKey();
        }
      }
      for (int z = 0; z < MAPZ; z++) {
        bool stairs = false;
        for (int y = 0; y < MAPY; y++) {
          for (int x = 0; x < MAPX; x++) {
            if (levelMap[x][y][z].flag & SITEBLOCK_EXIT != 0) {
              continue;
            }
            if (levelMap[x][y][z].special != -1) {
              if (levelMap[x][y][z].special & SPECIAL_STAIRS_UP != 0) {
                stairs = true;
              }
            }
            // Extinguish ending fires
            if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_END != 0) {
              if (rng.draw(15) == 0) {
                levelMap[x][y][z].flag &= ~SITEBLOCK_FIRE_END;
                levelMap[x][y][z].flag |= SITEBLOCK_DEBRIS;
              }
            }
            // Cool/spread peak fires
            if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_PEAK != 0) {
              siteOnFire = 1;
              if (rng.draw(10) == 0) {
                levelMap[x][y][z].flag &= ~SITEBLOCK_FIRE_PEAK;
                levelMap[x][y][z].flag |= SITEBLOCK_FIRE_END;
              } else if (rng.draw(4) == 0) {
                int dir = rng.draw(4);
                int tries = 0;
                while (tries < 4) {
                  int xmod = 0;
                  int ymod = 0;
                  switch (dir) {
                    case 0:
                      xmod = -1;
                    case 1:
                      xmod = 1;
                    case 2:
                      ymod = -1;
                    case 3:
                      ymod = 1;
                  }
                  // Check if the tile is a valid place to spread fire to
                  if (x + xmod < MAPX &&
                      x + xmod >= 0 &&
                      y + ymod < MAPY &&
                      y + ymod >= 0 &&
                      levelMap[x + xmod][y + ymod][z].flag &
                              SITEBLOCK_FIRE_START ==
                          0 &&
                      levelMap[x + xmod][y + ymod][z].flag & SITEBLOCK_DEBRIS ==
                          0 &&
                      levelMap[x + xmod][y + ymod][z].flag &
                              SITEBLOCK_FIRE_PEAK ==
                          0 &&
                      levelMap[x + xmod][y + ymod][z].flag &
                              SITEBLOCK_FIRE_END ==
                          0 &&
                      levelMap[x + xmod][y + ymod][z].flag & SITEBLOCK_EXIT ==
                          0 &&
                      levelMap[x + xmod][y + ymod][z].flag & SITEBLOCK_METAL ==
                          0) {
                    // Spread it
                    levelMap[x + xmod][y + ymod][z].flag |=
                        SITEBLOCK_FIRE_START;
                    break;
                  }
                  // Else try another direction
                  tries++;
                  dir++;
                  dir = dir.remainder(4);
                }
                if (tries == 4) {
                  // Check if up is valid
                  if (z + 1 < MAPZ &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_EXIT == 0 &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_FIRE_START == 0 &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_DEBRIS == 0 &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_FIRE_PEAK == 0 &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_FIRE_END == 0 &&
                      levelMap[x][y][z + 1].flag & SITEBLOCK_METAL == 0) {
                    // Spread it
                    levelMap[x][y][z + 1].flag |= SITEBLOCK_FIRE_START;
                  }
                }
              }
            }
            // Aggrivate starting fires
            if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_START != 0) {
              if (rng.draw(5) == 0) {
                final change = SiteChange.at(x, y, z, SITEBLOCK_DEBRIS);
                locations[curSite].changes.add(SiteChange.copy(change));
                levelMap[x][y][z].flag &= ~SITEBLOCK_BLOCK;
                levelMap[x][y][z].flag &= ~SITEBLOCK_DOOR;
                levelMap[x][y][z].flag &= ~SITEBLOCK_FIRE_START;
                levelMap[x][y][z].flag |= SITEBLOCK_FIRE_PEAK;
                siteCrime += 5;
              }
            }
          }
        }
        // If no stairs to the next level were found, don't continue to that level
        if (!stairs) {
          break;
        }
      }
    }
    // I'll do this here so that everything that happened in the round is grouped together.
    // Note the check is to make sure that no excessive blank lines appear between encounters
    // in the gamelog due to something not happening for a round or two (like the squad
    // moving around with no mishaps). In other words, it only does nexMessage if
    // something was logged this round.
    if (gameLog.hasMessage()) {
      gameLog.nextMessage();
    }
  }

  Future<void> advanceCreature(Creature cr) async {
    if (!cr.alive) {
      return;
    }
    final incaprint = Value<int>(0);
    if (incapacitated(cr, 1, incaprint) != 0) {
      if (incaprint.value != 0) {
        printParty();
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        await getKey();
      }
    }
    int bleed = 0;
    int topmedicalskill = 0;
    Creature? topmedical;
    if (cr.squadId != -1 && cr.wound.any((w) => w & WOUND_BLEEDING != 0)) {
      for (int i = 0; i < 6; i++) {
        if (activeSquad!.squad[i] != null &&
            activeSquad!.squad[i]!.alive &&
            activeSquad!.squad[i]!.stunned == 0 &&
            activeSquad!.squad[i]!.blood > 40 &&
            activeSquad!.squad[i]!.id != cr.id &&
            activeSquad!.squad[i]!.getSkill(SKILL_FIRSTAID) > topmedicalskill) {
          topmedicalskill = (topmedical = activeSquad!.squad[i])!.getSkill(
            SKILL_FIRSTAID,
          );
        }
      }
    }
    for (int w = 0; w < BODYPARTNUM; w++) {
      if (cr.wound[w] & WOUND_BLEEDING != 0) {
        if (rng.draw(500) < cr.getAttribute(ATTRIBUTE_HEALTH, true)) {
          cr.wound[w] ^= WOUND_BLEEDING;
        } else if (cr.squadId != -1 &&
            topmedical != null &&
            topmedical.skillCheck(SKILL_FIRSTAID, DIFFICULTY_FORMIDABLE)) {
          clearMessageArea(true);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(16, 1);
          addText(topmedical.name, gameLog);
          addText(" was able to slow the bleeding of", gameLog);
          move(17, 1);
          addText(cr.name, gameLog);
          addText("'s wounds.", gameLog);
          gameLog.newline();
          topmedical.train(
            SKILL_FIRSTAID,
            math.max(50 - topmedicalskill * 2, 0),
            99,
          );
          cr.wound[w] ^= WOUND_BLEEDING;
          await getKey();
        } else {
          bleed++;
        }
      }
    }
    if (mode == GAMEMODE_SITE &&
        rng.draw(3) != 0 &&
        (levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK != 0 ||
            levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_END != 0)) {
      int burndamage =
          levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK != 0
          ? rng.draw(40)
          : rng.draw(20);
      clearMessageArea(true);
      // Firefighter's bunker gear reduces burn damage
      if (cr.getArmor().hasFireprotection()) {
        // Base effect is 3/4 damage reduction, the denominator
        // increases with low quality or damaged gear
        int denom = 4;
        // Damaged gear
        if (cr.getArmor().isDamaged()) {
          denom += 2;
        }
        // Shoddy quality gear
        denom += cr.getArmor().getQuality() - 1;
        // Apply damage reduction
        burndamage = (burndamage.toDouble() * (1.0 - 3.0 / denom.toDouble()))
            .truncate();
      }
      cr.blood -= burndamage;
      if (cr.blood <= 0) {
        await cr.die();
        if (cr.type == CREATURE_TERRAVITAE_LEADER) {
          newsStories.add(tvLeaderDiesStory(cr, TVDEATH_BURNED)!);
        }
        if (cr.squadId != -1) {
          if (cr.align == 1) {
            statDead++;
          }
        } else if (cr.align == -1 &&
            (cr.animalGloss != ANIMALGLOSS_ANIMAL ||
                laws[LAW_ANIMALRESEARCH] == 2)) {
          statKills++;
          if (locations[curSite].siege.siege != 0) {
            locations[curSite].siege.kills++;
          }
          if (locations[curSite].siege.siege != 0 &&
              cr.animalGloss == ANIMALGLOSS_TANK) {
            locations[curSite].siege.tanks--;
          }
          if (locations[curSite].renting == RENTING_CCS) {
            if (cr.type == CREATURE_CCS_ARCHCONSERVATIVE) {
              ccsBossKills++;
            }
            ccsSiegeKills++;
          }
        }
        if (cr.squadId == -1) {
          siteCrime += 10;
          siteStory!.crime.add(CRIME_KILLEDSOMEBODY);
          criminalizeParty(LAWFLAG_MURDER);
          // <-- people dying in fire? probably your fault for starting it
          await checkMurdererOffense(LAWFLAG_MURDER);
        }
        addDeathMessage(cr);
        await getKey();
        if (cr.prisoner != null) {
          await freehostage(cr, 1);
        }
        return; // A fatal burn must not trigger a second death from bleeding.
      } else {
        setColor(COLOR_RED, COLOR_BLACK, false, false);
        move(16, 1);
        addText(cr.name, gameLog);
        addText(" is burned!", gameLog);
        gameLog.newline();
        await getKey();
      }
    }
    if (bleed > 0) {
      clearMessageArea(true);
      cr.blood -= bleed;
      levelMap[locx][locy][locz].flag |= SITEBLOCK_BLOODY;
      cr.getArmor().setBloody(true);
      if (cr.blood <= 0) {
        await cr.die();
        if (cr.type == CREATURE_TERRAVITAE_LEADER) {
          newsStories.add(tvLeaderDiesStory(cr, TVDEATH_BLED_OUT)!);
        }
        if (cr.squadId != -1) {
          if (cr.align == 1) {
            statDead++;
          }
        } else if (cr.align == -1 &&
            (cr.animalGloss != ANIMALGLOSS_ANIMAL ||
                laws[LAW_ANIMALRESEARCH] == 2)) {
          statKills++;
          if (locations[curSite].siege.siege != 0) {
            locations[curSite].siege.kills++;
          }
          if (locations[curSite].siege.siege != 0 &&
              cr.animalGloss == ANIMALGLOSS_TANK) {
            locations[curSite].siege.tanks--;
          }
          if (locations[curSite].renting == RENTING_CCS) {
            if (cr.type == CREATURE_CCS_ARCHCONSERVATIVE) {
              ccsBossKills++;
            }
            ccsSiegeKills++;
          }
        }
        if (cr.squadId == -1) {
          siteCrime += 10;
          siteStory!.crime.add(CRIME_KILLEDSOMEBODY);
          // ^-- might not die from squad attacking
          await checkMurdererOffense(LAWFLAG_MURDER);
        }
        addDeathMessage(cr);
        await getKey();
        if (cr.prisoner != null) {
          await freehostage(cr, 1);
        }
      }
    }
  }
}
