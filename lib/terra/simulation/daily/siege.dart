// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DailySiegeRules on TerraSimulation {
  // Forecasts and attacks on a distant ally only have a dismiss button.
  // An actual siege at one of our occupied sites still returns control.
  Future<void> _raidBriefing() async {
    final wait = MonthWait.current;
    if (wait != null) {
      wait.note(screen.text(8, 14));
      return;
    }
    int c;
    do {
      c = await getKey();
    } while (c != Key.x && c != ESC);
  }

  Future<void> resolveSafehouses() async {
    for (int l = 0; l < locations.length; l++) {
      if (locations[l].lcsRenting() && locations[l].siege.siege != 0) {
        cleanGoneSquads();
        selectedSiege = l;
        await giveUp();
      }
    }
  }

  Future<void> siegeCheck(int canseethings) async {
    if (disbanding != 0) {
      return;
    }
    // Upkeep - even base-less should be considered.
    // XXX - candidate to create nice function?
    // Cleanse record on things that aren't illegal right now
    for (int p = 0; p < pool.length; p++) {
      if (!pool[p].name.contains("Autoexecut")) {
        if (laws[LAW_FLAGBURNING] > 0) {
          pool[p].crimesSuspected[LAWFLAG_BURNFLAG] = 0;
        }
        if (laws[LAW_DRUGS] > 0) {
          pool[p].crimesSuspected[LAWFLAG_BROWNIES] = 0;
        }
        if (laws[LAW_IMMIGRATION] == 2) {
          pool[p].flag &= ~CREATUREFLAG_ILLEGALALIEN;
        }
        if (laws[LAW_FREESPEECH] > -2) {
          pool[p].crimesSuspected[LAWFLAG_SPEECH] = 0;
        }
        if (laws[LAW_SEXUALFREEDOM] > 0) {
          pool[p].crimesSuspected[LAWFLAG_ADULTERY] = 0;
        }
        if (laws[LAW_SEXUALFREEDOM] > -2) {
          pool[p].crimesSuspected[LAWFLAG_SEXUALTREASON] = 0;
        }
      }
    }
    if (laws[LAW_FREESPEECH] > -2) {
      offendedFiremen = 0;
    }
    if (laws[LAW_SUPERHUMANS] == 0 && necState == NEC_DORMANT) {
      offendedSuperheroes = 0;
      offendedSupercriminals = 0;
    }
    // FIRST, THE COPS
    int numpres = 0;
    for (int l = 0; l < locations.length; l++) {
      if (locations[findPoliceStation(l)].closed != 0) {
        locations[l].heat = (locations[l].heat.toDouble() * 0.94999999999999996)
            .truncate();
        continue;
      }
      if (locations[l].siege.siege != 0) {
        continue;
      }
      if (locations[l].renting == RENTING_NOCONTROL) {
        int s = 0;
        for (s = 0; s < squads.length; s++) {
          if (squads[s].squad[0]?.location == l) {
            break;
          }
        }
        if (s == squads.length) {
          continue;
        }
      }
      numpres = 0;
      if (locations[l].siege.timeuntillocated == -2) {
        // IF JUST SIEGED, BUY SOME TIME
        locations[l].siege.timeuntillocated = -1;
      } else {
        // HUNTING
        if (locations[l].siege.timeuntillocated > 0) {
          if (locations[l].frontBusiness == -1 || rng.draw(2) != 0) {
            locations[l].siege.timeuntillocated--;
            // Hunt faster if location is extremely hot
            if (locations[l].heat > 100) {
              int huntSpeed = 0;
              huntSpeed = locations[l].heat ~/ 50;
              while (huntSpeed != 0 &&
                  locations[l].siege.timeuntillocated > 1) {
                locations[l].siege.timeuntillocated--;
                huntSpeed--;
              }
            }
          }
        }
        // CHECK FOR CRIMINALS AT THIS BASE
        int crimes = 0;
        for (int p = 0; p < pool.length; p++) {
          // Sleepers and people not at this base don't count
          if (pool[p].location != l ||
              pool[p].flag & CREATUREFLAG_SLEEPER != 0 ||
              pool[p].hiding != 0) {
            continue;
          }
          if (!pool[p].alive) {
            crimes += 5;
            continue;
          }
          if (pool[p].flag & CREATUREFLAG_KIDNAPPED != 0 &&
              pool[p].align != 1) {
            crimes += 5 * pool[p].joinDays;
            continue;
          }
          if (pool[p].align != 1) {
            continue;
          }
          numpres++;
          // Accumulate heat from liberals who have it, but let them bleed it off in the process
          if (pool[p].heat > 0) {
            crimes += pool[p].heat ~/ 10 + 1;
            pool[p].heat -= 4 > pool[p].heat ? pool[p].heat : 4;
          }
        }
        // Determine how effective your current safehouse
        // is at keeping the police confused
        locations[l].updateHeatProtection();
        // Let the place cool off if not accumulating heat
        if (crimes < locations[l].heat) {
          locations[l].heat -= 1;
          if (locations[l].heat < 0) {
            locations[l].heat = 0;
          }
        } else {
          // Update location heat
          if (crimes > locations[l].heat) {
            locations[l].heat += (crimes - locations[l].heat) ~/ 10 + 1;
          }
          // Begin planning siege if high heat on location
          if (locations[l].heat > locations[l].heatProtection &&
              rng.draw(500) < locations[l].heat &&
              !(locations[l].siege.timeuntillocated >= 0)) {
            // Set time until siege is carried out
            locations[l].siege.timeuntillocated += 2 + rng.draw(6);
          }
        }
        // Sleepers at the police department may give a warning just before police raids
        if (locations[l].siege.timeuntillocated == 1) {
          int policesleeperwarning = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].location != -1 &&
                locations[pool[pl].location].type ==
                    SITE_GOVERNMENT_POLICESTATION &&
                locations[pool[pl].location].city == locations[l].city) {
              {
                policesleeperwarning = 1;
                break;
              }
            }
          }
          if (policesleeperwarning != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "You have received advance warning from your sleepers regarding ",
              gameLog,
            );
            move(9, 1);
            addText("an imminent police raid on ", gameLog);
            addText(locations[l].getName(0, false));
            addText(".", gameLog);
            gameLog.newline();
            if (locations[l].siege.escalationstate >= 1) {
              move(11, 1);
              addText(
                "The fighting force will be composed of national guard troops.",
                gameLog,
              );
            }
            if (locations[l].siege.escalationstate >= 2) {
              move(12, 1);
              addText(
                "A tank will cover the entrance to the compound.",
                gameLog,
              );
            }
            if (locations[l].siege.escalationstate >= 3) {
              move(13, 1);
              addText(
                "Planes will bomb the compound during the siege, and the final ",
                gameLog,
              );
              move(14, 1);
              addText("attack will be carried out by SEAL Team 6.", gameLog);
            }
            gameLog.nextMessage();
            move(15, 1);
            addText("Press Esc to ponder the situation...");
            await _raidBriefing();
          }
        }
        // COPS RAID THIS LOCATION
        if (locations[l].siege.timeuntillocated == 0) {
          locations[l].siege.timeuntillocated = -2;
          locations[l].heat = 0;
          if (laws[LAW_POLICEBEHAVIOR] == -2 &&
              laws[LAW_DEATHPENALTY] == -2 &&
              await armyCanSiege(SIEGE_POLICE, 1, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("Death squads lose a gun battle against ", gameLog);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" in the neighborhood of ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
          } else if (laws[LAW_POLICEBEHAVIOR] + laws[LAW_DEATHPENALTY] > -4 &&
              await armyCanSiege(SIEGE_POLICE, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" meet and disuade police from besieging ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
          } else if (numpres > 0) {
            music.play(MUSIC_SIEGE);
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("The police have surrounded the ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            locations[l].siege.underattack = 0;
            await getKey();
            // MENTION ESCALATION STATE
            if (locations[l].siege.escalationstate >= 1) {
              move(9, 1);
              addText(
                "National Guard troops are replacing normal SWAT units.",
                gameLog,
              );
              gameLog.nextMessage();
              await getKey();
            }
            if (locations[l].siege.escalationstate >= 2) {
              move(10, 1);
              if (locations[l].compoundWalls & COMPOUND_TANKTRAPS != 0) {
                addText(
                  "An M1 Abrams Tank is stopped by the tank traps.",
                  gameLog,
                );
              } else {
                addText(
                  "An M1 Abrams Tank takes up position outside the compound.",
                  gameLog,
                );
              }
              gameLog.nextMessage();
              await getKey();
            }
            if (locations[l].siege.escalationstate >= 3) {
              move(11, 1);
              addText("You hear jet bombers streak overhead.", gameLog);
              gameLog.nextMessage();
              await getKey();
            }
            // "You are wanted for blahblah and other crimes."
            await stateCharges(l);
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_POLICE;
            locations[l].siege.lightsOff = 0;
            locations[l].siege.camerasOff = 0;
          } else if (terraVitaeHealth > 0 &&
              (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                  locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("The police have surrounded the ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              locations[l].siege.underattack = 0;
              // MENTION ESCALATION STATE
              if (locations[l].siege.escalationstate >= 1) {
                move(9, 1);
                addText(
                  "National Guard troops are replacing normal SWAT units.",
                  gameLog,
                );
                gameLog.nextMessage();
              }
              if (locations[l].siege.escalationstate >= 2) {
                move(10, 1);
                if (locations[l].type == SITE_BUSINESS_TERRAVITAE) {
                  addText(
                    "An M1 Abrams Tank takes up position in the main parking lot.",
                    gameLog,
                  );
                } else {
                  addText(
                    "An M1 Abrams Tank parks itself in the driveway.",
                    gameLog,
                  );
                }
                gameLog.nextMessage();
              }
              if (locations[l].siege.escalationstate >= 3) {
                move(11, 1);
                addText(
                  "Military figther jets are converging from several vectors.",
                  gameLog,
                );
                gameLog.nextMessage();
              }
              move(13, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          } else {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("The cops have raided the ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(", an unoccupied safehouse.", gameLog);
            gameLog.newline();
            await getKey();
            int y = 9;
            for (int p = pool.length - 1; p >= 0; p--) {
              if (pool[p].location != l) {
                continue;
              }
              if (!pool[p].alive) {
                move(y, 1);
                y++;
                addText(pool[p].name, gameLog);
                addText("'s corpse has been recovered.", gameLog);
                gameLog.newline();
                await getKey();
                removeEntry(pool, p);
                continue;
              }
              if (pool[p].align != 1) {
                move(y, 1);
                y++;
                addText(pool[p].name, gameLog);
                addText(" has been rescued.", gameLog);
                gameLog.newline();
                await getKey();
                removeEntry(pool, p);
                continue;
              }
            }
            gameLog.newline();
            locations[l].loot.clear();
            for (int v = vehicles.length - 1; v >= 0; v--) {
              if (vehicles[v].getLocation() == l) {
                removeEntry(vehicles, v);
              }
            }
          }
        }
        // OTHER OFFENDABLE ENTITIES
        // CORPS
        if (locations[l].heat != 0 &&
            locations[l].siege.timeuntilcorps == -1 &&
            locations[l].siege.siege == 0 &&
            offendedCorps != 0 &&
            rng.draw(60) == 0 &&
            numpres > 0) {
          // Do the corporations hire international assassins, or ordinary mercenaries?
          if (rng.draw(3 - laws[LAW_CORPORATE]) >
              rng.draw(6 - laws[LAW_GUNCONTROL])) {
            contractedIca++;
            offendedCorps--;
            int ceosleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  pool[pl].type == CREATURE_CORPORATE_CEO) {
                ceosleepercount = 1;
              }
            }
            if (ceosleepercount != 0 || rng.draw(5) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("You have received ", gameLog);
              if (ceosleepercount != 0) {
                addText("your sleeper CEO's warning", gameLog);
              } else {
                addText("an anonymous tip", gameLog);
              }
              addText(" that the Corporations ", gameLog);
              move(9, 1);
              addText("are hiring assassins to attack ", gameLog);
              if (ceosleepercount != 0) {
                addText(locations[l].getName(0, false), gameLog);
              } else {
                addText("the LCS", gameLog);
              }
              addText(".", gameLog);
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          }
          locations[l].siege.timeuntilcorps = (rng.draw(3) + 1).toSigned(16);
          int ceosleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_CORPORATE_CEO) {
              ceosleepercount = 1;
            }
          }
          if (ceosleepercount != 0 || rng.draw(5) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("You have received ", gameLog);
            if (ceosleepercount != 0) {
              addText("your sleeper CEO's warning", gameLog);
            } else {
              addText("an anonymous tip", gameLog);
            }
            addText(" that the Corporations ", gameLog);
            move(9, 1);
            addText("are hiring mercenaries to attack ", gameLog);
            if (ceosleepercount != 0) {
              addText(locations[l].getName(0, false), gameLog);
            } else {
              addText("the LCS", gameLog);
            }
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilcorps > 0 &&
            locations[l].siege.siege == 0) {
          locations[l].siege.timeuntilcorps--;
        } else if (locations[l].siege.timeuntilcorps == 0 &&
            locations[l].siege.siege == 0 &&
            offendedCorps != 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilcorps = -1;
          if (await armyCanSiege(SIEGE_CORPORATE, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " engaged in a battle against corporate mercenaries in the vacinity of ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Corps raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Corporate mercenaries are raiding the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_CORPORATE;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          offendedCorps--;
        } else if (locations[l].siege.timeuntilcorps == 0 &&
            locations[l].siege.siege == 0 &&
            locations[l].type == SITE_OUTDOOR_WILDERNESS) {
          if (engenderedTerravitae != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("Corporations are harvesting the wilderness!", gameLog);
            gameLog.newline();
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_CORPORATE;
            locations[l].siege.underattack = 1;
            locations[l].siege.timeuntilcorps = -1;
            await acknowledge("Corporations harvested the wilderness.");
          }
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilcorps == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_CORPORATE;
            locations[l].siege.underattack = 1;
            locations[l].siege.timeuntilcorps = -1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Corporate mercenaries are attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilcorps == 0) {
          locations[l].siege.timeuntilcorps = -1;
        }
        // CONSERVATIVE CRIME SQUAD
        final ccsActive =
            endGameState >= ENDGAME_CCS_APPEARANCE &&
            endGameState < ENDGAME_CCS_DEFEATED;
        final targetInteresting =
            endGameState >= ENDGAME_CCS_SIEGES ||
            locations[l].compoundWalls & COMPOUND_PRINTINGPRESS != 0 ||
            locations[l].siege.timeuntilccs == 0 ||
            locations[l].type == SITE_BUSINESS_TERRAVITAE ||
            locations[l].type == SITE_RESIDENTIAL_TERRAVITAE;
        if (ccsActive && targetInteresting) {
          if (locations[l].heat != 0 &&
              locations[l].siege.timeuntilccs == -1 &&
              locations[l].siege.siege == 0 &&
              rng.draw(60) == 0 &&
              numpres > 0) {
            locations[l].siege.timeuntilccs = (rng.draw(3) + 1).toSigned(16);
            // CCS sleepers may give a warning before raids
            int ccssleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  (pool[pl].type == CREATURE_CCS_VIGILANTE ||
                      pool[pl].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                      pool[pl].type == CREATURE_CCS_MOLOTOV ||
                      pool[pl].type == CREATURE_CCS_SNIPER)) {
                ccssleepercount = 1;
                break;
              }
            }
            if (ccssleepercount > 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "You have received a sleeper warning that the CCS ",
                gameLog,
              );
              move(9, 1);
              addText(" is gearing up to attack ", gameLog);
              addText(locations[l].name, gameLog);
              addText(".", gameLog);
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
          } else if (locations[l].siege.timeuntilccs > 0) {
            locations[l].siege.timeuntilccs--;
          } else if (locations[l].siege.timeuntilccs == 0 &&
              locations[l].siege.siege == 0 &&
              numpres > 0) {
            locations[l].siege.timeuntilccs = -1;
            if (await armyCanSiege(SIEGE_CCS, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" fought it out with the CCS in the area of ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            music.play(MUSIC_SIEGE);
            // CCS raid!
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("A screeching truck pulls up to ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await getKey();
            if (locations[l].compoundWalls & COMPOUND_TANKTRAPS == 0 &&
                rng.draw(5) == 0) {
              // CCS Carbombs safehouse!!
              erase();
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "The truck plows into the building and explodes!",
                gameLog,
              );
              gameLog.nextMessage();
              await getKey();
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(0, 1);
              addText("CCS CAR BOMBING CASUALTY REPORT");
              move(2, 1);
              addText("KILLED: ");
              int killedY = 2;
              int killedX = 9;
              move(6, 1);
              addText("INJURED: ");
              int injuredY = 6;
              int injuredX = 10;
              for (int i = 0; i < pool.length; i++) {
                if (pool[i].alive && pool[i].location == l) {
                  if (rng.draw(2) != 0) {
                    final namelength = pool[i].name.length;
                    final protection =
                        rules.scale(
                          CampaignRule.juiceSiegePercent,
                          pool[i].juice,
                        ) ~/
                        10;
                    pool[i].blood -=
                        rng.draw(math.max(1, 101 - protection)) + 10;
                    if (pool[i].blood < 0) {
                      if (killedX + namelength > 78) {
                        killedY++;
                        killedX = 1;
                      }
                      move(killedY, killedX);
                      await pool[i].die();
                      if (pool[i].type == CREATURE_TERRAVITAE_LEADER) {
                        newsStories.add(
                          tvLeaderDiesStory(pool[i], TVDEATH_CARBOMB)!,
                        );
                      }
                      setAlignmentColor(pool[i].align, false);
                      addText(pool[i].name);
                      addText(", ");
                      killedX += namelength + 2;
                    } else {
                      if (injuredX + namelength > 78) {
                        injuredY++;
                        injuredX = 1;
                      }
                      move(injuredY, injuredX);
                      setAlignmentColor(pool[i].align, false);
                      addText(pool[i].name);
                      addText(", ");
                      injuredX += namelength + 2;
                    }
                  }
                }
              }
              await getKey();
            } else {
              // CCS Raids safehouse
              erase();
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "CCS members pour out of the truck and shoot in the front doors!",
                gameLog,
              );
              gameLog.nextMessage();
              await getKey();
              locations[l].siege.siege = 1;
              locations[l].siege.siegetype = SIEGE_CCS;
              locations[l].siege.underattack = 1;
              locations[l].siege.lightsOff = 0;
              locations[l].siege.camerasOff = 0;
            }
          } else if (locations[l].siege.timeuntilccs == 0 &&
              locations[l].siege.siege == 0 &&
              locations[l].type == SITE_OUTDOOR_WILDERNESS) {
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "The Conservative Crime Squad is vandalizing the wilderness!",
                gameLog,
              );
              gameLog.newline();
              locations[l].siege.siege = 1;
              locations[l].siege.siegetype = SIEGE_CCS;
              locations[l].siege.underattack = 1;
              await acknowledge("The CCS vandalized the wilderness.");
            }
          } else if (terraVitaeHealth > 0 &&
              (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                  locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
            if (locations[l].siege.timeuntilccs == 0 &&
                locations[l].siege.siege == 0) {
              locations[l].siege.siege = 1;
              locations[l].siege.siegetype = SIEGE_CCS;
              locations[l].siege.underattack = 1;
              locations[l].siege.timeuntilccs = -1;
              if (engenderedTerravitae != 0) {
                erase();
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText("The CCS is attacking ", gameLog);
                addText(locations[l].getName(0, false), gameLog);
                addText("!", gameLog);
                gameLog.newline();
                move(12, 1);
                addText(
                  "Because the LCS is not on hand, TV will have to fight this off themselves.",
                  gameLog,
                );
                move(15, 1);
                addText("Press Esc to ponder the situation...");
                await _raidBriefing();
              }
            }
          } else if (locations[l].siege.timeuntilccs == 0) {
            locations[l].siege.timeuntilccs = -1;
          }
        }
        // CIA
        if (locations[l].heat != 0 &&
            locations[l].siege.timeuntilcia == -1 &&
            locations[l].siege.siege == 0 &&
            offendedCia != 0 &&
            rng.draw(60) == 0 &&
            numpres > 0) {
          // Do they simply hire the Mafia?
          if (rng.draw(laws[LAW_ELECTIONS] + 6) == 0) {
            contractedMafia++;
            offendedCia--;
            int agentsleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  pool[pl].type == CREATURE_AGENT) {
                {
                  agentsleepercount = 1;
                  break;
                }
              }
            }
            if (agentsleepercount != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "A sleeper agent has reported that the CIA has hired ",
                gameLog,
              );
              move(9, 1);
              addText("Mafia hitmen to attack the LCS.", gameLog);
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          } else if (rng.draw(laws[LAW_PRIVACY] + 6) == 0) {
            contractedIca++;
            offendedCia--;
            int agentsleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  pool[pl].type == CREATURE_AGENT) {
                {
                  agentsleepercount = 1;
                  break;
                }
              }
            }
            if (agentsleepercount != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "A sleeper agent has reported that the CIA has hired ",
                gameLog,
              );
              move(9, 1);
              addText(
                "an international assassin agency to eliminate the LCS.",
                gameLog,
              );
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          }
          locations[l].siege.timeuntilcia = (rng.draw(3) + 1).toSigned(16);
          int agentsleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_AGENT) {
              {
                agentsleepercount = 1;
                break;
              }
            }
          }
          if (agentsleepercount != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "A sleeper agent has reported that the CIA is planning ",
              gameLog,
            );
            move(9, 1);
            addText("to launch an attack on ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilcia > 0) {
          locations[l].siege.timeuntilcia--;
        } else if (locations[l].siege.timeuntilcia == 0 &&
            locations[l].siege.siege == 0 &&
            offendedCia != 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilcia = -1;
          if (await armyCanSiege(SIEGE_CIA, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" has prevented a CIA attack on ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // CIA raids!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Unmarked black vans are surrounding the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          if (locations[l].compoundWalls & COMPOUND_CAMERAS != 0) {
            move(9, 1);
            addText(
              "Using some form of advanced technology, they've ",
              gameLog,
            );
            move(10, 1);
            addText("shut off the lights and the cameras!", gameLog);
            gameLog.nextMessage();
          } else if (locations[l].compoundWalls & COMPOUND_GENERATOR != 0) {
            move(9, 1);
            addText(
              "Using some form of advanced technology, they've ",
              gameLog,
            );
            move(10, 1);
            addText("shut off the lights!", gameLog);
            gameLog.nextMessage();
          } else {
            move(9, 1);
            addText("They've shut off the lights!", gameLog);
            gameLog.nextMessage();
          }
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_CIA;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 1;
          locations[l].siege.camerasOff = 1;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilcia == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilcia = -1;
            if (await armyCanSiege(SIEGE_CIA, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" has prevented a CIA attack on ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_CIA;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("the CIA is attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilcia == 0) {
          locations[l].siege.timeuntilcia = -1;
        }
        // HICKS
        if (locations[l].siege.siege == 0 &&
            offendedAmradio != 0 &&
            attitude[VIEW_AMRADIO] <= 75 &&
            (rng.draw(120) == 0 || amradioattacktarget == l) &&
            numpres > 0) {
          if (await armyCanSiege(SIEGE_HICKS, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " has prevented an attack by AM Radio listeners on ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          amradioattacktarget = -1;
          music.play(MUSIC_SIEGE);
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Masses dissatisfied with your lack of respect for AM Radio ",
            gameLog,
          );
          move(9, 1);
          addText("are storming the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_HICKS;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          offendedAmradio--;
        }
        if (locations[l].siege.siege == 0 &&
            offendedCablenews != 0 &&
            attitude[VIEW_CABLENEWS] <= 75 &&
            (rng.draw(120) == 0 || cablenewsattacktarget == l) &&
            numpres > 0) {
          if (await armyCanSiege(SIEGE_HICKS, 1, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " has prevented an attack by Cable News viewers against ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          cablenewsattacktarget = -1;
          music.play(MUSIC_SIEGE);
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Masses dissatisfied with your lack of respect for Cable News ",
            gameLog,
          );
          move(9, 1);
          addText("are storming the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_HICKS;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          offendedCablenews--;
        }
        // Firemen
        if (laws[LAW_FREESPEECH] == -2 &&
            locations[l].siege.timeuntilfiremen == -1 &&
            locations[l].siege.siege == 0 &&
            offendedFiremen != 0 &&
            numpres > 0 &&
            locations[l].compoundWalls & COMPOUND_PRINTINGPRESS != 0 &&
            rng.draw(90) == 0) {
          locations[l].siege.timeuntilfiremen = (rng.draw(3) + 1).toSigned(16);
          // Sleeper Firemen can warn you of an impending raid
          int firemensleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_FIREFIGHTER &&
                locations[pool[pl].location].city == locations[l].city) {
              firemensleepercount++;
            }
          }
          if (rng.draw(firemensleepercount + 1) > 0 || rng.draw(10) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            if (firemensleepercount != 0) {
              addText("A sleeper Fireman has informed you that ", gameLog);
            } else {
              addText("Word in the underground is that ", gameLog);
            }
            move(9, 1);
            addText("the Firemen are planning to burn ", gameLog);
            addText(locations[l].name, gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilfiremen > 0) {
          locations[l].siege.timeuntilfiremen--;
        } else if (laws[LAW_FREESPEECH] == -2 &&
            locations[l].siege.timeuntilfiremen == 0 &&
            locations[l].siege.siege == 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilfiremen = -1;
          if (await armyCanSiege(SIEGE_FIREMEN, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" has stopped the Firemen from burning ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Firemen raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Screaming fire engines pull up to the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          move(9, 1);
          addText("Armored firemen swarm out, pilot lights burning.", gameLog);
          gameLog.newline();
          await getKey();
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(1, 1);
          addText(
            "You hear a screeching voice over the sound of fire engine sirens:",
            gameLog,
          );
          gameLog.newline();
          move(3, 1);
          addText("Surrender yourselves!", gameLog);
          gameLog.newline();
          move(4, 1);
          addText(
            "Unacceptable Speech has occurred at this location.",
            gameLog,
          );
          gameLog.newline();
          move(6, 1);
          addText("Come quietly and you will not be harmed.", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_FIREMEN;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          offendedFiremen--;
        } else if (laws[LAW_FREESPEECH] == -2 &&
            terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilfiremen == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilfiremen = -1;
            if (await armyCanSiege(SIEGE_FIREMEN, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" has stopped the Firemen from burning ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_FIREMEN;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("The Firemen are attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (laws[LAW_FREESPEECH] == -2 &&
            locations[l].siege.timeuntilfiremen == 0) {
          locations[l].siege.timeuntilfiremen = -1;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("The Firemen have raided the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText(", an unoccupied safehouse.", gameLog);
          gameLog.newline();
          await getKey();
          int y = 9;
          for (int p = pool.length - 1; p >= 0; p--) {
            if (pool[p].location != l) {
              continue;
            }
            if (!pool[p].alive) {
              move(y++, 1);
              addText(pool[p].name, gameLog);
              addText("'s corpse has been recovered.", gameLog);
              gameLog.newline();
              await getKey();
              removeEntry(pool, p);
              continue;
            }
            if (pool[p].align != 1) {
              move(y++, 1);
              addText(pool[p].name, gameLog);
              addText(" has been rescued.", gameLog);
              gameLog.newline();
              await getKey();
              removeEntry(pool, p);
              continue;
            }
          }
          locations[l].loot.clear();
          if (locations[l].compoundWalls & COMPOUND_PRINTINGPRESS != 0) {
            move(10, 1);
            addText("The printing press is dismantled and burned.", gameLog);
            gameLog.newline();
            locations[l].compoundWalls &= ~COMPOUND_PRINTINGPRESS;
            offendedFiremen--;
          }
          if (locations[l].frontBusiness != -1) {
            move(12, 1);
            addText(
              "Materials relating to the business front have been destroyed.",
              gameLog,
            );
            gameLog.newline();
            locations[l].frontBusiness = -1;
          }
          gameLog.newline();
        } else if (laws[LAW_FREESPEECH] > -2 &&
            locations[l].siege.timeuntilfiremen == 0) {
          locations[l].siege.timeuntilfiremen = -1;
          offendedFiremen = 0;
        }
        // Church
        if (churchattacktarget == l &&
            (offendedChurch != 0 || locationCheckForWitchcraft(l)) &&
            numpres > 0) {
          if (await armyCanSiege(SIEGE_CHURCH, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" has stopped the religious masses from burning ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          // location_check_for_witchcraft() must set offended_church and churchattacktarget
          churchattacktarget = -1;
          music.play(MUSIC_SIEGE);
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Masses dissatisfied with your lack of respect for Christian",
            gameLog,
          );
          move(9, 1);
          addText("faith are storming the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_CHURCH;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          offendedChurch--;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (churchattacktarget == l && locations[l].siege.siege == 0) {
            if (await armyCanSiege(SIEGE_CHURCH, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(
                " has stopped the religious masses from burning ",
                gameLog,
              );
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_CHURCH;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Religious bigots are attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        }
        // Superheroes
        if (locations[l].heat != 0 &&
            locations[l].siege.timeuntilsuperheroes == -1 &&
            locations[l].siege.siege == 0 &&
            offendedSuperheroes != 0 &&
            locationCheckForSupercriminals(l) &&
            numpres > 0) {
          // location_check_for_supercriminals() must set offended_superheroes
          locations[l].siege.timeuntilsuperheroes = (rng.draw(3) + 1).toSigned(
            16,
          );
          int supersleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_SUPERHERO) {
              {
                supersleepercount = 1;
                break;
              }
            }
          }
          if (supersleepercount != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "A sleeper super has reported that a well-known superteam",
              gameLog,
            );
            move(9, 1);
            addText(" is planning to launch an attack on ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilsuperheroes > 0) {
          locations[l].siege.timeuntilsuperheroes--;
        } else if (locations[l].siege.timeuntilsuperheroes == 0 &&
            locations[l].siege.siege == 0 &&
            offendedSuperheroes != 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilsuperheroes = -1;
          if (await armyCanSiege(SIEGE_SUPERHEROES, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " has driven off a team of superheroes bent on attacking ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Superhero raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "A team of colorfully-costumed crime-fighters have infiltrated the ",
            gameLog,
          );
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          if (locations[l].compoundWalls & COMPOUND_CAMERAS != 0) {
            move(10, 1);
            addText("Using some form of unknown power, they've ", gameLog);
            move(11, 1);
            addText("shut off the lights and the cameras!", gameLog);
            gameLog.nextMessage();
          } else if (locations[l].compoundWalls & COMPOUND_GENERATOR != 0) {
            move(10, 1);
            addText("Using some form of unknown power, they've ", gameLog);
            move(11, 1);
            addText("shut off the lights!", gameLog);
            gameLog.nextMessage();
          } else {
            move(10, 1);
            addText("They've shut off the lights!", gameLog);
            gameLog.nextMessage();
          }
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_SUPERHEROES;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 1;
          locations[l].siege.camerasOff = 1;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilsuperheroes == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilsuperheroes = -1;
            if (await armyCanSiege(SIEGE_SUPERHEROES, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(
                " has driven off a team of superheroes bent on attacking ",
                gameLog,
              );
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_SUPERHEROES;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("A well-known super team is attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilsuperheroes == 0) {
          // Foiled superhero raids are not so quiet.
          locations[l].siege.timeuntilsuperheroes = -1;
          move(10, 1);
          addText("A televized super-team shows up at ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText(" but none of your liberals are there.", gameLog);
          gameLog.nextMessage();
        }
        // Supercriminals
        if (locations[l].siege.timeuntilsupercriminals == -1 &&
            rng.draw(120) == 0 &&
            (offendedSupercriminals != 0 ||
                endGameState == ENDGAME_CCS_SIEGES &&
                    (laws[LAW_SUPERHUMANS] == 2 ? 1 : 0).abs() != 0)) {
          // Do they simply hire the Mafia?
          if (rng.draw(laws[LAW_ELECTIONS] + 6) == 0) {
            offendedSupercriminals--;
            contractedMafia++;
            int supersleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  pool[pl].type == CREATURE_SUPERCRIMINAL) {
                {
                  supersleepercount = 1;
                  break;
                }
              }
            }
            if (supersleepercount != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "A sleeper super has reported that a super-powered crimelord",
                gameLog,
              );
              move(9, 1);
              addText("has hired the Mafia to take out the LCS.", gameLog);
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          } else if (rng.draw(laws[LAW_PRIVACY] + 6) == 0) {
            contractedIca++;
            offendedSupercriminals--;
            int supersleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  pool[pl].type == CREATURE_SUPERCRIMINAL) {
                {
                  supersleepercount = 1;
                  break;
                }
              }
            }
            if (supersleepercount != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "A sleeper super has reported that a super-powered crimelord",
                gameLog,
              );
              move(9, 1);
              addText(
                "has hired an international assassin agency to take you out!",
                gameLog,
              );
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          }
          locations[l].siege.timeuntilsupercriminals = (rng.draw(3) + 1)
              .toSigned(16);
          int supersleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_SUPERCRIMINAL) {
              {
                supersleepercount = 1;
                break;
              }
            }
          }
          if (supersleepercount != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "A sleeper super has reported that a group of criminal supers",
              gameLog,
            );
            move(9, 1);
            addText(" is planning to launch an attack on ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilsuperheroes > 0) {
          locations[l].siege.timeuntilsupercriminals--;
        } else if (locations[l].siege.timeuntilsupercriminals == 0 &&
            locations[l].siege.siege == 0 &&
            (offendedSupercriminals != 0 ||
                endGameState == ENDGAME_CCS_SIEGES) &&
            numpres > 0) {
          locations[l].siege.timeuntilsupercriminals = -1;
          if (await armyCanSiege(SIEGE_SUPERCRIMINALS, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " has driven off a gang of superpowered crooks bent on attacking ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Supercriminal raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(locations[l].getName(0, false), gameLog);
          addText(
            " is being stormed by a squad of super-powered criminals!",
            gameLog,
          );
          gameLog.newline();
          if (locations[l].compoundWalls & COMPOUND_CAMERAS != 0) {
            move(10, 1);
            addText("Using some form of unknown power, they've ", gameLog);
            move(11, 1);
            addText("shut off the lights and the cameras!", gameLog);
            gameLog.nextMessage();
          } else if (locations[l].compoundWalls & COMPOUND_GENERATOR != 0) {
            move(10, 1);
            addText("Using some form of unknown power, they've ", gameLog);
            move(11, 1);
            addText("shut off the lights!", gameLog);
            gameLog.nextMessage();
          } else {
            move(10, 1);
            addText("They've shut off the lights!", gameLog);
            gameLog.nextMessage();
          }
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_SUPERCRIMINALS;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 1;
          locations[l].siege.camerasOff = 1;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilsupercriminals == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilsupercriminals = -1;
            if (await armyCanSiege(SIEGE_SUPERCRIMINALS, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(
                " has driven off a gang of superpowered crooks bent on attacking ",
                gameLog,
              );
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_SUPERCRIMINALS;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("A group of super-powered thugs is attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilsupercriminals == 0) {
          locations[l].siege.timeuntilsupercriminals = -1;
        }
        // Mafia
        if (locations[l].siege.timeuntilmafia == -1 &&
            locations[l].siege.siege == 0 &&
            (locations[l].heat != 0 &&
                    offendedMafia != 0 &&
                    rng.draw(60) == 0 ||
                rng.draw(30) == 0 && contractedMafia != 0)) {
          // Hire the gangs
          if (rng.draw(3) == 0 && offendedMafia != 0) {
            offendedMafia--;
            contractedGangs++;
            int mafiasleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  (pool[pl].type == CREATURE_MAFIA_HITMAN ||
                      pool[pl].type == CREATURE_MAFIA_LADY ||
                      pool[pl].type == CREATURE_MAFIA_DON ||
                      pool[pl].type == CREATURE_MAFIA_YOYIMBO)) {
                mafiasleepercount = 1;
              }
            }
            if (mafiasleepercount != 0 || rng.draw(5) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("You have received ", gameLog);
              if (mafiasleepercount != 0) {
                addText("your Mobster's warning", gameLog);
              } else {
                addText("an anonymous tip", gameLog);
              }
              addText(" that the Mafia ", gameLog);
              move(9, 1);
              addText("have told the local drug gangs to kill the ", gameLog);
              move(10, 1);
              addText("LCS or else.", gameLog);
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          }
          // Hire the international assassins
          if (rng.draw(4 + laws[LAW_ELECTIONS]) == 0 && offendedMafia != 0) {
            offendedMafia--;
            contractedIca++;
            int mafiasleepercount = 0;
            for (int pl = 0; pl < pool.length; pl++) {
              if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                  (pool[pl].type == CREATURE_MAFIA_HITMAN ||
                      pool[pl].type == CREATURE_MAFIA_LADY ||
                      pool[pl].type == CREATURE_MAFIA_DON ||
                      pool[pl].type == CREATURE_MAFIA_YOYIMBO)) {
                mafiasleepercount = 1;
              }
            }
            if (mafiasleepercount != 0 || rng.draw(5) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("You have received ", gameLog);
              if (mafiasleepercount != 0) {
                addText("your Mobster's warning", gameLog);
              } else {
                addText("an anonymous tip", gameLog);
              }
              addText(" that the Mafia ", gameLog);
              move(9, 1);
              addText(
                "are hiring an international agency to deal with the LCS ",
                gameLog,
              );
              gameLog.nextMessage();
              await acknowledge(screen.text(8, 10));
            }
            continue;
          }
          locations[l].siege.timeuntilmafia = (rng.draw(3) + 1).toSigned(16);
          int mafiasleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                (pool[pl].type == CREATURE_MAFIA_HITMAN ||
                    pool[pl].type == CREATURE_MAFIA_LADY ||
                    pool[pl].type == CREATURE_MAFIA_DON ||
                    pool[pl].type == CREATURE_MAFIA_YOYIMBO)) {
              mafiasleepercount = 1;
            }
          }
          if (mafiasleepercount != 0 || rng.draw(5) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("You have received ", gameLog);
            if (mafiasleepercount != 0) {
              addText("your Mobster's warning", gameLog);
            } else {
              addText("an anonymous tip", gameLog);
            }
            addText(" that the Mafia ", gameLog);
            move(9, 1);
            addText("is planning to attack ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilmafia > 0 &&
            locations[l].siege.siege == 0) {
          locations[l].siege.timeuntilmafia--;
        } else if (locations[l].siege.timeuntilmafia == 0 &&
            locations[l].siege.siege == 0 &&
            (offendedMafia != 0 || contractedMafia != 0) &&
            numpres > 0) {
          locations[l].siege.timeuntilmafia = -1;
          if (await armyCanSiege(SIEGE_MAFIA, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" has convinced the Mafia to leave ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(" alone!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Mafia raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("1930s-era cars pull up to ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_MAFIA;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          if (offendedMafia > contractedMafia) {
            offendedMafia ~/= 2;
          } else {
            contractedMafia--;
          }
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilmafia == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilmafia = -1;
            if (await armyCanSiege(SIEGE_MAFIA, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" has convinced the Mafia to leave ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText(" alone!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_MAFIA;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("The Mafia is attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilmafia == 0) {
          locations[l].siege.timeuntilmafia = -1;
        }
        // Gangs
        if (locations[l].siege.timeuntilgangs == -1 &&
            locations[l].siege.siege == 0 &&
            (rng.draw(150) == 0 && offendedGangs != 0 ||
                rng.draw(30) == 0 && contractedGangs != 0) &&
            locations[l].needcar == 0) {
          locations[l].siege.timeuntilgangs = 0;
        } else if (rng.draw(2000) < 4 - laws[LAW_DRUGS] - laws[LAW_PRISONS] &&
            locations[l].type == SITE_BUSINESS_CRACKHOUSE) {
          // Gangs want their crackhouse back!
          offendedGangs++;
          locations[l].siege.timeuntilgangs = 0;
        } else if (locations[l].siege.timeuntilgangs > 0 &&
            locations[l].siege.siege == 0) {
          locations[l].siege.timeuntilmafia--;
        } else if (locations[l].siege.timeuntilgangs == 0 &&
            locations[l].siege.siege == 0 &&
            (offendedGangs != 0 || contractedGangs != 0) &&
            numpres > 0) {
          locations[l].siege.timeuntilgangs = -1;
          if (await armyCanSiege(SIEGE_GANGS, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("Drug gangs have lost a hopeless battle against ", gameLog);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" while trying to strike at ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText(" alone!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Gang raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Baggy-clothed gang members saunter up to ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText(" and shoot in the doors!", gameLog);
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_GANGS;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          if (contractedGangs != 0) {
            contractedGangs--;
          } else {
            offendedGangs--;
          }
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilgangs == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilgangs = -1;
            if (await armyCanSiege(SIEGE_GANGS, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "Drug gangs have lost a hopeless battle against ",
                gameLog,
              );
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" while trying to strike at ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText(" alone!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_GANGS;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Gangbangers are raiding ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilgangs == 0) {
          locations[l].siege.timeuntilgangs = -1;
        }
        // Terra Vitae
        if ((locations[l].heat != 0 ||
                locations[l].compoundWalls & COMPOUND_PRINTINGPRESS != 0) &&
            locations[l].siege.timeuntilterravitae == -1 &&
            locations[l].siege.siege == 0 &&
            rng.draw(60) == 0 &&
            numpres > 0 &&
            offendedTerravitae != 0) {
          locations[l].siege.timeuntilterravitae = (rng.draw(3) + 1).toSigned(
            16,
          );
        } else if (locations[l].siege.timeuntilterravitae > 0) {
          locations[l].siege.timeuntilterravitae--;
        } else if (locations[l].siege.timeuntilterravitae == 0 &&
            locations[l].siege.siege == 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilterravitae = -1;
          if (await armyCanSiege(SIEGE_TERRAVITAE, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "You are pretty sure that Terra Vitae tried to attack ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText(", but ", gameLog);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " convinced them that discretion was the better part of valor!",
              gameLog,
            );
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // TV raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Small white cars and dirty brown pickups pull up to ",
            gameLog,
          );
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          await getKey();
          // Terra Vitae Raids safehouse
          erase();
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Terra Vitae members come out and break through the second-floor windows!",
            gameLog,
          );
          gameLog.nextMessage();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_TERRAVITAE;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
        } else if (locations[l].siege.timeuntilterravitae == 0) {
          locations[l].siege.timeuntilterravitae = -1;
        }
        // Assassins
        if (contractedIca != 0 &&
            locations[l].siege.timeuntilassassins == -1 &&
            locations[l].siege.siege == 0 &&
            rng.draw(30) == 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilassassins = (rng.draw(3) + 1).toSigned(
            16,
          );
          int agentsleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                pool[pl].type == CREATURE_AGENCYASSASSIN) {
              {
                agentsleepercount = 1;
                break;
              }
            }
          }
          if (agentsleepercount != 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(
              "A sleeper assassin has reported that a contract is out ",
              gameLog,
            );
            move(9, 1);
            addText("on you, now. They plan to catch you at ", gameLog);
            addText(locations[l].name, gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else if (locations[l].siege.timeuntilassassins > 0 &&
            locations[l].siege.siege == 0) {
          locations[l].siege.timeuntilassassins--;
        } else if (locations[l].siege.timeuntilassassins == 0 &&
            locations[l].siege.siege == 0 &&
            contractedIca != 0 &&
            numpres > 0) {
          // Revolutionary armies are NOT capable of stopping the international assassins. They are too good at stealth / disguise!
          music.play(MUSIC_SIEGE);
          locations[l].siege.timeuntilassassins = -1;
          // Assassin raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "Your liberals get the sense that something is wrong at ",
            gameLog,
          );
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.nextMessage();
          if (await armyCanSiege(SIEGE_ICA, 0, l) == 0) {
            addText(" Even ", gameLog);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" cannot protect you!", gameLog);
            gameLog.newline();
            await getKey();
            continue;
          }
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_ICA;
          locations[l].siege.underattack = 1;
          locations[l].siege.lightsOff = 0;
          locations[l].siege.camerasOff = 0;
          contractedIca--;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilassassins == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_ICA;
            locations[l].siege.underattack = 1;
            locations[l].siege.timeuntilassassins = -1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(locations[l].getName(0, false), gameLog);
              addText(" is under assault by assassins!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilassassins == 0) {
          locations[l].siege.timeuntilassassins = -1;
        }
        // Supervillains
        for (int i = 0; i < 3 && necState > NEC_DORMANT; i++) {
          bool lcstarget = false;
          bool tvtarget = false;
          if (locations[l].heat != 0 && numpres > 0) {
            lcstarget = true;
          }
          if (terraVitaeHealth > 0 &&
                  (locations[l].type == SITE_RESIDENTIAL_TERRAVITAE ||
                      locations[l].type == SITE_BUSINESS_TERRAVITAE) ||
              locations[l].type == SITE_OUTDOOR_WILDERNESS) {
            tvtarget = true;
          }
          if (locations[l].siege.timeuntilsupervillains == -1 &&
              rng.draw(200) == 0 &&
              locations[l].siege.siege == 0 &&
              (lcstarget || tvtarget)) {
            locations[l].siege.timeuntilsupervillains = (rng.draw(3) + 1)
                .toSigned(16);
            locations[l].siege.supervillaintypeattacking =
                (await uniqueCreatures.getSupervillainType(i)).toSigned(16);
          } else if (locations[l].siege.timeuntilsupervillains > 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilsupervillains--;
          } else if (locations[l].siege.timeuntilsupervillains == 0 &&
              locations[l].siege.siege == 0 &&
              uniqueCreatures.supervillainTypeRepresented(
                locations[l].siege.supervillaintypeattacking,
              ) &&
              numpres > 0) {
            music.play(MUSIC_SIEGE);
            locations[l].siege.timeuntilsupervillains = -1;
            // Supervillain raid!
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("An evil supervillain's minions are raiding the ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.nextMessage();
            if (await armyCanSiege(SIEGE_SUPERVILLAIN, 0, l) == 0) {
              addText(" Even ", gameLog);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" cannot stem the onslaught!", gameLog);
              gameLog.newline();
              await getKey();
              continue;
            }
            await getKey();
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_SUPERVILLAIN;
            locations[l].siege.underattack = 1;
            locations[l].siege.lightsOff = 0;
            locations[l].siege.camerasOff = 0;
          } else if (locations[l].type == SITE_OUTDOOR_WILDERNESS) {
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(
                "Supervillains are assaulting the wilderness for sheer kicks!",
                gameLog,
              );
              gameLog.newline();
              locations[l].siege.siege = 1;
              locations[l].siege.siegetype = SIEGE_SUPERVILLAIN;
              locations[l].siege.underattack = 1;
              await getKey();
            }
          } else if (terraVitaeHealth > 0 &&
              (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                  locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
            if (locations[l].siege.timeuntilsupervillains == 0 &&
                locations[l].siege.siege == 0) {
              locations[l].siege.siege = 1;
              locations[l].siege.siegetype = SIEGE_SUPERVILLAIN;
              locations[l].siege.underattack = 1;
              locations[l].siege.timeuntilsupervillains = -1;
              if (engenderedTerravitae != 0) {
                erase();
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText(" A supervillain is attacking ", gameLog);
                addText(locations[l].getName(0, false), gameLog);
                addText("!", gameLog);
                gameLog.newline();
                move(12, 1);
                addText(
                  "Because the LCS is not on hand, TV will have to fight this off themselves.",
                  gameLog,
                );
                move(15, 1);
                addText("Press Esc to ponder the situation...");
                await _raidBriefing();
              }
            }
          } else if (locations[l].siege.timeuntilsupervillains == 0) {
            locations[l].siege.timeuntilsupervillains = -1;
          }
        }
        // Murderers
        if (locations[l].heat != 0 &&
            locations[l].siege.timeuntilmurderers == -1 &&
            locations[l].siege.siege == 0 &&
            offendedMurderers != 0 &&
            rng.draw(180) == 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilmurderers = (rng.draw(7) + 1).toSigned(
            16,
          );
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(
            "You've heard word through the underground that someone ",
            gameLog,
          );
          move(9, 1);
          addText("is gathering friends to attack the LCS.", gameLog);
          await readKey();
        } else if (locations[l].siege.timeuntilmurderers > 0) {
          locations[l].siege.timeuntilmurderers--;
        } else if (locations[l].siege.timeuntilmurderers == 0 &&
            locations[l].siege.siege == 0 &&
            offendedMurderers != 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilmurderers = -1;
          if (await armyCanSiege(SIEGE_MURDERERS, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(" has managed to keep the murderers away from ", gameLog);
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Murderers raids!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Unmarked pickup trucks drive up to the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_MURDERERS;
          locations[l].siege.underattack = 1;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilmurderers == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilmurderers = -1;
            if (await armyCanSiege(SIEGE_MURDERERS, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(" has managed to keep the murderers away from ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_MURDERERS;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Murderers are attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilmurderers == 0) {
          locations[l].siege.timeuntilmurderers = -1;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Murderers are attacking ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
        }
        // Sports teams
        if (locations[l].heat != 0 &&
            locations[l].siege.timeuntilsportsteams == -1 &&
            locations[l].siege.siege == 0 &&
            offendedSportsteams != 0 &&
            rng.draw(180) == 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilsportsteams = (rng.draw(7) + 1).toSigned(
            16,
          );
          for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
                (pool[p].type == CREATURE_ATHLETE ||
                    pool[p].type == CREATURE_FOOTBALLCOACH ||
                    pool[p].type == CREATURE_CHEERLEADER)) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Your sleeper ", gameLog);
              addText(pool[p].name);
              addText(
                " has warned you that a conservative sports team and its fans ",
                gameLog,
              );
              move(9, 1);
              addText("is organizing a \"game\" with the LCS.", gameLog);
              await acknowledgeRaw(screen.text(8, 10));
            }
          }
        } else if (locations[l].siege.timeuntilsportsteams > 0) {
          locations[l].siege.timeuntilsportsteams--;
        } else if (locations[l].siege.timeuntilsportsteams == 0 &&
            locations[l].siege.siege == 0 &&
            offendedSportsteams != 0 &&
            numpres > 0) {
          locations[l].siege.timeuntilsportsteams = -1;
          if (await armyCanSiege(SIEGE_SPORTSTEAMS, 0, l) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
            addText(
              " slaughtered players, fans, and cheerleaders of a sports team trying to get at ",
              gameLog,
            );
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await acknowledge(screen.text(8, 10));
            continue;
          }
          music.play(MUSIC_SIEGE);
          // Sports teams raid!
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Large busses pull up to the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
          await getKey();
          locations[l].siege.siege = 1;
          locations[l].siege.siegetype = SIEGE_SPORTSTEAMS;
          locations[l].siege.underattack = 1;
        } else if (terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          if (locations[l].siege.timeuntilsportsteams == 0 &&
              locations[l].siege.siege == 0) {
            locations[l].siege.timeuntilsportsteams = -1;
            if (await armyCanSiege(SIEGE_SPORTSTEAMS, 0, l) == 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(revolutionaryArmies[getArmyForLocation(l)].name, gameLog);
              addText(
                " slaughtered players, fans, and cheerleaders of a sports team trying to get at ",
                gameLog,
              );
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              await acknowledge(screen.text(8, 10));
              continue;
            }
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_SPORTSTEAMS;
            locations[l].siege.underattack = 1;
            if (engenderedTerravitae != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("A sports team is attacking ", gameLog);
              addText(locations[l].getName(0, false), gameLog);
              addText("!", gameLog);
              gameLog.newline();
              move(12, 1);
              addText(
                "Because the LCS is not on hand, TV will have to fight this off themselves.",
                gameLog,
              );
              move(15, 1);
              addText("Press Esc to ponder the situation...");
              await _raidBriefing();
            }
          }
        } else if (locations[l].siege.timeuntilsportsteams == 0) {
          locations[l].siege.timeuntilsportsteams = -1;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("A sports team is attacking ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          addText("!", gameLog);
          gameLog.newline();
        }
        // Revolutionary Armies
        final localarmy = getArmyForLocation(l);
        if (localarmy < 0) {
          continue;
        } else {
          if (locations[l].heat != 0 &&
              locations[l].siege.timeuntilrevolutionaries == -1 &&
              locations[l].siege.siege == 0 &&
              rng.draw(180) == 0 &&
              numpres > 0 &&
              await armyCanSiege(SIEGE_REVOLUTIONARYARMY, 0, l) != 0) {
            locations[l].siege.timeuntilrevolutionaries = (rng.draw(4) + 1)
                .toSigned(16);
          } else if (locations[l].siege.timeuntilrevolutionaries > 0) {
            locations[l].siege.timeuntilrevolutionaries--;
          } else if (locations[l].siege.timeuntilrevolutionaries == 0 &&
              locations[l].siege.siege == 0 &&
              numpres > 0) {
            music.play(MUSIC_SIEGE);
            locations[l].siege.timeuntilrevolutionaries = -1;
            // Revel army raids!
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(revolutionaryArmies[localarmy].name, gameLog);
            addText(" have surrounded ");
            addText(locations[l].getName(0, false), gameLog);
            addText("!", gameLog);
            gameLog.newline();
            await getKey();
            locations[l].siege.siege = 1;
            locations[l].siege.siegetype = SIEGE_REVOLUTIONARYARMY;
            locations[l].siege.underattack = 1;
          } else {
            locations[l].siege.timeuntilrevolutionaries = -1;
          }
        }
      }
    }
  }

  Future<void> siegeTurn(int clearformess) async {
    if (disbanding != 0) {
      return;
    }
    // Count people at each location
    int l = 0;
    final liberalcount = List<int>.filled(locations.length, 0);
    final foodPrep = FixedText(locations.length);
    // Clear food_prep and liberalcount lists
    clearValues(foodPrep);
    clearValues(liberalcount);
    for (int p = 0; p < pool.length; p++) {
      if (!pool[p].alive) {
        continue;
      }
      if (pool[p].align != 1) {
        continue;
      }
      if (pool[p].location == -1) {
        continue;
      }
      liberalcount[pool[p].location]++;
    }
    for (l = 0; l < locations.length; l++) {
      if (locations[l].siege.siege != 0) {
        // resolve sieges with no people
        if (liberalcount[l] == 0 &&
            locations[l].renting != RENTING_TERRAVITAE) {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          if (locations[l].type == SITE_OUTDOOR_WILDERNESS) {
            if ((await resolveWildernessAttack(
                      locations[l].siege.siegetype,
                      locations[l].siege.escalationstate,
                    )
                    ? 1
                    : 0) ==
                1) {
              continue;
            } else {
              locations[l].siege.siege = 0;
            }
          }
          move(8, 1);
          addText("Conservatives have raided the ", gameLog);
          addText(locations[l].getName(0, false), gameLog);
          if (locations[l].type == SITE_OUTDOOR_WILDERNESS) {
            addText(", which was unoccupied.");
          } else {
            addText(", an unoccupied safehouse.", gameLog);
          }
          gameLog.newline();
          if (locations[l].siege.siegetype == SIEGE_CCS &&
              locations[l].type == SITE_INDUSTRY_WAREHOUSE) {
            locations[l].renting = RENTING_CCS;
          }
          await getKey();
          int y = 9;
          for (int p = pool.length - 1; p >= 0; p--) {
            if (pool[p].location != l) {
              continue;
            }
            if (!pool[p].alive) {
              move(y++, 1);
              addText(pool[p].name);
              addText("'s corpse has been recovered.", gameLog);
              gameLog.newline();
              await getKey();
              removeEntry(pool, p);
              continue;
            }
            if (pool[p].align != 1) {
              move(y++, 1);
              addText(pool[p].name);
              addText(" has been rescued.", gameLog);
              gameLog.newline();
              await getKey();
              removeEntry(pool, p);
              continue;
            }
          }
          locations[l].loot.clear();
          for (int v = vehicles.length - 1; v >= 0; v--) {
            if (vehicles[v].getLocation() == l) {
              removeEntry(vehicles, v);
            }
          }
          gameLog.newline();
          locations[l].siege.siege = 0;
        } else if (liberalcount[l] == 0 &&
            terraVitaeHealth > 0 &&
            (locations[l].type == SITE_BUSINESS_TERRAVITAE ||
                locations[l].type == SITE_RESIDENTIAL_TERRAVITAE)) {
          await resolveSiegeTerraVitae(
            locations[l].type,
            locations[l].siege.siegetype,
            locations[l].siege.escalationstate,
          );
          locations[l].siege.siege = 0;
        }
        if (locations[l].siege.siege == 0) continue;
        if (locations[l].siege.underattack == 0) {
          // Seperate logging message.
          gameLog.record("A day passes while under siege...");
          gameLog.newline();
          // EAT
          bool starving = false;
          final eaters = numberEating(l);
          if (locations[l].compoundStores == 0 && eaters > 0) {
            starving = true;
            if (clearformess != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("Your Liberals are starving!", gameLog);
            gameLog.newline();
            await getKey();
          }
          if (locations[l].compoundStores >= eaters) {
            locations[l].compoundStores -= eaters;
          } else {
            locations[l].compoundStores = 0;
          }
          // ATTACK!
          int attack = 0;
          for (int p = 0; p < pool.length; p++) {
            if (!pool[p].alive || pool[p].location != l) {
              continue;
            }
            if (starving) {
              pool[p].blood -= rng.draw(8) + 4;
            }
            // Check if liberal starved to death.
            if (pool[p].blood <= 0) {
              await pool[p].die();
              if (pool[p].type == CREATURE_TERRAVITAE_LEADER) {
                newsStories.add(
                  tvLeaderDiesStory(pool[p], TVDEATH_STARVATION)!,
                );
              }
              if (clearformess != 0) {
                erase();
              } else {
                makeDelimiter(8, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText(" has starved to death.", gameLog);
              gameLog.newline();
              await getKey();
            }
          }
          if (rng.draw(12) == 0) {
            attack = 1;
          }
          if (attack != 0) {
            if (clearformess != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("The cops are coming!", gameLog);
            gameLog.newline();
            await getKey();
            locations[l].siege.underattack = 1;
          } else {
            int noBad = 1;
            // CUT LIGHTS
            if (locations[l].siege.lightsOff == 0 &&
                locations[l].compoundWalls & COMPOUND_GENERATOR == 0 &&
                rng.draw(10) == 0) {
              noBad = 0;
              if (clearformess != 0) {
                erase();
              } else {
                makeDelimiter(8, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("The police have cut the lights!", gameLog);
              gameLog.newline();
              await getKey();
              locations[l].siege.lightsOff = 1;
            }
            // SNIPER
            if (locations[l].compoundWalls & COMPOUND_BASIC == 0 &&
                rng.draw(5) == 0) {
              noBad = 0;
              final pol = <int>[];
              for (int p = 0; p < pool.length; p++) {
                if (pool[p].alive && pool[p].location == l) {
                  pol.add(p);
                }
              }
              if (pol.isNotEmpty) {
                if (clearformess != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                final targ = rng.pick(pol);
                if (rng.draw(100) >
                    rules.scale(
                      CampaignRule.juiceSiegePercent,
                      pool[targ].juice,
                    )) {
                  addText("A sniper takes out ", gameLog);
                  addText(pool[targ].name, gameLog);
                  addText("!", gameLog);
                  gameLog.newline();
                  if (pool[targ].align == 1) {
                    statDead++;
                    liberalcount[l]--;
                  }
                  removeSquadInfo(pool[targ]);
                  await pool[targ].die();
                  if (pool[targ].type == CREATURE_TERRAVITAE_LEADER) {
                    newsStories.add(
                      tvLeaderDiesStory(pool[targ], TVDEATH_SNIPER)!,
                    );
                  }
                } else {
                  addText("A sniper nearly hits ", gameLog);
                  addText(pool[targ].name, gameLog);
                  addText("!", gameLog);
                  gameLog.newline();
                }
                await getKey();
              }
            }
            if (locations[l].siege.escalationstate >= 3 && rng.draw(3) == 0) {
              noBad = 0;
              // AIR STRIKE!
              bool hit = true;
              if (clearformess != 0) {
                erase();
              } else {
                makeDelimiter(8, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("You hear planes streak overhead!", gameLog);
              gameLog.newline();
              await getKey();
              final hasAAGun = locations[l].compoundWalls & COMPOUND_AAGUN != 0;
              final hasGenerator =
                  locations[l].compoundWalls & COMPOUND_GENERATOR != 0;
              if (hasAAGun) {
                if (clearformess != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                move(8, 1);
                addText(
                  "The thunder of the anti-aircraft gun shakes the compound!",
                  gameLog,
                );
                gameLog.newline();
                await getKey();
                if (clearformess != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                move(8, 1);
                if (rng.draw(5) != 0) {
                  hit = false;
                  if (rng.draw(2) != 0) {
                    addText(
                      "You didn't shoot any down, but you've made them think twice!",
                      gameLog,
                    );
                    await getKey();
                  } else {
                    addText(
                      "Hit! One of the bombers slams into to the ground.",
                      gameLog,
                    );
                    gameLog.newline();
                    await getKey();
                    if (clearformess != 0) {
                      erase();
                    } else {
                      makeDelimiter(8, 0);
                    }
                    move(8, 1);
                    addText(
                      "It's all over the TV. Squad Juice award is +${rules.juiceChange(20)}!",
                      gameLog,
                    );
                    for (int p = 0; p < pool.length; p++) {
                      addJuice(pool[p], 20, 1000);
                    }
                    await getKey();
                    // Make movie
                    await checkMovieInspiration(
                      20,
                      GENRE_ACTION,
                      VIEW_LIBERALCRIMESQUAD,
                      VIEW_POLICEBEHAVIOR,
                      ALIGN_ELITELIBERAL,
                      INSPIRATION_SIEGE,
                      -1,
                      1,
                    );
                  }
                  gameLog.newline();
                } else {
                  addText("A skilled pilot gets through!", gameLog);
                  gameLog.newline();
                  await getKey();
                }
              }
              if (hit) {
                if (clearformess != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                move(8, 1);
                addText("Explosions rock the compound!", gameLog);
                gameLog.newline();
                await getKey();
                if (hasAAGun && rng.draw(3) == 0) {
                  if (clearformess != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  move(8, 1);
                  addText("The anti-aircraft gun takes a direct hit!", gameLog);
                  gameLog.newline();
                  await getKey();
                  if (clearformess != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  move(8, 1);
                  addText(
                    "There's nothing left but smoking wreckage...",
                    gameLog,
                  );
                  gameLog.newline();
                  await getKey();
                  locations[l].compoundWalls &= ~COMPOUND_AAGUN;
                } else if (hasGenerator && rng.draw(3) == 0) {
                  if (clearformess != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  move(8, 1);
                  addText("The generator has been destroyed!", gameLog);
                  gameLog.newline();
                  await getKey();
                  if (clearformess != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  move(8, 1);
                  addText("The lights fade and all is dark.", gameLog);
                  gameLog.newline();
                  await getKey();
                  locations[l].compoundWalls &= ~COMPOUND_GENERATOR;
                  locations[l].siege.lightsOff = 1;
                }
                if (rng.draw(2) == 0) {
                  final pol = <int>[];
                  for (int p = 0; p < pool.length; p++) {
                    if (pool[p].alive && pool[p].location == l) {
                      pol.add(p);
                    }
                  }
                  if (pol.isNotEmpty) {
                    if (clearformess != 0) {
                      erase();
                    } else {
                      makeDelimiter(8, 0);
                    }
                    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                    move(8, 1);
                    final targ = rng.pick(pol);
                    if (rng.draw(100) >
                        rules.scale(
                          CampaignRule.juiceSiegePercent,
                          pool[targ].juice,
                        )) {
                      addText(pool[targ].name, gameLog);
                      addText(" was killed in the bombing!", gameLog);
                      gameLog.newline();
                      if (pool[targ].align == 1) {
                        statDead++;
                        liberalcount[l]--;
                      }
                      removeSquadInfo(pool[targ]);
                      await pool[targ].die();
                      if (pool[targ].type == CREATURE_TERRAVITAE_LEADER) {
                        newsStories.add(
                          tvLeaderDiesStory(pool[targ], TVDEATH_AIRFORCE)!,
                        );
                      }
                    } else {
                      addText(pool[targ].name, gameLog);
                      addText(" narrowly avoided death!", gameLog);
                      gameLog.newline();
                    }
                    await getKey();
                  }
                  // Make movie
                  await checkMovieInspiration(
                    20,
                    GENRE_ACTION,
                    VIEW_MILITARY,
                    VIEW_LIBERALCRIMESQUAD,
                    ALIGN_CONSERVATIVE,
                    INSPIRATION_SIEGE,
                    -1,
                    1,
                  );
                } else {
                  if (clearformess != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  move(8, 1);
                  addText("Fortunately, no one is hurt.", gameLog);
                  gameLog.newline();
                  await getKey();
                }
              }
            }
            if (locations[l].compoundWalls & COMPOUND_TANKTRAPS != 0 &&
                locations[l].siege.escalationstate >= 3 &&
                rng.draw(15) == 0) {
              noBad = 0;
              // ENGINEERS
              if (clearformess != 0) {
                erase();
              } else {
                makeDelimiter(8, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText("Army engineers have removed your tank traps.", gameLog);
              gameLog.newline();
              await getKey();
              if (clearformess != 0) {
                move(9, 1);
              } else {
                makeDelimiter(8, 0);
                move(8, 1);
              }
              addText(
                "The tank moves forward to your compound entrance.",
                gameLog,
              );
              gameLog.newline();
              await getKey();
              locations[l].compoundWalls &= ~COMPOUND_TANKTRAPS;
            }
            // ELITE REPORTER SNEAKS IN
            if (rng.draw(20) == 0 && noBad != 0 && liberalcount[l] > 0) {
              final repname = FixedText(200);
              generateName(repname, GENDER_NEUTRAL);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              erase();
              move(1, 1);
              addText("Elitist ", gameLog);
              addText(repname, gameLog);
              addText(" from the ", gameLog);
              switch (rng.draw(5)) {
                case 0:
                  addText("news program", gameLog);
                case 1:
                  addText("news magazine", gameLog);
                case 2:
                  addText("website", gameLog);
                case 3:
                  addText("scandal rag", gameLog);
                case 4:
                  addText("newspaper", gameLog);
              }
              addText(" ");
              switch (rng.draw(12)) {
                case 0:
                  addText("Daily", gameLog);
                case 1:
                  addText("Nightly", gameLog);
                case 2:
                  addText("Current", gameLog);
                case 3:
                  addText("Pressing", gameLog);
                case 4:
                  addText("Socialist", gameLog);
                case 5:
                  addText("American", gameLog);
                case 6:
                  addText("National", gameLog);
                case 7:
                  addText("Union", gameLog);
                case 8:
                  addText("Foreign", gameLog);
                case 9:
                  addText("Associated", gameLog);
                case 10:
                  addText("International", gameLog);
                case 11:
                  addText("County", gameLog);
              }
              addText(" ", gameLog);
              switch (rng.draw(11)) {
                case 0:
                  addText("Reporter", gameLog);
                case 1:
                  addText("Issue", gameLog);
                case 2:
                  addText("Take", gameLog);
                case 3:
                  addText("Constitution", gameLog);
                case 4:
                  addText("Times", gameLog);
                case 5:
                  addText("Post", gameLog);
                case 6:
                  addText("News", gameLog);
                case 7:
                  addText("Affair", gameLog);
                case 8:
                  addText("Statesman", gameLog);
                case 9:
                  addText("Star", gameLog);
                case 10:
                  addText("Inquirer", gameLog);
              }
              move(2, 1);
              addText("got into the compound somehow!", gameLog);
              gameLog.newline();
              await getKey();
              int best = -1;
              for (int p = 0, bestvalue = -1000; p < pool.length; p++) {
                if (!pool[p].alive ||
                    pool[p].align != 1 ||
                    pool[p].location != l) {
                  continue;
                }
                final sum =
                    pool[p].getAttribute(ATTRIBUTE_INTELLIGENCE, true) +
                    pool[p].getAttribute(ATTRIBUTE_HEART, true) +
                    pool[p].getSkill(SKILL_PERSUASION) +
                    rules.scale(CampaignRule.juiceSiegePercent, pool[p].juice);
                if (sum > bestvalue) {
                  best = p;
                  bestvalue = sum;
                }
              }
              if (best == -1) continue;
              move(4, 1);
              addText(pool[best].name, gameLog);
              addText(" decides to give an interview.", gameLog);
              gameLog.newline();
              await getKey();
              move(6, 1);
              addText(
                "The interview is wide-ranging, covering a variety of topics.",
                gameLog,
              );
              gameLog.newline();
              await getKey();
              final segmentpower =
                  pool[best].attributeRoll(ATTRIBUTE_INTELLIGENCE) +
                  pool[best].attributeRoll(ATTRIBUTE_HEART) +
                  pool[best].skillRoll(SKILL_PERSUASION) +
                  pool[best].skillRoll(SKILL_PERSUASION) +
                  pool[best].skillRoll(SKILL_PERSUASION);
              int moviealign = 0;
              move(8, 1);
              if (segmentpower < 15) {
                addText(repname, gameLog);
                addText(" canceled the interview halfway through", gameLog);
                move(9, 1);
                addText(
                  "and later used the material for a Broadway play called",
                  gameLog,
                );
                move(10, 1);
                switch (rng.draw(11)) {
                  case 0:
                    addText("Flaming", gameLog);
                  case 1:
                    if (laws[LAW_FREESPEECH] == -2) {
                      addText("Dumb", gameLog);
                    } else {
                      addText("Retarded", gameLog);
                    }
                  case 2:
                    addText("Insane", gameLog);
                  case 3:
                    addText("Crazy", gameLog);
                  case 4:
                    addText("Loopy", gameLog);
                  case 5:
                    addText("Idiot", gameLog);
                  case 6:
                    addText("Empty-Headed", gameLog);
                  case 7:
                    addText("Nutty", gameLog);
                  case 8:
                    addText("Half-Baked", gameLog);
                  case 9:
                    addText("Pot-Smoking", gameLog);
                  case 10:
                    addText("Stoner", gameLog);
                }
                addText(" ", gameLog);
                switch (rng.draw(10)) {
                  case 0:
                    addText("Liberal", gameLog);
                  case 1:
                    addText("Socialist", gameLog);
                  case 2:
                    addText("Anarchist", gameLog);
                  case 3:
                    addText("Communist", gameLog);
                  case 4:
                    addText("Marxist", gameLog);
                  case 5:
                    addText("Green", gameLog);
                  case 6:
                    addText("Elite", gameLog);
                  case 7:
                    addText("Guerrilla", gameLog);
                  case 8:
                    addText("Commando", gameLog);
                  case 9:
                    addText("Soldier", gameLog);
                }
                addText(".", gameLog);
                gameLog.newline();
                moviealign = ALIGN_ARCHCONSERVATIVE;
              } else if (segmentpower < 20) {
                addText("But the interview is so boring that ", gameLog);
                addText(repname, gameLog);
                addText(" falls asleep.", gameLog);
                gameLog.newline();
                moviealign = ALIGN_CONSERVATIVE;
              } else if (segmentpower < 25) {
                addText("But ", gameLog);
                addText(pool[best].name, gameLog);
                addText(" stutters nervously the whole time.", gameLog);
                gameLog.newline();
                moviealign = ALIGN_CONSERVATIVE;
              } else if (segmentpower < 30) {
                addText(pool[best].name, gameLog);
                addText(
                  "'s verbal finesse leaves something to be desired.",
                  gameLog,
                );
                gameLog.newline();
                moviealign = ALIGN_MODERATE;
              } else if (segmentpower < 45) {
                addText(pool[best].name, gameLog);
                addText(" represents the LCS well.", gameLog);
                gameLog.newline();
                moviealign = ALIGN_LIBERAL;
              } else if (segmentpower < 60) {
                addText("The discussion was exciting and dynamic.", gameLog);
                move(9, 1);
                addText(
                  "Even the Cable News and AM Radio spend days talking about it.",
                  gameLog,
                );
                gameLog.newline();
                moviealign = ALIGN_ELITELIBERAL;
              } else {
                addText(repname);
                addText(" later went on to win a Pulitzer for it.", gameLog);
                move(9, 1);
                addText("Virtually everyone in America was moved by ", gameLog);
                addText(pool[best].name, gameLog);
                addText("'s words.", gameLog);
                gameLog.newline();
                moviealign = ALIGN_ELITELIBERAL;
              }
              await getKey();
              // CHECK PUBLIC OPINION
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 20, 1, 100);
              changePublicOpinion(
                VIEW_LIBERALCRIMESQUADPOS,
                (segmentpower - 25) ~/ 2,
                (segmentpower + 50).toSigned(8),
                100,
              );
              for (int v = 0; v < 5; v++) {
                changePublicOpinion(
                  rng.draw(VIEWNUM - 4),
                  (segmentpower - 25) ~/ 2,
                  1,
                  100,
                );
              }
              // Check movie
              switch (rng.draw(2)) {
                case 0:
                  await checkMovieInspiration(
                    10 + segmentpower ~/ 4,
                    GENRE_ACTION,
                    VIEW_LIBERALCRIMESQUADPOS,
                    VIEW_POLICEBEHAVIOR,
                    moviealign,
                    INSPIRATION_SIEGE,
                    -1,
                    1,
                  );
                case 1:
                  await checkMovieInspiration(
                    10 + segmentpower ~/ 4,
                    GENRE_DRAMA,
                    VIEW_LIBERALCRIMESQUADPOS,
                    VIEW_POLICEBEHAVIOR,
                    moviealign,
                    INSPIRATION_SIEGE,
                    -1,
                    1,
                  );
              }
            }
          }
          gameLog.newline();
        }
      }
    }
  }

  Future<void> giveUp() async {
    int loc = -1;
    if (selectedSiege != -1) {
      loc = selectedSiege;
    }
    if (activeSquad != null) {
      loc = activeSquad!.squad[0]!.location;
    }
    if (loc == -1) {
      return;
    }
    if (locations[loc].renting > 1) {
      locations[loc].renting = RENTING_NOCONTROL;
    }
    // IF POLICE, END SIEGE
    if (locations[loc].siege.siegetype == SIEGE_POLICE ||
        locations[loc].siege.siegetype == SIEGE_FIREMEN ||
        locations[loc].siege.siegetype == SIEGE_SUPERHEROES) {
      music.play(MUSIC_SIEGE);
      final polsta = findPoliceStation(loc);
      // END SIEGE
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(1, 1);
      if (locations[loc].siege.siegetype == SIEGE_POLICE &&
          locations[loc].siege.escalationstate == 0) {
        addText("The police", gameLog);
      } else if (locations[loc].siege.siegetype == SIEGE_POLICE &&
          locations[loc].siege.escalationstate >= 1) {
        addText("The soldiers", gameLog);
      } else if (locations[loc].siege.siegetype == SIEGE_FIREMEN) {
        addText("The firemen", gameLog);
      } else {
        addText("The superheroes", gameLog);
      }
      addText(" confiscate everything, including Squad weapons.", gameLog);
      gameLog.newline();
      final moviesetting = movieViewBySiegeType(
        locations[loc].siege.siegetype,
        locations[loc].siege.escalationstate,
      );
      int kcount = 0;
      int pcount = 0;
      int icount = 0;
      int p = 0;
      final kname = FixedText(100);
      final pname = FixedText(100);
      final pcname = FixedText(100);
      for (p = pool.length - 1; p >= 0; p--) {
        if (pool[p].location != loc || !pool[p].alive) {
          continue;
        }
        if (pool[p].flag & CREATUREFLAG_ILLEGALALIEN != 0) {
          icount++;
        }
        if (pool[p].flag & CREATUREFLAG_MISSING != 0 && pool[p].align == -1) {
          kcount++;
          kname.setText(pool[p].properName.toString());
          if (pool[p].type == CREATURE_RADIOPERSONALITY) {
            offendedAmradio = 1;
          }
          if (pool[p].type == CREATURE_NEWSANCHOR) {
            offendedCablenews = 1;
          }
          // clear interrogation data if deleted
        }
      }
      // CRIMINALIZE POOL IF FOUND WITH KIDNAP VICTIM OR ALIEN
      if (kcount != 0) {
        criminalizePool(LAWFLAG_KIDNAPPING, -1, loc);
      }
      if (icount != 0) {
        criminalizePool(LAWFLAG_HIREILLEGAL, -1, loc);
      }
      if (locations[loc].siege.siegetype == SIEGE_FIREMEN &&
          locations[loc].compoundWalls & COMPOUND_PRINTINGPRESS != 0) {
        criminalizePool(LAWFLAG_SPEECH, -1, loc);
      }
      // LOOK FOR PRISONERS (MUST BE AFTER CRIMINALIZATION ABOVE)
      for (p = pool.length - 1; p >= 0; p--) {
        if (pool[p].location != loc || !pool[p].alive) {
          continue;
        }
        if (isCriminal(pool[p]) &&
            !(pool[p].flag & CREATUREFLAG_MISSING != 0 &&
                pool[p].align == -1)) {
          pcount++;
          pname.setText(pool[p].properName.toString());
          pcname.setText(pool[p].name.toString());
        }
      }
      if (kcount == 1) {
        move(3, 1);
        addText(kname);
        addText(" is rehabilitated and freed.", gameLog);
        gameLog.newline();
      }
      if (kcount > 1) {
        move(3, 1);
        addText("The kidnap victims are rehabilitated and freed.", gameLog);
        gameLog.newline();
      }
      if (pcount == 1) {
        move(5, 1);
        addText(pname, gameLog);
        if (pname.toString().compareTo(pcname.toString()) != 0) {
          addText(", aka ", gameLog);
          addText(pcname, gameLog);
          addText(",", gameLog);
        }
        move(6, 1);
        addText("is taken to the police station.", gameLog);
        gameLog.newline();
      }
      if (pcount > 1) {
        move(5, 1);
        addText(pcount, gameLog);
        addText(" Liberals are taken to the police station.", gameLog);
        gameLog.newline();
      }
      if (ledger.getFunds() > 0) {
        if (ledger.getFunds() <= 2000 ||
            locations[loc].siege.siegetype == SIEGE_FIREMEN) {
          move(8, 1);
          addText("Fortunately, your funds remain intact.", gameLog);
          gameLog.newline();
        } else {
          move(8, 1);
          int confiscated =
              rng.draw(rng.draw(ledger.getFunds() - 2000) + 1) + 1000;
          if (ledger.getFunds() - confiscated > 50000) {
            confiscated +=
                ledger.getFunds() - 30000 - rng.draw(20000) - confiscated;
          }
          addText(
            formatText("Law enforcement has confiscated \$%d in LCS funds.", [
              confiscated,
            ]),
            gameLog,
          );
          gameLog.newline();
          ledger.subtractFunds(confiscated, EXPENSE_CONFISCATED);
        }
      }
      if (locations[loc].siege.siegetype == SIEGE_FIREMEN) {
        if (locations[loc].compoundWalls & COMPOUND_PRINTINGPRESS != 0) {
          move(10, 1);
          addText("The printing press is dismantled and burned.", gameLog);
          gameLog.newline();
          locations[loc].compoundWalls &= ~COMPOUND_PRINTINGPRESS;
        }
      } else {
        if (locations[loc].compoundWalls != 0) {
          move(10, 1);
          addText("The compound is dismantled.", gameLog);
          gameLog.newline();
          locations[loc].compoundWalls = 0;
        }
      }
      if (locations[loc].frontBusiness != -1) {
        move(12, 1);
        addText(
          "Materials relating to the business front have been taken.",
          gameLog,
        );
        gameLog.newline();
        locations[loc].frontBusiness = -1;
      }
      await getKey();
      if (locations[loc].siege.siegetype == SIEGE_FIREMEN) {
        offendedFiremen = 0;
      }
      for (p = pool.length - 1; p >= 0; p--) {
        if (pool[p].location != loc) {
          continue;
        }
        // ALL KIDNAP VICTIMS FREED REGARDLESS OF CRIMES
        if (pool[p].flag & CREATUREFLAG_MISSING != 0 || !pool[p].alive) {
          // Clear actions for anybody who was tending to this person
          for (int i = 0; i < pool.length; i++) {
            if (pool[i].alive &&
                pool[i].activity.type == ACTIVITY_HOSTAGETENDING &&
                pool[i].activity.arg == pool[p].id) {
              pool[i].activity.type = ACTIVITY_NONE;
            }
          }
          removeSquadInfo(pool[p]);
          removeEntry(pool, p);
          continue;
        }
        // TAKE SQUAD EQUIPMENT
        if (pool[p].squadId != -1) {
          final sq = getSquad(pool[p].squadId);
          if (sq != -1) {
            squads[sq].loot.clear();
          }
        }
        pool[p].dropWeaponsAndClips(null);
        if (isCriminal(pool[p])) {
          removeSquadInfo(pool[p]);
          pool[p].location = polsta;
          pool[p].activity.type = ACTIVITY_NONE;
        }
      }
      locations[loc].siege.siege = 0;
      // No news story, so needs movie here
      await checkMovieInspiration(
        icount + kcount + pcount,
        GENRE_DRAMA,
        VIEW_LIBERALCRIMESQUAD,
        moviesetting,
        ALIGN_CONSERVATIVE,
        INSPIRATION_SIEGE,
        -1,
        1,
      );
    } else {
      // OTHERWISE IT IS SUICIDE
      int killnumber = 0;
      for (int p = pool.length - 1; p >= 0; p--) {
        if (pool[p].location != loc || !pool[p].alive) {
          continue;
        }
        if (pool[p].align == 1) {
          statDead++;
        }
        killnumber++;
        removeSquadInfo(pool[p]);
        await pool[p].die();
        if (pool[p].type == CREATURE_TERRAVITAE_LEADER) {
          newsStories.add(
            tvLeaderDiesStory(
              pool[p],
              TVDEATH_SIEGE_SURRENDER + locations[loc].siege.siegetype,
            )!,
          );
        }
        pool[p].location = -1;
      }
      if (locations[loc].siege.siegetype == SIEGE_CCS &&
          locations[loc].type == SITE_INDUSTRY_WAREHOUSE) {
        locations[loc].renting = RENTING_CCS;
      }
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(1, 1);
      addText("Everyone in the ", gameLog);
      addText(locations[loc].getName(0, false), gameLog);
      addText(" is slain.", gameLog);
      gameLog.newline();
      if (await endCheck(-2) == 0) {
        music.play(MUSIC_SIEGE);
      }
      await getKey();
      final ns = NewsStory();
      ns.type = NEWSSTORY_MASSACRE;
      ns.loc = loc;
      ns.crime.add(locations[loc].siege.siegetype);
      ns.crime.add(killnumber);
      newsStories.add(ns);
      // MUST SET cursite TO SATISFY endcheck() CODE
      final tmp = curSite;
      curSite = loc;
      await endCheck(-1);
      curSite = tmp;
      locations[loc].siege.siege = 0;
    }
    // CONFISCATE MATERIAL
    locations[loc].loot.clear();
    for (int v = vehicles.length - 1; v >= 0; v--) {
      if (vehicles[v].getLocation() == loc) {
        removeEntry(vehicles, v);
      }
    }
    gameLog.newline();
  }

  int foodDaysLeft(int loc) {
    final eaters = numberEating(loc);
    if (eaters == 0) {
      return -1;
    }
    return locations[loc].compoundStores ~/ eaters +
        (locations[loc].compoundStores.remainder(eaters) > eaters ~/ 2 ? 1 : 0);
  }

  int numberEating(int loc) {
    int eaters = 0;
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].location == loc &&
          pool[p].alive &&
          pool[p].align == 1 &&
          pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
        eaters++;
      }
    }
    return eaters;
  }

  // Siege -- Mass combat outside safehouse
  Future<int> sallyForthAux(int loc) async {
    int p = 0;
    reloadparty(false);
    final siege = Siege.copy(locations[loc].siege);
    curSite = loc;
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    int movieodds = 20;
    for (p = 0; p.toUnsigned(32) < pool.length; p++) {
      if (pool[p].align == 1 &&
          pool[p].location == curSite &&
          pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
        movieodds += 4;
      }
    }
    switch (siege.siegetype) {
      case SIEGE_REVOLUTIONARYARMY:
      case SIEGE_POLICE:
        // SWAT teams
        if (siege.escalationstate == 0) {
          for (int e = 0; e < ENCMAX - 9; e++) {
            await makeCreature(encounters[e], CREATURE_SWAT);
          }
        } else if (siege.escalationstate >= 1) {
          for (int e = 0; e < ENCMAX - 9; e++) {
            await makeCreature(encounters[e], CREATURE_SOLDIER);
          }
        }
        // M1 Tank
        if ((siege.escalationstate >= 2 ||
                siege.siegetype == SIEGE_REVOLUTIONARYARMY) &&
            locations[loc].compoundWalls & COMPOUND_TANKTRAPS == 0) {
          await makeCreature(encounters[ENCMAX - 9], CREATURE_TANK);
        }
      case SIEGE_CIA:
      case SIEGE_HICKS:
      case SIEGE_CORPORATE:
      case SIEGE_CCS:
      case SIEGE_FIREMEN:
      case SIEGE_MURDERERS:
      default:
        break;
    }
    mode = GAMEMODE_CHASEFOOT;
    music.play(MUSIC_DEFENSE);
    bool ranaway = false;
    while (true) {
      // Count heroes
      int partysize = 0;
      int partyalive = 0;
      for (p = 0; p < pool.length; p++) {
        if (pool[p].align == 1 &&
            pool[p].location == curSite &&
            pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
          partysize++;
          if (pool[p].alive) {
            partyalive++;
          }
        }
      }
      // Let's roll
      autoPromote(loc);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText(locations[loc].getName(0, false));
      // Player's party
      if (partyalive == 0) {
        partyStatus = -1;
      }
      printParty();
      if (partyalive > 0) {
        // Options
        if (partysize > 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(9, 40);
        addText("O - Change the squad's Liberal order");
        if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(10, 40);
        addText("# - Check the status of a squad Liberal");
        if (partyStatus != -1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(11, 40);
        addText("0 - Show the squad's Liberal status");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 1);
        addText("D - Escape");
        move(10, 1);
        addText("E - Equip");
        move(11, 1);
        addText("F - Fight!");
        move(12, 1);
        addText("H - Aim head!");
        move(12, 1);
        addText("B - Aim legs!");
        move(12, 1);
        addText("G - Surrender");
      } else {
        await endCheck(-2);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 1);
        addText("C - Reflect on your Conservative judgment.");
      }
      // Enemies
      printencounter();
      if (foughtThisRound != 0) {
        gameLog.newline();
      }
      foughtThisRound = 0;
      final c = await getKey();
      // Reflecting on your poor judgment
      if (partyalive == 0 && c == Key.c && await endCheck(-1) == 0) {
        await checkMovieInspiration(
          movieodds,
          await movieGenreByLocationType(locations[curSite].type),
          VIEW_LIBERALCRIMESQUAD,
          movieViewBySiegeType(siege.siegetype, siege.escalationstate),
          ALIGN_ARCHCONSERVATIVE,
          INSPIRATION_SIEGE,
          -1,
          1,
        );
        mode = GAMEMODE_BASE;
        return 0;
      }
      // Providing orders
      if (partyalive > 0) {
        // Reorder
        if (c == Key.o && partysize > 1) {
          await orderParty();
        }
        // View status
        if (c == Key.num0) {
          partyStatus = -1;
        }
        // Character info
        if (c >= Key.num1 && c <= Key.num6) {
          if (activeSquad!.squad[c - Key.num1] != null) {
            if (partyStatus == c - Key.num1) {
              await fullStatus(partyStatus);
            } else {
              partyStatus = (c - Key.num1).toSigned(16);
            }
          }
        }
        // Surrender
        if (c == Key.g) {
          await giveUp();
        }
        // Run away
        if (c == Key.d) {
          if (encounters[0].exists && encounters[0].type == CREATURE_COP) {
            siteStory!.crime.add(CRIME_FOOTCHASE);
            criminalizeParty(LAWFLAG_RESIST);
          }
          await evasiveRun();
          await enemyAttack();
          await creatureAdvance();
          ranaway = true;
        }
        if (c == Key.f || c == Key.h || c == Key.b) {
          await youAttack(c);
          await enemyAttack();
          await creatureAdvance();
        }
        if (c == Key.e) {
          await equip(locations[loc].loot, -1);
        }
        // Check for victory
        partysize = 0;
        partyalive = 0;
        for (p = 0; p < pool.length; p++) {
          if (pool[p].align == 1 &&
              pool[p].location == curSite &&
              pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
            partysize++;
            if (pool[p].alive) {
              partyalive++;
            }
          }
        }
        int baddiecount = 0;
        for (int e = 0; e < ENCMAX; e++) {
          if (encounters[e].enemy() &&
              encounters[e].alive &&
              encounters[e].exists) {
            baddiecount++;
          }
        }
        if (partyalive != 0 && baddiecount == 0) {
          for (int p = 0; p < pool.length; p++) {
            for (int w = 0; w < BODYPARTNUM; w++) {
              pool[p].wound[w] &= ~WOUND_BLEEDING;
            }
          }
          mode = GAMEMODE_BASE;
          if (ranaway) {
            music.play(MUSIC_CONQUER);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            clearMessageArea(true);
            move(16, 1);
            addText("You're free!", gameLog);
            gameLog.nextMessage();
            await getKey();
            await escapeSiege(0);
            if (siege.siegetype == SIEGE_CCS) {
              await checkMovieInspiration(
                movieodds,
                await movieGenreByLocationType(locations[curSite].type),
                VIEW_LIBERALCRIMESQUAD,
                movieViewBySiegeType(siege.siegetype, siege.escalationstate),
                ALIGN_CONSERVATIVE,
                INSPIRATION_SIEGE,
                -1,
                1,
              );
            } else {
              await checkMovieInspiration(
                movieodds,
                await movieGenreByLocationType(locations[curSite].type),
                VIEW_LIBERALCRIMESQUAD,
                movieViewBySiegeType(siege.siegetype, siege.escalationstate),
                ALIGN_MODERATE,
                INSPIRATION_SIEGE,
                -1,
                1,
              );
            }
            return 1;
          } else {
            music.play(MUSIC_CONQUER);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            clearMessageArea(true);
            move(16, 1);
            addText("The siege is broken!", gameLog);
            gameLog.nextMessage();
            await getKey();
            await conquerText();
            await escapeSiege(1);
            await checkMovieInspiration(
              movieodds + 10,
              await movieGenreByLocationType(locations[curSite].type),
              VIEW_LIBERALCRIMESQUAD,
              movieViewBySiegeType(siege.siegetype, siege.escalationstate),
              ALIGN_ELITELIBERAL,
              INSPIRATION_SIEGE,
              -1,
              1,
            );
            return 2;
          }
        }
      }
    }
  }

  Future<void> sallyForth() async {
    // GIVE INFO SCREEN
    music.play(MUSIC_DEFENSE);
    erase();
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(1, 26);
    addText("UNDER SIEGE: ESCAPE OR ENGAGE");
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(3, 16);
    addText("You are about to exit the compound to lift the Conservative");
    move(4, 11);
    addText("siege on your safehouse.  The enemy is ready for you, and");
    move(5, 11);
    addText("you will have to defeat them all or run away to survive this");
    move(6, 11);
    addText("encounter.");
    move(8, 11);
    addText("Your Squad has filled out to six members if any were ");
    move(9, 11);
    addText("available.  If you have a larger pool of Liberals, they");
    move(10, 11);
    addText("will provide cover fire from the compound until needed.");
    int loc = -1;
    if (selectedSiege != -1) {
      loc = selectedSiege;
    }
    if (activeSquad != null) {
      loc = activeSquad!.squad[0]!.location;
    }
    if (loc == -1) {
      return;
    }
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(23, 11);
    addText("Press any key to Confront the Conservative Aggressors");
    // Seperate logging text
    gameLog.log("Your Liberals sally forth to confront the siege.");
    await getKey();
    if (locations[loc].siege.siegetype == SIEGE_CCS &&
        locations[loc].type == SITE_INDUSTRY_WAREHOUSE) {
      locations[loc].renting = RENTING_CCS;
    }
    // CRIMINALIZE
    if (locations[loc].siege.siegetype == SIEGE_POLICE) {
      criminalizePool(LAWFLAG_RESIST, -1, loc);
    }
    // DELETE ALL SQUADS IN THIS AREA UNLESS THEY ARE THE activesquad
    for (int sq = squads.length - 1; sq >= 0; sq--) {
      if (squads[sq] != activeSquad && squads[sq].squad[0] != null) {
        if (squads[sq].squad[0]!.location == loc) {
          if (activeSquad != null) {
            for (int p = 0; p < 6; p++) {
              if (squads[sq].squad[p] == null) {
                continue;
              }
              squads[sq].squad[p]!.squadId = -1;
            }
            removeEntry(squads, sq);
          } else {
            activeSquad = squads[sq];
          }
        }
      }
    }
    // No squads at the location? Form a new one.
    if (activeSquad == null) {
      squads.add(Squad());
      squads.last.id = nextSquadId++;
      squads.last.name.setText(locations[selectedSiege].getName(1, false));
      squads.last.name.append(" Defense");
      int i = 0;
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].location == selectedSiege &&
            pool[p].alive &&
            pool[p].align == 1) {
          squads.last.squad[i] = pool[p];
          pool[p].squadId = squads.last.id;
          if (++i >= 6) {
            break;
          }
        }
      }
      activeSquad = squads.last;
    }
    // MAKE SURE PARTY IS ORGANIZED
    autoPromote(loc);
    // START FIGHTING
    final ns = NewsStory();
    ns.type = NEWSSTORY_SQUAD_ESCAPED;
    ns.positive = 1;
    ns.loc = loc;
    ns.siegetype = locations[loc].siege.siegetype;
    newsStories.add(ns);
    siteStory = ns;
    final result = await sallyForthAux(loc);
    if (result == 2) {
      ns.type = NEWSSTORY_SQUAD_BROKESIEGE;
    }
    // If you fail, make sure the safehouse isn't under siege anymore by
    // forcing you to "give up".
    if (result == 0) {
      gameLog.log("You have been defeated.");
      await resolveSafehouses();
    } else {
      // If superheroes are in line with the cops (either both arch-conservative or both elite liberal), offend the superheroes
      if (laws[LAW_SUPERHUMANS].abs() == 2) {
        if (laws[LAW_SUPERHUMANS] == laws[LAW_POLICEBEHAVIOR]) {
          if (locations[loc].siege.timeuntilsuperheroes < 0) {
            offendedSuperheroes++;
            locations[loc].siege.timeuntilsuperheroes = rng.draw(5);
            move(8, 1);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(
              "You know that the superheroes are going to be after you now, too!",
              gameLog,
            );
            await getKey();
          }
        }
      }
    }
  }

  Future<void> escapeEngage() async {
    music.play(MUSIC_DEFENSE);
    // GIVE INFO SCREEN
    erase();
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(1, 26);
    addText("UNDER ATTACK: ESCAPE OR ENGAGE");
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(3, 16);
    addText("You are about to engage Conservative forces in battle.");
    move(4, 11);
    addText("You will find yourself in the Liberal safehouse, and it will");
    move(5, 11);
    addText("be swarming with Conservative units.  The Liberal Crime");
    move(6, 11);
    addText("Squad will be located far from the entrance to the safehouse.");
    move(7, 11);
    addText("It is your task to bring your squad out to safety, or fight");
    move(8, 11);
    addText("off the Conservatives within the perimeter.  Either way you");
    move(9, 11);
    addText("choose, any equipment from the safehouse which isn't held by a");
    move(10, 11);
    addText("Liberal will be scattered about the compound.  Save what");
    move(11, 11);
    addText("you can.  You might notice your Squad has filled out to");
    move(12, 11);
    addText("six members if any were available.  If you have a larger pool");
    move(13, 11);
    addText("of Liberals, they will be traveling behind the Squad.");
    move(14, 11);
    addText("There is a new button, (R)eorganize, which reflects this.");
    move(15, 11);
    addText("Squad members in the back with firearms can provide cover");
    move(16, 11);
    addText("fire.  If you have at least six people total, then six must");
    move(17, 11);
    addText("be in the Squad.  If less than six, then they all must.");
    int loc = -1;
    if (selectedSiege != -1) {
      loc = selectedSiege;
    }
    if (activeSquad != null) {
      loc = activeSquad!.squad[0]!.location;
    }
    if (loc == -1) {
      return;
    }
    if (locations[loc].compoundWalls & COMPOUND_CAMERAS != 0) {
      move(18, 16);
      addText("Your security cameras let you see units on the (M)ap.");
    }
    if (locations[loc].compoundWalls & COMPOUND_TRAPS != 0) {
      move(19, 16);
      addText("Your traps will harass the enemy, but not the Squad.");
    }
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(23, 11);
    addText("Press any key to Confront the Conservative Aggressors");
    // Seperate logging text
    gameLog.log(
      "Your Liberals confront the Conservatives within the safehouse.",
    );
    await getKey();
    if (locations[loc].siege.siegetype == SIEGE_CCS &&
        locations[loc].type == SITE_INDUSTRY_WAREHOUSE) {
      locations[loc].renting = RENTING_CCS;
    }
    // CRIMINALIZE
    if (locations[loc].siege.siegetype == SIEGE_POLICE) {
      criminalizePool(LAWFLAG_RESIST, -1, loc);
    }
    // DELETE ALL SQUADS IN THIS AREA UNLESS THEY ARE THE activesquad
    for (int sq = squads.length - 1; sq >= 0; sq--) {
      if (squads[sq] != activeSquad && squads[sq].squad[0] != null) {
        if (squads[sq].squad[0]!.location == loc) {
          if (activeSquad != null) {
            for (int p = 0; p < 6; p++) {
              if (squads[sq].squad[p] == null) {
                continue;
              }
              squads[sq].squad[p]!.squadId = -1;
            }
            removeEntry(squads, sq);
          } else {
            activeSquad = squads[sq];
          }
        }
      }
    }
    // No squads at the location? Form a new one.
    if (activeSquad == null) {
      squads.add(Squad());
      squads.last.id = nextSquadId++;
      squads.last.name.setText(locations[selectedSiege].getName(1, false));
      squads.last.name.append(" Defense");
      int i = 0;
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].location == selectedSiege &&
            pool[p].alive &&
            pool[p].align == 1) {
          squads.last.squad[i] = pool[p];
          pool[p].squadId = squads.last.id;
          if (++i >= 6) {
            break;
          }
        }
      }
      activeSquad = squads.last;
    }
    // MAKE SURE PARTY IS ORGANIZED
    autoPromote(loc);
    // START FIGHTING
    final ns = NewsStory();
    if (locations[loc].siege.underattack != 0) {
      ns.type = NEWSSTORY_SQUAD_FLEDATTACK;
    } else {
      ns.type = NEWSSTORY_SQUAD_ESCAPED;
    }
    ns.positive = 1;
    ns.loc = loc;
    ns.siegetype = locations[loc].siege.siegetype;
    newsStories.add(ns);
    await enterSite(loc);
  }

  Future<void> escapeSiege(int won) async {
    addText("Escape Siege check value ");
    addText(won);
    await readKey();
    // TEXT IF DIDN'T WIN
    if (won == 0) {
      music.play(MUSIC_CONQUER);
      // GIVE INFO SCREEN
      erase();
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(1, 32);
      addText("You have escaped!", gameLog);
      gameLog.nextMessage();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(3, 16);
      addText("The Conservatives thought that the Liberal Crime Squad was");
      move(4, 11);
      addText("finished, but once again, Conservative Thinking has proven");
      move(5, 11);
      addText("itself to be based on Unsound Notions.");
      move(6, 16);
      addText("However, all is not well.  In your haste to escape you have");
      move(7, 11);
      addText("lost everything that you've left behind.  You'll have");
      move(8, 11);
      addText("to start from scratch in a new safe house.  Your");
      move(9, 11);
      addText("funds remain under your control, fortunately.  Your flight has");
      move(10, 11);
      addText("given you some time to regroup, but the Conservatives will");
      move(11, 11);
      addText("doubtless be preparing another assault.");
      int homes = -1;
      if (activeSquad != null) {
        if (activeSquad!.squad[0] != null) {
          homes = findHomelessShelterFor(activeSquad!.squad[0]!);
        }
      }
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(13, 11);
      addText("Press any key to split up and lay low for a few days");
      // Seperate logging text
      gameLog.log("Your Liberals split up and lay low for a few days.");
      await getKey();
      // dump retrieved loot in homeless shelter - is there anywhere better to put it?
      if (activeSquad != null && homes != -1) {
        locations[homes].getloot(activeSquad!.loot);
      }
      activeSquad = null;
      // GET RID OF DEAD, etc.
      if (locations[curSite].renting > 1) {
        locations[curSite].renting = RENTING_NOCONTROL;
      }
      for (int p = pool.length - 1; p >= 0; p--) {
        if (pool[p].location != curSite) {
          continue;
        }
        if (!pool[p].alive) {
          removeEntry(pool, p);
          continue;
        }
        // BASE EVERYONE LEFT AT HOMELESS SHELTER
        removeSquadInfo(pool[p]);
        pool[p].hiding = (rng.draw(3) + 2).toSigned(16);
        if (pool[p].align == 1) {
          pool[p].location = -1;
        } else {
          pool[p].location = homes;
        }
        pool[p].base = homes;
      }
      locations[curSite].loot.clear();
      for (int v = vehicles.length - 1; v >= 0; v--) {
        if (vehicles[v].getLocation() == curSite) {
          removeEntry(vehicles, v);
        }
      }
      locations[curSite].compoundWalls = 0;
      locations[curSite].compoundStores = 0;
      locations[curSite].frontBusiness = -1;
      initLocation(locations[curSite]);
    }
    // SET UP NEW SIEGE CHARACTERISTICS, INCLUDING TIMING
    locations[curSite].siege.siege = 0;
    if (won != 0 && locations[curSite].siege.siegetype == SIEGE_POLICE) {
      locations[curSite].siege.timeuntillocated = (rng.draw(4) + 4).toSigned(
        16,
      );
      locations[curSite].siege.escalationstate++;
      if (policeHeat < 4) {
        policeHeat++;
      }
    }
  }

  Future<void> conquerText() async {
    // GIVE INFO SCREEN
    music.play(MUSIC_CONQUER);
    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(1, 26);
    addText("* * * * *   VICTORY   * * * * *", gameLog);
    gameLog.newline();
    if (locations[curSite].siege.siegetype == SIEGE_POLICE) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(3, 16);
      addText(
        "The Conservative automatons have been driven back \u00c4\u00c4 for ",
        gameLog,
      );
      move(4, 11);
      addText(
        "the time being.  While they are regrouping, you might consider ",
        gameLog,
      );
      move(5, 11);
      addText("abandoning this safe house for a safer location.", gameLog);
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(3, 16);
      addText("The Conservative automatons have been driven back.  ", gameLog);
      move(4, 11);
      addText("Unfortunately, you will never truly be safe from ", gameLog);
      move(5, 11);
      addText("this filth until the Liberal Agenda is realized.", gameLog);
    }
    gameLog.nextMessage();
    move(7, 19);
    addText("Press C to Continue Liberally.");
    await waitForContinue();
  }

  Future<void> conquertextccs() async {
    int baseconquer = 0;
    music.play(MUSIC_CONQUER);
    // GIVE INFO SCREEN
    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(1, 26);
    addText("* * * * *   VICTORY   * * * * *", gameLog);
    gameLog.newline();
    if (ccsKills < 3) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(3, 16);
      if (ccsSiegeKills > 10) {
        addText(
          "Gunfire still ringing in their ears, the squad revels in ",
          gameLog,
        );
        move(4, 11);
        addText("their victory.  ", gameLog);
      } else {
        addText(
          "The CCS Lieutenant lying dead at their feet, the squad ",
          gameLog,
        );
        move(4, 11);
        addText("slips away.  ");
      }
      addText("The CCS Founder wasn't here, but for now, their ", gameLog);
      move(5, 11);
      addText(
        "power has been severely weakened.  Once the safehouse cools off, ",
        gameLog,
      );
      move(6, 11);
      addText(
        "this will make a fine base for future Liberal operations.",
        gameLog,
      );
      baseconquer = 1;
    } else {
      move(3, 16);
      if (ccsSiegeKills > 10) {
        addText(
          "Gunfire still ringing in their ears, the squad revels in ",
          gameLog,
        );
        move(4, 11);
        addText("their final victory.  ", gameLog);
        move(6, 16);
        addText(
          "As your Liberals pick through the remains of the safehouse, ",
          gameLog,
        );
        move(7, 11);
        addText(
          "it is increasingly clear that this was the CCS's last safehouse.",
          gameLog,
        );
      } else {
        addText(
          "The CCS Founder lying dead at their feet, the squad ",
          gameLog,
        );
        move(4, 11);
        addText("slips away.  ", gameLog);
        move(6, 16);
        addText(
          "With its Founder killed in the heart of their own base, ",
          gameLog,
        );
        move(7, 11);
        addText(
          "the last of the enemy's morale and confidence is shattered.",
          gameLog,
        );
      }
      gameLog.newline();
      move(9, 16);
      addText(
        "The CCS has been completely destroyed.  Now wasn't there a ",
        gameLog,
      );
      move(10, 16);
      addText("revolution to attend to?", gameLog);
      gameLog.newline();
      move(12, 5);
      final reward = rules[CampaignRule.juiceCcsVictory];
      addText(
        "+${rules.juiceChange(reward)} JUICE TO EVERYONE FOR ERADICATING THE CONSERVATIVE CRIME SQUAD",
        gameLog,
      );
      for (final member in pool) {
        addJuice(member, reward, 1000);
      }
      baseconquer = 2;
    }
    gameLog.nextMessage();
    move(15, 19);
    addText("Press C to Continue Liberally.");
    await waitForContinue();
    if (baseconquer == 1) {
      await checkMovieInspiration(
        50,
        GENRE_ACTION,
        VIEW_LIBERALCRIMESQUADPOS,
        VIEW_CONSERVATIVECRIMESQUAD,
        ALIGN_ELITELIBERAL,
        INSPIRATION_SIEGE,
        -1,
        1,
      );
    } else if (baseconquer == 2) {
      await checkMovieInspiration(
        100,
        GENRE_SPY,
        VIEW_LIBERALCRIMESQUADPOS,
        VIEW_ELECTIONS,
        ALIGN_ELITELIBERAL,
        INSPIRATION_SIEGE,
        -1,
        1,
      );
    }
  }

  Future<void> conquertextsupervillain(int index) async {
    int villainsremaining = -1;
    int baseconquer = 0;
    music.play(MUSIC_CONQUER);
    // GIVE INFO SCREEN
    erase();
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(1, 26);
    addText("* * * * *   VICTORY   * * * * *", gameLog);
    gameLog.newline();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(3, 16);
    addText("The dreaded ", gameLog);
    addText(uniqueCreatures.supervillain(index).name);
    addText(" lying dead at their feet, the squad ");
    move(4, 11);
    addText("slips away. ");
    villainsremaining = await uniqueCreatures.foilEvilPlan(index);
    if (villainsremaining < 0) {
      addText("No new secrets toward defeating the NEC");
      move(5, 11);
      addText("were found, but for now, their evil plans would no");
      move(6, 11);
      addText("longer threaten American lives or freedom.");
    } else if (villainsremaining > 0) {
      addText("In searching through the wreckage of the ");
      move(5, 11);
      addText("defeated villain's lair, the squad finds an invaluable");
      move(6, 11);
      addText(
        "piece of the evidence pointing to the source of the NEC's evil.",
      );
      move(7, 11);
      if (villainsremaining == 1) {
        addText("Only one more such piece of evidence would be needed");
      } else {
        addText("Only two more such pieces of evidence would be needed");
      }
      move(8, 11);
      addText("before a strike could defeat the NEC forever.");
      baseconquer = 1;
    } else {
      addText("In putting the pieces together, the squad realizes");
      move(5, 11);
      addText("that the NEC itself exists as an extension of new species");
      move(6, 11);
      addText("created in a lab to alter human beings to supplant");
      move(7, 11);
      addText("Earth's natural biodiversity.");
      move(8, 11);
      addText(
        "A single strike at this lab would allow humans to return to their",
      );
      move(9, 11);
      addText(
        "natural - and liberal - state, forever ending the threats not only",
      );
      move(10, 11);
      addText("of the NEC but of Conservatism and Stalinism as well!");
      move(12, 11);
      addText("It will be dangerous - but we have a world to save!");
      baseconquer = 2;
    }
    move(15, 19);
    addText("Press C to Continue Liberally.");
    await waitForContinue();
    if (baseconquer == 0) {
      await checkMovieInspiration(
        25,
        GENRE_SUPERHERO,
        VIEW_LIBERALCRIMESQUADPOS,
        VIEW_SUPERHUMANS,
        ALIGN_ELITELIBERAL,
        INSPIRATION_SUPERVILLAINDEFEAT,
        -1,
        1,
      );
    } else if (baseconquer == 1) {
      await checkMovieInspiration(
        50,
        GENRE_SUPERHERO,
        VIEW_TERRAVITAE,
        VIEW_SUPERHUMANS,
        ALIGN_ELITELIBERAL,
        INSPIRATION_SUPERVILLAINDEFEAT,
        -1,
        1,
      );
    } else if (baseconquer == 2) {
      await checkMovieInspiration(
        100,
        GENRE_SUPERHERO,
        VIEW_TERRAVITAE,
        VIEW_BIODIVERSITY,
        ALIGN_ELITELIBERAL,
        INSPIRATION_SUPERVILLAINDEFEAT,
        -1,
        1,
      );
    }
  }

  Future<void> stateCharges(int loc) async {
    music.play(MUSIC_SIEGE);
    final breakercount = <int>[0, ...List<int>.filled(35, 0)];
    int typenum = 0;
    int kidnapped = 0;
    final kname = FixedText(100);
    for (int p = 0; p < pool.length; p++) {
      if (!pool[p].alive || pool[p].location != loc) {
        continue;
      }
      if (pool[p].flag & CREATUREFLAG_KIDNAPPED != 0) {
        kname.setText(pool[p].properName.toString());
        kidnapped++;
      }
      for (int i = 0; i < LAWFLAGNUM; i++) {
        if (pool[p].crimesSuspected[i] != 0) {
          breakercount[i]++;
        }
      }
    }
    for (int i = 0; i < LAWFLAGNUM; i++) {
      if (breakercount[i] != 0) {
        typenum++;
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(1, 1);
    if (locations[loc].siege.underattack != 0) {
      addText("You hear shouts:", gameLog);
    } else {
      addText("You hear a blaring voice on a loudspeaker:", gameLog);
    }
    gameLog.newline();
    move(3, 1);
    if (locations[loc].siege.escalationstate >= 2 && publicMood(-1) < 20) {
      addText(
        "In the name of God, your campaign of terror ends here!",
        gameLog,
      );
    } else {
      addText("Surrender yourselves!", gameLog);
    }
    gameLog.newline();
    move(4, 1);
    // KIDNAP VICTIM
    if (kidnapped != 0) {
      addText("Release ", gameLog);
      addText(kname, gameLog);
      if (kidnapped > 1) {
        addText(" and the others", gameLog);
      }
      addText(" unharmed!", gameLog);
    } else if (breakercount[LAWFLAG_TREASON] != 0) {
      addText("You are wanted for treason", gameLog);
    } else if (breakercount[LAWFLAG_TERRORISM] != 0) {
      addText("You are wanted for terrorism", gameLog);
    } else if (breakercount[LAWFLAG_MURDER] != 0) {
      addText("You are wanted for first degree murder", gameLog);
    } else if (breakercount[LAWFLAG_KIDNAPPING] != 0) {
      addText("You are wanted for kidnapping", gameLog);
    } else if (breakercount[LAWFLAG_BANKROBBERY] != 0) {
      addText("You are wanted for bank robbery", gameLog);
    } else if (breakercount[LAWFLAG_ARSON] != 0) {
      addText("You are wanted for arson", gameLog);
    } else if (breakercount[LAWFLAG_BURNFLAG] != 0) {
      if (laws[LAW_FLAGBURNING] == -2) {
        addText("You are wanted for Flag Murder", gameLog);
      } else if (laws[LAW_FLAGBURNING] == -1) {
        addText("You are wanted for felony flag burning", gameLog);
      } else {
        addText("You are wanted for flag burning", gameLog);
      }
    } else if (breakercount[LAWFLAG_SPEECH] != 0) {
      addText("You are wanted for sedition", gameLog);
    } else if (breakercount[LAWFLAG_BROWNIES] != 0) {
      addText(
        "You are wanted for sale and distribution of a controlled substance",
        gameLog,
      );
    } else if (breakercount[LAWFLAG_ESCAPED] != 0) {
      addText("You are wanted for escaping prison", gameLog);
    } else if (breakercount[LAWFLAG_HELPESCAPE] != 0) {
      addText("You are wanted for aiding a prison escape", gameLog);
    } else if (breakercount[LAWFLAG_JURY] != 0) {
      addText("You are wanted for jury tampering", gameLog);
    } else if (breakercount[LAWFLAG_RACKETEERING] != 0) {
      addText("You are wanted for racketeering", gameLog);
    } else if (breakercount[LAWFLAG_EXTORTION] != 0) {
      addText("You are wanted for extortion", gameLog);
    } else if (breakercount[LAWFLAG_ARMEDASSAULT] != 0) {
      addText("You are wanted for assault with a deadly weapon", gameLog);
    } else if (breakercount[LAWFLAG_ASSAULT] != 0) {
      addText("You are wanted for misdemeanor assault", gameLog);
    } else if (breakercount[LAWFLAG_CARTHEFT] != 0) {
      addText("You are wanted for grand theft auto", gameLog);
    } else if (breakercount[LAWFLAG_CCFRAUD] != 0) {
      addText("You are wanted for credit card fraud", gameLog);
    } else if (breakercount[LAWFLAG_THEFT] != 0) {
      addText("You are wanted for petty larceny", gameLog);
    } else if (breakercount[LAWFLAG_PROSTITUTION] != 0) {
      addText("You are wanted for prostitution", gameLog);
    } else if (breakercount[LAWFLAG_HIREILLEGAL] != 0) {
      addText(
        laws[LAW_IMMIGRATION] < 1
            ? "You are wanted for hiring an illegal alien"
            : "You are wanted for hiring an undocumented worker",
        gameLog,
      );
    } else if (breakercount[LAWFLAG_COMMERCE] != 0) {
      addText(
        "You are wanted for interference with interstate commerce",
        gameLog,
      );
    } else if (breakercount[LAWFLAG_INFORMATION] != 0) {
      addText(
        "You are wanted for unlawful access of an information system",
        gameLog,
      );
    } else if (breakercount[LAWFLAG_BURIAL] != 0) {
      addText("You are wanted for unlawful burial", gameLog);
    } else if (breakercount[LAWFLAG_BREAKING] != 0) {
      addText("You are wanted for breaking and entering", gameLog);
    } else if (breakercount[LAWFLAG_VANDALISM] != 0) {
      addText("You are wanted for vandalism", gameLog);
    } else if (breakercount[LAWFLAG_RESIST] != 0) {
      addText("You are wanted for resisting arrest", gameLog);
    } else if (breakercount[LAWFLAG_DISTURBANCE] != 0) {
      addText("You are wanted for disturbing the peace", gameLog);
    } else if (breakercount[LAWFLAG_PUBLICNUDITY] != 0) {
      addText("You are wanted for indecent exposure", gameLog);
    } else if (breakercount[LAWFLAG_ATHLETICS] != 0) {
      addText(
        "You are wanted for sexually suggestive athletic behavior",
        gameLog,
      );
    } else if (breakercount[LAWFLAG_LOITERING] != 0) {
      addText("You are wanted for loitering", gameLog);
    } else {
      addText("You are wanted for harboring a fugitive from justice", gameLog);
    }
    if (kidnapped == 0) {
      if (typenum > 1) {
        addText(" and other crimes", gameLog);
      }
      addText(".", gameLog);
    }
    gameLog.nextMessage();
    await getKey();
  }

  void stateBrokenLaws(Creature cr) {
    final kidnapped = cr.flag & CREATUREFLAG_KIDNAPPED != 0;
    bool criminal = false;
    final breakercount = List<bool>.filled(36, false);
    for (int i = 0; i < LAWFLAGNUM; i++) {
      if (cr.crimesSuspected[i] != 0) {
        breakercount[i] = true;
        criminal = true;
      } else {
        breakercount[i] = false;
      }
    }
    if (!criminal && !kidnapped) {
      return;
    }
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    addText("WANTED FOR ");
    // KIDNAP VICTIM
    if (kidnapped) {
      addText("REHABILITATION");
    } else if (breakercount[LAWFLAG_SEXUALTREASON]) {
      addText("SEXUAL TREASON");
    } else if (breakercount[LAWFLAG_TREASON]) {
      addText("TREASON");
    } else if (breakercount[LAWFLAG_SUPERHUMAN]) {
      addText("SUPERHUMAN TREASON");
    } else if (breakercount[LAWFLAG_TERRORISM]) {
      addText("TERRORISM");
    } else if (breakercount[LAWFLAG_MURDER]) {
      addText("MURDER");
    } else if (breakercount[LAWFLAG_KIDNAPPING]) {
      addText("KIDNAPPING");
    } else if (breakercount[LAWFLAG_BANKROBBERY]) {
      addText("BANK ROBBERY");
    } else if (breakercount[LAWFLAG_BANKROBBERY]) {
      addText("ARSON");
    } else if (breakercount[LAWFLAG_MAGIC]) {
      addText("WITCHCRAFT");
    } else if (breakercount[LAWFLAG_BURNFLAG]) {
      addText(laws[LAW_FLAGBURNING] == -2 ? "FLAG MURDER" : "FLAG BURNING");
    } else if (breakercount[LAWFLAG_SPEECH]) {
      addText("HARMFUL SPEECH");
    } else if (breakercount[LAWFLAG_BROWNIES]) {
      addText("DRUG DEALING");
    } else if (breakercount[LAWFLAG_ESCAPED]) {
      addText("ESCAPING PRISON");
    } else if (breakercount[LAWFLAG_HELPESCAPE]) {
      addText("RELEASING PRISONERS");
    } else if (breakercount[LAWFLAG_JURY]) {
      addText("JURY TAMPERING");
    } else if (breakercount[LAWFLAG_RACKETEERING]) {
      addText("RACKETEERING");
    } else if (breakercount[LAWFLAG_EXTORTION]) {
      addText("EXTORTION");
    } else if (breakercount[LAWFLAG_ARMEDASSAULT]) {
      addText("ARMED ASSAULT");
    } else if (breakercount[LAWFLAG_ASSAULT]) {
      addText("ASSAULT");
    } else if (breakercount[LAWFLAG_CARTHEFT]) {
      addText("GRAND THEFT AUTO");
    } else if (breakercount[LAWFLAG_CCFRAUD]) {
      addText("CREDIT CARD FRAUD");
    } else if (breakercount[LAWFLAG_THEFT]) {
      addText("THEFT");
    } else if (breakercount[LAWFLAG_PROSTITUTION]) {
      addText("PROSTITUTION");
    } else if (breakercount[LAWFLAG_ADULTERY]) {
      addText("ADULTERY");
    } else if (breakercount[LAWFLAG_HOMOSEXUALITY]) {
      addText("HOMOSEXUALITY");
    } else if (breakercount[LAWFLAG_HIREILLEGAL]) {
      addText(
        laws[LAW_IMMIGRATION] < 1
            ? "HIRING ILLEGAL ALIENS"
            : "HIRING UNDOCUMENTED WORKERS",
      );
    } else if (breakercount[LAWFLAG_COMMERCE]) {
      addText("ELECTRONIC SABOTAGE");
    } else if (breakercount[LAWFLAG_INFORMATION]) {
      addText("HACKING");
    } else if (breakercount[LAWFLAG_BURIAL]) {
      addText("UNLAWFUL BURIAL");
    } else if (breakercount[LAWFLAG_BREAKING]) {
      addText("BREAKING AND ENTERING");
    } else if (breakercount[LAWFLAG_VANDALISM]) {
      addText("VANDALISM");
    } else if (breakercount[LAWFLAG_RESIST]) {
      addText("RESISTING ARREST");
    } else if (breakercount[LAWFLAG_DISTURBANCE]) {
      addText("DISTURBING THE PEACE");
    } else if (breakercount[LAWFLAG_PUBLICNUDITY]) {
      addText("PUBLIC NUDITY");
    } else if (breakercount[LAWFLAG_ATHLETICS]) {
      addText("ATHLETIC IDECENCY");
    } else if (breakercount[LAWFLAG_LOITERING]) {
      addText("LOITERING");
    }
  }

  Future<void> tvSiegeCheck(int canseethings) async {
    int policeattack = 0;
    int logthewilderness = 0;
    int corporatecorruption = 0;
    int ciashutdowns = 0;
    int mafiashutdowns = 0;
    int target = 0;
    int i = 0;
    if (terraVitaeHealth == 0) {
      return;
    }
    // FIRST THE COPS
    if (rng.draw(360) == 0 && laws[LAW_BIODIVERSITY] == -2) {
      policeattack = 1;
    } else if (rng.draw(360) == 0 && laws[LAW_RELIGION] == -2) {
      policeattack = 2;
    } else if (rng.draw(360) == 0 &&
        laws[LAW_AMERINDIANS] == -2 &&
        laws[LAW_DEATHPENALTY] == -2) {
      policeattack = 2;
    } else if (rng.draw(360) == 0 && laws[LAW_FREESPEECH] == -2) {
      policeattack = 1;
    }
    if (policeattack != 0) {
      if (policeattack == 1 && rng.draw(4) == 0) {
        target = SITE_BUSINESS_TERRAVITAE;
      } else if (policeattack == 1) {
        target = SITE_RESIDENTIAL_TERRAVITAE;
      } else if (rng.draw(4) == 0) {
        target = SITE_RESIDENTIAL_TERRAVITAE;
      } else {
        target = SITE_BUSINESS_TERRAVITAE;
      }
      target = findGlobalSite(target);
      if (locations[target].siege.siege == 0 &&
          locations[target].siege.timeuntillocated < 0) {
        locations[target].siege.timeuntillocated = (2 + rng.draw(6)).toSigned(
          16,
        );
      }
    }
    // CORPORATIONS
    // Corporations will first check to see if they hit the wilderness. If they don't, then they may hit Terra Vitae if TV has offended them.
    logthewilderness = math.max(0, 1 - laws[LAW_BIODIVERSITY]);
    corporatecorruption = math.max(0, 1 - laws[LAW_CORPORATE]);
    logthewilderness =
        logthewilderness +
        corporatecorruption +
        logthewilderness * corporatecorruption;
    if (rng.draw(300) < logthewilderness) {
      if (rng.draw(10 + corpsVersusTv) < corpsVersusTv) {
        if (rng.draw(20 + corpsVersusTv) < corpsVersusTv) {
          target = findGlobalSite(SITE_RESIDENTIAL_TERRAVITAE);
        } else {
          target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
        }
      } else {
        target = findGlobalSite(SITE_OUTDOOR_WILDERNESS);
      }
      if (locations[target].siege.siege == 0 &&
          locations[target].siege.timeuntilcorps < 0) {
        locations[target].siege.timeuntilcorps = (rng.draw(3) + 1).toSigned(16);
        int ceosleepercount = 0;
        for (int pl = 0; pl < pool.length; pl++) {
          if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
              pool[pl].type == CREATURE_CORPORATE_CEO) {
            ceosleepercount = 1;
          }
        }
        if (ceosleepercount != 0 ||
            rng.draw(5) == 0 &&
                locations[target].type != SITE_OUTDOOR_WILDERNESS) {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText("You have received ", gameLog);
          if (ceosleepercount != 0) {
            addText("your sleeper CEO's warning", gameLog);
          } else {
            addText("an anonymous tip", gameLog);
          }
          addText(" that the Corporations ", gameLog);
          move(9, 1);
          if (locations[target].type != SITE_OUTDOOR_WILDERNESS) {
            addText("are hiring mercenaries to attack ", gameLog);
            if (ceosleepercount != 0) {
              addText(locations[target].getName(0, false), gameLog);
            } else {
              addText("Terra Vitae", gameLog);
            }
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        }
        if (locations[target].type != SITE_OUTDOOR_WILDERNESS) {
          corpsVersusTv--;
        }
      }
    }
    // CIA AND MAFIA
    // CIA less likely to attack if shut down
    for (i = 0; i.toUnsigned(32) < locations.length; i++) {
      if (locations[i].type == SITE_GOVERNMENT_INTELLIGENCEHQ &&
          locations[i].closed != 0) {
        ciashutdowns++;
      }
    }
    // CIA sees Terra Vitae as an enemy to the future ideology of the U.S.
    if (rng.draw(300) < 3 - (laws[LAW_PRIVACY] + ciashutdowns * 2)) {
      if (rng.draw(6) < 3 + laws[LAW_PRIVACY]) {
        target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
      } else {
        target = findGlobalSite(SITE_RESIDENTIAL_TERRAVITAE);
      }
      locations[target].siege.timeuntilcia = (rng.draw(3) + 1).toSigned(16);
      int agentsleepercount = 0;
      for (int pl = 0; pl < pool.length; pl++) {
        if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
            pool[pl].type == CREATURE_AGENT) {
          {
            agentsleepercount = 1;
            break;
          }
        }
      }
      if (agentsleepercount != 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(
          "A sleeper agent has reported that the CIA is planning ",
          gameLog,
        );
        move(9, 1);
        addText("to launch an attack on ", gameLog);
        addText(locations[target].getName(0, false), gameLog);
        addText(".", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 10));
      }
    } else {
      for (i = 0; i.toUnsigned(32) < locations.length; i++) {
        if (locations[i].type == SITE_RESIDENTIAL_MAFIA &&
            locations[i].closed != 0) {
          mafiashutdowns++;
        }
      }
      if (rng.draw(300) < 3 - (laws[LAW_ELECTIONS] + 2 * mafiashutdowns)) {
        // The Mafia will handle this themselves if they think they're strong
        if (rng.draw(6) < 3 - laws[LAW_ELECTIONS]) {
          if (rng.draw(6) < 5 - laws[LAW_PRIVACY]) {
            target = findGlobalSite(SITE_RESIDENTIAL_TERRAVITAE);
          } else {
            target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
          }
          locations[target].siege.timeuntilmafia = (rng.draw(3) + 1).toSigned(
            16,
          );
          int mafiasleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                (pool[pl].type == CREATURE_MAFIA_HITMAN ||
                    pool[pl].type == CREATURE_MAFIA_LADY ||
                    pool[pl].type == CREATURE_MAFIA_DON ||
                    pool[pl].type == CREATURE_MAFIA_YOYIMBO)) {
              mafiasleepercount = 1;
            }
          }
          if (mafiasleepercount != 0 || rng.draw(5) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("You have received ", gameLog);
            if (mafiasleepercount != 0) {
              addText("your Mobster's warning", gameLog);
            } else {
              addText("an anonymous tip", gameLog);
            }
            addText(" that the Mafia ", gameLog);
            move(9, 1);
            addText("is planning to attack ", gameLog);
            addText(locations[target].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        } else {
          target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
          locations[target].siege.timeuntilgangs = (rng.draw(3) + 1).toSigned(
            16,
          );
          int gangsleepercount = 0;
          for (int pl = 0; pl < pool.length; pl++) {
            if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
                (pool[pl].type == CREATURE_PROSTITUTE ||
                    pool[pl].type == CREATURE_GANGMEMBER ||
                    pool[pl].type == CREATURE_MAFIA_DON)) {
              gangsleepercount = 1;
            }
          }
          if (gangsleepercount != 0 || rng.draw(5) == 0) {
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText("You have received ", gameLog);
            if (gangsleepercount != 0) {
              addText("your Gangster's warning", gameLog);
            } else {
              addText("an anonymous tip", gameLog);
            }
            addText(" that the Mafia ", gameLog);
            move(9, 1);
            addText("is sending drug gangs to attack ", gameLog);
            addText(locations[target].getName(0, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 10));
          }
        }
      }
    }
    // CONSERVATIVE CRIME SQUAD
    if (rng.draw(150) < endGameState &&
        endGameState != ENDGAME_CCS_DEFEATED &&
        endGameState >= ENDGAME_CCS_APPEARANCE) {
      // CCS is equally likely to attack the TV House, Office, or Wilderness, just for Conservative giggles.
      if (rng.draw(3) == 0) {
        target = findGlobalSite(SITE_RESIDENTIAL_TERRAVITAE);
      } else if (rng.draw(2) != 0) {
        target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
      } else {
        target = findGlobalSite(SITE_OUTDOOR_WILDERNESS);
      }
      locations[target].siege.timeuntilccs = (rng.draw(3) + 1).toSigned(16);
      // CCS sleepers may give a warning before raids
      int ccssleepercount = 0;
      for (int pl = 0; pl < pool.length; pl++) {
        if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
            (pool[pl].type == CREATURE_CCS_VIGILANTE ||
                pool[pl].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                pool[pl].type == CREATURE_CCS_MOLOTOV ||
                pool[pl].type == CREATURE_CCS_SNIPER)) {
          ccssleepercount = 1;
          break;
        }
      }
      if (ccssleepercount > 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText("You have received a sleeper warning that the CCS ", gameLog);
        move(9, 1);
        addText(" is gearing up to attack ", gameLog);
        addText(locations[target].name, gameLog);
        addText(".", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 10));
      }
    }
    // THE CHURCH
    if (rng.draw(200) == 0 && rng.draw(20) < attitude[VIEW_RELIGION]) {
      if (rng.draw(15) < 3 - laws[LAW_PRIVACY]) {
        target = findGlobalSite(SITE_RESIDENTIAL_TERRAVITAE);
      } else {
        target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
      }
      int lcspresent = 0;
      for (int pl = 0; pl.toUnsigned(32) < pool.length; pl++) {
        if (pool[pl].location == target) {
          lcspresent = 1;
          break;
        }
      }
      if (lcspresent != 0) {
        music.play(MUSIC_SIEGE);
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(
          "Masses dissatisfied with Terra Vitae's lack of respect for",
          gameLog,
        );
        move(9, 1);
        addText("Christian faith are storming the ", gameLog);
        addText(locations[target].getName(0, false), gameLog);
        addText("!", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 10));
      }
      locations[target].siege.siege = 1;
      locations[target].siege.siegetype = SIEGE_CHURCH;
      locations[target].siege.underattack = 1;
      locations[target].siege.lightsOff = 0;
      locations[target].siege.camerasOff = 0;
    }
    // Firemen
    if (rng.draw(60) == 0 && laws[LAW_FREESPEECH] == -2) {
      target = findGlobalSite(SITE_BUSINESS_TERRAVITAE);
      locations[target].siege.timeuntilfiremen = (rng.draw(3) + 1).toSigned(16);
      int firemensleepercount = 0;
      for (int pl = 0; pl < pool.length; pl++) {
        if (pool[pl].flag & CREATUREFLAG_SLEEPER != 0 &&
            pool[pl].type == CREATURE_FIREFIGHTER &&
            locations[pool[pl].location].city == locations[target].city) {
          firemensleepercount++;
        }
      }
      if (rng.draw(firemensleepercount + 1) > 0 || rng.draw(10) == 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        if (firemensleepercount != 0) {
          addText("A sleeper Fireman has informed you that ", gameLog);
        } else {
          addText("Word in the underground is that ", gameLog);
        }
        move(9, 1);
        addText("the Firemen are planning to burn ", gameLog);
        addText(locations[target].name, gameLog);
        addText(".", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 10));
      }
    }
  }

  bool locationCheckForWitchcraft(int loc) {
    int i = 0;
    int witches = 0;
    if (attitude[VIEW_RELIGION] >= 20) {
      // The religious masses are not fervent enough to persecute heretics.
      return false;
    } else {
      i = 0;
      witches = 0;
      for (; i.toUnsigned(32) < pool.length; i++) {
        if (pool[i].location == loc) {
          if (pool[i].flag & CREATUREFLAG_SLEEPER == 0) {
            witches += pool[i].getSkill(SKILL_MAGIC);
          }
        }
      }
      if (locations[loc].type == SITE_BUSINESS_TERRAVITAE) {
        witches += 10;
      }
      if (locations[loc].heat > locations[loc].heatProtection) {
        if (rng.draw(500) < witches) {
          offendedChurch++;
          churchattacktarget = loc;
          return true;
        }
      }
    }
    // If we've gotten here, we didn't get found.
    return false;
  }

  bool locationCheckForSupercriminals(int loc) {
    int i = 0;
    int supercrooks = 0;
    if (laws[LAW_SUPERHUMANS].abs() < 2) {
      return false;
    } else {
      i = 0;
      supercrooks = 0;
      for (; i.toUnsigned(32) < pool.length; i++) {
        if (pool[i].location == loc) {
          if (pool[i].flag & CREATUREFLAG_SLEEPER == 0) {
            if (pool[i].heat != 0) {
              // You're criminal, but are you super?
              if (pool[i].type == CREATURE_SUPERHERO) {
                supercrooks++;
              } else if (pool[i].type == CREATURE_SUPERCRIMINAL) {
                supercrooks++;
              } else if (pool[i].type == CREATURE_SUPERMINION) {
                supercrooks++;
              } else if (pool[i].type == CREATURE_SUPERVILLAIN) {
                supercrooks++;
              } else if (pool[i].type == CREATURE_POWERSOLDIER) {
                supercrooks++;
              } else if (pool[i].type == CREATURE_MUTANT) {
                supercrooks++;
              } else if (pool[i].getSkill(SKILL_POWERS) != 0) {
                supercrooks++;
              }
            }
          }
        }
      }
      if (locations[loc].heat > locations[loc].heatProtection) {
        if (rng.draw(200) < supercrooks) {
          offendedSuperheroes++;
          return true;
        }
      }
    }
    // If we've gotten here, we didn't get found.
    return false;
  }

  Future<bool> resolveWildernessAttack(int attackType, int escalation) async {
    // OH NOES - SOMEONE IS ATTACKING THE WILDERNESS!!
    switch (attackType) {
      case SIEGE_CORPORATE:
      case SIEGE_CCS:
      case SIEGE_SUPERVILLAIN:
        break;
      default:
        return false;
    }
    // How desperate is the situation (for both Terra Vitae and the wilderness?)
    if (terraVitaeHealth >=
        wildernessHealth * 20 ~/ WILDERNESS_HEALTH_MAXIMUM) {
      if (await resolveSiegeTerraVitae(
        SITE_OUTDOOR_WILDERNESS,
        attackType,
        escalation,
      )) {
        return true;
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(7, 1);
    if (attackType == SIEGE_CORPORATE) {
      addText("Evil Corporations have ravaged the land!", gameLog);
    } else if (attackType == SIEGE_CCS) {
      addText(
        "The Conservative Crime Squad has cravenly struck at defenseless wildlife!",
        gameLog,
      );
      await ccsStrikesPlotStory(
        SITE_OUTDOOR_WILDERNESS,
        locations[findGlobalSite(SITE_OUTDOOR_WILDERNESS)].city,
        1,
        0,
      );
    } else if (attackType == SIEGE_SUPERVILLAIN) {
      addText(
        "A nefarious supervillain is destroying nature's beauty for some terrible plan - or, perhaps, just for the fun of it!",
        gameLog,
      );
    } else {
      addText(
        "A swarm of software bugs is eating all of the vegetation!",
        gameLog,
      );
    }
    wildernessHealth -= 1 + rng.draw(4);
    move(10, 1);
    if (wildernessHealth <= 0) {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText(
        "Nothing of nature or humanity remains in this world to be saved.",
        gameLog,
      );
      gameLog.nextMessage();
      music.play(MUSIC_DEFEAT);
      await getKey();
      saveHighScore(END_EXTINCTION);
      await resetGame();
      await viewHighScores(MUSIC_OFF);
      endGame(0);
    } else if (wildernessHealth <= WILDERNESS_HEALTH_MAXIMUM ~/ 4) {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText(
        "The once-beautiful Earth is quickly becoming a blasted wasteland!",
        gameLog,
      );
      gameLog.nextMessage();
      await getKey();
      await checkMovieInspiration(
        100,
        GENRE_FANTASY,
        movieViewBySiegeType(attackType, 0),
        VIEW_BIODIVERSITY,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_NATUREDESTRUCTION,
        -1,
        1,
      );
    } else if (wildernessHealth <= WILDERNESS_HEALTH_MAXIMUM ~/ 2) {
      setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      addText(
        "Species are rapidly becoming extinct faster than evolution can replace them!",
        gameLog,
      );
      gameLog.nextMessage();
      await getKey();
      await checkMovieInspiration(
        50,
        GENRE_SCIFI,
        movieViewBySiegeType(attackType, 0),
        VIEW_BIODIVERSITY,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_NATUREDESTRUCTION,
        -1,
        1,
      );
    } else if (wildernessHealth <= WILDERNESS_HEALTH_MAXIMUM * 3 ~/ 4) {
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      addText(
        "Many species are in grave danger, but so far relatively few have become extinct.",
        gameLog,
      );
      gameLog.nextMessage();
      await acknowledge("More species are in danger of extinction.");
      await checkMovieInspiration(
        25,
        GENRE_SUPERHERO,
        movieViewBySiegeType(attackType, 0),
        VIEW_BIODIVERSITY,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_NATUREDESTRUCTION,
        -1,
        1,
      );
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText(
        "While the scars of The Man's depredations on Nature are an eyesore, only species that were already endangered before human activity are at significant risk of extinction.",
        gameLog,
      );
      gameLog.nextMessage();
      await acknowledge("The wilderness took minor damage.");
      await checkMovieInspiration(
        10,
        GENRE_ADVENTURE,
        movieViewBySiegeType(attackType, 0),
        VIEW_BIODIVERSITY,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_NATUREDESTRUCTION,
        -1,
        1,
      );
    }
    return false;
  }

  void rewardTerraVitaeDefense(int amount) {
    // Older saves can already exceed the 1000-point encounter roll.
    if (terraVitaeJuice < 1000) {
      terraVitaeJuice = math.min(1000, terraVitaeJuice + amount);
    }
  }

  void reportTerraVitaeSiegeDeath(int site, int cause) {
    final story = tvLeaderDiesStory(
      uniqueCreatures.tvLeader(),
      cause,
      sourceSite: site,
    );
    if (story != null) newsStories.add(story);
  }

  Future<bool> resolveSiegeTerraVitae(
    int battlefield,
    int attacker,
    int escalation,
  ) async {
    int assaultpower = 0;
    int assassinpower = 0;
    int assaultresistance = 0;
    int assassinresistance = 0;
    // Calculate assault power first
    switch (attacker) {
      case SIEGE_POLICE:
        if (escalation == 3) {
          assaultpower = 14;
        } else if (escalation == 2) {
          assaultpower = 12;
        } else if (escalation == 1) {
          assaultpower = 10;
        } else if (laws[LAW_DEATHPENALTY] == -2 &&
            laws[LAW_POLICEBEHAVIOR] == -2) {
          assaultpower = 8;
        } else if (laws[LAW_POLICEBEHAVIOR] <= -2) {
          assaultpower = 7;
        } else {
          assaultpower = 6;
        }
      case SIEGE_CIA:
        assaultpower = 11;
      case SIEGE_HICKS:
        assaultpower = 5;
      case SIEGE_CORPORATE:
        assaultpower = 11 - laws[LAW_CORPORATE];
      case SIEGE_CCS:
        assaultpower = 8 + endGameState;
      case SIEGE_FIREMEN:
        assaultpower = 7;
      case SIEGE_ICA:
        assaultpower = 10;
      case SIEGE_CHURCH:
        assaultpower = 5 + 4 * (laws[LAW_RELIGION] == -2 ? 1 : 0);
      case SIEGE_MAFIA:
        assaultpower = 7;
      case SIEGE_GANGS:
        assaultpower = (6 - (laws[LAW_DRUGS] + laws[LAW_PRISONS])) ~/ 2;
      case SIEGE_SUPERHEROES:
        assaultpower = 14;
      case SIEGE_SUPERCRIMINALS:
        assaultpower = 14;
      case SIEGE_SUPERVILLAIN:
        assaultpower = 15;
      case SIEGE_TERRAVITAE:
        return true;
      case SIEGE_MURDERERS:
        assaultpower = 4;
      case SIEGE_REVOLUTIONARYARMY:
        assaultpower = 11;
      default:
        assaultpower = 0;
    }
    // Now, specific enemies are better assassins than others.
    switch (attacker) {
      case SIEGE_POLICE:
        assassinpower = assaultpower - escalation;
      case SIEGE_CIA:
      case SIEGE_ICA:
      case SIEGE_MAFIA:
        assassinpower = assaultpower + 2;
      case SIEGE_GANGS:
      case SIEGE_SUPERCRIMINALS:
      case SIEGE_SUPERVILLAIN:
        assassinpower = assaultpower;
      default:
        assassinpower = assaultpower - 2;
    }
    // Where the attack is taking place is very important!
    if (battlefield == SITE_BUSINESS_TERRAVITAE) {
      // The office - more likely to kill Terra Vitae members in general, but more likely for the leader to escape if things go sour
      assaultpower += 1;
      assassinpower -= 1;
    } else if (battlefield == SITE_RESIDENTIAL_TERRAVITAE) {
      // The house - more likely to assassinate the founder
      assaultpower -= 1;
      assassinpower += 1;
    }
    erase();
    move(7, 1);
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    switch (attacker) {
      case SIEGE_POLICE:
        if (escalation == 3) {
          addText("The Navy ", gameLog);
        } else if (escalation == 2) {
          addText("The Army ", gameLog);
        } else if (escalation == 1) {
          addText("The National Guard ", gameLog);
        } else if (laws[LAW_DEATHPENALTY] == -2 &&
            laws[LAW_POLICEBEHAVIOR] == -2) {
          addText("Death Squads ", gameLog);
        } else {
          addText("The Police ", gameLog);
        }
      case SIEGE_CIA:
        addText("Secret Government Agents ", gameLog);
      case SIEGE_HICKS:
        addText("Conservative masses ", gameLog);
      case SIEGE_CORPORATE:
        addText("The Corporations and their mercenaries ", gameLog);
      case SIEGE_CCS:
        addText("The CCS ", gameLog);
      case SIEGE_FIREMEN:
        addText("The Firemen ", gameLog);
      case SIEGE_ICA:
        addText("Silent assassins ", gameLog);
      case SIEGE_CHURCH:
        addText("Religious bigots ", gameLog);
      case SIEGE_MAFIA:
        addText("Mafia hitmen ", gameLog);
      case SIEGE_GANGS:
        addText("Drug and prison gangs ", gameLog);
      case SIEGE_SUPERHEROES:
        addText("Colorfully-costumed Government Super-\"heroes\" ", gameLog);
      case SIEGE_SUPERCRIMINALS:
        addText("Costumed super-crooks ", gameLog);
      case SIEGE_SUPERVILLAIN:
        addText("The evil forces of supervillainy ", gameLog);
      case SIEGE_MURDERERS:
        addText("Angry, murderous citizens ", gameLog);
      default:
        addText("A horde of bugs ", gameLog);
    }
    addText("are attacking ", gameLog);
    if (battlefield == SITE_BUSINESS_TERRAVITAE) {
      addText("the Terra Vitae office!", gameLog);
    } else if (battlefield == SITE_RESIDENTIAL_TERRAVITAE) {
      final localCreature = uniqueCreatures.tvLeader();
      addText(localCreature.name, gameLog);
      addText("'s house!", gameLog);
    } else {
      addText("the Wilderness!");
    }
    if (MonthWait.current == null) await getKey();
    assaultresistance = terraVitaeHealth + terraVitaeJuice ~/ 200;
    assassinresistance = terraVitaeHealth * 3 ~/ 4 + terraVitaeJuice ~/ 100;
    assaultresistance +=
        (laws[LAW_BIODIVERSITY] == 2 ? 1 : 0) +
        (laws[LAW_RELIGION] == 2 ? 1 : 0) +
        (laws[LAW_AMERINDIANS] == 2 ? 1 : 0) +
        (laws[LAW_SUPERHUMANS] == 2 ? 1 : 0);
    assassinresistance +=
        (laws[LAW_BIODIVERSITY] == 2 ? 1 : 0) +
        (laws[LAW_RELIGION] == 2 ? 1 : 0) +
        (laws[LAW_AMERINDIANS] == 2 ? 1 : 0) +
        (laws[LAW_SUPERHUMANS] == 2 ? 1 : 0);
    if (globalDifficultyCounter < 180) {
      assassinresistance += 100;
      if (terraVitaeHealth <= 4) {
        assaultresistance += 100;
      }
    }
    move(8, 1);
    // Step 1: the combat outcome
    assaultpower += rng.draw(8);
    assaultresistance += rng.draw(8);
    if (terraVitaeHealth > 1 && attacker == SIEGE_POLICE && rng.draw(2) == 0) {
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      addText(
        "The police storm the location, but Terra Vitae has evacuated hastily!",
        gameLog,
      );
      move(10, 1);
      addText(
        "Still, materials are confiscated and the organization is weakened.",
        gameLog,
      );
      terraVitaeHealth--;
      if (MonthWait.current == null) await getKey();
      await checkMovieInspiration(
        25,
        GENRE_SPY,
        VIEW_TERRAVITAE,
        VIEW_POLICEBEHAVIOR,
        ALIGN_CONSERVATIVE,
        INSPIRATION_SIEGE,
        -1,
        1,
      );
      return false;
    } else if (assaultpower > assaultresistance) {
      setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      addText(
        "The Conservatives claim the lives of Terra Vitae martyrs!",
        gameLog,
      );
      terraVitaeHealth -= 1 + rng.draw(4);
      if (MonthWait.current == null) await getKey();
      await checkMovieInspiration(
        75,
        GENRE_SCIFI,
        movieViewBySiegeType(attacker, escalation),
        VIEW_TERRAVITAE,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_SIEGE,
        -1,
        1,
      );
    } else {
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      addText(
        "Terra Vitae students, agents, and lovers have valiantly driven back the Conservative menace!",
        gameLog,
      );
      if (MonthWait.current == null) await getKey();
      assassinresistance += math.max(4, assaultresistance ~/ 2);
      // More juice if defended against attack in the wilderness
      if (battlefield == SITE_OUTDOOR_WILDERNESS) {
        rewardTerraVitaeDefense(50);
        await checkMovieInspiration(
          75,
          GENRE_SUPERHERO,
          VIEW_TERRAVITAE,
          movieViewBySiegeType(attacker, escalation),
          ALIGN_ELITELIBERAL,
          INSPIRATION_SIEGE,
          -1,
          1,
        );
      } else {
        rewardTerraVitaeDefense(25);
        await checkMovieInspiration(
          50,
          GENRE_SPY,
          movieViewBySiegeType(attacker, escalation),
          VIEW_TERRAVITAE,
          ALIGN_ELITELIBERAL,
          INSPIRATION_SIEGE,
          -1,
          1,
        );
      }
    }
    move(11, 1);
    // Step 2: the assassination outcome
    assassinpower += rng.draw(8);
    assassinresistance += rng.draw(8);
    if (assassinpower > assassinresistance || terraVitaeHealth <= 0) {
      // Kill the Terra Vitae leader if available
      switch (uniqueCreatures.tvLeaderState) {
        case UNIQUECREATURE_LIBERAL:
          break;
        case UNIQUECREATURE_DEAD:
          break;
        default:
          // First substep: news story - this has to go first before names are changed!
          final int cause;
          if (attacker == SIEGE_POLICE && escalation == 3) {
            cause = TVDEATH_AIRFORCE;
          } else if (attacker == SIEGE_FIREMEN) {
            cause = TVDEATH_BURNED;
          } else if (assassinpower >= assassinresistance + rng.draw(12)) {
            cause = TVDEATH_COMBAT_SHOT_HEAD;
          } else {
            cause = TVDEATH_COMBAT_SHOT_HEART;
          }
          reportTerraVitaeSiegeDeath(findGlobalSite(battlefield), cause);
          // Second substep: announcement and housekeeping.
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("Terra Vitae leader ", gameLog);
          addText(uniqueCreatures.tvLeader().name, gameLog);
          addText(" was killed in the attack!", gameLog);
          await uniqueCreatures.tvLeader().die();
          await uniqueCreatures.tvLeaderDeath();
          if (MonthWait.current == null) await getKey();
      }
    } else {
      rewardTerraVitaeDefense(25);
    }
    // Clear sieges
    for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
      if (locations[l].type == battlefield) {
        locations[l].siege.siege = 0;
      }
    }
    // End consequences for the wilderness: did TV stop the attack?
    if (assaultpower > assaultresistance) {
      return false;
    } else {
      return true;
    }
  }

  void ensureIsArmed(Creature enemy) {
    int lightgun = 8;
    int mediumgun = 4;
    int heavygun = 0;
    int randomint = 0;
    // Step one - besiegers conservative
    enemy.align = ALIGN_CONSERVATIVE;
    // Now, find out if we need a weapon for this enemy
    if (enemy.isArmed()) {
      return;
    } else {
      // Enemy is not armed, so we need to find out if the enemy has any weaponess abilities
      if (enemy.getArmor().getItemtypename() == "ARMOR_BATTLESUIT") {
        return;
      } else if (enemy.getSkill(SKILL_MAGIC) != 0) {
        return;
      } else if (enemy.getSkill(SKILL_POWERS) != 0) {
        return;
      } else {
        lightgun = 0 < lightgun - laws[LAW_GUNCONTROL]
            ? lightgun - laws[LAW_GUNCONTROL]
            : 0;
        mediumgun = 0 < mediumgun - laws[LAW_GUNCONTROL]
            ? mediumgun - laws[LAW_GUNCONTROL]
            : 0;
        heavygun = 0 < heavygun - laws[LAW_GUNCONTROL]
            ? heavygun - laws[LAW_GUNCONTROL]
            : 0;
        randomint = rng.draw(lightgun + mediumgun + heavygun);
        if (randomint < lightgun) {
          switch (rng.draw(2)) {
            case 0:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_9")], 4);
              enemy.reload(false);
            case 1:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_38")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_38")], 4);
              enemy.reload(false);
          }
        } else if (randomint < lightgun + mediumgun) {
          switch (rng.draw(4)) {
            case 0:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_REVOLVER_44")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_44")], 4);
              enemy.reload(false);
            case 1:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_45")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_45")], 4);
              enemy.reload(false);
            case 2:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SEMIRIFLE_AR15")],
                null,
              );
              enemy.takeClipsByType(
                clipTypes[clipTypeIndex("CLIP_ASSAULT")],
                4,
              );
              enemy.reload(false);
            case 3:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SHOTGUN_PUMP")],
                null,
              );
              enemy.takeClipsByType(
                clipTypes[clipTypeIndex("CLIP_BUCKSHOT")],
                4,
              );
              enemy.reload(false);
          }
        } else {
          switch (rng.draw(5)) {
            case 0:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_AK47")],
                null,
              );
              enemy.takeClipsByType(
                clipTypes[clipTypeIndex("CLIP_ASSAULT")],
                4,
              );
              enemy.reload(false);
            case 1:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_DESERT_EAGLE")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_50AE")], 4);
              enemy.reload(false);
            case 2:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_CARBINE_M4")],
                null,
              );
              enemy.takeClipsByType(
                clipTypes[clipTypeIndex("CLIP_ASSAULT")],
                4,
              );
              enemy.reload(false);
            case 3:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_M16")],
                null,
              );
              enemy.takeClipsByType(
                clipTypes[clipTypeIndex("CLIP_ASSAULT")],
                4,
              );
              enemy.reload(false);
            case 4:
              enemy.giveWeaponType(
                weaponTypes[weaponTypeIndex("WEAPON_SMG_MP5")],
                null,
              );
              enemy.takeClipsByType(clipTypes[clipTypeIndex("CLIP_SMG")], 4);
              enemy.reload(false);
          }
        }
      }
    }
  }
}
