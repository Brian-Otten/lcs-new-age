// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class Ledger {
  Ledger() {
    funds = 7;
    for (int i = 0; i < INCOMETYPENUM; i++) {
      income[i] = 0;
      dailyIncome[i] = 0;
    }
    for (int e = 0; e < EXPENSETYPENUM; e++) {
      expense[e] = 0;
      dailyExpense[e] = 0;
    }
  }

  int funds = 0;
  List<int> income = List<int>.filled(14, 0);
  List<int> expense = List<int>.filled(16, 0);
  int totalIncome = 0;
  int totalExpense = 0;
  List<int> dailyIncome = List<int>.filled(14, 0);
  List<int> dailyExpense = List<int>.filled(16, 0);

  int getFunds() {
    return funds;
  }

  void forceFunds(int amount) {
    funds = amount;
  }

  void addFunds(int amount, int incometype) {
    funds += amount;
    income[incometype] += amount;
    dailyIncome[incometype] += amount;
    totalIncome += amount;
  }

  void subtractFunds(int amount, int expensetype) {
    funds -= amount;
    expense[expensetype] += amount;
    dailyExpense[expensetype] += amount;
    totalExpense += amount;
  }

  void resetMonthlyAmounts() {
    for (int i = 0; i < INCOMETYPENUM; i++) {
      income[i] = 0;
    }
    for (int e = 0; e < EXPENSETYPENUM; e++) {
      expense[e] = 0;
    }
  }

  void resetDailyAmounts() {
    for (int i = 0; i < INCOMETYPENUM; i++) {
      dailyIncome[i] = 0;
    }
    for (int e = 0; e < EXPENSETYPENUM; e++) {
      dailyExpense[e] = 0;
    }
  }
}

class Interval {
  Interval(this.game);

  Interval.range(this.game, int low, int high) {
    min = low;
    max = high;
  }

  Interval.single(this.game, int value) {
    min = value;
    max = value;
  }

  Interval.copy(this.game, Interval other) {
    min = other.min;
    max = other.max;
  }

  final TerraSimulation game;
  int min = 0;
  int max = 0;

  void setInterval(int low, int high) {
    min = low;
    max = high;
  }

  int roll() {
    return game.rng.draw(max - min + 1) + min;
  }

  // Checks if a string is a number. Assumes non-numeric characters other
  // than dashes have already been checked for.
  bool valid(String v) {
    return v.isNotEmpty &&
        (v.length != 1 || v.codeUnitAt(0) != Key.minus) &&
        v.indexOf(String.fromCharCode(Key.minus), 1) == -1;
  }

  // Sets the interval according to a string that is either a number or two
  // number separated by a dash. Returns false and does not change the
  // interval if the given string is not a valid interval.
  bool parseInterval(String interval) {
    if (interval.isEmpty || RegExp(r'[^0-9-]').hasMatch(interval)) {
      return false;
    }
    final dashpos = interval.indexOf(String.fromCharCode(Key.minus), 1);
    if (dashpos == -1) {
      if (!valid(interval)) {
        return false;
      }
      max = min = parseInt(interval);
    } else {
      final smin = textSlice(interval, 0, dashpos);
      final smax = interval.substring(dashpos + 1);
      if (!valid(smin) || !valid(smax)) {
        return false;
      }
      final tmin = parseInt(smin);
      final tmax = parseInt(smax);
      if (tmin > tmax) {
        return false;
      }
      min = tmin;
      max = tmax;
    }
    return true;
  }
}

class Chase {
  int location = 0;
  List<Vehicle> friendcar = <Vehicle>[];
  List<Vehicle> enemycar = <Vehicle>[];
  int canpullover = 0;

  void clean() {
    enemycar.clear();
    friendcar.clear();
  }
}

class Squad {
  FixedText name = FixedText(40);
  List<Creature?> squad = List<Creature?>.filled(6, null);
  Activity activity = Activity()..type = ACTIVITY_NONE;
  int id = -1;
  List<Item> loot = <Item>[];
  int stance = SQUADSTANCE_STANDARD;

  /// Preserve the order of the survivors and the six slots in the save file.
  /// The character may already be assigned to a temporary chase squad.
  void removeMember(Creature member) {
    final index = squad.indexOf(member);
    if (index < 0) return;
    for (var i = index; i < squad.length - 1; i++) {
      squad[i] = squad[i + 1];
    }
    squad.last = null;
  }
}

class DatingSession {
  DatingSession();

  int macId = 0;
  List<Creature> date = <Creature>[];
  int timeleft = 0;
  int city = 0;
}

class Recruitment {
  Recruitment(this.game) {
    // Has heard of the LCS
    if (game.rng.draw(100) < game.attitude[VIEW_LIBERALCRIMESQUAD]) {
      // Likes the LCS
      if (game.rng.draw(100) < game.attitude[VIEW_LIBERALCRIMESQUADPOS]) {
        eagerness1 = 3;
      } else {
        eagerness1 = 0;
      }
    } else {
      eagerness1 = 2;
    }
  }

