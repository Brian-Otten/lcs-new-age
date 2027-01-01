// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../simulation.dart';

enum RuleSection {
  start('Starting conditions'),
  founder('Founder attributes'),
  growth('Growth and economy'),
  difficulty('Difficulty and justice'),
  juice('Juice and combat rewards'),
  advanced('Advanced Juice');

  const RuleSection(this.label);
  final String label;
  Iterable<CampaignRule> get rules =>
      CampaignRule.values.where((r) => r.section == this);
}

/// Keep the New Age menu order and IDs. Terra Vitae has its own starting
/// attributes, free clinic care, and a variable penalty for other kills.
enum CampaignRule {
  startingCash(
    RuleSection.start,
    'Starting cash',
    7,
    0,
    999999,
    'Funds before childhood choices. Birthday savings can raise this amount.',
    money: true,
  ),
  startingDebt(
    RuleSection.start,
    'Medical debt',
    0,
    0,
    999999,
    'The founder owes this amount. You can pay medical bills each month.',
    money: true,
  ),
  startingRations(
    RuleSection.start,
    'Stored rations',
    0,
    0,
    9999,
    'Extra daily rations at the first safehouse, added to any origin supplies.',
  ),
  startingFame(
    RuleSection.start,
    'LCS recognition',
    0,
    0,
    100,
    'Percentage of the public that has heard of the LCS.',
    percent: true,
  ),
  startingApproval(
    RuleSection.start,
    'LCS approval',
    5,
    0,
    100,
    'Initial public approval of the LCS.',
    percent: true,
  ),

  founderHeart.attribute(ATTRIBUTE_HEART),
  founderWisdom.attribute(ATTRIBUTE_WISDOM),
  founderIntelligence.attribute(ATTRIBUTE_INTELLIGENCE),
  founderAgility.attribute(ATTRIBUTE_AGILITY),
  founderStrength.attribute(ATTRIBUTE_STRENGTH),
  founderCharisma.attribute(ATTRIBUTE_CHARISMA),
  founderHealth.attribute(ATTRIBUTE_HEALTH),

  skillXpPercent(
    RuleSection.growth,
    'Skill experience',
    100,
    10,
    500,
    'Scale skill XP after aptitude. Positive awards give at least one point.',
    percent: true,
  ),
  recruitBonus(
    RuleSection.growth,
    'Extra recruitment slots',
    0,
    0,
    30,
    'Add slots for every eligible recruiter, including rookies.',
  ),
  baseHealing(
    RuleSection.growth,
    'Natural healing',
    1,
    1,
    20,
    'Blood restored by natural recovery, including while disbanded.',
  ),
  shopPricePercent(
    RuleSection.growth,
    'Shop purchases',
    100,
    0,
    500,
    'Scale item prices in shops after legality adjustments.',
    percent: true,
  ),
  rentPercent(
    RuleSection.growth,
    'Rent and deposits',
    100,
    1,
    500,
    'Scale starting rent, new monthly leases and their deposits.',
    percent: true,
  ),
  hospitalBillPercent(
    RuleSection.growth,
    'New medical bills',
    0,
    0,
    500,
    r'Terra Vitae normally provides free care. At 100%, each month of clinic or hospital care costs $100. Existing debt stays the same.',
    percent: true,
  ),

  attributeSkillXp(
    RuleSection.growth,
    'Attribute-based skill XP',
    0,
    0,
    1,
    'Use the current attribute including Juice and blood loss for XP. Off uses Terra Vitae aptitude. Both divide by six before the XP multiplier.',
  ),
  raidSkillUps(
    RuleSection.growth,
    'Instant raid level-ups',
    0,
    0,
    1,
    'Apply new levels immediately to the active squad at a site and during its escape. Training limits still apply.',
  ),

