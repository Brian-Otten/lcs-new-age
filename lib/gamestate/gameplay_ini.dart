import 'dart:convert';

import 'package:lcs_new_age/gamestate/game_rules.dart';

/// Keep the in-game list explicit. New balance rules go into gameplay.ini
/// automatically, without adding another control to campaign setup.
enum CampaignSection {
  start('Starting conditions', [
    Rule.startingCash,
    Rule.startingDebt,
    Rule.startingRations,
    Rule.startingFame,
    Rule.startingApproval,
  ]),
  founder('Founder attributes', [
    Rule.founderHeart,
    Rule.founderWisdom,
    Rule.founderIntelligence,
    Rule.founderAgility,
    Rule.founderStrength,
    Rule.founderCharisma,
  ]),
  growth('Growth and economy', [
    Rule.skillXpPercent,
    Rule.recruitBonus,
    Rule.baseHealing,
    Rule.shopPricePercent,
    Rule.rentPercent,
    Rule.hospitalBillPercent,
    Rule.attributeSkillXp,
    Rule.raidSkillUps,
  ]),
  difficulty('Difficulty and justice', [
    Rule.enemyStealth,
    Rule.enemyDisguise,
    Rule.chargeHeat,
    Rule.sentencePercent,
    Rule.capitalAllowed,
  ]),
  juice('Juice and combat rewards', [
    Rule.juiceGainPercent,
    Rule.juiceLossPercent,
    Rule.juiceRewardCap,
    Rule.juiceAttributeBonusPercent,
    Rule.juiceAttributePenaltyPercent,
    Rule.juiceRecruitPercent,
    Rule.juiceKillBase,
    Rule.juiceKillTargetPercent,
    Rule.juiceMajorKillBonus,
    Rule.juiceKillPenalty,
    Rule.juiceCcsVictory,
  ]);

  const CampaignSection(this.label, this.rules);
  final String label;
  final List<Rule> rules;
}

final menuRules = Map<Rule, String>.unmodifiable({
  for (final rule in RuleGroup.quick.rules) rule: RuleGroup.quick.label,
  for (final section in CampaignSection.values)
    for (final rule in section.rules) rule: section.label,
});

/// Parse the entire file before changing a campaign. A typo must never
/// leave the user playing with just the first few entries of their file.
Map<Rule, int> parseGameplayIni(
  String source, {
  void Function()? onLegacyJuice,
}) {
  final rules = {for (final r in Rule.values) r.name.toLowerCase(): r};
  final sections = {for (final g in RuleGroup.values) g.name.toLowerCase(): g};
  final overrides = <Rule, int>{};
  final comment = RegExp('[;#]');
  RuleGroup? section;
  int lineNumber = 0;
  Never fail(String reason) =>
      throw FormatException('Line $lineNumber. $reason');

  for (final raw in const LineSplitter().convert(source)) {
    lineNumber++;
    final start = raw.indexOf(comment);
    final line = (start < 0 ? raw : raw.substring(0, start)).trim();
    if (line.isEmpty) continue;
    if (line.startsWith('[') && line.endsWith(']')) {
      final name = line.substring(1, line.length - 1).trim().toLowerCase();
      section = sections[name];
      if (section == null) fail('Unknown section [$name].');
      continue;
    }
    final equals = line.indexOf('=');
    if (equals < 1) fail('Expected key = number.');
    final key = line.substring(0, equals).trim();
    final rule = rules[key.toLowerCase()];
    // A previous release put Juice controls in the INI. Do not let old
    // assignments override menu edits or invalidate unrelated settings.
    if (retiredJuiceRules.any((id) => id.toLowerCase() == key.toLowerCase()) ||
        (rule != Rule.juiceRewardCap &&
            CampaignSection.juice.rules.contains(rule))) {
      onLegacyJuice?.call();
      continue;
    }
    if (rule == null) fail('Unknown key $key.');
    if (menuRules.containsKey(rule)) fail('Set $key in the game menu.');
    if (section != null && section != rule.group) {
      fail('Move $key to [${rule.group.name}].');
    }
    if (overrides.containsKey(rule)) fail('Duplicate key $key.');
    final value = int.tryParse(line.substring(equals + 1).trim(), radix: 10);
    if (value == null || !rule.accepts(value)) {
      fail('$key needs ${rule.min} to ${rule.max}.');
    }
    overrides[rule] = value;
  }
  return overrides;
}
