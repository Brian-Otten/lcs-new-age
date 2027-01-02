// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DailyActivitiesRules on TerraSimulation {
  Future<void> withdrawMovieSleeper(Creature member) async {
    for (final film in films) {
      // Released movies retain their original credits. Unfinished scripts
      // return to casting, which assigns the director and lead as a pair.
      if (film.releasestage >= MOVIERELEASE_THEATERS) continue;
      final lead = film.leadid == member.id;
      if (!lead && film.directorid != member.id) continue;
      film.leadid = -1;
      film.directorid = -1;
      film.releasestage = MOVIERELEASE_INSPIRED;
      move(12, 0);
      addText("A movie (# ", gameLog);
      addText(film.identifier);
      addText(") has been moved back to the drawing board thanks to ", gameLog);
      addText(member.name, gameLog);
      addText(
        lead
            ? "'s withdrawal as the lead actor"
            : "'s withdrawal as the director",
        gameLog,
      );
      gameLog.newline();
      await acknowledgeRaw(
        "${member.name} withdrew from movie #${film.identifier} and delayed production.",
      );
    }
  }

  void adjustBlogPower(Value<int> power) {
    if (power.value < 20) {
      switch (rng.draw(20)) {
        case 0:
          addText("a sub-Liberal");
        case 1:
          addText("a really bad");
        case 2:
          addText("a pathetic");
        case 3:
          addText("a dreadful");
        case 4:
          addText("a god-awful");
        case 5:
          addText("a Conservative");
        case 6:
          addText("a heinous");
        case 7:
          addText("an embarrassing");
        case 8:
          addText("a shameful");
        case 9:
          addText("a counter-productive");
        case 10:
          addText("a sad");
        case 11:
          addText("a vapid");
        case 12:
          addText("a weak");
        case 13:
          addText("a brainless");
        case 14:
          addText("a repellant");
        case 15:
          addText("a nonsensical");
        case 16:
          addText("a ludicrous");
        case 17:
          addText("a half-baked");
        case 18:
          addText("a laughable");
        case 19:
          addText("an insane");
      }
      power.value = -rng.draw(2);
    } else if (power.value < 35) {
      addText("a standard");
      power.value = 1;
    } else if (power.value < 50) {
      switch (rng.draw(11)) {
        case 0:
          addText("a good");
        case 1:
          addText("a satisfying");
        case 2:
          addText("a sound");
        case 3:
          addText("a competent");
        case 4:
          addText("a clever");
        case 5:
          addText("a persuasive");
        case 6:
          addText("a thorough");
        case 7:
          addText("a bold");
        case 8:
          addText("a fresh");
        case 9:
          addText("a pointed");
        case 10:
          addText("a sassy");
        case 11:
          addText("a Liberal");
      }
      power.value = 2;
    } else {
      switch (rng.draw(10)) {
        case 0:
          addText("a great");
        case 1:
          addText("a top-quality");
        case 2:
          addText("an excellent");
        case 3:
          addText("a brilliant");
        case 4:
          addText("a powerful");
        case 5:
          addText("an inspiring");
        case 6:
          addText("a touching");
        case 7:
          addText("an eloquent");
        case 8:
          addText("a forceful");
        case 9:
          addText("a compelling");
        case 10:
          addText("an Elite Liberal");
      }
      power.value = 3;
    }
  }

  Future<void> repairArmor(Creature cr, Value<int> clearformess) async {
    Armor? armor;
    Item? pile;
    List<Item>? pilelist;
    int pileindex = 0;
    // Clean yourself up first
    if (cr.getArmor().isBloody() || cr.getArmor().isDamaged()) {
      armor = cr.getArmor();
    } else if (cr.squadId != -1) {
      final sq = getSquad(cr.squadId);
      for (int l = 0; l < squads[sq].loot.length; l++) {
        if (squads[sq].loot[l].isArmor() && !squads[sq].loot[l].empty()) {
          final Armor? a = squads[sq].loot[l] as Armor?;
          if (a!.isBloody() || a.isDamaged()) {
            armor = a;
            pile = squads[sq].loot[l];
            pileindex = l;
            pilelist = squads[sq].loot;
            break;
          }
        }
      }
    }
    // Multiple passes, to find the best item to work on
    bool dothis = false;
    for (int passnum = 0; passnum < 3 && !dothis; passnum++) {
      if (armor == null && cr.location != -1) {
        for (int l = 0; l < locations[cr.location].loot.length; l++) {
          if (locations[cr.location].loot[l].isArmor() &&
              !locations[cr.location].loot[l].empty()) {
            final Armor? a = locations[cr.location].loot[l] as Armor?;
            switch (passnum) {
              case 0:
                dothis = a!.isBloody() && a.isDamaged();
              case 1:
                dothis =
                    a!.isBloody() && armorDifficulty(a, cr) > 4 ||
                    a.isDamaged() && armorDifficulty(a, cr) <= 4;
              case 2:
                dothis = a!.isBloody() || a.isDamaged();
            }
            if (dothis) {
              armor = a;
              pile = locations[cr.location].loot[l];
              pileindex = l;
              pilelist = locations[cr.location].loot;
              break;
            }
          }
        }
      }
    }
    if (clearformess.value != 0) {
      erase();
    } else {
      makeDelimiter(8, 0);
    }
    if (armor == null) {
      move(8, 1);
      addText(cr.name, gameLog);
      switch (rng.draw(4)) {
        case 0:
          addText(" tidies up the safehouse.", gameLog);
        case 1:
          addText(" reorganizes the armor closet.", gameLog);
        case 2:
          addText(" cleans the kitchen.", gameLog);
        case 3:
          addText(" peruses some sewing magazines.", gameLog);
          cr.train(SKILL_TAILORING, 1, 99);
      }
      gameLog.nextMessage();
      await acknowledge(screen.text(8, 8));
    } else {
      final armorname = armor.getName();
      bool repairfailed = false;
      bool qualityReduction = rng.draw(10) == 0;
      bool armorDestroyed = !armor.decreaseQuality(0);
      if (armor.isDamaged()) {
        int dif = armorDifficulty(armor, cr);
        dif >>= armor.getQuality() - 1;
        cr.train(SKILL_TAILORING, dif ~/ 2 + 1, 99);
        if (rng.draw(1 + dif ~/ 2) != 0) {
          repairfailed = true;
        }
      } else {
        repairfailed = true;
      }
      if (armorDestroyed) {
        repairfailed = false;
      }
      if (repairfailed) {
        qualityReduction = false;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      String result = "";
      result += cr.name.toString();
      if (armorDestroyed) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        result += " disposes of ";
      } else if (repairfailed && armor.isBloody()) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        result += " cleans ";
      } else if (repairfailed) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        result += " is working to repair ";
      } else {
        if (!qualityReduction) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          result += " repairs ";
        } else {
          armorDestroyed = !armor.decreaseQuality(1);
          if (armorDestroyed) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            result += " finds there is no hope of repairing ";
          } else {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            result += " repairs what little can be fixed of ";
          }
        }
      }
      if (pile != null) {
        result += armor.aan();
      } else {
        result += cr.hisher();
      }
      if (armorDestroyed) {
        result += " ruined";
      }
      result += " $armorname.";
      addText(result, gameLog);
      gameLog.nextMessage();
      if (pile != null) {
        if (pile.getNumber() > 1) {
          final Item? newpile = pile.split(pile.getNumber() - 1);
          pilelist!.add(newpile!);
        }
      }
      armor.setBloody(false);
      if (!repairfailed) {
        armor.setDamaged(false);
      }
      if (armorDestroyed) {
        if (pile == null) {
          cr.strip(null);
        } else {
          removeEntry(pilelist!, pileindex);
        }
      }
      await acknowledge(result);
    }
  }

  Future<void> makeArmor(Creature cr, Value<int> clearformess) async {
    final at = cr.activity.arg;
    final cost = armorTypes[at].getMakePrice();
    final hcost = (cost >> 1) + 1;
    final dif = armorDifficultyByType(armorTypes[at], cr);
    if (ledger.getFunds() < hcost) {
      if (clearformess.value != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(cr.name, gameLog);
      addText(" cannot afford material for clothing.", gameLog);
      gameLog.nextMessage();
      await acknowledge(screen.text(8, 8));
      return;
    } else {
      int foundcloth = 0;
      if (cr.squadId != -1) {
        final sq = getSquad(cr.squadId);
        for (int l = 0; l < squads[sq].loot.length; l++) {
          if (squads[sq].loot[l].isLoot() &&
              (squads[sq].loot[l] as Loot?)!.isCloth()) {
            if (squads[sq].loot[l].getNumber() == 1) {
              removeEntry(squads[sq].loot, l);
            } else {
              squads[sq].loot[l].decreaseNumber(1);
            }
            foundcloth = 1;
            break;
          }
        }
      }
      if (foundcloth == 0) {
        for (int l = 0; l < locations[cr.location].loot.length; l++) {
          if (locations[cr.location].loot[l].isLoot() &&
              (locations[cr.location].loot[l] as Loot?)!.isCloth()) {
            if (locations[cr.location].loot[l].getNumber() == 1) {
              removeEntry(locations[cr.location].loot, l);
            } else {
              locations[cr.location].loot[l].decreaseNumber(1);
            }
            foundcloth = 1;
            break;
          }
        }
      }
      if (foundcloth == 0 && ledger.getFunds() < cost) {
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(cr.name, gameLog);
        addText(" cannot find enough cloth to reduce clothing costs.", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 8));
      } else {
        if (foundcloth != 0) {
          ledger.subtractFunds(hcost, EXPENSE_MANUFACTURE);
        } else {
          ledger.subtractFunds(cost, EXPENSE_MANUFACTURE);
        }
        cr.train(SKILL_TAILORING, dif * 2 + 1, 99);
        int quality = 1;
        while (rng.draw(10) < dif &&
            quality <= armorTypes[at].getQualityLevels()) {
          quality++;
        }
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        final Item it = Armor(this, armorTypes[at], quality, 1);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(cr.name, gameLog);
        if (quality <= (it as Armor?)!.getQualityLevels()) {
          addText(" has made a ", gameLog);
          switch (quality) {
            case 1:
              addText("first-rate", gameLog);
            case 2:
              addText("second-rate", gameLog);
            case 3:
              addText("third-rate", gameLog);
            case 4:
              addText("fourth-rate", gameLog);
            default:
              addText(quality, gameLog);
              addText("th-rate", gameLog);
          }
          locations[cr.location].loot.add(it);
        } else {
          addText(" wasted the materials for a", gameLog);
        }
        addText(" ", gameLog);
        addText(armorTypes[at].getName(), gameLog);
        addText(".", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 8));
      }
    }
  }

  Future<void> survey(Creature? cr) async {
    music.play(MUSIC_ELECTIONS);
    const surveyPageSize = 14;
    int v = 0;
    final creatureskill = cr!.skillRoll(SKILL_COMPUTERS);
    int misschance = 30 - creatureskill;
    int noise = 0;
    if (misschance < 5) {
      misschance = 5;
    }
    if (creatureskill < 1) {
      noise = 18 + rng.draw(3);
    } else if (creatureskill < 2) {
      noise = 16 + rng.draw(2);
    } else if (creatureskill < 3) {
      noise = 14 + rng.draw(2);
    } else if (creatureskill < 4) {
      noise = 12 + rng.draw(2);
    } else if (creatureskill < 5) {
      noise = 10 + rng.draw(2);
    } else if (creatureskill < 6) {
      noise = 8 + rng.draw(2);
    } else if (creatureskill < 7) {
      noise = 7;
    } else if (creatureskill < 9) {
      noise = 6;
    } else if (creatureskill < 11) {
      noise = 5;
    } else if (creatureskill < 14) {
      noise = 4;
    } else if (creatureskill < 18) {
      noise = 3;
    } else {
      noise = 2;
    }
    final survey = List<int>.filled(38, 0);
    int maxview = -1;
    for (v = 0; v < VIEWNUM; v++) {
      survey[v] = attitude[v];
      if (v != VIEW_LIBERALCRIMESQUAD && v != VIEW_LIBERALCRIMESQUADPOS) {
        if (maxview != -1) {
          if (publicInterest[v] > publicInterest[maxview]) {
            maxview = v;
          }
        } else {
          if (publicInterest[v] > 0) {
            maxview = v;
          }
        }
      }
      do {
        survey[v] += rng.draw(noise * 2 + 1) - noise;
      } while (rng.draw(20) == 0);
      if (survey[v] < 0) {
        survey[v] = 0;
      }
      if (survey[v] > 100) {
        survey[v] = 100;
      }
      if (rng.draw(publicInterest[v] + 100) < misschance) {
        survey[v] = -1;
      }
      if (v == VIEW_LIBERALCRIMESQUAD && attitude[v] == 0) {
        survey[v] = -1;
      }
      if (v == VIEW_LIBERALCRIMESQUADPOS &&
          survey[VIEW_LIBERALCRIMESQUAD] <= 0) {
        survey[v] = -1;
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("Survey of Public Opinion, According to Recent Polls");
    int y = 8;
    final approval = presidentApproval();
    move(2, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText(approval ~/ 10 + (rng.draw(noise * 2 + 1) - noise), gameLog);
    addText("% had a favorable opinion of ");
    setAlignmentColor(executive[EXEC_PRESIDENT], true);
    addText("President ");
    addText(execName[EXEC_PRESIDENT]);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText(".");
    // Top excitement issue
    if (maxview != -1) {
      move(4, 0);
      addText("The people are most concerned about ");
      switch (maxview) {
        case VIEW_GAY:
          if (attitude[VIEW_GAY] > 50) {
            addText("protecting gay rights.");
          } else {
            addText("protecting the traditional family.");
          }
        case VIEW_DEATHPENALTY:
          if (attitude[VIEW_DEATHPENALTY] > 50) {
            addText("the unjust death penalty.");
          } else {
            if (laws[LAW_DEATHPENALTY] == 2) {
              addText("restoring the death penalty.");
            } else {
              addText("protecting the death penalty.");
            }
          }
        case VIEW_TAXES:
          if (attitude[VIEW_TAXES] > 50) {
            addText("the oppressive tax structure.");
          } else {
            addText("the excessive tax burden.");
          }
        case VIEW_NUCLEARPOWER:
          if (attitude[VIEW_NUCLEARPOWER] > 50) {
            addText("the dangers of nuclear power.");
          } else {
            if (laws[LAW_NUCLEARPOWER] == 2) {
              addText("legalizing nuclear power.");
            } else {
              addText("threats to nuclear power.");
            }
          }
        case VIEW_ANIMALRESEARCH:
          if (attitude[VIEW_ANIMALRESEARCH] > 50) {
            addText("brutal animal research practices.");
          } else {
            addText("excessive regulation of animal research.");
          }
        case VIEW_FOOD:
          if (attitude[VIEW_FOOD] > 50) {
            addText("abuse of domestic animals.");
          } else {
            addText("protecting the livestock industry.");
          }
        case VIEW_POLICEBEHAVIOR:
          if (attitude[VIEW_POLICEBEHAVIOR] > 50) {
            addText("preventing police brutality.");
          } else {
            addText("expanding police powers.");
          }
        case VIEW_INTELLIGENCE:
          if (attitude[VIEW_INTELLIGENCE] > 50) {
            addText("civil liberties and personal privacy.");
          } else {
            addText("national security and intelligence.");
          }
        case VIEW_FREESPEECH:
          if (attitude[VIEW_FREESPEECH] > 50) {
            addText("protecting free speech.");
          } else {
            addText("ending hate speech.");
          }
        case VIEW_PATRIOTISM:
          if (attitude[VIEW_PATRIOTISM] > 50) {
            addText("encouraging diverse patriotic viewpoints.");
          } else {
            addText("promoting patriotism.");
          }
        case VIEW_GENETICS:
          if (attitude[VIEW_GENETICS] > 50) {
            addText("the dangers of genetic engineering.");
          } else {
            addText("excessive regulation of genetic research.");
          }
        case VIEW_JUSTICES:
          if (attitude[VIEW_JUSTICES] > 50) {
            addText("appointing proper Liberal justices.");
          } else {
            addText("appointing proper Conservative justices.");
          }
        case VIEW_SWEATSHOPS:
          if (attitude[VIEW_SWEATSHOPS] > 50) {
            addText("threats to labor rights.");
          } else {
            addText("corrupt union thugs.");
          }
        case VIEW_POLLUTION:
          if (attitude[VIEW_POLLUTION] > 50) {
            addText("threats to the environment.");
          } else {
            addText("excessive regulation of industry.");
          }
        case VIEW_CORPORATECULTURE:
          if (attitude[VIEW_CORPORATECULTURE] > 50) {
            addText("corporate corruption.");
          } else {
            addText("excessive regulation of corporations.");
          }
        case VIEW_CEOSALARY:
          if (attitude[VIEW_CEOSALARY] > 50) {
            addText("severe income inequality.");
          } else {
            addText("resisting communist wage limits.");
          }
        case VIEW_PRISONS:
          if (attitude[VIEW_PRISONS] > 50) {
            addText("stopping the prisoners' suffering.");
          } else {
            addText("putting the prisoners in line.");
          }
        case VIEW_IMMIGRATION:
          if (attitude[VIEW_IMMIGRATION] > 50) {
            addText("immigrant rights.");
          } else {
            if (laws[LAW_IMMIGRATION] >= 1) {
              addText("uncontrolled immigration.");
            } else {
              addText("illegal immigration.");
            }
          }
        case VIEW_DRUGS:
          if (attitude[VIEW_DRUGS] > 50) {
            addText("drug rights.");
          } else {
            addText("drug abuse.");
          }
        case VIEW_WOMEN:
          if (attitude[VIEW_WOMEN] > 50) {
            addText("women's equality.");
          } else {
            addText("women.");
          }
        case VIEW_SEXUALFREEDOM:
          if (attitude[VIEW_SEXUALFREEDOM] > 50) {
            addText("freedom of reproductive destiny.");
          } else {
            addText("curbing sins of the flesh.");
          }
        case VIEW_ATHLETICS:
          if (attitude[VIEW_ATHLETICS] > 50) {
            addText("protecting athletic freedom.");
          } else {
            addText("curbing indecent exposure.");
          }
        case VIEW_CIVILRIGHTS:
          if (attitude[VIEW_CIVILRIGHTS] > 50) {
            addText("civil rights.");
          } else {
            addText("troublemaking minorities.");
          }
        case VIEW_GUNCONTROL:
          if (attitude[VIEW_GUNCONTROL] > 50) {
            addText("gun violence.");
          } else {
            addText("protecting the Second Amendment.");
          }
        case VIEW_MILITARY:
          if (attitude[VIEW_MILITARY] > 50) {
            addText("military imperialism.");
          } else {
            addText("defending the nation.");
          }
        case VIEW_UNITEDNATIONS:
          if (attitude[VIEW_MILITARY] > 50) {
            addText("U.N. oppression.");
          } else {
            addText("supporting the international community.");
          }
        case VIEW_ELECTIONS:
          if (attitude[VIEW_ELECTIONS] > 50) {
            addText("election campaign finance reform.");
          } else {
            addText("ending volatile mob voting.");
          }
        case VIEW_BIODIVERSITY:
          if (attitude[VIEW_BIODIVERSITY] > 50) {
            addText("protecting endangered species.");
          } else {
            addText("expanding resource development.");
          }
        case VIEW_AMERINDIANS:
          if (attitude[VIEW_AMERINDIANS] > 50) {
            addText("the rights of indigenous peoples.");
          } else if (laws[LAW_DEATHPENALTY] == -2 &&
              laws[LAW_AMERINDIANS] == -2) {
            addText("realizing a Final Solution to the Injun problem.");
          } else {
            addText("keeping America white.");
          }
        case VIEW_RELIGION:
          if (attitude[VIEW_RELIGION] > 50) {
            addText("preserving freedom of religion.");
          } else {
            addText("persecuting religious infidels.");
          }
        case VIEW_SUPERHUMANS:
          if (attitude[VIEW_SUPERHUMANS] > 50) {
            addText("protecting mutant rights.");
          } else {
            addText("superhuman terrorists.");
          }
        case VIEW_LIBERALCRIMESQUAD:
        case VIEW_LIBERALCRIMESQUADPOS:
          if (attitude[VIEW_LIBERALCRIMESQUAD] < 50) {
            addText("activist political groups.");
          } else {
            if (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50) {
              addText("the Liberal Crime Squad.");
            } else {
              addText("the LCS terrorists.");
            }
          }
        case VIEW_CONSERVATIVECRIMESQUAD:
          if (attitude[VIEW_CONSERVATIVECRIMESQUAD] < 50) {
            addText("the Conservative Crime Squad.");
          } else {
            addText("the CCS terrorists.");
          }
        case VIEW_TORTURE:
          if (attitude[VIEW_TORTURE] > 50) {
            addText("ending the use of torture.");
          } else {
            addText("enhancing interrogations.");
          }
        case VIEW_AMRADIO:
        case VIEW_CABLENEWS:
          if (attitude[VIEW_AMRADIO] + attitude[VIEW_CABLENEWS] > 100) {
            addText("Conservative Media Bias.");
          } else {
            addText("Liberal Media Bias.");
          }
        case VIEW_TERRAVITAE:
          if (attitude[VIEW_TERRAVITAE] > 50) {
            addText("Terra Vitae heroes.");
          } else {
            addText("the Terra Vitae cultists.");
          }
      }
    } else {
      move(4, 0);
      addText("The public is not concerned with politics right now.");
    }
    // Header for issue box
    move(6, 0);
    addText("Additional notable findings:");
    move(7, 0);
    addText(
      "XX% Issue \u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4 Public Interest",
    );
    // Footer
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(23, 0);
    addText("Results are +/- ");
    addText(noise);
    addText(" Liberal percentage points.");
    move(24, 0);
    addText("Enter - Done");
    move(24, 40);
    addPrevPageStr();
    addText("    ");
    addNextPageStr();
    // Generate the same numbers, including unknown results and margin of
    // error, as W. Only the interactive pager is replaced during a wait.
    final wait = MonthWait.current;
    final results = <String>[];
    if (wait != null) {
      results.addAll([
        '--- Latest poll by ${cr.name} ($month/$day) ---',
        screen.text(2, 3),
        screen.text(4, 5),
        'Survey margin +/- $noise points. Last column shows public interest.',
      ]);
    }
    int page = 0;
    const maxpage = VIEWNUM ~/ surveyPageSize;
    while (true) {
      // Keep pages within bounds
      if (page < 0) {
        page = maxpage;
      }
      if (page > maxpage) {
        page = 0;
      }
      // Start from the top
      y = 8;
      // Draw each line
      for (
        v = page * surveyPageSize;
        v < (page + 1) * surveyPageSize;
        v++, y++
      ) {
        if (v >= VIEWNUM ||
            v == VIEW_CONSERVATIVECRIMESQUAD &&
                (endGameState >= ENDGAME_CCS_DEFEATED ||
                    ccsCherryBusted == 0)) {
          move(y, 0);
          addText(
            "                                                                                ",
          );
          continue;
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 4);
        addText("........................................................");
        if (noise >= 7 || survey[v] == -1) {
          addText("Unknown  ");
        } else if (noise >= 4) {
          if (publicInterest[v] > 50) {
            addText("High     ");
          } else {
            addText("Low      ");
          }
        } else {
          if (publicInterest[v] > 100) {
            addText("Very High");
          } else if (publicInterest[v] > 50) {
            addText("High     ");
          } else if (publicInterest[v] > 10) {
            addText("Moderate ");
          } else if (publicInterest[v] != 0) {
            addText("Low      ");
          } else {
            addText("None     ");
          }
        }
        if (survey[v] == -1) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else if (survey[v] < 10) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (survey[v] < 30) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        } else if (survey[v] < 50) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else if (survey[v] < 70) {
          setColor(COLOR_BLUE, COLOR_BLACK, true, false);
        } else if (survey[v] < 90) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        }
        move(y, 0);
        if (survey[v] == -1) {
          addText("??");
        } else {
          if (survey[v] < 10) {
            addChar(Key.num0);
          }
          addText(survey[v]);
        }
        addText("% ");
        switch (v) {
          case VIEW_GAY:
            addText("were in favor of equal rights for homosexuals");
          case VIEW_DEATHPENALTY:
            addText("opposed the death penalty");
          case VIEW_TAXES:
            addText("support progressive taxes");
          case VIEW_NUCLEARPOWER:
            addText("were terrified of nuclear power");
          case VIEW_ANIMALRESEARCH:
            addText("deplored animal research");
          case VIEW_FOOD:
            addText("thought treatment of farm animals was cruel");
          case VIEW_POLICEBEHAVIOR:
            addText("were critical of the police");
          case VIEW_TORTURE:
            addText("wanted stronger measures to prevent torture");
          case VIEW_INTELLIGENCE:
            addText("thought the intelligence community invades privacy");
          case VIEW_FREESPEECH:
            addText("believed in unfettered free speech");
          case VIEW_PATRIOTISM:
            addText("distinguished loyalty to country from loyalty to state");
          case VIEW_GENETICS:
            addText("abhorred genetically altered food products");
          case VIEW_JUSTICES:
            addText("were for the appointment of Liberal justices");
          case VIEW_SWEATSHOPS:
            addText("would boycott companies that used sweatshops");
          case VIEW_POLLUTION:
            addText("thought industry should lower pollution");
          case VIEW_CORPORATECULTURE:
            addText("were disgusted by corporate malfeasance");
          case VIEW_CEOSALARY:
            addText("believed that CEO salaries are too great");
          case VIEW_WOMEN:
            addText("favored doing more for gender equality");
          case VIEW_SEXUALFREEDOM:
            addText("opposed laws restricting sexual behavior");
          case VIEW_ATHLETICS:
            addText("supported freedom to publically engage in athletics");
          case VIEW_CIVILRIGHTS:
            addText("felt more work was needed for racial equality");
          case VIEW_GUNCONTROL:
            addText("are concerned about gun violence");
          case VIEW_DRUGS:
            if (laws[LAW_DRUGS] >= 1) {
              addText("supported keeping marijuana legal");
            } else {
              addText("believed in legalizing marijuana");
            }
          case VIEW_IMMIGRATION:
            if (laws[LAW_IMMIGRATION] >= 1) {
              addText("condemned unnecessary immigration regulations");
            } else {
              addText("wanted amnesty for illegal immigrants");
            }
          case VIEW_MILITARY:
            addText("opposed increasing military spending");
          case VIEW_UNITEDNATIONS:
            addText("supported United Nations justice");
          case VIEW_LIBERALCRIMESQUAD:
            addText("respected the power of the Liberal Crime Squad");
          case VIEW_LIBERALCRIMESQUADPOS:
            addText("of these held the Liberal Crime Squad in high regard");
          case VIEW_CONSERVATIVECRIMESQUAD:
            addText("held the Conservative Crime Squad in contempt");
          case VIEW_PRISONS:
            addText("wanted to end prisoner abuse and torture");
          case VIEW_ELECTIONS:
            addText("thought elections were unfair");
          case VIEW_BIODIVERSITY:
            addText("care about endangered species");
          case VIEW_RELIGION:
            addText("support separation of church and state");
          case VIEW_AMERINDIANS:
            addText("care about ${amerindianName(false)} rights");
          case VIEW_SUPERHUMANS:
            addText("oppose government conscription of superhumans");
          case VIEW_AMRADIO:
            addText("do not like AM radio");
          case VIEW_CABLENEWS:
            addText("have a negative opinion of cable news programs");
          case VIEW_TERRAVITAE:
            addText("think of Terra Vitae as heroes");
        }
      }
      if (wait != null) {
        for (var row = 8; row < 8 + surveyPageSize; row++) {
          final result = screen.text(row, row);
          if (result.isNotEmpty) results.add(result);
        }
        if (page < maxpage) {
          page++;
          continue;
        }
        wait.recordPoll(cr, results);
        return;
      }
      while (true) {
        final c = await getKey();
        if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
          return;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
          break;
        } else if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
          break;
        }
      }
    }
  }

  // Police accost your liberal!
  Future<void> attemptArrest(
    Creature liberal,
    String? string,
    int clearformess,
  ) async {
    if (string != null) {
      if (clearformess != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(liberal.name, gameLog);
      addText(" is accosted by police while ", gameLog);
      addText(string, gameLog);
      addText("!", gameLog);
      gameLog.nextMessage();
      await getKey();
    }
    MonthWait.current?.stop('Police pursuit.');
    // Chase sequence! Wee!
    await makeChasers(-1, 5);
    if (siteStory == null) {
      final ns = NewsStory();
      ns.type = NEWSSTORY_WANTEDARREST;
      ns.loc = -1;
      newsStories.add(ns);
      siteStory = ns;
    }
    chase.clean();
    chase.location = locations[liberal.location].parent;
    await chaseOnFoot(liberal);
  }

  // While galavanting in public, your liberals may be ambushed by police
  Future<int> checkForArrest(
    Creature liberal,
    String string,
    int clearformess,
  ) async {
    bool arrest = false;
    if (liberal.animalGloss == 0 &&
        (liberal.isNaked() || liberal.isIndecent()) &&
        rng.draw(2) != 0) {
      criminalize(liberal, LAWFLAG_DISTURBANCE);
      final ns = NewsStory();
      ns.type = NEWSSTORY_NUDITYARREST;
      ns.loc = -1;
      newsStories.add(ns);
      siteStory = ns;
      arrest = true;
    } else if (liberal.heat > liberal.getSkill(SKILL_STREETSENSE) * 10) {
      if (rng.draw(50) == 0) {
        final ns = NewsStory();
        ns.type = NEWSSTORY_WANTEDARREST;
        ns.loc = -1;
        newsStories.add(ns);
        siteStory = ns;
        arrest = true;
      }
    }
    if (arrest) {
      await attemptArrest(liberal, string, clearformess);
    }
    return arrest ? 1 : 0;
  }

  Future<void> fundsAndTrouble(Value<int> clearformess) async {
    final trouble = <Creature>[];
    final hack = <Creature>[];
    final bury = <Creature>[];
    final solicit = <Creature>[];
    final tshirts = <Creature>[];
    final art = <Creature>[];
    final music = <Creature>[];
    final literature = <Creature>[];
    final graffiti = <Creature>[];
    final brownies = <Creature>[];
    final prostitutes = <Creature>[];
    final teachers = <Creature>[];
    final students = <Creature>[];
    final athletes = <Creature>[];
    final agents = <Creature>[];
    for (int p = 0; p < pool.length; p++) {
      if (!pool[p].alive) {
        continue;
      }
      if (pool[p].location == -1) {
        pool[p].activity.type = ACTIVITY_NONE;
        continue;
      }
      switch (pool[p].activity.type) {
        case ACTIVITY_TEACH_FIGHTING:
        case ACTIVITY_TEACH_POLITICS:
        case ACTIVITY_TEACH_COVERT:
          teachers.add(pool[p]);
        case ACTIVITY_CCFRAUD:
        case ACTIVITY_DOS_RACKET:
        case ACTIVITY_DOS_ATTACKS:
        case ACTIVITY_HACKING:
          hack.add(pool[p]);
        case ACTIVITY_GRAFFITI:
          graffiti.add(pool[p]);
        case ACTIVITY_TROUBLE:
          trouble.add(pool[p]);
        case ACTIVITY_COMMUNITYSERVICE:
          addJuice(
            pool[p],
            rules[CampaignRule.juiceServiceGain],
            rules[CampaignRule.juiceServiceCap],
          );
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 1, 0, 80);
        case ACTIVITY_SELL_TSHIRTS:
          tshirts.add(pool[p]);
        case ACTIVITY_SELL_ART:
          art.add(pool[p]);
        case ACTIVITY_SELL_MUSIC:
          music.add(pool[p]);
        case ACTIVITY_SELL_LITERATURE:
          literature.add(pool[p]);
        case ACTIVITY_DONATIONS:
          solicit.add(pool[p]);
        case ACTIVITY_SELL_DRUGS:
          brownies.add(pool[p]);
        case ACTIVITY_PROSTITUTION:
          prostitutes.add(pool[p]);
        case ACTIVITY_BURY:
          bury.add(pool[p]);
          pool[p].activity.type = ACTIVITY_NONE;
        case ACTIVITY_CLINIC:
          await hospitalize(findClinicFor(pool[p]), pool[p]);
          pool[p].activity.type = ACTIVITY_NONE;
        case ACTIVITY_STUDY_DEBATING:
        case ACTIVITY_STUDY_MARTIAL_ARTS:
        case ACTIVITY_STUDY_DRIVING:
        case ACTIVITY_STUDY_PSYCHOLOGY:
        case ACTIVITY_STUDY_FIRST_AID:
        case ACTIVITY_STUDY_LAW:
        case ACTIVITY_STUDY_DISGUISE:
        case ACTIVITY_STUDY_SCIENCE:
        case ACTIVITY_STUDY_BUSINESS:
        case ACTIVITY_STUDY_GYMNASTICS:
        case ACTIVITY_STUDY_ART:
        case ACTIVITY_STUDY_TEACHING:
        case ACTIVITY_STUDY_MUSIC:
        case ACTIVITY_STUDY_WRITING:
        case ACTIVITY_STUDY_LOCKSMITHING:
        case ACTIVITY_STUDY_COMPSCI:
        case ACTIVITY_STUDY_WEAVING:
        case ACTIVITY_STUDY_RELIGION:
        case ACTIVITY_STUDY_FENCING:
        case ACTIVITY_STUDY_MAGIC:
          students.add(pool[p]);
        case ACTIVITY_SLEEPER_JOINLCS:
          if (locations[findHomelessShelterFor(pool[p])].siege.siege == 0) {
            pool[p].activity.type = ACTIVITY_NONE;
            pool[p].flag &= ~CREATUREFLAG_SLEEPER;
            pool[p].location = pool[p].base = findHomelessShelterFor(pool[p]);
            if (pool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
              // Terra Vitae: your sexual relationship is no longer secret, so you may be criminalized
              for (int i = 0; i.toUnsigned(32) < pool.length; i++) {
                if (pool[i].id == pool[p].hireId) {
                  await checkForSexualCrimes(pool[i], pool[p], upperQ);
                }
              }
            }
            await withdrawMovieSleeper(pool[p]);
          }
          continue fallThrough0To16;
        fallThrough0To16:
        case ACTIVITY_WRITE_LETTERS:
          backgroundLiberalInfluence[randomIssue(false)] += pool[p].skillRoll(
            SKILL_WRITING,
          );
          pool[p].train(SKILL_WRITING, rng.draw(5) + 1, 99);
        case ACTIVITY_WRITE_GUARDIAN:
          backgroundLiberalInfluence[randomIssue(false)] +=
              4 * (pool[p].skillRoll(SKILL_WRITING) - 5);
          pool[p].train(SKILL_WRITING, rng.draw(5) + 1, 99);
        case ACTIVITY_ATHLETICS:
          athletes.add(pool[p]);
        case ACTIVITY_SECRETMISSION:
          agents.add(pool[p]);
      }
    }
    await doActivitySolicitDonations(solicit, clearformess);
    await doActivitySellTshirts(tshirts, clearformess);
    await doActivitySellArt(art, clearformess);
    await doActivitySellMusic(music, clearformess);
    await doActivitySellLiterature(literature, clearformess);
    await doActivitySellBrownies(brownies, clearformess);
    await doActivityHacking(hack, clearformess);
    await doActivityGraffiti(graffiti, clearformess);
    await doActivityProstitution(prostitutes, clearformess);
    await doActivityLearn(students, clearformess);
    await doActivityTrouble(trouble, clearformess);
    doActivityTeach(teachers, clearformess);
    await doActivityBury(bury, clearformess);
    await doActivityAthletics(athletes, clearformess);
    await doActivityPlanSecretMission(agents);
  }

  Future<void> doActivitySolicitDonations(
    List<Creature> solicit,
    Value<int> clearformess,
  ) async {
    int totalIncome = 0;
    for (int s = 0; s < solicit.length; s++) {
      if (await checkForArrest(
            solicit[s],
            "soliciting donations",
            clearformess.value,
          ) ==
          0) {
        int clothingprofessionalism =
            solicit[s].getArmor().getProfessionalism() + 1;
        // Terra Vitae: Supers get a bonus while wearing their costumes are more professional.
        if (solicit[s].type == CREATURE_SUPERHERO ||
            solicit[s].type == CREATURE_SUPERCRIMINAL ||
            solicit[s].getSkill(SKILL_POWERS) != 0) {
          if (solicit[s].getArmor().getItemtypename() == "ARMOR_BATTLESUIT" ||
              solicit[s].getArmor().getItemtypename() == "ARMOR_COSTUME") {
            clothingprofessionalism += 4;
          }
        }
        int income =
            solicit[s].skillRoll(SKILL_PERSUASION) * clothingprofessionalism;
        // Country's alignment dramatically affects effectiveness
        // The more conservative the country, the more effective
        if (publicMood(-1) > 90) {
          income ~/= 2;
        }
        if (publicMood(-1) > 65) {
          income ~/= 2;
        }
        if (publicMood(-1) > 35) {
          income ~/= 2;
        }
        if (publicMood(-1) > 10) {
          income ~/= 2;
        }
        solicit[s].income = income;
        totalIncome += income;
        solicit[s].train(
          SKILL_PERSUASION,
          math.max(5 - solicit[s].getSkill(SKILL_PERSUASION), 2),
          99,
        );
      }
    }
    ledger.addFunds(totalIncome, INCOME_DONATIONS);
  }

  Future<void> doActivitySellTshirts(
    List<Creature> tshirts,
    Value<int> clearformess,
  ) async {
    for (int s = 0; s < tshirts.length; s++) {
      if (await checkForArrest(
            tshirts[s],
            "selling shirts",
            clearformess.value,
          ) ==
          0) {
        int money =
            (tshirts[s].skillRoll(SKILL_TAILORING) +
                tshirts[s].skillRoll(SKILL_BUSINESS)) ~/
            2;
        final issueid = randomIssue(false);
        // Country's alignment affects effectiveness
        // In a Liberal country, there are many competing vendors
        if (publicMood(-1) > 65) {
          money ~/= 2;
        }
        if (publicMood(-1) > 35) {
          money ~/= 2;
        }
        // If you're selling epic shirts enough they'll have some political impact
        if (tshirts[s].skillCheck(SKILL_TAILORING, DIFFICULTY_FORMIDABLE)) {
          backgroundLiberalInfluence[issueid] += 5;
          switch (rng.draw(11)) {
            case 0:
              await checkMovieInspiration(
                1,
                GENRE_ADVENTURE,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 1:
              await checkMovieInspiration(
                1,
                GENRE_COMEDY,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 2:
              await checkMovieInspiration(
                1,
                GENRE_NOIR,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 3:
              await checkMovieInspiration(
                1,
                GENRE_FANTASY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 4:
              await checkMovieInspiration(
                1,
                GENRE_MARTIALARTS,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 5:
              await checkMovieInspiration(
                1,
                GENRE_MONSTER,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 6:
              await checkMovieInspiration(
                1,
                GENRE_SPACEOPERA,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 7:
              await checkMovieInspiration(
                1,
                GENRE_SPY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 8:
              await checkMovieInspiration(
                1,
                GENRE_SUPERHERO,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 9:
              await checkMovieInspiration(
                1,
                GENRE_WESTERN,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
            case 10:
              await checkMovieInspiration(
                1,
                GENRE_DISASTER,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_TSHIRTSALES,
                tshirts[s].id,
                1,
              );
          }
        }
        tshirts[s].income = money;
        ledger.addFunds(money, INCOME_TSHIRTS);
        tshirts[s].train(
          SKILL_TAILORING,
          math.max(7 - tshirts[s].getSkill(SKILL_TAILORING), 2),
          99,
        );
        tshirts[s].train(
          SKILL_BUSINESS,
          math.max(7 - tshirts[s].getSkill(SKILL_BUSINESS), 2),
          99,
        );
      }
    }
  }

  Future<void> doActivitySellArt(
    List<Creature> art,
    Value<int> clearformess,
  ) async {
    for (int s = 0; s < art.length; s++) {
      if (await checkForArrest(
            art[s],
            "sketching portraits",
            clearformess.value,
          ) ==
          0) {
        int money = art[s].skillRoll(SKILL_ART);
        final issueid = randomIssue(false);
        // Country's alignment affects effectiveness
        // In a Liberal country, there are many competing vendors
        if (publicMood(-1) > 65) {
          money ~/= 2;
        }
        if (publicMood(-1) > 35) {
          money ~/= 2;
        }
        // Epic Liberal art may have positive political effect
        if (art[s].skillCheck(SKILL_ART, DIFFICULTY_FORMIDABLE)) {
          backgroundLiberalInfluence[issueid] += 5;
          switch (rng.draw(8)) {
            case 0:
              await checkMovieInspiration(
                1,
                GENRE_ADVENTURE,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 1:
              await checkMovieInspiration(
                1,
                GENRE_DRAMA,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 2:
              await checkMovieInspiration(
                1,
                GENRE_FANTASY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 3:
              await checkMovieInspiration(
                1,
                GENRE_MONSTER,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 4:
              await checkMovieInspiration(
                1,
                GENRE_NOIR,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 5:
              await checkMovieInspiration(
                1,
                GENRE_PORNOGRAPHY,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 6:
              await checkMovieInspiration(
                1,
                GENRE_WAR,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
            case 7:
              await checkMovieInspiration(
                1,
                GENRE_WESTERN,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_ARTSALES,
                art[s].id,
                1,
              );
          }
        }
        art[s].income = money;
        ledger.addFunds(money, INCOME_SKETCHES);
        art[s].train(
          SKILL_ART,
          math.max(7 - art[s].getSkill(SKILL_ART), 4),
          99,
        );
      }
    }
  }

  Future<void> doActivitySellMusic(
    List<Creature> music,
    Value<int> clearformess,
  ) async {
    for (int s = 0; s < music.length; s++) {
      if (await checkForArrest(music[s], "playing music", clearformess.value) ==
          0) {
        int money = music[s].skillRoll(SKILL_MUSIC) ~/ 2;
        final hasInstrument = music[s].getWeapon().isInstrument();
        final issueid = randomIssue(false);
        if (hasInstrument) {
          money *= 4;
        }
        // Country's alignment affects effectiveness
        // In a Liberal country, there are many competing vendors
        if (publicMood(-1) > 65) {
          money ~/= 2;
        }
        if (publicMood(-1) > 35) {
          money ~/= 2;
        }
        // Epic Liberal protest songs
        if (music[s].skillCheck(SKILL_MUSIC, DIFFICULTY_FORMIDABLE)) {
          backgroundLiberalInfluence[randomIssue(false)] += hasInstrument
              ? 10
              : 5;
          switch (rng.draw(8)) {
            case 0:
              await checkMovieInspiration(
                1,
                GENRE_ACTION,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 1:
              await checkMovieInspiration(
                1,
                GENRE_ADVENTURE,
                -1,
                issueid,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 2:
              await checkMovieInspiration(
                1,
                GENRE_COMEDY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 3:
              await checkMovieInspiration(
                1,
                GENRE_DISASTER,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 4:
              await checkMovieInspiration(
                1,
                GENRE_DRAMA,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 5:
              await checkMovieInspiration(
                1,
                GENRE_MYSTERY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 6:
              await checkMovieInspiration(
                1,
                GENRE_ROMANCE,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
            case 7:
              await checkMovieInspiration(
                1,
                GENRE_WESTERN,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_MUSICSALES,
                music[s].id,
                1,
              );
          }
        }
        ledger.addFunds(money, INCOME_BUSKING);
        music[s].income = money;
        if (hasInstrument) {
          music[s].train(
            SKILL_MUSIC,
            math.max(7 - music[s].getSkill(SKILL_MUSIC), 4),
            99,
          );
        } else {
          music[s].train(
            SKILL_MUSIC,
            math.max(5 - music[s].getSkill(SKILL_MUSIC), 2),
            99,
          );
        }
      }
    }
  }

  Future<void> doActivitySellLiterature(
    List<Creature> literature,
    Value<int> clearformess,
  ) async {
    for (int s = 0; s < literature.length; s++) {
      if (await checkForArrest(
            literature[s],
            "selling books",
            clearformess.value,
          ) ==
          0) {
        int money = literature[s].skillRoll(SKILL_WRITING);
        final issueid = randomIssue(false);
        // Country's alignment affects effectiveness
        // In a Liberal country, there are many competing vendors
        if (publicMood(-1) > 65) {
          money ~/= 2;
        }
        if (publicMood(-1) > 35) {
          money ~/= 2;
        }
        // Epic Liberal novels
        if (literature[s].skillCheck(SKILL_WRITING, DIFFICULTY_SUPERHEROIC)) {
          backgroundLiberalInfluence[randomIssue(false)] += 5;
          switch (rng.draw(10)) {
            case 0:
              await checkMovieInspiration(
                25,
                GENRE_ADVENTURE,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 1:
              await checkMovieInspiration(
                25,
                GENRE_COMEDY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 2:
              await checkMovieInspiration(
                25,
                GENRE_DRAMA,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 3:
              await checkMovieInspiration(
                25,
                GENRE_FANTASY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 4:
              await checkMovieInspiration(
                25,
                GENRE_MYSTERY,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 5:
              await checkMovieInspiration(
                25,
                GENRE_NOIR,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 6:
              await checkMovieInspiration(
                25,
                GENRE_ROMANCE,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 7:
              await checkMovieInspiration(
                25,
                GENRE_SCIFI,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 8:
              await checkMovieInspiration(
                25,
                GENRE_SPACEOPERA,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
            case 9:
              await checkMovieInspiration(
                25,
                GENRE_WESTERN,
                issueid,
                -1,
                ALIGN_ELITELIBERAL,
                INSPIRATION_BOOKSALES,
                literature[s].id,
                1,
              );
          }
        }
        ledger.addFunds(money, INCOME_NOVELS);
        literature[s].income = money;
        literature[s].train(
          SKILL_WRITING,
          math.max(5 - literature[s].getSkill(SKILL_WRITING), 2),
          99,
        );
      }
    }
  }

  Future<void> doActivitySellBrownies(
    List<Creature> brownies,
    Value<int> clearformess,
  ) async {
    for (int s = 0; s < brownies.length; s++) {
      // Check for police search
      int dodgelawroll = rng.draw(1 + 30 * laws[LAW_DRUGS] + 3);
      // Saved by street sense?
      if (dodgelawroll == 0) {
        dodgelawroll =
            brownies[s].skillCheck(SKILL_STREETSENSE, DIFFICULTY_AVERAGE)
            ? 1
            : 0;
      }
      if (dodgelawroll == 0 && laws[LAW_DRUGS] <= 0) {
        final ns = NewsStory();
        ns.type = NEWSSTORY_DRUGARREST;
        ns.loc = -1;
        newsStories.add(ns);
        siteStory = ns;
        criminalize(brownies[s], LAWFLAG_BROWNIES);
        await attemptArrest(
          brownies[s],
          "selling brownies",
          clearformess.value,
        );
        continue;
      }
      int money =
          brownies[s].skillRoll(SKILL_PERSUASION) +
          brownies[s].skillRoll(SKILL_BUSINESS) +
          brownies[s].skillRoll(SKILL_STREETSENSE);
      // more money when more illegal
      if (laws[LAW_DRUGS] == -2) {
        money *= 4;
      }
      if (laws[LAW_DRUGS] == -1) {
        money *= 2;
      }
      if (laws[LAW_DRUGS] == 1) {
        money ~/= 4;
      }
      if (laws[LAW_DRUGS] == 2) {
        money ~/= 8;
      }
      brownies[s].income = money;
      ledger.addFunds(money, INCOME_BROWNIES);
      // Make the sale
      brownies[s].train(
        SKILL_PERSUASION,
        math.max(4 - brownies[s].getSkill(SKILL_PERSUASION), 1),
        99,
      );
      // Know the streets
      brownies[s].train(
        SKILL_STREETSENSE,
        math.max(7 - brownies[s].getSkill(SKILL_STREETSENSE), 3),
        99,
      );
      // Manage your money
      brownies[s].train(
        SKILL_BUSINESS,
        math.max(10 - brownies[s].getSkill(SKILL_BUSINESS), 3),
        99,
      );
    }
  }

  Future<void> doActivityHacking(
    List<Creature> hack,
    Value<int> clearformess,
  ) async {
    if (hack.isNotEmpty) {
      final cc = <Creature>[];
      final web = <Creature>[];
      final ddos = <Creature>[];
      final truehack = <Creature>[];
      final movieodds = List<int>.filled(38, 0);
      int criminalcheck = 0;
      for (int i = 0; i < VIEWNUM; i++) {
        movieodds[i] = 0;
      }
      // First, do accounting to figure out who's doing what
      for (int h = 0; h < hack.length; h++) {
        switch (hack[h].activity.type) {
          case ACTIVITY_CCFRAUD:
            hack[h].train(SKILL_COMPUTERS, 2, 99);
            cc.add(hack[h]);
          case ACTIVITY_DOS_ATTACKS:
            hack[h].train(SKILL_COMPUTERS, 2, 99);
            web.add(hack[h]);
          case ACTIVITY_DOS_RACKET:
            hack[h].train(SKILL_COMPUTERS, 4, 99);
            ddos.add(hack[h]);
          case ACTIVITY_HACKING:
            hack[h].train(SKILL_COMPUTERS, 4, 99);
            truehack.add(hack[h]);
        }
      }
      final msg = FixedText.fromBytes([0], 200);
      // MAJOR HACKING
      int hackSkill = 0;
      for (int h = 0; h < truehack.length; h++) {
        hackSkill = hackSkill < truehack[h].skillRoll(SKILL_COMPUTERS)
            ? truehack[h].skillRoll(SKILL_COMPUTERS)
            : hackSkill;
      }
      if (DIFFICULTY_FORMIDABLE <= hackSkill + truehack.length - 1) {
        if (truehack.length > 1) {
          msg.setText("Your Hackers have ");
        } else {
          msg.setText(truehack[0].name.toString());
          msg.append(" has ");
        }
        int trackdif = 0;
        int juiceval = 0;
        int crime = 0;
        switch (rng.draw(12)) {
          case 0:
            {
              msg.append("pilfered files from a Corporate server.");
              final Item it = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CORPFILES")],
                1,
              );
              locations[hack[0].location].loot.add(it);
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              break;
            }
          case 1:
            msg.append("caused a scare by breaking into a CIA network.");
            trackdif = DIFFICULTY_HEROIC;
            crime = LAWFLAG_INFORMATION;
            juiceval = 25;
            changePublicOpinion(VIEW_INTELLIGENCE, 10, 0, 75);
            movieodds[VIEW_INTELLIGENCE] += trackdif;
          case 2:
            msg.append("sabotaged a genetics research company's network.");
            trackdif = DIFFICULTY_FORMIDABLE;
            crime = LAWFLAG_INFORMATION;
            juiceval = 10;
            changePublicOpinion(VIEW_GENETICS, 2, 0, 75);
            movieodds[VIEW_GENETICS] += trackdif ~/ 2;
            movieodds[VIEW_CORPORATECULTURE] += trackdif ~/ 4;
          case 3:
            {
              msg.append("intercepted internal media emails.");
              Item? it;
              if (rng.draw(2) != 0) {
                it = Loot(
                  this,
                  lootTypes[lootTypeIndex("LOOT_CABLENEWSFILES")],
                  1,
                );
              } else {
                it = Loot(
                  this,
                  lootTypes[lootTypeIndex("LOOT_AMRADIOFILES")],
                  1,
                );
              }
              locations[hack[0].location].loot.add(it);
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              break;
            }
          case 4:
            msg.append("broke into military networks leaving LCS slogans.");
            trackdif = DIFFICULTY_HEROIC;
            crime = LAWFLAG_INFORMATION;
            juiceval = 10;
            changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 5, 0, 75);
            movieodds[VIEW_MILITARY] += trackdif;
          case 5:
            {
              msg.append("uncovered information on dangerous research.");
              final Item it = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_RESEARCHFILES")],
                1,
              );
              locations[hack[0].location].loot.add(it);
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              break;
            }
          case 6:
            {
              msg.append("discovered evidence of judicial corruption.");
              final Item it = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_JUDGEFILES")],
                1,
              );
              locations[hack[0].location].loot.add(it);
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              break;
            }
          case 7:
            {
              msg.append("subverted a Conservative family forum.");
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              changePublicOpinion(VIEW_GAY, 2, 0, 75);
              changePublicOpinion(VIEW_WOMEN, 2, 0, 75);
              changePublicOpinion(VIEW_SEXUALFREEDOM, 2, 0, 75);
              movieodds[VIEW_GAY] += trackdif ~/ 2;
              movieodds[VIEW_WOMEN] += trackdif ~/ 2;
              movieodds[VIEW_SEXUALFREEDOM] += trackdif ~/ 2;
              break;
            }
          case 8:
            {
              msg.append("spread videos of racist police brutality.");
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              changePublicOpinion(VIEW_POLICEBEHAVIOR, 2, 0, 75);
              changePublicOpinion(VIEW_CIVILRIGHTS, 2, 0, 75);
              movieodds[VIEW_POLICEBEHAVIOR] += trackdif ~/ 2;
              movieodds[VIEW_CIVILRIGHTS] += trackdif ~/ 3;
              movieodds[VIEW_AMERINDIANS] += trackdif ~/ 4;
              break;
            }
          case 9:
            {
              msg.append("published emails revealing CEO tax evasion.");
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              changePublicOpinion(VIEW_CEOSALARY, 2, 0, 75);
              changePublicOpinion(VIEW_TAXES, 2, 0, 75);
              movieodds[VIEW_CEOSALARY] += trackdif ~/ 4;
              movieodds[VIEW_TAXES] += trackdif ~/ 2;
              break;
            }
          case 10:
            {
              msg.append("revealed huge political bias in INS processes.");
              trackdif = DIFFICULTY_FORMIDABLE;
              crime = LAWFLAG_INFORMATION;
              juiceval = 10;
              changePublicOpinion(VIEW_IMMIGRATION, 2, 0, 75);
              changePublicOpinion(VIEW_FREESPEECH, 2, 0, 75);
              movieodds[VIEW_IMMIGRATION] += trackdif;
              break;
            }
          case 11:
            {
              msg.append("published government research on mutant powers.");
              trackdif = DIFFICULTY_HEROIC;
              crime = LAWFLAG_INFORMATION;
              juiceval = 25;
              changePublicOpinion(VIEW_SUPERHUMANS, 10, 0, 75);
              changePublicOpinion(VIEW_GENETICS, 10, 0, 75);
              movieodds[VIEW_SUPERHUMANS] += 10;
              break;
            }
        }
        if (trackdif > hackSkill + rng.draw(5) - 2) {
          for (int h = 0; h < truehack.length; h++) {
            criminalize(hack[h], crime);
          }
          criminalcheck = 1;
        }
        // Award juice to the hacking team for a job well done
        for (int h = 0; h < truehack.length; h++) {
          addJuice(truehack[h], juiceval, 200);
        }
      } else if (DIFFICULTY_HARD <= hackSkill + truehack.length - 1) {
        final issue = rng.draw(VIEWNUM - 6);
        int crime = LAWFLAG_INFORMATION;
        const trackdif = DIFFICULTY_HEROIC;
        if (truehack.length > 1) {
          msg.setText("Your hackers have ");
        } else {
          msg.setText(truehack[0].name.toString());
          msg.append(" has ");
        }
        switch (rng.draw(4)) {
          case 0:
            msg.append("defaced");
            crime = LAWFLAG_INFORMATION;
          case 1:
            msg.append("knocked out");
            crime = LAWFLAG_COMMERCE;
          case 2:
            msg.append("threatened");
            crime = LAWFLAG_SPEECH;
          case 3:
            msg.append("hacked");
            crime = LAWFLAG_INFORMATION;
        }
        msg.append(" a ");
        switch (rng.draw(5)) {
          case 0:
            msg.append("corporate website");
            movieodds[VIEW_CORPORATECULTURE] += trackdif;
          case 1:
            msg.append("Conservative forum");
            movieodds[VIEW_AMRADIO] += trackdif ~/ 2;
          case 2:
            msg.append("Conservative blog");
            movieodds[VIEW_CABLENEWS] += trackdif ~/ 2;
          case 3:
            msg.append("news website");
            movieodds[VIEW_CABLENEWS] += trackdif;
          case 4:
            msg.append("government website");
            movieodds[VIEW_ELECTIONS] += trackdif ~/ 2;
        }
        msg.append(".");
        changePublicOpinion(issue, 1, 1, 100);
        movieodds[issue] += trackdif ~/ 4;
        if (trackdif > hackSkill + rng.draw(5) - 2) {
          for (int h = 0; h < truehack.length; h++) {
            criminalize(truehack[h], crime);
          }
          criminalcheck = 1;
        }
        // Award juice to the hacking team for a job well done
        for (int h = 0; h < truehack.length; h++) {
          addJuice(truehack[h], 5, 100);
        }
      }
      if (msg[0] != 0) {
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(msg, gameLog);
        gameLog.nextMessage();
        msg[0] = 0;
        await acknowledge(screen.text(8, 8));
      }
      // CREDIT CARD FRAUD
      for (int h = 0; h < cc.length; h++) {
        hackSkill = cc[h].skillRoll(SKILL_COMPUTERS);
        int difficulty = DIFFICULTY_CHALLENGING;
        if (difficulty <= hackSkill) {
          // time you pass a check against your hacking skill, where chance of
          // failure is one over the adjusted hackers' skill divided by four. Once
          // a check fails, no more money is gained. This check will be made
          // up to 20 times, at which point the loop breaks. The skill check
          // here doesn't take into account funding.
          int fundgain = rng.draw(101);
          while (difficulty < hackSkill) {
            fundgain += rng.draw(51);
            difficulty += 2;
          }
          ledger.addFunds(fundgain, INCOME_CCFRAUD);
          cc[h].income = (fundgain ~/ cc.length).toSigned(16);
          if (fundgain ~/ 25 > rng.draw(hackSkill + 1)) {
            criminalize(cc[h], LAWFLAG_CCFRAUD);
          }
        }
        if (msg[0] != 0) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(msg, gameLog);
          gameLog.nextMessage();
          msg[0] = 0;
          await acknowledge(screen.text(8, 8));
        }
      }
      for (int i = 0; i < VIEWNUM; i++) {
        int randomgenre = 0;
        if (rng.draw(3) != 0) {
          randomgenre = GENRE_SCIFI;
        } else if (rng.draw(2) != 0) {
          randomgenre = GENRE_SUPERHERO;
        } else {
          randomgenre = GENRE_ACTION;
        }
        if (criminalcheck != 0) {
          await checkMovieInspiration(
            movieodds[i],
            randomgenre,
            VIEW_LIBERALCRIMESQUAD,
            i,
            ALIGN_LIBERAL,
            INSPIRATION_HACKING,
            -1,
            1,
          );
        } else {
          await checkMovieInspiration(
            movieodds[i],
            randomgenre,
            VIEW_LIBERALCRIMESQUADPOS,
            i,
            ALIGN_ELITELIBERAL,
            INSPIRATION_HACKING,
            -1,
            1,
          );
        }
      }
    }
  }

  Future<void> doActivityGraffiti(
    List<Creature> graffiti,
    Value<int> clearformess,
  ) async {
    int s = 0;
    if (graffiti.isNotEmpty) {
      for (s = 0; s < graffiti.length; s++) {
        if (graffiti[s].isAnimal) {
          graffiti[s].activity.type = ACTIVITY_NONE;
          continue;
        }
        if (!graffiti[s].getWeapon().canGraffiti()) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(graffiti[s].name, gameLog);
          // Check base inventory for a spraycan
          bool foundone = false;
          for (int i = 0; i < locations[graffiti[s].base].loot.length; i++) {
            if (locations[graffiti[s].base].loot[i].isWeapon()) {
              final Weapon? w = locations[graffiti[s].base].loot[i] as Weapon?;
              if (w!.canGraffiti()) {
                addText(" grabbed a ", gameLog);
                addText(w.getName(), gameLog);
                addText(" from ", gameLog);
                addText(locations[graffiti[s].base].getName(0, false));
                addText(".", gameLog);
                await acknowledge(screen.text(8, 8));
                graffiti[s].giveWeapon(w, locations[graffiti[s].base].loot);
                if (locations[graffiti[s].base].loot[i].empty()) {
                  removeEntry(locations[graffiti[s].base].loot, i);
                }
                foundone = true;
                break;
              }
            }
          }
          if (!foundone && ledger.getFunds() >= 20) {
            ledger.subtractFunds(20, EXPENSE_SHOPPING);
            addText(" bought spraypaint for graffiti.", gameLog);
            await acknowledge(screen.text(8, 8));
            final spray = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_SPRAYCAN")],
              1,
            );
            graffiti[s].giveWeapon(spray, locations[graffiti[s].base].loot);
          } else if (!foundone) {
            addText(" needs a spraycan equipped to do graffiti.", gameLog);
            graffiti[s].activity.type = ACTIVITY_NONE;
            await acknowledge(screen.text(8, 8));
          }
          gameLog.nextMessage();
        }
        if (!graffiti[s].getWeapon().canGraffiti()) continue;
        int issue = VIEW_LIBERALCRIMESQUAD;
        int power = 1;
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        if (rng.draw(10) == 0 &&
            !graffiti[s].skillCheck(SKILL_STREETSENSE, DIFFICULTY_AVERAGE)) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(graffiti[s].name, gameLog);
          addText(" was spotted by the police", gameLog);
          criminalize(graffiti[s], LAWFLAG_VANDALISM);
          graffiti[s].train(SKILL_STREETSENSE, 20, 99);
          if (graffiti[s].activity.arg != -1) {
            addText(" while working on the mural!", gameLog);
            graffiti[s].activity.arg = -1;
          } else {
            addText(" while spraying an LCS tag!", gameLog);
          }
          gameLog.nextMessage();
          final ns = NewsStory();
          ns.type = NEWSSTORY_GRAFFITIARREST;
          ns.loc = -1;
          ns.positive = 0;
          newsStories.add(ns);
          siteStory = ns;
          await getKey();
          await attemptArrest(graffiti[s], null, clearformess.value);
        } else if (graffiti[s].activity.arg != -1) {
          power = 0;
          if (rng.draw(3) == 0) {
            issue = graffiti[s].activity.arg;
            power = graffiti[s].skillRoll(SKILL_ART) ~/ 3;
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(graffiti[s].name, gameLog);
            addText(" has completed a", gameLog);
            if (power > 3) {
              addText(" beautiful", gameLog);
            }
            addText(" mural about ", gameLog);
            addText(getView(issue, false), gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            graffiti[s].activity.arg = -1;
            addJuice(graffiti[s], power, power * 20);
            changePublicOpinion(issue, power, 1, 100);
            graffiti[s].train(
              SKILL_ART,
              10 - graffiti[s].getSkill(SKILL_ART) ~/ 2 < 1
                  ? 1
                  : 10 - graffiti[s].getSkill(SKILL_ART) ~/ 2,
              99,
            );
            await acknowledge(screen.text(8, 8));
            switch (rng.draw(4)) {
              case 0:
                await checkMovieInspiration(
                  power,
                  GENRE_DRAMA,
                  issue,
                  -1,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_GRAFFITI,
                  graffiti[s].id,
                  1,
                );
              case 1:
                await checkMovieInspiration(
                  power,
                  GENRE_NOIR,
                  issue,
                  -1,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_GRAFFITI,
                  graffiti[s].id,
                  1,
                );
              case 2:
                await checkMovieInspiration(
                  power,
                  GENRE_ROMANCE,
                  issue,
                  -1,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_GRAFFITI,
                  graffiti[s].id,
                  1,
                );
              case 3:
                await checkMovieInspiration(
                  power,
                  GENRE_SUPERHERO,
                  issue,
                  -1,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_GRAFFITI,
                  graffiti[s].id,
                  1,
                );
            }
          } else {
            power = 0;
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(graffiti[s].name, gameLog);
            addText(" works through the night on a large mural.", gameLog);
            gameLog.nextMessage();
            graffiti[s].train(
              SKILL_ART,
              10 - graffiti[s].getSkill(SKILL_ART) ~/ 2 < 1
                  ? 1
                  : 10 - graffiti[s].getSkill(SKILL_ART) ~/ 2,
              99,
            );
            await acknowledge(screen.text(8, 8));
          }
        } else if (rng.draw(
              30 - graffiti[s].getSkill(SKILL_ART) * 2 < 5
                  ? 5
                  : 30 - graffiti[s].getSkill(SKILL_ART) * 2,
            ) ==
            0) {
          issue = randomIssue(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(graffiti[s].name, gameLog);
          addText(" has begun work on a large mural about ", gameLog);
          addText(getView(issue, false), gameLog);
          addText(".", gameLog);
          gameLog.nextMessage();
          graffiti[s].activity.arg = issue;
          power = 0;
          graffiti[s].train(
            SKILL_ART,
            10 - graffiti[s].getSkill(SKILL_ART) ~/ 2 < 1
                ? 1
                : 10 - graffiti[s].getSkill(SKILL_ART) ~/ 2,
            99,
          );
          await acknowledge(screen.text(8, 8));
        }
        graffiti[s].train(
          SKILL_ART,
          4 - graffiti[s].getSkill(SKILL_ART) < 0
              ? 0
              : 4 - graffiti[s].getSkill(SKILL_ART),
          99,
        );
        if (issue == VIEW_LIBERALCRIMESQUAD) {
          changePublicOpinion(VIEW_LIBERALCRIMESQUAD, rng.draw(2), 0, 65);
          changePublicOpinion(
            VIEW_LIBERALCRIMESQUADPOS,
            rng.draw(8) == 0 ? 1 : 0,
            0,
            65,
          );
          publicInterest[issue] += power;
        } else {
          changePublicOpinion(VIEW_LIBERALCRIMESQUAD, rng.draw(2) + 1, 0, 85);
          changePublicOpinion(
            VIEW_LIBERALCRIMESQUADPOS,
            rng.draw(4) == 0 ? 1 : 0,
            0,
            65,
          );
          publicInterest[issue] += power;
          backgroundLiberalInfluence[issue] += power;
        }
      }
    }
  }

  Future<void> doActivityProstitution(
    List<Creature> prostitutes,
    Value<int> clearformess,
  ) async {
    for (int p = prostitutes.length - 1; p >= 0; p--) {
      // Business once every three days or so
      if (rng.draw(3) != 0) {
        continue;
      }
      int fundgain = 0;
      int caught = 0;
      // Skill determies how much money you get
      final performance = prostitutes[p].skillRoll(SKILL_SEDUCTION);
      if (performance > DIFFICULTY_HEROIC) {
        fundgain = rng.draw(201) + 200;
      } else {
        fundgain = rng.draw(10 * performance) + 10 * performance;
      }
      // Street sense check or deal with slimy people that reduce dignity and juice
      if (rng.draw(3) == 0 &&
          !prostitutes[p].skillCheck(SKILL_STREETSENSE, DIFFICULTY_AVERAGE)) {
        addJuice(prostitutes[p], -(rng.draw(3) == 0 ? 1 : 0), -20);
      }
      // Gain seduction and street sense
      prostitutes[p].train(
        SKILL_SEDUCTION,
        10 - prostitutes[p].getSkill(SKILL_SEDUCTION) < 0
            ? 0
            : 10 - prostitutes[p].getSkill(SKILL_SEDUCTION),
        99,
      );
      prostitutes[p].train(
        SKILL_STREETSENSE,
        10 - prostitutes[p].getSkill(SKILL_STREETSENSE) < 0
            ? 0
            : 10 - prostitutes[p].getSkill(SKILL_STREETSENSE),
        99,
      );
      if (rng.draw(50) == 0) {
        if (!prostitutes[p].skillCheck(SKILL_STREETSENSE, DIFFICULTY_AVERAGE)) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(prostitutes[p].name, gameLog);
          addText(" has been arrested in a prostitution sting.", gameLog);
          gameLog.nextMessage();
          addJuice(prostitutes[p], -7, -30);
          await getKey();
          caught = 1;
          removeSquadInfo(prostitutes[p]);
          prostitutes[p].carId = -1;
          prostitutes[p].location = findPoliceStationFor(prostitutes[p]);
          prostitutes[p].dropWeaponsAndClips(null);
          prostitutes[p].activity.type = ACTIVITY_NONE;
          criminalize(prostitutes[p], LAWFLAG_PROSTITUTION);
        } else {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(prostitutes[p].name, gameLog);
          addText(" was nearly caught in a prostitution sting.", gameLog);
          gameLog.nextMessage();
          addJuice(prostitutes[p], 5, 0);
          await acknowledge(screen.text(8, 8));
        }
      }
      if (caught == 0) {
        prostitutes[p].train(
          SKILL_STREETSENSE,
          5 - prostitutes[p].getSkill(SKILL_STREETSENSE) < 0
              ? 0
              : 5 - prostitutes[p].getSkill(SKILL_STREETSENSE),
          99,
        );
        ledger.addFunds(fundgain, INCOME_PROSTITUTION);
        prostitutes[p].income = fundgain;
      }
    }
  }

  Future<void> doActivityLearn(
    List<Creature> students,
    Value<int> clearformess,
  ) async {
    for (int s = students.length - 1; s >= 0; s--) {
      if (ledger.getFunds() < 60) {
        break;
      }
      ledger.subtractFunds(60, EXPENSE_TRAINING);
      final skill = <int>[-1, -1];
      final effectiveness = <int>[40, 40];
      switch (students[s].activity.type) {
        case ACTIVITY_STUDY_DEBATING:
          skill[0] = SKILL_PERSUASION;
        case ACTIVITY_STUDY_MARTIAL_ARTS:
          skill[0] = SKILL_HANDTOHAND;
        case ACTIVITY_STUDY_DRIVING:
          skill[0] = SKILL_DRIVING;
        case ACTIVITY_STUDY_PSYCHOLOGY:
          skill[0] = SKILL_PSYCHOLOGY;
        case ACTIVITY_STUDY_FIRST_AID:
          skill[0] = SKILL_FIRSTAID;
        case ACTIVITY_STUDY_LAW:
          skill[0] = SKILL_LAW;
        case ACTIVITY_STUDY_DISGUISE:
          skill[0] = SKILL_DISGUISE;
        case ACTIVITY_STUDY_SCIENCE:
          skill[0] = SKILL_SCIENCE;
        case ACTIVITY_STUDY_BUSINESS:
          skill[0] = SKILL_BUSINESS;
        case ACTIVITY_STUDY_GYMNASTICS:
          skill[0] = SKILL_DODGE;
        case ACTIVITY_STUDY_LOCKSMITHING:
          skill[0] = SKILL_SECURITY;
        case ACTIVITY_STUDY_MUSIC:
          skill[0] = SKILL_MUSIC;
        case ACTIVITY_STUDY_ART:
          skill[0] = SKILL_ART;
        case ACTIVITY_STUDY_TEACHING:
          skill[0] = SKILL_TEACHING;
        case ACTIVITY_STUDY_WRITING:
          skill[0] = SKILL_WRITING;
        case ACTIVITY_STUDY_COMPSCI:
          skill[0] = SKILL_COMPUTERS;
        case ACTIVITY_STUDY_WEAVING:
          skill[0] = SKILL_TAILORING;
        case ACTIVITY_STUDY_RELIGION:
          skill[0] = SKILL_RELIGION;
        case ACTIVITY_STUDY_FENCING:
          skill[0] = SKILL_SWORD;
        case ACTIVITY_STUDY_MAGIC:
          skill[0] = SKILL_MAGIC;
      }
      bool worthcontinuing = false;
      for (int i = 0; i < 2; i++) {
        if (skill[i] != -1) {
          effectiveness[i] ~/= students[s].getSkill(skill[i]) + 1;
          if (effectiveness[i] < 1) {
            effectiveness[i] = 1;
          }
          students[s].train(skill[i], effectiveness[i], 99);
          if (students[s].getSkill(skill[i]) <
              students[s].skillCap(skill[i], true)) {
            worthcontinuing = true;
          }
        }
      }
      if (!worthcontinuing) {
        students[s].activity.type = ACTIVITY_NONE;
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(students[s].name, gameLog);
        addText(" has learned as much as ", gameLog);
        addText(students[s].heshe(), gameLog);
        addText(" can.", gameLog);
        gameLog.nextMessage();
        await acknowledge(screen.text(8, 8));
      }
    }
  }

  Future<void> doActivityTrouble(
    List<Creature> trouble,
    Value<int> clearformess,
  ) async {
    if (trouble.isNotEmpty) {
      int juiceval = 0;
      int done = 0;
      int crime = 0;
      int issueid = -1;
      if (clearformess.value != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      if (trouble.length > 1) {
        addText("Your Activists have ", gameLog);
      } else {
        addText(trouble[0].name, gameLog);
        addText(" has ", gameLog);
      }
      int power = 0;
      for (int t = 0; t < trouble.length; t++) {
        power +=
            trouble[t].skillRoll(SKILL_PERSUASION) +
            trouble[t].skillRoll(SKILL_STREETSENSE);
      }
      int mod = 1;
      if (rng.draw(10) < power) {
        mod++;
      }
      if (rng.draw(20) < power) {
        mod++;
      }
      if (rng.draw(40) < power) {
        mod++;
      }
      if (rng.draw(60) < power) {
        mod++;
      }
      if (rng.draw(80) < power) {
        mod++;
      }
      if (rng.draw(100) < power) {
        mod++;
      }
      do {
        switch (rng.draw(11)) {
          case 0:
            addText("run around uptown splashing paint on fur coats!", gameLog);
            juiceval = 2;
            crime = LAWFLAG_ASSAULT;
            changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
            changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod >> 1, 0, 70);
            publicInterest[VIEW_ANIMALRESEARCH] += mod;
            backgroundLiberalInfluence[VIEW_ANIMALRESEARCH] += mod;
            crime = LAWFLAG_DISTURBANCE;
            done = 1;
            await checkMovieInspiration(
              mod,
              GENRE_MONSTER,
              VIEW_LIBERALCRIMESQUAD,
              VIEW_ANIMALRESEARCH,
              ALIGN_LIBERAL +
                  (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
              INSPIRATION_TROUBLE,
              -1,
              1,
            );
            issueid = VIEW_ANIMALRESEARCH;
          case 1:
            {
              if (laws[LAW_GAY] < 2) {
                addText(
                  "disrupted a traditional wedding at a church!",
                  gameLog,
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_GAY] += mod;
                backgroundLiberalInfluence[VIEW_GAY] += mod;
                juiceval = 2;
                crime = LAWFLAG_DISTURBANCE;
                done = 1;
                await checkMovieInspiration(
                  mod,
                  GENRE_COMEDY,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_GAY,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                issueid = VIEW_GAY;
              }
              break;
            }
          case 2:
            {
              if (laws[LAW_SEXUALFREEDOM] < 2) {
                addText(
                  "posted horrifying dead abortion doctor pictures downtown!",
                  gameLog,
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_SEXUALFREEDOM] += mod;
                backgroundLiberalInfluence[VIEW_SEXUALFREEDOM] += mod;
                issueid = VIEW_SEXUALFREEDOM;
                if (laws[LAW_FREESPEECH] == -2) {
                  juiceval = 2;
                  crime = LAWFLAG_SPEECH;
                  await checkMovieInspiration(
                    mod,
                    GENRE_HORROR,
                    VIEW_LIBERALCRIMESQUAD,
                    VIEW_SEXUALFREEDOM,
                    ALIGN_LIBERAL +
                        (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                    INSPIRATION_TROUBLE,
                    -1,
                    1,
                  );
                } else {
                  juiceval = 1;
                }
                await checkMovieInspiration(
                  mod ~/ 2,
                  GENRE_HORROR,
                  VIEW_SEXUALFREEDOM,
                  -1,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                done = 1;
              }
              break;
            }
          case 3:
            {
              if (laws[LAW_POLICEBEHAVIOR] < 2) {
                addText(
                  "gone downtown and reenacted a police beating!",
                  gameLog,
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_POLICEBEHAVIOR] += mod;
                backgroundLiberalInfluence[VIEW_POLICEBEHAVIOR] += mod;
                issueid = VIEW_POLICEBEHAVIOR;
                juiceval = 2;
                crime = LAWFLAG_DISTURBANCE;
                done = 1;
                await checkMovieInspiration(
                  mod,
                  GENRE_NOIR,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_POLICEBEHAVIOR,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
              }
              break;
            }
          case 4:
            {
              if (laws[LAW_NUCLEARPOWER] < 2) {
                if (trouble.length > 1) {
                  addText(
                    "dressed up and pretended to be radioactive mutants!",
                    gameLog,
                  );
                } else {
                  addText(
                    "dressed up and pretended to be a radioactive mutant!",
                    gameLog,
                  );
                }
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_NUCLEARPOWER] += mod;
                backgroundLiberalInfluence[VIEW_NUCLEARPOWER] += mod;
                issueid = VIEW_NUCLEARPOWER;
                juiceval = 2;
                crime = LAWFLAG_DISTURBANCE;
                done = 1;
                await checkMovieInspiration(
                  mod,
                  GENRE_HORROR,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_NUCLEARPOWER,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                await checkMovieInspiration(
                  mod,
                  GENRE_SCIFI,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_NUCLEARPOWER,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                await checkMovieInspiration(
                  mod ~/ 2,
                  GENRE_SUPERHERO,
                  VIEW_NUCLEARPOWER,
                  -1,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
              }
              break;
            }
          case 5:
            {
              if (laws[LAW_POLLUTION] < 2) {
                addText(
                  "squirted business people with fake polluted water!",
                  gameLog,
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_POLLUTION] += mod;
                backgroundLiberalInfluence[VIEW_POLLUTION] += mod;
                issueid = VIEW_POLLUTION;
                juiceval = 2;
                crime = LAWFLAG_DISTURBANCE;
                done = 1;
                await checkMovieInspiration(
                  mod,
                  GENRE_DISASTER,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_POLLUTION,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
              }
              break;
            }
          case 6:
            {
              if (laws[LAW_DEATHPENALTY] < 2) {
                addText(
                  "distributed fliers graphically illustrating executions!",
                  gameLog,
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
                publicInterest[VIEW_DEATHPENALTY] += mod;
                backgroundLiberalInfluence[VIEW_DEATHPENALTY] += mod;
                issueid = VIEW_DEATHPENALTY;
                if (laws[LAW_FREESPEECH] == -2) {
                  juiceval = 2;
                  crime = LAWFLAG_SPEECH;
                  await checkMovieInspiration(
                    mod,
                    GENRE_HORROR,
                    VIEW_LIBERALCRIMESQUAD,
                    VIEW_DEATHPENALTY,
                    ALIGN_LIBERAL +
                        (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                    INSPIRATION_TROUBLE,
                    -1,
                    1,
                  );
                } else {
                  juiceval = 1;
                }
                await checkMovieInspiration(
                  mod ~/ 2,
                  GENRE_DRAMA,
                  VIEW_DEATHPENALTY,
                  -1,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                done = 1;
              }
              break;
            }
          case 7:
            {
              addText(
                "distributed fliers graphically illustrating CIA torture!",
                gameLog,
              );
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
              changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
              publicInterest[VIEW_TORTURE] += mod;
              backgroundLiberalInfluence[VIEW_TORTURE] += mod;
              issueid = VIEW_TORTURE;
              if (laws[LAW_FREESPEECH] == -2) {
                juiceval = 2;
                crime = LAWFLAG_SPEECH;
                await checkMovieInspiration(
                  mod,
                  GENRE_SPY,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_TORTURE,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
                await checkMovieInspiration(
                  mod,
                  GENRE_HORROR,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_TORTURE,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
              } else {
                juiceval = 1;
              }
              await checkMovieInspiration(
                mod ~/ 2,
                GENRE_SPY,
                VIEW_TORTURE,
                -1,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              await checkMovieInspiration(
                mod ~/ 2,
                GENRE_HORROR,
                VIEW_TORTURE,
                -1,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              done = 1;
              break;
            }
          case 8:
            {
              addText(
                "burned a corporate symbol and denounced capitalism!",
                gameLog,
              );
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
              changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
              publicInterest[VIEW_CORPORATECULTURE] += mod;
              backgroundLiberalInfluence[VIEW_CORPORATECULTURE] += mod;
              issueid = VIEW_CORPORATECULTURE;
              if (laws[LAW_CORPORATE] == -2) {
                juiceval = 2;
                crime = LAWFLAG_BURNFLAG;
                await checkMovieInspiration(
                  mod,
                  GENRE_SCIFI,
                  VIEW_LIBERALCRIMESQUAD,
                  VIEW_CORPORATECULTURE,
                  ALIGN_LIBERAL +
                      (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                  INSPIRATION_TROUBLE,
                  -1,
                  1,
                );
              } else {
                juiceval = 1;
              }
              done = 1;
              await checkMovieInspiration(
                mod ~/ 2,
                GENRE_SCIFI,
                VIEW_CORPORATECULTURE,
                -1,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              break;
            }
          case 9:
            {
              addText(
                "set up a mock sweatshop in the middle of the mall!",
                gameLog,
              );
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
              changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
              publicInterest[VIEW_SWEATSHOPS] += mod;
              backgroundLiberalInfluence[VIEW_SWEATSHOPS] += mod;
              issueid = VIEW_SWEATSHOPS;
              juiceval += 1;
              done = 1;
              await checkMovieInspiration(
                mod ~/ 2,
                GENRE_DRAMA,
                VIEW_LIBERALCRIMESQUAD,
                VIEW_SWEATSHOPS,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              break;
            }
          case 10:
            {
              if (laws[LAW_SUPERHUMANS].abs() < 2) {
                addText(
                  "sold comic books about superheroes fighting Conservative evil!",
                );
              } else {
                addText("sold newspapers about real superheroes!");
              }
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, mod, 1, 100);
              changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, mod, 0, 70);
              publicInterest[VIEW_SUPERHUMANS] += mod;
              backgroundLiberalInfluence[VIEW_SUPERHUMANS] += mod;
              issueid = VIEW_SUPERHUMANS;
              if (laws[LAW_FREESPEECH] == -2) {
                juiceval = 2;
                crime = LAWFLAG_SPEECH;
              } else {
                juiceval = 1;
              }
              done = 1;
              await checkMovieInspiration(
                mod * juiceval ~/ 2,
                GENRE_SUPERHERO,
                VIEW_LIBERALCRIMESQUAD,
                VIEW_SUPERHUMANS,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              await checkMovieInspiration(
                mod * juiceval ~/ 4,
                GENRE_SUPERHERO,
                VIEW_SUPERHUMANS,
                -1,
                ALIGN_LIBERAL +
                    (attitude[VIEW_LIBERALCRIMESQUADPOS] > 50 ? 1 : 0),
                INSPIRATION_TROUBLE,
                -1,
                1,
              );
              break;
            }
        }
      } while (done == 0);
      gameLog.nextMessage();
      if (MonthWait.current == null) await getKey();
      if (crime != 0) {
        for (int t = 0; t < trouble.length; t++) {
          if (rng.draw(30) == 0 &&
              !trouble[t].skillCheck(SKILL_STREETSENSE, DIFFICULTY_AVERAGE)) {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            if (rng.draw(4) == 0) {
              final ns = NewsStory();
              ns.type = NEWSSTORY_WANTEDARREST;
              ns.loc = -1;
              ns.positive = 0;
              newsStories.add(ns);
              siteStory = ns;
              await attemptArrest(
                trouble[t],
                "causing trouble",
                clearformess.value,
              );
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(trouble[t].name, gameLog);
              MonthWait.current?.stop('A member was attacked.');
          addText(" is cornered by a mob of angry rednecks.", gameLog);
              gameLog.nextMessage();
              await getKey();
              bool wonfight = false;
              if (trouble[t].getWeapon().isThreatening()) {
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText(trouble[t].name, gameLog);
                addText(" brandishes the ", gameLog);
                addText(trouble[t].getWeapon().getName(), gameLog);
                addText("!", gameLog);
                gameLog.nextMessage();
                await getKey();
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText("The mob scatters!", gameLog);
                gameLog.nextMessage();
                await getKey();
                addJuice(trouble[t], 5, 20);
                wonfight = true;
              } else {
                for (int count = 0; count <= rng.draw(5) + 2; count++) {
                  if (clearformess.value != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  if (trouble[t].skillRoll(SKILL_HANDTOHAND) >
                      rng.draw(6) + count) {
                    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
                    move(8, 1);
                    addText(trouble[t].name, gameLog);
                    switch (rng.draw(8)) {
                      case 0:
                        addText(
                          " breaks the arm of the nearest person!",
                          gameLog,
                        );
                      case 1:
                        addText(" knees a guy in the balls!", gameLog);
                      case 2:
                        addText(
                          " knocks one out with a fist to the face!",
                          gameLog,
                        );
                      case 3:
                        addText(" bites some hick's ear off!", gameLog);
                      case 4:
                        addText(" smashes one of them in the jaw!", gameLog);
                      case 5:
                        addText(" shakes off a grab from behind!", gameLog);
                      case 6:
                        addText(" yells the slogan!", gameLog);
                      case 7:
                        addText(
                          " knocks two of their heads together!",
                          gameLog,
                        );
                    }
                    gameLog.nextMessage();
                    await getKey();
                    wonfight = true;
                  } else {
                    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                    move(8, 1);
                    addText(trouble[t].name, gameLog);
                    switch (rng.draw(8)) {
                      case 0:
                        addText(
                          " is held down and kicked by three guys!",
                          gameLog,
                        );
                      case 1:
                        addText(" gets pummeled!", gameLog);
                      case 2:
                        addText(" gets hit by a sharp rock!", gameLog);
                      case 3:
                        addText(" is thrown against the sidewalk!", gameLog);
                      case 4:
                        addText(
                          " is bashed in the face with a shovel!",
                          gameLog,
                        );
                      case 5:
                        addText(" is forced into a headlock!", gameLog);
                      case 6:
                        addText(" crumples under a flurry of blows!", gameLog);
                      case 7:
                        addText(" is hit in the chest with a pipe!", gameLog);
                    }
                    gameLog.nextMessage();
                    await getKey();
                    count++;
                    wonfight = false;
                  }
                }
                if (wonfight) {
                  if (clearformess.value != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                  move(8, 1);
                  addText(trouble[t].name, gameLog);
                  addText(" beat the ", gameLog);
                  if (laws[LAW_FREESPEECH] == -2) {
                    addText("[tar]", gameLog);
                  } else {
                    addText("shit", gameLog);
                  }
                  addText(" out of everyone who got close!", gameLog);
                  gameLog.nextMessage();
                  await getKey();
                  addJuice(trouble[t], 30, 300);
                  if (trouble[t].blood > 70) {
                    trouble[t].blood = 70;
                  }
                  await checkMovieInspiration(
                    5,
                    GENRE_ACTION,
                    VIEW_LIBERALCRIMESQUAD,
                    issueid,
                    ALIGN_ELITELIBERAL,
                    INSPIRATION_TROUBLEFIGHT,
                    trouble[t].id,
                    1,
                  );
                  await checkMovieInspiration(
                    5,
                    GENRE_MARTIALARTS,
                    VIEW_LIBERALCRIMESQUAD,
                    issueid,
                    ALIGN_ELITELIBERAL,
                    INSPIRATION_TROUBLEFIGHT,
                    trouble[t].id,
                    1,
                  );
                  await checkMovieInspiration(
                    5,
                    GENRE_NOIR,
                    VIEW_LIBERALCRIMESQUAD,
                    issueid,
                    ALIGN_ELITELIBERAL,
                    INSPIRATION_TROUBLEFIGHT,
                    trouble[t].id,
                    1,
                  );
                }
              }
              if (!wonfight) {
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_RED, COLOR_BLACK, true, false);
                move(8, 1);
                addText(trouble[t].name, gameLog);
                addText(
                  " is severely beaten before the mob is broken up.",
                  gameLog,
                );
                gameLog.nextMessage();
                trouble[t].activity.type = ACTIVITY_CLINIC;
                await getKey();
                addJuice(trouble[t], -10, -50);
                if (trouble[t].blood > 10) {
                  trouble[t].blood = 10;
                }
                await checkMovieInspiration(
                  10,
                  GENRE_ACTION,
                  VIEW_LIBERALCRIMESQUAD,
                  issueid,
                  ALIGN_CONSERVATIVE,
                  INSPIRATION_TROUBLEFIGHT,
                  trouble[t].id,
                  1,
                );
                await checkMovieInspiration(
                  10,
                  GENRE_MARTIALARTS,
                  VIEW_LIBERALCRIMESQUAD,
                  issueid,
                  ALIGN_CONSERVATIVE,
                  INSPIRATION_TROUBLEFIGHT,
                  trouble[t].id,
                  1,
                );
                await checkMovieInspiration(
                  10,
                  GENRE_NOIR,
                  VIEW_LIBERALCRIMESQUAD,
                  issueid,
                  ALIGN_CONSERVATIVE,
                  INSPIRATION_TROUBLEFIGHT,
                  trouble[t].id,
                  1,
                );
                if (rng.draw(5) == 0) {
                  if (clearformess.value != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  switch (rng.draw(10)) {
                    case 0:
                      if (trouble[t].special[SPECIALWOUND_LOWERSPINE] == 1) {
                        move(8, 1);
                        addText(trouble[t].name, gameLog);
                        addText("'s lower spine has been broken!", gameLog);
                        gameLog.nextMessage();
                        trouble[t].special[SPECIALWOUND_LOWERSPINE] = 0;
                        await getKey();
                      }
                    case 1:
                      if (trouble[t].special[SPECIALWOUND_UPPERSPINE] == 1) {
                        move(8, 1);
                        addText(trouble[t].name, gameLog);
                        addText("'s upper spine has been broken!", gameLog);
                        gameLog.nextMessage();
                        trouble[t].special[SPECIALWOUND_UPPERSPINE] = 0;
                        await getKey();
                      }
                    case 2:
                      if (trouble[t].special[SPECIALWOUND_NECK] == 1) {
                        move(8, 1);
                        addText(trouble[t].name, gameLog);
                        addText("'s neck has been broken!", gameLog);
                        gameLog.nextMessage();
                        trouble[t].special[SPECIALWOUND_NECK] = 0;
                        await getKey();
                      }
                    case 3:
                      if (trouble[t].special[SPECIALWOUND_TEETH] > 0) {
                        move(8, 1);
                        addText(trouble[t].name);
                        if (trouble[t].special[SPECIALWOUND_TEETH] > 1) {
                          addText(
                            "'s teeth have been smashed out on the curb.",
                            gameLog,
                          );
                        } else {
                          addText(
                            "'s tooth has been pulled out with pliers!",
                            gameLog,
                          );
                        }
                        gameLog.nextMessage();
                        trouble[t].special[SPECIALWOUND_TEETH] = 0;
                        await getKey();
                      }
                    default:
                      {
                        if (trouble[t].special[SPECIALWOUND_RIBS] > 0) {
                          int ribminus = rng.draw(RIBNUM) + 1;
                          if (ribminus >
                              trouble[t].special[SPECIALWOUND_RIBS]) {
                            ribminus = trouble[t].special[SPECIALWOUND_RIBS];
                          }
                          move(8, 1);
                          if (ribminus > 1) {
                            if (ribminus ==
                                trouble[t].special[SPECIALWOUND_RIBS]) {
                              addText("All ", gameLog);
                            }
                            addText(ribminus, gameLog);
                            addText(" of ", gameLog);
                            addText(trouble[t].name, gameLog);
                            addText("'s ribs are ", gameLog);
                          } else if (trouble[t].special[SPECIALWOUND_RIBS] >
                              1) {
                            addText("One of ", gameLog);
                            addText(trouble[t].name, gameLog);
                            addText("'s rib is ", gameLog);
                          } else {
                            addText(trouble[t].name);
                            addText("'s last unbroken rib is ", gameLog);
                          }
                          addText("broken!", gameLog);
                          gameLog.nextMessage();
                          await getKey();
                          trouble[t].special[SPECIALWOUND_RIBS] -= ribminus;
                        }
                        break;
                      }
                  }
                }
              }
            }
          }
        }
      }
      for (int h = 0; h < trouble.length; h++) {
        addJuice(trouble[h], juiceval, 40);
      }
      backgroundLiberalInfluence[VIEW_LIBERALCRIMESQUAD] += mod ~/ 3;
    }
  }

  void doActivityTeach(List<Creature> teachers, Value<int> clearformess) {
    for (int t = 0; t < teachers.length; t++) {
      final skillarray = List<int>.filled(34, 0);
      int cost = 0;
      int students = 0;
      // Build a list of skills to train and determine the cost for running
      // a class depending on what the teacher is teaching
      switch (teachers[t].activity.type) {
        case ACTIVITY_TEACH_POLITICS:
          cost = 2;
          skillarray[0] = SKILL_LAW;
          skillarray[1] = SKILL_PERSUASION;
          skillarray[2] = SKILL_WRITING;
          skillarray[3] = SKILL_RELIGION;
          skillarray[4] = SKILL_BUSINESS;
          skillarray[5] = SKILL_SCIENCE;
          skillarray[6] = SKILL_STREETSENSE;
          skillarray[7] = SKILL_MUSIC;
          skillarray[8] = SKILL_ART;
          skillarray[9] = -1;
        case ACTIVITY_TEACH_COVERT:
          cost = 6;
          skillarray[0] = SKILL_SECURITY;
          skillarray[1] = SKILL_COMPUTERS;
          skillarray[2] = SKILL_DISGUISE;
          skillarray[3] = SKILL_TAILORING;
          skillarray[4] = SKILL_STEALTH;
          skillarray[5] = SKILL_SEDUCTION;
          skillarray[6] = SKILL_PSYCHOLOGY;
          skillarray[7] = SKILL_DRIVING;
          skillarray[8] = -1;
        case ACTIVITY_TEACH_FIGHTING:
          cost = 10;
          skillarray[0] = SKILL_KNIFE;
          skillarray[1] = SKILL_SWORD;
          skillarray[2] = SKILL_CLUB;
          skillarray[3] = SKILL_PISTOL;
          skillarray[4] = SKILL_RIFLE;
          skillarray[5] = SKILL_SHOTGUN;
          skillarray[6] = SKILL_HEAVYWEAPONS;
          skillarray[7] = SKILL_AXE;
          skillarray[8] = SKILL_SMG;
          skillarray[9] = SKILL_THROWING;
          skillarray[10] = SKILL_HANDTOHAND;
          skillarray[11] = SKILL_DODGE;
          skillarray[12] = SKILL_FIRSTAID;
          skillarray[13] = SKILL_BATTLESUIT;
          skillarray[14] = SKILL_MAGIC;
          skillarray[15] = -1;
      }
      // Count potential students for this teacher to get an idea of efficiency
      for (int p = 0; p < pool.length; p++) {
        // If they're at the location
        if (pool[p].location == teachers[t].location &&
            pool[p].align == ALIGN_LIBERAL &&
            pool[p].alive) {
          // Step through the array of skills to train
          for (int i = 0; i < SKILLNUM; i++) {
            // If no more skills to train, stop
            if (skillarray[i] == -1) {
              break;
            }
            // Otherwise, if the student has less skill than the teacher, train the student
            // proportional to the difference in skill between teacher and student times the
            // teacher's ability at teaching
            if (pool[p].getSkill(skillarray[i]) <
                    teachers[t].getSkill(skillarray[i]) - 1 &&
                pool[p].getSkill(skillarray[i]) <
                    teachers[t].getSkill(SKILL_TEACHING) + 2 &&
                pool[p].getSkill(skillarray[i]) <
                    pool[p].skillCap(skillarray[i], true)) {
              students++;
            }
          }
        }
      }
      // Check funds.
      if (ledger.getFunds() < math.min(students, 10) * cost) {
        continue;
      }
      // Walk through and train people
      for (int p = 0; p < pool.length; p++) {
        // If they're at the location
        if (pool[p].location == teachers[t].location &&
            pool[p].align == ALIGN_LIBERAL &&
            pool[p].alive) {
          // Step through the array of skills to train
          for (int i = 0; i < SKILLNUM; i++) {
            // If no more skills to train, stop
            if (skillarray[i] == -1) {
              break;
            }
            // Otherwise, if the student has less skill than the teacher, train the student
            // proportional to the difference in skill between teacher and student times the
            // teacher's ability at teaching
            if (pool[p].getSkill(skillarray[i]) <
                    teachers[t].getSkill(skillarray[i]) - 1 &&
                pool[p].getSkill(skillarray[i]) <
                    teachers[t].getSkill(SKILL_TEACHING) + 2 &&
                pool[p].getSkill(skillarray[i]) <
                    pool[p].skillCap(skillarray[i], true)) {
              // Teach based on teacher's skill in the topic plus skill in teaching, minus
              // student's skill in the topic
              int teach =
                  teachers[t].getSkill(skillarray[i]) +
                  teachers[t].getSkill(SKILL_TEACHING) -
                  pool[p].getSkill(skillarray[i]);
              // at ten students, cost no longer goes up, but effectiveness goes down.
              if (students > 10) {
                teach = (teach * 30 ~/ students + teach) ~/ 4;
              }
              if (teach < 1) {
                teach = 1;
              }
              // Cap at 10 points per day
              if (teach > 10) {
                teach = 10;
              }
              pool[p].train(skillarray[i], teach, 99);
            }
          }
        }
      }
      ledger.subtractFunds(cost * math.min(students, 10), EXPENSE_TRAINING);
      teachers[t].train(SKILL_TEACHING, math.min(students, 10), 99);
    }
  }

  Future<void> doActivityBury(
    List<Creature> bury,
    Value<int> clearformess,
  ) async {
    if (bury.isNotEmpty) {
      for (int p = pool.length - 1; p >= 0; p--) {
        if (pool[p].alive) {
          continue;
        }
        bool arrestAttempted = false;
        // MAKE BASE LOOT
        makeLoot(pool[p], locations[bury[0].base].loot);
        for (int b = 0; b < bury.length; b++) {
          if (!arrestAttempted &&
              !bury[b].skillCheck(SKILL_STREETSENSE, DIFFICULTY_EASY)) {
            arrestAttempted = true;
            final ns = NewsStory();
            ns.type = NEWSSTORY_BURIALARREST;
            ns.loc = -1;
            newsStories.add(ns);
            siteStory = ns;
            criminalize(bury[b], LAWFLAG_BURIAL);
            final str = FixedText.fromString("burying ");
            str.append(pool[p].name.toString());
            str.append("'s body");
            await attemptArrest(bury[b], str.toString(), clearformess.value);
            // If a liberal is spotted they should not do more burials.
            bury.removeAt(b--);
            break;
          }
        }
        // BURY (even if interrupted)
        removeEntry(pool, p);
        if (bury.isEmpty) {
          break;
        }
      }
    }
  }

  Future<void> doActivityAthletics(
    List<Creature> athletic,
    Value<int> clearformess,
  ) async {
    int i = 0;
    if (athletic.isNotEmpty) {
      int juicebase = 0;
      int juicemult = 1;
      int crime = -1;
      int power = 0;
      int mod = 0;
      int sport = 0;
      int policeprob = 0;
      int gangprob = 0;
      if (clearformess.value != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      if (athletic.length > 1) {
        addText("Your Athletes have ", gameLog);
      } else {
        addText(athletic[0].name, gameLog);
        addText(" has ", gameLog);
      }
      // Select the sport
      sport = rng.draw(11);
      if (laws[LAW_PRISONS] + laws[LAW_DRUGS] <= -2) {
        juicemult++;
      }
      if (laws[LAW_WOMEN] == -2) {
        juicemult++;
      }
      // Determine the attributes/skills needed to do well in this sport, then create the modifier
      for (i = 0; i < athletic.length; i++) {
        switch (sport) {
          case 3:
            power =
                (athletic[i].skillRoll(SKILL_SEDUCTION) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEALTH) +
                    athletic[i].attributeRoll(ATTRIBUTE_AGILITY)) ~/
                3;
            athletic[i].train(
              SKILL_SEDUCTION,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_HEALTH) ~/ 4),
              99,
            );
          case 6:
            power =
                (athletic[i].skillRoll(SKILL_DODGE) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEALTH) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEART)) ~/
                3;
            athletic[i].train(
              SKILL_DODGE,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_AGILITY) ~/ 6),
              99,
            );
          case 8:
            power =
                (athletic[i].skillRoll(SKILL_SCIENCE) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEALTH) +
                    athletic[i].attributeRoll(ATTRIBUTE_AGILITY)) ~/
                3;
            athletic[i].train(
              SKILL_SCIENCE,
              1 + rng.draw(athletic[i].skillRoll(SKILL_HANDTOHAND) ~/ 4),
              99,
            );
            athletic[i].train(
              SKILL_HANDTOHAND,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_HEALTH) ~/ 6),
              99,
            );
          case 9:
            power =
                (athletic[i].skillRoll(SKILL_RIFLE) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEALTH) +
                    athletic[i].attributeRoll(ATTRIBUTE_AGILITY)) ~/
                3;
            athletic[i].train(
              SKILL_PISTOL,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_AGILITY) ~/ 6),
              99,
            );
            athletic[i].train(
              SKILL_RIFLE,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_HEALTH) ~/ 6),
              99,
            );
          default:
            power =
                (athletic[i].skillRoll(SKILL_DODGE) +
                    athletic[i].attributeRoll(ATTRIBUTE_HEALTH)) ~/
                2;
            athletic[i].train(
              SKILL_DODGE,
              1 + rng.draw(athletic[i].skillRoll(SKILL_HANDTOHAND) ~/ 4),
              99,
            );
            athletic[i].train(
              SKILL_HANDTOHAND,
              1 + rng.draw(athletic[i].attributeRoll(ATTRIBUTE_HEALTH) ~/ 6),
              99,
            );
        }
        if (power >= DIFFICULTY_AVERAGE) {
          if (athletic[i].genderConservative == GENDER_FEMALE) {
            mod += 1 + (power - DIFFICULTY_CHALLENGING) ~/ 2 + juicemult;
          } else {
            mod += 1 + (power - DIFFICULTY_CHALLENGING) ~/ 2;
          }
        }
      }
      // Athletics is always modified
      publicInterest[VIEW_ATHLETICS] += mod;
      backgroundLiberalInfluence[VIEW_ATHLETICS] += mod;
      // As is something else, depending on what you did
      switch (sport) {
        case 0:
        case 1:
        case 2:
          addText("gone running in the park wearing tee-shirts ", gameLog);
          crime = LAWFLAG_SPEECH;
          juicebase = 1;
          switch (rng.draw(8)) {
            case 0:
              addText("with rainbows symbolizing racial diversity!", gameLog);
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_CIVILRIGHTS] += mod;
              backgroundLiberalInfluence[VIEW_CIVILRIGHTS] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_DRAMA,
                VIEW_ATHLETICS,
                VIEW_CIVILRIGHTS,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
            case 1:
              addText(
                "showing pictures of non-exploitative, Liberal food items!",
                gameLog,
              );
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_FOOD] += mod;
              backgroundLiberalInfluence[VIEW_FOOD] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_DRAMA,
                VIEW_ATHLETICS,
                VIEW_FOOD,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
            case 2:
              addText(
                "showing solidarity by wearing \"traditionally gay\" colors!",
                gameLog,
              );
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_GAY] += mod;
              backgroundLiberalInfluence[VIEW_GAY] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_DRAMA,
                VIEW_ATHLETICS,
                VIEW_GAY,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
            case 3:
              addText("bearing flags of many different countries!", gameLog);
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_PATRIOTISM] += mod;
              backgroundLiberalInfluence[VIEW_PATRIOTISM] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_WAR,
                VIEW_ATHLETICS,
                VIEW_PATRIOTISM,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
              crime = LAWFLAG_BURNFLAG;
              juicebase = 2;
            case 4:
              addText(
                "with pictures of chromosomes, saying \"Nature made me what I am, not some lab!\"",
                gameLog,
              );
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_GENETICS] += mod;
              backgroundLiberalInfluence[VIEW_GENETICS] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_SUPERHERO,
                VIEW_ATHLETICS,
                VIEW_GENETICS,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
            case 5:
              addText("saying \"Breathing is fun! Don't hide the sun!\"");
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_POLLUTION] += mod;
              backgroundLiberalInfluence[VIEW_POLLUTION] += mod;
              await checkMovieInspiration(
                mod,
                GENRE_DISASTER,
                VIEW_ATHLETICS,
                VIEW_POLLUTION,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
            case 6:
              addText(
                "inscribed with \"We're sexy 'cause we're healthy, not because we're wealthy!\"",
                gameLog,
              );
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              if (laws[LAW_SEXUALFREEDOM] > laws[LAW_CORPORATE]) {
                publicInterest[VIEW_CORPORATECULTURE] += mod;
                backgroundLiberalInfluence[VIEW_CORPORATECULTURE] += mod;
                await checkMovieInspiration(
                  mod,
                  GENRE_MARTIALARTS,
                  VIEW_ATHLETICS,
                  VIEW_CORPORATECULTURE,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_ATHLETICS,
                  -1,
                  1,
                );
              } else {
                publicInterest[VIEW_SEXUALFREEDOM] += mod;
                backgroundLiberalInfluence[VIEW_SEXUALFREEDOM] += mod;
                await checkMovieInspiration(
                  mod,
                  GENRE_MARTIALARTS,
                  VIEW_ATHLETICS,
                  VIEW_SEXUALFREEDOM,
                  ALIGN_LIBERAL,
                  INSPIRATION_ATHLETICS,
                  -1,
                  1,
                );
              }
            case 7:
              addText("proudly declaring ", gameLog);
              addText(slogan, gameLog);
              gameLog.nextMessage();
              if (MonthWait.current == null) await getKey();
              publicInterest[VIEW_LIBERALCRIMESQUAD] += mod;
              backgroundLiberalInfluence[VIEW_LIBERALCRIMESQUAD] += mod;
              await checkMovieInspiration(
                mod ~/ 2,
                GENRE_SUPERHERO,
                VIEW_ATHLETICS,
                VIEW_LIBERALCRIMESQUAD,
                ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
              if (lcsCherryBusted != 0) {
                crime = LAWFLAG_RACKETEERING;
                juicebase = 2;
                await checkMovieInspiration(
                  mod,
                  GENRE_NOIR,
                  VIEW_ATHLETICS,
                  VIEW_LIBERALCRIMESQUAD,
                  ALIGN_ELITELIBERAL,
                  INSPIRATION_ATHLETICS,
                  -1,
                  1,
                );
              }
          }
        case 3:
          addText(
            "gone running in the park in sexy athletic clothing!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_ATHLETICS;
          publicInterest[VIEW_SEXUALFREEDOM] += mod;
          backgroundLiberalInfluence[VIEW_SEXUALFREEDOM] += mod;
          await checkMovieInspiration(
            mod,
            GENRE_PORNOGRAPHY,
            VIEW_ATHLETICS,
            VIEW_SEXUALFREEDOM,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
          if (laws[LAW_SEXUALFREEDOM] < 0) {
            juicebase = 2;
          } else {
            juicebase = 1;
          }
          for (i = 0; i < athletic.length; i++) {
            if (athletic[i].genderConservative == GENDER_FEMALE) {
              publicInterest[VIEW_WOMEN] += mod;
              backgroundLiberalInfluence[VIEW_WOMEN] += mod;
              await checkMovieInspiration(
                athletic[i].getAttribute(ATTRIBUTE_HEALTH, true) ~/ 5,
                GENRE_PORNOGRAPHY,
                VIEW_WOMEN,
                VIEW_SEXUALFREEDOM,
                (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
                INSPIRATION_ATHLETICS,
                -1,
                1,
              );
              break;
            }
          }
        case 4:
          addText(
            "held a race, the looser of which was \"executed\" (with a squirt gun) at the end!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_ATHLETICS;
          publicInterest[VIEW_DEATHPENALTY] += mod;
          backgroundLiberalInfluence[VIEW_DEATHPENALTY] += mod;
          await checkMovieInspiration(
            mod,
            GENRE_MARTIALARTS,
            VIEW_ATHLETICS,
            VIEW_DEATHPENALTY,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
          juicebase = 1;
        case 5:
          addText(
            "pretended to be running away from and being savaged by police persuers!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_DISTURBANCE;
          publicInterest[VIEW_POLICEBEHAVIOR] += mod;
          backgroundLiberalInfluence[VIEW_POLICEBEHAVIOR] += mod;
          await checkMovieInspiration(
            mod,
            GENRE_ACTION,
            VIEW_ATHLETICS,
            VIEW_POLICEBEHAVIOR,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
          juicebase = 1;
        case 6:
          addText("held a swim-meet with someone's golden retriever!", gameLog);
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          publicInterest[VIEW_ANIMALRESEARCH] += mod;
          backgroundLiberalInfluence[VIEW_ANIMALRESEARCH] += mod;
          await checkMovieInspiration(
            mod,
            GENRE_MONSTER,
            VIEW_ATHLETICS,
            VIEW_ANIMALRESEARCH,
            ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
        case 7:
          addText(
            "played tennis with stock models of cities, with a nuclear weapon symbol on the ball!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_SPEECH;
          publicInterest[VIEW_NUCLEARPOWER] += mod;
          backgroundLiberalInfluence[VIEW_NUCLEARPOWER] += mod;
          juicebase = 1;
          await checkMovieInspiration(
            mod,
            GENRE_WAR,
            VIEW_ATHLETICS,
            VIEW_NUCLEARPOWER,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
        case 8:
          addText(
            "held a contest to see who could plant endangered tree seedlings the fastest!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          if (laws[LAW_BIODIVERSITY] == -2) {
            crime = LAWFLAG_TREASON;
            juicebase = 3;
            await checkMovieInspiration(
              mod * 3,
              GENRE_SUPERHERO,
              VIEW_ATHLETICS,
              VIEW_BIODIVERSITY,
              (attitude[VIEW_BIODIVERSITY] > 50 ? 1 : 0) + ALIGN_LIBERAL,
              INSPIRATION_ATHLETICS,
              -1,
              1,
            );
          } else {
            crime = LAWFLAG_VANDALISM;
            juicebase = 1;
            await checkMovieInspiration(
              mod,
              GENRE_MONSTER,
              VIEW_ATHLETICS,
              VIEW_BIODIVERSITY,
              (attitude[VIEW_BIODIVERSITY] > 50 ? 1 : 0) + ALIGN_LIBERAL,
              INSPIRATION_ATHLETICS,
              -1,
              1,
            );
          }
          publicInterest[VIEW_BIODIVERSITY] += mod;
          backgroundLiberalInfluence[VIEW_BIODIVERSITY] += mod;
        case 9:
          addText(
            "re-enacted a botched U.S. military campaign in Nicaragua, but with water-guns!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_ATHLETICS;
          publicInterest[VIEW_MILITARY] += mod;
          backgroundLiberalInfluence[VIEW_MILITARY] += mod;
          juicebase = 1;
          await checkMovieInspiration(
            mod,
            GENRE_WAR,
            VIEW_ATHLETICS,
            VIEW_MILITARY,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
        case 10:
          addText(
            "participated in an archery tournament with Native American bows!",
            gameLog,
          );
          gameLog.nextMessage();
          if (MonthWait.current == null) await getKey();
          crime = LAWFLAG_ATHLETICS;
          publicInterest[VIEW_AMERINDIANS] += mod;
          backgroundLiberalInfluence[VIEW_AMERINDIANS] += mod;
          juicebase = 1;
          await checkMovieInspiration(
            mod,
            GENRE_WAR,
            VIEW_ATHLETICS,
            VIEW_AMERINDIANS,
            (attitude[VIEW_ATHLETICS] > 50 ? 1 : 0) + ALIGN_LIBERAL,
            INSPIRATION_ATHLETICS,
            -1,
            1,
          );
      }
      // Juice our Liberal athletes!
      for (i = 0; i < athletic.length; i++) {
        if (athletic[i].genderConservative == GENDER_FEMALE) {
          addJuice(
            athletic[i],
            juicebase * juicemult,
            20 + 10 * (juicebase * juicemult),
          );
        } else {
          addJuice(athletic[i], juicebase * juicemult, 20 + 10 * juicebase);
        }
      }
      // Set up the probability of encountering police or gangs.
      switch (crime) {
        case -1:
          // Action is completely safe!
          return;
        case LAWFLAG_SPEECH:
          policeprob = 2 * (1 + (laws[LAW_FREESPEECH] == -2 ? 1 : 0));
          gangprob = 2;
        case LAWFLAG_RACKETEERING:
          policeprob = 8;
          gangprob = 1;
        case LAWFLAG_ATHLETICS:
          policeprob =
              (0 < 1 - laws[LAW_WOMEN] ? 1 - laws[LAW_WOMEN] : 0) -
              (0 > laws[LAW_SEXUALFREEDOM] ? laws[LAW_SEXUALFREEDOM] : 0);
          gangprob = 3;
        case LAWFLAG_DISTURBANCE:
          policeprob = 4;
          gangprob = 2;
        case LAWFLAG_TREASON:
        case LAWFLAG_VANDALISM:
          policeprob = 4 - laws[LAW_BIODIVERSITY];
          gangprob = 1;
        case LAWFLAG_BURNFLAG:
          policeprob = 1 + (laws[LAW_FLAGBURNING] == -2 ? 1 : 0) * 2;
          gangprob = 1;
        default:
          {
            addText("doActivityAthletics: Crime ");
            addText(crime);
            addText(" has not been defined!");
            await getKey();
            break;
          }
      }
      gangprob = gangprob * (4 - (laws[LAW_DRUGS] + laws[LAW_PRISONS])) ~/ 4;
      if (rng.draw(5) != 0) {
        gangprob = 0;
      }
      // Now, loop through the liberal athletes to see who encounters police, or gangs
      for (i = 0; i < athletic.length; i++) {
        // Police first
        if (rng.draw(
                  150 *
                      (1 +
                          (athletic[i].genderConservative != GENDER_FEMALE
                              ? 1
                              : 0)),
                ) <
                policeprob &&
            !athletic[i].skillCheck(
              SKILL_STREETSENSE,
              DIFFICULTY_EASY + policeprob,
            )) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          final ns = NewsStory();
          ns.type = NEWSSTORY_ATHLETICARREST;
          ns.loc = -1;
          ns.positive = 0;
          newsStories.add(ns);
          siteStory = ns;
          criminalize(athletic[1], crime);
          await attemptArrest(
            athletic[i],
            "performing athletic activity",
            clearformess.value,
          );
        } else if (!athletic[i].skillCheck(SKILL_STREETSENSE, gangprob)) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(athletic[i].name, gameLog);
          MonthWait.current?.stop('A member was attacked.');
          addText(" is attacked by gangbangers while working out!");
          gameLog.nextMessage();
          await getKey();
          globalDisableCriminalization = 1;
          await makeChasers(SITE_BUSINESS_CRACKHOUSE, 5);
          final ns = NewsStory();
          ns.type = NEWSSTORY_JOGGERSFINDDEATH;
          ns.loc = -1;
          ns.positive = 0;
          newsStories.add(ns);
          siteStory = ns;
          await chaseOnFoot(athletic[i]);
          globalDisableCriminalization = 0;
        }
        athletic[i].train(SKILL_STREETSENSE, policeprob + gangprob, 99);
      }
    }
  }

  Future<void> doActivityPlanSecretMission(List<Creature> agents) async {
    int missionskill = 0;
    int i = 0;
    int j = 0;
    int momentaryskill = 0;
    int findmission = 0;
    int minskill = 0;
    int minskillname = 0;
    // Search for missions
    if (agents.isNotEmpty) {
      int bestsciencevalue = 0;
      int bestscienceagent = -1;
      int bestreligionvalue = 0;
      int bestreligionagent = -1;
      int bestcomputervalue = 0;
      int bestcomputeragent = -1;
      int bestmissionvalue = 5;
      int bestmissionagent = -1;
      int missiontime = 8 + rng.draw(13);
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < agents.length; j++) {
          if (i == 0) {
            if (agents[j].getSkill(SKILL_SCIENCE) > bestsciencevalue) {
              bestsciencevalue = agents[j].getSkill(SKILL_SCIENCE);
              bestscienceagent = j;
            }
          } else if (i == 1) {
            if (agents[j].getSkill(SKILL_RELIGION) > bestreligionvalue) {
              bestreligionvalue = agents[j].getSkill(SKILL_RELIGION);
              bestreligionagent = j;
            }
          } else {
            if (agents[j].getSkill(SKILL_COMPUTERS) > bestcomputervalue) {
              bestcomputervalue = agents[j].getSkill(SKILL_COMPUTERS);
              bestcomputeragent = j;
            }
          }
        }
      }
      j = 2;
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(j, 1);
      if (uniqueCreatures.canDefeatNEC() != 0) {
        addText(
          "Your Agents do research looking to weaken and destroy the New Earth Conspiracy!",
        );
      } else {
        addText(
          "Your Agents do library, internet, and field research for possible mission goals.",
          gameLog,
        );
      }
      j++;
      await acknowledgeRaw();
      if (bestscienceagent >= 0) {
        bestsciencevalue = agents[bestscienceagent].skillRoll(SKILL_SCIENCE);
        agents[bestscienceagent].train(SKILL_SCIENCE, 1 + rng.draw(6), 99);
      } else {
        bestsciencevalue = 0;
      }
      if (bestreligionagent >= 0) {
        bestreligionvalue = agents[bestreligionagent].skillRoll(SKILL_RELIGION);
        agents[bestreligionagent].train(SKILL_RELIGION, 1 + rng.draw(6), 99);
      } else {
        bestreligionvalue = 0;
      }
      if (bestcomputeragent >= 0) {
        bestcomputervalue = agents[bestcomputeragent].skillRoll(
          SKILL_COMPUTERS,
        );
        agents[bestcomputeragent].train(SKILL_COMPUTERS, 1 + rng.draw(6), 99);
      } else {
        bestcomputervalue = 0;
      }
      if ((bestsciencevalue >= DIFFICULTY_SUPERHEROIC ||
              bestreligionvalue >= DIFFICULTY_SUPERHEROIC ||
              bestcomputervalue >= DIFFICULTY_SUPERHEROIC ||
              2 * bestsciencevalue + bestreligionvalue + bestcomputervalue >=
                  4 * DIFFICULTY_HARD) &&
          // As in mission difficulty, count distinct completed missions.
          // Repeat rewards can also increase each individual counter.
          necDefeats.where((count) => count > 0).length >= 4 &&
          uniqueCreatures.canDefeatNEC() != 0) {
        findmission = 2;
      } else if (bestsciencevalue >= DIFFICULTY_HEROIC ||
          bestreligionvalue >= DIFFICULTY_HEROIC ||
          bestcomputervalue >= DIFFICULTY_HEROIC ||
          2 * bestsciencevalue + bestreligionvalue + bestcomputervalue >=
              4 * DIFFICULTY_CHALLENGING) {
        findmission = 1;
      } else {
        findmission = 0;
      }
      // Need the Terra Vitae leader to do the final mission
      if (findmission == 2) {
        for (i = 0; i < agents.length; i++) {
          if (agents[i].type == CREATURE_TERRAVITAE_LEADER) {
            i = -1;
            missiontime += 12 + rng.draw(31);
            break;
          }
        }
        if (i >= 0) {
          findmission = 1;
        }
      }
      // Get the mission
      if (findmission != 0) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        move(j, 1);
        j += 4;
        if (findmission == 1) {
          switch (rng.draw(14)) {
            case 0:
              addText(
                "An expedition to a remote rainforest is planned to rescue endangered animals before poachers get to them. The relevant non-combat skill is Science.",
                gameLog,
              );
              missionskill = SKILL_SCIENCE;
            case 1:
              addText(
                "They plan to subvert a Creationist stronghold by teaching the congregation the elegant (and liberal!) truth of the scientific method. The relevant non-combat skill is Teaching.",
                gameLog,
              );
              missionskill = SKILL_TEACHING;
            case 2:
              addText(
                "The group sets up to infiltrate the NSA's anti-terrorist computer database and erase records of people targeted for loving botany too much. The relevant non-combat skill is Computers.",
                gameLog,
              );
              missionskill = SKILL_COMPUTERS;
            case 3:
              addText(
                "The goal is to shut down corporate consumer-influence propaganda that leads to the \"tragedy of the commons\" by appealing to baser human nature. The relevant non-combat skill is Psychology.",
                gameLog,
              );
              missionskill = SKILL_PSYCHOLOGY;
            case 4:
              addText(
                "Their efforts will be to identify people biologically inclined to value nature and its beauty and make sure they and their children survive. The relevant non-combat skill is Seduction.",
                gameLog,
              );
              missionskill = SKILL_SEDUCTION;
            case 5:
              addText(
                "They will instigate a counter-revolution to overthrow a CIA-sponsored drug-lord dictator overseas. The relevant non-combat skill is Persuasion.",
                gameLog,
              );
              missionskill = SKILL_PERSUASION;
            case 6:
              addText(
                "An agro-company is intentionally creating invasive species in its genetics labs - but your agents have identified a weakness in their security. The relevant non-combat skill is Security.",
                gameLog,
              );
              missionskill = SKILL_SECURITY;
            case 7:
              addText(
                "One of your agents pieces together a treasure map to a sacred First Nations relic, possibly a lost technology that could save their modern descendents. The relevant non-combat skill is Religion.",
                gameLog,
              );
              missionskill = SKILL_RELIGION;
            case 8:
              addText(
                "You find evidence of a street gang planning to engineer a new breed of super-gangster that will supplant existing human beings. The relevant non-combat skill is Street Sense.",
                gameLog,
              );
              missionskill = SKILL_STREETSENSE;
            case 9:
              addText(
                "Your agents must scramble to stop a plot using bio-engineered diseases to wipe out flagship endangered wildlife and thereby justify dissolving national parks. The relevant non-combat skill is Medicine.",
                gameLog,
              );
              missionskill = SKILL_FIRSTAID;
            case 10:
              addText(
                "A massive international syndicate is about to bribe a government into dissolving its national park system! The relevant non-combat skill is Business.",
                gameLog,
              );
              missionskill = SKILL_BUSINESS;
            case 11:
              addText(
                "An island nation with lush coral reefs needs pilots to defend itself from a rogue Air Force commander being paid off by a mega-corp. The relevant non-combat skill is Driving.",
                gameLog,
              );
              missionskill = SKILL_DRIVING;
            case 12:
              addText(
                "You must infiltrate a foreign nation's government and assassinate a leader committing crimes against nature and the U.N.! The relevant non-combat skill is Stealth.",
                gameLog,
              );
              missionskill = SKILL_STEALTH;
            case 13:
              addText(
                "A sports media-driven conspiracy is trying to divorce the beauty of the human body from that of nature! The relevant non-combat skill is Tailoring.",
                gameLog,
              );
              missionskill = SKILL_TAILORING;
          }
        } else if (findmission == 2) {
          addText(
            "You find the heart of the NEC: an effort to create a new super-species that will supplant all other life on Earth! The relevant non-combat skill is Science.",
            gameLog,
          );
          missionskill = SKILL_SCIENCE;
        }
        move(j, 1);
        j += 3;
        addText(
          "How skilled must your agents be to attempt the mission (0 through 9)?",
        );
        minskill = -1;
        while (minskill < 0) {
          minskillname = (await readKey()).toSigned(8);
          switch (minskillname) {
            case Key.num0:
              minskill = 0;
            case Key.num1:
              minskill = 1;
            case Key.num2:
              minskill = 2;
            case Key.num3:
              minskill = 3;
            case Key.num4:
              minskill = 4;
            case Key.num5:
              minskill = 5;
            case Key.num6:
              minskill = 6;
            case Key.num7:
              minskill = 7;
            case Key.num8:
              minskill = 8;
            case Key.num9:
              minskill = 9;
            default:
              break;
          }
        }
        i = 0;
        bestmissionvalue = minskill;
        for (; i < agents.length; i++) {
          // Give a bonus to actual agents
          momentaryskill = agents[i].getSkill(missionskill);
          momentaryskill += agents[i].juice ~/ 100;
          switch (agents[i].type) {
            case CREATURE_TERRAVITAE_LEADER:
              if (findmission == 2) {
                momentaryskill++;
              }
              continue fallThrough2To1;
            fallThrough2To1:
            case CREATURE_AGENT:
            case CREATURE_TERRAVITAE_AGENT:
            case CREATURE_AGENCYASSASSIN:
            case CREATURE_SECRET_SERVICE:
              momentaryskill++;
            case CREATURE_COLLEGESTUDENT:
            case CREATURE_GRADUATESTUDENT:
            case CREATURE_TERRAVITAE_STUDENT:
            case CREATURE_SCIENTIST_LABTECH:
            case CREATURE_SCIENTIST_EMINENT:
              if (missionskill == SKILL_SCIENCE ||
                  missionskill == SKILL_SECURITY ||
                  missionskill == SKILL_FIRSTAID) {
                momentaryskill += 2;
              }
            case CREATURE_TEACHER:
              if (missionskill == SKILL_TEACHING) {
                momentaryskill += 2;
              }
            case CREATURE_TERRAVITAE_SPOUSE:
            case CREATURE_BRIDE:
            case CREATURE_GROOM:
            case CREATURE_BESTMAN:
            case CREATURE_MAIDOFHONOR:
              if (missionskill == SKILL_SEDUCTION) {
                momentaryskill += 2;
              }
            case CREATURE_SOLDIER:
            case CREATURE_MILITARYOFFICER:
            case CREATURE_MILITARYPOLICE:
            case CREATURE_POWERSOLDIER:
            case CREATURE_VETERAN:
              if (missionskill == SKILL_PERSUASION ||
                  missionskill == SKILL_DRIVING) {
                momentaryskill += 2;
              }
            case CREATURE_AMERINDIAN_CITIZEN:
            case CREATURE_AMERINDIAN_SHAMAN:
            case CREATURE_AMERINDIAN_POLICE:
              if (missionskill == SKILL_RELIGION) {
                momentaryskill += 2;
              }
            case CREATURE_ATHLETE:
            case CREATURE_MARTIALARTIST:
            case CREATURE_YOGAINSTRUCTOR:
              if (missionskill == SKILL_STREETSENSE) {
                momentaryskill += 2;
              }
            default:
              break;
          }
          // Separate switch statement for university athletics
          switch (agents[i].type) {
            case CREATURE_ATHLETE:
            case CREATURE_YOGAINSTRUCTOR:
            case CREATURE_COLLEGESTUDENT:
            case CREATURE_GRADUATESTUDENT:
            case CREATURE_TERRAVITAE_STUDENT:
            case CREATURE_FOOTBALLCOACH:
              if (missionskill == SKILL_DODGE) {
                momentaryskill += 2;
              }
            default:
              break;
          }
          if (momentaryskill > bestmissionvalue ||
              (bestmissionagent < 0 && momentaryskill == minskill)) {
            bestmissionvalue = momentaryskill;
            bestmissionagent = i;
          }
        }
        if (bestmissionagent < 0) {
          MonthWait.current?.note(
            "No agents qualified for the secret mission.",
          );
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(j, 1);
          j += 2;
          addText(
            "Sadly, none of your agents has sufficient skill to attempt the mission.",
            gameLog,
          );
        } else {
          // Announce the characters.
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(j, 1);
          j += 2;
          final leader = agents[bestmissionagent];
          final team = [
            leader,
            for (final agent in agents)
              if (agent != leader &&
                  (agent.getSkill(missionskill) >= minskill ||
                      (findmission == 2 &&
                          agent.type == CREATURE_TERRAVITAE_LEADER)))
                agent,
          ];
          addText(leader.name, gameLog);
          addText(" will lead the mission.", gameLog);
          if (team.length > 1) {
            if (leader.genderLiberal == GENDER_MALE) {
              addText(" With him will be ", gameLog);
            } else if (leader.genderLiberal == GENDER_FEMALE) {
              addText(" With her will be ", gameLog);
            } else {
              addText(" With xer will be ", gameLog);
            }
            addText(team.skip(1).map((a) => a.name).join(", "), gameLog);
            addText(".", gameLog);
          }
          addText(
            " Press Y to dispatch these agents on a secret mission!",
            gameLog,
          );
          final choice = await getKey();
          if (choice == Key.y) {
            MonthWait.current?.note(
              '${leader.name} led ${team.length} agents on a secret mission for $missiontime days.',
            );
            for (final agent in team) {
              agent.secretMission =
                  (findmission == 2 ? SKILLNUM : missionskill) + 1;
              agent.hiding = missiontime;
              removeSquadInfo(agent);
              agent.location = -1;
            }
          }
        }
      } else {
        // Find most appropriate agent before it blows up
        if (bestreligionagent >= 0) {
          j = bestreligionagent;
        } else if (bestcomputeragent >= 0) {
          j = bestcomputeragent;
        } else if (bestscienceagent >= 0) {
          j = bestscienceagent;
        } else {
          j = 0;
        }
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(2, 1);
        addText(agents[j].name, gameLog);
        addText(
          " thinks something evil is happening, but that they can't find it.",
          gameLog,
        );
      }
      gameLog.nextMessage();
      await acknowledgeRaw(
        findmission == 0 ? 'The mission team found no target.' : null,
      );
    }
  }

  Future<bool> stealCar(Creature cr, Value<int> clearformess) async {
    MonthWait.current?.stop('Car theft needs your attention.');
    music.play(MUSIC_CARTHEFT);
    clearformess.value = 1;
    final cartype = Value<int>(0);
    if (await carSelect(cr, cartype)) {
      final diff = vehicleTypes[cartype.value].stealDifficultytofind() * 2;
      Vehicle? v;
      final old = cartype.value;
      cr.train(SKILL_STREETSENSE, 5, 99);
      // THEFT SEQUENCE
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Adventures in Liberal Car Theft", gameLog);
      gameLog.nextMessage();
      printCreatureInfo(cr, 255);
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(10, 0);
      addText(cr.name, gameLog);
      addText(" looks around for an accessible vehicle...", gameLog);
      await getKey();
      // ROUGH DAY
      if (!cr.skillCheck(SKILL_STREETSENSE, diff)) {
        do {
          cartype.value = rng.draw(vehicleTypes.length);
        } while (cartype.value == old ||
            rng.draw(10) < vehicleTypes[cartype.value].stealDifficultytofind());
      }
      final carname = (v = Vehicle(
        this,
        vehicleTypes[cartype.value],
      )).fullname(false);
      move(11, 0);
      addText(cr.name, gameLog);
      if (old != cartype.value) {
        addText(" was unable to find a ", gameLog);
        addText(vehicleTypes[old].longname(), gameLog);
        addText(" but did find a ", gameLog);
      } else {
        addText(" found a ", gameLog);
      }
      addText(v.longname(), gameLog);
      addText(".", gameLog);
      gameLog.nextMessage();
      await getKey();
      // APPROACH?
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Adventures in Liberal Car Theft");
      printCreatureInfo(cr, 255);
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(10, 0);
      addText(cr.name, gameLog);
      addText(" looks from a distance at an empty ", gameLog);
      addText(carname, gameLog);
      addText(".", gameLog);
      gameLog.nextMessage();
      move(12, 0);
      addText("A - Approach the driver's side door.");
      move(13, 0);
      addText("Enter - Call it a day.");
      while (true) {
        final c = await getKey();
        if (c == Key.a) {
          break;
        }
        if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
          return false;
        }
      }
      // SECURITY?
      bool alarmon = false;
      final sensealarm = rng.draw(100) < v.sensealarmchance();
      final touchalarm = rng.draw(100) < v.touchalarmchance();
      int windowdamage = 0;
      for (bool entered = false; !entered;) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("Adventures in Liberal Car Theft");
        printCreatureInfo(cr, 255);
        makeDelimiter(8, 0);
        if (alarmon) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(10, 0);
          if (sensealarm) {
            addText("THE VIPER");
          } else {
            addText(carname);
          }
          addText(":   ");
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          if (sensealarm) {
            addText("STAND AWAY FROM THE VEHICLE!   <BEEP!!> <BEEP!!>");
          } else {
            addText("<BEEP!!> <BEEP!!> <BEEP!!> <BEEP!!>");
          }
        } else if (sensealarm) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(10, 0);
          addText("THE VIPER:   ");
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("THIS IS THE VIPER!   STAND AWAY!", gameLog);
          gameLog.nextMessage();
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(10, 0);
          addText(cr.name, gameLog);
          addText(" stands by the ", gameLog);
          addText(carname, gameLog);
          addText(".", gameLog);
          gameLog.nextMessage();
        }
        move(12, 0);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        addText("A - Pick the lock.");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(13, 0);
        addText("B - Break the window.");
        move(14, 0);
        if (!sensealarm) {
          addText("Enter - Call it a day.");
        } else {
          if (!alarmon) {
            addText("Enter - The Viper?   ");
            addText(cr.name);
            addText(" is deterred.");
          } else {
            addText("Enter - Yes, the Viper has deterred ");
            addText(cr.name);
            addText(".");
          }
        }
        int method = -1;
        while (method == -1) {
          final c = await getKey();
          if (c == Key.a) {
            method = 0;
          }
          if (c == Key.b) {
            method = 1;
          }
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            return false;
          }
        }
        // PICK LOCK
        if (method == 0) {
          if (cr.skillCheck(SKILL_SECURITY, DIFFICULTY_AVERAGE)) {
            switch (fieldSkillRate) {
              case FIELDSKILLRATE_FAST:
                cr.train(SKILL_SECURITY, 25, 99);
              case FIELDSKILLRATE_CLASSIC:
                cr.train(
                  SKILL_SECURITY,
                  5 - cr.getSkill(SKILL_SECURITY) < 0
                      ? 0
                      : 5 - cr.getSkill(SKILL_SECURITY),
                  99,
                );
              case FIELDSKILLRATE_HARD:
                cr.train(SKILL_SECURITY, 0, 99);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 0);
            addText(cr.name, gameLog);
            addText(" jimmies the car door open.", gameLog);
            gameLog.nextMessage();
            await getKey();
            entered = true;
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 0);
            addText(cr.name, gameLog);
            addText(" fiddles with the lock with no luck.", gameLog);
            gameLog.nextMessage();
            await getKey();
          }
        }
        // BREAK WINDOW
        if (method == 1) {
          final difficulty =
              float32(
                DIFFICULTY_EASY.toDouble() /
                    cr.getWeapon().getBashstrengthmod(),
              ).truncate() -
              windowdamage;
          if (cr.attributeCheck(ATTRIBUTE_STRENGTH, difficulty)) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 0);
            addText(cr.name, gameLog);
            addText(" smashes the window", gameLog);
            if (cr.getWeapon().getBashstrengthmod() > 1.0) {
              addText(" with a ", gameLog);
              addText(cr.getWeapon().getNameVariant(2), gameLog);
            }
            addText(".", gameLog);
            gameLog.nextMessage();
            windowdamage = 10;
            await getKey();
            entered = true;
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 0);
            addText(cr.name, gameLog);
            addText(" cracks the window", gameLog);
            if (cr.getWeapon().getBashstrengthmod() > 1.0) {
              addText(" with a ", gameLog);
              addText(cr.getWeapon().getNameVariant(2), gameLog);
            }
            addText(" but it is still somewhat intact.", gameLog);
            gameLog.nextMessage();
            windowdamage++;
            await getKey();
          }
        }
        // ALARM CHECK
        int y = 17;
        if (touchalarm || sensealarm) {
          if (!alarmon) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            move(y++, 0);
            addText("An alarm suddenly starts blaring!", gameLog);
            gameLog.nextMessage();
            await getKey();
            alarmon = true;
          }
        }
        // NOTICE CHECK
        if (rng.draw(50) == 0 || rng.draw(5) == 0 && alarmon) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(y++, 0);
          addText(cr.name, gameLog);
          addText(" has been spotted by a passerby!", gameLog);
          gameLog.nextMessage();
          await getKey();
          // FOOT CHASE
          chase.clean();
          chase.location = locations[cr.location].parent;
          final ns = NewsStory();
          ns.type = NEWSSTORY_CARTHEFT;
          newsStories.add(ns);
          siteStory = ns;
          await makeChasers(-1, 5);
          if (await chaseOnFoot(cr)) {
            mode = GAMEMODE_BASE;
            return false;
          } else {
            mode = GAMEMODE_BASE;
            return false;
          }
        }
      }
      // START CAR
      final keysInCar = rng.draw(5) > 0 ? 1 : 0;
      int keySearchTotal = 0;
      final keyLocation = rng.draw(5);
      int nervousCounter = 0;
      for (bool started = false; !started;) {
        nervousCounter++;
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("Adventures in Liberal Car Theft");
        printCreatureInfo(cr, 255);
        makeDelimiter(8, 0);
        int y = 10;
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y++, 0);
        addText(cr.name, gameLog);
        addText(" is behind the wheel of a ", gameLog);
        addText(carname, gameLog);
        addText(".", gameLog);
        gameLog.nextMessage();
        if (alarmon) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(y++, 0);
          if (sensealarm) {
            addText("THE VIPER");
          } else {
            addText(carname);
          }
          addText(":   ");
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          if (sensealarm) {
            addText("REMOVE YOURSELF FROM THE VEHICLE!   <BEEP!!> <BEEP!!>");
          } else {
            addText("<BEEP!!> <BEEP!!> <BEEP!!> <BEEP!!>");
          }
        }
        y++;
        move(y++, 0);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        addText("A - Hotwire the car.");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y++, 0);
        addText("B - Desperately search for keys.");
        move(y++, 0);
        if (!sensealarm) {
          addText("Enter - Call it a day.");
        } else {
          addText("Enter - The Viper has finally deterred ");
          addText(cr.name);
          addText(".");
        }
        y++;
        int method = -1;
        while (method == -1) {
          final c = await getKey();
          if (c == Key.a) {
            method = 0;
          }
          if (c == Key.b) {
            method = 1;
          }
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            return false;
          }
        }
        // HOTWIRE CAR
        if (method == 0) {
          if (cr.skillCheck(SKILL_SECURITY, DIFFICULTY_CHALLENGING)) {
            switch (fieldSkillRate) {
              case FIELDSKILLRATE_FAST:
                cr.train(SKILL_SECURITY, 50, 99);
              case FIELDSKILLRATE_CLASSIC:
                cr.train(
                  SKILL_SECURITY,
                  10 - cr.getSkill(SKILL_SECURITY) < 0
                      ? 0
                      : 10 - cr.getSkill(SKILL_SECURITY),
                  99,
                );
              case FIELDSKILLRATE_HARD:
                cr.train(SKILL_SECURITY, 0, 99);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(cr.name, gameLog);
            addText(" hotwires the car!", gameLog);
            gameLog.nextMessage();
            await getKey();
            started = true;
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(cr.name, gameLog);
            int flavorText = 0;
            if (cr.getSkill(SKILL_SECURITY) < 4) {
              flavorText = rng.draw(3);
            } else {
              flavorText = rng.draw(5);
            }
            switch (flavorText) {
              case 0:
                addText(
                  " fiddles with the ignition, but the car doesn't start.",
                  gameLog,
                );
              case 1:
                addText(
                  " digs around in the steering column, but the car doesn't start.",
                  gameLog,
                );
              case 2:
                addText(
                  " touches some wires together, but the car doesn't start.",
                  gameLog,
                );
              case 3:
                addText(
                  " makes something in the engine click, but the car doesn't start.",
                  gameLog,
                );
              case 4:
                addText(
                  " manages to turn on some dash lights, but the car doesn't start.",
                  gameLog,
                );
            }
            gameLog.nextMessage();
            await getKey();
          }
        }
        // KEYS
        if (method == 1) {
          int difficulty = 0;
          String location = '';
          if (keysInCar == 0) {
            difficulty = DIFFICULTY_IMPOSSIBLE;
            location = "in SPACE. With ALIENS. Seriously.";
          } else {
            switch (keyLocation) {
              case 1:
                difficulty = DIFFICULTY_EASY;
                location = "above the pull-down sunblock thingy!";
              case 2:
                difficulty = DIFFICULTY_EASY;
                location = "in the glove compartment!";
              case 3:
                difficulty = DIFFICULTY_AVERAGE;
                location = "under the front seat!";
              case 4:
                difficulty = DIFFICULTY_HARD;
                location = "under the back seat!";
              case 0:
              default:
                difficulty = DIFFICULTY_AUTOMATIC;
                location = "in the ignition.  Damn.";
            }
          }
          if (cr.attributeCheck(ATTRIBUTE_INTELLIGENCE, difficulty)) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(y++, 0);
            if (laws[LAW_FREESPEECH] == -2) {
              addText("Holy [Car Keys]!  ", gameLog);
            } else {
              addText("Holy shit!  ", gameLog);
            }
            addText(cr.name, gameLog);
            addText(" found the keys ", gameLog);
            addText(location, gameLog);
            gameLog.nextMessage();
            await getKey();
            started = true;
          } else {
            keySearchTotal++;
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(cr.name, gameLog);
            addText(": <rummaging> ", gameLog);
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            if (keySearchTotal == 5) {
              addText("Are they even in here?", gameLog);
            } else if (keySearchTotal == 10) {
              addText("I don't think they're in here...", gameLog);
            } else if (keySearchTotal == 15) {
              addText(
                "If they were here, I'd have found them by now.",
                gameLog,
              );
            } else if (keySearchTotal > 15) {
              switch (rng.draw(5)) {
                case 0:
                  addText("This isn't working!", gameLog);
                case 1:
                  addText("Why me?", gameLog);
                case 2:
                  addText("What do I do now?", gameLog);
                case 3:
                  addText("Oh no...", gameLog);
                case 4:
                  addText("I'm going to get arrested, aren't I?", gameLog);
              }
            } else {
              switch (rng.draw(5)) {
                case 0:
                  addText("Please be in here somewhere...", gameLog);
                case 1:
                  if (laws[LAW_FREESPEECH] == -2) {
                    addText("[Shoot]!  Where are they?!", gameLog);
                  } else {
                    addText("Fuck!  Where are they?!", gameLog);
                  }
                case 2:
                  addText("Come on, baby, come to me...", gameLog);
                case 3:
                  if (laws[LAW_FREESPEECH] == -2) {
                    addText("[Darn] it...", gameLog);
                  } else {
                    addText("Dammit...", gameLog);
                  }
                case 4:
                  addText("I wish I could hotwire this thing...", gameLog);
              }
            }
            gameLog.nextMessage();
            await getKey();
          }
        }
        // NOTICE CHECK
        if (!started && (rng.draw(50) == 0 || rng.draw(5) == 0 && alarmon)) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(y++, 0);
          addText(cr.name, gameLog);
          addText(" has been spotted by a passerby!", gameLog);
          gameLog.nextMessage();
          await getKey();
          // FOOT CHASE
          chase.clean();
          chase.location = locations[cr.location].parent;
          final ns = NewsStory();
          ns.type = NEWSSTORY_CARTHEFT;
          newsStories.add(ns);
          siteStory = ns;
          await makeChasers(-1, 5);
          if (await chaseOnFoot(cr)) {
            mode = GAMEMODE_BASE;
            return false;
          } else {
            mode = GAMEMODE_BASE;
            return false;
          }
        } else if (!started && rng.draw(7) + 5 < nervousCounter) {
          nervousCounter = 0;
          move(++y, 0);
          y++;
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText(cr.name, gameLog);
          switch (rng.draw(3)) {
            case 0:
              addText(" hears someone nearby making a phone call.", gameLog);
            case 1:
              addText(" is getting nervous being out here this long.", gameLog);
            case 2:
              addText(
                " sees a police car driving around a few blocks away.",
                gameLog,
              );
          }
          gameLog.nextMessage();
          await getKey();
        }
      }
      // CHASE SEQUENCE
      // CAR IS OFFICIAL, THOUGH CAN BE DELETE BY chasesequence()
      addJuice(cr, v.stealJuice(), 100);
      vehicles.add(v);
      v.addHeat((14 + v.stealExtraheat()).toSigned(16));
      v.setLocation(cr.base);
      // Automatically assign this car to this driver, if no other one is present
      if (cr.prefCarid == -1) {
        cr.prefCarid = v.id();
        cr.prefIsDriver = 1;
      }
      chase.clean();
      chase.location = locations[cr.location].parent;
      int chaselev = rng.draw(13 - windowdamage) == 0 ? 1 : 0;
      if (chaselev > 0 || v.vtypeidname() == "POLICECAR" && rng.draw(2) != 0) {
        v.addHeat(10);
        chaselev = 1;
        final ns = NewsStory();
        ns.type = NEWSSTORY_CARTHEFT;
        newsStories.add(ns);
        siteStory = ns;
        await makeChasers(-1, chaselev);
        if (!await chaseWithVehicle(cr, v)) {
          return false;
        }
      }
      return true;
    }
    return false;
  }

  Future<bool> carSelect(Creature cr, Value<int> cartype) async {
    cartype.value = -1;
    final cart = <int>[];
    for (int a = 0; a < vehicleTypes.length; a++) {
      if (vehicleTypes[a].stealDifficultytofind() < 10) {
        cart.add(a);
      }
    }
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("What type of car will ");
      addText(cr.name);
      addText(" try to find and steal today?");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4TYPE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4DIFFICULTY TO FIND UNATTENDED\u00c4\u00c4",
      );
      int y = 2;
      int difficulty = 0;
      for (int p = page * 19; p < cart.length && p < page * 19 + 19; p++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(vehicleTypes[cart[p]].longname());
        markChoice(y, 0, math.min(49, screen.x), Key.a + p - page * 19);
        move(y++, 49);
        difficulty = vehicleTypes[cart[p]].stealDifficultytofind();
        switch (difficulty) {
          case 0:
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            addText("Simple");
          case 1:
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            addText("Very Easy");
          case 2:
            setColor(COLOR_CYAN, COLOR_BLACK, false, false);
            addText("Easy");
          case 3:
            setColor(COLOR_BLUE, COLOR_BLACK, true, false);
            addText("Below Average");
          case 4:
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Average");
          case 5:
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            addText("Above Average");
          case 6:
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            addText("Hard");
          case 7:
            setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
            addText("Very Hard");
          case 8:
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
            addText("Extremely Difficult");
          case 9:
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            addText("Nearly Impossible");
          default:
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText("Impossible");
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to select a Type of Car");
      move(23, 0);
      if (page > 0) {
        addPrevPageStr();
        markChoice(23, 0, screen.x, pageUp);
      }
      if ((page + 1) * 19 < cart.length) {
        move(23, 24);
        addNextPageStr();
        markChoice(23, 24, screen.x - 24, pageDown);
      }
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < cart.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < cart.length) {
          cartype.value = cart[p];
          return true;
        }
      }
    }
  }

  Future<void> getWheelchair(Creature cr, Value<int> clearformess) async {
    if (clearformess.value != 0) {
      erase();
    } else {
      makeDelimiter(8, 0);
    }
    if (rng.draw(2) != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(cr.name, gameLog);
      addText(" has procured a wheelchair.", gameLog);
      cr.flag |= CREATUREFLAG_WHEELCHAIR;
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(cr.name, gameLog);
      addText(" was unable to get a wheelchair.  Maybe tomorrow...", gameLog);
    }
    gameLog.nextMessage();
    await acknowledge(screen.text(8, 8));
  }
}
