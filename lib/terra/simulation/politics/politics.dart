// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension PoliticalRules on TerraSimulation {
  int presidentApproval() {
    // Calculate Presidential approval rating
    int approval = 0;
    int i = 0;
    for (i = 0; i < 1000; i++) {
      if (i.remainder(2) == 0 && rng.draw(2) != 0) {
        approval++;
      } else if (i.remainder(2) == 1 && rng.draw(2) != 0) {
        continue;
      } else {
        // Get their leanings as an issue voter
        final vote = getSwingVoter(
          executive[EXEC_PRESIDENT] == ALIGN_STALINIST,
        );
        // the president's
        // Moderate president from the Conservative party is only supported
        // by moderates and Conservatives
        // Moderate president from the Liberal party is only supported
        // by moderates and Liberals
        final presalign = executive[EXEC_PRESIDENT] == ALIGN_STALINIST
            ? ALIGN_ARCHCONSERVATIVE
            : executive[EXEC_PRESIDENT];
        if ((presalign < vote ? vote - presalign : presalign - vote) <= 1 &&
            (presParty != LIBERAL_PARTY ? vote <= 0 : vote >= 0)) {
          approval++;
        }
      }
    }
    return approval;
  }

  int getSwingVoter(bool stalin) {
    // Take a random voter, calculate how liberal or conservative they are
    // If stalin parameter is true, it calculates how libertarian or Stalinist they are instead
    int bias = publicMood(-1 - (stalin ? 1 : 0)) - rng.draw(100);
    int vote = -2;
    int globalbias = 0;
    // Global bias influenced by cheat codes
    if (stalin) {
      globalbias = presStalin;
    } else {
      globalbias = presLiberal;
    }
    bias += globalbias;
    if (bias > 25) {
      bias = 25;
    }
    if (bias < -25) {
      bias = -25;
    }
    // Each issue they roll for their opinion on a 50-point subset of the
    // spectrum, determined by bias -- high liberal/libertarian bias only rolls on the
    // liberal/libertarian end of the spectrum, high conservative/Stalinist bias only rolls on
    // the conservative/Stalinist end of the spectrum
    for (int i = 0; i < 4; i++) {
      final issue = randomIssue(true);
      if (25 + rng.draw(50) - bias <
          (stalin && stalinView(issue, false)
              ? 100 - attitude[issue]
              : attitude[issue])) {
        vote++;
      }
    }
    return vote;
  }

  int getSimpleVoter(int leaning, int isconservativeparty) {
    int vote = leaning - 1;
    int issuevalue = 0;
    if (isconservativeparty != 0) {
      issuevalue = attitude[randomIssue(true)] + primaryConservative;
    } else {
      issuevalue = attitude[randomIssue(true)] + primaryLiberal;
    }
    for (int i = 0; i < 2; i++) {
      if (rng.draw(100) < issuevalue) {
        vote++;
      }
    }
    return vote;
  }

  // Encounters lazily generate a new politician when presID is unset. The
  // former president may still be alive elsewhere in the campaign.
  void invalidateFormerPresident() {
    uniqueCreatures.presID = -1;
    uniqueCreatures.presState = UNIQUECREATURE_ALIVE;
  }

  void promoteVP() {
    executive[EXEC_PRESIDENT] = executive[EXEC_VP];
    execName[EXEC_PRESIDENT].setText(execName[EXEC_VP].toString());
    switch (executive[EXEC_PRESIDENT]) {
      case ALIGN_ARCHCONSERVATIVE:
      case ALIGN_CONSERVATIVE:
        presParty = CONSERVATIVE_PARTY;
      case ALIGN_MODERATE:
        break;
      case ALIGN_LIBERAL:
      case ALIGN_ELITELIBERAL:
        presParty = LIBERAL_PARTY;
      case ALIGN_STALINIST:
        presParty = STALINIST_PARTY;
    }
    fillCabinetPost(EXEC_VP);
    if (executive[EXEC_PRESIDENT].abs() > 1) {
      if (executive[EXEC_PRESIDENT] != executive[EXEC_STATE]) {
        fillCabinetPost(EXEC_STATE);
      }
      if (executive[EXEC_PRESIDENT] != executive[EXEC_ATTORNEY]) {
        fillCabinetPost(EXEC_ATTORNEY);
      }
    } else {
      if ((executive[EXEC_PRESIDENT] < executive[EXEC_STATE]
              ? executive[EXEC_STATE] - executive[EXEC_PRESIDENT]
              : executive[EXEC_PRESIDENT] - executive[EXEC_STATE]) >
          1) {
        fillCabinetPost(EXEC_STATE);
      }
      if ((executive[EXEC_PRESIDENT] < executive[EXEC_ATTORNEY]
              ? executive[EXEC_ATTORNEY] - executive[EXEC_PRESIDENT]
              : executive[EXEC_PRESIDENT] - executive[EXEC_ATTORNEY]) >
          1) {
        fillCabinetPost(EXEC_ATTORNEY);
      }
    }
  }

  void fillCabinetPost(int position) {
    // Set alignment
    if (executive[EXEC_PRESIDENT] == ALIGN_ARCHCONSERVATIVE) {
      executive[position] = ALIGN_ARCHCONSERVATIVE;
    } else if (executive[EXEC_PRESIDENT] == ALIGN_ELITELIBERAL) {
      executive[position] = ALIGN_ELITELIBERAL;
    } else if (executive[EXEC_PRESIDENT] == ALIGN_STALINIST) {
      executive[position] = ALIGN_STALINIST;
    } else {
      executive[position] = (executive[EXEC_PRESIDENT] + rng.draw(3) - 1)
          .toSigned(8);
    }
    // Set name
    if (executive[position] == ALIGN_ARCHCONSERVATIVE) {
      generateName(execName[position], GENDER_WHITEMALEPATRIARCH);
    } else if (executive[position] == ALIGN_CONSERVATIVE) {
      generateName(execName[position], GENDER_MALE);
    } else {
      generateName(execName[position], GENDER_NEUTRAL);
    }
  }

  Future<void> elections(int clearformess, int canseethings) async {
    int l = 0;
    int p = 0;
    int c = 0;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      if (clearformess != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText("The Elections are being held today!");
      if (MonthWait.current == null) await getKey();
    }
    // PRESIDENTIAL
    if (year.remainder(4) == 0 && month == 11 || autoElection ~/ 8 > 0) {
      if (canseethings != 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("Presidential General Election ");
        addText(year);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(2, 0);
        if (stalinMode) {
          addText(
            "After a long primary campaign, the people have rallied around three leaders...",
          );
        } else {
          addText(
            "After a long primary campaign, the people have rallied around two leaders...",
          );
        }
      }
      final candidate = List<FixedText>.generate(
        3,
        (_) => FixedText(81),
        growable: false,
      );
      final votes = <int>[0, 0, 0];
      // Primaries
      int approvepres = 0;
      int approveveep = 0;
      final libvotes = <int>[0, 0, 0];
      final consvotes = <int>[0, 0, 0];
      // run primaries for 100 voters
      for (int i = 0; i < 100; i++) {
        final voters = <int>[getSimpleVoter(1, 1), getSimpleVoter(1, 0)];
        if (presParty != STALINIST_PARTY) {
          // Incumbent can win primary automatically if their approval in their party is over 50%,
          // so we need to know what their inter-party approval rating is.
          // check if this voter supports the president (1/2 chance if closely aligned)
          if (voters[presParty] == executive[EXEC_PRESIDENT] + presParty * 2 ||
              (executive[EXEC_PRESIDENT] + presParty * 2 < voters[presParty]
                          ? voters[presParty] -
                                (executive[EXEC_PRESIDENT] + presParty * 2)
                          : executive[EXEC_PRESIDENT] +
                                presParty * 2 -
                                voters[presParty]) ==
                      1 &&
                  rng.draw(2) == 0) {
            approvepres++;
          }
          // check if this voter supports the vice-president (1/3 chance if closely aligned)
          if (voters[presParty] == executive[EXEC_VP] + presParty * 2 ||
              (executive[EXEC_VP] + presParty * 2 < voters[presParty]
                          ? voters[presParty] -
                                (executive[EXEC_VP] + presParty * 2)
                          : executive[EXEC_VP] +
                                presParty * 2 -
                                voters[presParty]) ==
                      1 &&
                  rng.draw(3) == 0) {
            approveveep++;
          }
        }
        consvotes[voters[CONSERVATIVE_PARTY]]++;
        libvotes[voters[LIBERAL_PARTY]]++;
      }
      // determine conservative winner
      if (consvotes[0] > consvotes[1] && consvotes[0] > consvotes[2]) {
        candidate[CONSERVATIVE_PARTY][0] = ALIGN_ARCHCONSERVATIVE;
      } else if (consvotes[1] > consvotes[2]) {
        candidate[CONSERVATIVE_PARTY][0] = ALIGN_CONSERVATIVE;
      } else {
        candidate[CONSERVATIVE_PARTY][0] = ALIGN_MODERATE;
      }
      // determine liberal winner
      if (libvotes[0] > libvotes[1] && libvotes[0] > libvotes[2]) {
        candidate[LIBERAL_PARTY][0] = ALIGN_MODERATE;
      } else if (libvotes[1] > libvotes[2]) {
        candidate[LIBERAL_PARTY][0] = ALIGN_LIBERAL;
      } else {
        candidate[LIBERAL_PARTY][0] = ALIGN_ELITELIBERAL;
      }
      // Stalinist winner is always Stalinist
      candidate[STALINIST_PARTY][0] = ALIGN_STALINIST;
      // approval within own party of Stalinist pres and VP is 100%, since all Stalinist party members have the same political views
      if (presParty == STALINIST_PARTY) {
        approvepres = 100;
        approveveep = 100;
      }
      // name the candidates
      if (candidate[CONSERVATIVE_PARTY][0] == -2) {
        generateName(
          candidate[CONSERVATIVE_PARTY].slice(1),
          GENDER_WHITEMALEPATRIARCH,
        );
      } else if (candidate[CONSERVATIVE_PARTY][0] == -1) {
        generateName(candidate[CONSERVATIVE_PARTY].slice(1), GENDER_MALE);
      } else {
        generateName(candidate[CONSERVATIVE_PARTY].slice(1), GENDER_NEUTRAL);
      }
      generateName(candidate[LIBERAL_PARTY].slice(1), GENDER_NEUTRAL);
      generateName(candidate[STALINIST_PARTY].slice(1), GENDER_NEUTRAL);
      // candidates just don't run, and if their alignment wins it will be
      // someone else).
      if (execTerm == 1) {
        if (approvepres >= 50) {
          candidate[presParty][0] = executive[EXEC_PRESIDENT];
        }
        if (candidate[presParty][0] == executive[EXEC_PRESIDENT]) {
          candidate[presParty]
              .slice(1)
              .setText(execName[EXEC_PRESIDENT].toString());
        } else {
          execTerm = 2;
        }
      } else if (approveveep >= 50 &&
          (presParty != LIBERAL_PARTY ||
              executive[EXEC_VP] != ALIGN_CONSERVATIVE) &&
          (presParty != CONSERVATIVE_PARTY ||
              executive[EXEC_VP] != ALIGN_LIBERAL)) {
        if (approvepres >= 50) {
          candidate[presParty][0] = executive[EXEC_VP];
          candidate[presParty].slice(1).setText(execName[EXEC_VP].toString());
        }
      }
      // Print candidates
      if (canseethings != 0) {
        for (c = 0; c < 2 + (stalinMode ? 1 : 0); c++) {
          // Pick color by political orientation
          setAlignmentColor(candidate[c][0], true);
          move(8 - (c + 1).remainder(3) * 2, 0);
          // Choose title -- president or vice president special titles, otherwise
          // pick based on historically likely titles (eg, governor most likely...)
          if (c == presParty && execTerm == 1) {
            addText("President ");
          } else if (c == presParty &&
              candidate[c]
                      .slice(1)
                      .toString()
                      .compareTo(execName[EXEC_VP].toString()) ==
                  0) {
            addText("Vice President ");
          } else if (rng.draw(2) != 0) {
            addText("Governor ");
          } else if (rng.draw(2) != 0) {
            addText("Senator ");
          } else if (rng.draw(2) != 0) {
            addText("Ret. General ");
          } else if (rng.draw(2) != 0) {
            addText("Representative ");
          } else if (rng.draw(2) != 0) {
            addText("Mr. ");
          } else {
            addText("Mrs. ");
          }
          addText(candidate[c].slice(1));
          addText(", ${getAlign(candidate[c][0], false)}");
        }
        if (disbanding == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(8 + (stalinMode ? 1 : 0) * 2, 0);
          addText("Press any key to watch the election unfold.");
          if (MonthWait.current == null) await getKey();
        } else {
          if (MonthWait.current == null) await pauseMs(200);
        }
      }
      int winner = -1;
      bool recount = false;
      for (int l = 0; l < 1000; l++) {
        if (l.remainder(2) == 0 && rng.draw(5) != 0) {
          if (!stalinMode ||
              getSwingVoter(true) != -2 ||
              getSwingVoter(false) == 2) {
            votes[LIBERAL_PARTY]++;
          } else {
            votes[STALINIST_PARTY]++;
          }
        } else if (l.remainder(2) == 1 && rng.draw(5) != 0) {
          if (!stalinMode ||
              getSwingVoter(true) != -2 ||
              getSwingVoter(false) == -2) {
            votes[CONSERVATIVE_PARTY]++;
          } else {
            votes[STALINIST_PARTY]++;
          }
        } else {
          // Get the leanings of an issue voter
          final vote = getSwingVoter(false);
          // If they agree with the Stalinist candidate and Stalinist mode is enabled,
          // cast a vote for the Stalinist candidate
          if (stalinMode && getSwingVoter(true) == -2) {
            votes[STALINIST_PARTY]++;
          } else if (vote >= candidate[LIBERAL_PARTY][0] &&
              vote != candidate[CONSERVATIVE_PARTY][0]) {
            votes[LIBERAL_PARTY]++;
          } else if (vote <= candidate[CONSERVATIVE_PARTY][0] &&
              vote != candidate[LIBERAL_PARTY][0]) {
            votes[CONSERVATIVE_PARTY]++;
          } else {
            votes[rng.draw(2 + (stalinMode ? 1 : 0))]++;
          }
        }
        if (l.remainder(5) == 4) {
          int maxvote = 0;
          for (c = 0; c < 2 + (stalinMode ? 1 : 0); c++) {
            if (votes[c] > maxvote) {
              maxvote = votes[c];
            }
          }
          final eligible = <int>[];
          for (c = 0; c < 2 + (stalinMode ? 1 : 0); c++) {
            if (votes[c] == maxvote) {
              eligible.add(c);
            }
          }
          recount = eligible.length > 1;
          winner = rng.pick(eligible);
          if (canseethings != 0) {
            for (c = 0; c < 2 + (stalinMode ? 1 : 0); c++) {
              if (c == winner) {
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              } else {
                setColor(COLOR_BLACK, COLOR_BLACK, true, false);
              }
              move(8 - (c + 1).remainder(3) * 2, 45);
              addText(votes[c] ~/ 10);
              addChar(46);
              addText(votes[c].remainder(10));
              addChar(37);
              if (c == winner && recount && l == 999) {
                addText(" (After Recount)");
              }
            }
            if (disbanding == 0) {
              if (MonthWait.current == null) await pauseMs(40);
            } else {
              if (MonthWait.current == null) await pauseMs(20);
            }
          }
        }
      }
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(8 + (stalinMode ? 1 : 0) * 2, 0);
        addText("Press any key to continue the elections.   ");
        if (MonthWait.current == null) await getKey();
      }
      // CONSTRUCT EXECUTIVE BRANCH
      if (winner == presParty && execTerm == 1 && autoElection ~/ 8 == 0) {
        execTerm = 2;
      } else {
        if (winner != presParty || execTerm != 1) invalidateFormerPresident();
        presParty = winner;
        execTerm = 1;
        executive[EXEC_PRESIDENT] = candidate[winner][0];
        execName[EXEC_PRESIDENT].setText(candidate[winner].slice(1).toString());
        for (int e = EXEC_PRESIDENT + 1; e < EXECNUM; e++) {
          fillCabinetPost(e);
        }
      }
    }
    if (year.remainder(2) == 0 || (autoElection ~/ 4).remainder(2) != 0) {
      await electionsSenate(year.remainder(6) ~/ 2, canseethings);
    }
    if (year.remainder(2) == 0 || autoElection ~/ 2 != 0) {
      await electionsHouse(canseethings);
    }
    // PROPOSITIONS
    if (canseethings != 0) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Important Propositions ");
      addText(year);
    }
    final prop = <int>[];
    final propdir = <int>[];
    final canlaw = <int>[];
    final pnum = rng.draw(4) + 4;
    final lawtaken = FixedText(27);
    clearValues(lawtaken);
    final lawpriority = List<int>.filled(27, 0);
    clearValues(lawpriority);
    final lawdir = FixedText(27);
    clearValues(lawdir);
    // DETERMINE PROPS
    int pmood = 0;
    int pvote = 0;
    for (l = 0; l < LAWNUM; l++) {
      pmood = publicMood(l);
      pvote = -2;
      for (int i = 0; i < 4; i++) {
        if (rng.draw(100) < pmood) {
          pvote++;
        }
      }
      if (laws[l] < pvote) {
        lawdir[l] = 1;
      }
      if (laws[l] >= pvote) {
        lawdir[l] = -1;
      }
      if (laws[l] == -2) {
        lawdir[l] = 1;
      }
      if (laws[l] == 2) {
        lawdir[l] = -1;
      }
      pvote = (laws[l] + 2) * 25;
      lawpriority[l] =
          (pvote < pmood ? pmood - pvote : pvote - pmood) +
          rng.draw(10) +
          publicInterest[l];
    }
    resizeList(prop, pnum, 0);
    resizeList(propdir, pnum, 0);
    final propnums = <int>[0, 0, 0, 0, 0, 0, 0];
    if (canseethings != 0) {
      for (p = 0; p < pnum; p++) {
        int propnum = 0;
        do {
          switch (p) {
            case 0:
              propnum = 2 * (17 - rng.draw(2) * 6) * (19 - rng.draw(2) * 6);
            case 1:
              propnum = 7 * (17 - rng.draw(2) * 6) * (19 - rng.draw(2) * 6);
            case 2:
              propnum = 3 * (17 - rng.draw(2) * 6) * (19 - rng.draw(2) * 6);
            case 3:
              propnum = 5 * (17 - rng.draw(2) * 6) * (2 - rng.draw(2) * 1);
            case 4:
              propnum = 11 * (17 - rng.draw(2) * 6) * (2 - rng.draw(2) * 1);
            case 5:
              propnum = 13 * (17 - rng.draw(2) * 6) * (2 - rng.draw(2) * 1);
            case 6:
              propnum = 17 * (17 - rng.draw(2) * 6) * (2 - rng.draw(2) * 1);
          }
        } while (propnums.take(p).contains(propnum));
        propnums[p] = propnum;
      }
      sortFirst(propnums, pnum);
    }
    for (p = 0; p < pnum; p++) {
      int maxprior = 0;
      for (l = 0; l < LAWNUM; l++) {
        if (lawpriority[l] > maxprior && lawtaken[l] == 0) {
          maxprior = lawpriority[l];
        }
      }
      canlaw.clear();
      for (l = 0; l < LAWNUM; l++) {
        if (lawpriority[l] == maxprior && lawtaken[l] == 0) {
          canlaw.add(l);
        }
      }
      prop[p] = rng.pick(canlaw);
      lawtaken[prop[p]] = 1;
      propdir[p] = lawdir[prop[p]];
      if (canseethings != 0) {
        move(p * 3 + 2, 0);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText("Proposition ${propnums[p]}${String.fromCharCode(58)}");
        move(p * 3 + 2, 18);
        addText("To ");
        setAlignmentColor(propdir[p], false);
        switch (prop[p]) {
          case LAW_SEXUALFREEDOM:
            if (propdir[p] == 1) {
              addText("Strengthen Reproductive and Sexual Freedom");
            } else {
              addText("Protect Sexual Morality");
            }
          case LAW_ANIMALRESEARCH:
            if (propdir[p] == 1) {
              addText("Limit Animal Cruelty");
            } else {
              addText("Help Scientists Cure Diseases");
            }
          case LAW_POLICEBEHAVIOR:
            if (propdir[p] == 1) {
              addText("Curtail Police Misconduct");
            } else {
              addText("Help Police Fight Crime");
            }
          case LAW_PRIVACY:
            if (propdir[p] == 1) {
              addText("Enhance Privacy Protection");
            } else {
              addText("Promote Transparency and Accountability");
            }
          case LAW_DEATHPENALTY:
            if (propdir[p] == 1) {
              addText("Stop Barbaric Executions");
            } else {
              addText("Deter Criminals via Capital Punishment");
            }
          case LAW_NUCLEARPOWER:
            if (propdir[p] == 1) {
              addText("Prevent Nuclear Meltdowns");
            } else {
              addText("Promote Alternative Energy Sources");
            }
          case LAW_POLLUTION:
            if (propdir[p] == 1) {
              addText("Protect our Environment");
            } else {
              addText("Support American Manufacturing");
            }
          case LAW_LABOR:
            if (propdir[p] == 1) {
              addText("Protect Workers' Rights");
            } else {
              addText("Fight Corrupt Union Thugs");
            }
          case LAW_GAY:
            if (propdir[p] == 1) {
              addText("Fight Homophobic Bigotry in our Laws");
            } else {
              addText("Support the Sanctity of Marriage");
            }
          case LAW_CORPORATE:
            if (propdir[p] == 1) {
              addText("Stop Corporate Criminals");
            } else {
              addText("Help Small Businesses Expand");
            }
          case LAW_FREESPEECH:
            if (propdir[p] == 1) {
              addText("Protect Free Speech");
            } else {
              addText("Limit Hate Speech");
            }
          case LAW_TAX:
            if (propdir[p] == 1) {
              addText("Fight Income Inequality");
            } else {
              addText("Cut Job-Killing Taxes");
            }
          case LAW_FLAGBURNING:
            if (propdir[p] == 1) {
              addText("Limit Prohibitions on Flag Burning");
            } else {
              addText("Protect the Symbol of Our Nation");
            }
          case LAW_GUNCONTROL:
            if (propdir[p] == 1) {
              addText("Prevent Mass Shootings");
            } else {
              addText("Protect our Second Amendment Rights");
            }
          case LAW_WOMEN:
            if (propdir[p] == 1) {
              addText("Promote Gender Equality");
            } else {
              addText("Preserve Traditional Gender Roles");
            }
          case LAW_CIVILRIGHTS:
            if (propdir[p] == 1) {
              addText("Promote Racial Equality");
            } else {
              addText("Fight Reverse Discrimination");
            }
          case LAW_DRUGS:
            if (propdir[p] == 1) {
              addText("Repeal Oppressive Drug Laws");
            } else {
              addText("Fight Drug Trafficking");
            }
          case LAW_IMMIGRATION:
            if (propdir[p] == 1) {
              addText("Protect Immigrant Rights");
            } else {
              addText("Protect our Borders");
            }
          case LAW_ELECTIONS:
            if (propdir[p] == 1) {
              addText("Fight Political Corruption");
            } else {
              addText("Limit Regulation of Political Speech");
            }
          case LAW_MILITARY:
            if (propdir[p] == 1) {
              addText("Shrink the Military-Industrial Complex");
            } else {
              addText("Support our Troops in Defending America");
            }
          case LAW_UNITEDNATIONS:
            if (propdir[p] == 1) {
              addText("Support the United Nations' peacekeeping efforts");
            } else {
              addText("Establish autonomy from the U.N.");
            }
          case LAW_TORTURE:
            if (propdir[p] == 1) {
              addText("Protect Human Rights from Torture");
            } else {
              addText("Enhance Interrogations to Fight Terrorism");
            }
          case LAW_PRISONS:
            if (propdir[p] == 1) {
              if (laws[LAW_PRISONS] == 1) {
                addText("Establish Prison Rehabilitation");
              } else {
                addText("Improve Prison Conditions");
              }
            } else {
              addText("Enhance Prison Security");
            }
          case LAW_BIODIVERSITY:
            if (propdir[p] == 1) {
              addText("Protect Biodiveristy");
            } else {
              addText("Expand Natural Resource Development");
            }
          case LAW_RELIGION:
            if (propdir[p] == 1) {
              addText("Defend Religious Freedom");
            } else {
              addText("Crack Down on Terrorist Sympathizers");
            }
          case LAW_AMERINDIANS:
            if (propdir[p] == 1) {
              addText("Restore ${amerindianName(false)} Freedom");
            } else {
              addText("Reassert our Manifest Destiny");
            }
          case LAW_SUPERHUMANS:
            if (propdir[p] == 1) {
              addText("Protect Mutant Rights");
            } else {
              addText("Guard Against Superhuman Threats");
            }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the elections unfold.");
      if (MonthWait.current == null) await getKey();
    }
    for (p = 0; p < pnum; p++) {
      bool yeswin = false;
      bool recount = false;
      int yesvotes = 0;
      final mood = publicMood(prop[p]);
      for (int l = 0; l < 1000; l++) {
        if (rng.draw(100) < mood ? propdir[p] == 1 : propdir[p] == -1) {
          yesvotes++;
        }
        if (l == 999) {
          if (yesvotes > 500) {
            yeswin = true;
          } else if (yesvotes == 500) {
            yeswin = rng.draw(100) < mood ? propdir[p] == 1 : propdir[p] == -1;
            recount = true;
          }
        }
        if (canseethings != 0 && l.remainder(10) == 9) {
          if (l != 999 && yesvotes > l ~/ 2 || l == 999 && yeswin) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (yesvotes < l ~/ 2 || l == 999) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(p * 3 + 2, 70);
          addText(yesvotes ~/ 10);
          addChar(46);
          addText(yesvotes.remainder(10));
          addText("% Yes");
          if (l != 999 && yesvotes < l ~/ 2 || l == 999 && !yeswin) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (yesvotes > l ~/ 2 || l == 999) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(p * 3 + 3, 70);
          addText((l + 1 - yesvotes) ~/ 10);
          addChar(46);
          addText((l + 1 - yesvotes).remainder(10));
          addText("% No");
          if (MonthWait.current == null) await pauseMs(10);
        }
      }
      if (canseethings != 0 && recount) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(p * 3 + 3, 0);
        addText("A Recount was Necessary");
      }
      if (yeswin) {
        laws[prop[p]] += propdir[p];
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to reflect on what has happened.");
      if (MonthWait.current == null) await getKey();
    }
    autoElection = 0;
  }

  Future<void> electionsSenate(int senmod, int canseethings) async {
    final mood = publicMood(LAW_MOOD) + senateLiberal;
    final stalinmood = publicMood(LAW_STALIN) + senateStalin;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Senate Elections ");
      addText(year);
    }
    int x = 0;
    int y = 2;
    int s = 0;
    for (s = 0; s < SENATENUM; s++) {
      if (senmod != -1 && s.remainder(3) != senmod) {
        continue;
      }
      if (canseethings != 0) {
        setAlignmentColor(senate[s], true);
        textAt(y, x, getAlign(senate[s], false));
      }
      x += 20;
      if (x > 70) {
        x = 0;
        y++;
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the elections unfold.");
      if (MonthWait.current == null) await getKey();
    }
    int vote = 0;
    final change = <int>[0, 0, 0, 0, 0, 0];
    x = 0;
    y = 2;
    for (s = 0; s < SENATENUM; s++) {
      if (senmod != -1 && s.remainder(3) != senmod) {
        continue;
      }
      vote = -2;
      for (int i = 0; i < 4; i++) {
        if (mood > rng.draw(100)) {
          vote++;
        }
      }
      if (stalinMode &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100)) {
        vote = 3;
      }
      change[senate[s] + 2]--;
      if (termLimits) {
        senate[s] = vote;
      } else {
        int vote2 = 0;
        bool first = true;
        do {
          vote2 = -2;
          for (int i = 0; i < 4; i++) {
            if (mood > rng.draw(100)) {
              vote2++;
            }
          }
          if (stalinMode &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100)) {
            vote2 = 3;
          }
          if (first) {
            switch (laws[LAW_ELECTIONS]) {
              case -2:
                if (rng.draw(3) != 0) {
                  vote2 = senate[s];
                }
              case -1:
                if (rng.draw(2) != 0) {
                  vote2 = senate[s];
                }
              case 0:
                if (rng.draw(3) == 0) {
                  vote2 = senate[s];
                }
              case 1:
                if (rng.draw(5) == 0) {
                  vote2 = senate[s];
                }
              case 2:
                if (rng.draw(8) == 0) {
                  vote2 = senate[s];
                }
            }
          }
          first = false;
        } while (vote2 != senate[s] && vote2 != vote);
        senate[s] = vote2;
      }
      change[senate[s] + 2]++;
      if (canseethings != 0) {
        setAlignmentColor(senate[s], true);
        textAt(y, x, "                    ");
        textAt(y, x, getAlign(senate[s], false));
      }
      x += 20;
      if (x > 70) {
        x = 0;
        y++;
      }
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(20, 0);
        addText("Net change:");
        if (stalinMode) {
          addText("   S: ");
          if (change[5] > 0) {
            addText("+");
          }
          addText(change[5]);
        }
        addText("   L+: ");
        if (change[4] > 0) {
          addText("+");
        }
        addText(change[4]);
        addText("   L: ");
        if (change[3] > 0) {
          addText("+");
        }
        addText(change[3]);
        addText("   m: ");
        if (change[2] > 0) {
          addText("+");
        }
        addText(change[2]);
        addText("   C: ");
        if (change[1] > 0) {
          addText("+");
        }
        addText(change[1]);
        addText("   C+: ");
        if (change[0] > 0) {
          addText("+");
        }
        addText(change[0]);
        addText("        ");
        if (disbanding == 0) {
          if (MonthWait.current == null) await pauseMs(30);
        }
      }
    }
    if (canseethings != 0) {
      move(21, 0);
      int winner = 0;
      if (change[5] > 0 &&
          change[5] > change[0] + change[1] &&
          change[5] > change[3] + change[4]) {
        winner = ALIGN_STALINIST;
      } else if (change[0] + change[1] > change[3] + change[4]) {
        if (change[1] < 0 && mood < 25) {
          winner = ALIGN_ARCHCONSERVATIVE;
        } else {
          winner = ALIGN_CONSERVATIVE;
        }
      } else if (change[3] + change[4] > change[0] + change[1]) {
        if (change[3] < 0 && mood > 75) {
          winner = ALIGN_ELITELIBERAL;
        } else {
          winner = ALIGN_LIBERAL;
        }
      } else if (change[0] > 0 && change[4] <= 0 && change[5] <= 0) {
        if (mood < 25) {
          winner = ALIGN_ARCHCONSERVATIVE;
        } else {
          winner = ALIGN_CONSERVATIVE;
        }
      } else if (change[4] > 0 && change[0] <= 0 && change[5] <= 0) {
        if (mood > 75) {
          winner = ALIGN_ELITELIBERAL;
        } else {
          winner = ALIGN_LIBERAL;
        }
      } else if (change[5] > 0 && change[0] <= 0 && change[4] <= 0) {
        winner = ALIGN_STALINIST;
      } else {
        winner = ALIGN_MODERATE;
      }
      switch (winner) {
        case ALIGN_ARCHCONSERVATIVE:
          addText(
            "The \$\$ U.S.A. Flag Eagle \$\$ Conservative Tea Party claims victory!",
          );
        case ALIGN_CONSERVATIVE:
          addText("The Conservative Party claims victory!");
        case ALIGN_MODERATE:
          addText("The next two years promise to be more of the same.");
        case ALIGN_LIBERAL:
          addText("The Liberal Party claims victory!");
        case ALIGN_ELITELIBERAL:
          addText(
            "The Progressive Elite Social Liberal Green Party claims victory!",
          );
        case ALIGN_STALINIST:
          addText("The Stalinist Party claims victory!");
      }
      move(22, 0);
      addText("Press any key to continue the elections.    ");
      if (MonthWait.current == null) await getKey();
    }
  }

  Future<void> electionsHouse(int canseethings) async {
    final mood = publicMood(LAW_MOOD) + houseLiberal;
    final stalinmood = publicMood(LAW_STALIN) + houseStalin;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("House Elections ");
      addText(year);
    }
    int x = 0;
    int y = 2;
    int h = 0;
    for (h = 0; h < HOUSENUM; h++) {
      if (canseethings != 0) {
        move(y, x);
        if (house[h] == -2) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("C+");
        } else if (house[h] == -1) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText("C ");
        } else if (house[h] == 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText("m ");
        } else if (house[h] == 1) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          addText("L ");
        } else if (house[h] == 2) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText("L+");
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("S ");
        }
      }
      x += 3;
      if (x > 78) {
        x = 0;
        y++;
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the elections unfold.");
      if (MonthWait.current == null) await getKey();
    }
    int vote = 0;
    final change = <int>[0, 0, 0, 0, 0, 0];
    x = 0;
    y = 2;
    for (h = 0; h < HOUSENUM; h++) {
      vote = -2;
      for (int i = 0; i < 4; i++) {
        if (mood > rng.draw(100)) {
          vote++;
        }
      }
      if (stalinMode &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100) &&
          stalinmood < rng.draw(100)) {
        vote = 3;
      }
      change[house[h] + 2]--;
      if (termLimits) {
        house[h] = vote;
      } else {
        int vote2 = 0;
        bool first = true;
        do {
          vote2 = -2;
          for (int i = 0; i < 4; i++) {
            if (mood > rng.draw(100)) {
              vote2++;
            }
          }
          if (stalinMode &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100) &&
              stalinmood < rng.draw(100)) {
            vote2 = 3;
          }
          if (first) {
            switch (laws[LAW_ELECTIONS]) {
              case -2:
                if (rng.draw(3) != 0) {
                  vote2 = house[h];
                }
              case -1:
                if (rng.draw(2) != 0) {
                  vote2 = house[h];
                }
              case 0:
                if (rng.draw(3) == 0) {
                  vote2 = house[h];
                }
              case 1:
                if (rng.draw(5) == 0) {
                  vote2 = house[h];
                }
              case 2:
                if (rng.draw(8) == 0) {
                  vote2 = house[h];
                }
            }
          }
          first = false;
        } while (vote2 != house[h] && vote2 != vote);
        house[h] = vote2;
      }
      change[house[h] + 2]++;
      if (canseethings != 0) {
        move(y, x);
        if (house[h] == -2) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("C+");
        } else if (house[h] == -1) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText("C ");
        } else if (house[h] == 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText("m ");
        } else if (house[h] == 1) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          addText("L ");
        } else if (house[h] == 2) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText("L+");
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("S ");
        }
      }
      x += 3;
      if (x > 78) {
        x = 0;
        y++;
      }
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(20, 0);
        addText("Net change:");
        if (stalinMode) {
          addText("   S: ");
          if (change[5] > 0) {
            addText("+");
          }
          addText(change[5]);
        }
        addText("   L+: ");
        if (change[4] > 0) {
          addText("+");
        }
        addText(change[4]);
        addText("   L: ");
        if (change[3] > 0) {
          addText("+");
        }
        addText(change[3]);
        addText("   m: ");
        if (change[2] > 0) {
          addText("+");
        }
        addText(change[2]);
        addText("   C: ");
        if (change[1] > 0) {
          addText("+");
        }
        addText(change[1]);
        addText("   C+: ");
        if (change[0] > 0) {
          addText("+");
        }
        addText(change[0]);
        addText("        ");
        if (disbanding == 0) {
          if (MonthWait.current == null) await pauseMs(5);
        }
      }
    }
    if (canseethings != 0) {
      move(21, 0);
      int winner = 0;
      if (change[5] > 0 &&
          change[5] > change[0] + change[1] &&
          change[5] > change[3] + change[4]) {
        winner = ALIGN_STALINIST;
      } else if (change[0] + change[1] > change[3] + change[4]) {
        if (change[1] < 0 && mood < 25) {
          winner = ALIGN_ARCHCONSERVATIVE;
        } else {
          winner = ALIGN_CONSERVATIVE;
        }
      } else if (change[3] + change[4] > change[0] + change[1]) {
        if (change[3] < 0 && mood > 75) {
          winner = ALIGN_ELITELIBERAL;
        } else {
          winner = ALIGN_LIBERAL;
        }
      } else if (change[0] > 0 && change[4] <= 0 && change[5] <= 0) {
        if (mood < 25) {
          winner = ALIGN_ARCHCONSERVATIVE;
        } else {
          winner = ALIGN_CONSERVATIVE;
        }
      } else if (change[4] > 0 && change[0] <= 0 && change[5] <= 0) {
        if (mood > 75) {
          winner = ALIGN_ELITELIBERAL;
        } else {
          winner = ALIGN_LIBERAL;
        }
      } else if (change[5] > 0 && change[0] <= 0 && change[4] <= 0) {
        winner = ALIGN_STALINIST;
      } else {
        winner = ALIGN_MODERATE;
      }
      switch (winner) {
        case ALIGN_ARCHCONSERVATIVE:
          addText(
            "The \$\$ U.S.A. Flag Eagle \$\$ Conservative Tea Party claims victory!",
          );
        case ALIGN_CONSERVATIVE:
          addText("The Conservative Party claims victory!");
        case ALIGN_MODERATE:
          addText("The next two years promise to be more of the same.");
        case ALIGN_LIBERAL:
          addText("The Liberal Party claims victory!");
        case ALIGN_ELITELIBERAL:
          addText(
            "The Progressive Elite Social Liberal Green Party claims victory!",
          );
        case ALIGN_STALINIST:
          addText("The Stalinist Party claims victory!");
      }
      if (disbanding == 0) {
        move(22, 0);
        addText("Press any key to continue the elections.    ");
        if (MonthWait.current == null) await getKey();
      } else {
        if (MonthWait.current == null) await pauseMs(800);
      }
    }
  }

  Future<void> supremeCourt(int clearformess, int canseethings) async {
    int c = 0;
    int newjustice = 0;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      if (clearformess != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText("The Supreme court is handing down decisions!");
      if (MonthWait.current == null) await getKey();
    }
    // CHANGE THINGS AND REPORT
    if (canseethings != 0) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Supreme Court Watch ");
      addText(year);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    }
    final scase = <int>[];
    final scasedir = <int>[];
    final cnum = rng.draw(5) + 2;
    int bias = 0;
    final lawtaken = FixedText(27);
    clearValues(lawtaken);
    resizeList(scase, cnum, 0);
    resizeList(scasedir, cnum, 0);
    for (c = 0; c < cnum; c++) {
      do {
        scase[c] = rng.draw(LAWNUM);
      } while (lawtaken[scase[c]] != 0);
      lawtaken[scase[c]] = 1;
      // Constitutional bias -- free speech, flag burning, religious freedom issues, supreme court
      // is extra liberal, gun control, supreme court is extra conservative
      if (scase[c] == LAW_FREESPEECH ||
          scase[c] == LAW_FLAGBURNING ||
          scase[c] == LAW_RELIGION) {
        bias = 1;
      } else if (scase[c] == LAW_GUNCONTROL) {
        bias = -1;
      } else {
        bias = 0;
      }
      if (laws[scase[c]] == 2) {
        scasedir[c] = -1;
      } else if (laws[scase[c]] == -2) {
        scasedir[c] = 1;
      } else {
        if (bias != 0) {
          scasedir[c] = bias;
        } else if (rng.draw(2) == 0) {
          scasedir[c] = 1;
        } else {
          scasedir[c] = -1;
        }
      }
      if (canseethings != 0) {
        move(c * 3 + 2, 0);
        final name1 = FixedText(80);
        final name2 = FixedText(80);
        if (rng.draw(5) == 0) {
          name1.setText("United States");
        } else {
          lastName(name1, false);
        }
        lastName(name2, false);
        if ((scase[c] == LAW_LABOR ||
                scase[c] == LAW_CORPORATE ||
                scase[c] == LAW_ANIMALRESEARCH ||
                scase[c] == LAW_POLLUTION) &&
            rng.draw(5) == 0) {
          lastName(name2, true);
          switch (rng.draw(5)) {
            case 0:
              name2.append(", Inc.");
            case 1:
              name2.append(", L.L.C.");
            case 2:
              name2.append(" Corp.");
            case 3:
              name2.append(" Co.");
            case 4:
              name2.append(", Ltd.");
          }
        }
        addText(name1);
        addText(" vs. ");
        addText(name2);
        move(c * 3 + 3, 0);
        addText("A Decision could ");
        if (scasedir[c] == 1) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        }
        switch (scase[c]) {
          case LAW_SEXUALFREEDOM:
            if (scasedir[c] == 1) {
              addText("Strengthen Reproductive and Sexual Freedom");
            } else {
              addText("Protect the Unborn Child and Sexual Morality");
            }
          case LAW_ANIMALRESEARCH:
            if (scasedir[c] == 1) {
              addText("Limit Animal Cruelty");
            } else {
              addText("Help Scientists Cure Diseases");
            }
          case LAW_POLICEBEHAVIOR:
            if (scasedir[c] == 1) {
              addText("Curtail Police Misconduct");
            } else {
              addText("Help Police Fight Crime");
            }
          case LAW_PRIVACY:
            if (scasedir[c] == 1) {
              addText("Enhance Privacy Protection");
            } else {
              addText("Promote Transparency and Accountability");
            }
          case LAW_DEATHPENALTY:
            if (scasedir[c] == 1) {
              addText("Stop Barbaric Executions");
            } else {
              addText("Deter Criminals via Capital Punishment");
            }
          case LAW_NUCLEARPOWER:
            if (scasedir[c] == 1) {
              addText("Prevent Nuclear Meltdowns");
            } else {
              addText("Promote Alternative Energy Sources");
            }
          case LAW_POLLUTION:
            if (scasedir[c] == 1) {
              addText("Protect our Environment");
            } else {
              addText("Support American Manufacturing");
            }
          case LAW_LABOR:
            if (scasedir[c] == 1) {
              addText("Protect Workers' Rights");
            } else {
              addText("Fight Corrupt Union Thugs");
            }
          case LAW_GAY:
            if (scasedir[c] == 1) {
              addText("Fight Homophobic Bigotry in our Laws");
            } else {
              addText("Support the Sanctity of Marriage");
            }
          case LAW_CORPORATE:
            if (scasedir[c] == 1) {
              addText("Stop Corporate Criminals");
            } else {
              addText("Help Small Businesses Expand");
            }
          case LAW_FREESPEECH:
            if (scasedir[c] == 1) {
              addText("Protect Free Speech");
            } else {
              addText("Limit Hate Speech");
            }
          case LAW_TAX:
            if (scasedir[c] == 1) {
              addText("Fight Income Inequality");
            } else {
              addText("Cut Job-Killing Taxes");
            }
          case LAW_FLAGBURNING:
            if (scasedir[c] == 1) {
              addText("Limit Prohibitions on Flag Burning");
            } else {
              addText("Protect the Symbol of Our Nation");
            }
          case LAW_GUNCONTROL:
            if (scasedir[c] == 1) {
              addText("Prevent Mass Shootings");
            } else {
              addText("Protect our Second Amendment Rights");
            }
          case LAW_WOMEN:
            if (scasedir[c] == 1) {
              addText("Promote Gender Equality");
            } else {
              addText("Preserve Traditional Gender Roles");
            }
          case LAW_CIVILRIGHTS:
            if (scasedir[c] == 1) {
              addText("Promote Racial Equality");
            } else {
              addText("Fight Reverse Discrimination");
            }
          case LAW_DRUGS:
            if (scasedir[c] == 1) {
              addText("Repeal Oppressive Drug Laws");
            } else {
              addText("Fight Drug Trafficking");
            }
          case LAW_IMMIGRATION:
            if (scasedir[c] == 1) {
              addText("Protect Immigrant Rights");
            } else {
              addText("Protect our Borders");
            }
          case LAW_ELECTIONS:
            if (scasedir[c] == 1) {
              addText("Fight Political Corruption");
            } else {
              addText("Limit Regulation of Political Speech");
            }
          case LAW_MILITARY:
            if (scasedir[c] == 1) {
              addText("Shrink the Military-Industrial Complex");
            } else {
              addText("Support our Troops in Defending America");
            }
          case LAW_UNITEDNATIONS:
            if (scasedir[c] == 1) {
              addText("Support the United Nations' peacekeeping efforts");
            } else {
              addText("Establish autonomy from the U.N.");
            }
          case LAW_TORTURE:
            if (scasedir[c] == 1) {
              addText("Protect Human Rights from Torture");
            } else {
              addText("Enhance Interrogations to Fight Terrorism");
            }
          case LAW_PRISONS:
            if (scasedir[c] == 1) {
              if (laws[LAW_PRISONS] == 1) {
                addText("Establish Prison Rehabilitation");
              } else {
                addText("Improve Prison Conditions");
              }
            } else {
              addText("Enhance Prison Security");
            }
          case LAW_BIODIVERSITY:
            if (scasedir[c] == 1) {
              addText("Protect Biodiveristy");
            } else {
              addText("Expand Natural Resource Development");
            }
          case LAW_RELIGION:
            if (scasedir[c] == 1) {
              addText("Defend Religious Freedom");
            } else {
              addText("Crack Down on Terrorist Sympathizers");
            }
          case LAW_AMERINDIANS:
            if (scasedir[c] == 1) {
              addText("Restore ${amerindianName(false)} Freedom");
            } else {
              addText("Reassert our Manifest Destiny");
            }
          case LAW_SUPERHUMANS:
            if (scasedir[c] == 1) {
              addText("Protect Mutant Rights");
            } else {
              addText("Guard Against Superhuman Threats");
            }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        if (MonthWait.current == null) refresh();
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the decisions unfold.");
      if (MonthWait.current == null) await getKey();
    }
    for (c = 0; c < cnum; c++) {
      int yeswin = 0;
      int yesvotes = 0;
      int vote = 0;
      // Constitutional bias -- free speech, flag burning, religious freedom issues, supreme court
      // is extra liberal, gun control, supreme court is extra conservative
      // "All court justices will vote according to alignment and bias and do not consult
      // popular opinion...---Servant Corps"
      if (scase[c] == LAW_FREESPEECH ||
          scase[c] == LAW_FLAGBURNING ||
          scase[c] == LAW_RELIGION) {
        bias = 1;
      } else if (scase[c] == LAW_GUNCONTROL) {
        bias = -1;
      } else {
        bias = 0;
      }
      for (int l = 0; l < COURTNUM; l++) {
        vote = court[l];
        if (vote == ALIGN_STALINIST) {
          if (stalinView(scase[c], true)) {
            vote = ALIGN_ELITELIBERAL;
          } else {
            vote = ALIGN_ARCHCONSERVATIVE;
          }
        }
        if (vote >= -1 && vote <= 1) {
          vote += bias;
        }
        if (laws[scase[c]] > vote && scasedir[c] == -1) {
          yesvotes++;
        }
        if (laws[scase[c]] < vote && scasedir[c] == 1) {
          yesvotes++;
        }
        if (l == COURTNUM - 1 && yesvotes >= COURTMAJORITY) {
          yeswin = 1;
        }
        if (canseethings != 0) {
          if (l == COURTNUM - 1 && yeswin != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == COURTNUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 2, 63);
          addText(yesvotes);
          addText(" for Change");
          if (l == COURTNUM - 1 && yeswin == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == COURTNUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 3, 63);
          addText(l + 1 - yesvotes);
          addText(" for Status Quo");
          if (MonthWait.current == null) await pauseMs(60);
        }
      }
      if (yeswin != 0) {
        laws[scase[c]] += scasedir[c];
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to reflect on what has happened.");
      if (MonthWait.current == null) await getKey();
    }
    // CHANGE A JUSTICE 40% OF THE TIME
    if (autoCourt < 2 && rng.draw(10) < 4) {
      newjustice = 1;
    } else if (autoCourt == 3) {
      newjustice = 1;
    } else {
      newjustice = 0;
    }
    if (newjustice != 0) {
      if (canseethings != 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("Changing the Guard!");
      }
      final j = rng.draw(COURTNUM);
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(2, 0);
        addText("Justice ");
        addText(courtName[j]);
        addText(", ");
        addText(getAlign(court[j], false));
        addText(", is stepping down.");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(7, 0);
        addText("Press any key to see what happens.");
        if (MonthWait.current == null) await getKey();
      }
      final president =
          (executive[EXEC_PRESIDENT] == ALIGN_STALINIST
                  ? -3
                  : executive[EXEC_PRESIDENT])
              .toDouble();
      double sen = 0;
      for (int s = 0; s < 100; s++) {
        sen = float32(
          sen + (senate[s] == ALIGN_STALINIST ? -3 : senate[s]).toDouble(),
        );
      }
      sen = float32(sen / 100.0);
      double consensus = float32(float32(president + sen) * 0.5);
      // Terra Vitae cheat code effects
      if (float32(consensus + float32(courtStalin.toDouble() / 100.0)) <
          -2.0999999) {
        consensus = -3.0;
      } else if (float32(consensus + float32(courtLiberal.toDouble() / 100.0)) >
          -2.0) {
        consensus = float32(
          consensus + float32(courtLiberal.toDouble() / 100.0),
        );
      } else {
        consensus = -2.0;
      }
      if (consensus < -2.0999999) {
        court[j] = ALIGN_STALINIST;
      } else if (consensus < -1.5) {
        court[j] = ALIGN_ARCHCONSERVATIVE;
      } else if (consensus < -0.5) {
        court[j] = ALIGN_CONSERVATIVE;
      } else if (consensus < 0.5) {
        court[j] = ALIGN_MODERATE;
      } else if (consensus < 1.5) {
        court[j] = ALIGN_LIBERAL;
      } else {
        court[j] = ALIGN_ELITELIBERAL;
      }
      do {
        if (court[j] == ALIGN_ARCHCONSERVATIVE) {
          generateName(courtName[j], GENDER_WHITEMALEPATRIARCH);
        } else {
          generateName(courtName[j], GENDER_NEUTRAL);
        }
      } while (courtName[j].length > 20);
      if (canseethings != 0) {
        move(4, 0);
        addText("After much debate and televised testimony, a new justice,");
        move(5, 0);
        if (court[j] == ALIGN_STALINIST) {
          addText("Comrade ");
        } else {
          addText("the Honorable ");
        }
        addText(courtName[j]);
        addText(", ");
        addText(getAlign(court[j], false));
        addText(", is appointed to the bench.");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(7, 0);
        addText("Press any key to reflect on what has happened.");
        if (MonthWait.current == null) await getKey();
      }
    }
    autoCourt = 0;
  }

  // Some politicians listen to public opinion, but no politician will radically deviate from their alignment.
  // More extreme politicians are less likely to deviate from their views. Moderates always consult public opinion.
  int determinePoliticianVote(int alignment, int law, int mood) {
    int vote = alignment;
    if (vote == ALIGN_STALINIST) {
      // Stalinist -- Will not accept public opinion
      if (stalinView(law, true)) {
        vote = ALIGN_ELITELIBERAL;
      } else {
        vote = ALIGN_ARCHCONSERVATIVE;
      }
    } else if (vote == -2 || vote == 2) {
      // This legislator votes along party lines.
    } else if (vote == -1 || vote == 1) {
      // Partisan -- Listens to public opinion, but won't accept opposing views
      vote = -2;
      for (int i = 0; i < 4; i++) {
        if (rng.draw(100) < mood) {
          vote++;
        }
      }
      if ((vote - alignment).abs() > 1) {
        vote = 0;
      }
    } else if (vote == 0) {
      // Moderate -- Listens to public opinion, but won't accept either extreme
      vote = -2;
      for (int i = 0; i < 4; i++) {
        if (rng.draw(100) < mood) {
          vote++;
        }
      }
      if (vote.abs() > 1) {
        vote = (vote ~/ 2).toSigned(8);
      }
    }
    return vote;
  }

  Future<void> congress(int clearformess, int canseethings) async {
    int l = 0;
    int c = 0;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      if (clearformess != 0) {
        erase();
      } else {
        makeDelimiter(8, 0);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText("Congress is acting on legislation!");
      if (MonthWait.current == null) await getKey();
    }
    // CHANGE THINGS AND REPORT
    if (canseethings != 0) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Legislative Agenda ");
      addText(year);
    }
    final bill = <int>[];
    final billdir = <int>[];
    final killbill = <int>[];
    final cnum = rng.draw(3) + 1;
    final lawtaken = FixedText(27);
    clearValues(lawtaken);
    final lawpriority = List<int>.filled(27, 0);
    clearValues(lawpriority);
    final lawdir = FixedText(27);
    clearValues(lawdir);
    // DETERMINE BILLS
    int pup = 0;
    int pdown = 0;
    int pprior = 0;
    for (l = 0; l < LAWNUM; l++) {
      pup = 0;
      pdown = 0;
      pprior = 0;
      // Consult House
      for (int cl = 0; cl < HOUSENUM; cl++) {
        int housealign = house[cl];
        if (housealign == ALIGN_STALINIST) {
          if (stalinView(l, true)) {
            housealign = ALIGN_ELITELIBERAL;
          } else {
            housealign = ALIGN_ARCHCONSERVATIVE;
          }
        }
        if (laws[l] < housealign) {
          pup++;
        } else if (laws[l] > housealign) {
          pdown++;
        }
        pprior += housealign < laws[l]
            ? laws[l] - housealign
            : housealign - laws[l];
      }
      // Consult Senate
      for (int sl = 0; sl < SENATENUM; sl++) {
        int senatealign = senate[sl];
        if (senatealign == ALIGN_STALINIST) {
          if (stalinView(l, true)) {
            senatealign = ALIGN_ELITELIBERAL;
          } else {
            senatealign = ALIGN_ARCHCONSERVATIVE;
          }
        }
        if (laws[l] < senatealign) {
          pup += 4;
        } else if (laws[l] > senatealign) {
          pdown += 4;
        }
        pprior +=
            (senatealign < laws[l]
                ? laws[l] - senatealign
                : senatealign - laws[l]) *
            4;
      }
      // Consult Public Opinion
      final mood = publicMood(l);
      int publicPosition = -2;
      for (int i = 0; i < 4; i++) {
        if (10 + 20 * i < mood) {
          publicPosition++;
        }
      }
      if (laws[l] < publicPosition) {
        pup += 600;
      }
      if (laws[l] > publicPosition) {
        pdown += 600;
      }
      pprior +=
          (publicPosition < laws[l]
              ? laws[l] - publicPosition
              : publicPosition - laws[l]) *
          600;
      if (pup > pdown) {
        lawdir[l] = 1;
      } else if (pup == pdown) {
        lawdir[l] = (rng.draw(2) * 2 - 1).toSigned(8);
      } else {
        lawdir[l] = -1;
      }
      if (laws[l] == -2) {
        lawdir[l] = 1;
      }
      if (laws[l] == 2) {
        lawdir[l] = -1;
      }
      // CALC PRIORITY
      lawpriority[l] = pprior;
    }
    final canlaw = <int>[];
    resizeList(bill, cnum, 0);
    resizeList(billdir, cnum, 0);
    resizeList(killbill, cnum, 0);
    for (c = 0; c < cnum; c++) {
      killbill[c] = BILL_PASSED_CONGRESS;
      int maxprior = 0;
      for (l = 0; l < LAWNUM; l++) {
        if (lawpriority[l] > maxprior && lawtaken[l] == 0) {
          maxprior = lawpriority[l];
        }
      }
      canlaw.clear();
      for (l = 0; l < LAWNUM; l++) {
        if (lawpriority[l] == maxprior && lawtaken[l] == 0) {
          canlaw.add(l);
        }
      }
      bill[c] = rng.pick(canlaw);
      lawtaken[bill[c]] = 1;
      billdir[c] = lawdir[bill[c]];
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(c * 3 + 2, 0);
        addText("Joint Resolution ");
        addText(year);
        addChar(Key.minus);
        addText(c + 1);
        move(c * 3 + 3, 0);
        addText("To ");
        if (billdir[c] == 1) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        }
        switch (bill[c]) {
          case LAW_SEXUALFREEDOM:
            if (billdir[c] == 1) {
              addText("Strengthen Reproductive and Sexual Freedom");
            } else {
              addText("Protect the Unborn Child and Sexual Morality");
            }
          case LAW_ANIMALRESEARCH:
            if (billdir[c] == 1) {
              addText("Limit Animal Cruelty");
            } else {
              addText("Help Scientists Cure Diseases");
            }
          case LAW_POLICEBEHAVIOR:
            if (billdir[c] == 1) {
              addText("Curtail Police Misconduct");
            } else {
              addText("Help Police Fight Crime");
            }
          case LAW_PRIVACY:
            if (billdir[c] == 1) {
              addText("Enhance Privacy Protection");
            } else {
              addText("Promote Transparency and Accountability");
            }
          case LAW_DEATHPENALTY:
            if (billdir[c] == 1) {
              addText("Stop Barbaric Executions");
            } else {
              addText("Deter Criminals via Capital Punishment");
            }
          case LAW_NUCLEARPOWER:
            if (billdir[c] == 1) {
              addText("Prevent Nuclear Meltdowns");
            } else {
              addText("Promote Alternative Energy Sources");
            }
          case LAW_POLLUTION:
            if (billdir[c] == 1) {
              addText("Protect our Environment");
            } else {
              addText("Support American Manufacturing");
            }
          case LAW_LABOR:
            if (billdir[c] == 1) {
              addText("Protect Workers' Rights");
            } else {
              addText("Fight Corrupt Union Thugs");
            }
          case LAW_GAY:
            if (billdir[c] == 1) {
              addText("Fight Homophobic Bigotry in our Laws");
            } else {
              addText("Support the Sanctity of Marriage");
            }
          case LAW_CORPORATE:
            if (billdir[c] == 1) {
              addText("Stop Corporate Criminals");
            } else {
              addText("Help Small Businesses Expand");
            }
          case LAW_FREESPEECH:
            if (billdir[c] == 1) {
              addText("Protect Free Speech");
            } else {
              addText("Limit Hate Speech");
            }
          case LAW_TAX:
            if (billdir[c] == 1) {
              addText("Fight Income Inequality");
            } else {
              addText("Cut Job-Killing Taxes");
            }
          case LAW_FLAGBURNING:
            if (billdir[c] == 1) {
              addText("Limit Prohibitions on Flag Burning");
            } else {
              addText("Protect the Symbol of Our Nation");
            }
          case LAW_GUNCONTROL:
            if (billdir[c] == 1) {
              addText("Prevent Mass Shootings");
            } else {
              addText("Protect our Second Amendment Rights");
            }
          case LAW_WOMEN:
            if (billdir[c] == 1) {
              addText("Promote Gender Equality");
            } else {
              addText("Preserve Traditional Gender Roles");
            }
          case LAW_CIVILRIGHTS:
            if (billdir[c] == 1) {
              addText("Promote Racial Equality");
            } else {
              addText("Fight Reverse Discrimination");
            }
          case LAW_DRUGS:
            if (billdir[c] == 1) {
              addText("Repeal Oppressive Drug Laws");
            } else {
              addText("Fight Drug Trafficking");
            }
          case LAW_IMMIGRATION:
            if (billdir[c] == 1) {
              addText("Protect Immigrant Rights");
            } else {
              addText("Protect our Borders");
            }
          case LAW_ELECTIONS:
            if (billdir[c] == 1) {
              addText("Fight Political Corruption");
            } else {
              addText("Limit Regulation of Political Speech");
            }
          case LAW_MILITARY:
            if (billdir[c] == 1) {
              addText("Shrink the Military-Industrial Complex");
            } else {
              addText("Support our Troops in Defending America");
            }
          case LAW_UNITEDNATIONS:
            if (billdir[c] == 1) {
              addText("Support the United Nations' peacekeeping efforts");
            } else {
              addText("Establish autonomy from the U.N.");
            }
          case LAW_TORTURE:
            if (billdir[c] == 1) {
              addText("Protect Human Rights from Torture");
            } else {
              addText("Enhance Interrogations to Fight Terrorism");
            }
          case LAW_PRISONS:
            if (billdir[c] == 1) {
              if (laws[LAW_PRISONS] == 1) {
                addText("Establish Prison Rehabilitation");
              } else {
                addText("Improve Prison Conditions");
              }
            } else {
              addText("Enhance Prison Security");
            }
          case LAW_BIODIVERSITY:
            if (billdir[c] == 1) {
              addText("Protect Biodiveristy");
            } else {
              addText("Expand Natural Resource Development");
            }
          case LAW_RELIGION:
            if (billdir[c] == 1) {
              addText("Defend Religious Freedom");
            } else {
              addText("Crack Down on Terrorist Sympathizers");
            }
          case LAW_AMERINDIANS:
            if (billdir[c] == 1) {
              addText("Restore ${amerindianName(false)} Freedom");
            } else {
              addText("Reassert our Manifest Destiny");
            }
          case LAW_SUPERHUMANS:
            if (billdir[c] == 1) {
              addText("Protect Mutant Rights");
            } else {
              addText("Guard Against Superhuman Threats");
            }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        if (MonthWait.current == null) refresh();
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the votes unfold.");
      if (MonthWait.current == null) await getKey();
      move(0, 62);
      addText("House");
      move(0, 70);
      addText("Senate");
    }
    for (c = 0; c < cnum; c++) {
      int yeswinH = 0;
      int yeswinS = 0;
      int yesvotesH = 0;
      int yesvotesS = 0;
      int vote = 0;
      int s = 0;
      final billMood = publicMood(bill[c]);
      for (int l = 0; l < HOUSENUM; l++) {
        vote = determinePoliticianVote(house[l], bill[c], billMood);
        if (laws[bill[c]] > vote && billdir[c] == -1) {
          yesvotesH++;
        }
        if (laws[bill[c]] < vote && billdir[c] == 1) {
          yesvotesH++;
        }
        if (l == HOUSENUM - 1) {
          if (yesvotesH >= HOUSEMAJORITY) {
            yeswinH = 1;
          }
          if (yesvotesH >= HOUSESUPERMAJORITY) {
            killbill[c] = BILL_OVERRIDE_VETO;
          }
        }
        if (canseethings != 0) {
          if (l == HOUSENUM - 1 && yeswinH != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 2, 62);
          addText(yesvotesH);
          addText(" Yea");
          if (l == HOUSENUM - 1 && yeswinH == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 3, 62);
          addText(l + 1 - yesvotesH);
          addText(" Nay");
        }
        if (l.remainder(4) == 0 && s < SENATENUM) {
          vote = determinePoliticianVote(senate[s++], bill[c], billMood);
          if (laws[bill[c]] > vote && billdir[c] == -1) {
            yesvotesS++;
          }
          if (laws[bill[c]] < vote && billdir[c] == 1) {
            yesvotesS++;
          }
        }
        if (l == HOUSENUM - 1) {
          if (yesvotesS >= SENATEMAJORITY) {
            yeswinS = 1;
          }
          if (yesvotesS < SENATESUPERMAJORITY &&
              killbill[c] == BILL_OVERRIDE_VETO) {
            killbill[c] = BILL_PASSED_CONGRESS;
          }
          if (yesvotesS == SENATEMAJORITY - 1) {
            int vote = 0;
            if (executive[EXEC_VP] >= -1 && executive[EXEC_VP] <= 1 ||
                executive[EXEC_PRESIDENT] >= -1 &&
                    executive[EXEC_PRESIDENT] <= 1) {
              vote =
                  (executive[EXEC_PRESIDENT] +
                      executive[EXEC_VP] +
                      executive[EXEC_STATE] +
                      executive[EXEC_ATTORNEY] +
                      rng.draw(9) -
                      4) ~/
                  4;
            } else {
              vote = executive[EXEC_VP];
              if (vote == ALIGN_STALINIST) {
                if (stalinView(bill[c], true)) {
                  vote = ALIGN_ELITELIBERAL;
                } else {
                  vote = ALIGN_ARCHCONSERVATIVE;
                }
              }
            }
            if (laws[bill[c]] > vote && billdir[c] == -1) {
              yeswinS = 1;
            }
            if (laws[bill[c]] < vote && billdir[c] == 1) {
              yeswinS = 1;
            }
            // ASSURED SIGNING BY PRESIDENT IF VP VOTED YES
            if (yeswinS != 0) {
              killbill[c] = BILL_SIGNED;
            }
          }
        }
        if (canseethings != 0) {
          if (l == HOUSENUM - 1 && yeswinS != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 2, 70);
          addText(yesvotesS);
          addText(" Yea");
          if (l == HOUSENUM - 1 &&
              yesvotesS == SENATEMAJORITY - 1 &&
              yeswinS != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(c * 3 + 2, 78);
            addText("VP");
          }
          if (l == HOUSENUM - 1 && yeswinS == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(c * 3 + 3, 70);
          addText(s - yesvotesS);
          addText(" Nay");
          if (l == HOUSENUM - 1 &&
              yesvotesS == SENATEMAJORITY - 1 &&
              yeswinS == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(c * 3 + 3, 78);
            addText("VP");
          }
          if (l.remainder(5) == 0) {
            if (MonthWait.current == null) await pauseMs(5);
          }
        }
      }
      if (yeswinH == 0 || yeswinS == 0) {
        killbill[c] = BILL_FAILED;
      }
    }
    int havebill = 0;
    for (c = 0; c < cnum; c++) {
      if (killbill[c] != BILL_FAILED) {
        havebill++;
      }
    }
    if (havebill != 0) {
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(23, 0);
        addText("Press any key to watch the President.                   ");
        if (MonthWait.current == null) await getKey();
        move(0, 35);
        addText("President");
        if (MonthWait.current == null) await pauseMs(500);
      }
      for (int c = 0; c < bill.length; c++) {
        if (killbill[c] != BILL_FAILED) {
          int vote = 0;
          if (executive[EXEC_PRESIDENT] >= -1 &&
              executive[EXEC_PRESIDENT] <= 1) {
            vote =
                (executive[EXEC_PRESIDENT] +
                    executive[EXEC_VP] +
                    executive[EXEC_STATE] +
                    executive[EXEC_ATTORNEY] +
                    rng.draw(9) -
                    4) ~/
                4;
          } else {
            vote = executive[EXEC_PRESIDENT];
            if (vote == ALIGN_STALINIST) {
              if (stalinView(bill[c], true)) {
                vote = ALIGN_ELITELIBERAL;
              } else {
                vote = ALIGN_ARCHCONSERVATIVE;
              }
            }
          }
          if (laws[bill[c]] > vote && billdir[c] == -1 ||
              laws[bill[c]] < vote && billdir[c] == 1) {
            killbill[c] = BILL_SIGNED;
          }
        }
        if (canseethings != 0) {
          move(c * 3 + 2, 35);
          if (killbill[c] == BILL_SIGNED) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(execName[EXEC_PRESIDENT]);
          } else if (killbill[c] == BILL_FAILED) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            addText("Dead in Congress");
          } else if (killbill[c] == BILL_OVERRIDE_VETO) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("FORCED BY CONGRESS");
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText("*** VETO ***");
          }
          if (MonthWait.current == null) await pauseMs(500);
        }
        if (killbill[c] == BILL_SIGNED || killbill[c] == BILL_OVERRIDE_VETO) {
          laws[bill[c]] += billdir[c];
        }
      }
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(23, 0);
        addText("Press any key to reflect on what has happened.    ");
        if (MonthWait.current == null) await getKey();
      }
    } else if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("None of the items made it to the President's desk.");
      move(24, 0);
      addText("Press any key to reflect on what has happened.    ");
      if (MonthWait.current == null) await getKey();
    }
    // CONGRESS CONSTITUTION CHANGES
    final housemake = <int>[0, 0, 0, 0, 0, 0];
    for (int h = 0; h < HOUSENUM; h++) {
      housemake[house[h] + 2]++;
    }
    final senatemake = <int>[0, 0, 0, 0, 0, 0];
    for (int s = 0; s < SENATENUM; s++) {
      senatemake[senate[s] + 2]++;
    }
    // Throw out non-L+ Justices?
    bool tossj = false;
    for (int j = 0; j < COURTNUM; j++) {
      if (court[j] != ALIGN_ELITELIBERAL) {
        tossj = true;
      }
    }
    if (housemake[4] + housemake[3] ~/ 2 >= HOUSESUPERMAJORITY &&
        senatemake[4] + senatemake[3] ~/ 2 >= SENATESUPERMAJORITY &&
        tossj &&
        !noCourtPurge) {
      await tossJustices(canseethings);
    }
    // Purge Congress, implement term limits, and hold new elections?
    if ((housemake[4] + housemake[3] ~/ 2 < HOUSESUPERMAJORITY ||
            senatemake[4] + senatemake[3] ~/ 2 < SENATESUPERMAJORITY) &&
        publicMood(-1) > 80 &&
        !noTermLimit) {
      await amendmentTermlimits(canseethings);
    }
    // LET ARCH-CONSERVATIVES REPEAL THE CONSTITUTION AND LOSE THE GAME?
    if (housemake[0] >= HOUSESUPERMAJORITY &&
        senatemake[0] >= SENATESUPERMAJORITY) {
      await reaganify(canseethings);
    }
    // LET STALINISTS REPEAL THE CONSTITUTION AND LOSE THE GAME?
    if (housemake[5] >= HOUSESUPERMAJORITY &&
        senatemake[5] >= SENATESUPERMAJORITY) {
      await stalinize(canseethings);
    }
  }

  int get necCorruptionStrength {
    final defeats = necDefeats.fold<int>(0, (sum, count) => sum + count);
    return math.max(
      0,
      (globalDifficultyCounter ~/ 60 - math.sqrt(defeats)).truncate(),
    );
  }

  Future<void> secretNecBehavior(int canseethings) async {
    const totalcorrupt = 12;
    const conscorrupt = 4;
    const modcorrupt = 8;
    const libcorrupt = 16;
    int x = 0;
    int y = 0;
    int aligncolor = 0;
    final alignname = FixedText(50);
    final necStrength = necCorruptionStrength;
    // EXECUTIVE
    if (rng.draw(totalcorrupt * NEC_STRENGTH_MAXIMUM) < necStrength) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("An insidious conspiracy is corrupting the Executive Branch!");
      for (int i = 0; i < 8; i++) {
        if (canseethings != 0) {
          if (i == 4) {
            move(15, 0);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Press any key to watch what happens.");
            await acknowledgeRaw();
          }
        }
        // Second loop
        if (i - 4 >= 0) {
          if (executive[i - 4] == ALIGN_CONSERVATIVE &&
              rng.draw(conscorrupt * 2) == 0) {
            executive[i - 4] = ALIGN_ARCHCONSERVATIVE;
          } else if (executive[i - 4] == ALIGN_MODERATE &&
              rng.draw(modcorrupt * 2) == 0 &&
              presParty == CONSERVATIVE_PARTY) {
            executive[i - 4] = ALIGN_CONSERVATIVE;
          } else if (executive[i - 4] == ALIGN_LIBERAL &&
              rng.draw(conscorrupt * 2) == 0) {
            executive[i - 4] = ALIGN_MODERATE;
          }
        }
        if (executive[i.remainder(4)] == ALIGN_ARCHCONSERVATIVE) {
          aligncolor = COLOR_RED;
          alignname.setText("Arch-Conservative");
        } else if (executive[i.remainder(4)] == ALIGN_CONSERVATIVE) {
          aligncolor = COLOR_MAGENTA;
          alignname.setText("Conservative");
        } else if (executive[i.remainder(4)] == ALIGN_MODERATE) {
          aligncolor = COLOR_MAGENTA;
          alignname.setText("Moderate");
        } else if (executive[i.remainder(4)] == ALIGN_LIBERAL) {
          aligncolor = COLOR_CYAN;
          alignname.setText("Liberal");
        } else if (executive[i.remainder(4)] == ALIGN_ELITELIBERAL) {
          aligncolor = COLOR_GREEN;
          alignname.setText("Elite-Liberal");
        } else if (executive[i.remainder(4)] == ALIGN_STALINIST) {
          aligncolor = COLOR_RED;
          alignname.setText("Stalinist");
        } else {
          aligncolor = COLOR_WHITE;
          alignname.setText("Buggy");
        }
        y = i.remainder(4) + 5;
        x = 0;
        setColor(aligncolor, COLOR_BLACK, true, false);
        move(y, x);
        addText("                                                       ");
        move(y, x);
        if (i.remainder(4) == 0) {
          addText("President");
        } else if (i.remainder(4) == 1) {
          addText("V. P.");
        } else if (i.remainder(4) == 2) {
          addText("Sec. State");
        } else {
          addText("Attor. Gen.");
        }
        addText(execName[i.remainder(4)]);
        x += 40;
        move(y, x);
        addText("                                                       ");
        move(y, x);
        addText(alignname);
        if (i == 7 && canseethings != 0) {
          move(15, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText("Press any key to reflect on what has happened.");
          await acknowledgeRaw("The NEC interfered with the executive branch.");
        }
      }
    }
    // SENATE
    if (rng.draw(totalcorrupt * NEC_STRENGTH_MAXIMUM) < necStrength) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("An insidious conspiracy is corrupting the U. S. Senate!");
      await acknowledgeRaw();
      for (int senmod = 0; senmod < 3; senmod++) {
        erase();
        for (int s = 0, x = 0, y = 5; s < SENATENUM; s++) {
          if (senmod != -1 && s.remainder(3) != senmod) {
            continue;
          }
          setAlignmentColor(senate[s], true);
          textAt(y, x, getAlign(senate[s], false));
          x += 20;
          if (x > 70) {
            x = 0;
            y++;
          }
        }
        if (canseethings != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(23, 0);
          addText("Press any key to watch the corruption's effects.");
          await acknowledge();
        }
        for (int s = 0, x = 0, y = 5; s < SENATENUM; s++) {
          final change = <int>[0, 0, 0, 0, 0, 0];
          if (senmod != -1 && s.remainder(3) != senmod) {
            continue;
          }
          if (senate[s] == ALIGN_CONSERVATIVE && rng.draw(conscorrupt) == 0) {
            senate[s] = ALIGN_ARCHCONSERVATIVE;
            change[0]++;
            change[1]--;
          } else if (senate[s] == ALIGN_MODERATE && rng.draw(modcorrupt) == 0) {
            senate[s] = ALIGN_CONSERVATIVE;
            change[1]++;
            change[2]--;
          } else if (senate[s] == ALIGN_LIBERAL && rng.draw(libcorrupt) == 0) {
            senate[s] = ALIGN_STALINIST;
            change[5]++;
            change[3]--;
          }
          setAlignmentColor(senate[s], true);
          textAt(y, x, "                    ");
          textAt(y, x, getAlign(senate[s], false));
          x += 20;
          if (x > 70) {
            x = 0;
            y++;
          }
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(20, 0);
          addText("Net change:");
          addText("   S: ");
          if (change[5] > 0) {
            addText("+");
          }
          addText(change[5]);
          addText("   L+: ");
          if (change[4] > 0) {
            addText("+");
          }
          addText(change[4]);
          addText("   L: ");
          if (change[3] > 0) {
            addText("+");
          }
          addText(change[3]);
          addText("   m: ");
          if (change[2] > 0) {
            addText("+");
          }
          addText(change[2]);
          addText("   C: ");
          if (change[1] > 0) {
            addText("+");
          }
          addText(change[1]);
          addText("   C+: ");
          if (change[0] > 0) {
            addText("+");
          }
          addText(change[0]);
          addText("        ");
        }
        if (canseethings != 0) {
          move(22, 0);
          addText("Press any key to reflect on what has happened.    ");
          await acknowledge("The NEC interfered with the Senate.");
        }
      }
    }
    // HOUSE
    if (rng.draw(totalcorrupt * NEC_STRENGTH_MAXIMUM) < necStrength) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText(
        "An insidious conspiracy is corrupting the House of Representatives!",
      );
      for (int h = 0, x = 0, y = 2; h < HOUSENUM; h++) {
        move(y, x);
        if (house[h] == -2) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("C+");
        } else if (house[h] == -1) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText("C ");
        } else if (house[h] == 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText("m ");
        } else if (house[h] == 1) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          addText("L ");
        } else if (house[h] == 2) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText("L+");
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("S ");
        }
        x += 3;
        if (x > 78) {
          x = 0;
          y++;
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 0);
      addText("Press any key to watch the outcome.");
      await acknowledge("The NEC interfered with the House.");
      x = 0;
      y = 2;
      for (int h = 0; h < HOUSENUM; h++) {
        final change = <int>[0, 0, 0, 0, 0, 0];
        if (house[h] == ALIGN_CONSERVATIVE && rng.draw(conscorrupt) == 0) {
          house[h] = ALIGN_ARCHCONSERVATIVE;
          change[0]++;
          change[1]--;
        } else if (house[h] == ALIGN_MODERATE && rng.draw(modcorrupt) == 0) {
          house[h] = ALIGN_CONSERVATIVE;
          change[1]++;
          change[2]--;
        } else if (house[h] == ALIGN_LIBERAL && rng.draw(libcorrupt) == 0) {
          house[h] = ALIGN_STALINIST;
          change[5]++;
          change[3]--;
        }
        move(y, x);
        if (house[h] == -2) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("C+");
        } else if (house[h] == -1) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText("C ");
        } else if (house[h] == 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText("m ");
        } else if (house[h] == 1) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          addText("L ");
        } else if (house[h] == 2) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText("L+");
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("S ");
        }
        x += 3;
        if (x > 78) {
          x = 0;
          y++;
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(20, 0);
        addText("Net change:");
        addText("   S: ");
        if (change[5] > 0) {
          addText("+");
        }
        addText(change[5]);
        addText("   L+: ");
        if (change[4] > 0) {
          addText("+");
        }
        addText(change[4]);
        addText("   L: ");
        if (change[3] > 0) {
          addText("+");
        }
        addText(change[3]);
        addText("   m: ");
        if (change[2] > 0) {
          addText("+");
        }
        addText(change[2]);
        addText("   C: ");
        if (change[1] > 0) {
          addText("+");
        }
        addText(change[1]);
        addText("   C+: ");
        if (change[0] > 0) {
          addText("+");
        }
        addText(change[0]);
        addText("        ");
        if (disbanding == 0) {
          if (MonthWait.current == null) await pauseMs(5);
        }
      }
    }
    // SUPREME COURT
    if (rng.draw(totalcorrupt * NEC_STRENGTH_MAXIMUM) < necStrength) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("An insidious conspiracy is corrupting the Judicial Branch!");
      for (int i = 0; i < 18; i++) {
        if (canseethings != 0) {
          if (i == 4) {
            move(18, 0);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Press any key to watch what happens.");
            await acknowledgeRaw();
          }
        }
        // Second loop
        if (i - 9 >= 0) {
          if (court[i - 9] == ALIGN_CONSERVATIVE &&
              rng.draw(conscorrupt * 2) == 0) {
            court[i - 9] = ALIGN_ARCHCONSERVATIVE;
          } else if (court[i - 9] == ALIGN_MODERATE &&
              rng.draw(modcorrupt * 2) == 0) {
            court[i - 9] = ALIGN_CONSERVATIVE;
          } else if (court[i - 9] == ALIGN_LIBERAL &&
              rng.draw(libcorrupt * 2) == 0) {
            court[i - 9] = ALIGN_STALINIST;
          }
        }
        if (court[i.remainder(9)] == ALIGN_ARCHCONSERVATIVE) {
          aligncolor = COLOR_RED;
          alignname.setText("Arch-Conservative");
        } else if (court[i.remainder(9)] == ALIGN_CONSERVATIVE) {
          aligncolor = COLOR_MAGENTA;
          alignname.setText("Conservative");
        } else if (court[i.remainder(9)] == ALIGN_MODERATE) {
          aligncolor = COLOR_MAGENTA;
          alignname.setText("Moderate");
        } else if (court[i.remainder(9)] == ALIGN_LIBERAL) {
          aligncolor = COLOR_CYAN;
          alignname.setText("Liberal");
        } else if (court[i.remainder(9)] == ALIGN_ELITELIBERAL) {
          aligncolor = COLOR_GREEN;
          alignname.setText("Elite-Liberal");
        } else if (court[i.remainder(9)] == ALIGN_STALINIST) {
          aligncolor = COLOR_RED;
          alignname.setText("Stalinist");
        } else {
          aligncolor = COLOR_WHITE;
          alignname.setText("Buggy");
        }
        y = i.remainder(9) + 3;
        x = 0;
        setColor(aligncolor, COLOR_BLACK, true, false);
        move(y, x);
        addText("                                                       ");
        move(y, x);
        addText(courtName[i.remainder(9)]);
        x += 40;
        move(y, x);
        addText("                                                       ");
        move(y, x);
        addText(alignname);
        if (canseethings != 0) {
          if (i == 17) {
            move(18, 0);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Press any key to reflect on what has happened.");
            await acknowledgeRaw("The NEC interfered with the judiciary.");
          }
        }
      }
    }
  }

  int winCheck() {
    // Normal victory conditions disabled if civil war in play
    if (revolutionaryArmies.length > 1) {
      return 0;
    }
    for (int e = 0; e < EXECNUM; e++) {
      if (executive[e] < ALIGN_ELITELIBERAL) {
        return 0;
      }
    }
    if (winCondition == WINCONDITION_ELITE) {
      for (int l = 0; l < LAWNUM; l++) {
        if (laws[l] < ALIGN_ELITELIBERAL) {
          return 0;
        } else if (winCondition == WINCONDITION_EASY) {
          int liberalLaws = 0;
          int eliteLaws = 0;
          for (int l = 0; l < LAWNUM; l++) {
            if (laws[l] < ALIGN_LIBERAL) {
              return 0;
            }
            if (laws[l] == ALIGN_LIBERAL) {
              liberalLaws++;
            } else {
              eliteLaws++;
            }
          }
          if (eliteLaws < liberalLaws) {
            return 0;
          }
        }
      }
    }
    final housemake = <int>[0, 0, 0, 0, 0, 0];
    for (int h = 0; h < HOUSENUM; h++) {
      housemake[house[h] + 2]++;
    }
    if (housemake[4] + housemake[3] ~/ 2 <
        (winCondition == WINCONDITION_ELITE
            ? HOUSESUPERMAJORITY
            : HOUSECOMFYMAJORITY)) {
      return 0;
    }
    if (housemake[4] <
        (winCondition == WINCONDITION_ELITE
            ? HOUSECOMFYMAJORITY
            : HOUSEMAJORITY)) {
      return 0;
    }
    final senatemake = <int>[0, 0, 0, 0, 0, 0];
    for (int s = 0; s < SENATENUM; s++) {
      senatemake[senate[s] + 2]++;
    }
    if (senatemake[4] + senatemake[3] ~/ 2 <
        (winCondition == WINCONDITION_ELITE
            ? SENATESUPERMAJORITY
            : SENATECOMFYMAJORITY)) {
      return 0;
    }
    if (winCondition != WINCONDITION_ELITE) {
      senatemake[executive[EXEC_VP] + 2]++;
    }
    if (senatemake[4] <
        (winCondition == WINCONDITION_ELITE
            ? SENATECOMFYMAJORITY
            : SENATEMAJORITY)) {
      return 0;
    }
    int elibjudge = 0;
    int libjudge = 0;
    for (int c = 0; c < COURTNUM; c++) {
      if (court[c] == ALIGN_ELITELIBERAL) {
        elibjudge++;
      }
      if (court[c] == ALIGN_LIBERAL) {
        libjudge++;
      }
    }
    if (elibjudge < COURTMAJORITY &&
        (winCondition == WINCONDITION_ELITE ||
            elibjudge + libjudge ~/ 2 < COURTSUPERMAJORITY)) {
      return 0;
    }
    // All lobbies must be at their most liberal possible alignment
    for (int l = 0; l.toUnsigned(32) < lobbies.length; l++) {
      if (lobbies[l].alignmentCurrent < lobbies[l].alignmentMaxLiberal) {
        return 0;
      }
    }
    return 1;
  }

  int publicMood(int l) {
    switch (l) {
      case LAW_SEXUALFREEDOM:
        return (3 * attitude[VIEW_SEXUALFREEDOM] + attitude[VIEW_ATHLETICS]) ~/
            4;
      case LAW_ANIMALRESEARCH:
        return (2 * attitude[VIEW_ANIMALRESEARCH] + attitude[VIEW_FOOD]) ~/ 3;
      case LAW_POLICEBEHAVIOR:
        return attitude[VIEW_POLICEBEHAVIOR];
      case LAW_PRIVACY:
        return attitude[VIEW_INTELLIGENCE];
      case LAW_DEATHPENALTY:
        return attitude[VIEW_DEATHPENALTY];
      case LAW_NUCLEARPOWER:
        return attitude[VIEW_NUCLEARPOWER];
      case LAW_POLLUTION:
        return attitude[VIEW_POLLUTION];
      case LAW_LABOR:
        return attitude[VIEW_SWEATSHOPS];
      case LAW_GAY:
        return attitude[VIEW_GAY];
      case LAW_CORPORATE:
        return (attitude[VIEW_CORPORATECULTURE] + attitude[VIEW_CEOSALARY]) ~/
            2;
      case LAW_FREESPEECH:
        return attitude[VIEW_FREESPEECH];
      case LAW_TAX:
        return attitude[VIEW_TAXES];
      case LAW_FLAGBURNING:
        return attitude[VIEW_PATRIOTISM];
      case LAW_WOMEN:
        return (3 * attitude[VIEW_WOMEN] + attitude[VIEW_ATHLETICS]) ~/ 4;
      case LAW_CIVILRIGHTS:
        return attitude[VIEW_CIVILRIGHTS];
      case LAW_DRUGS:
        return attitude[VIEW_DRUGS];
      case LAW_IMMIGRATION:
        return attitude[VIEW_IMMIGRATION];
      case LAW_MILITARY:
        return attitude[VIEW_MILITARY];
      case LAW_UNITEDNATIONS:
        return attitude[VIEW_UNITEDNATIONS];
      case LAW_TORTURE:
        return attitude[VIEW_TORTURE];
      case LAW_GUNCONTROL:
        return attitude[VIEW_GUNCONTROL];
      case LAW_PRISONS:
        return attitude[VIEW_PRISONS];
      case LAW_BIODIVERSITY:
        return attitude[VIEW_BIODIVERSITY];
      case LAW_RELIGION:
        return attitude[VIEW_RELIGION];
      case LAW_AMERINDIANS:
        return attitude[VIEW_AMERINDIANS];
      case LAW_SUPERHUMANS:
        return (3 * attitude[VIEW_SUPERHUMANS] + attitude[VIEW_GENETICS]) ~/ 4;
      case LAW_ELECTIONS:
        return attitude[VIEW_ELECTIONS];
      case LAW_STALIN:
        l = 0;
        for (int v = 0; v < VIEWNUM - 4; v++) {
          if (stalinView(v, false)) {
            l += 100 - attitude[v];
          } else {
            l += attitude[v];
          }
        }
        return l ~/ (VIEWNUM - 4);
      case LAW_MOOD:
      default:
        l = 0;
        for (int v = 0; v < VIEWNUM - 4; v++) {
          l += attitude[v];
        }
        return l ~/ (VIEWNUM - 4);
    }
  }

  bool stalinView(int view, bool islaw) {
    if (islaw) {
      switch (view) {
        case LAW_STALIN:
          return false;
        case LAW_MOOD:
          return false;
        case LAW_SEXUALFREEDOM:
          return false;
        case LAW_ANIMALRESEARCH:
          return false;
        case LAW_POLICEBEHAVIOR:
          return false;
        case LAW_PRIVACY:
          return false;
        case LAW_DEATHPENALTY:
          return false;
        case LAW_NUCLEARPOWER:
          return false;
        case LAW_POLLUTION:
          return false;
        case LAW_LABOR:
          return true;
        case LAW_GAY:
          return false;
        case LAW_CORPORATE:
          return true;
        case LAW_FREESPEECH:
          return false;
        case LAW_FLAGBURNING:
          return true;
        case LAW_GUNCONTROL:
          return true;
        case LAW_TAX:
          return true;
        case LAW_WOMEN:
          return false;
        case LAW_CIVILRIGHTS:
          return false;
        case LAW_DRUGS:
          return false;
        case LAW_IMMIGRATION:
          return false;
        case LAW_ELECTIONS:
          return false;
        case LAW_MILITARY:
          return false;
        case LAW_UNITEDNATIONS:
          return false;
        case LAW_PRISONS:
          return false;
        case LAW_TORTURE:
          return false;
        case LAW_BIODIVERSITY:
          return false;
        case LAW_RELIGION:
          return false;
        case LAW_AMERINDIANS:
          return false;
        case LAW_SUPERHUMANS:
          return false;
        case LAWNUM:
          return false;
        default:
          return false;
      }
    } else {
      switch (view) {
        case VIEW_STALIN:
          return false;
        case VIEW_MOOD:
          return false;
        case VIEW_GAY:
          return false;
        case VIEW_DEATHPENALTY:
          return false;
        case VIEW_TAXES:
          return true;
        case VIEW_NUCLEARPOWER:
          return false;
        case VIEW_ANIMALRESEARCH:
          return false;
        case VIEW_FOOD:
          return false;
        case VIEW_POLICEBEHAVIOR:
          return false;
        case VIEW_TORTURE:
          return false;
        case VIEW_INTELLIGENCE:
          return false;
        case VIEW_FREESPEECH:
          return false;
        case VIEW_PATRIOTISM:
          return true;
        case VIEW_GENETICS:
          return false;
        case VIEW_JUSTICES:
          return false;
        case VIEW_GUNCONTROL:
          return true;
        case VIEW_SWEATSHOPS:
          return true;
        case VIEW_POLLUTION:
          return false;
        case VIEW_CORPORATECULTURE:
          return true;
        case VIEW_CEOSALARY:
          return true;
        case VIEW_WOMEN:
          return false;
        case VIEW_SEXUALFREEDOM:
          return false;
        case VIEW_ATHLETICS:
          return false;
        case VIEW_CIVILRIGHTS:
          return false;
        case VIEW_DRUGS:
          return false;
        case VIEW_IMMIGRATION:
          return false;
        case VIEW_MILITARY:
          return false;
        case VIEW_UNITEDNATIONS:
          return false;
        case VIEW_PRISONS:
          return false;
        case VIEW_ELECTIONS:
          return false;
        case VIEW_BIODIVERSITY:
          return false;
        case VIEW_RELIGION:
          return false;
        case VIEW_AMERINDIANS:
          return false;
        case VIEW_SUPERHUMANS:
          return false;
        case VIEW_AMRADIO:
          return true;
        case VIEW_CABLENEWS:
          return true;
        case VIEW_LIBERALCRIMESQUAD:
          return false;
        case VIEW_LIBERALCRIMESQUADPOS:
          return false;
        case VIEW_TERRAVITAE:
          return false;
        case VIEW_CONSERVATIVECRIMESQUAD:
          return true;
        case VIEWNUM:
          return false;
        default:
          return false;
      }
    }
  }

  // Accumulate the original contributions once per day. Keep location
  // order, lobby order and the random draw even for zero influence.
  void dailyLobbyLocations() {
    final residents = List<int>.filled(locations.length, 0, growable: true);
    int leaders = 0;
    for (final person in pool) {
      if (person.location >= 0 && person.location < locations.length) {
        ++residents[person.location];
      }
      if (person.type == CREATURE_TERRAVITAE_LEADER) {
        ++leaders;
      }
    }
    for (int l = 0; l < locations.length; ++l) {
      final Location site = locations[l];
      final type = site.type;
      if (type < 0 || type >= SITENUM) {
        continue;
      }
      final detained =
          type == SITE_GOVERNMENT_POLICESTATION ||
          type == SITE_GOVERNMENT_COURTHOUSE ||
          type == SITE_GOVERNMENT_PRISON;
      int influence = detained ? -residents[l] : residents[l];
      if (site.renting == RENTING_TERRAVITAE) {
        influence += 20 * leaders;
        if (engenderedTerravitae != 0) {
          influence += 10;
        } else if (offendedTerravitae != 0) {
          influence -= 10;
        }
      } else if (site.renting == RENTING_CCS) {
        influence += endGameState == ENDGAME_CCS_DEFEATED ? 10 : -20;
      } else if (site.renting > 0) {
        influence -= site.renting ~/ 100;
      }
      if (site.closed != 0) {
        influence += 10;
      } else if (site.highsecurity != 0) {
        influence += 5;
      } else {
        influence -= 2;
      }
      final magnitude = influence.abs();
      for (final lobby in lobbies) {
        if (lobby.lobbyLocations[type] != 0 && rng.draw(100) < magnitude) {
          lobby.influence += influence > 0 ? 1 : -1;
        }
      }
    }
  }

  Future<void> monthlyUpdateLobby(Lobby? currentLobby, int canseethings) async {
    int oldalign = 0;
    int newalign = 0;
    int lobbypower = 0;
    // Calculate the power of the lobby
    if (currentLobby!.alignmentCurrent == ALIGN_ELITELIBERAL) {
      lobbypower = currentLobby.influence;
    } else if (currentLobby.alignmentCurrent == ALIGN_ARCHCONSERVATIVE) {
      lobbypower = 100 - currentLobby.influence;
    } else if (currentLobby.alignmentCurrent ==
            currentLobby.alignmentMaxLiberal ||
        currentLobby.alignmentCurrent ==
            currentLobby.alignmentMaxConservative) {
      lobbypower = 75 - (50 - currentLobby.influence).abs();
    } else {
      lobbypower = 100 - (50 - currentLobby.influence).abs();
    }
    if (rng.draw(400) < lobbypower) {
      // Code is taken from congress(), hence the funny notation
      int l = 0;
      int c = 0;
      if (canseethings != 0) {
        music.play(MUSIC_ELECTIONS);
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText("Lobby ");
        addText(currentLobby.lobbyName);
        addText(" is trying to push legislation through congress!");
        if (MonthWait.current == null) await getKey();
      }
      // CHANGE THINGS AND REPORT
      if (canseethings != 0) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("Legislative Agenda ");
        addText(year);
      }
      // Set up the bills
      final bill = <int>[];
      final billdir = <int>[];
      final killbill = <int>[];
      int cnum = 1 + (rng.draw(4) == 0 ? 1 : 0) + (rng.draw(16) == 0 ? 1 : 0);
      final lawtaken = FixedText(27);
      clearValues(lawtaken);
      final lawpriority = List<int>.filled(27, 0);
      clearValues(lawpriority);
      final lawdir = FixedText(27);
      clearValues(lawdir);
      // If lobby has fewer than cnum laws, reduce cnum to this limit.
      int lawcount = 0;
      for (int i = 0; i < LAWNUM; i++) {
        if (currentLobby.lobbyLaws[i] != 0) {
          lawcount++;
        }
      }
      cnum = cnum > lawcount ? lawcount : cnum;
      // Determine bills
      int pprior = 0;
      for (l = 0; l < LAWNUM; l++) {
        pprior = 0;
        // Consult Lobby
        int localalign = currentLobby.alignmentCurrent;
        if (localalign == ALIGN_STALINIST) {
          if (stalinView(l, true)) {
            localalign = ALIGN_ELITELIBERAL;
          } else {
            localalign = ALIGN_ARCHCONSERVATIVE;
          }
        }
        pprior = localalign < laws[l]
            ? laws[l] - localalign
            : localalign - laws[l];
        // CALC PRIORITY
        if (currentLobby.lobbyLaws[l] != 0) {
          lawpriority[l] = pprior;
        } else {
          lawpriority[l] = 0;
        }
      }
      final canlaw = <int>[];
      resizeList(bill, cnum, 0);
      resizeList(billdir, cnum, 0);
      resizeList(killbill, cnum, 0);
      for (c = 0; c < cnum; c++) {
        killbill[c] = BILL_PASSED_CONGRESS;
        int maxprior = 0;
        for (l = 0; l < LAWNUM; l++) {
          if (lawpriority[l] > maxprior && lawtaken[l] == 0) {
            maxprior = lawpriority[l];
          }
        }
        canlaw.clear();
        for (l = 0; l < LAWNUM; l++) {
          if (lawpriority[l] == maxprior && lawtaken[l] == 0) {
            canlaw.add(l);
          }
        }
        bill[c] = rng.pick(canlaw);
        lawtaken[bill[c]] = 1;
        int localalign = currentLobby.alignmentCurrent;
        if (localalign == ALIGN_STALINIST) {
          if (stalinView(l, true)) {
            localalign = ALIGN_ELITELIBERAL;
          } else {
            localalign = ALIGN_ARCHCONSERVATIVE;
          }
        }
        if (laws[bill[c]] < localalign) {
          billdir[c] = 1;
        } else {
          billdir[c] = -1;
        }
        if (canseethings != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(c * 3 + 2, 0);
          addText("Resolution ");
          addText(year);
          addChar(Key.minus);
          addText(c + 1);
          move(c * 3 + 3, 0);
          addText("To ");
          if (billdir[c] == 1) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          }
          switch (bill[c]) {
            case LAW_SEXUALFREEDOM:
              if (billdir[c] == 1) {
                addText("Strengthen Reproductive and Sexual Freedom");
              } else {
                addText("Protect the Unborn Child and Sexual Morality");
              }
            case LAW_ANIMALRESEARCH:
              if (billdir[c] == 1) {
                addText("Limit Animal Cruelty");
              } else {
                addText("Help Scientists Cure Diseases");
              }
            case LAW_POLICEBEHAVIOR:
              if (billdir[c] == 1) {
                addText("Curtail Police Misconduct");
              } else {
                addText("Help Police Fight Crime");
              }
            case LAW_PRIVACY:
              if (billdir[c] == 1) {
                addText("Enhance Privacy Protection");
              } else {
                addText("Promote Transparency and Accountability");
              }
            case LAW_DEATHPENALTY:
              if (billdir[c] == 1) {
                addText("Stop Barbaric Executions");
              } else {
                addText("Deter Criminals via Capital Punishment");
              }
            case LAW_NUCLEARPOWER:
              if (billdir[c] == 1) {
                addText("Prevent Nuclear Meltdowns");
              } else {
                addText("Promote Alternative Energy Sources");
              }
            case LAW_POLLUTION:
              if (billdir[c] == 1) {
                addText("Protect our Environment");
              } else {
                addText("Support American Manufacturing");
              }
            case LAW_LABOR:
              if (billdir[c] == 1) {
                addText("Protect Workers' Rights");
              } else {
                addText("Fight Corrupt Union Thugs");
              }
            case LAW_GAY:
              if (billdir[c] == 1) {
                addText("Fight Homophobic Bigotry in our Laws");
              } else {
                addText("Support the Sanctity of Marriage");
              }
            case LAW_CORPORATE:
              if (billdir[c] == 1) {
                addText("Stop Corporate Criminals");
              } else {
                addText("Help Small Businesses Expand");
              }
            case LAW_FREESPEECH:
              if (billdir[c] == 1) {
                addText("Protect Free Speech");
              } else {
                addText("Limit Hate Speech");
              }
            case LAW_TAX:
              if (billdir[c] == 1) {
                addText("Fight Income Inequality");
              } else {
                addText("Cut Job-Killing Taxes");
              }
            case LAW_FLAGBURNING:
              if (billdir[c] == 1) {
                addText("Limit Prohibitions on Flag Burning");
              } else {
                addText("Protect the Symbol of Our Nation");
              }
            case LAW_GUNCONTROL:
              if (billdir[c] == 1) {
                addText("Prevent Mass Shootings");
              } else {
                addText("Protect our Second Amendment Rights");
              }
            case LAW_WOMEN:
              if (billdir[c] == 1) {
                addText("Promote Gender Equality");
              } else {
                addText("Preserve Traditional Gender Roles");
              }
            case LAW_CIVILRIGHTS:
              if (billdir[c] == 1) {
                addText("Promote Racial Equality");
              } else {
                addText("Fight Reverse Discrimination");
              }
            case LAW_DRUGS:
              if (billdir[c] == 1) {
                addText("Repeal Oppressive Drug Laws");
              } else {
                addText("Fight Drug Trafficking");
              }
            case LAW_IMMIGRATION:
              if (billdir[c] == 1) {
                addText("Protect Immigrant Rights");
              } else {
                addText("Protect our Borders");
              }
            case LAW_ELECTIONS:
              if (billdir[c] == 1) {
                addText("Fight Political Corruption");
              } else {
                addText("Limit Regulation of Political Speech");
              }
            case LAW_MILITARY:
              if (billdir[c] == 1) {
                addText("Shrink the Military-Industrial Complex");
              } else {
                addText("Support our Troops in Defending America");
              }
            case LAW_UNITEDNATIONS:
              if (billdir[c] == 1) {
                addText("Support the United Nations' peacekeeping efforts");
              } else {
                addText("Establish autonomy from the U.N.");
              }
            case LAW_TORTURE:
              if (billdir[c] == 1) {
                addText("Protect Human Rights from Torture");
              } else {
                addText("Enhance Interrogations to Fight Terrorism");
              }
            case LAW_PRISONS:
              if (billdir[c] == 1) {
                if (laws[LAW_PRISONS] == 1) {
                  addText("Establish Prison Rehabilitation");
                } else {
                  addText("Improve Prison Conditions");
                }
              } else {
                addText("Enhance Prison Security");
              }
            case LAW_BIODIVERSITY:
              if (billdir[c] == 1) {
                addText("Protect Biodiveristy");
              } else {
                addText("Expand Natural Resource Development");
              }
            case LAW_RELIGION:
              if (billdir[c] == 1) {
                addText("Defend Religious Freedom");
              } else {
                addText("Crack Down on Terrorist Sympathizers");
              }
            case LAW_AMERINDIANS:
              if (billdir[c] == 1) {
                addText("Restore ${amerindianName(false)} Freedom");
              } else {
                addText("Reassert our Manifest Destiny");
              }
            case LAW_SUPERHUMANS:
              if (billdir[c] == 1) {
                addText("Protect Mutant Rights");
              } else {
                addText("Guard Against Superhuman Threats");
              }
          }
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          if (MonthWait.current == null) refresh();
        }
      }
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(23, 0);
        addText("Press any key to watch the votes unfold.");
        if (MonthWait.current == null) await getKey();
        move(0, 62);
        addText("House");
        move(0, 70);
        addText("Senate");
      }
      for (c = 0; c < cnum; c++) {
        int yeswinH = 0;
        int yeswinS = 0;
        int yesvotesH = 0;
        int yesvotesS = 0;
        int vote = 0;
        int s = 0;
        final billMood = publicMood(bill[c]);
        for (int l = 0; l < HOUSENUM; l++) {
          vote = determinePoliticianVote(house[l], bill[c], billMood);
          if (rng.draw(75) < lobbypower - 50) {
            yesvotesH++;
          } else if (rng.draw(25) > lobbypower) {
            // No shift on a failed lobbying roll.
          } else if (laws[bill[c]] > vote && billdir[c] == -1) {
            yesvotesH++;
          } else if (laws[bill[c]] < vote && billdir[c] == 1) {
            yesvotesH++;
          }
          if (l == HOUSENUM - 1) {
            if (yesvotesH >= HOUSEMAJORITY) {
              yeswinH = 1;
            }
            if (yesvotesH >= HOUSESUPERMAJORITY) {
              killbill[c] = BILL_OVERRIDE_VETO;
            }
          }
          if (canseethings != 0) {
            if (l == HOUSENUM - 1 && yeswinH != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            } else if (l == HOUSENUM - 1) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            }
            move(c * 3 + 2, 62);
            addText(yesvotesH);
            addText(" Yea");
            if (l == HOUSENUM - 1 && yeswinH == 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            } else if (l == HOUSENUM - 1) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            }
            move(c * 3 + 3, 62);
            addText(l + 1 - yesvotesH);
            addText(" Nay");
          }
          if (l.remainder(4) == 0 && s < SENATENUM) {
            vote = determinePoliticianVote(senate[s++], bill[c], billMood);
            if (rng.draw(75) < lobbypower - 50) {
              yesvotesS++;
            } else if (rng.draw(25) > lobbypower) {
              // No shift on a failed lobbying roll.
            } else if (laws[bill[c]] > vote && billdir[c] == -1) {
              yesvotesS++;
            } else if (laws[bill[c]] < vote && billdir[c] == 1) {
              yesvotesS++;
            }
          }
          if (l == HOUSENUM - 1) {
            if (yesvotesS >= SENATEMAJORITY) {
              yeswinS = 1;
            }
            if (yesvotesS < SENATESUPERMAJORITY &&
                killbill[c] == BILL_OVERRIDE_VETO) {
              killbill[c] = BILL_PASSED_CONGRESS;
            }
            if (yesvotesS == SENATEMAJORITY - 1) {
              int vote = 0;
              if (executive[EXEC_VP] >= -1 && executive[EXEC_VP] <= 1 ||
                  executive[EXEC_PRESIDENT] >= -1 &&
                      executive[EXEC_PRESIDENT] <= 1) {
                vote =
                    (executive[EXEC_PRESIDENT] +
                        executive[EXEC_VP] +
                        executive[EXEC_STATE] +
                        executive[EXEC_ATTORNEY] +
                        rng.draw(9) -
                        4) ~/
                    4;
              } else {
                vote = executive[EXEC_VP];
                if (vote == ALIGN_STALINIST) {
                  if (stalinView(bill[c], true)) {
                    vote = ALIGN_ELITELIBERAL;
                  } else {
                    vote = ALIGN_ARCHCONSERVATIVE;
                  }
                }
              }
              if (laws[bill[c]] > vote && billdir[c] == -1) {
                yeswinS = 1;
              }
              if (laws[bill[c]] < vote && billdir[c] == 1) {
                yeswinS = 1;
              }
              // ASSURED SIGNING BY PRESIDENT IF VP VOTED YES
              if (yeswinS != 0) {
                killbill[c] = BILL_SIGNED;
              }
            }
          }
          if (canseethings != 0) {
            if (l == HOUSENUM - 1 && yeswinS != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            } else if (l == HOUSENUM - 1) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            }
            move(c * 3 + 2, 70);
            addText(yesvotesS);
            addText(" Yea");
            if (l == HOUSENUM - 1 &&
                yesvotesS == SENATEMAJORITY - 1 &&
                yeswinS != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(c * 3 + 2, 78);
              addText("VP");
            }
            if (l == HOUSENUM - 1 && yeswinS == 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            } else if (l == HOUSENUM - 1) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            }
            move(c * 3 + 3, 70);
            addText(s - yesvotesS);
            addText(" Nay");
            if (l == HOUSENUM - 1 &&
                yesvotesS == SENATEMAJORITY - 1 &&
                yeswinS == 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(c * 3 + 3, 78);
              addText("VP");
            }
            if (l.remainder(5) == 0) {
              if (MonthWait.current == null) await pauseMs(5);
            }
          }
        }
        if (yeswinH == 0 || yeswinS == 0) {
          killbill[c] = BILL_FAILED;
        }
      }
      int havebill = 0;
      for (c = 0; c < cnum; c++) {
        if (killbill[c] != BILL_FAILED) {
          havebill++;
        }
      }
      if (havebill != 0) {
        if (canseethings != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(23, 0);
          addText("Press any key to watch the President.                   ");
          if (MonthWait.current == null) await getKey();
          move(0, 35);
          addText("President");
          if (MonthWait.current == null) await pauseMs(500);
        }
        for (int c = 0; c < bill.length; c++) {
          if (killbill[c] != BILL_FAILED) {
            int vote = 0;
            if (executive[EXEC_PRESIDENT] >= -1 &&
                executive[EXEC_PRESIDENT] <= 1) {
              vote =
                  (executive[EXEC_PRESIDENT] +
                      executive[EXEC_VP] +
                      executive[EXEC_STATE] +
                      executive[EXEC_ATTORNEY] +
                      rng.draw(9) -
                      4) ~/
                  4;
            } else {
              vote = executive[EXEC_PRESIDENT];
              if (vote == ALIGN_STALINIST) {
                if (stalinView(bill[c], true)) {
                  vote = ALIGN_ELITELIBERAL;
                } else {
                  vote = ALIGN_ARCHCONSERVATIVE;
                }
              }
            }
            if (rng.draw(100) < lobbypower - 50) {
              killbill[c] = BILL_SIGNED;
            } else if (laws[bill[c]] > vote && billdir[c] == -1 ||
                laws[bill[c]] < vote && billdir[c] == 1) {
              killbill[c] = BILL_SIGNED;
            }
          }
          if (canseethings != 0) {
            move(c * 3 + 2, 35);
            if (killbill[c] == BILL_SIGNED) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              addText(execName[EXEC_PRESIDENT]);
            } else if (killbill[c] == BILL_FAILED) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
              addText("Dead in Congress");
            } else if (killbill[c] == BILL_OVERRIDE_VETO) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              addText("FORCED BY CONGRESS");
            } else {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              addText("*** VETO ***");
            }
            if (MonthWait.current == null) await pauseMs(500);
          }
          if (killbill[c] == BILL_SIGNED || killbill[c] == BILL_OVERRIDE_VETO) {
            move(19, 0);
            laws[bill[c]] += billdir[c];
            move(20, 0);
          }
          // Lobbies can cause laws to go outside the range that they should be possible, so fix here.
          if (laws[bill[c]] > ALIGN_ELITELIBERAL) {
            laws[bill[c]] = ALIGN_ELITELIBERAL;
          }
          if (laws[bill[c]] < ALIGN_ARCHCONSERVATIVE) {
            laws[bill[c]] = ALIGN_ARCHCONSERVATIVE;
          }
        }
        if (canseethings != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(23, 0);
          addText("Press any key to reflect on what has happened.    ");
          if (MonthWait.current == null) await getKey();
        }
      } else if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(23, 0);
        addText("None of the items made it to the President's desk.");
        move(24, 0);
        addText("Press any key to reflect on what has happened.    ");
        if (MonthWait.current == null) await getKey();
      }
    }
    // Post-legilsation finale: does the lobby change its current alignment?
    if (currentLobby.influence > 80 &&
        currentLobby.alignmentCurrent != currentLobby.alignmentMaxLiberal) {
      // Yes, to become more liberal
      oldalign = currentLobby.alignmentCurrent;
      if (currentLobby.spectrum == SPECTRUM_MODERATE) {
        newalign = oldalign + 1;
      } else if (currentLobby.spectrum == SPECTRUM_STALINIST) {
        if (oldalign == ALIGN_ARCHCONSERVATIVE) {
          newalign = ALIGN_STALINIST;
        } else if (oldalign == ALIGN_STALINIST) {
          newalign = ALIGN_ELITELIBERAL;
        }
      } else {
        invalidRule(
          "monthly_update_lobby",
          "alignment out of bounds",
          currentLobby.lobbyName,
          newalign,
        );
      }
      currentLobby.alignmentCurrent = newalign;
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      move(18, 0);
      addText(currentLobby.lobbyName, gameLog);
      addText(
        " is buckling under the pressure the LCS has placed on it! ",
        gameLog,
      );
      addText(currentLobby.lobbyName, gameLog);
      addText(" is now ", gameLog);
      addText(getAlign(newalign, true), gameLog);
      gameLog.newline();
      if (canseethings != 0) {
        if (MonthWait.current == null) await readKey();
      }
      currentLobby.influence -= 50;
    } else if (currentLobby.influence < 20 &&
        currentLobby.alignmentCurrent !=
            currentLobby.alignmentMaxConservative) {
      // Yes, to become more conservative
      oldalign = currentLobby.alignmentCurrent;
      if (currentLobby.spectrum == SPECTRUM_MODERATE) {
        newalign = oldalign - 1;
      } else if (currentLobby.spectrum == SPECTRUM_STALINIST) {
        if (oldalign == ALIGN_ELITELIBERAL) {
          newalign = ALIGN_STALINIST;
        } else if (oldalign == ALIGN_STALINIST) {
          newalign = ALIGN_ARCHCONSERVATIVE;
        }
      } else {
        invalidRule(
          "monthly_update_lobby",
          "alignment out of bounds",
          currentLobby.lobbyName,
          newalign,
        );
      }
      currentLobby.alignmentCurrent = newalign;
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      move(18, 0);
      addText(currentLobby.lobbyName, gameLog);
      addText(" is succumbing to foul Conservative influences! ", gameLog);
      addText(currentLobby.lobbyName, gameLog);
      addText(" is now ", gameLog);
      addText(getAlign(newalign, true), gameLog);
      gameLog.newline();
      if (canseethings != 0) {
        if (MonthWait.current == null) await readKey();
      }
      currentLobby.influence += 50;
    }
    // Finally, lobbies with influence over 100 or below 0 decay
    if (currentLobby.influence > 100) {
      currentLobby.influence -= currentLobby.influence ~/ 5;
    } else if (currentLobby.influence < 0) {
      currentLobby.influence -= (100 - currentLobby.influence) ~/ 5;
    }
  }
}
