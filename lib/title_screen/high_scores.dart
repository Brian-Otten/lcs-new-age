import 'dart:convert';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/time.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int scoreVersion = 1;

class HighScores {
  HighScores({
    this.universalRecruits = 0,
    this.universalMartyrs = 0,
    this.universalKills = 0,
    this.universalKidnappings = 0,
    this.universalFunds = 0,
    this.universalSpent = 0,
    this.universalFlagBuys = 0,
    this.universalFlagBurns = 0,
    this.universalLosses = 0,
    this.universalVictories = 0,
  });
  HighScores.fromJson(Map<String, dynamic> json) {
    int count(String key) {
      final value = json[key] ?? 0;
      if (value is int) return value;
      _recovered = true;
      return 0;
    }

    universalRecruits = count('universalRecruits');
    universalMartyrs = count('universalMartyrs');
    universalKills = count('universalKills');
    universalKidnappings = count('universalKidnappings');
    universalFunds = count('universalFunds');
    universalSpent = count('universalSpent');
    universalFlagBuys = count('universalFlagBuys');
    universalFlagBurns = count('universalFlagBurns');
    universalLosses = count('universalLosses');
    universalVictories = count('universalVictories');

    final entries = json['highScores'] ?? const [];
    if (entries is! List) {
      _recovered = true;
      return;
    }
    for (final entry in entries) {
      if (entry is! Map<String, dynamic>) {
        _recovered = true;
        continue;
      }
      try {
        final score = HighScore.fromJson(entry);
        if (score.month >= 1 && score.month <= 12) {
          scoreList.add(score);
        } else {
          _recovered = true;
        }
      } on RangeError {
        // A saved ending index may be out of range.
        _recovered = true;
      } on TypeError {
        _recovered = true;
      }
    }
  }

  factory HighScores.read(SharedPreferences prefs) {
    if (prefs.get('scoreVersion') != scoreVersion) return HighScores();
    final raw = prefs.get('score');
    if (raw is! String || raw.isEmpty) return HighScores();
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) return HighScores.fromJson(json);
    } on FormatException {
      // A broken score file must not prevent the title screen from loading.
    }
    return HighScores().._recovered = true;
  }

  bool _recovered = false;

  Future<void> write(SharedPreferences prefs) async {
    final version = prefs.get('scoreVersion');
    if (version is int && version > scoreVersion) return;
    // Keep the original data before the next completed campaign replaces it.
    final previous = prefs.get('score');
    if (_recovered && previous is String) {
      if (!await prefs.setString('scoreBackup', previous)) return;
    }
    await prefs.setInt('scoreVersion', scoreVersion);
    await prefs.setString('score', jsonEncode(toJson()));
    _recovered = false;
  }

  Map<String, dynamic> toJson() => {
    'highScores': scoreList.map((e) => e.toJson()).toList(),
    'universalRecruits': universalRecruits,
    'universalMartyrs': universalMartyrs,
    'universalKills': universalKills,
    'universalKidnappings': universalKidnappings,
    'universalFunds': universalFunds,
    'universalSpent': universalSpent,
    'universalFlagBuys': universalFlagBuys,
    'universalFlagBurns': universalFlagBurns,
    'universalLosses': universalLosses,
    'universalVictories': universalVictories,
  };
  List<HighScore> scoreList = [];
  int universalRecruits = 0;
  int universalMartyrs = 0;
  int universalKills = 0;
  int universalKidnappings = 0;
  int universalFunds = 0;
  int universalSpent = 0;
  int universalFlagBuys = 0;
  int universalFlagBurns = 0;
  int universalLosses = 0;
  int universalVictories = 0;

  void addCampaign(GameState state) {
    universalRecruits += state.stats.recruits;
    universalMartyrs += state.stats.martyrs;
    universalKills += state.stats.kills;
    universalKidnappings += state.stats.kidnappings;
    universalFunds += state.ledger.totalIncome;
    universalSpent += state.ledger.totalExpense;
    universalFlagBuys += state.stats.flagsBought;
    universalFlagBurns += state.stats.flagsBurned;
  }

  void retainBestScores() {
    const limit = 5;
    scoreList.sort((a, b) => a.compareTo(b));
    if (scoreList.length > limit) {
      scoreList.removeRange(limit, scoreList.length);
    }
  }

  Iterable<HighScore> get wins =>
      scoreList.where((e) => e.endType == Ending.victory);
}