  final TerraSimulation game;
  int recruiterId = 0;
  Creature? recruit;
  int timeleft = 0;
  int level = 0;
  int eagerness1 = 0;
  int task = 0;

  int eagerness() {
    int eagernessTemp = eagerness1;
    // Moderates are decidedly less interested
    if (recruit!.align == 0) {
      eagernessTemp -= 2;
    }
    // Conservatives are extremely uninterested
    if (recruit!.align == -1) {
      eagernessTemp -= 4;
    }
    return eagernessTemp;
  }
}

class NewsStory {
  // A story can be saved before the paper assigns its priority and pages.
  // Initialize fields that only some kinds of stories fill in.
  int type = 0;
  int view = 0;
  int claimed = 1;
  int politicsLevel = 0;
  int violenceLevel = 0;
  int godeeplong = 0;
  Creature? cr;
  int deathType = 0;
  int leadersex = 0;
  FixedText leaderName = FixedText(100);
  FixedText attackerArmyName = FixedText(100);
  FixedText defenderArmyName = FixedText(100);
  List<int> crime = <int>[];
  int loc = -1;
  int priority = 0;
  int page = 0;
  int guardianpage = 0;
  int positive = 0;
  int siegetype = 0;
}

class HighScore {
  HighScore();
  HighScore.copy(HighScore other) {
    valid = other.valid;
    endtype = other.endtype;
    slogan = other.slogan.copy();
    month = other.month;
    year = other.year;
    statRecruits = other.statRecruits;
    statKidnappings = other.statKidnappings;
    statDead = other.statDead;
    statKills = other.statKills;
    statFunds = other.statFunds;
    statSpent = other.statSpent;
    statBuys = other.statBuys;
    statBurns = other.statBurns;
  }

  int valid = 0;
  int endtype = 0;
  FixedText slogan = FixedText(80);
  int month = 0;
  int year = 0;
  int statRecruits = 0;
  int statKidnappings = 0;
  int statDead = 0;
  int statKills = 0;
  int statFunds = 0;
  int statSpent = 0;
  int statBuys = 0;
  int statBurns = 0;
}

class Movie {
  // Basic movie parameters
  int identifier = 0;
  int releasestage = 0;
  int genre = 0;
  int protagonistview = 0;
  int antagonistview = 0;
  // Movie alignment influences
  int initialpublicopinion = 0;
  int inspirationalignment = 0;
  int liberalscriptediting = 0;
  // Movie details
  int directorid = 0;
  int leadid = 0;
  int budget = 0;
  // Movie impact levels
  int impactalignment = 0;
  int impactquality = 0;
  FixedText originDescription = FixedText(200);
}

class MovieCharacter {
  FixedText name = FixedText(40);
  int alignment = 0;
  int issue = 0;
  int gender = 0;
  int alive = 0;
  int preferredrole = 0;
  int genre = 0;
  int lover = 0;
}

class Lobby {
  FixedText lobbyName = FixedText(40);
  List<int> lobbyCreatures = List<int>.filled(134, 0);
  List<int> lobbyLocations = List<int>.filled(111, 0);
  List<int> lobbyLaws = List<int>.filled(27, 0);
  int spectrum = 0;
  int alignmentMaxLiberal = 0;
  int alignmentMaxConservative = 0;
  int alignmentCurrent = 0;
  int influence = 0;
}

class ArmyLobbyUse {
  ArmyLobbyUse([int id = 0, int sign = 0]) {
    lobbyid = id;
    direction = sign;
  }
  ArmyLobbyUse.copy(ArmyLobbyUse other) {
    lobbyid = other.lobbyid;
    direction = other.direction;
  }

  int lobbyid = 0;
  int direction = 0;
}

class RevolutionaryArmy {
  FixedText name = FixedText(40);
  List<int> laws = List<int>.filled(27, 0);
  List<int> creatures = List<int>.filled(134, 0);
  List<int> movieViews = List<int>.filled(38, 0);
  List<int> missionSkills = List<int>.filled(34, 0);
  List<ArmyLobbyUse> lobbies = <ArmyLobbyUse>[];
  int lcsAlignment = 0;
  int ccsAlignment = 0;
  int churchAlignment = 0;
  int ciaAlignment = 0;
  int corpAlignment = 0;
  int firemenAlignment = 0;
  int gangAlignment = 0;
  int amradioAlignment = 0;
  int cablenewsAlignment = 0;
  int icaAlignment = 0;
  int mafiaAlignment = 0;
  int policeAlignment = 0;
  int deathsquadAlignment = 0;
  int superheroAlignment = 0;
  int supercrookAlignment = 0;
  int supervillainAlignment = 0;
  int sportsteamAlignment = 0;
  int tvAlignment = 0;
  int murdererAlignment = 0;
  int strength = 0;
  int mapcoverage = 0;
}

extension CommonRosterRules on TerraSimulation {
  bool sortName(Creature? first, Creature? second) {
    return first!.name.toString().compareTo(second!.name.toString()) < 0;
  }
}
