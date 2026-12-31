// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewsHeadlineRules on TerraSimulation {
  String getLastNameForHeadline(FixedText fullName) {
    int i = 0;
    int j = -1;
    final lastName = FixedText(20);
    // Parse through full name to get the last name
    for (i = 0; fullName[i] != 0; i++) {
      // Start recording last name at the space between first and last
      if (fullName[i] == Key.space) {
        j = 0;
      } else if (j >= 0) {
        lastName[j++] = upperChar(fullName[i]);
      }
    }
    lastName[j] = 0;
    // Write to std::string
    final ret = lastName.toString();
    return ret;
  }

  void displayStoryHeader(
    NewsStory ns,
    bool liberalguardian,
    Value<int> y,
    int header,
  ) {
    switch (ns.type) {
      case NEWSSTORY_PRESIDENT_IMPEACHED:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("IMPEACHED", 13);
      case NEWSSTORY_PRESIDENT_BELIEVED_DEAD:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("BELIEVED DEAD", 13);
      case NEWSSTORY_PRESIDENT_FOUND_DEAD:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("FOUND DEAD", 13);
      case NEWSSTORY_PRESIDENT_FOUND:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("RESCUED", 13);
      case NEWSSTORY_PRESIDENT_KIDNAPPED:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("KIDNAPPED", 13);
      case NEWSSTORY_PRESIDENT_MISSING:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("MISSING", 13);
      case NEWSSTORY_PRESIDENT_ASSASSINATED:
        displayCenteredNewsFont(getLastNameForHeadline(oldPresidentName), 5);
        displayCenteredNewsFont("ASSASSINATED", 13);
      case NEWSSTORY_CCS_NOBACKERS:
        displayCenteredNewsFont("FBI HUNTS CCS", 5);
        y.value = 13;
      case NEWSSTORY_CCS_DEFEATED:
        displayCenteredNewsFont("RAIDS END CCS", 5);
        y.value = 13;
      case NEWSSTORY_NUDITYARREST:
      case NEWSSTORY_CARTHEFT:
      case NEWSSTORY_WANTEDARREST:
      case NEWSSTORY_DRUGARREST:
      case NEWSSTORY_GRAFFITIARREST:
      case NEWSSTORY_BURIALARREST:
      case NEWSSTORY_ATHLETICARREST:
        displayCenteredNewsFont("POLICE KILLED", 5);
        y.value = 13;
      case NEWSSTORY_JOGGERSFINDDEATH:
        displayCenteredNewsFont("GANGS KILLED", 5);
        y.value = 13;
      case NEWSSTORY_SQUAD_ESCAPED:
      case NEWSSTORY_SQUAD_FLEDATTACK:
        displayCenteredNewsFont("LCS ESCAPES", 5);
        displayCenteredNewsFont("POLICE SIEGE", 13);
      case NEWSSTORY_SQUAD_DEFENDED:
      case NEWSSTORY_SQUAD_BROKESIEGE:
        displayCenteredNewsFont("LCS FIGHTS", 5);
        displayCenteredNewsFont("OFF COPS", 13);
      case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
      case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
        if (!liberalguardian) {
          displayCenteredNewsFont("LCS SIEGE", 5);
          displayCenteredNewsFont("TRAGIC END", 13);
        } else {
          displayCenteredNewsFont("POLICE KILL", 5);
          displayCenteredNewsFont("LCS MARTYRS", 13);
        }
      case NEWSSTORY_CCS_SITE:
      case NEWSSTORY_CCS_KILLED_SITE:
        if (ccsCherryBusted == 0) {
          displayCenteredNewsFont("CONSERVATIVE", 5);
          displayCenteredNewsFont("CRIME SQUAD", 13);
        } else {
          if (ns.positive != 0) {
            displayCenteredNewsFont("CCS STRIKES", 5);
          } else {
            displayCenteredNewsFont("CCS RAMPAGE", 5);
          }
          y.value = 13;
        }
      case NEWSSTORY_CIVILWAR_STARTED:
        displayCenteredNewsFont("CIVIL WAR!", 5);
      case NEWSSTORY_CIVILWAR_BATTLE:
        displayCenteredNewsFont("WAR CONTINUES", 5);
      case NEWSSTORY_CIVILWAR_CITYCAPTURED:
        displayCenteredNewsFont("CITY FALLS", 5);
      case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
        displayCenteredNewsFont("ARMY DEFEATED!", 5);
      default:
        if (ns.positive != 0) {
          if (lcsCherryBusted != 0 || liberalguardian) {
            if (!liberalguardian) {
              if (ns.priority > 250) {
                y.value = 13;
                displayCenteredNewsFont("UNSTOPPABLE", 5);
              } else {
                y.value = 13;
                displayCenteredNewsFont("LCS STRIKES", 5);
              }
            } else {
              y.value = 13;
              if (ns.priority > 150) {
                changePublicOpinion(header, 5, 1, 100);
                switch (header) {
                  case VIEW_TAXES:
                  case VIEW_SWEATSHOPS:
                  case VIEW_CEOSALARY:
                    displayCenteredNewsFont("CLASS WAR", 5);
                  case VIEW_NUCLEARPOWER:
                    displayCenteredNewsFont("MELTDOWN RISK", 5);
                  case VIEW_POLICEBEHAVIOR:
                    displayCenteredNewsFont("LCS VS COPS", 5);
                  case VIEW_DEATHPENALTY:
                    displayCenteredNewsFont("PRISON WAR", 5);
                  case VIEW_INTELLIGENCE:
                    displayCenteredNewsFont("LCS VS CIA", 5);
                  case VIEW_ANIMALRESEARCH:
                  case VIEW_GENETICS:
                    displayCenteredNewsFont("EVIL RESEARCH", 5);
                  case VIEW_FREESPEECH:
                  case VIEW_GAY:
                  case VIEW_JUSTICES:
                    displayCenteredNewsFont("NO JUSTICE", 5);
                  case VIEW_POLLUTION:
                    displayCenteredNewsFont("POLLUTER HIT", 5);
                  case VIEW_CORPORATECULTURE:
                    displayCenteredNewsFont("LCS HITS CORP", 5);
                  case VIEW_AMRADIO:
                    displayCenteredNewsFont("LCS HITS AM", 5);
                  case VIEW_CABLENEWS:
                    displayCenteredNewsFont("LCS HITS TV", 5);
                  default:
                    displayCenteredNewsFont("HEROIC STRIKE", 5);
                }
              } else {
                displayCenteredNewsFont("LCS STRIKES", 5);
              }
            }
          } else {
            displayCenteredNewsFont("LIBERAL CRIME", 5);
            displayCenteredNewsFont("SQUAD STRIKES", 13);
          }
        } else {
          if (lcsCherryBusted != 0 || liberalguardian) {
            if (!liberalguardian) {
              displayCenteredNewsFont("LCS RAMPAGE", 5);
            } else {
              displayCenteredNewsFont("LCS SORRY", 5);
            }
            y.value = 13;
          } else {
            displayCenteredNewsFont("LIBERAL CRIME", 5);
            displayCenteredNewsFont("SQUAD RAMPAGE", 13);
          }
        }
    }
  }
}
