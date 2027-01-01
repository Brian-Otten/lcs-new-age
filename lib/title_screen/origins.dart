import 'dart:math';

import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/armor_upgrade.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:xml/xml.dart';

Map<String, OriginQuestion> originQuestions = const {};

typedef OriginEffect = void Function(OriginStory story);

class OriginAnswer {
  const OriginAnswer(this.id, this.text, this.summary, this.effects);
  final String id, text, summary;
  final List<OriginEffect> effects;
  void apply(OriginStory story) {
    for (final effect in effects) {
      effect(story);
    }
  }
}

class OriginQuestion {
  const OriginQuestion(this.id, this.prompt, this.answers);
  final String id, prompt;
  final List<OriginAnswer> answers;
}

/// Only instantiate a story at character creation. Browsing options and
/// validating XML must not roll names or otherwise advance the game's RNG.
class OriginStory {
  OriginStory(this.founder)
    : pronoun = forceGenderBinary(Gender.nonbinary).heSheCap;
  final Creature founder;
  final String pronoun;
  bool sameGender = false;
  final List<void Function()> _hires = [];
  void finish() {
    for (final hire in _hires) {
      hire();
    }
    _hires.clear();
  }

  String render(String text) => renderOriginText(
    text,
    partner: switch (founder.gender) {
      Gender.male => 'another boy',
      Gender.female => 'another girl',
      _ => 'my friend',
    },
    pronoun: pronoun,
    rules: gameState.rules,
  );
}

String renderOriginText(
  String source, {
  required GameRules rules,
  String partner = 'my friend',
  String pronoun = 'They',
}) {
  final count = rules[Rule.gangSize];
  return source
      .replaceAll('{partner}', partner)
      .replaceAll('{pronoun}', pronoun)
      .replaceAll('{savings}', '${rules[Rule.birthdaySavings]}')
      .replaceAll('{gangSize}', '$count')
      .replaceAll('{plural}', count == 1 ? '' : 's')
      .replaceAll('{manifestoJuice}', '${rules[Rule.manifestoJuice]}');
}

/// Parse effects into a fixed set of game operations. XML cannot call
/// arbitrary Dart functions or select a resource outside the game catalog.
class OriginReader {
  OriginReader(this.ids);
  final Map<String, Set<String>> ids;

  Map<String, OriginQuestion> read(Map<String, XmlElement> tables) {
    final questions = <String, OriginQuestion>{};
    for (final entry in tables.entries) {
      try {
        final row = entry.value;
        checkAttributes(row, const {'idname', 'prompt', 'enabled'});
        checkContainer(row);
        if (!xmlBool(row, 'enabled', or: true)) continue;
        final prompt = _line(row, 'prompt');
        final answers = <OriginAnswer>[];
        final seen = <String>{};
        for (final node in row.childElements) {
          if (node.localName != 'answer') {
            throw const FormatException('Expected an <answer>.');
          }
          checkAttributes(node, const {'id', 'text', 'summary', 'enabled'});
          checkContainer(node);
          final id = node.getAttribute('id') ?? '';
          if (!RegExp(r'^[a-zA-Z0-9_-]{1,48}$').hasMatch(id) || !seen.add(id)) {
            throw FormatException('Invalid or duplicate answer ID "$id".');
          }
          if (!xmlBool(node, 'enabled', or: true)) continue;
          final text = _line(node, 'text');
          final summary = _line(node, 'summary', optional: true);
          final effects = node.childElements.map(_effect).toList();
          if (effects.length > 32) {
            throw const FormatException('Use up to 32 effects per answer.');
          }
          answers.add(OriginAnswer(id, text, summary, effects));
        }
        if (answers.isEmpty || answers.length > 6) {
          throw const FormatException(
            'Use 1 to 6 enabled answers per question.',
          );
        }
        questions[entry.key] = OriginQuestion(entry.key, prompt, answers);
      } on FormatException catch (error) {
        throw FormatException('Origin ${entry.key} — ${error.message}');
      }
    }
    if (questions.length > 64) {
      throw const FormatException('Use up to 64 origin questions.');
    }
    return questions;
  }

  String _line(XmlElement row, String field, {bool optional = false}) {
    final raw = row.getAttribute(field) ?? '';
    if (raw.isEmpty && optional) return '';
    final expanded = raw
        .replaceAll('{partner}', 'another girl')
        .replaceAll('{pronoun}', 'They')
        .replaceAll('{savings}', '999999')
        .replaceAll('{gangSize}', '5')
        .replaceAll('{plural}', 's')
        .replaceAll('{manifestoJuice}', '1000');
    if (expanded.contains(RegExp(r'[{}\r\n\t]')) ||
        expanded.trim().isEmpty ||
        expanded.length > 76) {
      throw FormatException(
        'Invalid $field. Use known placeholders and up to 76 characters.',
      );
    }
    return raw;
  }

  String _check(String category, String? id) {
    if (id == null || !ids[category]!.contains(id)) {
      throw FormatException('Unknown $category ID "$id".');
    }
    return id;
  }

