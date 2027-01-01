// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension BaseAgendaRules on TerraSimulation {
  Future<bool> liberalAgenda(int won) async {
    int page = 0;
    int y = 0;
    while (true) {
      erase();
      if (won == 1) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Triumph of the Liberal Agenda");
        music.play(MUSIC_VICTORY);
      }
      if (won == 2) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Triumph of the Biocentrist Agenda");
        music.play(MUSIC_VICTORY);
      } else if (won == -1 || won == -2) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Abject Failure of the Liberal Agenda");
        if (won == -1) {
          music.play(MUSIC_REAGANIFIED);
        }
        if (won == -2) {
          music.play(MUSIC_STALINIZED);
        }
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Status of the Liberal Agenda");
        music.play(MUSIC_LIBERALAGENDA);
      }
      if (page < 0) {
        page = PAGENUM - 1;
      }
      if (page >= PAGENUM) {
        page = 0;
      }
      switch (page) {
        case PAGE_LEADERS:
          {
            move(1, 0);
            addText(
              "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c2\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00bf",
            );
            move(2, 0);
            addText(
              "\u00ba GENERAL SUMMARY \u00ba ISSUES A \u00b3 ISSUES B \u00b3",
            );
            move(3, 0);
            addText(
              "\u00bc                 \u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd",
            );
            int align = executive[EXEC_PRESIDENT];
            setAlignmentColor(align, true);
            move(5, 0);
            if (won == -1) {
              addText("King: ");
            } else if (won == -2) {
              addText("General Secretary: ");
            } else {
              addText("President ");
              if (execTerm == 1) {
                addText("(1st Term):");
              } else {
                addText("(2nd Term):");
              }
            }
            if (won == -2) {
              move(5, 30);
            } else {
              move(5, 25);
            }
            addText(execName[EXEC_PRESIDENT]);
            align = executive[EXEC_VP];
            setAlignmentColor(align, true);
            move(6, 0);
            if (won == -1) {
              addText("Minister of Love: ");
            } else if (won == -2) {
              addText("Premier: ");
            } else {
              addText("Vice President: ");
            }
            if (won == -2) {
              move(6, 30);
            } else {
              move(6, 25);
            }
            addText(execName[EXEC_VP]);
            align = executive[EXEC_STATE];
            setAlignmentColor(align, true);
            move(7, 0);
            if (won == -1) {
              addText("Minister of Peace: ");
            } else if (won == -2) {
              addText("Foreign Affairs Commissar: ");
            } else {
              addText("Secretary of State: ");
            }
            if (won == -2) {
              move(7, 30);
            } else {
              move(7, 25);
            }
            addText(execName[EXEC_STATE]);
            align = executive[EXEC_ATTORNEY];
            setAlignmentColor(align, true);
            move(8, 0);
            if (won == -1) {
              addText("Minister of Truth: ");
            } else if (won == -2) {
              addText("Internal Affairs Commissar: ");
            } else {
              addText("Attorney General: ");
            }
            if (won == -2) {
              move(8, 30);
            } else {
              move(8, 25);
            }
            addText(execName[EXEC_ATTORNEY]);
            if (won == -1) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(10, 0);
              addText("The Congress consists of CEOs and televangelists.");
            } else if (won == -2) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(10, 0);
              addText("The Congress consists of Stalinist Party loyalists.");
            } else {
              final housemake = <int>[0, 0, 0, 0, 0, 0];
              for (int h = 0; h < HOUSENUM; h++) {
                housemake[house[h] + 2]++;
              }
              if (housemake[5] +
                      (housemake[0] > housemake[4]
                          ? housemake[4]
                          : housemake[0]) >=
                  HOUSEMAJORITY) {
                align = ALIGN_STALINIST;
              } else if (housemake[0] >= HOUSEMAJORITY) {
                align = ALIGN_ARCHCONSERVATIVE;
              } else if (housemake[4] >= HOUSEMAJORITY) {
                align = ALIGN_ELITELIBERAL;
              } else if (housemake[0] + housemake[1] >= HOUSEMAJORITY) {
                align = ALIGN_CONSERVATIVE;
              } else if (housemake[3] + housemake[4] >= HOUSEMAJORITY) {
                align = ALIGN_LIBERAL;
              } else {
                align = ALIGN_MODERATE;
              }
              setAlignmentColor(align, true);
              textAt(10, 0, "House: ");
              if (stalinMode) {
                addText("${housemake[5]}Sta, ");
              }
              addText("${housemake[4]}Lib+, ");
              addText("${housemake[3]}Lib, ");
              addText("${housemake[2]}Mod, ");
              addText("${housemake[1]}Cons, ");
              addText("${housemake[0]}Cons+");
              final senatemake = <int>[0, 0, 0, 0, 0, 0];
              for (int s = 0; s < SENATENUM; s++) {
                senatemake[senate[s] + 2]++;
              }
              senatemake[executive[EXEC_VP] + 2]++;
              if (senatemake[5] +
                      (senatemake[0] > senatemake[4]
                          ? senatemake[4]
                          : senatemake[0]) >=
                  SENATEMAJORITY) {
                align = ALIGN_STALINIST;
              } else if (senatemake[0] >= SENATEMAJORITY) {
                align = ALIGN_ARCHCONSERVATIVE;
              } else if (senatemake[4] >= SENATEMAJORITY) {
                align = ALIGN_ELITELIBERAL;
              } else if (senatemake[0] + senatemake[1] >= SENATEMAJORITY) {
                align = ALIGN_CONSERVATIVE;
              } else if (senatemake[3] + senatemake[4] >= SENATEMAJORITY) {
                align = ALIGN_LIBERAL;
              } else {
                align = ALIGN_MODERATE;
              }
              setAlignmentColor(align, true);
              senatemake[executive[EXEC_VP] + 2]--;
              textAt(11, 0, "Senate: ");
              if (stalinMode) {
                addText("${senatemake[5]}Sta, ");
              }
              addText("${senatemake[4]}Lib+, ");
              addText("${senatemake[3]}Lib, ");
              addText("${senatemake[2]}Mod, ");
              addText("${senatemake[1]}Cons, ");
              addText("${senatemake[0]}Cons+");
            }
            if (won == -1 || won == -2) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
            } else if (won == 1) {
              setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            } else {
              final courtmake = <int>[0, 0, 0, 0, 0, 0];
              for (int s = 0; s < COURTNUM; s++) {
                courtmake[court[s] + 2]++;
              }
              if (courtmake[5] +
                      (courtmake[0] > courtmake[4]
                          ? courtmake[4]
                          : courtmake[0]) >=
                  COURTMAJORITY) {
                align = ALIGN_STALINIST;
              } else if (courtmake[0] >= COURTMAJORITY) {
                align = ALIGN_ARCHCONSERVATIVE;
              } else if (courtmake[4] >= COURTMAJORITY) {
                align = ALIGN_ELITELIBERAL;
              } else if (courtmake[0] + courtmake[1] >= COURTMAJORITY) {
                align = ALIGN_CONSERVATIVE;
              } else if (courtmake[3] + courtmake[4] >= COURTMAJORITY) {
                align = ALIGN_LIBERAL;
              } else {
                align = ALIGN_MODERATE;
              }
              setAlignmentColor(align, true);
            }
            charAt(5, 56, upperS);
            charAt(6, 56, upperU);
            charAt(7, 56, upperP);
            charAt(8, 56, upperR);
            charAt(9, 56, upperE);
            charAt(10, 56, upperM);
            charAt(11, 56, upperE);
            charAt(6, 58, upperC);
            charAt(7, 58, upperO);
            charAt(8, 58, upperU);
            charAt(9, 58, upperR);
            charAt(10, 58, upperT);
            if (won == -1) {
              textAt(7, 65, "Replaced");
              textAt(8, 63, "By Corporate");
              textAt(9, 62, "Ethics Officers");
            } else if (won == -2) {
              textAt(7, 63, "Replaced By");
              textAt(8, 62, "Stalinist Show");
              textAt(9, 63, "Trial Judges");
            } else if (won == 2) {
              textAt(7, 63, "Replaced By");
              textAt(8, 62, "Ecologists and");
              textAt(9, 63, "Paleontologists");
            } else {
              y = 4;
              for (int c = 0; c < COURTNUM; c++, y++) {
                setAlignmentColor(court[c], true);
                textAt(y, 60, courtName[c]);
              }
            }
            for (int l = 0; l < LAWNUM; l++) {
              if (won == -1 || won == -2) {
                setAlignmentColor(ALIGN_ARCHCONSERVATIVE, true);
              } else if (won == 1 && winCondition == WINCONDITION_ELITE) {
                setAlignmentColor(ALIGN_ELITELIBERAL, true);
              } else {
                setColor(COLOR_BLACK, COLOR_BLACK, true, false);
              }
              textAt(
                14 + l ~/ 3,
                l.remainder(3) * 26,
                "\u0011\u00c4\u00c4\u00c4\u00c4\u00c4\u0010",
              );
              if (won == -1 || won == -2) {
                setAlignmentColor(ALIGN_ARCHCONSERVATIVE, true);
              } else {
                setAlignmentColor(laws[l], true);
              }
              addText(getLaw(l));
              charAt(14 + l ~/ 3, l.remainder(3) * 26 + 3 - laws[l], upperO);
            }
            break;
          }
        case PAGE_ISSUES_A:
        case PAGE_ISSUES_B:
          {
            if (page == PAGE_ISSUES_A) {
              move(1, 0);
              addText(
                "\u00da\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00bf",
              );
              move(2, 0);
              addText(
                "\u00b3 GENERAL SUMMARY \u00ba ISSUES A \u00ba ISSUES B \u00b3",
              );
              move(3, 0);
              addText(
                "\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc          \u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd",
              );
            } else {
              move(1, 0);
              addText(
                "\u00da\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c2\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
              );
              move(2, 0);
              addText(
                "\u00b3 GENERAL SUMMARY \u00b3 ISSUES A \u00ba ISSUES B \u00ba",
              );
              move(3, 0);
              addText(
                "\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cf\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc          \u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd",
              );
            }
            int y = 4;
            int startinglaw = 0;
            if (page == PAGE_ISSUES_B) {
              startinglaw = 18;
            }
            for (
              int l = startinglaw;
              l < startinglaw + 18 && l < LAWNUM;
              l++, y++
            ) {
              if (won == -1 || won == -2) {
                setAlignmentColor(ALIGN_ARCHCONSERVATIVE, true);
              } else {
                setAlignmentColor(laws[l], true);
              }
              move(y, 0);
              switch (l) {
                case LAW_WOMEN:
                  if (won == -2) {
                    addText(
                      "Women are usually drafted into the armed forces to fight in place of men.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Women are considered property, and rape has been legalized.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText("Women are second-class citizens.");
                  } else if (laws[l] == -1) {
                    addText("Non-discrimination laws do not apply to gender.");
                  } else if (laws[l] == 0) {
                    addText(
                      "Women are nominally equal under law, but this is not enforced.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Women have substantial recourse against discrimination.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText("Gender equality is universally respected.");
                  } else if (won == 1) {
                    addText(
                      "Binary gender identities no longer exist, and gender segregation has ended.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Being female is considered fun, as is being male, or anything else.",
                    );
                  }
                case LAW_CIVILRIGHTS:
                  if (won == -2) {
                    addText(
                      "Entire ethnic groups are branded \"enemies of the state\".",
                    );
                  } else if (won == -1) {
                    addText(
                      "Slavery has been reintroduced, along with an apartheid system.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Civil rights laws have been repealed, ostensibly to promote \"states' rights\".",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Racial discrimination is prohibited in name only.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Pervasive racial inequality exists, although overt discrimination is illegal.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Affirmative action is in place to counteract racial discrimination.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Racial equality is guaranteed and vigorously enforced.",
                    );
                  } else if (won == 1) {
                    addText(
                      "The very idea of \"race\" has been universally discarded as pseudoscience.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Evolution is constantly producing new species of life on Earth.",
                    );
                  }
                case LAW_DRUGS:
                  if (won == -2) {
                    addText(
                      "Vodka is the only legal recreational drug in the People's Republic of America.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Talking about recreational drugs is punishable by death.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Violent criminals are released to make room for drug offenders.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Prisons are filled with the targets of a war on drugs.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Recreational drugs are prohibited unless medically prescribed.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Marijuana is regulated and taxed, but harder drugs are illegal.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Recreational drugs all are regulated and taxed like alcohol and tobacco.",
                    );
                  } else if (won == 1) {
                    addText(
                      "The government distributes free recreational drugs to anyone who wants them.",
                    );
                  } else if (won == 2) {
                    addText("Drugs are regulated only for safety.");
                  }
                case LAW_IMMIGRATION:
                  if (won == -2) {
                    addText(
                      "All Americans must carry around an internal passport, or be shot on sight.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Private border militiamen shoot suspected foreigners on sight.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Immigration is illegal, and noncitizens are shipped to Mexico at gunpoint.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "The National Guard has been deployed to the borders to slow immigration.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Great expense is taken to slow immigration, without success.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The government works to accommodate potential immigrants but deports criminals.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Immigration is unregulated, and new immigrants are welcomed warmly.",
                    );
                  } else if (won == 1) {
                    addText(
                      "There are open borders, and no distinctions between citizens and non-citizens.",
                    );
                  } else if (won == 2) {
                    addText(
                      "As the world moves toward a global government, borders are being dissolved.",
                    );
                  }
                case LAW_ELECTIONS:
                  if (won == -2) {
                    addText(
                      "Only Stalinist Party members may run in elections, and they all run unopposed.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Instead of elections, political offices are auctioned off to the highest bidder.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Virtually no ethics restrictions exist on political officeholders.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Elections are mostly unregulated, but basic ethics restrictions are in place.",
                    );
                  } else if (laws[l] == 0) {
                    addText("Moderate campaign finance reform is implemented.");
                  } else if (laws[l] == 1) {
                    addText(
                      "Election financing is transparent and well-regulated.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Election expenses are publicly funded, and voting is by ranked list.",
                    );
                  } else if (won > 0) {
                    addText(
                      "There is proportional representation, and over a dozen major political parties.",
                    );
                  }
                case LAW_MILITARY:
                  if (won == -2) {
                    addText(
                      "The military promotes Stalinism throughout the world by using force.",
                    );
                  } else if (won == -1) {
                    addText(
                      "The massive military kills dissenters at home and conquers poor nations abroad.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Out-of-control military spending funds several ongoing wars around the world.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Massive investment is put into the military, which always seems to be at war.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Military spending is growing each year to fund overseas military adventures.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The military is not a major priority, and mostly does peacekeeping missions.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "The military has been weakened significantly, as there is little need for it.",
                    );
                  } else if (won == 1) {
                    addText(
                      "The military has been abolished, and the world is at peace - for now.",
                    );
                  } else if (won == 2) {
                    addText(
                      "The massive military explores space, boldly going where no one has gone before!",
                    );
                  }
                case LAW_UNITEDNATIONS:
                  if (won == -2) {
                    addText(
                      "The United Nations has fallen like the League of Nations before it, for the same reason.",
                    );
                  } else if (won == -1) {
                    addText(
                      "The United Nations has fallen like the League of Nations before it, for the same reason.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "The U.S. military is actively engaged in fighting U.N. peacekeeping forces.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "The U.S. actively flaunts U.N. policy to impose its own world order.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "U.S. foriegn policy largely ignores the wishes of the world at large.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "America contributes to the United Nations, but halfheartedly.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "The United States actively contributes to United Nations peacekeeping around the world.",
                    );
                  } else if (won == 1) {
                    addText("America is a nation in the U.N., like any other.");
                  } else if (won == 2) {
                    addText(
                      "A new worldwide scientific initiative is peacefully colonizing other planets.",
                    );
                  }
                case LAW_TORTURE:
                  if (won == -2) {
                    addText(
                      "The Internal Affairs Commissariat constantly invents new methods of torture.",
                    );
                  } else if (won == -1) {
                    addText(
                      "The new Inquisition tortures heretics, blasphemers, and non-Christians to death.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Military and intelligence interrogators regularly engage in torture.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "The line between standard interrogation and torture is severely blurred.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Torture allegations still occasionally crop up, despite an official ban.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The government strongly enforces a ban on torture.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "The nation is a respected international leader on Moral Interrogation Practices.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Terrorism ended after the government formally apologized to terrorist leaders.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Terrorism ended after its conspiratorial motivations disappeared.",
                    );
                  }
                case LAW_PRISONS:
                  if (won == -2) {
                    addText(
                      "The former nation of Canada has been annexed and filled with Stalinist gulags.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Prisoners must fight to the death in corporate-sponsored gladiatorial bouts.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Prisoners are often subject to torture and slave labor.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Prisoners suffer from horrible conditions and lack of basic rights.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Prisoners receive basic rights and services, but reports of abuse are common.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The prisons are regulated to protect prisoners' rights and safety.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "The prisons are targeted at rehabilitation, rather than punishment.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Instead of prison, criminals supposedly voluntarily attend free support groups.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Prisons are schools where criminals learn lawful professions.",
                    );
                  }
                case LAW_TAX:
                  if (won == -2) {
                    addText(
                      "Having any money whatsoever is punishable by 20 years in a gulag.",
                    );
                  } else if (won == -1) {
                    addText(
                      "There are no taxes, yet most people have no money.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "The tax code is a nightmare designed to maintain class structure.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "A flat tax is in effect, and there is no capital gains or inheritance tax.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Taxes are moderate, but the code is full of loopholes.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The wealthy are heavily taxed under a progressive taxation system.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Rich people are virtually unheard of, due to taxation.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Money has been replaced by hours of work credits, and everybody's work is equal.",
                    );
                  } else if (won == 2) {
                    addText(
                      "People voluntarily contribute to the advancement of science.",
                    );
                  }
                case LAW_SEXUALFREEDOM:
                  if (won == -2) {
                    addText(
                      "Everyone is assigned a spouse by callous bureaucrats.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Sex is a crime even for married people, except with permits from a recognized corporation or the state.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Marriages are arranged, and sex contrary to the genetic fitness of the state state is treason.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "People are mostly free to marry as they choose (with exceptions), but sex outside of marriage is a serious crime.",
                    );
                  } else if (laws[l] == 0) {
                    addText("Free love is officially discouraged by law.");
                  } else if (laws[l] == 1) {
                    addText("Sexuality is generally legal.");
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Consenting adults are free to have sex with anyone they choose.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Marriage as an institution is either abolished or renewed each day.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Open marriage is legal, and most people engage in it.",
                    );
                  }
                case LAW_ANIMALRESEARCH:
                  if (won == -2) {
                    addText(
                      "All forms of human experimentation on \"class enemies\" are encouraged.",
                    );
                  } else if (won == -1) {
                    addText(
                      "All forms of human experimentation on the poor are encouraged.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Animals are property that can be experimented upon freely.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Animal testing is self-regulated by the scientific community.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Animal research is regulated with a system of licenses and certificates.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Animal research is strictly regulated by purpose and suffering caused.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Animals are people, too, and have full citizenship rights.",
                    );
                  } else if (won > 0) {
                    addText(
                      "All species of life have equal rights as people, even bacteria.",
                    );
                  }
                case LAW_POLICEBEHAVIOR:
                  if (won == -2) {
                    addText(
                      "Everyone lives in constant fear of the Stalinist Party's Secret Police.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Privatized police get bonuses on their paychecks for every person they kill.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText("Law enforcement is given free reign.");
                  } else if (laws[l] == -1) {
                    addText(
                      "Even the worst police misconduct only earns slap-on-the-wrist punishments.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Law enforcement is regulated to prevent extreme misconduct.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Law enforcement has heavy oversight and freedom-of-information requirements.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "All law enforcement positions are subject to election and recall.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Criminals usually follow the honor system and turn themselves in.",
                    );
                  } else if (won == 2) {
                    addText(
                      "The main job of police is to give directions to people who get lost.",
                    );
                  }
                case LAW_PRIVACY:
                  if (won == -2) {
                    addText(
                      "Citizens have to spy on each other and report to the Stalinist Party.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Very detailed reports on each citizen are easily accessible to corporations.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Any corporation requesting private information is granted unrestricted access.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Privacy laws are full of loopholes and security backdoors are in everything.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Basic safeguards for medical and financial privacy are in place but ineffective.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "All areas of privacy are protected with strong, effective safeguards.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Individual privacy is sacred, and state-of-the-art safeguards are mandatory.",
                    );
                  } else if (won == 1) {
                    addText(
                      "All large organizations are prohibited from keeping any data about anyone.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Individuals are free to contribute data about themselves for science.",
                    );
                  }
                case LAW_DEATHPENALTY:
                  if (won == -2) {
                    addText("Class enemies receive mandatory death sentences.");
                  } else if (won == -1) {
                    addText(
                      "Poor and minority criminals receive mandatory death sentences.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText("People can be put to death for minor offenses.");
                  } else if (laws[l] == -1) {
                    addText(
                      "The death penalty is actively enforced in many states.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "The death penalty is in effect but under scrutiny.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "The death penalty is only permitted in extreme cases.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "The death penalty is considered barbaric and never practiced.",
                    );
                  } else if (won == 1) {
                    addText(
                      "The death penalty, like all other harsh punishments, has been abolished.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Resurrected predatory dinosaurs eat people who do evil things.",
                    );
                  }
                case LAW_NUCLEARPOWER:
                  if (won == -2) {
                    addText(
                      "Nuclear power plants routinely have meltdowns but keep getting built.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Nuclear power plants are ubiquitous and cancer rates are astronomical.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE &&
                      laws[LAW_POLLUTION] != ALIGN_ELITELIBERAL) {
                    addText(
                      "Nuclear power is wildly proliferating with no controls or regulation at all.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE &&
                      laws[LAW_POLLUTION] == ALIGN_ELITELIBERAL) {
                    addText(
                      "Nuclear power is rapidly proliferating but excessive engineering has made it safe.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Nuclear power is a preferred energy source and the industry self-regulates.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Nuclear power is often an energy source and only moderately regulated.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Nuclear power is intensely regulated and rarely used anymore.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Nuclear power is illegal and the leftover nuclear waste is being cleaned up.",
                    );
                  } else if (won == 1) {
                    addText(
                      "A global ban on nuclear power and nuclear weapons is enforced by UN inspectors.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Nuclear fusion makes old fission and fossil fuels obsolete.",
                    );
                  }
                case LAW_POLLUTION:
                  if (won == -2) {
                    addText(
                      "State-run industries pollute so much, the workers all have cancer.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Deformed children are the norm in the vast industrial wastelands.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText("Industry may pollute as much as they like.");
                  } else if (laws[l] == -1) {
                    addText("Industry voluntarily regulates pollution.");
                  } else if (laws[l] == 0) {
                    addText(
                      "Industry is subject to moderate pollution regulations.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Industry is subject to strict pollution regulations.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Industry is subject to zero-tolerance pollution regulations.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Pollution is spoken of in history books, but sadly some of its effects remain.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Photosynthetic life forms pollute the atmosphere with oxygen gas.",
                    );
                  }
                case LAW_LABOR:
                  if (won == -2) {
                    addText(
                      "The state has nationalized all industries and assigns everyone jobs.",
                    );
                  } else if (won == -1) {
                    addText(
                      "People are bred in pens to be farmed out to corporations like beasts.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "There is no weekend, children are forced to work, and workers can't afford food.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Working conditions are deplorable and there is no minimum wage.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Workers are underpaid, have lousy benefits, and get fired if they complain.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Workers are fairly compensated, have good benefits, and are difficult to fire.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "There are universal workers' rights and a high guaranteed minimum income.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Wage slavery has been abolished, and robots have been built to do all the work.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Workers are professionals: they have jobs they are skilled at and enjoy.",
                    );
                  }
                case LAW_GAY:
                  if (won == -2) {
                    addText(
                      "Homosexuals are executed regularly for their \"bourgeoisie decadence\".",
                    );
                  } else if (won == -1) {
                    addText(
                      "Homosexuals are executed regularly for \"promoting the Gay Agenda\".",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Homosexuals are routinely persecuted with no recourse.",
                    );
                  } else if (laws[l] == -1) {
                    addText("Homosexuals are not tolerated.");
                  } else if (laws[l] == 0) {
                    addText(
                      "Homosexuals are grudgingly tolerated but have few equal rights.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Homosexuals have many rights shared by heterosexuals.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Homosexuals have equal rights that are vigorously protected.",
                    );
                  } else if (won == 1) {
                    addText(
                      "All sexual orientations are accepted, and most people are polyamorous.",
                    );
                  } else if (won == 2) {
                    addText(
                      "With the evolutionary benefit for homosexuality now known, all are accepted.",
                    );
                  }
                case LAW_CORPORATE:
                  if (won == -2) {
                    addText(
                      "All forms of private enterprise are punishable by death.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Corporations under the King run the country in a feudal system.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Corporations essentially run the country in a feudal system.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Corporate culture is corrupt and there is a great disparity in wages.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Corporations are moderately regulated, although wages are still unfair.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Corporations are stiffly regulated, and executive compensation is reasonable.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Corporations are subject to intense regulation, and there is a maximum wage law.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Corporations have been abolished, along with the rest of capitalism.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Corporations are small, independent ventures of free citizens.",
                    );
                  }
                case LAW_FREESPEECH:
                  if (won == -2) {
                    addText("Counterrevolutionary speech is a capital crime.");
                  } else if (won == -1) {
                    addText(
                      "Even *THINKING* about saying something unacceptable is a capital crime.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Armored squads are tasked with suppressing unacceptable speech.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "People who express unpopular opinions are often harassed and mistreated.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Free speech is legal, with minor exceptions, and is usually tolerated.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Free speech is legally protected and publicly encouraged.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Free speech is strongly protected and universally supported.",
                    );
                  } else if (won > 0) {
                    addText(
                      "Free speech is sacrosanct and diverse points of view are celebrated.",
                    );
                  }
                case LAW_FLAGBURNING:
                  if (won == -2) {
                    addText(
                      "Flags of the old American regime are burnt primarily as fuel.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Images or words describing flag burning are punished by death.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Burning the flag is a serious crime on par with murder.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Burning the flag is a felony and vigorously prosecuted.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Flag-burning is a misdemeanor, but not a serious crime.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Flag-burning is technically legal but stigmatized as unpatriotic.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE ||
                      won == 2) {
                    addText(
                      "The right of flag-burning is upheld even by its critics.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Flag-burning is traditionally done on July 4th to celebrate freedom.",
                    );
                  }
                case LAW_GUNCONTROL:
                  if (won == -2) {
                    addText("Anyone owning a gun is executed by firing squad.");
                  } else if (won == -1) {
                    addText(
                      "Gangs of young children carrying AK-47s roam the streets.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Machine guns, tanks, and missiles can be bought and sold freely.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Military weapons are banned, but similar-looking guns are available.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "A comprehensive ban on military-style weapons is in effect.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Most guns cannot be sold to anyone outside of law enforcement.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "It is illegal to buy or sell a gun, or carry one in public.",
                    );
                  } else if (won == 1) {
                    addText("All gun manufacturers have been shut down.");
                  } else if (won == 2) {
                    addText(
                      "There is always the risk that some aliens may be hostile, so weapons remain.",
                    );
                  }
                case LAW_BIODIVERSITY:
                  if (won == -2) {
                    addText(
                      "Unsustainable industries exhaust Earth's resources before the capitalists can.",
                    );
                  } else if (won == -1) {
                    addText(
                      "The current mass extinction rivals only the Permian-Triassic extinction event.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Corporations deplete Earth's natural resources like there's no tomorrow.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Only national parks are protected from rampant habitat loss.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Environmental impact reports are required, but offer only some protection.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Laws are in place to protect the natural world from human activity.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Biodiversity conservation is pursued zealously and nature is rebounding.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Over half of the world is in national parks, and the wave of extinction is over.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Extinct species are being brought back around the world, using magic.",
                    );
                  }
                case LAW_RELIGION:
                  if (won == -2) {
                    addText(
                      "Any kind of spirituality is a crime punishable by execution.",
                    );
                  } else if (won == -1) {
                    addText(
                      "The law code is based on Biblical law.  Heretics are burnt at the stake.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Actively practicing non-approved faiths is a serious crime.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Adherents of disapproved of religions can be freely harassed.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "While religious freedom is permitted, some are given special benefits.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "People of different beliefs are generally tolerated.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "People are encouraged to practice any faith they wish.",
                    );
                  } else if (won > 0) {
                    addText(
                      "All beliefs are permitted, and many build their own religions.",
                    );
                  }
                case LAW_AMERINDIANS:
                  if (won == -2) {
                    addText(
                      "Everyone must abandon culture to join the Workers' Paradise.",
                    );
                  } else if (won == -1) {
                    addText(
                      "There are no Injuns anymore.  They were all massacred in concentration camps.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Injuns are citizens of enemy nations and therefore POWs.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "Indians only have rights on their reservations, and very few rights at that.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "Amerindians are a poor minority like any other, and largely forgotten.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "Native Americans are a treasured part of our heritage.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "First Nation tribes are prosperous, self-governing states.",
                    );
                  } else if (won > 0) {
                    addText(
                      "Even First Nationals don't own America; Mother Nature owns it.",
                    );
                  }
                case LAW_SUPERHUMANS:
                  if (won == -2) {
                    addText(
                      "The state creates super-soldiers to impose Stalinist tyranny worldwide.",
                    );
                  } else if (won == -1) {
                    addText(
                      "Corporations create super-soldiers to conquer poor nations and crush dissent.",
                    );
                  } else if (laws[l] == ALIGN_ARCHCONSERVATIVE) {
                    addText(
                      "Failing to comply with the Superpower Registration Act is treason.",
                    );
                  } else if (laws[l] == -1) {
                    addText(
                      "A comic code is in full, legal effect: secret identities must stay secret.",
                    );
                  } else if (laws[l] == 0) {
                    addText(
                      "The public dreams about superheroes; the state covets them.",
                    );
                  } else if (laws[l] == 1) {
                    addText(
                      "People with unusual abilities have the same rights as everybody else.",
                    );
                  } else if (won == 0 ||
                      won == 1 && winCondition != WINCONDITION_ELITE) {
                    addText(
                      "Superheroes receive sensitivity training and promote Liberal Justice.",
                    );
                  } else if (won == 1) {
                    addText(
                      "Superheroes have all retired; the world is already saved.",
                    );
                  } else if (won == 2) {
                    addText(
                      "Superheroes promote justice throughout the universe, not merely on Earth.",
                    );
                  }
              }
            }
            break;
          }
      }
      if (won == 1) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        if (winCondition == WINCONDITION_EASY) {
          textAt(23, 0, "The country has achieved Liberal status!");
        } else {
          textAt(23, 0, "The country has achieved Elite Liberal status!");
        }
        textAt(24, 0, "Press 'L' to view the high score list.");
        final c = await getKey();
        if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
        } else if (c == Key.l) {
          break;
        }
      }
      if (won == 2) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        textAt(23, 0, "Life on Earth is now free to reach for the stars!");
        textAt(24, 0, "Press 'L' to view the high score list.");
        final c = await getKey();
        if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
        } else if (c == Key.l) {
          break;
        }
      } else if (won == -1) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        textAt(23, 0, "The country has been Reaganified.");
        textAt(24, 0, "Press 'L' to view the high score list.");
        final c = await getKey();
        if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
        } else if (c == Key.l) {
          break;
        }
      } else if (won == -2) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        textAt(23, 0, "The country has been Stalinized.");
        textAt(24, 0, "Press 'L' to view the high score list.");
        final c = await getKey();
        if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
        } else if (c == Key.l) {
          break;
        }
      } else {
        move(23, 0);
        if (stalinMode) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("Stalinist  ");
        }
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        addText("Elite Liberal  ");
        if (!stalinMode) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("-  ");
        }
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        addText("Liberal  ");
        if (!stalinMode) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("-  ");
        }
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        addText("moderate  ");
        if (!stalinMode) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("-  ");
        }
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        addText("Conservative  ");
        if (!stalinMode) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("-  ");
        }
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText("Arch-Conservative");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(
          24,
          0,
          "D - disband; L - lobbies; M - movies; A - armies; cursors - other pages; other - exit.",
        );
        final c = await getKey();
        if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          page++;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          page--;
        } else if (c == Key.l) {
          await viewLobbies();
        } else if (c == Key.m) {
          await viewMovieCharacters();
        } else if (c == Key.a) {
          await viewArmies();
        } else if (c == Key.d) {
          return await confirmDisband();
        } else {
          break;
        }
      }
    }
    return false;
  }

  Future<bool> confirmDisband() async {
    const List<String> issuePhrases = <String>[
      "Corporate Accountability",
      "Free Speech",
      "Gay Marriage",
      "Abortion Rights",
      "Separation Clause",
      "Racial Equality",
      "Gun Control",
      "Campaign Finance Reform",
      "Animal Rights",
      "Worker's Rights",
      "Police Responsibility",
      "Global Warming",
      "Immigration Reform",
      "Human Rights",
      "Woman's Suffrage",
      "Right To Privacy",
      "Medical Marijuana",
      "Flag Burning",
      "Life Imprisonment",
      "Conflict Resolution",
      "Radiation Poisoning",
      "Tax Bracket",
      "Biodiversity Conservation",
      "Interfaith Dialogue",
      "Superhuman Rights",
      "First Nations",
    ];
    final word = rng.pick(issuePhrases);
    for (int pos = 0; pos < word.length;) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(0, 0, "Are you sure you want to disband?");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(
        2,
        0,
        "Disbanding scatters the Liberal Crime Squad, sending all of its members",
      );
      textAt(
        3,
        0,
        "into hiding, free to pursue their own lives.  You will be able to observe",
      );
      textAt(
        4,
        0,
        "the political situation in brief, and wait until a resolution is reached.",
      );
      textAt(
        6,
        0,
        "If at any time you determine that the Liberal Crime Squad will be needed",
      );
      textAt(
        7,
        0,
        "again, you may return to the homeless shelter to restart the campaign.",
      );
      textAt(
        9,
        0,
        "Do not make this decision lightly.  If you do need to return to action,",
      );
      textAt(
        10,
        0,
        "only the most devoted of your former members will return.",
      );
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(
        13,
        0,
        "Type this Liberal phrase to confirm (press a wrong letter to rethink it):",
      );
      for (int x = 0; x < word.length; x++) {
        if (x == pos) {
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
        } else if (x < pos) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        charAt(15, x, word.codeUnitAt(x));
      }
      if (await getKey() == lowerChar(word.codeUnitAt(pos))) {
        pos++;
        if (pos < word.length &&
            (word.codeUnitAt(pos) == Key.space ||
                word.codeUnitAt(pos) == 39 ||
                word.codeUnitAt(pos) == Key.minus)) {
          pos++;
        }
      } else {
        return false;
      }
    }
    // SET UP THE DISBAND
    for (int p = pool.length - 1; p >= 0; p--) {
      if (!pool[p].alive) {
        removeEntry(pool, p);
      } else if (pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
        removeSquadInfo(pool[p]);
        final location = pool[p].location;
        if (location < 0 || !locations[location].partOfJusticeSystem()) {
          pool[p].hiding = -1;
        }
      }
    }
    cleanGoneSquads();
    disbandtime = year;
    return true;
  }
}
