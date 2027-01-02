import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/dice.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/arrest.dart';
import 'package:lcs_new_age/daily/activities/fundraising_rules.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Future<void> doActivitySolicitDonations(List<Creature> solicit) async {
  for (Creature solicitor in solicit) {
    if (await checkForArrest(solicitor, "soliciting donations")) continue;
    _backgroundInfluenceCheck(solicitor, ActivityType.donations);
    _earnMoney(solicitor, Income.donations, estimateDonationsIncome(solicitor));
  }
}

Future<void> doActivitySellTshirts(List<Creature> tshirts) async {
  for (Creature seller in tshirts) {
    if (await checkForArrest(seller, "selling shirts")) continue;
    _backgroundInfluenceCheck(seller, ActivityType.sellTshirts);
    _earnMoney(seller, Income.tshirts, estimateTshirtIncome(seller));
  }
}

Future<void> doActivitySellArt(List<Creature> art) async {
  for (Creature artist in art) {
    if (await checkForArrest(artist, "selling art")) continue;
    _backgroundInfluenceCheck(artist, ActivityType.sellArt);
    _earnMoney(artist, Income.artSales, estimateArtIncome(artist));
  }
}

Future<void> doActivitySellMusic(List<Creature> music) async {
  for (Creature musician in music) {
    if (await checkForArrest(musician, "playing music")) continue;
    _backgroundInfluenceCheck(musician, ActivityType.sellMusic);
    _earnMoney(musician, Income.busking, estimateMusicIncome(musician));
  }
}

Future<void> doActivitySellBrownies(List<Creature> brownies) async {
  for (Creature baker in brownies) {
    //Check for police search
    if (laws[Law.drugs]! <= DeepAlignment.moderate) {
      bool busted = gameState.rules.chance(
        Rule.brownieCheckDays,
        factor: laws[Law.drugs]!.index + 1,
      );
      if (busted &&
          !baker.skillCheck(
            Skill.streetSmarts,
            gameState.rules[Rule.streetAvoidance],
          )) {
        sitestory = NewsStory.prepare(NewsStories.arrestGoneWrong);
        criminalize(baker, Crime.drugDistribution);
        await attemptArrest(baker, "selling brownies");
        continue;
      }
    }

    _backgroundInfluenceCheck(baker, ActivityType.sellDrugs);
    _earnMoney(baker, Income.brownies, estimateBrownieIncome(baker));
  }
}

Future<void> doActivityProstitution(List<Creature> prostitutes) async {
  for (Creature prostitute in prostitutes) {
    if (!gameState.rules.chance(Rule.clientDays)) continue;
    final fundgain =
        estimateProstitutionIncome(prostitute) *
        gameState.rules[Rule.clientDays];

    if (gameState.rules.chance(Rule.stingClients)) {
      // Police sting!
      // Street Smarts to avoid
      if (prostitute.skillCheck(
        Skill.streetSmarts,
        gameState.rules[Rule.streetAvoidance],
      )) {
        await activityNotice(
          "${prostitute.name} avoided getting caught a prostitution sting.",
        );
        prostitute.train(Skill.streetSmarts, gameState.rules[Rule.stingXp]);
      } else {
        await showMessage(
          "${prostitute.name} has been arrested in a prostitution sting!",
        );
        prostitute.squad = null;
        prostitute.carId = null;
        prostitute.location = findSiteInSameCity(
          prostitute.base!.city,
          SiteType.policeStation,
        );
        prostitute.dropWeaponAndAmmo();
        prostitute.activity = Activity.none();
        criminalize(prostitute, Crime.prostitution);
      }
    } else {
      // Regular business
      _backgroundInfluenceCheck(prostitute, ActivityType.prostitution);
      ledger.addFunds(fundgain, Income.prostitution);
      prostitute.income = fundgain;
    }
  }
}

void _backgroundInfluenceCheck(Creature c, ActivityType activity) {
  final skill = fundraisers[activity]!.influence;
  if (skill != null &&
      c.skillCheck(skill, gameState.rules[Rule.influenceCheck])) {
    politics.addBackgroundInfluence(
      View.issues.random,
      gameState.rules[Rule.influencePoints],
    );
  }
}

void _earnMoney(Creature c, Income incomeType, int money) {
  c.income += money;
  ledger.addFunds(money, incomeType);
}

int _roll(Creature c, List<Skill> skills, {bool estimate = false}) {
  if (estimate) {
    // For estimation, use average skill values and average dice roll (7)
    return (skills.map((skill) => c.skill(skill)).reduce((a, b) => a + b) /
                skills.length)
            .round() +
        7;
  }
  return (skills
                  .map((skill) {
                    c.train(skill, gameState.rules[Rule.fundraisingXp]);
                    return c.skill(skill);
                  })
                  .reduce((a, b) => a + b) /
              skills.length)
          .round() +
      Dice.r2d6.roll();
}

int _income(Creature c, ActivityType type, bool estimate) {
  final job = fundraisers[type]!;
  final performance = _roll(c, job.skills, estimate: estimate);
  final rules = gameState.rules;
  final factor = job.factor(c);
  final adjusted = performance * factor;
  switch (type) {
    case ActivityType.donations:
      return rules.scale(Rule.donationIncomePercent, adjusted);
    case ActivityType.sellDrugs:
      return rules.scale(Rule.brownieIncomePercent, adjusted);
    case ActivityType.prostitution:
      // The assignment screen shows the daily average, including idle days.
      final average = (4 * performance + 1) * factor / rules[Rule.clientDays];
      return rules.scale(Rule.sexWorkIncomePercent, average);
    default:
      final individual = switch (type) {
        ActivityType.sellTshirts => Rule.clothingIncomePercent,
        ActivityType.sellArt => Rule.artIncomePercent,
        ActivityType.sellMusic => Rule.musicIncomePercent,
        _ => throw ArgumentError.value(type, 'type'),
      };
      return rules.scale(
        Rule.artsIncomePercent,
        adjusted * (rules[individual] / 100),
      );
  }
}

int estimateDonationsIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.donations, estimate);

int estimateTshirtIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.sellTshirts, estimate);

int estimateArtIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.sellArt, estimate);

int estimateMusicIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.sellMusic, estimate);

int estimateBrownieIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.sellDrugs, estimate);

int estimateProstitutionIncome(Creature c, {bool estimate = false}) =>
    _income(c, ActivityType.prostitution, estimate);
