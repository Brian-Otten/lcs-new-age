import 'dart:math';

import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

// A mod can start a character below zero. Keep the XP divisor positive.
int skillXpNeeded(int skillLevel) =>
    gameState.rules[Rule.skillXpBase] +
    gameState.rules[Rule.skillXpStep] * max(0, skillLevel);

enum Skill {
  art(Attribute.heart, "Art", "Create visual works of beauty."),
  business(
    Attribute.intelligence,
    "Business",
    "Talk about economics. Earn lots of money.",
  ),
  computers(
    Attribute.intelligence,
    "Computers",
    "Mastery of computers. Hacking.",
  ),
  disguise(Attribute.charisma, "Disguise", "Look and act like you belong."),
  dodge(Attribute.agility, "Dodge", "Avoid attacks. Utilize cover."),
  driving(
    Attribute.agility,
    "Driving",
    "Race cars without crashing. Do stunts.",
  ),
  firstAid(
    Attribute.intelligence,
    "First Aid",
    "Staunch bleeding, treat wounds at base.",
  ),
  heavyWeapons(
    Attribute.strength,
    "Heavy Weapons",
    "Use machine guns and flamethrowers.",
  ),
  law(Attribute.intelligence, "Law", "Understand the law. Defend yourself."),
  martialArts(
    Attribute.strength,
    "Martial Arts",
    "Fighting with or without weapons.",
  ),
  music(Attribute.heart, "Music", "Inspire with musical instruments."),
  persuasion(
    Attribute.charisma,
    "Persuasion",
    "Recruit allies and argue verbally.",
  ),
  firearms(Attribute.agility, "Firearms", "Effectively use guns in combat."),
  psychology(
    Attribute.intelligence,
    "Psychology",
    "Sustain or shatter the human psyche.",
  ),
  religion(
    Attribute.intelligence,
    "Religion",
    "Understand and manipulate faith.",
  ),
  science(
    Attribute.intelligence,
    "Science",
    "Defend or apply scientific knowledge.",
  ),
  security(
    Attribute.intelligence,
    "Security",
    "Open locks and disable alarms.",
  ),
  stealth(Attribute.agility, "Stealth", "Move unseen and unheard."),
  streetSmarts(
    Attribute.intelligence,
    "Street Smarts",
    "Navigate cities and avoid police.",
  ),
  tailoring(Attribute.intelligence, "Tailoring", "Make and repair clothing."),
  teaching(Attribute.charisma, "Teaching", "Teach others what you know."),
  throwing(Attribute.agility, "Throwing", "Throw a molotov. Or other things."),
  writing(
    Attribute.intelligence,
    "Writing",
    "Write effective articles and letters.",
  ),
  seduction(
    Attribute.heart,
    "Seduction",
    "Make others want you, then satisfy them.",
  );

  const Skill(this.attribute, this.displayName, this.description);
  final Attribute attribute;
  final String displayName;
  final String description;
}