  int Function() _amount(XmlElement node, int max) {
    final key = node.getAttribute('rule');
    if (key == null) {
      final amount = xmlInt(node, 'value', 0, max);
      return () => amount;
    }
    final rule = Rule.values.asNameMap()[key];
    if (rule == null ||
        node.getAttribute('value') != null ||
        rule.max > max ||
        rule.min < 0) {
      throw FormatException(
        'Expected one value or a rule in 0–$max for <${node.localName}>.',
      );
    }
    return () => gameState.rules[rule];
  }

  OriginEffect _effect(XmlElement row) {
    if (row.childElements.isNotEmpty || row.innerText.trim().isNotEmpty) {
      throw FormatException('Use attributes inside <${row.localName}>.');
    }
    String type(String category, [String attr = 'type']) =>
        _check(category, row.getAttribute(attr));
    String? optional(String category, String attr) =>
        row.getAttribute(attr) == null ? null : type(category, attr);
    List<String> list(String attr) {
      final raw = row.getAttribute(attr)?.trim() ?? '';
      return raw.isEmpty ? [] : raw.split(RegExp(r'\s+'));
    }

    switch (row.localName) {
      case 'birth':
        checkAttributes(row, const {'year', 'month', 'day'});
        final year = xmlInt(row, 'year', 1900, 2100);
        final month = xmlInt(row, 'month', 1, 12);
        final day = xmlInt(row, 'day', 1, 31);
        final birthday = DateTime(year, month, day);
        if (birthday.month != month) {
          throw const FormatException('Invalid birthday.');
        }
        return (s) => s.founder.birthDate = birthday;
      case 'attribute':
        checkAttributes(row, const {'name', 'by'});
        final attr = Attribute.values.asNameMap()[row.getAttribute('name')];
        if (attr == null) throw const FormatException('Unknown attribute.');
        final by = xmlInt(row, 'by', -30, 30);
        return (s) => s.founder.adjustAttribute(
          attr,
          max(by, 1 - s.founder.rawAttributes[attr]!),
        );
      case 'skill':
        checkAttributes(row, const {'name', 'by'});
        final skill = Skill.values.asNameMap()[row.getAttribute('name')];
        if (skill == null) throw const FormatException('Unknown skill.');
        final by = xmlInt(row, 'by', -30, 30);
        return (s) =>
            s.founder.adjustSkill(skill, max(by, -s.founder.skill(skill)));
      case 'career':
        checkAttributes(row, const {'type'});
        final id = type('creatures');
        return (s) => s.founder.type = creatureTypes[id]!;
      case 'clothing':
        checkAttributes(row, const {
          'type',
          'male',
          'ifWearing',
          'storeOld',
          'armor',
        });
        final primary = type('clothes');
        final male = optional('clothes', 'male');
        final only = optional('clothes', 'ifWearing');
        final armor = optional('armorupgrades', 'armor');
        final keep = xmlBool(row, 'storeOld', or: true);
        return (s) {
          final f = s.founder;
          if (only != null && only != f.clothing.type.idName) return;
          final id = f.gender == Gender.male && male != null ? male : primary;
          final loot = keep ? f.base?.loot : null;
          if (armor == null) {
            f.giveClothingType(id, lootPile: loot);
          } else {
            f.giveArmor(
              Clothing.fromType(clothingTypes[id]!, armorUpgrades[armor]!),
              loot,
            );
          }
        };
      case 'weapon':
        checkAttributes(row, const {'type', 'magazines'});
        final id = type('weapons');
        final mags = xmlInt(row, 'magazines', 0, 99, or: 0);
        return (s) => s.founder.giveWeaponAndAmmo(
          id,
          mags,
          lootPile: s.founder.base?.loot,
        );
      case 'supply':
        checkAttributes(row, const {'type', 'quantity'});
        final id = type('items');
        final quantity = xmlInt(row, 'quantity', 1, 9999, or: 1);
        return (s) => s.founder.base?.loot.add(Item(id, stackSize: quantity));
      case 'vehicle':
        checkAttributes(row, const {'type', 'heat'});
        final id = type('vehicles');
        final heat = xmlInt(row, 'heat', 0, 100, or: 0);
        return (s) {
          final car = Vehicle(id)
            ..heat = heat
            ..location = s.founder.base;
          vehiclePool.add(car);
          s.founder.preferredCarId = car.id;
        };
      case 'map':
        checkAttributes(row, const {'district', 'except'});
        final index = xmlInt(row, 'district', 0, 30);
        final skip = row.getAttribute('except');
        final except = SiteType.values.asNameMap()[skip];
        if (skip != null && except == null) {
          throw FormatException('Unknown site $skip.');
        }
        return (s) {
          final district = s.founder.base?.city.districts.elementAtOrNull(
            index,
          );
          if (district == null) return;
          for (final site in district.sites) {
            if (site.type != except) site.mapped = true;
          }
        };
      case 'savings':
      case 'cash':
      case 'juice':
        checkAttributes(row, const {'value', 'rule'});
        final amount = _amount(row, row.localName == 'juice' ? 1000 : 999999);
        return switch (row.localName) {
          'savings' => (s) {
            if (ledger.funds < amount()) ledger.forceSetFunds(amount());
          },
          'cash' => (s) => ledger.forceSetFunds(ledger.funds + amount()),
          _ => (s) => s.founder.juice = amount(),
        };
      case 'sameGenderPartner':
        checkAttributes(row, const {});
        return (s) => s.sameGender = true;
      case 'contact':
        checkAttributes(row, const {
          'type',
          'workplace',
          'age',
          'juice',
          'train',
          'partner',
          'redistribute',
        });
        final id = type('creatures');
        final workplace = SiteType.values
            .asNameMap()[row.getAttribute('workplace')];
        if (workplace == null) {
          throw const FormatException('Unknown contact workplace.');
        }
        final age = xmlInt(row, 'age', 18, 100, or: 25);
        final juice = xmlInt(row, 'juice', -50, 1000, or: 0);
        final partner = xmlBool(row, 'partner', or: false);
        final redistribute = xmlBool(row, 'redistribute', or: false);
        final train = list('train')
            .map(
              (name) =>
                  Skill.values.asNameMap()[name] ??
                  (throw FormatException('Unknown contact skill $name.')),
            )
            .toList();
        return (s) => _addContact(
          s,
          id,
          workplace,
          age,
          juice,
          train,
          partner,
          redistribute,
        );
      case 'recruits':
        checkAttributes(row, const {
          'type',
          'weapon',
          'replace',
          'magazines',
          'convertWisdom',
          'rule',
          'value',
        });
        final id = type('creatures');
        final weapon = optional('weapons', 'weapon');
        final replace = list(
          'replace',
        ).map((id) => _check('weapons', id)).toSet();
        final mags = xmlInt(row, 'magazines', 0, 99, or: 4);
        final convert = xmlBool(row, 'convertWisdom', or: false);
        final count = _amount(row, 5);
        return (s) {
          for (int i = 0; i < count() && s._hires.length < 5; i++) {
            s._hires.add(
              () => _recruit(s.founder, id, weapon, replace, mags, convert),
            );
          }
        };
      default:
        throw FormatException('Unknown origin effect <${row.localName}>.');
    }
  }
}