  enemyStealth(
    RuleSection.difficulty,
    'Stealth difficulty',
    0,
    -20,
    20,
    'Add to the difficulty of sneaking past each observer. Negative values make it easier.',
  ),
  enemyDisguise(
    RuleSection.difficulty,
    'Disguise difficulty',
    0,
    -20,
    20,
    'Add to the difficulty of fooling each observer with a disguise. Negative values make it easier.',
  ),
  chargeHeat(
    RuleSection.difficulty,
    'Heat for each charge',
    100,
    0,
    500,
    'Scale charge heat, including the seriousness of a case in court.',
    percent: true,
  ),
  sentencePercent(
    RuleSection.difficulty,
    'Prison time',
    100,
    0,
    500,
    'Scale new finite prison sentences. Life and death sentences are separate.',
    percent: true,
  ),
  capitalAllowed(
    RuleSection.difficulty,
    'Capital sentencing',
    1,
    0,
    1,
    'Allow new death sentences. Existing sentences and commutations stay in effect.',
  ),

  juiceGainPercent(
    RuleSection.juice,
    'Juice gain',
    100,
    0,
    500,
    'Scale positive rewards once, before caps and recruiter shares. Zero disables gains.',
    percent: true,
  ),
  juiceLossPercent(
    RuleSection.juice,
    'Juice loss',
    100,
    0,
    500,
    'Scale penalties and direct losses, including separation. Alignment resets still apply.',
    percent: true,
  ),
  juiceAttributeBonusPercent(
    RuleSection.juice,
    'Juice attribute bonuses',
    100,
    0,
    500,
    'Scale only the attribute increase from positive Juice. Rank thresholds stay fixed.',
    percent: true,
  ),
  juiceAttributePenaltyPercent(
    RuleSection.juice,
    'Juice attribute penalties',
    100,
    0,
    500,
    'Scale only the attribute reduction from negative Juice. Attributes cannot fall below one.',
    percent: true,
  ),
  juiceRecruitPercent(
    RuleSection.juice,
    'Juice recruitment capacity',
    100,
    0,
    500,
    'Scale slots earned from Juice and Persuasion before founder and extra slots.',
    percent: true,
  ),
  juiceKillBase(
    RuleSection.juice,
    'Combat kill reward',
    5,
    0,
    1000,
    'Base Juice for killing someone of the opposite alignment.',
  ),
  juiceKillTargetPercent(
    RuleSection.juice,
    'Target Juice bonus',
    100,
    0,
    500,
    'Scale the target\'s contribution to a combat reward (one point per 20 Juice).',
    percent: true,
  ),
  juiceMajorKillBonus(
    RuleSection.juice,
    'Major enemy reward',
    0,
    0,
    1000,
    'Extra Juice for defeating an opposing major enemy or tank. New Age uses 50.',
  ),
  juiceKillPenalty(
    RuleSection.juice,
    'Other kill penalty',
    -1,
    -1,
    1000,
    'Juice lost for other kills. Use -1 for the Terra Vitae formula (5 plus target Juice divided by 20), or set a flat loss. New Age uses 25.',
  ),
  juiceCcsVictory(
    RuleSection.juice,
    'CCS victory reward',
    200,
    0,
    1000,
    'Juice awarded to each member when the Conservative Crime Squad is defeated.',
  ),
  juiceCouragePercent(
    RuleSection.advanced,
    'Juice and courage',
    100,
    0,
    500,
    'Scale Juice in combat morale checks when deciding whether to flee.',
    percent: true,
  ),
  juiceSiegePercent(
    RuleSection.advanced,
    'Juice under siege',
    100,
    0,
    500,
    'Scale Juice in siege survival checks and spokesperson selection.',
    percent: true,
  ),
  juiceLoyaltyPercent(
    RuleSection.advanced,
    'Juice and loyalty',
    100,
    0,
    500,
    'Scale Juice when resisting police interrogation or returning after disbanding.',
    percent: true,
  ),
  juiceHostagePercent(
    RuleSection.advanced,
    'Juice and hostage resistance',
    100,
    0,
    500,
    'Scale the Juice effect on Heart and Wisdom when hostages resist conversion.',
    percent: true,
  ),
  juiceSleeperPercent(
    RuleSection.advanced,
    'Juice and sleeper influence',
    100,
    0,
    500,
    'Scale the Juice contribution to the attributes sleepers use to influence public opinion.',
    percent: true,
  ),
  juiceSpeechPercent(
    RuleSection.advanced,
    'Juice in combat speeches',
    100,
    0,
    500,
    'Scale the Juice contribution to speech attacks in combat.',
    percent: true,
  ),
  juiceSocialPercent(
    RuleSection.advanced,
    'Juice in social checks',
    100,
    0,
    500,
    'Scale the effect of Juice on recruitment difficulty and dating resistance.',
    percent: true,
  ),
  juiceExecutionPercent(
    RuleSection.advanced,
    'Juice in execution checks',
    100,
    0,
    500,
    'Scale Juice when checking willingness to execute a hostage.',
    percent: true,
  ),
  juiceFounderBonus(
    RuleSection.advanced,
    'Starting founder Juice',
    0,
    -50,
    1000,
    'Starting Juice before origin rewards.',
  ),
  juiceSeparationLoss(
    RuleSection.advanced,
    'Separation loss',
    1,
    0,
    100,
    'Daily Juice lost by eligible seduced members separated by imprisonment.',
  ),
  juiceServiceGain(
    RuleSection.advanced,
    'Community service reward',
    1,
    0,
    1000,
    'Juice earned for community service, before the gain percentage.',
  ),
  juiceServiceCap(
    RuleSection.advanced,
    'Community service cap',
    0,
    0,
    1000,
    'Terra Vitae normally lets service restore Juice to zero.',
  );

