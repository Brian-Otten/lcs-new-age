import 'dart:math';

import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/juice_ranks.dart';
import 'package:lcs_new_age/politics/alignment.dart';

int levelFromXP(int juice) => juiceRanks.levelFor(juice);

int levelAttribute(Creature creature, Attribute attribute) {
  final value = creature.permanentAttribute(attribute);
  if ((attribute == Attribute.heart &&
          creature.align == Alignment.conservative) ||
      (attribute == Attribute.wisdom && creature.align == Alignment.liberal)) {
    return value;
  }
  final multiplier = juiceRanks[creature.level].attributePercent / 100;
  return max(1, (value * multiplier).round());
}

String levelTitle(int level, Alignment align) {
  final rank = level.clamp(JuiceRanks.minLevel, JuiceRanks.maxLevel);
  final title = juiceRanks[rank].title(align);
  return level <= rank ? title : "$title ${romanNumeral(level - rank + 1)}";
}