class HighScore {
  HighScore({
    required this.slogan,
    required this.month,
    required this.year,
    required this.statRecruits,
    required this.statMartyrs,
    required this.statKills,
    required this.statKidnappings,
    required this.statFunds,
    required this.statSpent,
    required this.statBuys,
    required this.statBurns,
    required this.endType,
  });
  HighScore.fromJson(Map<String, dynamic> json)
    : slogan = json['slogan'] ?? "",
      month = json['month'] ?? 0,
      year = json['year'] ?? 2023,
      statRecruits = json['statRecruits'] ?? 0,
      statMartyrs = json['statMartyrs'] ?? 0,
      statKills = json['statKills'] ?? 0,
      statKidnappings = json['statKidnappings'] ?? 0,
      statFunds = json['statFunds'] ?? 0,
      statSpent = json['statSpent'] ?? 0,
      statBuys = json['statBuys'] ?? 0,
      statBurns = json['statBurns'] ?? 0,
      endType = Ending.values[json['endType']];
  Map<String, dynamic> toJson() => {
    'slogan': slogan,
    'month': month,
    'year': year,
    'statRecruits': statRecruits,
    'statMartyrs': statMartyrs,
    'statKills': statKills,
    'statKidnappings': statKidnappings,
    'statFunds': statFunds,
    'statSpent': statSpent,
    'statBuys': statBuys,
    'statBurns': statBurns,
    'endType': endType.index,
  };
  String slogan;
  int month;
  int year;
  int statRecruits;
  int statMartyrs;
  int statKills;
  int statKidnappings;
  int statFunds;
  int statSpent;
  int statBuys;
  int statBurns;
  Ending endType;

  int compareTo(HighScore other) {
    if (endType == Ending.victory && other.endType != Ending.victory) {
      return -1;
    } else if (endType != Ending.victory && other.endType == Ending.victory) {
      return 1;
    } else if (endType == Ending.victory && other.endType == Ending.victory) {
      final byYear = year.compareTo(other.year);
      return byYear != 0 ? byYear : month.compareTo(other.month);
    } else {
      return other.score.compareTo(score);
    }
  }

  int get daysSince2000 =>
      DateTime(year, month, 1).difference(DateTime(2000, 1, 1)).inDays;
  int get score =>
      statRecruits * 1000 +
      statKills * 50 +
      statKidnappings * 50 +
      statFunds +
      statSpent;
}

Future<void> viewHighScores([HighScore? yourScore]) async {
  final highScores = await loadHighScores();
  if (highScores.scoreList.isEmpty) return;
  drawHighScores(highScores, yourScore);
  await getKey();
}

