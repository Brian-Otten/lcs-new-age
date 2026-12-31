// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewsSquadStoriesRules on TerraSimulation {
  void squadstoryTextLocation(
    NewsStory ns,
    bool liberalguardian,
    bool ccs,
    FixedText story,
  ) {
    story.append("  The events took place ");
    String placename = locations[ns.loc].getName(0, false);
    if (textSlice(placename, 0, 4) == "The ") {
      placename = placename.substring(4);
    }
    final posand = placename.indexOf(String.fromCharCode(38), 0);
    if (posand != -1) {
      placename =
          "${textSlice(placename, 0, posand)}and${placename.substring(posand + 1)}";
    }
    switch (locations[ns.loc].type) {
      case SITE_CITY_SEATTLE:
      case SITE_CITY_LOS_ANGELES:
      case SITE_CITY_NEW_YORK:
      case SITE_CITY_CHICAGO:
      case SITE_CITY_DETROIT:
      case SITE_CITY_ATLANTA:
      case SITE_CITY_MIAMI:
      case SITE_CITY_WASHINGTON_DC:
        story.append("in ");
      case SITE_DOWNTOWN:
      case SITE_COMMERCIAL:
      case SITE_UDISTRICT:
      case SITE_OUTOFTOWN:
      case SITE_INDUSTRIAL:
      case SITE_TRAVEL:
        if (placename == "Shopping") {
          placename = "Shopping Mall";
          story.append("at the ");
        } else if (placename == "Travel") {
          placename = "Travel Agency";
          story.append("at the ");
        } else if (placename == "Outskirts and Orange County") {
          placename = "Orange County";
          story.append("in ");
        } else if (placename == "Brooklyn and Queens") {
          placename = "Long Island";
          story.append("on ");
        } else if (placename == "Greater Hollywood") {
          placename = "Hollywood";
          story.append("in ");
        } else if (placename == "Manhattan Island") {
          placename = "Manhattan";
          story.append("in ");
        } else if (placename == "Arlington") {
          story.append("in ");
        } else if (placename == "National Mall") {
          story.append("on the ");
        } else if (placename != "Downtown") {
          story.append("in the ");
        }
      case SITE_BUSINESS_PAWNSHOP:
        if (placename.contains("'s")) {
          story.append("at ");
          if (liberalguardian && !ccs) {
            story.append("the notorious ");
          }
        } else {
          story.append("at the ");
          if (liberalguardian && !ccs) {
            story.append("notorious ");
          }
        }
      case SITE_RESIDENTIAL_APARTMENT:
      case SITE_BUSINESS_CARDEALERSHIP:
      case SITE_BUSINESS_DEPTSTORE:
      case SITE_OUTDOOR_PUBLICPARK:
        story.append("at ");
        if (liberalguardian && !ccs) {
          story.append("the notorious ");
        }
      default:
        story.append("at the ");
        if (liberalguardian && !ccs) {
          story.append("notorious ");
        }
    }
    if (ccs) {
      switch (locations[ns.loc].type) {
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
          story.append("University Dormitory.  ");
        case SITE_BUSINESS_CIGARBAR:
          story.append("Lady Luck Strip Club.  ");
        case SITE_LABORATORY_COSMETICS:
          story.append("Animal Shelter.  ");
        case SITE_LABORATORY_GENETIC:
          story.append("Research Ethics Commission HQ.  ");
        case SITE_GOVERNMENT_POLICESTATION:
          story.append("Seedy Back Alley(tm).  ");
        case SITE_GOVERNMENT_COURTHOUSE:
          story.append("Abortion Clinic.  ");
        case SITE_GOVERNMENT_PRISON:
          story.append("Rehabilitation Center.  ");
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          story.append("WikiLeaks HQ.  ");
        case SITE_INDUSTRY_SWEATSHOP:
          story.append("Labor Union HQ.  ");
        case SITE_INDUSTRY_POLLUTER:
          story.append("Greenpeace Offices.  ");
        case SITE_INDUSTRY_NUCLEAR:
          story.append("Whirled Peas Museum.  ");
        case SITE_CORPORATE_HEADQUARTERS:
          story.append("Welfare Assistance Agency.  ");
        case SITE_CORPORATE_HOUSE:
          story.append("Tax Collection Agency.  ");
        case SITE_MEDIA_AMRADIO:
          story.append("Public Radio Station.  ");
        case SITE_MEDIA_CABLENEWS:
          story.append("Network News Station.  ");
        case SITE_GOVERNMENT_ARMYBASE:
          story.append("Greenpeace Offices.  ");
        case SITE_GOVERNMENT_FIRESTATION:
          story.append("ACLU Branch Office.  ");
        case SITE_BUSINESS_BANK:
          story.append("Richard Dawkins Food Bank.  ");
        case SITE_EVIL_SUPERVILLAIN:
          story.append("a well-known hero base.  ");
        case SITE_MEDIA_MOVIES:
          story.append("Social Justice Movie Studio.  ");
        default:
          story.append(placename);
          story.append(".  ");
      }
    } else {
      story.append(placename);
    }
    if (liberalguardian && !ccs) {
      switch (locations[ns.loc].type) {
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
          story.append(", known for its rich and snooty residents.  ");
        case SITE_BUSINESS_CIGARBAR:
          story.append(", a spawning ground of Wrong Conservative Ideas.  ");
        case SITE_LABORATORY_COSMETICS:
          story.append(", a Conservative animal rights abuser.  ");
        case SITE_LABORATORY_GENETIC:
          story.append(", a dangerous Conservative genetic research lab.  ");
        case SITE_GOVERNMENT_POLICESTATION:
          story.append(
            ", headquarters of one of the most oppressive and Conservative police forces in the country.  ",
          );
        case SITE_GOVERNMENT_COURTHOUSE:
          story.append(", site of numerous Conservative Injustices.  ");
        case SITE_GOVERNMENT_PRISON:
          story.append(
            ", where innocent people are regularly beaten by Conservative guards.  ",
          );
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          story.append(
            ", the Conservative headquarters of one of the biggest privacy violators in the world.  ",
          );
        case SITE_GOVERNMENT_ARMYBASE:
          story.append(
            ", pride of Conservative torturers and warmongers everywhere.  ",
          );
        case SITE_INDUSTRY_SWEATSHOP:
          story.append(", a Conservative sweatshop and human rights abuser.  ");
        case SITE_INDUSTRY_POLLUTER:
          story.append(
            ", a factory whose Conservative smokestacks choke the city with deadly pollutants.  ",
          );
        case SITE_INDUSTRY_NUCLEAR:
          story.append(
            ", also known to be a Conservative storage facility for radioactive waste.  ",
          );
        case SITE_CORPORATE_HEADQUARTERS:
          story.append(
            ", where evil and Conservatism coagulate in the hallways.  ",
          );
        case SITE_CORPORATE_HOUSE:
          story.append(
            ", a building with enough square footage enough to house a hundred people if it weren't in Conservative Hands.  ",
          );
        case SITE_MEDIA_AMRADIO:
        case SITE_MEDIA_CABLENEWS:
          story.append(", known for its Extreme Conservative Bias.  ");
        case SITE_BUSINESS_BANK:
          story.append(", the very symbol of economic inequality.  ");
        case SITE_MEDIA_MOVIES:
          story.append(
            ", responsible for the Conservative brainwashing of countless innocents.  ",
          );
        default:
          story.append(".  ");
      }
    } else if (!ccs) {
      story.append(".  ");
    }
  }

  void squadstoryTextOpening(
    NewsStory ns,
    bool liberalguardian,
    bool ccs,
    FixedText story,
  ) {
    if (ns.type == NEWSSTORY_SQUAD_SITE) {
      if (lcsCherryBusted == 0 && !liberalguardian) {
        if (ns.positive != 0) {
          story.append("A group calling itself the Liberal Crime Squad ");
          story.append(
            "burst onto the scene of political activism yesterday, according ",
          );
          story.append("to a spokesperson from the police department.");
          story.append("&r");
        } else {
          story.append(
            "A group of thugs calling itself the Liberal Crime Squad ",
          );
          story.append("went on a rampage yesterday, according ");
          story.append("to a spokesperson from the police department.");
        }
      } else {
        if (ns.positive != 0) {
          story.append("The Liberal Crime Squad has struck again.  ");
          story.append("&r");
        } else {
          if (!liberalguardian) {
            story.append("The Liberal Crime Squad has gone on a rampage.  ");
          } else {
            story.append(
              "A Liberal Crime Squad operation went horribly wrong.  ",
            );
          }
          story.append("&r");
        }
      }
    } else if (ns.type == NEWSSTORY_CCS_SITE) {
      if (ccsCherryBusted == 0) {
        if (ns.positive != 0 && !liberalguardian) {
          story.append(
            "A group of M16-wielding vigilantes calling itself the Conservative Crime Squad ",
          );
          story.append(
            "burst onto the scene of political activism yesterday, according ",
          );
          story.append("to a spokesperson from the police department.");
          story.append("&r");
        } else {
          story.append(
            "A group of worthless M16-toting hicks calling itself the Conservative Crime Squad ",
          );
          story.append("went on a rampage yesterday, according ");
          story.append("to a spokesperson from the police department.");
        }
      } else {
        if (ns.positive != 0 && !liberalguardian) {
          story.append("The Conservative Crime Squad has struck again.  ");
          story.append("&r");
        } else {
          story.append(
            "The Conservative Crime Squad has gone on another rampage.  ",
          );
          story.append("&r");
        }
      }
    } else if (ns.type == NEWSSTORY_CCS_KILLED_SITE) {
      if (ccsCherryBusted == 0) {
        if (ns.positive != 0 && !liberalguardian) {
          story.append(
            "A group of M16-wielding vigilantes calling themselves the Conservative Crime Squad ",
          );
          story.append(
            "burst briefly onto the scene of political activism yesterday, according ",
          );
          story.append("to a spokesperson from the police department.  ");
          story.append("&r");
        } else {
          story.append("A group of ");
          switch (rng.draw(4)) {
            case 0:
              story.append("pathetic, ");
            case 1:
              story.append("worthless, ");
            case 2:
              story.append("disheveled, ");
            case 3:
              story.append("inbred, ");
          }
          switch (rng.draw(4)) {
            case 0:
              story.append("violent, ");
            case 1:
              story.append("bloodthirsty, ");
            case 2:
              story.append("savage, ");
            case 3:
              story.append("");
          }
          story.append("M16-toting ");
          switch (rng.draw(3)) {
            case 0:
              story.append("hicks ");
            case 1:
              story.append("rednecks ");
            case 2:
              story.append("losers ");
          }
          story.append(
            "calling themselves the Conservative Crime Squad went on a ",
          );
          switch (rng.draw(3)) {
            case 0:
              story.append("suicidal ");
            case 1:
              story.append("homicidal ");
            case 2:
              story.append("bloodthirsty ");
          }
          story.append(
            "rampage yesterday, according to a spokesperson from the police department.  ",
          );
          story.append("&r");
        }
      } else {
        if (ns.positive != 0 && !liberalguardian) {
          story.append(
            "The Conservative Crime Squad has struck again, albeit with a tragic end.  ",
          );
          story.append("&r");
        } else {
          story.append(
            "The Conservative Crime Squad has gone on another rampage, and they got what they deserved.  ",
          );
          story.append("&r");
        }
      }
    } else {
      if (lcsCherryBusted == 0 && !liberalguardian) {
        if (ns.positive != 0) {
          story.append("A group calling itself the Liberal Crime Squad ");
          story.append(
            "burst briefly onto the scene of political activism yesterday, according ",
          );
          story.append("to a spokesperson from the police department.  ");
          story.append("&r");
        } else {
          story.append(
            "A group of thugs calling itself the Liberal Crime Squad ",
          );
          story.append("went on a suicidal rampage yesterday, according ");
          story.append("to a spokesperson from the police department.  ");
          story.append("&r");
        }
      } else {
        if (ns.positive != 0) {
          story.append(
            "The Liberal Crime Squad has struck again, albeit with a tragic end.  ",
          );
          story.append("&r");
        } else {
          if (!liberalguardian) {
            story.append(
              "The Liberal Crime Squad has gone on a rampage, and they got what they deserved.  ",
            );
          } else {
            story.append(
              "A Liberal Crime Squad operation went horribly wrong, and came to a tragic end.  ",
            );
          }
          story.append("&r");
        }
      }
    }
    squadstoryTextLocation(ns, liberalguardian, ccs, story);
    if (ns.type == NEWSSTORY_SQUAD_KILLED_SITE) {
      if (liberalguardian) {
        story.append(
          "Unfortunately, the LCS group was defeated by the forces of evil.  ",
        );
      } else if (ns.positive != 0) {
        story.append("Everyone in the LCS group was arrested or killed.  ");
      } else {
        story.append(
          "Fortunately, the LCS thugs were stopped by brave citizens.  ",
        );
      }
    }
    if (ns.type == NEWSSTORY_CCS_KILLED_SITE) {
      if (ns.positive != 0 && !liberalguardian) {
        story.append("Everyone in the CCS group was arrested or killed.  ");
      } else {
        story.append(
          "Fortunately, the CCS thugs were stopped by brave citizens.  ",
        );
      }
    }
    story.append("&r");
  }
}