  const CampaignRule(
    this.section,
    this._label,
    this._standard,
    this.min,
    this.max,
    this.help, {
    this.percent = false,
    this.money = false,
  }) : attribute = null;
  const CampaignRule.attribute(this.attribute)
    : section = RuleSection.founder,
      _label = '',
      _standard = 0,
      min = 1,
      max = 50,
      help = 'Starting value before childhood bonuses.',
      percent = false,
      money = false;

  final RuleSection section;
  final String _label, help;
  final int _standard, min, max;
  final int? attribute;
  final bool percent, money;

  // Preserve the original attribute preference keys and the G shortcut.
  String get id => attribute == null ? name : 'stat$attribute';
  String get label => attribute == null ? _label : _attributeNames[attribute!];
  int get standard => attribute == null ? _standard : _baseStats[attribute!];
  bool get persistent =>
      section == RuleSection.growth ||
      section == RuleSection.difficulty ||
      section == RuleSection.juice ||
      (section == RuleSection.advanced && this != juiceFounderBonus);
  bool accepts(Object? n) => n is int && n >= min && n <= max;
  int value(Map<String, int> draft) => draft[id] ?? standard;
  bool changed(Map<String, int> draft) => value(draft) != standard;
  String display(int n) {
    if (this == attributeSkillXp || this == raidSkillUps) {
      return n == 1 ? 'On' : 'Off';
    }
    if (this == juiceKillPenalty && n == -1) return 'Per target';
    if (this == capitalAllowed) return n == 1 ? 'Allowed' : 'Disabled';
    if (money) return '\$$n';
    return percent ? '$n%' : '$n';
  }
}

/// One snapshot per campaign. Interface preferences and unconfirmed edits
/// never participate in a running simulation.
final class CampaignRules {
  CampaignRules([Map<String, int> settings = const {}])
    : _values = {
        for (final rule in CampaignRule.values)
          if (rule.accepts(settings[rule.id]) && rule.changed(settings))
            rule: settings[rule.id]!,
      };

  final Map<CampaignRule, int> _values;
  int operator [](CampaignRule r) => _values[r] ?? r.standard;
  int scale(CampaignRule r, int n) => (n * this[r] / 100).round();
  int juiceChange(int n) => scale(
    n < 0 ? CampaignRule.juiceLossPercent : CampaignRule.juiceGainPercent,
    n,
  );

  int originJuice(int reward) => math.min(
    math.max(0, 1000 - this[CampaignRule.juiceFounderBonus]),
    juiceChange(reward),
  );

  Map<String, int> get saved => {
    for (final e in _values.entries)
      if (e.key.persistent) e.key.id: e.value,
  };
}