void drawHighScores(HighScores highScores, [HighScore? yourScore]) {
  // Scores are reloaded from storage before drawing. Matching by points
  // and month alone could also highlight other campaigns.
  var pending = yourScore?.toJson();

  erase();
  mvaddstrc(0, 0, white, "The Liberal ELITE");

  int y = 2;
  for (HighScore s in highScores.scoreList) {
    final current = pending != null && mapEquals(pending, s.toJson());
    if (current) pending = null;
    final won = s.endType == Ending.victory;
    setColor(won ? (current ? lightGreen : green) : red);
    mvaddstr(y, 0, s.slogan);
    setColor(current ? (won ? lightGreen : darkRed) : lightGray);
    move(y + 1, 0);
    switch (s.endType) {
      case Ending.victory:
        addstr("The Liberal Crime Squad liberalized the country in ");
      case Ending.policeSiege:
        addstr("The Liberal Crime Squad was brought to justice in ");
      case Ending.ciaSiege:
        addstr("The Liberal Crime Squad was blotted out in ");
      case Ending.hicksSiege:
        addstr("The Liberal Crime Squad was mobbed in ");
      case Ending.corporateSiege:
        addstr("The Liberal Crime Squad was downsized in ");
      case Ending.medicalSiege:
        addstr("The Liberal Crime Squad was billed to death in ");
      case Ending.dead:
        addstr("The Liberal Crime Squad was KIA in ");
      case Ending.reaganified:
        addstr("The country was Reaganified in ");
      case Ending.prison:
        addstr("The Liberal Crime Squad died in prison in ");
      case Ending.executed:
        addstr("The Liberal Crime Squad was executed in ");
      case Ending.dating:
        addstr("The Liberal Crime Squad was on vacation in ");
      case Ending.hiding:
        addstr("The Liberal Crime Squad was in permanent hiding in ");
      case Ending.disbandLoss:
        addstr("The Liberal Crime Squad was hunted down in ");
      case Ending.dispersed:
        addstr("The Liberal Crime Squad was scattered in ");
      case Ending.ccsSiege:
        addstr("The Liberal Crime Squad was out-Crime Squadded in ");
      case Ending.unspecified:
        addstr("The Liberal Crime Squad was defeated in ");
    }
    addstr("${getMonth(s.month)} ${s.year}.");
    mvaddstr(y + 2, 0, "Recruits: ${s.statRecruits}");
    mvaddstr(y + 3, 0, "Martyrs: ${s.statMartyrs}");
    mvaddstr(y + 2, 20, "Kills: ${s.statKills}");
    mvaddstr(y + 3, 20, "Kidnappings: ${s.statKidnappings}");
    mvaddstr(y + 2, 40, "\$ Taxed: ${s.statFunds}");
    mvaddstr(y + 3, 40, "\$ Spent: ${s.statSpent}");
    mvaddstr(y + 2, 60, "Flags Bought: ${s.statBuys}");
    mvaddstr(y + 3, 60, "Flags Burned: ${s.statBurns}");
    y += 4;
  }

  setColor(lightGreen);

  //UNIVERSAL STATS
  mvaddstr(22, 0, "Universal Liberal Statistics:");
  mvaddstr(23, 0, "Recruits: ${highScores.universalRecruits}");
  mvaddstr(24, 0, "Martyrs: ${highScores.universalMartyrs}");
  mvaddstr(23, 20, "Kills: ${highScores.universalKills}");
  mvaddstr(24, 20, "Kidnappings: ${highScores.universalKidnappings}");
  mvaddstr(23, 40, "\$ Taxed: ${highScores.universalFunds}");
  mvaddstr(24, 40, "\$ Spent: ${highScores.universalSpent}");
  mvaddstr(23, 60, "Flags Bought: ${highScores.universalFlagBuys}");
  mvaddstr(24, 60, "Flags Burned: ${highScores.universalFlagBurns}");
}

/* loads the high scores file */
Future<HighScores> loadHighScores({List<SaveFile>? savedGames}) async {
  final prefs = await SharedPreferences.getInstance();
  final highScores = HighScores.read(prefs);

  // Load high scores from saved games
  final saveFiles = savedGames ?? await loadGameList();
  for (final saveFile in saveFiles) {
    final state = saveFile.gameState;
    if (state != null && saveFile.hasMatchingId) highScores.addCampaign(state);
  }
  highScores.retainBestScores();

  return highScores;
}

Future<HighScore> saveHighScore(Ending ending) async {
  // Active saves contribute to displayed totals only. At game over even
  // this campaign's last autosave is still on disk.
  final highScores = await loadHighScores(savedGames: const []);

  highScores.addCampaign(gameState);
  if (ending == Ending.victory) {
    highScores.universalVictories++;
  } else {
    highScores.universalLosses++;
  }

  //PLACE THIS HIGH SCORE BY DATE IF NECESSARY
  HighScore yourScore = HighScore(
    slogan: slogan,
    month: month,
    year: year,
    statRecruits: stats.recruits,
    statMartyrs: stats.martyrs,
    statKills: stats.kills,
    statKidnappings: stats.kidnappings,
    statFunds: ledger.totalIncome,
    statSpent: ledger.totalExpense,
    statBuys: stats.flagsBought,
    statBurns: stats.flagsBurned,
    endType: ending,
  );
  highScores.scoreList.add(yourScore);
  highScores.retainBestScores();

  //SAVE THE STATS
  final prefs = await SharedPreferences.getInstance();
  await highScores.write(prefs);

  return yourScore;
}
