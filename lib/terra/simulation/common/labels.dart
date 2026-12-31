// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonLabelsRules on TerraSimulation {
  String getActivity(Activity act) {
    switch (act.type) {
      case ACTIVITY_HOSTAGETENDING:
        {
          const str = "Tending to ";
          final pl = getPoolCreature(act.arg);
          if (pl != -1) {
            return str + pool[pl].name.toString();
          } else {
            return "${str}a bug";
          }
        }
      case ACTIVITY_RECRUITING:
        return "Recruiting";
      case ACTIVITY_REPAIR_ARMOR:
        return "Repairing Clothing";
      case ACTIVITY_WHEELCHAIR:
        return "Procuring a Wheelchair";
      case ACTIVITY_STEALCARS:
        return "Stealing a Car";
      case ACTIVITY_POLLS:
        return "Gathering Opinion Info";
      case ACTIVITY_MAKE_ARMOR:
        return "Making ${armorTypes[act.arg].getShortname()}";
      case ACTIVITY_TROUBLE:
        return "Causing Trouble";
      case ACTIVITY_PROSTITUTION:
        return "Prostituting";
      case ACTIVITY_COMMUNITYSERVICE:
        return "Volunteering";
      case ACTIVITY_GRAFFITI:
        return "Making Graffiti";
      case ACTIVITY_CCFRAUD:
        return "Credit Card Fraud";
      case ACTIVITY_DOS_RACKET:
        return "Extorting Websites";
      case ACTIVITY_DOS_ATTACKS:
        return "Attacking Websites";
      case ACTIVITY_HACKING:
        return "Hacking Networks";
      case ACTIVITY_SELL_TSHIRTS:
        return "Selling T-Shirts";
      case ACTIVITY_SELL_ART:
        return "Selling Art";
      case ACTIVITY_TEACH_POLITICS:
        return "Teaching Politics";
      case ACTIVITY_TEACH_FIGHTING:
        return "Teaching Fighting";
      case ACTIVITY_TEACH_COVERT:
        return "Teaching Covert Ops";
      case ACTIVITY_SELL_MUSIC:
        return "Selling Music";
      case ACTIVITY_BURY:
        return "Disposing of Bodies";
      case ACTIVITY_DONATIONS:
        return "Soliciting Donations";
      case ACTIVITY_SELL_DRUGS:
        return "Selling Brownies";
      case ACTIVITY_VISIT:
        return "Going to ${locations[act.arg].getName(!locations[act.arg].isCity() ? 1 : 0, false)}";
      case ACTIVITY_HEAL:
        return "Tending to Injuries";
      case ACTIVITY_NONE:
        return "Laying Low";
      case ACTIVITY_WRITE_LETTERS:
        return "Writing letters";
      case ACTIVITY_WRITE_GUARDIAN:
        return "Writing news";
      case ACTIVITY_ATHLETICS:
        return "Performing athletics";
      case ACTIVITY_SECRETMISSION:
        return "Planning secret missions";
      case ACTIVITY_CLINIC:
        return "Going to Free CLINIC";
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
      case ACTIVITY_STUDY_MUSIC:
      case ACTIVITY_STUDY_TEACHING:
      case ACTIVITY_STUDY_WRITING:
      case ACTIVITY_STUDY_LOCKSMITHING:
      case ACTIVITY_STUDY_COMPSCI:
      case ACTIVITY_STUDY_WEAVING:
      case ACTIVITY_STUDY_RELIGION:
      case ACTIVITY_STUDY_FENCING:
      case ACTIVITY_STUDY_MAGIC:
        return "Attending Classes";
      case ACTIVITY_SLEEPER_LIBERAL:
        return "Promoting Liberalism";
      case ACTIVITY_SLEEPER_CONSERVATIVE:
        return "Spouting Conservatism";
      case ACTIVITY_SLEEPER_SPY:
        return "Snooping Around";
      case ACTIVITY_SLEEPER_RECRUIT:
        return "Recruiting Sleepers";
      case ACTIVITY_SLEEPER_JOINLCS:
        return "Quitting Job";
      case ACTIVITY_SLEEPER_SCANDAL:
        return "Creating a Scandal";
      case ACTIVITY_SLEEPER_EMBEZZLE:
        return "Embezzling Funds";
      case ACTIVITY_SLEEPER_STEAL:
        return "Stealing Equipment";
      default:
        return "Reporting Bugs to the Dev Team";
    }
  }

  String getTitle(Creature cr) {
    if (cr.align == -1) {
      if (cr.juice <= -50) {
        if (laws[LAW_FREESPEECH] == -2) {
          return "[Darn] Worthless";
        } else {
          return "Damn Worthless";
        }
      } else if (cr.juice <= -10) {
        return "Conservative Dregs";
      } else if (cr.juice < 0) {
        return "Conservative Punk";
      } else if (cr.juice < 10) {
        return "Mindless Conservative";
      } else if (cr.juice < 50) {
        return "Wrong-Thinker";
      } else if (cr.juice < 100) {
        if (laws[LAW_FREESPEECH] == -2) {
          return "Stubborn as [Heck]";
        } else {
          return "Stubborn as Hell";
        }
      } else if (cr.juice < 200) {
        if (laws[LAW_FREESPEECH] == -2) {
          return "Heartless [Jerk]";
        } else {
          return "Heartless Bastard";
        }
      } else if (cr.juice < 500) {
        return "Insane Vigilante";
      } else if (cr.juice < 1000) {
        return "Arch-Conservative";
      } else {
        return "Evil Incarnate";
      }
    } else if (cr.align == 0) {
      if (cr.juice <= -50) {
        if (laws[LAW_FREESPEECH] == -2) {
          return "[Darn] Worthless";
        } else {
          return "Damn Worthless";
        }
      } else if (cr.juice <= -10) {
        return "Society's Dregs";
      } else if (cr.juice < 0) {
        return "Non-Liberal Punk";
      } else if (cr.juice < 10) {
        return "Non-Liberal";
      } else if (cr.juice < 50) {
        return "Hard Working";
      } else if (cr.juice < 100) {
        return "Respected";
      } else if (cr.juice < 200) {
        return "Upstanding Citizen";
      } else if (cr.juice < 500) {
        return "Great Person";
      } else if (cr.juice < 1000) {
        return "Peacemaker";
      } else {
        return "Peace Prize Winner";
      }
    } else {
      if (cr.juice <= -50) {
        if (laws[LAW_FREESPEECH] == -2) {
          return "[Darn] Worthless";
        } else {
          return "Damn Worthless";
        }
      } else if (cr.juice <= -10) {
        return "Society's Dregs";
      } else if (cr.juice < 0) {
        return "Punk";
      } else if (cr.juice < 10) {
        return "Civilian";
      } else if (cr.juice < 50) {
        return "Activist";
      } else if (cr.juice < 100) {
        return "Socialist Threat";
      } else if (cr.juice < 200) {
        return "Revolutionary";
      } else if (cr.juice < 500) {
        return "Urban Commando";
      } else if (cr.juice < 1000) {
        return "Liberal Guardian";
      } else {
        return "Elite Liberal";
      }
    }
  }

  String getView(int view, bool shortname) {
    if (shortname) {
      switch (view) {
        case VIEW_STALIN:
          return "Stalinism";
        case VIEW_MOOD:
          return "public mood";
        case VIEW_GAY:
          return "LGBTQ rights";
        case VIEW_DEATHPENALTY:
          return "the death penalty";
        case VIEW_TAXES:
          return "taxes";
        case VIEW_NUCLEARPOWER:
          return "nuclear power";
        case VIEW_ANIMALRESEARCH:
          return "animal cruelty";
        case VIEW_FOOD:
          return "food ethics";
        case VIEW_POLICEBEHAVIOR:
          return "cops";
        case VIEW_TORTURE:
          return "torture";
        case VIEW_PRISONS:
          return "the prison system";
        case VIEW_INTELLIGENCE:
          return "privacy";
        case VIEW_FREESPEECH:
          return "free speech";
        case VIEW_PATRIOTISM:
          return "patriotism";
        case VIEW_GENETICS:
          return "genetic research";
        case VIEW_JUSTICES:
          return "judges";
        case VIEW_GUNCONTROL:
          return "gun control";
        case VIEW_SWEATSHOPS:
          return "labor unions";
        case VIEW_POLLUTION:
          return "pollution";
        case VIEW_CORPORATECULTURE:
          return "corporations";
        case VIEW_CEOSALARY:
          return "CEO compensation";
        case VIEW_WOMEN:
          return "women's rights";
        case VIEW_SEXUALFREEDOM:
          return "sexual freedom";
        case VIEW_ATHLETICS:
          return "athletic freedom";
        case VIEW_CIVILRIGHTS:
          return "civil rights";
        case VIEW_DRUGS:
          return "drugs";
        case VIEW_IMMIGRATION:
          return "immigration";
        case VIEW_MILITARY:
          return "the military";
        case VIEW_UNITEDNATIONS:
          return "the U.N.";
        case VIEW_ELECTIONS:
          return "electoral honesty";
        case VIEW_AMRADIO:
          return "AM radio";
        case VIEW_CABLENEWS:
          return "cable news";
        case VIEW_LIBERALCRIMESQUAD:
        case VIEW_LIBERALCRIMESQUADPOS:
          return "the LCS";
        case VIEW_CONSERVATIVECRIMESQUAD:
          return "the CCS";
        case VIEW_BIODIVERSITY:
          return "biodiversity";
        case VIEW_RELIGION:
          return "religious freedom";
        case VIEW_AMERINDIANS:
          return "${amerindianName(false)} rights";
        case VIEW_SUPERHUMANS:
          return "mutant rights";
        case VIEW_TERRAVITAE:
          return "Terra Vitae";
        default:
          return "bugs";
      }
    } else {
      switch (view) {
        case VIEW_STALIN:
          return "Stalinism";
        case VIEW_MOOD:
          return "Public Mood";
        case VIEW_GAY:
          return "LGBTQ Rights";
        case VIEW_DEATHPENALTY:
          return "Barbaric Executions";
        case VIEW_TAXES:
          return "The Tax Structure";
        case VIEW_NUCLEARPOWER:
          return "Nuclear Meltdowns";
        case VIEW_ANIMALRESEARCH:
          return "Animal Cruelty";
        case VIEW_FOOD:
          return "Factory Farms";
        case VIEW_POLICEBEHAVIOR:
          return "Police Misconduct";
        case VIEW_TORTURE:
          return "Torture";
        case VIEW_PRISONS:
          return "The Prison System";
        case VIEW_INTELLIGENCE:
          return "Privacy Rights";
        case VIEW_FREESPEECH:
          return "Freedom of Speech";
        case VIEW_PATRIOTISM:
          return "Ultranationalism";
        case VIEW_GENETICS:
          return "Dangerous GMOs";
        case VIEW_JUSTICES:
          return "The Judiciary";
        case VIEW_GUNCONTROL:
          return "Mass Shootings";
        case VIEW_SWEATSHOPS:
          return "Workers' Rights";
        case VIEW_POLLUTION:
          return "Pollution";
        case VIEW_CORPORATECULTURE:
          return "Corporate Corruption";
        case VIEW_CEOSALARY:
          return "CEO Compensation";
        case VIEW_WOMEN:
          return "Gender Equality";
        case VIEW_SEXUALFREEDOM:
          return "Sex Slavery";
        case VIEW_ATHLETICS:
          return "Athletic Freedom";
        case VIEW_CIVILRIGHTS:
          return "Racial Equality";
        case VIEW_DRUGS:
          return "Oppressive Drug Laws";
        case VIEW_IMMIGRATION:
          return "Immigrant Rights";
        case VIEW_MILITARY:
          return "Military Spending";
        case VIEW_UNITEDNATIONS:
          return "The United Nations";
        case VIEW_ELECTIONS:
          return "Rigged Elections";
        case VIEW_AMRADIO:
          return "AM Radio Propaganda";
        case VIEW_CABLENEWS:
          return "Cable \"News\" Lies";
        case VIEW_LIBERALCRIMESQUAD:
          return "Who We Are";
        case VIEW_LIBERALCRIMESQUADPOS:
          return "Why We Rock";
        case VIEW_CONSERVATIVECRIMESQUAD:
          return "The CCS Terrorists";
        case VIEW_BIODIVERSITY:
          return "Mass Extinction";
        case VIEW_RELIGION:
          return "Religious Bigotry";
        case VIEW_AMERINDIANS:
          return "${amerindianName(true)}s' Plight";
        case VIEW_SUPERHUMANS:
          return "Mutant Suppression";
        case VIEW_TERRAVITAE:
          return "Terra Vitae Heroes";
        default:
          return "Buggy Software";
      }
    }
  }

  String getLaw(int l) {
    switch (l) {
      case LAW_SEXUALFREEDOM:
        return "Sexual Freedom";
      case LAW_ANIMALRESEARCH:
        return "Animal Rights";
      case LAW_POLICEBEHAVIOR:
        return "Police Regulation";
      case LAW_PRIVACY:
        return "Privacy Rights";
      case LAW_DEATHPENALTY:
        return "Death Penalty";
      case LAW_NUCLEARPOWER:
        return "Nuclear Power";
      case LAW_POLLUTION:
        return "Pollution";
      case LAW_LABOR:
        return "Labor Laws";
      case LAW_GAY:
        return "Gay Rights";
      case LAW_CORPORATE:
        return "Corporate Law";
      case LAW_FREESPEECH:
        return "Free Speech";
      case LAW_FLAGBURNING:
        return "Flag Burning";
      case LAW_GUNCONTROL:
        return "Gun Control";
      case LAW_TAX:
        return "Tax Structure";
      case LAW_WOMEN:
        return "Women's Rights";
      case LAW_CIVILRIGHTS:
        return "Civil Rights";
      case LAW_DRUGS:
        return "Drug Laws";
      case LAW_IMMIGRATION:
        return "Immigration";
      case LAW_ELECTIONS:
        return "Election Reform";
      case LAW_MILITARY:
        return "Military Spending";
      case LAW_UNITEDNATIONS:
        return "U.N. Support";
      case LAW_PRISONS:
        return "Prison Regulation";
      case LAW_TORTURE:
        return "Human Rights";
      case LAW_BIODIVERSITY:
        return "Biodiversity";
      case LAW_RELIGION:
        return "Religious Freedom";
      case LAW_AMERINDIANS:
        return "${amerindianName(true)} Rights";
      case LAW_SUPERHUMANS:
        return "Superhuman Rights";
      default:
        return "Software Bugs";
    }
  }

  String cityName() {
    const List<String> cityNames = <String>[
      "Abilene, TX",
      "Aguadilla, PR",
      "Akron, OH",
      "Albany, NY",
      "Albuquerque, NM",
      "Albuquerque, NM",
      "Albuquerque, NM",
      "Alexandria, VA",
      "Allentown, PA",
      "Amarillo, TX",
      "Anaheim, CA",
      "Anaheim, CA",
      "Anaheim, CA",
      "Anchorage, AK",
      "Anchorage, AK",
      "Anchorage, AK",
      "Ann Arbor, MI",
      "Antioch, CA",
      "Appleton, WI",
      "Arlington, TX",
      "Arlington, TX",
      "Arlington, TX",
      "Arvada, CO",
      "Asheville, NC",
      "Atlantic City, NJ",
      "Athens, GA",
      "Atlanta, GA",
      "Atlanta, GA",
      "Atlanta, GA",
      "Augusta, GA",
      "Aurora, CO",
      "Aurora, CO",
      "Aurora, CO",
      "Aurora, IL",
      "Austin, TX",
      "Austin, TX",
      "Austin, TX",
      "Austin, TX",
      "Bakersfield, CA",
      "Bakersfield, CA",
      "Bakersfield, CA",
      "Baltimore, MD",
      "Baltimore, MD",
      "Baltimore, MD",
      "Baltimore, MD",
      "Barnstable, MA",
      "Baton Rouge, LA",
      "Baton Rouge, LA",
      "Bayam\u00a2n, PR",
      "Bayam\u00a2n, PR",
      "Bellevue, WA",
      "Bellingham, WA",
      "Beaumont, TX",
      "Berkeley, CA",
      "Billings, MT",
      "Biloxi, MS",
      "Binghamton, NY",
      "Birmingham, AL",
      "Birmingham, AL",
      "Boise, ID",
      "Boise, ID",
      "Boston, MA",
      "Boston, MA",
      "Boston, MA",
      "Boston, MA",
      "Boulder, CO",
      "Bremerton, WA",
      "Bridgeport, CT",
      "Broken Arrow, OK",
      "Brooklyn, NY",
      "Brooklyn, NY",
      "Brownsville, TX",
      "Buffalo, NY",
      "Buffalo, NY",
      "Burbank, CA",
      "Burlington, VT",
      "Cambridge, MA",
      "Caguas, PR",
      "Canton, OH",
      "Cape Coral, FL",
      "Carlsbad, CA",
      "Carolina, PR",
      "Carrollton, TX",
      "Cary, NC",
      "Cedar Rapids, IA",
      "Centennial, CO",
      "Champaign, IL",
      "Chandler, AZ",
      "Chandler, AZ",
      "Charleston, SC",
      "Charleston, WV",
      "Charlotte, NC",
      "Charlotte, NC",
      "Charlotte, NC",
      "Charlotte, NC",
      "Charlotte Amalie, VI",
      "Charlottesville, VA",
      "Chattanooga, TN",
      "Chesapeake, VA",
      "Chesapeake, VA",
      "Cheyenne, WY",
      "Chicago, IL",
      "Chicago, IL",
      "Chicago, IL",
      "Chicago, IL",
      "Chicago, IL",
      "Chico, CA",
      "Chula Vista, CA",
      "Chula Vista, CA",
      "Cincinnati, OH",
      "Cincinnati, OH",
      "Clarksville, TN",
      "Clearwater, FL",
      "Cleveland, OH",
      "Cleveland, OH",
      "Cleveland, OH",
      "College Station, TX",
      "Colorado Springs, CO",
      "Colorado Springs, CO",
      "Colorado Springs, CO",
      "Columbia, MO",
      "Columbia, SC",
      "Columbus, GA",
      "Columbus, GA",
      "Columbus, OH",
      "Columbus, OH",
      "Columbus, OH",
      "Columbus, OH",
      "Concord, CA",
      "Coral Springs, FL",
      "Corona, CA",
      "Corpus Christi, TX",
      "Corpus Christi, TX",
      "Corpus Christi, TX",
      "Costa Mesa, CA",
      "Crestview, FL",
      "Dallas, TX",
      "Dallas, TX",
      "Dallas, TX",
      "Dallas, TX",
      "Dallas, TX",
      "Daly City, CA",
      "Davenport, IA",
      "Dayton, OH",
      "Daytona Beach, FL",
      "Dededo, GU",
      "Denton, TX",
      "Denver, CO",
      "Denver, CO",
      "Denver, CO",
      "Denver, CO",
      "Des Moines, IA",
      "Des Moines, IA",
      "Detroit, MI",
      "Detroit, MI",
      "Detroit, MI",
      "Detroit, MI",
      "Downey, CA",
      "Duluth, MN",
      "Durham, NC",
      "Durham, NC",
      "El Cajon, CA",
      "El Monte, CA",
      "El Paso, TX",
      "El Paso, TX",
      "El Paso, TX",
      "El Paso, TX",
      "Elgin, IL",
      "Elk Grove, CA",
      "Elkhart, IN",
      "Elizabeth, NJ",
      "Erie, PA",
      "Escondido, CA",
      "Eugene, OR",
      "Evansville, IN",
      "Everett, WA",
      "Fairfield, CA",
      "Fargo, ND",
      "Fayetteville, AR",
      "Fayetteville, NC",
      "Fayetteville, NC",
      "Flint, MI",
      "Florence, SC",
      "Fontana, CA",
      "Fontana, CA",
      "Fort Collins, CO",
      "Fort Lauderdale, FL",
      "Fort Smith, AR",
      "Fort Wayne, IN",
      "Fort Wayne, IN",
      "Fort Worth, TX",
      "Fort Worth, TX",
      "Fort Worth, TX",
      "Fort Worth, TX",
      "Fremont, CA",
      "Fremont, CA",
      "Fresno, CA",
      "Fresno, CA",
      "Fresno, CA",
      "Frisco, TX",
      "Fullerton, TX",
      "Gainesville, FL",
      "Garden Grove, CA",
      "Garland, TX",
      "Garland, TX",
      "Gilbert, AZ",
      "Gilbert, AZ",
      "Glendale, AZ",
      "Glendale, AZ",
      "Glendale, CA",
      "Grand Prairie, TX",
      "Grand Rapids, MI",
      "Greeley, CO",
      "Green Bay, WI",
      "Greensboro, NC",
      "Greensboro, NC",
      "Greenville, SC",
      "Gresham, OR",
      "Hagerstown, MD",
      "Hampton, VA",
      "Harrisburg, PA",
      "Hartford, CT",
      "Hayward, CA",
      "Hempstead, NY",
      "Henderson, NV",
      "Henderson, NV",
      "Hialeah, FL",
      "Hialeah, FL",
      "Hickory, NC",
      "High Point, NC",
      "Hollywood, CA",
      "Hollywood, FL",
      "Honolulu, HI",
      "Honolulu, HI",
      "Honolulu, HI",
      "Houma, LA",
      "Houston, TX",
      "Houston, TX",
      "Houston, TX",
      "Houston, TX",
      "Houston, TX",
      "Huntington, WV",
      "Huntington Beach, CA",
      "Huntsville, AL",
      "Independence, MO",
      "Indianapolis, IN",
      "Indianapolis, IN",
      "Indianapolis, IN",
      "Indianapolis, IN",
      "Inglewood, CA",
      "Irvine, CA",
      "Irvine, CA",
      "Irving, TX",
      "Irving, TX",
      "Jackson, MS",
      "Jacksonville, FL",
      "Jacksonville, FL",
      "Jacksonville, FL",
      "Jacksonville, FL",
      "Jersey City, NJ",
      "Jersey City, NJ",
      "Johnson City, TN",
      "Joliet, IL",
      "Kalamazoo, MI",
      "Kansas City, KS",
      "Kansas City, MO",
      "Kansas City, MO",
      "Kansas City, MO",
      "Kent, WA",
      "Killeen, TX",
      "Kingsport, TN",
      "Knoxville, TN",
      "Lafayette, IN",
      "Lafayette, LA",
      "Lake Charles, LA",
      "Lake Havasu City, AZ",
      "Lakeland, FL",
      "Lakewood, CO",
      "Lancaster, CA",
      "Lancaster, PA",
      "Lansing, MI",
      "Laredo, TX",
      "Laredo, TX",
      "Las Cruces, NM",
      "Las Vegas, NV",
      "Las Vegas, NV",
      "Las Vegas, NV",
      "Las Vegas, NV",
      "Lewisville, TX",
      "Lexington, KY",
      "Lexington, KY",
      "Lexington, KY",
      "Lincoln, NE",
      "Lincoln, NE",
      "Little Rock, AR",
      "Long Beach, CA",
      "Long Beach, CA",
      "Long Beach, CA",
      "Long Island, NY",
      "Long Island, NY",
      "Long Island, NY",
      "Long Island, NY",
      "Longview, TX",
      "Los Angeles, CA",
      "Los Angeles, CA",
      "Los Angeles, CA",
      "Los Angeles, CA",
      "Los Angeles, CA",
      "Louisville, KY",
      "Louisville, KY",
      "Louisville, KY",
      "Louisville, KY",
      "Lowell, MA",
      "Lubbock, TX",
      "Lubbock, TX",
      "Lynchburg, VA",
      "Macon, GA",
      "Madison, WI",
      "Madison, WI",
      "Manchester, NH",
      "Manhattan, NY",
      "Manhattan, NY",
      "Mayag\u0081ez, PR",
      "McAllen, TX",
      "McKinney, TX",
      "Medford, OR",
      "Memphis, TN",
      "Memphis, TN",
      "Memphis, TN",
      "Memphis, TN",
      "Merced, CA",
      "Mesa, AZ",
      "Mesa, AZ",
      "Mesa, AZ",
      "Mesquite, TX",
      "Miami, FL",
      "Miami, FL",
      "Miami, FL",
      "Miami Gardens, FL",
      "Midland, TX",
      "Milwaukee, WI",
      "Milwaukee, WI",
      "Milwaukee, WI",
      "Minneapolis, MN",
      "Minneapolis, MN",
      "Minneapolis, MN",
      "Miramar, FL",
      "Mobile, AL",
      "Modesto, CA",
      "Modesto, CA",
      "Montgomery, AL",
      "Montgomery, AL",
      "Moreno Valley, CA",
      "Moreno Valley, CA",
      "Murfreesboro, TN",
      "Murrieta, CA",
      "Myrtle Beach, SC",
      "Naperville, IL",
      "Naples, FL",
      "Nashville, TN",
      "Nashville, TN",
      "Nashville, TN",
      "Nashville, TN",
      "New Haven, CT",
      "New London, CT",
      "New Orleans, LA",
      "New Orleans, LA",
      "New Orleans, LA",
      "New York, NY",
      "New York, NY",
      "New York, NY",
      "New York, NY",
      "New York, NY",
      "New York, NY",
      "Newark, NJ",
      "Newark, NJ",
      "Newport, RI",
      "Newport News, VA",
      "Norfolk, VA",
      "Norfolk, VA",
      "Norman, OK",
      "North Charleston, SC",
      "North Las Vegas, NV",
      "North Las Vegas, NV",
      "Norwalk, CA",
      "Oakland, CA",
      "Oakland, CA",
      "Oakland, CA",
      "Ocala, FL",
      "Oceanside, CA",
      "Odessa, TX",
      "Ogden, UT",
      "Oklahoma City, OK",
      "Oklahoma City, OK",
      "Oklahoma City, OK",
      "Oklahoma City, OK",
      "Olathe, KS",
      "Olympia, WA",
      "Omaha, NE",
      "Omaha, NE",
      "Omaha, NE",
      "Ontario, CA",
      "Orange, CA",
      "Orlando, FL",
      "Orlando, FL",
      "Overland Park, KS",
      "Oxnard, CA",
      "Oxnard, CA",
      "Palm Bay, FL",
      "Palmdale, CA",
      "Pasadena, CA",
      "Pasadena, TX",
      "Paterson, NJ",
      "Pearland, TX",
      "Pembroke Pines, FL",
      "Pensacola, FL",
      "Peoria, IL",
      "Peoria, AZ",
      "Philadelphia, PA",
      "Philadelphia, PA",
      "Philadelphia, PA",
      "Philadelphia, PA",
      "Philadelphia, PA",
      "Phoenix, AZ",
      "Phoenix, AZ",
      "Phoenix, AZ",
      "Phoenix, AZ",
      "Phoenix, AZ",
      "Pittsburgh, PA",
      "Pittsburgh, PA",
      "Pittsburgh, PA",
      "Plano, TX",
      "Plano, TX",
      "Pomona, CA",
      "Pompano Beach, FL",
      "Ponce, PR",
      "Port St. Lucie, FL",
      "Portland, ME",
      "Portland, OR",
      "Portland, OR",
      "Portland, OR",
      "Portland, OR",
      "Poughkeepsie, NY",
      "Prescott, AZ",
      "Providence, RI",
      "Provo, UT",
      "Pueblo, CO",
      "Queens, NY",
      "Queens, NY",
      "Raleigh, NC",
      "Raleigh, NC",
      "Raleigh, NC",
      "Rancho Cucamonga, CA",
      "Reading, PA",
      "Reno, NV",
      "Reno, NV",
      "Rialto, CA",
      "Richardson, TX",
      "Richland, WA",
      "Richmond, CA",
      "Richmond, VA",
      "Richmond, VA",
      "Riverside, CA",
      "Riverside, CA",
      "Riverside, CA",
      "Roanoke, VA",
      "Rochester, MN",
      "Rochester, NY",
      "Rochester, NY",
      "Rockford, IL",
      "Roseville, CA",
      "Round Rock, TX",
      "Sacramento, CA",
      "Sacramento, CA",
      "Sacramento, CA",
      "Saipan, MP",
      "Salem, OR",
      "Salinas, CA",
      "Salisbury, MD",
      "Salt Lake City, UT",
      "San Antonio, TX",
      "San Antonio, TX",
      "San Antonio, TX",
      "San Antonio, TX",
      "San Antonio, TX",
      "San Bernadino, CA",
      "San Bernadino, CA",
      "San Diego, CA",
      "San Diego, CA",
      "San Diego, CA",
      "San Diego, CA",
      "San Diego, CA",
      "San Francisco, CA",
      "San Francisco, CA",
      "San Francisco, CA",
      "San Francisco, CA",
      "San Jose, CA",
      "San Jose, CA",
      "San Jose, CA",
      "San Jose, CA",
      "San Juan, PR",
      "San Juan, PR",
      "San Luis Obispo, CA",
      "San Mateo, CA",
      "Santa Ana, CA",
      "Santa Ana, CA",
      "Santa Ana, CA",
      "Santa Clara, CA",
      "Santa Clarita, CA",
      "Santa Cruz, CA",
      "Santa Maria, CA",
      "Santa Rosa, CA",
      "Sarasota, FL",
      "Savannah, GA",
      "Scottsdale, AZ",
      "Scottsdale, AZ",
      "Scranton, PA",
      "Seattle, WA",
      "Seattle, WA",
      "Seattle, WA",
      "Seattle, WA",
      "Shreveport, LA",
      "Shreveport, LA",
      "Sioux Falls, SD",
      "Simi Valley, CA",
      "South Bend, IN",
      "Spartanburg, SC",
      "Spokane, WA",
      "Spokane, WA",
      "Springfield, IL",
      "Springfield, MA",
      "Springfield, MO",
      "St. Louis, MO",
      "St. Louis, MO",
      "St. Louis, MO",
      "St. Paul, MN",
      "St. Paul, MN",
      "St. Petersburg, FL",
      "St. Petersburg, FL",
      "Stamford, CT",
      "Staten Island, NY",
      "Sterling Heights, MI",
      "Stockton, CA",
      "Stockton, CA",
      "Sunnyvale, CA",
      "Surprise, AZ",
      "Syracuse, NY",
      "Tacoma, WA",
      "Tacoma, WA",
      "Tafuna, AS",
      "Tallahassee, FL",
      "Tampa, FL",
      "Tampa, FL",
      "Tampa, FL",
      "Temecula, CA",
      "Tempe, AZ",
      "The Bronx, NY",
      "The Bronx, NY",
      "Thornton, CO",
      "Thousand Oaks, CA",
      "Toledo, OH",
      "Toledo, OH",
      "Topeka, KS",
      "Torrance, CA",
      "Trenton, NJ",
      "Tuscaloosa, AL",
      "Tucson, AZ",
      "Tucson, AZ",
      "Tucson, AZ",
      "Tulsa, OK",
      "Tulsa, OK",
      "Tulsa, OK",
      "Tyler, TX",
      "Utica, NY",
      "Vallejo, CA",
      "Vancouver, WA",
      "Ventura, CA",
      "Victorville, CA",
      "Virginia Beach, VA",
      "Virginia Beach, VA",
      "Virginia Beach, VA",
      "Visalia, CA",
      "Waco, TX",
      "Warren, MI",
      "Washington, DC",
      "Washington, DC",
      "Washington, DC",
      "Washington, DC",
      "Waterbury, CT",
      "West Covina, CA",
      "West Jordan, UT",
      "West Palm Beach, FL",
      "West Valley City, UT",
      "Westminster, CO",
      "White Plains, NY",
      "Wichita, KS",
      "Wichita, KS",
      "Wichita, KS",
      "Wichita Falls, TX",
      "Wilmington, DE",
      "Wilmington, NC",
      "Winston-Salem, NC",
      "Winston-Salem, NC",
      "Worcester, MA",
      "Yakima, WA",
      "Yonkers, NY",
      "York, PA",
      "Youngstown, OH",
      "Yuma, AZ",
    ];
    return rng.pick(cityNames);
  }

  Future<String> getCityName(int cityid, int cityissite) async {
    int citytype = 0;
    // If cityissite is 1, then use through location[] to get the city. Otherwise, just get the city.
    if (cityissite != 0) {
      citytype = locations[cityid].type;
    } else {
      citytype = cityid;
    }
    switch (citytype) {
      case SITE_CITY_MOBILE:
        return "Mobile, AL";
      case SITE_CITY_ANCHORAGE:
        return "Anchorage, AK";
      case SITE_CITY_LITTLE_ROCK:
        return "Little Rock, AR";
      case SITE_CITY_PHOENIX:
        return "Phoenix, AZ";
      case SITE_CITY_LOS_ANGELES:
        return "Los Angeles, CA";
      case SITE_CITY_DENVER:
        return "Denver, CO";
      case SITE_CITY_NEW_HAVEN:
        return "New Haven, CT";
      case SITE_CITY_WILMINGTON:
        return "Wilmington, DE";
      case SITE_CITY_MIAMI:
        return "Maimi, FL";
      case SITE_CITY_ATLANTA:
        return "Atlanta, GA";
      case SITE_CITY_HONOLULU:
        return "Honolulu, HI";
      case SITE_CITY_BOISE:
        return "Boise, ID";
      case SITE_CITY_CHICAGO:
        return "Chicago, IL";
      case SITE_CITY_INDIANAPOLIS:
        return "Indianapolis, IN";
      case SITE_CITY_DES_MOINES:
        return "Des Moines, IA";
      case SITE_CITY_WICHITA:
        return "Witchita, KS";
      case SITE_CITY_LOUISVILLE:
        return "Kentucky, KY";
      case SITE_CITY_NEW_ORLEANS:
        return "New Orleans, LA";
      case SITE_CITY_AUGUSTA:
        return "Augusta, ME";
      case SITE_CITY_BALTIMORE:
        return "Baltimore, MD";
      case SITE_CITY_BOSTON:
        return "Boston, MA";
      case SITE_CITY_SAINT_LOUIS:
        return "Saint Louis, MO";
      case SITE_CITY_DETROIT:
        return "Detroit, MI";
      case SITE_CITY_MINNEAPOLIS:
        return "Minneapolis, MN";
      case SITE_CITY_JACKSON:
        return "Jackson, MS";
      case SITE_CITY_HELENA:
        return "Helena, MT";
      case SITE_CITY_LINCOLN:
        return "Lincoln, NE";
      case SITE_CITY_LAS_VEGAS:
        return "Las Vegas, NV";
      case SITE_CITY_CONCORD:
        return "Concord, NH";
      case SITE_CITY_ALBUQUERQUE:
        return "Albuquerque, NM";
      case SITE_CITY_NEW_YORK:
        return "New York City, NY";
      case SITE_CITY_CHARLOTTE:
        return "Charlotte, NC";
      case SITE_CITY_BISMARCK:
        return "Bismarck, ND";
      case SITE_CITY_CINCINNATI:
        return "Cincinnati, OH";
      case SITE_CITY_OKLAHOMA:
        return "Oklahoma City, OK";
      case SITE_CITY_PORTLAND:
        return "Portland, OR";
      case SITE_CITY_PHILADELPHIA:
        return "Philadelphia, PA";
      case SITE_CITY_PROVIDENCE:
        return "Providence, RI";
      case SITE_CITY_CHARLESTON:
        return "Charleston, SC";
      case SITE_CITY_SIOUX_FALLS:
        return "Sioux Falls, SD";
      case SITE_CITY_MEMPHIS:
        return "Memphis, TN";
      case SITE_CITY_HOUSTON:
        return "Houston, TX";
      case SITE_CITY_SALT_LAKE:
        return "Salt Lake City, UT";
      case SITE_CITY_BURLINGTON:
        return "Burlington, VT";
      case SITE_CITY_SEATTLE:
        return "Seattle, WA";
      case SITE_CITY_MORGANTOWN:
        return "Morgantown, WV";
      case SITE_CITY_MILWAUKEE:
        return "Milwaukee, WI";
      case SITE_CITY_CASPER:
        return "Casper, WY";
      case SITE_CITY_PAGO_PAGO:
        return "Pago Pago, AS";
      case SITE_CITY_DEDEDO:
        return "Dededo, GU";
      case SITE_CITY_SAIPAN:
        return "Saipan, MP";
      case SITE_CITY_SAN_JUAN:
        return "San Juan, PR";
      case SITE_CITY_CHARLOTTE_AMALIE:
        return "Charlotte Amalie, VI";
      case SITE_CITY_WASHINGTON_DC:
        return "Washington, DC";
      case SITE_CITY_NOCITY:
        return "Rural America";
      case -1:
        return localCityName.toString();
      default:
        addText("BadCityID:");
        addText(cityid);
        await readKey();
        endGame(1);
    }
  }

  String getLawFlag(int type) {
    switch (type) {
      case LAWFLAG_SEXUALTREASON:
        return "Sexual Treason";
      case LAWFLAG_TREASON:
        return "Treason";
      case LAWFLAG_SUPERHUMAN:
        return "Superhuman treason";
      case LAWFLAG_TERRORISM:
        return "Terrorism";
      case LAWFLAG_MURDER:
        return "Murder";
      case LAWFLAG_KIDNAPPING:
        return "Kidnapping";
      case LAWFLAG_BANKROBBERY:
        return "Bank robbery";
      case LAWFLAG_ARSON:
        return "Arson";
      case LAWFLAG_MAGIC:
        return "Witchcraft";
      case LAWFLAG_BURNFLAG:
        return laws[LAW_FLAGBURNING] == -2 ? "Flag Murder" : "Flag burning";
      case LAWFLAG_SPEECH:
        return "Harmful speech";
      case LAWFLAG_BROWNIES:
        return "Drug dealing";
      case LAWFLAG_ESCAPED:
        return "Escaping prison";
      case LAWFLAG_HELPESCAPE:
        return "Releasing prisoners";
      case LAWFLAG_JURY:
        return "Jury tampering";
      case LAWFLAG_RACKETEERING:
        return "Racketeering";
      case LAWFLAG_EXTORTION:
        return "Extortion";
      case LAWFLAG_ARMEDASSAULT:
        return "Armed assault";
      case LAWFLAG_ASSAULT:
        return "Assault";
      case LAWFLAG_CARTHEFT:
        return "Grand theft auto";
      case LAWFLAG_CCFRAUD:
        return "Credit card fraud";
      case LAWFLAG_THEFT:
        return "Theft";
      case LAWFLAG_PROSTITUTION:
        return "Prostitution";
      case LAWFLAG_ADULTERY:
        return "Adultery";
      case LAWFLAG_HOMOSEXUALITY:
        return "Homosexuality";
      case LAWFLAG_HIREILLEGAL:
        return laws[LAW_IMMIGRATION] < 1
            ? "Hiring illegal aliens"
            : "Hiring undocumented workers";
      case LAWFLAG_COMMERCE:
        return "Electronic sabotage";
      case LAWFLAG_INFORMATION:
        return "Hacking";
      case LAWFLAG_BURIAL:
        return "Unlawful burial";
      case LAWFLAG_BREAKING:
        return "Breaking and entering";
      case LAWFLAG_VANDALISM:
        return "Vandalism";
      case LAWFLAG_RESIST:
        return "Resisting arrest";
      case LAWFLAG_DISTURBANCE:
        return "Disturbing the peace";
      case LAWFLAG_PUBLICNUDITY:
        return "Public nudity";
      case LAWFLAG_ATHLETICS:
        return "Athletic indecency";
      case LAWFLAG_LOITERING:
        return "Loitering";
      default:
        return "Finding bugs";
    }
  }

  // shortname defaults to false
  String getMonth(int month, bool shortname) {
    switch (month) {
      case 1:
        return shortname ? "Jan." : "January";
      case 2:
        return shortname ? "Feb." : "February";
      case 3:
        return shortname ? "Mar." : "March";
      case 4:
        return shortname ? "Apr." : "April";
      case 5:
        return "May";
      case 6:
        return "June";
      case 7:
        return "July";
      case 8:
        return shortname ? "Aug." : "August";
      case 9:
        return shortname ? "Sep." : "September";
      case 10:
        return shortname ? "Oct." : "October";
      case 11:
        return shortname ? "Nov." : "November";
      case 12:
        return shortname ? "Dec." : "December";
      default:
        return shortname ? "Bug." : "Bugtober";
    }
  }

  String getAlign(int alignment, bool capitalize) {
    switch (alignment) {
      case ALIGN_ARCHCONSERVATIVE:
        return "Arch-Conservative";
      case ALIGN_CONSERVATIVE:
        return "Conservative";
      case ALIGN_MODERATE:
        return capitalize ? "Moderate" : "moderate";
      case ALIGN_LIBERAL:
        return "Liberal";
      case ALIGN_ELITELIBERAL:
        return "Elite Liberal";
      case ALIGN_STALINIST:
        return "Stalinist";
      default:
        return "Buggy";
    }
  }

  String amerindianName(bool shortname) {
    switch (laws[LAW_AMERINDIANS]) {
      case -2:
        return "Injun";
      case -1:
        return "Indian";
      case 0:
        return "Amerindian";
      case 1:
        return shortname ? "Native" : "Native American";
      case 2:
        return shortname ? "Native" : "Native American";
      default:
        return shortname ? "Bug" : "Native Bug";
    }
  }

  String getLocationTypeName(int locationtype) {
    final localString = FixedText(100);
    switch (locationtype) {
      case SITE_RESIDENTIAL_SHELTER:
        return "Homeless Shelter";
      case SITE_RESIDENTIAL_TENEMENT:
        return "Tenement";
      case SITE_RESIDENTIAL_APARTMENT:
        return "University Apartment";
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        return "Upscale Apartment";
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return "Fallout Shelter";
      case SITE_LABORATORY_COSMETICS:
        return "Cosmetics Laboratory";
      case SITE_LABORATORY_GENETIC:
        return "Genetics Laboratory";
      case SITE_GOVERNMENT_POLICESTATION:
        return "Police Station";
      case SITE_GOVERNMENT_COURTHOUSE:
        return "Courthouse";
      case SITE_GOVERNMENT_PRISON:
        return "Prison";
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        return "Intelligence Headquarters";
      case SITE_GOVERNMENT_FIRESTATION:
        return "Fire Station";
      case SITE_INDUSTRY_SWEATSHOP:
        return "Sweatshop";
      case SITE_INDUSTRY_POLLUTER:
        return "Factory";
      case SITE_INDUSTRY_NUCLEAR:
        return "Nuclear Power Plant";
      case SITE_INDUSTRY_WAREHOUSE:
        return "Upgradeable Warehouse";
      case SITE_CORPORATE_HEADQUARTERS:
        return "Corporate Headquarters";
      case SITE_CORPORATE_HOUSE:
        return "CEO House";
      case SITE_MEDIA_AMRADIO:
        return "AM Radio Station";
      case SITE_MEDIA_CABLENEWS:
        return "Cable News Station";
      case SITE_BUSINESS_CRACKHOUSE:
        return "Crackhouse";
      case SITE_BUSINESS_JUICEBAR:
        return "Juice Bar";
      case SITE_BUSINESS_CIGARBAR:
        return "Strip Club";
      case SITE_BUSINESS_LATTESTAND:
        return "Latte Stand";
      case SITE_BUSINESS_VEGANCOOP:
        return "Vegan Co-op";
      case SITE_BUSINESS_INTERNETCAFE:
        return "Internet Caf\u008e";
      case SITE_BUSINESS_BARANDGRILL:
        return "Desert Eagle Bar & Grill";
      case SITE_OUTDOOR_PUBLICPARK:
        return "Public Park";
      case SITE_OUTDOOR_BUNKER:
        return "Robert E. Lee Bunker";
      case SITE_GOVERNMENT_ARMYBASE:
        return "Army Base";
      case SITE_BUSINESS_BANK:
        return "Bank";
      case SITE_GOVERNMENT_LIBERAL_PARTY_HQ:
        return "Liberal Party Headquarters";
      case SITE_GOVERNMENT_WHITE_HOUSE:
        return "White House";
      case SITE_LABORATORY_SUPERHERO:
        return "Superhero Base";
      case SITE_RESIDENTIAL_RESERVATION:
        localString.setText(amerindianName(false));
        localString.setText(formatText("%s Reservation", [localString]));
        return localString.toString();
      case SITE_RESIDENTIAL_MAFIA:
        return "Mafia Don's Mansion";
      case SITE_RESIDENTIAL_TERRAVITAE:
        return "Terra Vitae House";
      case SITE_BUSINESS_CHURCH:
        return "Church";
      case SITE_BUSINESS_TERRAVITAE:
        return "Terra Vitae Office";
      case SITE_OUTDOOR_PLAZA:
        return "Plaza";
      case SITE_OUTDOOR_WILDERNESS:
        return "Wilderness";
      case SITE_EVIL_SUPERVILLAIN:
        return "Supervillain Lair";
      case SITE_MEDIA_MOVIES:
        return "Movie Studio";
      default:
        localString.setText(
          formatText("Software Bug Petting Zoo district %d", [locationtype]),
        );
        return localString.toString();
    }
  }

  String getGenre(int genrenumber) {
    switch (genrenumber) {
      case GENRE_ACTION:
        return "Action";
      case GENRE_ADVENTURE:
        return "Adventure";
      case GENRE_COMEDY:
        return "Comedy";
      case GENRE_DISASTER:
        return "Disaster";
      case GENRE_DRAMA:
        return "Drama";
      case GENRE_FANTASY:
        return "Fantasy";
      case GENRE_HORROR:
        return "Horror";
      case GENRE_MARTIALARTS:
        return "Martial Arts";
      case GENRE_MONSTER:
        return "Monster";
      case GENRE_MYSTERY:
        return "Mystery";
      case GENRE_NOIR:
        return "Film Noir";
      case GENRE_PORNOGRAPHY:
        return "Pornography";
      case GENRE_ROMANCE:
        return "Romance";
      case GENRE_SCIFI:
        return "Science Fiction";
      case GENRE_SPACEOPERA:
        return "Space Opera";
      case GENRE_SPY:
        return "Spy Thriller";
      case GENRE_SUPERHERO:
        return "Superhero";
      case GENRE_WAR:
        return "War";
      case GENRE_WESTERN:
        return "Western";
      default:
        return "B Movie ('B' is for 'Bug')";
    }
  }

  String getClassName(int activitytype) {
    switch (activitytype) {
      case ACTIVITY_STUDY_DEBATING:
        return "Public Policy";
      case ACTIVITY_STUDY_BUSINESS:
        return "Economics";
      case ACTIVITY_STUDY_PSYCHOLOGY:
        return "Psychology";
      case ACTIVITY_STUDY_LAW:
        return "Criminal Law";
      case ACTIVITY_STUDY_SCIENCE:
        return "Physics";
      case ACTIVITY_STUDY_DRIVING:
        return "Drivers' Ed.";
      case ACTIVITY_STUDY_FIRST_AID:
        return "Medicine";
      case ACTIVITY_STUDY_ART:
        return "Painting";
      case ACTIVITY_STUDY_DISGUISE:
        return "Theatre";
      case ACTIVITY_STUDY_MARTIAL_ARTS:
        return "Kung Fu";
      case ACTIVITY_STUDY_GYMNASTICS:
        return "Gymnastics";
      case ACTIVITY_STUDY_WRITING:
        return "Writing";
      case ACTIVITY_STUDY_TEACHING:
        return "Education";
      case ACTIVITY_STUDY_MUSIC:
        return "Music";
      case ACTIVITY_STUDY_LOCKSMITHING:
        return "Locksmithing";
      case ACTIVITY_STUDY_COMPSCI:
        return "Computer Science";
      case ACTIVITY_STUDY_FENCING:
        return "Fencing";
      case ACTIVITY_STUDY_WEAVING:
        return "Weaving";
      case ACTIVITY_STUDY_RELIGION:
        return "Comparative Religion";
      case ACTIVITY_STUDY_MAGIC:
        return "Magic";
      default:
        return "Reporting Bugs to the Dev Team";
    }
  }
}
