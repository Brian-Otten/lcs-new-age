// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewsMajorEventsRules on TerraSimulation {
  Future<void> constructEventStory(
    FixedText story,
    int view,
    int positive,
  ) async {
    int moviegenre = -1;
    int movieprotagonist = -1;
    int moviesetting = -1;
    int moviealign = -1;
    int movieinspiration = -1;
    story.setText("");
    if (positive != 0) {
      switch (view) {
        case VIEW_SEXUALFREEDOM:
          {
            final str = FixedText(200);
            final str2 = FixedText(200);
            final gen = FixedText(50);
            globalViolenceCounter += 5;
            story.setText(cityName());
            story.append(" - ");
            if (laws[LAW_SEXUALFREEDOM] == -2) {
              story.append(
                "A doctor that routinely performed illegal abortion-murders was ruthlessly ",
              );
            } else if (laws[LAW_SEXUALFREEDOM] == -1) {
              story.append(
                "A doctor that routinely performed illegal abortions was ruthlessly ",
              );
            } else if (laws[LAW_SEXUALFREEDOM] == 0) {
              story.append(
                "A doctor that routinely performed semi-legal abortions was ruthlessly ",
              );
            } else {
              story.append(
                "A doctor that routinely performed abortions was ruthlessly ",
              );
            }
            story.append("gunned down outside of the ");
            lastName(str, true);
            story.append(str.toString());
            story.append(" Clinic yesterday.  ");
            story.append("Dr. ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            final gn = (rng.draw(2) != 0 ? GENDER_MALE : GENDER_FEMALE)
                .toSigned(8);
            generateNameParts(dstr, dstr2, gn);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            gen.setText(gn == GENDER_FEMALE ? "her" : "his");
            story.append(" was walking to ");
            story.append(gen.toString());
            story.append(" car when, according to police reports, ");
            story.append("shots were fired from a nearby vehicle.  ");
            story.append(dstr2.toString());
            story.append(" was hit ");
            story.append(rng.draw(15) + 3);
            story.append(" times and died immediately in the parking lot.  ");
            story.append("The suspected shooter, ");
            generateNameParts(str, str2, GENDER_NEUTRAL);
            story.append(str.toString());
            story.append(" ");
            story.append(str2.toString());
            story.append(", is in custody.&r");
            story.append("  Witnesses report that ");
            story.append(str2.toString());
            story.append(
              " remained at the scene after the shooting, screaming ",
            );
            story.append(
              "verses of the Bible at the stunned onlookers.  Someone ",
            );
            story.append(
              "called the police on a cellphone and they arrived shortly thereafter.  ",
            );
            story.append(str2.toString());
            if (laws[LAW_SEXUALFREEDOM] == -2) {
              story.append(
                " later admitted to being a rogue FBI vigilante, hunting down ",
              );
              story.append(" abortion doctors as opposed to arresting them.&r");
            } else {
              story.append(
                " surrendered without a struggle, reportedly saying that God's work ",
              );
              story.append("had been completed.&r");
            }
            story.append("  ");
            story.append(dstr2.toString());
            story.append(" is survived by ");
            story.append(gen.toString());
            story.append(" ");
            int spouse = (rng.draw(2) != 0 ? GENDER_MALE : GENDER_FEMALE)
                .toSigned(8);
            if (laws[LAW_GAY] <= 1) {
              spouse = (gn == GENDER_FEMALE ? GENDER_MALE : GENDER_FEMALE)
                  .toSigned(8);
            }
            story.append(spouse == GENDER_FEMALE ? "wife" : "husband");
            story.append(" and ");
            switch (rng.draw(4)) {
              case 0:
                story.append("two");
              case 1:
                story.append("three");
              case 2:
                story.append("four");
              case 3:
                story.append("five");
            }
            story.append(" children.&r");
            moviegenre = GENRE_HORROR;
            movieprotagonist = VIEW_SEXUALFREEDOM;
            moviesetting = VIEW_RELIGION;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_SEXUALFREEDOM;
            break;
          }
        case VIEW_GAY:
          {
            story.setText(cityName());
            story.append(" - ");
            globalViolenceCounter += 5;
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            generateNameParts(dstr, dstr2, GENDER_NEUTRAL);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            if (laws[LAW_GAY] == -2) {
              story.append(", a known sexual deviant, was ");
            } else if (laws[LAW_GAY] == -1) {
              story.append(", a known homosexual, was ");
            } else {
              story.append(", a homosexual, was ");
            }
            switch (rng.draw(3)) {
              case 0:
                story.append("dragged to death behind a pickup truck");
              case 1:
                story.append("burned alive");
              case 2:
                story.append("beaten to death");
            }
            story.append(" here yesterday.  ");
            story.append("A police spokesperson reported that four suspects ");
            story.append(
              "were apprehended after a high speed chase.  Their names ",
            );
            story.append("have not yet been released.");
            story.append("&r");
            story.append(
              "  Witnesses of the freeway chase described the pickup of the alleged ",
            );
            story.append("murderers swerving wildly, ");
            switch (rng.draw(3)) {
              case 0:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("throwing [juice boxes]");
                } else {
                  story.append("throwing beer bottles");
                }
              case 1:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[relieving themselves] out the window");
                } else if (laws[LAW_FREESPEECH] == 2) {
                  story.append("pissing out the window");
                } else {
                  story.append("urinating out the window");
                }
              case 2:
                story.append("taking swipes");
            }
            story.append(" at the pursuing police cruisers.  ");
            story.append("The chase ended when ");
            switch (rng.draw(5)) {
              case 0:
                story.append("the suspects ran out of gas, ");
              case 1:
                story.append("the suspects collided with a manure truck, ");
              case 2:
                story.append("the suspects veered into a ditch, ");
              case 3:
                story.append(
                  "the suspects were surrounded by alert citizens, ",
                );
              case 4:
                story.append("the suspects were caught in traffic, ");
            }
            story.append(
              "at which point they were taken into custody.  Nobody was seriously injured during the incident.",
            );
            story.append("&r");
            story.append(
              "  Authorities have stated that they will vigorously ",
            );
            story.append("prosecute this case as a hate crime, due to the ");
            story.append("aggravated nature of the offense");
            if (laws[LAW_GAY] == -2 && laws[LAW_FREESPEECH] != -2) {
              story.append(", despite the fact that ");
              story.append(dstr.toString());
              story.append(" ");
              story.append(dstr2.toString());
              story.append(" is a known faggot");
            } else if (laws[LAW_GAY] == -2) {
              story.append(
                ", even though being gay is deviant, as we all know.",
              );
            } else {
              story.append(".");
            }
            story.append("&r");
            moviegenre = GENRE_HORROR;
            movieprotagonist = VIEW_GAY;
            moviesetting = VIEW_TORTURE;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_GAY;
            break;
          }
        case VIEW_DEATHPENALTY:
          {
            story.append(stateName(-1));
            story.append(
              " - An innocent citizen has been put to death in the electric chair.  ",
            );
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            final dstr3 = FixedText(200);
            generateLongName(dstr, dstr2, dstr3, GENDER_NEUTRAL);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(" ");
            story.append(dstr3.toString());
            story.append(" was pronounced dead at ");
            story.append(rng.draw(12) + 1);
            story.append(":");
            story.append(rng.draw(60));
            switch (rng.draw(2)) {
              case 0:
                story.append("AM");
              case 1:
                story.append("PM");
            }
            story.append(" yesterday at the ");
            final jstr = FixedText(200);
            lastName(jstr, true);
            story.append(jstr.toString());
            story.append(" Correctional Facility.&r");
            story.append("  ");
            story.append(dstr3.toString());
            story.append(" was convicted in ");
            story.append(year - rng.draw(11) - 10);
            story.append(" of 13 serial murders.  ");
            story.append(
              "Since then, numerous pieces of exculpatory evidence ",
            );
            story.append("have been produced, including ");
            switch (rng.draw(3)) {
              case 0:
                story.append("a confession from another convict.  ");
              case 1:
                story.append("a battery of negative DNA tests.  ");
              case 2:
                story.append("an admission from a former prosecutor that ");
                story.append(dstr3.toString());
                story.append(" was framed.  ");
            }
            story.append(
              "The state still went through with the execution, with a ",
            );
            story.append("spokesperson for the governor saying, ");
            story.append("\"");
            switch (rng.draw(3)) {
              case 0:
                story.append(
                  "Let's not forget the convict is colored.  You know how their kind are",
                );
                moviesetting = VIEW_CIVILRIGHTS;
              case 1:
                story.append(
                  "The convict is always referred to by three names.  ",
                );
                story.append(
                  "Assassin, serial killer, either way \u00c4\u00c4 guilty.  ",
                );
                story.append("End of story");
                moviesetting = VIEW_POLICEBEHAVIOR;
              case 2:
                story.append(
                  "The family wants closure.  We don't have time for another trial",
                );
                moviesetting = VIEW_JUSTICES;
            }
            story.append(".\"");
            story.append("&r");
            story.append(
              "  Candlelight vigils were held throughout the country last night during the execution, ",
            );
            story.append(
              "and more events are expected this evening.  If there is a bright side to be found from this ",
            );
            story.append(
              "tragedy, it will be that our nation is now evaluating the ease with which people ",
            );
            story.append("can be put to death in this country.");
            story.append("&r");
            moviegenre = GENRE_HORROR;
            movieprotagonist = VIEW_DEATHPENALTY;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_DEATHPENALTY;
            break;
          }
        case VIEW_INTELLIGENCE:
          {
            story.append(
              "Washington, DC - The FBI might be keeping tabs on you.  ",
            );
            story.append(
              "This newspaper yesterday received a collection of files from a source in the Federal Bureau of Investigations.  ",
            );
            story.append(
              "The files contain information on which people have been attending demonstrations, organizing ",
            );
            story.append(
              "unions, working for liberal organizations \u00c4\u00c4 even ",
            );
            switch (rng.draw(2)) {
              case 0:
                story.append("buying music with 'Explicit Lyrics' labels.");
                moviegenre = GENRE_PORNOGRAPHY;
                movieprotagonist = VIEW_FREESPEECH;
              case 1:
                story.append("helping homeless people");
                moviegenre = GENRE_SCIFI;
                movieprotagonist = VIEW_CEOSALARY;
            }
            story.append(".");
            story.append("&r");
            story.append(
              "  More disturbingly, the files make reference to a plan to ",
            );
            story.append(
              "\"deal with the undesirables\", although this phrase is not clarified.  ",
            );
            story.append("&r");
            story.append(
              "  The FBI refused to comment initially, but when confronted with the information, ",
            );
            story.append("a spokesperson stated, \"");
            story.append(
              "Well, you know, there's privacy, and there's privacy.  ",
            );
            story.append("It might be a bit presumptive to assume that ");
            story.append("these files deal with the one and not the other.  ");
            story.append(
              "You think about that before you continue slanging accusations",
            );
            story.append(".\"");
            story.append("&r");
            moviesetting = VIEW_INTELLIGENCE;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_INTELLIGENCE;
            break;
          }
        case VIEW_FREESPEECH:
          {
            story.setText(cityName());
            story.append(
              " - A children's story has been removed from libraries here after ",
            );
            story.append("the city bowed to pressure from religious groups.");
            story.append("&r");
            story.append("   The book, ");
            story.append("_");
            final dstr = FixedText(200);
            final nstr = FixedText(200);
            generateNameParts(nstr, dstr, GENDER_NEUTRAL);
            story.append(nstr.toString());
            story.append("_");
            story.append(dstr.toString());
            story.append("_and_the_");
            switch (rng.draw(7)) {
              case 0:
                story.append("Mysterious");
              case 1:
                story.append("Magical");
              case 2:
                story.append("Golden");
              case 3:
                story.append("Invisible");
              case 4:
                story.append("Wondrous");
              case 5:
                story.append("Amazing");
              case 6:
                story.append("Secret");
            }
            story.append("_");
            switch (rng.draw(5)) {
              case 0:
                story.append("Thing");
              case 1:
                story.append("Stuff");
              case 2:
                story.append("Object");
              case 3:
                story.append("Whatever");
              case 4:
                story.append("Something");
            }
            story.append("_, is the third in an immensely popular series by ");
            switch (rng.draw(12)) {
              case 0:
                story.append("British");
              case 1:
                story.append("Indian");
              case 2:
                story.append("Chinese");
              case 3:
                story.append("Rwandan");
              case 4:
                story.append("Palestinian");
              case 5:
                story.append("Egyptian");
              case 6:
                story.append("French");
              case 7:
                story.append("German");
              case 8:
                story.append("Iraqi");
              case 9:
                story.append("Bolivian");
              case 10:
                story.append("Columbian");
              default:
                story.append("Elbonian");
            }
            story.append(" author ");
            final c = FixedText.fromBytes([0, 0], 2);
            c[0] = (upperA + rng.draw(26)).toSigned(8);
            story.append(c.toString());
            story.append(".");
            c[0] = (upperA + rng.draw(26)).toSigned(8);
            story.append(c.toString());
            story.append(". ");
            lastName(dstr, false);
            story.append(dstr.toString());
            story.append(".  ");
            story.append(
              "Although the series is adored by children worldwide, ",
            );
            story.append("some conservatives feel that the books ");
            switch (rng.draw(5)) {
              case 0:
                story.append(
                  "glorify Satan worship and are spawned by demons from the pit.  ",
                );
                moviegenre = GENRE_HORROR;
                movieprotagonist = VIEW_RELIGION;
                moviesetting = VIEW_FREESPEECH;
              case 1:
                story.append(
                  "teach children to kill their parents and hate life.  ",
                );
                moviegenre = GENRE_HORROR;
                movieprotagonist = VIEW_GUNCONTROL;
                moviesetting = VIEW_FREESPEECH;
              case 2:
                story.append(
                  "cause violence in schools and are a gateway to cocaine use.  ",
                );
                moviegenre = GENRE_DRAMA;
                movieprotagonist = VIEW_DRUGS;
                moviesetting = VIEW_FREESPEECH;
              case 3:
                story.append(
                  "breed demonic thoughts that manifest themselves as dreams of murder.  ",
                );
                moviegenre = GENRE_HORROR;
                movieprotagonist = VIEW_GUNCONTROL;
                moviesetting = VIEW_FREESPEECH;
              case 4:
                story.append(
                  "contain step-by-step instructions to summon the Prince of Darkness.  ",
                );
                moviegenre = GENRE_FANTASY;
                movieprotagonist = VIEW_FREESPEECH;
                moviesetting = VIEW_RELIGION;
            }
            story.append(
              "In their complaint, the groups cited an incident involving ",
            );
            switch (rng.draw(3)) {
              case 0:
                story.append("a child that swore in class");
              case 1:
                story.append("a child that said a magic spell at her parents");
              case 2:
                story.append("a child that ");
                switch (rng.draw(5)) {
                  case 0:
                    story.append("pushed ");
                  case 1:
                    story.append("hit ");
                  case 2:
                    story.append("slapped ");
                  case 3:
                    story.append("insulted ");
                  case 4:
                    story.append("tripped ");
                }
                switch (rng.draw(2)) {
                  case 0:
                    story.append("his ");
                  case 1:
                    story.append("her ");
                }
                switch (rng.draw(3)) {
                  case 0:
                    story.append("older ");
                  case 1:
                    story.append("younger ");
                  case 2:
                    story.append("twin ");
                }
                switch (rng.draw(2)) {
                  case 0:
                    story.append("brother");
                  case 1:
                    story.append("sister");
                }
            }
            story.append(" as key evidence of the dark nature of the book.");
            story.append("&r");
            story.append(
              "   When the decision to ban the book was announced yesterday, ",
            );
            story.append(
              "many area children spontaneously broke into tears.  One child was ",
            );
            story.append("heard saying, \"");
            switch (rng.draw(2)) {
              case 0:
                story.append("Mamma, is ");
                story.append(nstr.toString());
                story.append(" dead?");
              case 1:
                story.append("Mamma, why did they kill ");
                story.append(nstr.toString());
                story.append("?");
            }
            story.append("\"");
            story.append("&r");
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_FREESPEECH;
            break;
          }
        case VIEW_JUSTICES:
          {
            story.setText(cityName());
            story.append(" - Conservative federal judge ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            generateNameParts(dstr, dstr2, GENDER_WHITEMALEPATRIARCH);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            if (laws[LAW_FREESPEECH] == -2) {
              story.append(
                " has resigned in disgrace after being caught with a [civil servant].",
              );
            } else {
              story.append(
                " has resigned in disgrace after being caught with a prostitute.",
              );
            }
            story.append("&r");
            story.append("  ");
            story.append(dstr2.toString());
            story.append(", who once ");
            switch (rng.draw(2)) {
              case 0:
                story.append(
                  "defied the federal government by putting a Ten Commandments monument in the local federal building",
                );
              case 1:
                story.append(
                  "stated that, \"Segregation wasn't the bad idea everybody makes it out to be these days\"",
                );
            }
            story.append(", was found with ");
            final pstr = FixedText(200);
            final pstr2 = FixedText(200);
            generateNameParts(pstr, pstr2, GENDER_NEUTRAL);
            story.append(pstr.toString());
            story.append(" ");
            story.append(pstr2.toString());
            story.append(
              " last week in a hotel during a police sting operation.  ",
            );
            story.append(
              "According to sources familiar with the particulars, ",
            );
            story.append("when police broke into the hotel room they saw ");
            switch (rng.draw(3)) {
              case 0:
                story.append(
                  "\"the most perverse and spine-tingling debauchery imaginable, at least with only two people.\"",
                );
              case 1:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "the judge [going to the bathroom in the vicinity of] the [civil servant].",
                  );
                } else if (laws[LAW_FREESPEECH] == 2) {
                  story.append("the judge pissing on the prostitute.");
                } else {
                  story.append(
                    "the judge relieving himself on the prostitute.",
                  );
                }
              case 2:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "the [civil servant] hollering like a cowboy [at a respectable distance from] the judge.",
                  );
                } else {
                  story.append(
                    "the prostitute hollering like a cowboy astride the judge.",
                  );
                }
            }
            story.append("  ");
            story.append(pstr2.toString());
            story.append(" reportedly offered ");
            switch (rng.draw(3)) {
              case 0:
                story.append("the arresting officers money");
              case 1:
                story.append("to let the officers join in");
              case 2:
                story.append("the arresting officers \"favors\"");
            }
            story.append(" in exchange for their silence.");
            story.append("&r");
            story.append("  ");
            story.append(dstr2.toString());
            story.append(
              " could not be reached for comment, although an aid stated that ",
            );
            story.append(
              "the judge would be going on a Bible retreat for a few weeks to ",
            );
            story.append("\"Make things right with the Almighty Father.\"  ");
            story.append("&r");
            moviegenre = GENRE_PORNOGRAPHY;
            movieprotagonist = VIEW_JUSTICES;
            moviesetting = VIEW_RELIGION;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_JUSTICES;
            break;
          }
        case VIEW_AMRADIO:
          {
            story.setText(cityName());
            story.append(" - Well-known AM radio personality ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            generateNameParts(dstr, dstr2, GENDER_WHITEMALEPATRIARCH);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(
              " went off for fifteen minutes in an inexplicable rant ",
            );
            story.append(
              "two nights ago during the syndicated radio program \"",
            );
            switch (rng.draw(3)) {
              case 0:
                story.append("Straight");
              case 1:
                story.append("Real");
              case 2:
                story.append("True");
            }
            story.append(" ");
            switch (rng.draw(3)) {
              case 0:
                story.append("Talk");
              case 1:
                story.append("Chat");
              case 2:
                story.append("Discussion");
            }
            story.append("\".");
            story.append("&r");
            story.append("  ");
            story.append(dstr2.toString());
            story.append(
              "'s monologue for the evening began the way that fans ",
            );
            story.append(
              "had come to expect, with attacks on the \"liberal media establishment\" and ",
            );
            story.append(
              "the \"elite liberal agenda\".  But when the radio icon said, \"",
            );
            switch (rng.draw(4)) {
              case 0:
                story.append(
                  "and the Grays are going to take over the planet in the End Times",
                );
                moviegenre = GENRE_SCIFI;
                movieprotagonist = VIEW_AMRADIO;
                moviesetting = VIEW_INTELLIGENCE;
              case 1:
                story.append(
                  "a liberal chupacabra will suck the blood from us like a goat, a goat!, a goat!",
                );
                moviegenre = GENRE_HORROR;
                movieprotagonist = VIEW_AMRADIO;
                moviesetting = VIEW_LIBERALCRIMESQUADPOS;
              case 2:
                story.append(
                  "I feel translucent rods passing through my body...  it's like making love to the future",
                );
                moviegenre = GENRE_SCIFI;
                movieprotagonist = VIEW_AMRADIO;
                moviesetting = VIEW_TORTURE;
              case 3:
                story.append(
                  "and the greatest living example of a reverse racist is the ",
                );
                if (presParty != CONSERVATIVE_PARTY) {
                  story.append("current president!");
                } else {
                  story.append("liberal media establishment!");
                }
                moviegenre = GENRE_SPY;
                movieprotagonist = VIEW_AMRADIO;
                moviesetting = VIEW_CIVILRIGHTS;
            }
            story.append("\", a former fan of the show, ");
            final nstr = FixedText(200);
            final nstr2 = FixedText(200);
            generateNameParts(nstr, nstr2, GENDER_NEUTRAL);
            story.append(nstr.toString());
            story.append(" ");
            story.append(nstr2.toString());
            story.append(", knew that \"");
            switch (rng.draw(3)) {
              case 0:
                story.append("my old hero");
              case 1:
                story.append("my old idol");
              case 2:
                story.append("the legend");
            }
            story.append(" had ");
            switch (rng.draw(3)) {
              case 0:
                story.append("lost ");
                story.append("his");
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(" goddamn mind");
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(" [gosh darn] mind");
                } else {
                  story.append(" g*dd*mn mind");
                }
              case 1:
                story.append("maybe gone a little off the deep end");
              case 2:
                story.append(
                  "probably been listening to Art Bell in the next studio a little too long",
                );
            }
            story.append(".  After that, it just got worse and worse.\"");
            story.append("&r");
            story.append("  ");
            story.append(dstr2.toString());
            story.append(" issued an apology later in the program, but ");
            story.append("the damage might already be done.  ");
            story.append("According to a poll completed yesterday, ");
            story.append("fully half of the host's most loyal supporters ");
            story.append("have decided to leave the program for saner ");
            story.append(
              "pastures.  Of these, many said that they would be switching over ",
            );
            story.append("to the FM band.");
            story.append("&r");
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_AMRADIO;
            break;
          }
        case VIEW_GUNCONTROL:
          {
            final schtype = rng.draw(4);
            story.setText(cityName());
            story.append(" - ");
            story.append("A student has gone on a ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[hurting spree]");
            } else {
              story.append("shooting rampage");
            }
            story.append(" at a local ");
            switch (schtype) {
              case 0:
                story.append("elementary school");
              case 1:
                story.append("middle school");
              case 2:
                story.append("high school");
              case 3:
                story.append("university");
            }
            story.append(".  ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            int dg = 0;
            dg = (rng.draw(2) == 1 ? GENDER_MALE : GENDER_FEMALE).toSigned(8);
            generateNameParts(dstr, dstr2, dg);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(", ");
            // 6->11,10->15,14->19,18->23
            story.append(6 + schtype * 4 + rng.draw(6));
            story.append(", used a variety of guns to ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[scare]");
            } else {
              story.append("mow down");
            }
            story.append(" more than a dozen classmates and two teachers at ");
            final jstr = FixedText(200);
            lastName(jstr, true);
            story.append(jstr.toString());
            switch (schtype) {
              case 0:
                story.append(" Elementary School");
                movieprotagonist = VIEW_PRISONS;
              case 1:
                story.append(" Middle School");
                movieprotagonist = VIEW_FREESPEECH;
              case 2:
                story.append(" High School");
                movieprotagonist = VIEW_DRUGS;
              case 3:
                story.append(" University");
                movieprotagonist = VIEW_SEXUALFREEDOM;
            }
            story.append(".  ");
            story.append(dstr2.toString());
            story.append(" entered the ");
            if (schtype != 3) {
              story.append("school ");
            } else {
              story.append("university ");
            }
            story.append(
              " while classes were in session, then systematically started breaking into ",
            );
            story.append("classrooms, ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[scaring]");
            } else {
              story.append("spraying bullets at");
            }
            story.append(" students and teachers inside.  ");
            story.append(
              "When other students tried to wrestle the weapons away from ",
            );
            story.append(dg == GENDER_FEMALE ? "her" : "him");
            story.append(", they were ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[unfortunately harmed]");
            } else {
              story.append("shot");
            }
            story.append(" as well.&r");
            story.append("  When the police arrived, the student had already ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[hurt some people].  ");
            } else {
              story.append("killed ");
              story.append(2 + rng.draw(30));
              story.append(" and wounded dozens more.  ");
            }
            story.append(dstr.toString());
            if (laws[LAW_FREESPEECH] == -2) {
              story.append(" [feel deeply asleep]");
            } else {
              story.append(" committed suicide");
            }
            story.append(" shortly afterwards.&r");
            story.append(
              "  Investigators are currently searching the student's belongings, and initial ",
            );
            story.append(
              "reports indicate that the student kept a journal that showed ",
            );
            story.append(dg == GENDER_FEMALE ? "she" : "he");
            story.append(" was disturbingly obsessed with guns and death.&r");
            moviegenre = GENRE_HORROR;
            moviesetting = VIEW_GUNCONTROL;
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_GUNCONTROL;
            break;
          }
        case VIEW_PRISONS:
          {
            story.setText(cityName());
            story.append(
              " - A former prisoner has written a book describing in horrifying ",
            );
            story.append("detail what goes on behind bars.  ");
            story.append(
              "Although popular culture has used, or perhaps overused, the ",
            );
            story.append(
              "prison theme lately in its offerings for mass consumption, rarely ",
            );
            story.append("have these works been as poignant as ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            generateNameParts(dstr, dstr2, GENDER_NEUTRAL);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append("'s new tour-de-force, _");
            switch (rng.draw(6)) {
              case 0:
                story.append("Nightmare");
              case 1:
                story.append("Primal");
              case 2:
                story.append("Animal");
              case 3:
                story.append("American");
              case 4:
                story.append("Solitary");
              case 5:
                story.append("Painful");
            }
            story.append("_");
            switch (rng.draw(8)) {
              case 0:
                story.append("Packer");
              case 1:
                story.append("Soap");
              case 2:
                story.append("Punk");
              case 3:
                story.append("Kid");
              case 4:
                story.append("Cell");
              case 5:
                story.append("Shank");
              case 6:
                story.append("Lockdown");
              case 7:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[Bum]lord");
                } else {
                  story.append("Buttlord");
                }
              case 8:
                story.append("Shower");
            }
            story.append("_.&r");
            story.append("   Take this excerpt, \"");
            story.append("The steel bars grated forward in their rails, ");
            story.append(
              "coming to a halt with a deafening clang that said it all \u00c4\u00c4 ",
            );
            story.append(
              "I was trapped with them now.  There were three, looking me over ",
            );
            story.append(
              "with dark glares of bare lust, as football players might stare at a stupefied, drunken, helpless teenager.  ",
            );
            story.append(
              "My shank's under the mattress.  Better to be brave and fight or chicken out and let them take it?  ",
            );
            story.append("Maybe lose an eye the one way, maybe catch ");
            if (laws[LAW_GAY] == -2) {
              story.append("GRIDS");
            } else {
              story.append("AIDS");
            }
            story.append(" the other.  A ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[difficult]");
            } else {
              story.append("helluva");
            }
            story.append(
              " choice, and I would only have a few seconds before they made it for me",
            );
            story.append(".\"");
            story.append("&r");
            moviegenre = GENRE_DRAMA;
            movieprotagonist = VIEW_PRISONS;
            if (laws[LAW_GAY] == -2) {
              moviesetting = VIEW_GAY;
            } else {
              moviesetting = VIEW_SEXUALFREEDOM;
            }
            moviealign = ALIGN_LIBERAL;
            movieinspiration = VIEW_PRISONS;
            break;
          }
      }
    } else {
      switch (view) {
        case VIEW_DEATHPENALTY:
          {
            story.setText(cityName());
            story.append(" - Perhaps parents can rest easier tonight.  ");
            story.append(
              "The authorities have apprehended their primary suspect in the ",
            );
            story.append(
              "string of brutal child killings that has kept everyone in the area on edge, ",
            );
            story.append(
              "according to a spokesperson for the police department here.  ",
            );
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            final dstr3 = FixedText(200);
            generateLongName(dstr, dstr2, dstr3, GENDER_NEUTRAL);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(" ");
            story.append(dstr3.toString());
            story.append(
              " was detained yesterday afternoon, reportedly in possession of ",
            );
            switch (rng.draw(5)) {
              case 0:
                story.append("pieces of another victim");
              case 1:
                story.append("bloody toys");
              case 2:
                story.append("a child's clothing stained with DNA evidence");
              case 3:
                story.append("seven junior high school yearbooks");
              case 4:
                story.append("two small backpacks");
            }
            story.append(
              ".  Over twenty children in the past two years have gone missing, ",
            );
            story.append("only to turn up later");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append(" [in a better place]");
              movieprotagonist = VIEW_RELIGION;
            } else {
              story.append(" dead and ");
              switch (rng.draw(5)) {
                case 0:
                  story.append("carved with satanic symbols");
                  movieprotagonist = VIEW_RELIGION;
                case 1:
                  story.append("sexually mutilated");
                  movieprotagonist = VIEW_SEXUALFREEDOM;
                case 2:
                  story.append("missing all of their teeth");
                  movieprotagonist = VIEW_TORTURE;
                case 3:
                  story.append("missing all of their fingers");
                  movieprotagonist = VIEW_TORTURE;
                case 4:
                  story.append("without eyes");
                  movieprotagonist = VIEW_TORTURE;
              }
            }
            story.append(
              ".  Sources say that the police got a break in the case when ",
            );
            switch (rng.draw(5)) {
              case 0:
                story.append(
                  "a victim called 911 just prior to being slain while still on the phone",
                );
              case 1:
                story.append(
                  "the suspect allegedly carved an address into one of the bodies",
                );
              case 2:
                story.append(
                  "an eye witness allegedly spotted the suspect luring a victim into a car",
                );
              case 3:
                story.append(
                  "a blood trail was found on a road that led them to the suspect's car trunk",
                );
              case 4:
                story.append(
                  "they found a victim in a ditch, still clinging to life",
                );
            }
            story.append(".");
            story.append("&r");
            story.append(
              "   The district attorney's office has already repeatedly said it will be ",
            );
            story.append("seeking ");
            if (laws[LAW_DEATHPENALTY] == 2) {
              story.append("life imprisonment in this case.");
            } else {
              story.append("the death penalty in this case.");
            }
            story.append("&r");
            moviegenre = GENRE_HORROR;
            moviesetting = VIEW_DEATHPENALTY;
            moviealign = ALIGN_STALINIST;
            movieinspiration = VIEW_DEATHPENALTY;
            break;
          }
        case VIEW_ANIMALRESEARCH:
          {
            story.setText(cityName());
            story.append(" - Researchers ");
            if (laws[LAW_ANIMALRESEARCH] == 2) {
              story.append("from ");
              switch (rng.draw(5)) {
                case 0:
                  story.append("Russia");
                case 1:
                  story.append("North Korea");
                case 2:
                  story.append("Cuba");
                case 3:
                  story.append("Iran");
                case 4:
                  story.append("China");
              }
              story.append(
                " report that they have discovered an amazing new wonder drug. ",
              );
            } else {
              story.append(
                "here report that they have discovered an amazing new wonder drug.  ",
              );
            }
            story.append("Called ");
            switch (rng.draw(5)) {
              case 0:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("Bum-Bum");
                } else {
                  story.append("Anal");
                }
              case 1:
                story.append("Colo");
              case 2:
                story.append("Lacta");
              case 3:
                story.append("Pur");
              case 4:
                story.append("Loba");
            }
            switch (rng.draw(5)) {
              case 0:
                story.append("nephrin");
              case 1:
                story.append("tax");
              case 2:
                story.append("zac");
              case 3:
                story.append("thium");
              case 4:
                story.append("drene");
            }
            story.append(", the drug apparently ");
            switch (rng.draw(5)) {
              case 0:
                story.append("boosts intelligence in chimpanzees");
                moviegenre = GENRE_SCIFI;
              case 1:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[helps chimpanzees reproduce]");
                } else {
                  story.append("corrects erectile dysfunction in chimpanzees");
                }
                moviegenre = GENRE_PORNOGRAPHY;
              case 2:
                story.append(
                  "allows chimpanzees to move blocks with their minds",
                );
                moviegenre = GENRE_SUPERHERO;
              case 3:
                story.append("allows chimpanzees to fly short distances");
                moviegenre = GENRE_SUPERHERO;
              case 4:
                story.append(
                  "increases the attention span of young chimpanzees",
                );
                moviegenre = GENRE_SCIFI;
            }
            story.append(".  ");
            story.append("&r");
            story.append(
              "   Along with bonobos, chimpanzees are our closest cousins",
            );
            story.append(".  ");
            story.append(
              "Fielding questions about the ethics of their experiments from reporters during a press conference yesterday, ",
            );
            story.append(
              "a spokesperson for the research team stated that, \"It really isn't so bad as all that.  Chimpanzees are very resilient creatures.  ",
            );
            switch (rng.draw(3)) {
              case 0:
                story.append("The ones that survived are all doing very well");
              case 1:
                story.append(
                  "They hardly notice when you drill their brains out, if you're fast",
                );
              case 2:
                story.append(
                  "When we started muffling the screams of our subjects, the other chimps all calmed down quite a bit",
                );
            }
            story.append(".  We have a very experienced research team.  ");
            story.append(
              "While we understand your concerns, any worries are entirely unfounded.  ",
            );
            story.append(
              "I think the media should be focusing on the enormous benefits of this drug.",
            );
            story.append("\"");
            story.append("&r");
            story.append(
              "   The first phase of human trials is slated to begin in a few months.",
            );
            story.append("&r");
            movieprotagonist = VIEW_ANIMALRESEARCH;
            moviesetting = VIEW_GENETICS;
            moviealign = ALIGN_STALINIST;
            movieinspiration = VIEW_ANIMALRESEARCH;
            break;
          }
        case VIEW_INTELLIGENCE:
          {
            moviegenre = GENRE_SPY;
            movieprotagonist = VIEW_INTELLIGENCE;
            moviesetting = VIEW_ELECTIONS;
            moviealign = ALIGN_STALINIST;
            movieinspiration = VIEW_INTELLIGENCE;
            story.append(
              "Washington, DC - The CIA announced yesterday that it has averted a terror attack that ",
            );
            story.append("would have occurred on American soil.");
            story.append("&r");
            story.append("   According to a spokesperson for the agency, ");
            switch (rng.draw(3)) {
              case 0:
                story.append("white supremacists");
              case 1:
                story.append("Islamic fundamentalists");
              case 2:
                story.append("outcast goths from a suburban high school");
            }
            story.append(" planned to ");
            switch (rng.draw(9)) {
              case 0:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[land] planes [on apartment buildings]");
                } else {
                  story.append("fly planes into skyscrapers");
                }
              case 1:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "[put] fertilizer [on plants] at a federal building",
                  );
                } else {
                  story.append(
                    "detonate a fertilizer bomb at a federal building",
                  );
                }
                moviesetting = VIEW_GUNCONTROL;
              case 2:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[show up uninvited on] a warship");
                } else {
                  story.append(
                    "ram a motorboat loaded with explosives into a warship",
                  );
                }
                moviegenre = GENRE_WAR;
              case 3:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[give children owies and boo-boos]");
                } else {
                  story.append("detonate explosives on a school bus");
                }
              case 4:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[cause a traffic jam on] a major bridge");
                } else {
                  story.append("blow out a section of a major bridge");
                }
              case 5:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[take] the president [on vacation]");
                } else {
                  story.append("kidnap the president");
                }
              case 6:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[hurt] the president");
                } else {
                  story.append("assassinate the president");
                }
              case 7:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[vandalize] the Capitol Building");
                } else {
                  story.append("destroy the Capitol Building");
                }
              case 8:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("detonate [fireworks] in New York");
                } else {
                  story.append("detonate a nuclear bomb in New York");
                }
            }
            story.append(
              ".  However, intelligence garnered from deep within the mysterious ",
            );
            story.append(
              "terrorist organization allowed the plot to be foiled just days before it ",
            );
            story.append("was to occur.");
            story.append("&r");
            story.append("   The spokesperson further stated, \"");
            story.append(
              "I won't compromise our sources and methods, but let me just say ",
            );
            story.append(
              "that we are grateful to the Congress and this Administration for ",
            );
            story.append(
              "providing us with the tools we need to neutralize these enemies of ",
            );
            story.append(
              "civilization before they can destroy American families.  ",
            );
            story.append(
              "However, let me also say that there's more that needs to be done.  ",
            );
            story.append(
              "The Head of the Agency will be sending a request to Congress ",
            );
            story.append(
              "for what we feel are the essential tools for combating terrorism in ",
            );
            story.append("this new age.");
            story.append("\"");
            story.append("&r");
            break;
          }
        case VIEW_GENETICS:
          {
            moviegenre = GENRE_SCIFI;
            movieprotagonist = VIEW_GENETICS;
            moviesetting = VIEW_CORPORATECULTURE;
            moviealign = ALIGN_ARCHCONSERVATIVE;
            movieinspiration = VIEW_GENETICS;
            story.setText(cityName());
            story.append(
              " - The genetic foods industry staged a major event here yesterday ",
            );
            story.append(
              "to showcase its upcoming products.  Over thirty companies set up ",
            );
            story.append("booths and gave talks to wide-eyed onlookers.");
            story.append("&r");
            story.append("   One such corporation, ");
            switch (rng.draw(5)) {
              case 0:
                story.append("Altered");
              case 1:
                story.append("Gene-tech");
              case 2:
                story.append("DNA");
              case 3:
                story.append("Proteomic");
              case 4:
                story.append("Genomic");
            }
            story.append(" ");
            switch (rng.draw(5)) {
              case 0:
                story.append("Foods");
              case 1:
                story.append("Agriculture");
              case 2:
                story.append("Meals");
              case 3:
                story.append("Farming");
              case 4:
                story.append("Living");
            }
            story.append(", presented their product, \"");
            switch (rng.draw(5)) {
              case 0:
                story.append("Mega");
              case 1:
                story.append("Epic");
              case 2:
                story.append("Overlord");
              case 3:
                story.append("Franken");
              case 4:
                story.append("Transcendent");
            }
            story.append(" ");
            switch (rng.draw(5)) {
              case 0:
                story.append("Rice");
              case 1:
                story.append("Beans");
              case 2:
                story.append("Corn");
              case 3:
                story.append("Wheat");
              case 4:
                story.append("Potatoes");
            }
            story.append("\", during an afternoon PowerPoint presentation.  ");
            story.append(
              "According to the public relations representative speaking, ",
            );
            story.append("this amazing new product actually ");
            switch (rng.draw(5)) {
              case 0:
                story.append("extends human life by a few minutes every bite");
              case 1:
                story.append(
                  "mends split-ends upon digestion.  Hair is also made glossier and thicker",
                );
                moviegenre = GENRE_ROMANCE;
              case 2:
                story.append("allows people to see in complete darkness");
                moviegenre = GENRE_SUPERHERO;
              case 3:
                story.append(
                  "causes a person to slowly attain their optimum weight with repeated use",
                );
              case 4:
                story.append("cures the common cold");
            }
            story.append(".");
            story.append("&r");
            story.append(
              "   Spokespeople for the GM corporations were universal ",
            );
            story.append(
              "in their dismissal of the criticism which often follows the industry.  ",
            );
            story.append("One in particular said, \"");
            story.append(
              "Look, these products are safe.  That thing about the ",
            );
            switch (rng.draw(4)) {
              case 0:
                story.append("guy going on a killing spree");
                moviegenre = GENRE_HORROR;
              case 1:
                story.append("gal turning blue and exploding");
                moviegenre = GENRE_HORROR;
              case 2:
                story.append("guy speaking in tongues and worshiping Satan");
                moviesetting = VIEW_RELIGION;
              case 3:
                story.append("gal having a ruptured intestine");
            }
            story.append(" is just a load of ");
            if (laws[LAW_FREESPEECH] == -2) {
              switch (rng.draw(5)) {
                case 0:
                  story.append("hooey");
                case 1:
                  story.append("poppycock");
                case 2:
                  story.append("horse radish");
                case 3:
                  story.append("skunk weed");
                case 4:
                  story.append("garbage");
              }
            } else {
              switch (rng.draw(3)) {
                case 0:
                  story.append("horseshit");
                case 1:
                  story.append("bullshit");
                case 2:
                  story.append("shit");
              }
            }
            story.append(
              ".  Would we stake the reputation of our company on unsafe products?  ",
            );
            story.append(
              "No.  That's just ridiculous.  I mean, sure companies have put unsafe products out, ",
            );
            story.append(
              "but the GM industry operates at a higher ethical standard.  That goes without saying.",
            );
            story.append("\"");
            story.append("&r");
            break;
          }
        case VIEW_JUSTICES:
          {
            moviegenre = GENRE_HORROR;
            movieprotagonist = VIEW_DEATHPENALTY;
            moviesetting = VIEW_JUSTICES;
            moviealign = ALIGN_ARCHCONSERVATIVE;
            movieinspiration = VIEW_JUSTICES;
            story.setText(cityName());
            story.append(" - The conviction of confessed serial killer ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            final dstr3 = FixedText(200);
            generateLongName(dstr, dstr2, dstr3, GENDER_NEUTRAL);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(" ");
            story.append(dstr3.toString());
            story.append(" was overturned by a federal judge yesterday.  ");
            story.append("Justice ");
            final jstr = FixedText(200);
            final jstr2 = FixedText(200);
            final gn = (rng.draw(2) == 1 ? GENDER_MALE : GENDER_FEMALE)
                .toSigned(8);
            generateNameParts(jstr, jstr2, gn);
            story.append(jstr.toString());
            story.append(" ");
            story.append(jstr2.toString());
            story.append(
              " of the notoriously liberal circuit of appeals here ",
            );
            story.append("made the decision based on ");
            final gen = FixedText(20);
            gen.setText(gn == GENDER_FEMALE ? "her" : "his");
            switch (rng.draw(7)) {
              case 0:
                story.append("ten-year-old eyewitness testimony");
              case 1:
                story.append(gen.toString());
                story.append(" general feeling about police corruption");
                movieprotagonist = VIEW_POLICEBEHAVIOR;
              case 2:
                story.append(gen.toString());
                story.append(
                  " belief that the crimes were a vast right-wing conspiracy",
                );
                moviegenre = GENRE_SPY;
                movieprotagonist = VIEW_ELECTIONS;
              case 3:
                story.append(gen.toString());
                story.append(" belief that ");
                story.append(dstr3.toString());
                story.append(" deserved another chance");
              case 4:
                story.append(gen.toString());
                story.append(" personal philosophy of liberty");
              case 5:
                story.append(gen.toString());
                story.append(" close personal friendship with the ");
                story.append(dstr3.toString());
                story.append(" family");
              case 6:
                story.append(gen.toString());
                story.append(" consultations with a Magic 8-Ball");
                moviegenre = GENRE_FANTASY;
                movieprotagonist = VIEW_RELIGION;
            }
            story.append(", despite the confession of ");
            story.append(dstr3.toString());
            story.append(", which even Justice ");
            story.append(jstr2.toString());
            story.append(" grants was not coerced in any way.&r");
            story.append("   Ten years ago, ");
            story.append(dstr3.toString());
            story.append(" was convicted of the now-infamous ");
            final sstr = FixedText(200);
            lastName(sstr, false);
            story.append(sstr.toString());
            story.append(" slayings.  ");
            story.append("After an intensive manhunt, ");
            story.append(dstr3.toString());
            story.append(" was found with the murder weapon, ");
            story.append("covered in the victims' blood.  ");
            story.append(dstr3.toString());
            story.append(" confessed and was sentenced to life, saying \"");
            story.append("Thank you for saving me from myself.  ");
            story.append(
              "If I were to be released, I would surely kill again.\"&r",
            );
            story.append("   A spokesperson for the district attorney ");
            story.append("has stated that the case will not be retried, due ");
            story.append(
              "to the current economic doldrums that have left the state ",
            );
            story.append("completely strapped for cash.&r");
            break;
          }
        case VIEW_POLLUTION:
          moviegenre = GENRE_SCIFI;
          movieprotagonist = VIEW_POLLUTION;
          moviesetting = VIEW_CORPORATECULTURE;
          moviealign = ALIGN_ARCHCONSERVATIVE;
          movieinspiration = VIEW_POLLUTION;
          story.setText(cityName());
          story.append(" - Pollution might not be so bad after all.  The ");
          switch (rng.draw(6)) {
            case 0:
              story.append("American");
            case 1:
              story.append("United");
            case 2:
              story.append("Patriot");
            case 3:
              story.append("Family");
            case 4:
              story.append("Children's");
            case 5:
              story.append("National");
          }
          story.append(" ");
          switch (rng.draw(6)) {
            case 0:
              story.append("Heritage");
            case 1:
              story.append("Enterprise");
            case 2:
              story.append("Freedom");
            case 3:
              story.append("Liberty");
            case 4:
              story.append("Charity");
            case 5:
              story.append("Equality");
          }
          story.append(" ");
          switch (rng.draw(6)) {
            case 0:
              story.append("Partnership");
            case 1:
              story.append("Institute");
            case 2:
              story.append("Consortium");
            case 3:
              story.append("Forum");
            case 4:
              story.append("Center");
            case 5:
              story.append("Association");
          }
          story.append(
            " recently released a wide-ranging report detailing recent trends ",
          );
          story.append("and the latest science on the issue.  ");
          story.append(
            "Among the most startling of the think tank's findings is that ",
          );
          switch (rng.draw(6)) {
            case 0:
              story.append("a modest intake of radioactive waste");
              moviesetting = VIEW_NUCLEARPOWER;
            case 1:
              story.append("a healthy dose of radiation");
              moviesetting = VIEW_NUCLEARPOWER;
            case 2:
              story.append("a bath in raw sewage");
            case 3:
              story.append("watching animals die in oil slicks");
              moviesetting = VIEW_ANIMALRESEARCH;
            case 4:
              story.append("inhaling carbon monoxide");
            case 5:
              story.append("drinking a cup of fracking fluid a day");
          }
          story.append(" might actually ");
          switch (rng.draw(6)) {
            case 0:
              story.append("purify the soul");
              movieprotagonist = VIEW_RELIGION;
            case 1:
              story.append("increase test scores");
            case 2:
              story.append("increase a child's attention span");
            case 3:
              story.append("make children behave better");
            case 4:
              story.append("make shy children fit in");
            case 5:
              story.append(
                "cure everything from abdominal ailments to zygomycosis",
              );
          }
          story.append(".");
          story.append("&r");
          story.append(
            "   When questioned about the science behind these results, ",
          );
          story.append("a spokesperson stated that, \"");
          switch (rng.draw(4)) {
            case 0:
              story.append(
                "Research is complicated, and there are always two ways to think about things",
              );
            case 1:
              story.append(
                "The jury is still out on pollution.  You really have to keep an open mind",
              );
            case 2:
              story.append(
                "They've got their scientists, and we have ours.  The issue of pollution is wide open as it stands today",
              );
            case 3:
              story.append(
                "I just tried it myself and I feel like a million bucks!  *Coughs up blood*  I'm OK, that's just ketchup",
              );
          }
          story.append(".  You have to realize that ");
          switch (rng.draw(4)) {
            case 0:
              story.append("the elitist liberal media often distorts");
            case 1:
              story.append(
                "the vast left-wing education machine often distorts",
              );
            case 2:
              story.append(
                "the fruits, nuts, and flakes of the environmentalist left often distort",
              );
            case 3:
              story.append(
                "leftists suffering from the mental disorder chemophobia often distort",
              );
          }
          story.append(" these issues to their own advantage.  ");
          story.append(
            "All we've done is introduced a little clarity into the ongoing debate.  ",
          );
          story.append(
            "Why is there contention on the pollution question?  It's because ",
          );
          story.append(
            "there's work left to be done.  We should study much more ",
          );
          story.append("before we urge any action.  Society really just ");
          story.append(
            "needs to take a breather on this one.  We don't see why there's such a rush to judgment here.  ",
          );
          story.append("&r");
        case VIEW_CORPORATECULTURE:
          story.setText(cityName());
          story.append(" - Several major companies have announced ");
          story.append("at a joint news conference here that they ");
          story.append("will be expanding their work forces considerably ");
          story.append("during the next quarter.  Over thirty thousand jobs ");
          story.append("are expected in the first month, with ");
          story.append("tech giant ");
          switch (rng.draw(10)) {
            case 0:
              story.append("Ameri");
            case 1:
              story.append("Gen");
            case 2:
              story.append("Oro");
            case 3:
              story.append("Amelia");
            case 4:
              story.append("Vivo");
            case 5:
              story.append("Benji");
            case 6:
              story.append("Amal");
            case 7:
              story.append("Ply");
            case 8:
              story.append("Seli");
            case 9:
              story.append("Rio");
          }
          switch (rng.draw(10)) {
            case 0:
              story.append("tech");
            case 1:
              story.append("com");
            case 2:
              story.append("zap");
            case 3:
              story.append("cor");
            case 4:
              story.append("dyne");
            case 5:
              story.append("bless");
            case 6:
              story.append("chip");
            case 7:
              story.append("co");
            case 8:
              story.append("wire");
            case 9:
              story.append("rex");
          }
          story.append(
            " increasing its payrolls by over ten thousand workers alone.  ",
          );
          story.append("Given the state of the economy recently and in ");
          story.append("light of the tendency ");
          story.append(
            "of large corporations to export jobs overseas these days, ",
          );
          story.append(
            "this welcome news is bound to be a pleasant surprise to those in the unemployment lines.  ",
          );
          story.append(
            "The markets reportedly responded to the announcement with mild interest, ",
          );
          story.append(
            "although the dampened movement might be expected due to the uncertain ",
          );
          story.append(
            "futures of some of the companies in the tech sector.  On the whole, however, ",
          );
          story.append(
            "analysts suggest that not only does the expansion speak to the health ",
          );
          story.append(
            "of the tech industry but is also indicative of a full economic recover.&r",
          );
        case VIEW_AMRADIO:
          {
            moviegenre = GENRE_COMEDY;
            movieprotagonist = VIEW_AMRADIO;
            moviesetting = -1;
            moviealign = ALIGN_ARCHCONSERVATIVE;
            movieinspiration = VIEW_AMRADIO;
            story.setText(cityName());
            story.append(" - Infamous FM radio shock jock ");
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            generateNameParts(dstr, dstr2, GENDER_WHITEMALEPATRIARCH);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(
              " has brought radio entertainment to a new low.  During yesterday's ",
            );
            story.append("broadcast of the program \"");
            story.append(dstr.toString());
            story.append("'s ");
            switch (rng.draw(5)) {
              case 0:
                story.append("Morning");
              case 1:
                story.append("Commuter");
              case 2:
                story.append("Jam");
              case 3:
                story.append("Talk");
              case 4:
                story.append("Radio");
            }
            story.append(" ");
            switch (rng.draw(5)) {
              case 0:
                story.append("Swamp");
              case 1:
                story.append("Jolt");
              case 2:
                story.append("Club");
              case 3:
                story.append("Show");
              case 4:
                story.append("Fandango");
            }
            story.append("\", ");
            story.append(dstr2.toString());
            story.append(" reportedly ");
            switch (rng.draw(5)) {
              case 0:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "[had consensual intercourse in the missionary position]",
                  );
                } else if (laws[LAW_FREESPEECH] == 2) {
                  story.append("fucked");
                } else {
                  story.append("had intercourse");
                }
                moviegenre = GENRE_PORNOGRAPHY;
                moviesetting = VIEW_SEXUALFREEDOM;
              case 1:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("encouraged listeners to call in and [urinate]");
                } else if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "encouraged listeners to call in and take a piss",
                  );
                } else {
                  story.append(
                    "encouraged listeners to call in and relieve themselves",
                  );
                }
                moviegenre = GENRE_PORNOGRAPHY;
              case 2:
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "screamed \"fuck the police those goddamn motherfuckers.  I got a fucking ticket this morning and I'm fucking pissed as shit.\"",
                  );
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "screamed \"[darn] the police those [big dumb jerks]. I got a [stupid] ticket this morning and I'm [so angry].\"",
                  );
                } else {
                  story.append(
                    "screamed \"f*ck the police those g*dd*mn m*th*f*ck*rs.  I got a f*cking ticket this morning and I'm f*cking p*ss*d as sh*t.\"",
                  );
                }
                moviesetting = VIEW_POLICEBEHAVIOR;
              case 3:
                if (laws[LAW_FREESPEECH] == -2 && laws[LAW_WOMEN] == -2) {
                  story.append("[fed] from [an indecent] woman");
                } else if (laws[LAW_FREESPEECH] != -2 &&
                    laws[LAW_WOMEN] == -2) {
                  story.append("breastfed from an exposed woman");
                } else if (laws[LAW_FREESPEECH] == -2 &&
                    laws[LAW_WOMEN] != -2) {
                  story.append("[fed] from a [woman]");
                } else {
                  story.append("breastfed from a lactating woman");
                }
                moviesetting = VIEW_SEXUALFREEDOM;
                moviegenre = GENRE_PORNOGRAPHY;
              case 4:
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[had fun]");
                } else {
                  story.append("masturbated");
                }
                moviesetting = VIEW_SEXUALFREEDOM;
                moviegenre = GENRE_PORNOGRAPHY;
            }
            story.append(" on the air.  Although ");
            story.append(dstr2.toString());
            story.append(" later apologized, ");
            story.append("the FCC received ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("thousands of");
            } else if (laws[LAW_FREESPEECH] == -1) {
              story.append("several hundred");
            } else if (laws[LAW_FREESPEECH] == 0) {
              story.append("hundreds of");
            } else if (laws[LAW_FREESPEECH] == 1) {
              story.append("dozens of");
            } else {
              story.append("some");
            }
            story.append(" complaints ");
            story.append("from irate listeners ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("across the nation. ");
            } else if (laws[LAW_FREESPEECH] == -1) {
              story.append("from all over the state. ");
            } else if (laws[LAW_FREESPEECH] == 0) {
              story.append("within the county. ");
            } else if (laws[LAW_FREESPEECH] == 1) {
              story.append("in neighboring towns. ");
            } else {
              story.append("within the town. ");
            }
            story.append(" A spokesperson for the FCC ");
            story.append("stated that the incident is under investigation.");
            story.append("&r");
            break;
          }
        case VIEW_GUNCONTROL:
          {
            moviegenre = GENRE_ACTION;
            movieprotagonist = VIEW_GUNCONTROL;
            moviesetting = -1;
            moviealign = ALIGN_ARCHCONSERVATIVE;
            movieinspiration = VIEW_GUNCONTROL;
            story.setText(cityName());
            final jstr = FixedText(200);
            final jstr2 = FixedText(200);
            final jstr3 = FixedText(200);
            final jstr4 = FixedText(200);
            final jstr5 = FixedText(200);
            int jg1 = 0;
            int jg2 = 0;
            final tg2 = FixedText(10);
            jg1 = (rng.draw(2) != 0 ? GENDER_MALE : GENDER_FEMALE).toSigned(8);
            jg2 = (rng.draw(2) != 0 ? GENDER_MALE : GENDER_FEMALE).toSigned(8);
            generateLongName(jstr, jstr2, jstr3, jg1);
            generateNameParts(jstr4, jstr5, jg2);
            story.append(" - In a surprising turn, a ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[hurting spree]");
            } else {
              story.append("mass shooting");
            }
            story.append(" was prevented by a bystander with a gun.");
            story.append(" After ");
            story.append(jstr.toString());
            story.append(" ");
            story.append(jstr2.toString());
            story.append(" opened fire at the ");
            story.append(jstr3.toString());
            switch (rng.draw(4)) {
              case 0:
                story.append(" Mall");
                moviesetting = VIEW_CORPORATECULTURE;
              case 1:
                story.append(" Theater");
                moviesetting = VIEW_FREESPEECH;
              case 2:
                story.append(" High School");
                moviesetting = VIEW_FREESPEECH;
              case 3:
                story.append(" University");
                moviesetting = VIEW_FREESPEECH;
            }
            story.append(", ");
            story.append(jstr4.toString());
            story.append(" ");
            story.append(jstr5.toString());
            story.append(" sprung into action. ");
            story.append(
              "The citizen pulled a concealed handgun and fired once at the shooter, ",
            );
            story.append("forcing ");
            story.append(jstr2.toString());
            story.append(" to take cover while others called the police.&r");
            story.append("  Initially, ");
            if (jg2 == GENDER_FEMALE) {
              if (rng.draw(4) < laws[LAW_WOMEN] + 2) {
                tg2.setText("Ms. ");
                moviesetting = VIEW_WOMEN;
              } else {
                tg2.setText(rng.draw(2) != 0 ? "Mrs. " : "Miss ");
              }
            } else {
              tg2.setText("Mr. ");
            }
            story.append(tg2.toString());
            story.append(jstr5.toString());
            story.append(" attempted to talk down the shooter, but as ");
            story.append(jstr2.toString());
            story.append(
              " became more agitated, the heroic citizen was forced to engage the shooter in a ",
            );
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("firefight, [putting the attacker to sleep] ");
            } else {
              story.append("firefight, killing the attacker ");
            }
            story.append("before ");
            story.append(jg1 == GENDER_FEMALE ? "she " : "he ");
            story.append("could hurt anyone else.&r");
            story.append(
              "  The spokesperson for the police department said, \"We'd have a yet another ",
            );
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[hurting spree]");
            } else {
              story.append("mass shooting");
            }
            story.append(" if not for ");
            story.append(tg2.toString());
            story.append(jstr5.toString());
            story.append("'s heroic actions.\"");
            break;
          }
        case VIEW_PRISONS:
          {
            moviegenre = GENRE_ACTION;
            movieprotagonist = VIEW_POLICEBEHAVIOR;
            moviesetting = VIEW_PRISONS;
            moviealign = ALIGN_ARCHCONSERVATIVE;
            movieinspiration = VIEW_PRISONS;
            story.setText(cityName());
            story.append(" - The hostage crisis at the ");
            final jstr = FixedText(200);
            lastName(jstr, true);
            story.append(jstr.toString());
            story.append(
              " Correctional Facility ended tragically yesterday with the ",
            );
            story.append(
              "death of both the prison guard being held hostage and ",
            );
            final ggn = (rng.draw(2) == 1 ? GENDER_MALE : GENDER_FEMALE)
                .toSigned(8);
            story.append(ggn == GENDER_FEMALE ? "her" : "his");
            story.append(" captor.");
            story.append("&r");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("   Two weeks ago, convicted [reproduction fiend] ");
            } else {
              story.append("   Two weeks ago, convicted rapist ");
            }
            final dstr = FixedText(200);
            final dstr2 = FixedText(200);
            final dgn = (rng.draw(2) == 1 ? GENDER_MALE : GENDER_FEMALE)
                .toSigned(8);
            generateNameParts(dstr, dstr2, dgn);
            story.append(dstr.toString());
            story.append(" ");
            story.append(dstr2.toString());
            story.append(", an inmate at ");
            story.append(jstr.toString());
            story.append(", overpowered ");
            final gstr = FixedText(200);
            final gstr2 = FixedText(200);
            generateNameParts(gstr, gstr2, ggn);
            story.append(gstr.toString());
            story.append(" ");
            story.append(gstr2.toString());
            story.append(" and barricaded ");
            story.append(dgn == GENDER_FEMALE ? "herself" : "himself");
            story.append(" with the guard in a prison tower.  ");
            story.append("Authorities locked down the prison and ");
            story.append("attempted to negotiate by phone for ");
            story.append(rng.draw(18) + 5);
            story.append(" days, but talks were cut short when ");
            story.append(dstr2.toString());
            story.append(" reportedly screamed into the receiver \"");
            switch (rng.draw(4)) {
              case 0:
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "Ah, fuck this shit.  This punk bitch is fuckin' dead!",
                  );
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "Ah, [no way.]  This [police officer will be harmed!]",
                  );
                } else {
                  story.append(
                    "Ah, f*ck this sh*t.  This punk b*tch is f*ckin' dead!",
                  );
                }
              case 1:
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "Fuck a muthafuckin' bull.  I'm killin' this pig shit.",
                  );
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "[Too late.]  [I am going to harm this police officer.]",
                  );
                } else {
                  story.append(
                    "F*ck a m*th*f*ck*n' bull.  I'm killin' this pig sh*t.",
                  );
                }
              case 2:
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "Why the fuck am I talkin' to you?  I'd rather kill this pig.",
                  );
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "Why [am I] talkin' to you?  I'd rather [harm this police officer.]",
                  );
                } else {
                  story.append(
                    "Why the f*ck am I talkin' to you?  I'd rather kill this pig.",
                  );
                }
              case 3:
                if (laws[LAW_FREESPEECH] == 2) {
                  story.append(
                    "Imma kill all you bitches, startin' with this mothafucker here.",
                  );
                } else if (laws[LAW_FREESPEECH] == -2) {
                  story.append(
                    "[I will harm all police officers], startin' with this [one] here.",
                  );
                } else {
                  story.append(
                    "Imma kill all you b*tches, startin' with this m*th*f*ck*r here.",
                  );
                }
            }
            story.append("\"");
            story.append("  The tower was breached in an attempt to reach ");
            story.append("the hostage, but ");
            story.append(dstr2.toString());
            story.append(" had already ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[harmed] the guard");
            } else if (laws[LAW_FREESPEECH] == -1) {
              story.append("killed the guard");
            } else {
              switch (rng.draw(15)) {
                case 0:
                  story.append("slit the guard's throat with a shank");
                case 1:
                  story.append(
                    "strangled the guard to death with a knotted bed sheet",
                  );
                case 2:
                  story.append("chewed out the guard's throat");
                case 3:
                  story.append(
                    "smashed the guard's skull with the toilet seat from ",
                  );
                  story.append(dgn == GENDER_FEMALE ? "her" : "his");
                  story.append(" cell");
                case 4:
                  story.append("shot the guard with ");
                  story.append(ggn == GENDER_FEMALE ? "her" : "his");
                  story.append(" own gun");
                case 5:
                  story.append(
                    "poisoned the guard with drugs smuggled into the prison by the ",
                  );
                  story.append(rng.draw(2) != 0 ? "Crips" : "Bloods");
                case 6:
                  story.append(
                    "hit all 36 pressure points of death on the guard",
                  );
                case 7:
                  story.append(
                    "electrocuted the guard with high-voltage wires",
                  );
                case 8:
                  story.append("thrown the guard out the top-storey window");
                case 9:
                  story.append(
                    "taken the guard to the execution chamber and finished ",
                  );
                  story.append(ggn == GENDER_FEMALE ? "her" : "him");
                  story.append(" off");
                case 10:
                  story.append(
                    "tricked another guard into shooting the guard dead",
                  );
                case 11:
                  story.append(
                    "burnt the guard to a crisp using a lighter and some gasoline",
                  );
                case 12:
                  story.append(
                    "eaten the guard's liver with some fava beans and a nice chianti",
                  );
                case 13:
                  story.append(
                    "performed deadly experiments on the guard unheard of since Dr. Mengele",
                  );
                case 14:
                  story.append("sacrificed the guard on a makeshift ");
                  story.append(rng.draw(2) != 0 ? "Satanic" : "neo-pagan");
                  story.append(" altar");
              }
            }
            story.append(".  The prisoner was ");
            if (laws[LAW_FREESPEECH] == -2) {
              story.append("[also harmed]");
            } else {
              story.append("beaten to death");
            }
            story.append(
              " while \"resisting capture\", according to a prison spokesperson.",
            );
            story.append("&r");
            break;
          }
      }
    }
    if (MonthWait.current == null) await readKey();
    // Check for movie
    await checkMovieInspiration(
      25,
      moviegenre,
      movieprotagonist,
      moviesetting,
      moviealign,
      INSPIRATION_MAJORNEWS,
      movieinspiration,
      1,
    );
  }

  Future<void> displayMajorEventStory(
    NewsStory ns,
    FixedText story,
    List<int> storyxS,
    List<int> storyxE,
  ) async {
    if (ns.positive != 0) {
      switch (ns.view) {
        case VIEW_SEXUALFREEDOM:
          displayCenteredNewsFont("CLINIC MURDER", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_GAY:
          displayCenteredNewsFont("CRIME OF HATE", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_DEATHPENALTY:
          displayCenteredNewsFont("JUSTICE DEAD", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_GUNCONTROL:
          displayCenteredNewsFont("MASS SHOOTING", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_TAXES:
          {
            displayCenteredNewsFont("REAGAN FLAWED", 5);
            final str = FixedText(80);
            str.setText("");
            switch (rng.draw(5)) {
              case 0:
                str.append("Shadow");
              case 1:
                str.append("Dark");
              case 2:
                str.append("Abyssal");
              case 3:
                str.append("Orwellian");
              case 4:
                str.append("Craggy");
            }
            str.append(" ");
            switch (rng.draw(5)) {
              case 0:
                str.append("Actor");
              case 1:
                str.append("Lord");
              case 2:
                str.append("Emperor");
              case 3:
                str.append("Puppet");
              case 4:
                str.append("Dementia");
            }
            str.append(
              ": A new book further documenting the other side of Reagan.",
            );
            displayCenteredSmallNews(str.toString(), 12);
            displayNewsPicture(PICTURE_BOOK, 13);
            await checkMovieInspiration(
              25,
              GENRE_SPY,
              VIEW_TAXES,
              VIEW_CORPORATECULTURE,
              ALIGN_LIBERAL,
              INSPIRATION_MAJORNEWS,
              VIEW_TAXES,
              1,
            );
            break;
          }
        case VIEW_NUCLEARPOWER:
          displayCenteredNewsFont("MELTDOWN", 5);
          displayCenteredSmallNews(
            "A nuclear power plant suffers a catastrophic meltdown.",
            12,
          );
          displayNewsPicture(PICTURE_MELTDOWN, 13);
          await checkMovieInspiration(
            25,
            GENRE_HORROR,
            VIEW_POLLUTION,
            VIEW_NUCLEARPOWER,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_NUCLEARPOWER,
            1,
          );
        case VIEW_ANIMALRESEARCH:
          displayCenteredNewsFont("HELL ON EARTH", 5);
          displayCenteredSmallNews(
            "A mutant animal has escaped from a lab and killed thirty people.",
            12,
          );
          displayNewsPicture(PICTURE_MUTANT_BEAST, 13);
          await checkMovieInspiration(
            25,
            GENRE_MONSTER,
            VIEW_GENETICS,
            VIEW_ANIMALRESEARCH,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_ANIMALRESEARCH,
            1,
          );
        case VIEW_PRISONS:
          displayCenteredNewsFont("ON THE INSIDE", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_INTELLIGENCE:
          displayCenteredNewsFont("THE FBI FILES", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_FREESPEECH:
          displayCenteredNewsFont("BOOK BANNED", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_GENETICS:
          displayCenteredNewsFont("KILLER FOOD", 5);
          displayCenteredSmallNews(
            "Over a hundred people become sick from genetically modified food.",
            12,
          );
          displayNewsPicture(PICTURE_GENETICS, 13);
          await checkMovieInspiration(
            25,
            GENRE_HORROR,
            VIEW_FOOD,
            VIEW_GENETICS,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_GENETICS,
            1,
          );
        case VIEW_JUSTICES:
          displayCenteredNewsFont("IN CONTEMPT", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_SWEATSHOPS:
          displayCenteredNewsFont("CHILD'S PLEA", 5);
          displayCenteredSmallNews(
            "A T-shirt in a store is found scrawled with a message from a sweatshop worker.",
            12,
          );
          displayNewsPicture(PICTURE_TSHIRT, 13);
          await checkMovieInspiration(
            25,
            GENRE_DRAMA,
            VIEW_SWEATSHOPS,
            VIEW_CORPORATECULTURE,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_SWEATSHOPS,
            1,
          );
        case VIEW_POLLUTION:
          displayCenteredNewsFont("RING OF FIRE", 5);
          displayCenteredSmallNews("The Ohio River caught on fire again.", 12);
          displayNewsPicture(PICTURE_RIVERFIRE, 13);
          await checkMovieInspiration(
            25,
            GENRE_HORROR,
            VIEW_CORPORATECULTURE,
            VIEW_POLLUTION,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_POLLUTION,
            1,
          );
        case VIEW_CORPORATECULTURE:
          displayCenteredNewsFont("BELLY UP", 5);
          displayCenteredSmallNews(
            "An enormous company files for bankruptcy, shattering the previous record.",
            12,
          );
          displayNewsPicture(PICTURE_DOLLARS, 13);
          await checkMovieInspiration(
            25,
            GENRE_COMEDY,
            VIEW_CEOSALARY,
            VIEW_CORPORATECULTURE,
            ALIGN_LIBERAL,
            INSPIRATION_MAJORNEWS,
            VIEW_CORPORATECULTURE,
            1,
          );
        case VIEW_CEOSALARY:
          {
            displayCenteredNewsFont("AMERICAN CEO", 5);
            final str = FixedText(80);
            str.setText("This major CEO ");
            switch (rng.draw(10)) {
              case 0:
                if (laws[LAW_FREESPEECH] == -2 && laws[LAW_WOMEN] != -2) {
                  str.append("regularly visits [working women].");
                } else if (laws[LAW_FREESPEECH] == -2 &&
                    laws[LAW_WOMEN] == -2) {
                  str.append("regularly [donates to sperm banks].");
                } else {
                  str.append("regularly visits prostitutes.");
                }
                await checkMovieInspiration(
                  25,
                  GENRE_PORNOGRAPHY,
                  VIEW_CEOSALARY,
                  VIEW_WOMEN,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 1:
                str.append("seeks the aid of psychics.");
                await checkMovieInspiration(
                  25,
                  GENRE_FANTASY,
                  VIEW_CEOSALARY,
                  VIEW_RELIGION,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 2:
                str.append("donated millions to the KKK.");
                await checkMovieInspiration(
                  25,
                  GENRE_NOIR,
                  VIEW_CEOSALARY,
                  VIEW_CIVILRIGHTS,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 3:
                str.append("hasn't paid taxes in over 20 years.");
                await checkMovieInspiration(
                  25,
                  GENRE_MYSTERY,
                  VIEW_CEOSALARY,
                  VIEW_TAXES,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 4:
                str.append("took out a contract on his wife.");
                await checkMovieInspiration(
                  25,
                  GENRE_MYSTERY,
                  VIEW_CEOSALARY,
                  VIEW_WOMEN,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 5:
                str.append("doesn't know what his company does.");
                await checkMovieInspiration(
                  25,
                  GENRE_COMEDY,
                  VIEW_CEOSALARY,
                  VIEW_CORPORATECULTURE,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 6:
                str.append("has a zoo of imported exotic worms.");
                await checkMovieInspiration(
                  25,
                  GENRE_ADVENTURE,
                  VIEW_CEOSALARY,
                  VIEW_BIODIVERSITY,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 7:
                str.append("paid millions for high-tech bondage gear.");
                await checkMovieInspiration(
                  25,
                  GENRE_PORNOGRAPHY,
                  VIEW_CEOSALARY,
                  VIEW_CORPORATECULTURE,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 8:
                str.append("installed a camera in an office bathroom.");
                await checkMovieInspiration(
                  25,
                  GENRE_PORNOGRAPHY,
                  VIEW_CEOSALARY,
                  VIEW_WOMEN,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
              case 9:
                str.append("owns slaves in another country.");
                await checkMovieInspiration(
                  25,
                  GENRE_SPY,
                  VIEW_CEOSALARY,
                  VIEW_SWEATSHOPS,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CEOSALARY,
                  1,
                );
            }
            displayCenteredSmallNews(str.toString(), 12);
            displayNewsPicture(PICTURE_CEO, 13);
            break;
          }
        case VIEW_AMRADIO:
          displayCenteredNewsFont("AM IMPLOSION", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
      }
    } else {
      switch (ns.view) {
        case VIEW_GAY:
          displayCenteredNewsFont("KINKY WINKY", 5);
          displayCenteredSmallNews(
            "Jerry Falwell explains the truth about Tinky Winky.  Again.",
            12,
          );
          displayNewsPicture(PICTURE_TINKYWINKY, 13);
          await checkMovieInspiration(
            25,
            GENRE_PORNOGRAPHY,
            VIEW_RELIGION,
            VIEW_GAY,
            ALIGN_ARCHCONSERVATIVE,
            INSPIRATION_MAJORNEWS,
            VIEW_GAY,
            1,
          );
        case VIEW_DEATHPENALTY:
          displayCenteredNewsFont("LET'S FRY 'EM", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_GUNCONTROL:
          displayCenteredNewsFont("ARMED CITIZEN", 5);
          displayCenteredNewsFont("SAVES LIVES", 13);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 21);
        case VIEW_TAXES:
          {
            displayCenteredNewsFont("REAGAN THE MAN", 5);
            final str = FixedText(80);
            str.setText("");
            switch (rng.draw(5)) {
              case 0:
                str.append("Great");
              case 1:
                str.append("Noble");
              case 2:
                str.append("True");
              case 3:
                str.append("Pure");
              case 4:
                str.append("Golden");
            }
            str.append(" ");
            switch (rng.draw(5)) {
              case 0:
                str.append("Leadership");
              case 1:
                str.append("Courage");
              case 2:
                str.append("Pioneer");
              case 3:
                str.append("Communicator");
              case 4:
                str.append("Faith");
            }
            str.append(
              ": A new book lauding Reagan and the greatest generation.",
            );
            displayCenteredSmallNews(str.toString(), 12);
            displayNewsPicture(PICTURE_BOOK, 13);
            await checkMovieInspiration(
              25,
              GENRE_SPY,
              VIEW_MILITARY,
              VIEW_TAXES,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_MAJORNEWS,
              VIEW_TAXES,
              1,
            );
            break;
          }
        case VIEW_NUCLEARPOWER:
          displayCenteredNewsFont("OIL CRUNCH", 5);
          displayCenteredSmallNews(
            "OPEC cuts oil production sharply in response to a US foreign policy decision.",
            12,
          );
          displayNewsPicture(PICTURE_OIL, 13);
          await checkMovieInspiration(
            25,
            GENRE_WAR,
            VIEW_NUCLEARPOWER,
            VIEW_MILITARY,
            ALIGN_ARCHCONSERVATIVE,
            INSPIRATION_MAJORNEWS,
            VIEW_NUCLEARPOWER,
            1,
          );
        case VIEW_ANIMALRESEARCH:
          displayCenteredNewsFont("APE EXPLORERS", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_POLICEBEHAVIOR:
          if (laws[LAW_FREESPEECH] == -2) {
            displayCenteredNewsFont("[JERKS]", 5);
          } else {
            displayCenteredNewsFont("BASTARDS", 5);
          }
          displayNewsPicture(PICTURE_TERRORISTS, 13);
          await checkMovieInspiration(
            25,
            GENRE_SPY,
            VIEW_INTELLIGENCE,
            VIEW_MILITARY,
            ALIGN_ARCHCONSERVATIVE,
            INSPIRATION_MAJORNEWS,
            VIEW_POLICEBEHAVIOR,
            1,
          );
        case VIEW_PRISONS:
          displayCenteredNewsFont("HOSTAGE SLAIN", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_INTELLIGENCE:
          displayCenteredNewsFont("DODGED BULLET", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_FREESPEECH:
          displayCenteredNewsFont("HATE RALLY", 5);
          displayCenteredSmallNews(
            "Free speech advocates fight hard to let a white supremacist rally take place.",
            12,
          );
          displayNewsPicture(PICTURE_KKK, 13);
          await checkMovieInspiration(
            25,
            GENRE_NOIR,
            VIEW_CIVILRIGHTS,
            VIEW_FREESPEECH,
            ALIGN_STALINIST,
            INSPIRATION_MAJORNEWS,
            VIEW_FREESPEECH,
            1,
          );
        case VIEW_GENETICS:
          displayCenteredNewsFont("GM FOOD FAIRE", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_JUSTICES:
          displayCenteredNewsFont("JUSTICE AMOK", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_SWEATSHOPS:
          displayCenteredNewsFont("THEY ARE HERE", 5);
          if (month >= 8 && month <= 11) {
            displayCenteredSmallNews(
              "Fall fashions hit the stores across the country.",
              12,
            );
          } else {
            displayCenteredSmallNews(
              "Fall fashions are previewed in stores across the country.",
              12,
            );
          }
          displayNewsPicture(PICTURE_TSHIRT, 13);
          await checkMovieInspiration(
            25,
            GENRE_COMEDY,
            VIEW_SWEATSHOPS,
            VIEW_SEXUALFREEDOM,
            ALIGN_ARCHCONSERVATIVE,
            INSPIRATION_MAJORNEWS,
            VIEW_SWEATSHOPS,
            1,
          );
        case VIEW_POLLUTION:
          displayCenteredNewsFont("LOOKING UP", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_CORPORATECULTURE:
          displayCenteredNewsFont("NEW JOBS", 5);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 13);
        case VIEW_AMRADIO:
          displayCenteredNewsFont("THE DEATH", 5);
          displayCenteredNewsFont("OF CULTURE", 13);
          await constructEventStory(story, ns.view, ns.positive);
          displayNewsStory(story, storyxS, storyxE, 21);
      }
    }
  }

  Future<void> runTelevisionNewsStories() async {
    int del = 0;
    for (int n = newsStories.length - 1; n >= 0; n--) {
      del = 0;
      if (newsStories[n].type == NEWSSTORY_MAJOREVENT) {
        if (newsStories[n].positive != 0) {
          switch (newsStories[n].view) {
            case VIEW_POLICEBEHAVIOR:
              music.play(MUSIC_LACOPS);
              if (MonthWait.current == null) {
                await playMovie("lacops.cmv", 0, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(19, 13);
              addText(
                "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
              );
              move(20, 13);
              addText(
                "\u00ba     The  police  have  beaten  a  black  man  in   \u00ba",
              );
              move(21, 13);
              addText(
                "\u00ba   Los Angeles again.  This time, the incident is   \u00ba",
              );
              move(22, 13);
              addText(
                "\u00ba   taped by  a passerby  and saturates  the news.   \u00ba",
              );
              move(23, 13);
              addText(
                "\u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc",
              );
              if (MonthWait.current == null) await getKey();
              await checkMovieInspiration(
                25,
                GENRE_NOIR,
                VIEW_CIVILRIGHTS,
                VIEW_POLICEBEHAVIOR,
                ALIGN_LIBERAL,
                INSPIRATION_MAJORNEWS,
                VIEW_POLICEBEHAVIOR,
                1,
              );
              del = 1;
            case VIEW_CABLENEWS:
              {
                music.play(MUSIC_NEWSCAST);
                final str = FixedText(80);
                str.setText("Tonight on a Cable News channel: ");
                switch (rng.draw(5)) {
                  case 0:
                    str.append("Cross");
                  case 1:
                    str.append("Hard");
                  case 2:
                    str.append("Lightning");
                  case 3:
                    str.append("Washington");
                  case 4:
                    str.append("Capital");
                }
                switch (rng.draw(5)) {
                  case 0:
                    str.append(" Fire");
                  case 1:
                    str.append(" Ball");
                  case 2:
                    str.append(" Talk");
                  case 3:
                    str.append(" Insider");
                  case 4:
                    str.append(" Gang");
                }
                str.append(" with ");
                final bname = FixedText(80);
                generateName(bname, GENDER_WHITEMALEPATRIARCH);
                str.append(bname.toString());
                erase();
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(0, 39 - (str.length - 1 >> 1));
                addText(str);
                move(16, 20);
                addText(bname);
                move(17, 20);
                switch (rng.draw(3)) {
                  case 0:
                    addText("Washington, DC");
                  case 1:
                    addText("New York, NY");
                  case 2:
                    addText("Atlanta, GA");
                }
                move(16, 41);
                generateName(bname, GENDER_NEUTRAL);
                addText(bname);
                move(17, 41);
                switch (rng.draw(4)) {
                  case 0:
                    addText("Eugene, OR");
                  case 1:
                    addText("San Francisco, CA");
                  case 2:
                    addText("Cambridge, MA");
                  case 3:
                    addText("Ithaca, NY");
                }
                if (MonthWait.current == null) {
                  await playMovie("newscast.cmv", 1, 1);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(19, 13);
                addText(
                  "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
                );
                move(20, 13);
                addText(
                  "\u00ba     A  Cable  News  anchor  accidentally  let  a   \u00ba",
                );
                move(21, 13);
                addText(
                  "\u00ba   bright Liberal guest  finish a sentence.  Many   \u00ba",
                );
                move(22, 13);
                addText(
                  "\u00ba   viewers  across  the  nation  were  listening.   \u00ba",
                );
                move(23, 13);
                addText(
                  "\u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc",
                );
                if (MonthWait.current == null) await getKey();
                await checkMovieInspiration(
                  25,
                  GENRE_COMEDY,
                  VIEW_LIBERALCRIMESQUADPOS,
                  VIEW_CABLENEWS,
                  ALIGN_LIBERAL,
                  INSPIRATION_MAJORNEWS,
                  VIEW_CABLENEWS,
                  1,
                );
                del = 1;
                break;
              }
          }
        } else {
          switch (newsStories[n].view) {
            case VIEW_CEOSALARY:
              music.play(MUSIC_GLAMSHOW);
              if (MonthWait.current == null) {
                await playMovie("glamshow.cmv", 0, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(19, 13);
              addText(
                "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
              );
              move(20, 13);
              addText(
                "\u00ba     A new show glamorizing the lives of the rich   \u00ba",
              );
              move(21, 13);
              addText(
                "\u00ba   begins airing  this week.  With the nationwide   \u00ba",
              );
              move(22, 13);
              addText(
                "\u00ba   advertising  blitz, it's bound  to be popular.   \u00ba",
              );
              move(23, 13);
              addText(
                "\u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc",
              );
              if (MonthWait.current == null) await getKey();
              await checkMovieInspiration(
                25,
                GENRE_ROMANCE,
                VIEW_CEOSALARY,
                VIEW_TAXES,
                ALIGN_ARCHCONSERVATIVE,
                INSPIRATION_MAJORNEWS,
                VIEW_CEOSALARY,
                1,
              );
              del = 1;
            case VIEW_CABLENEWS:
              music.play(MUSIC_ANCHOR);
              if (MonthWait.current == null) {
                await playMovie("anchor.cmv", 0, 0);
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(19, 13);
              addText(
                "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
              );
              move(20, 13);
              addText(
                "\u00ba     A major Cable News channel has hired a slick   \u00ba",
              );
              move(21, 13);
              addText(
                "\u00ba   new anchor for  one of its news shows.  Guided   \u00ba",
              );
              move(22, 13);
              addText(
                "\u00ba   by impressive  advertising, America  tunes in.   \u00ba",
              );
              move(23, 13);
              addText(
                "\u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc",
              );
              if (MonthWait.current == null) await getKey();
              await checkMovieInspiration(
                25,
                GENRE_SPY,
                VIEW_CABLENEWS,
                VIEW_CORPORATECULTURE,
                ALIGN_ARCHCONSERVATIVE,
                INSPIRATION_MAJORNEWS,
                VIEW_CABLENEWS,
                1,
              );
              del = 1;
            case VIEW_SEXUALFREEDOM:
              music.play(MUSIC_ABORT);
              erase();
              if (MonthWait.current == null) await playMovie("abort.cmv", 0, 0);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(19, 13);
              addText(
                "\u00c9\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bb",
              );
              move(20, 13);
              addText(
                "\u00ba     A  failed partial  birth abortion  goes on a   \u00ba",
              );
              move(21, 13);
              addText(
                "\u00ba   popular  afternoon  talk  show.    The  studio   \u00ba",
              );
              move(22, 13);
              addText(
                "\u00ba   audience and viewers nationwide feel its pain.   \u00ba",
              );
              move(23, 13);
              addText(
                "\u00c8\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00cd\u00bc",
              );
              if (MonthWait.current == null) await getKey();
              await checkMovieInspiration(
                25,
                GENRE_DRAMA,
                VIEW_SEXUALFREEDOM,
                VIEW_WOMEN,
                ALIGN_ARCHCONSERVATIVE,
                INSPIRATION_MAJORNEWS,
                VIEW_SEXUALFREEDOM,
                1,
              );
              del = 1;
          }
        }
      }
      if (del != 0) {
        removeEntry(newsStories, n);
      }
    }
  }
}
