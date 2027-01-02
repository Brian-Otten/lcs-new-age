// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthlyEndgameRules on TerraSimulation {
  Future<void> tossJustices(int canseethings) async {
    int j = 0;
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 6);
      addText(
        "The Elite Liberal Congress is proposing an ELITE LIBERAL AMENDMENT!",
      );
      await acknowledge();
    }
    // STATE THE AMENDMENT
    if (canseethings != 0) {
      int tossnum = 0;
      for (j = 0; j < COURTNUM; j++) {
        if (court[j] != ALIGN_ELITELIBERAL) {
          tossnum++;
        }
      }
      amendmentHeading();
      move(2, 5);
      addText("The following former citizen");
      if (tossnum != 1) {
        addText("s are");
      } else {
        addText(" is");
      }
      addText(" branded Arch-Conservative:");
      int y = 4;
      for (j = 0; j < COURTNUM; j++) {
        if (court[j] != ALIGN_ELITELIBERAL) {
          move(y++, 0);
          addText(courtName[j]);
        }
      }
      move(y + 1, 5);
      addText("In particular, the aforementioned former citizen");
      if (tossnum != 1) {
        addText("s");
      }
      addText(" may");
      move(y + 2, 0);
      addText("not serve on the Supreme Court.  Said former citizen");
      if (tossnum != 1) {
        addText("s");
      }
      addText(" will");
      move(y + 3, 0);
      addText("be deported to ");
      if (tossnum != 1) {
        addText("Conservative countries");
      } else {
        addText("a Conservative country");
      }
      addText(" of the President's");
      move(y + 4, 0);
      addText("choosing to be replaced by ");
      if (tossnum != 1) {
        addText("Proper Justices");
      } else {
        addText("a Proper Justice");
      }
      addText(", also of");
      move(y + 5, 0);
      addText("the President's choosing with the advice and consent of");
      move(y + 6, 0);
      addText("the Senate.");
      move(24, 0);
      addText("Press 'C' to watch the ratification process unfold.");
      if (MonthWait.current == null) await waitForContinue();
    }
    final passed = await ratify(2, -1, -1, 1, canseethings) != 0;
    MonthWait.current?.note(
      'Supreme Court amendment ${passed ? "adopted" : "rejected"}.',
    );
    if (passed) {
      // BLAST JUSTICES
      for (int j = 0; j < COURTNUM; j++) {
        if (court[j] != ALIGN_ELITELIBERAL) {
          do {
            generateName(courtName[j], GENDER_NEUTRAL);
          } while (courtName[j].length > 20);
          court[j] = ALIGN_ELITELIBERAL;
        }
      }
      amendNum++;
    }
    if (canseethings != 0) {
      move(24, 0);
      addText("Press any key to reflect on what has happened.");
      await acknowledge();
    }
  }

  Future<void> amendmentTermlimits(int canseethings) async {
    if (termLimits) {
      return;
    }
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 6);
      addText("A National Convention has proposed an ELITE LIBERAL AMENDMENT!");
      await acknowledge();
    }
    // STATE THE AMENDMENT
    if (canseethings != 0) {
      amendmentHeading();
      move(2, 5);
      addText("In light of the Conservative nature of entrenched politicians,");
      move(3, 0);
      addText(
        "and the corrupting influence of incumbency on the democratic process,",
      );
      move(4, 0);
      addText(
        "all members of the House of Representatives and Senate shall henceforth",
      );
      move(5, 0);
      addText(
        "be limited to one term in office.  This shall be immediately enforced",
      );
      move(6, 0);
      addText(
        "by holding elections to replace all members of Congress upon the",
      );
      move(7, 0);
      addText("ratification of this amendment.");
      move(24, 0);
      addText("Press 'C' to watch the ratification process unfold.");
      if (MonthWait.current == null) await waitForContinue();
    }
    final passed = await ratify(2, -1, -1, 0, canseethings) != 0;
    MonthWait.current?.note(
      'Term limits amendment ${passed ? "adopted" : "rejected"}.',
    );
    if (passed) {
      termLimits = true;
      if (canseethings != 0) {
        move(24, 0);
        addText(
          "Press any key to hold new elections!                           ",
        );
        await acknowledge();
      }
      await electionsSenate(0, canseethings);
      await electionsSenate(1, canseethings);
      await electionsSenate(2, canseethings);
      await electionsHouse(canseethings);
      amendNum++;
    } else if (canseethings != 0) {
      move(24, 0);
      addText("Press any key to reflect on what has happened.");
      await acknowledge();
    }
  }

  Future<void> reaganify(int canseethings) async {
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      erase();
      move(12, 3);
      addText(
        "The Arch-Conservative Congress is proposing an ARCH-CONSERVATIVE AMENDMENT!",
      );
      await acknowledge();
      // STATE THE AMENDMENT
      amendmentHeading();
      move(2, 5);
      addText("In recognition of the fact that society is degenerating under");
      move(3, 0);
      addText("the pressure of the elite liberal threat, WE THE PEOPLE HEREBY");
      move(4, 0);
      addText("REPEAL THE CONSTITUTION.  The former United States are to be");
      move(5, 0);
      addText("reorganized into the CONFEDERATED STATES OF AMERICA, with new");
      move(6, 0);
      addText("boundaries to be determined by leading theologians.");
      move(8, 5);
      addText("Ronald Reagan is to be King, forever, even after death.");
      move(10, 5);
      addText(
        "The following Executive Officers are also chosen in perpetuity:",
      );
      move(11, 0);
      addText(
        "Minister of Love Strom Thurmond, Minister of Peace Jesse Helms,",
      );
      move(12, 0);
      addText("and Minister of Truth Jerry Falwell.");
      move(14, 5);
      addText("In the event of the deaths of any of the aforementioned");
      move(15, 0);
      addText("persons, though they shall still nominally hold these posts,");
      move(16, 0);
      addText("actual decisions shall be made by business representatives,");
      move(17, 0);
      addText("chosen by respected business leaders.");
      move(19, 5);
      addText("People may petition Jesus for a redress of grievances, as");
      move(20, 0);
      addText("He will be the only one listening.");
      move(22, 5);
      addText("Have a nice day.");
      move(24, 0);
      addText("Press 'C' to watch the ratification process unfold.");
      if (MonthWait.current == null) await waitForContinue();
    }
    final passed = await ratify(-2, -1, -1, 1, canseethings) != 0;
    MonthWait.current?.note(
      'Arch-Conservative amendment ${passed ? "adopted" : "rejected"}.',
    );
    if (passed) {
      music.play(MUSIC_REAGANIFIED);
      if (canseethings != 0) {
        move(24, 0);
        if (revolutionaryArmies.isEmpty) {
          addText(
            "Press any key to reflect on what has happened ONE LAST TIME.",
          );
        } else {
          addText("Press any key to reflect on what has happened.");
        }
        await getKey();
      }
      amendNum = 1;
      reaganified = true;
      for (int l = 0; l < LAWNUM; l++) {
        laws[l] = ALIGN_ARCHCONSERVATIVE;
      }
      // REAGANIFY
      if (revolutionaryArmies.isNotEmpty) {
        invalidateFormerPresident();
        execName[EXEC_PRESIDENT].setText("Ronald Reagan");
        execName[EXEC_VP].setText("Strom Thurmond");
        execName[EXEC_STATE].setText("Jesse Helms");
        execName[EXEC_ATTORNEY].setText("Jerry Falwell");
        for (int e = 0; e < EXECNUM; e++) {
          executive[e] = ALIGN_ARCHCONSERVATIVE;
        }
        for (int l = 0; l < LAWNUM; l++) {
          laws[l] = ALIGN_ARCHCONSERVATIVE;
        }
        erase();
        move(8, 10);
        addText(
          "The Conservatives have destroyed all semblance of American democracy.",
        );
        move(14, 10);
        addText(
          "All hope now lies with the revolutionary armies, fighting for a new America.",
        );
        await getKey();
      } else if (canseethings != 0) {
        execName[EXEC_PRESIDENT].setText("Ronald Reagan");
        execName[EXEC_VP].setText("Strom Thurmond");
        execName[EXEC_STATE].setText("Jesse Helms");
        execName[EXEC_ATTORNEY].setText("Jerry Falwell");
        for (int e = 0; e < EXECNUM; e++) {
          executive[e] = ALIGN_ARCHCONSERVATIVE;
        }
        for (int l = 0; l < LAWNUM; l++) {
          laws[l] = ALIGN_ARCHCONSERVATIVE;
        }
        await liberalAgenda(-1);
        saveHighScore(END_REAGAN);
        await resetGame();
        await viewHighScores(MUSIC_REAGANIFIED);
        endGame(0);
      } else {
        switch (cantseereason) {
          case 1:
            // DATING AND REAGANIFIED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText(
              "You went on vacation when the country was on the verge of collapse.",
            );
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Conservatives have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round up the last of you eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_DATING);
          case 2:
            // HIDING AND REAGANIFIED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText(
              "You went into hiding when the country was on the verge of collapse.",
            );
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Conservatives have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round the last of you up eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_HIDING);
          case 3:
            // IF YOU ARE ALL IN PRISON, JUST PASS AWAY QUIETLY
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText("While you were on the inside, the country degenerated...");
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("Your kind are never released these days.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText("Ain't no sunshine...");
            await getKey();
            saveHighScore(END_PRISON);
          case 4:
            // DISBANDED AND REAGANIFIED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText("You disappeared safely, but you hadn't done enough.");
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Conservatives have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round the last of you up eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_DISBANDLOSS);
        }
        await resetGame();
        await viewHighScores(MUSIC_REAGANIFIED);
        endGame(0);
      }
    } else {
      if (canseethings != 0) {
        move(24, 0);
        addText(
          "Press any key to breathe a sigh of relief.                   ",
        );
        await acknowledge();
      }
    }
  }

  Future<void> stalinize(int canseethings) async {
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      erase();
      move(12, 11);
      addText("The Stalinist Congress is proposing a STALINIST AMENDMENT!");
      await acknowledge();
      // STATE THE AMENDMENT
      amendmentHeading();
      move(2, 5);
      addText(
        "In recognition of the fact that the proletariat is being exploited",
      );
      move(3, 0);
      addText(
        "by bourgeoisie faux-leftist liberal elites, WE THE PEOPLE HEREBY",
      );
      move(4, 0);
      addText("REPEAL THE CONSTITUTION.  The former United States are to be");
      move(5, 0);
      addText("reorganized into the PEOPLE'S REPUBLIC OF AMERICA, with new");
      move(6, 0);
      addText("boundaries to be determined by leading Stalinist philosophers.");
      move(8, 5);
      addText(
        "Josef Stalin is General Secretary and Premier, forever, even after death.",
      );
      move(10, 5);
      addText(
        "The following Politburo Commissars are also chosen in perpetuity:",
      );
      move(11, 0);
      addText("People's Commissar for Foreign Affairs Vyacheslav Molotov");
      move(12, 0);
      addText("and People's Commissar for Internal Affairs Lavrentiy Beria.");
      move(14, 5);
      addText("In the event of the deaths of any of the aforementioned");
      move(15, 0);
      addText("persons, though they shall still nominally hold these posts,");
      move(16, 0);
      addText("actual decisions shall be made by Stalinist Party leaders,");
      move(17, 0);
      addText("chosen by Stalinist Party loyalists.");
      move(19, 5);
      addText(
        "Anyone attempting to petition for redress of grievances will be sent",
      );
      move(20, 0);
      addText(
        "to a gulag in newly annexed Canada or, if you're lucky, executed.",
      );
      move(22, 5);
      addText("Have a nice day.");
      move(24, 0);
      addText("Press 'C' to watch the ratification process unfold.");
      if (MonthWait.current == null) await waitForContinue();
    }
    final passed = await ratify(3, -2, -2, 1, canseethings) != 0;
    MonthWait.current?.note(
      'Stalinist amendment ${passed ? "adopted" : "rejected"}.',
    );
    if (passed) {
      music.play(MUSIC_STALINIZED);
      if (canseethings != 0) {
        move(24, 0);
        addText("Press any key to reflect on what has happened ONE LAST TIME.");
        await getKey();
      }
      amendNum = 1;
      stalinized = true;
      for (int l = 0; l < LAWNUM; l++) {
        laws[l] =
            (stalinView(l, true) ? ALIGN_ELITELIBERAL : ALIGN_ARCHCONSERVATIVE)
                .toSigned(16);
      }
      if (revolutionaryArmies.isNotEmpty) {
        invalidateFormerPresident();
        execName[EXEC_PRESIDENT].setText("Josef Stalin");
        execName[EXEC_VP].setText("Josef Stalin");
        execName[EXEC_STATE].setText("Vyacheslav Molotov");
        execName[EXEC_ATTORNEY].setText("Lavrentiy Beria");
        for (int e = 0; e < EXECNUM; e++) {
          executive[e] = ALIGN_STALINIST;
        }
        for (int l = 0; l < LAWNUM; l++) {
          laws[l] =
              (stalinView(l, true)
                      ? ALIGN_ELITELIBERAL
                      : ALIGN_ARCHCONSERVATIVE)
                  .toSigned(16);
        }
        erase();
        move(8, 10);
        addText(
          "The Stalinists have destroyed all semblance of American democracy.",
        );
        move(14, 10);
        addText(
          "All hope now lies with the revolutionary armies, fighting for a new America.",
        );
        await getKey();
      } else if (canseethings != 0) {
        execName[EXEC_PRESIDENT].setText("Josef Stalin");
        execName[EXEC_VP].setText("Josef Stalin");
        execName[EXEC_STATE].setText("Vyacheslav Molotov");
        execName[EXEC_ATTORNEY].setText("Lavrentiy Beria");
        for (int e = 0; e < EXECNUM; e++) {
          executive[e] = ALIGN_STALINIST;
        }
        for (int l = 0; l < LAWNUM; l++) {
          laws[l] =
              (stalinView(l, true)
                      ? ALIGN_ELITELIBERAL
                      : ALIGN_ARCHCONSERVATIVE)
                  .toSigned(16);
        }
        await liberalAgenda(-2);
        saveHighScore(END_STALIN);
      } else {
        switch (cantseereason) {
          case 1:
            // DATING AND STALINIZED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText(
              "You went on vacation when the country was on the verge of collapse.",
            );
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Stalinists have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round up the last of you eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_DATING);
          case 2:
            // HIDING AND STALINIZED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText(
              "You went into hiding when the country was on the verge of collapse.",
            );
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Stalinists have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round the last of you up eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_HIDING);
          case 3:
            // IF YOU ARE ALL IN PRISON, YOU END UP IN A GULAG, COMRADE
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText("While you were on the inside, the country degenerated...");
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText(
              "You've been shipped off to a gulag in newly annexed Canada...",
            );
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText("Ain't no sunshine in this frozen tundra...");
            await getKey();
            saveHighScore(END_PRISON);
          case 4:
            // DISBANDED AND STALINIZED
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            erase();
            move(12, 10);
            addText("You disappeared safely, but you hadn't done enough.");
            await getKey();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            erase();
            move(12, 12);
            addText("The Stalinists have made the world in their image.");
            await getKey();
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            erase();
            move(12, 14);
            addText(
              "They'll round the last of you up eventually.  All is lost.",
            );
            await getKey();
            saveHighScore(END_DISBANDLOSS);
        }
        await resetGame();
        await viewHighScores(MUSIC_STALINIZED);
        endGame(0);
      }
    } else {
      if (canseethings != 0) {
        move(24, 0);
        addText(
          "Press any key to breathe a sigh of relief.                   ",
        );
        await acknowledge();
      }
    }
  }

  Future<int> ratify(
    int level,
    int lawview,
    int view,
    int congress,
    int canseethings,
  ) async {
    if (canseethings != 0) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("The Ratification Process:");
    }
    // THE STATE VOTE WILL BE BASED ON VIEW OF LAW
    int mood = publicMood(lawview);
    // OR OF A PARTICULAR ISSUE
    if (view >= 0) {
      mood = attitude[view];
    }
    // CONGRESS
    bool ratified = false;
    if (congress != 0) {
      ratified = true;
      if (canseethings != 0) {
        move(0, 62);
        addText("House");
        move(0, 70);
        addText("Senate");
        move(24, 0);
        addText("Press any key to watch the Congressional votes unfold.     ");
        await acknowledge();
      }
      bool yeswinH = false;
      bool yeswinS = false;
      int yesvotesH = 0;
      int yesvotesS = 0;
      int vote = 0;
      int s = 0;
      for (int l = 0; l < HOUSENUM; l++) {
        vote = house[l];
        if (vote >= -1 && vote <= 1) {
          vote += rng.draw(3) - 1;
        }
        if (level == vote) {
          yesvotesH++;
        }
        if (l == HOUSENUM - 1) {
          if (yesvotesH >= HOUSESUPERMAJORITY) {
            yeswinH = true;
          }
        }
        if (canseethings != 0) {
          if (l == HOUSENUM - 1 && yeswinH) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(2, 62);
          addText(yesvotesH);
          addText(" Yea");
          if (l == HOUSENUM - 1 && !yeswinH) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(3, 62);
          addText(l + 1 - yesvotesH);
          addText(" Nay");
        }
        if (l.remainder(4) == 0 && s < SENATENUM) {
          vote = senate[s++];
          if (vote >= -1 && vote <= 1) {
            vote += rng.draw(3) - 1;
          }
          if (level == vote) {
            yesvotesS++;
          }
        }
        if (l == HOUSENUM - 1 && yesvotesS >= SENATESUPERMAJORITY) {
          yeswinS = true;
        }
        if (canseethings != 0) {
          if (l == HOUSENUM - 1 && yeswinS) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(2, 70);
          addText(yesvotesS);
          addText(" Yea");
          if (l == HOUSENUM - 1 && !yeswinS) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (l == HOUSENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(3, 70);
          addText(s - yesvotesS);
          addText(" Nay");
          if (l.remainder(5) == 0) {
            if (MonthWait.current == null) await pauseMs(10);
          }
        }
      }
      if (!yeswinH || !yeswinS) {
        ratified = false;
      }
    } else {
      ratified = true;
    }
    if (level == 3) {
      level = -2;
    }
    // STATES
    if (ratified) {
      ratified = false;
      int yesstate = 0;
      if (canseethings != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        for (int s = 0; s < 50; s++) {
          if (s < 17) {
            move(5 + s, 0);
          } else if (s < 34) {
            move(5 + s - 17, 27);
          } else {
            move(5 + s - 34, 54);
          }
          addText(stateName(s));
        }
        move(24, 0);
        addText("Press any key to watch the State votes unfold.              ");
        await acknowledge();
      }
      int vote = 0;
      int smood = 0;
      for (int s = 0; s < STATENUM; s++) {
        smood = mood;
        // State biases.
        final multiplier = 5 + rng.draw(3);
        switch (s) {
          case 0:
            smood -= 3 * multiplier;
          case 1:
            smood -= 4 * multiplier;
          case 2:
            smood -= 1 * multiplier;
          case 3:
            smood -= 2 * multiplier;
          case 4:
            smood += 4 * multiplier;
          case 5:
            break;
          case 6:
            smood += 3 * multiplier;
          case 7:
            smood += 3 * multiplier;
          case 8:
            break;
          case 9:
            smood -= 2 * multiplier;
          case 10:
            smood += 4 * multiplier;
          case 11:
            smood -= 5 * multiplier;
          case 12:
            smood += 4 * multiplier;
          case 13:
            smood -= 1 * multiplier;
          case 14:
            smood += 1 * multiplier;
          case 15:
            smood -= 3 * multiplier;
          case 16:
            smood -= 3 * multiplier;
          case 17:
            smood -= 1 * multiplier;
          case 18:
            smood += 2 * multiplier;
          case 19:
            smood += 3 * multiplier;
          case 20:
            smood += 6 * multiplier;
          case 21:
            smood += 2 * multiplier;
          case 22:
            smood += 2 * multiplier;
          case 23:
            smood -= 4 * multiplier;
          case 24:
            smood -= 1 * multiplier;
          case 25:
            smood -= 2 * multiplier;
          case 26:
            smood -= 3 * multiplier;
          case 27:
            break;
          case 28:
            smood += 1 * multiplier;
          case 29:
            smood += 3 * multiplier;
          case 30:
            smood += 1 * multiplier;
          case 31:
            smood += 5 * multiplier;
          case 32:
            smood -= 1 * multiplier;
          case 33:
            smood -= 3 * multiplier;
          case 34:
            break;
          case 35:
            smood -= 4 * multiplier;
          case 36:
            smood += 3 * multiplier;
          case 37:
            smood += 2 * multiplier;
          case 38:
            smood += 4 * multiplier;
          case 39:
            smood -= 5 * multiplier;
          case 40:
            smood -= 3 * multiplier;
          case 41:
            smood -= 2 * multiplier;
          case 42:
            smood -= 4 * multiplier;
          case 43:
            smood -= 6 * multiplier;
          case 44:
            smood += 5 * multiplier;
          case 45:
            break;
          case 46:
            smood += 3 * multiplier;
          case 47:
            smood -= 2 * multiplier;
          case 48:
            smood += 2 * multiplier;
          case 49:
            smood -= 5 * multiplier;
        }
        vote = -2;
        if (rng.draw(100) < smood) {
          vote++;
        }
        if (rng.draw(100) < smood) {
          vote++;
        }
        if (rng.draw(100) < smood) {
          vote++;
        }
        if (rng.draw(100) < smood) {
          vote++;
        }
        if (vote == 1 && rng.draw(2) == 0) {
          vote = 2;
        }
        if (vote == -1 && rng.draw(2) == 0) {
          vote = -2;
        }
        if (canseethings != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          if (s < 17) {
            move(5 + s, 22);
          } else if (s < 34) {
            move(5 + s - 17, 49);
          } else {
            move(5 + s - 34, 76);
          }
        }
        if (vote == level) {
          yesstate++;
          if (canseethings != 0) {
            addText("Yea");
          }
        } else if (canseethings != 0) {
          addText("Nay");
        }
        if (canseethings != 0) {
          if (s == STATENUM - 1 && yesstate >= STATESUPERMAJORITY) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (s == STATENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(23, 50);
          addText(yesstate);
          addText(" Yea");
          if (s == STATENUM - 1 && yesstate < STATESUPERMAJORITY) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          } else if (s == STATENUM - 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(23, 60);
          addText(s + 1 - yesstate);
          addText(" Nay");
          if (MonthWait.current == null) await pauseMs(50);
        }
      }
      if (yesstate >= STATESUPERMAJORITY) {
        ratified = true;
      }
    }
    if (canseethings != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(23, 0);
      if (ratified) {
        addText("AMENDMENT ADOPTED.");
      } else {
        addText("AMENDMENT REJECTED.");
      }
    }
    return ratified ? 1 : 0;
  }

  void amendmentHeading() {
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    textAt(0, 0, "Proposed Amendment ");
    romanNumeral(amendNum);
    addText(" to the United States Constitution:");
  }

  Future<void> completeEvilPlan(
    Creature? supervillain,
    int villaintype,
    int villainalign,
    int canseethings,
  ) async {
    const viewprob = VIEWNUM;
    const lawprob = LAWNUM;
    const houseprob = 2;
    const senateprob = 4;
    const courtprob = 4;
    const execprob = 2;
    final choice = rng.draw(
      viewprob + lawprob + houseprob + senateprob + courtprob + execprob,
    );
    int reallaw = -1;
    int realview = -1;
    int i = 0;
    final tempName = FixedText(100);
    erase();
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(0, 0);
    if (choice >= viewprob + lawprob) {
      switch (villainalign) {
        case ALIGN_ARCHCONSERVATIVE:
          addText("Arch-conservative supervillain ");
        case ALIGN_STALINIST:
          addText("Comerade supervillain ");
        default:
          addText("CompleteEvilPlan: villain alignment ");
          addText(villainalign);
          addText(" bad");
          if (canseethings != 0) await readKey();
          endGame(1);
      }
    } else {
      addText("Supervillain ");
    }
    addText(supervillain!.name);
    addText(" has executed an evil plan!");
    move(2, 0);
    if (choice < viewprob) {
      realview = rng.draw(VIEWNUM);
      // Supervillains cannot change public opinion on a view directly unless the law corresponding to that view is also C+. If it isn't C+, then the plan is redirected to the law.
      switch (realview) {
        case VIEW_GAY:
          reallaw = LAW_GAY;
        case VIEW_DEATHPENALTY:
          reallaw = LAW_DEATHPENALTY;
        case VIEW_TAXES:
          reallaw = LAW_TAX;
        case VIEW_NUCLEARPOWER:
          reallaw = LAW_NUCLEARPOWER;
        case VIEW_ANIMALRESEARCH:
          reallaw = LAW_ANIMALRESEARCH;
        case VIEW_FOOD:
          reallaw = LAW_ANIMALRESEARCH;
        case VIEW_POLICEBEHAVIOR:
          reallaw = LAW_POLICEBEHAVIOR;
        case VIEW_TORTURE:
          reallaw = LAW_TORTURE;
        case VIEW_INTELLIGENCE:
          reallaw = LAW_PRIVACY;
        case VIEW_FREESPEECH:
          reallaw = LAW_FREESPEECH;
        case VIEW_PATRIOTISM:
          reallaw = LAW_FLAGBURNING;
        case VIEW_GENETICS:
          reallaw = LAW_SUPERHUMANS;
        case VIEW_GUNCONTROL:
          reallaw = LAW_GUNCONTROL;
        case VIEW_SWEATSHOPS:
          reallaw = LAW_LABOR;
        case VIEW_POLLUTION:
          reallaw = LAW_POLLUTION;
        case VIEW_CORPORATECULTURE:
          reallaw = LAW_CORPORATE;
        case VIEW_CEOSALARY:
          reallaw = LAW_CORPORATE;
        case VIEW_WOMEN:
          reallaw = LAW_WOMEN;
        case VIEW_SEXUALFREEDOM:
          reallaw = LAW_SEXUALFREEDOM;
        case VIEW_ATHLETICS:
          reallaw = LAW_WOMEN;
        case VIEW_CIVILRIGHTS:
          reallaw = LAW_CIVILRIGHTS;
        case VIEW_DRUGS:
          reallaw = LAW_DRUGS;
        case VIEW_IMMIGRATION:
          reallaw = LAW_IMMIGRATION;
        case VIEW_MILITARY:
          reallaw = LAW_MILITARY;
        case VIEW_UNITEDNATIONS:
          reallaw = LAW_UNITEDNATIONS;
        case VIEW_PRISONS:
          reallaw = LAW_PRISONS;
        case VIEW_ELECTIONS:
          reallaw = LAW_ELECTIONS;
        case VIEW_BIODIVERSITY:
          reallaw = LAW_BIODIVERSITY;
        case VIEW_RELIGION:
          reallaw = LAW_RELIGION;
        case VIEW_AMERINDIANS:
          reallaw = LAW_AMERINDIANS;
        case VIEW_SUPERHUMANS:
          reallaw = LAW_SUPERHUMANS;
        default:
          reallaw = -1;
      }
    } else if (choice < viewprob + lawprob) {
      reallaw = rng.draw(LAWNUM);
    }
    // Now, see if there is a law being affected
    if (reallaw >= 0) {
      if (laws[reallaw] > ALIGN_ARCHCONSERVATIVE) {
        // Yes! The supervillain will set this law to arch-conservative status!
        addText(getLaw(reallaw));
        addText(" has suddenly been made Arch-conservative!");
        final oldLaws = List<int>.of(laws);
        laws[reallaw] = ALIGN_ARCHCONSERVATIVE;
        updateworldLaws(laws, oldLaws);
        if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
        return;
      } else if (realview < 0) {
        // Try to complete another evil plan
        await completeEvilPlan(
          supervillain,
          villaintype,
          villainalign,
          canseethings,
        );
        return;
      }
    }
    // No law is being affected, either because a law wasn't the target or because it was already C+. What about views?
    if (realview >= 0) {
      if (attitude[realview] >= 10) {
        // Yes! The supervillain will set this view to arch-conservative status!
        addText("The villain mind-controlled the public into believing ");
        move(3, 0);
        addText(getView(realview, false));
        addText(" is/are not worth believing in Liberalism!");
        attitude[realview] = 0;
        if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
        await checkMovieInspiration(
          100,
          GENRE_SUPERHERO,
          -1,
          realview,
          ALIGN_ARCHCONSERVATIVE,
          INSPIRATION_EVILPLAN,
          -1,
          canseethings,
        );
        return;
      } else {
        // Try to complete another evil plan
        await completeEvilPlan(
          supervillain,
          villaintype,
          villainalign,
          canseethings,
        );
        return;
      }
    }
    // If we've gotten here, then it means it's time to do a fixed election of some kind.
    if (choice < viewprob + lawprob + houseprob) {
      addText(
        "The villain has corrupted about a fifth of the House of Representatives!",
      );
      if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
      for (i = 0; i < HOUSENUM; i++) {
        if (rng.draw(5) == 0) {
          house[i] = villainalign;
        }
      }
    } else if (choice < viewprob + lawprob + houseprob + senateprob) {
      addText("The villain has corrupted about a fifth of the Senate!");
      if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
      for (i = 0; i < SENATENUM; i++) {
        if (rng.draw(5) == 0) {
          senate[i] = villainalign;
        }
      }
    } else if (choice <
        viewprob + lawprob + houseprob + senateprob + courtprob) {
      addText("The villain has replaced a justice on the Supreme Court!");
      if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
      final oldLaws = List<int>.of(laws);
      final previousStalin = courtStalin;
      final previousLiberal = courtLiberal;
      final previousAutoCourt = autoCourt;
      // The court selects a Stalinist when the adjusted consensus is below -2.1.
      if (villainalign == ALIGN_ARCHCONSERVATIVE) {
        courtStalin = 0;
        courtLiberal = -1000;
      } else if (villainalign == ALIGN_STALINIST) {
        courtStalin = -1000;
        courtLiberal = 0;
      }
      autoCourt = 3;
      await supremeCourt(1, canseethings);
      courtStalin = previousStalin;
      courtLiberal = previousLiberal;
      autoCourt = previousAutoCourt;
      updateworldLaws(laws, oldLaws);
    } else {
      addText("The villain has replaced the U.S. president!");
      if (canseethings != 0) await acknowledgeRaw(screen.text(0, 4));
      if (villainalign == ALIGN_ARCHCONSERVATIVE) {
        presParty = CONSERVATIVE_PARTY;
      } else if (villainalign == ALIGN_STALINIST) {
        presParty = STALINIST_PARTY;
      }
      invalidateFormerPresident();
      executive[EXEC_PRESIDENT] = villainalign;
      generateName(tempName, GENDER_WHITEMALEPATRIARCH);
      execTerm = 1;
      execName[EXEC_PRESIDENT].setText(tempName.toString());
      for (i = EXEC_PRESIDENT + 1; i < EXECNUM; i++) {
        fillCabinetPost(i);
      }
      move(4, 0);
      if (villainalign == ALIGN_STALINIST) {
        addText("Comerade ");
      }
      addText(execName[EXEC_PRESIDENT]);
      addText(" is now president!");
    }
  }

  void factionArmyWeakening(int factiontype, int scale) {
    for (int a = 0; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      // 3.0.2 tests the faction type itself when adjusting strength.
      if (factiontype == 1) {
        revolutionaryArmies[a].strength -= 4 * scale;
      } else if (factiontype == -1) {
        revolutionaryArmies[a].strength += scale;
      }
    }
  }
}