void _addContact(
  OriginStory story,
  String id,
  SiteType place,
  int age,
  int juice,
  List<Skill> train,
  bool partner,
  bool redistribute,
) {
  final founder = story.founder;
  final contact = Creature.fromId(id, align: Alignment.liberal);
  if (redistribute) {
    int spare = 0;
    for (final a in [Attribute.strength, Attribute.agility, Attribute.wisdom]) {
      final cap = a == Attribute.wisdom ? 1 : 3;
      final n = contact.rawAttributes[a]!;
      if (n > cap) {
        spare += n - cap;
        contact.rawAttributes[a] = cap;
      }
    }
    while (spare > 0) {
      contact.adjustAttribute(
        [Attribute.intelligence, Attribute.charisma, Attribute.heart].random,
        1,
      );
      spare--;
    }
  }
  for (final skill in train) {
    final extra = contact.skillCap(skill) - 1 - contact.skill(skill);
    if (extra > 0) contact.adjustSkill(skill, extra);
  }
  contact.juice = juice;
  contact.birthDate = gameState.date.subtract(
    Duration(days: 365 * age + lcsRandom(365)),
  );
  if (partner) {
    if (story.sameGender) {
      contact.genderAssignedAtBirth = contact.gender = founder.gender;
    } else if (founder.gender == Gender.male) {
      contact.genderAssignedAtBirth = contact.gender = Gender.female;
    } else if (founder.gender == Gender.female) {
      contact.genderAssignedAtBirth = contact.gender = Gender.male;
    }
  }
  contact.sleeperAgent = true;
  contact.seduced = partner;
  contact.hireId = founder.id;
  contact.workLocation = findSiteInSameCity(founder.base?.city, place);
  contact.location = contact.workLocation;
  contact.nameCreature();
  pool.add(contact);
}

void _recruit(
  Creature founder,
  String id,
  String? weapon,
  Set<String> replace,
  int mags,
  bool convert,
) {
  final recruit = Creature.fromId(id, align: Alignment.liberal);
  if (weapon != null &&
      (replace.contains(recruit.weapon.type.idName) ||
          recruit.equippedWeapon == null)) {
    recruit.giveWeaponAndAmmo(weapon, mags);
  }
  if (convert) {
    while (recruit.rawAttributes[Attribute.wisdom]! > 1) {
      recruit.adjustAttribute(Attribute.wisdom, -1);
      recruit.adjustAttribute(
        [Attribute.heart, Attribute.agility, Attribute.strength].random,
        1,
      );
    }
  }
  recruit.nameCreature();
  recruit.location = founder.base;
  recruit.base = founder.base;
  recruit.hireId = founder.id;
  recruit.squad = founder.squad;
  pool.add(recruit);
}
