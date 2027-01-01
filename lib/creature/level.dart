import 'dart:math';

import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/juice_ranks.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';

int levelFromXP(int juice) => juiceRanks.levelFor(juice,
    percent: gameState.rules[Rule.juiceRankPercent]);

int levelAttribute(Creature creature, Attribute attribute) {
  final value = creature.permanentAttribute(attribute);
  if ((attribute == Attribute.heart &&
          creature.align == Alignment.conservative) ||
      (attribute == Attribute.wisdom && creature.align == Alignment.liberal)) {
    return value;
  }
  final percent = juiceRanks[creature.level].attributePercent;
  final strength = gameState.rules[percent >= 100
      ? Rule.juiceAttributeBonusPercent
      : Rule.juiceAttributePenaltyPercent];
  final multiplier = (10000 + (percent - 100) * strength) / 10000;
  return max(1, (value * multiplier).round());
}

String levelTitle(int level, Alignment align) {
  final rank = level.clamp(JuiceRanks.minLevel, JuiceRanks.maxLevel);
  final title = juiceRanks[rank].title(align);
  return level <= rank ? title : "$title ${romanNumeral(level - rank + 1)}";
}
