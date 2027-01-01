import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/conversion.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/stealth.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

typedef CreatureEffect = void Function(Creature person);
typedef _Check = bool Function(Creature person);
Map<String, CreatureEffect> creatureVariants = const {};

/// Compile a small, closed set of character-generation effects. Branches
/// consult the current world only when a person is actually created.
class VariantReader {
  VariantReader(this.weapons, this.clothes, this.armor);
  final naturalWeapons = <BodyType, String>{};
  final Set<String> weapons, clothes, armor;
  final _effects = <String, CreatureEffect>{};
  final _sizes = <String, int>{};
  final _chain = <String>{};
  late final Map<String, XmlElement> _rows;
  int _cost = 0;

  Map<String, CreatureEffect> read(Map<String, XmlElement> rows) {
    _rows = rows;
    for (final id in {...rows.keys, 'civilian', 'besieger'}) {
      _resolve(id);
    }
    return Map.unmodifiable(_effects);
  }

  CreatureEffect _resolve(String id) {
    final cached = _effects[id];
    if (cached != null) return cached;
    final row = _rows[id];
    if (row == null) throw FormatException('Unknown variant "$id".');
    if (_chain.length >= 16 || !_chain.add(id)) {
      throw FormatException('Circular or excessive variant nesting at $id.');
    }
    checkAttributes(row, const {'idname'});
    final saved = _cost;
    _cost = 0;
    final effect = _sequence(row);
    _sizes[id] = _cost;
    _cost = saved;
    _chain.remove(id);
    return _effects[id] = effect;
  }

  CreatureEffect _sequence(XmlElement row) {
    checkContainer(row);
    final list = <CreatureEffect>[];
    for (final item in row.childElements) {
      list.add(_effect(item));
      if (++_cost > 512) {
        throw FormatException('Too many actions in variant ${_chain.last}.');
      }
    }
    return (c) {
      for (final apply in list) {
        apply(c);
      }
    };
  }

  T _known<T>(Map<String, T> choices, String? id, String group) {
    final choice = choices[id];
    if (choice == null) throw FormatException('Unknown $group "$id".');
    return choice;
  }

  _Check _condition(String part) {
    if (part.startsWith('!')) {
      if (part.startsWith('!!')) {
        throw FormatException('Invalid condition $part.');
      }
      final check = _condition(part.substring(1));
      return (c) => !check(c);
    }
    switch (part) {
      case 'siteMode':
        return (_) => mode == GameMode.site;
      case 'alarm':
        return (_) => siteAlarm;
      case 'security':
        return (_) => activeSite?.hasHighSecurity == true;
      case 'siege':
        return (_) => activeSiteUnderSiege;
      case 'disguise':
        return (_) => disguisesite(siteType);
      case 'lcs':
        return (_) => activeSite?.controller == SiteController.lcs;
      case 'ccs':
        return (_) => activeSite?.controller == SiteController.ccs;
      case 'unarmed':
        return (c) => c.equippedWeapon == null;
      case 'fahrenheit451':
        return (_) => fahrenheit451;
      case 'animalsArePeople':
        return (_) => animalsArePeopleToo;
    }
    final pair = part.split('=');
    if (pair.length != 2) throw FormatException('Unknown condition "$part".');
    final value = pair[1];
    switch (pair.first) {
      case 'alignment':
        final alignment = _known(
          Alignment.values.asNameMap(),
          value,
          'alignment',
        );
        return (c) => c.align == alignment;
      case 'site':
        final site = _known(SiteType.values.asNameMap(), value, 'site');
        return (_) => activeSite?.type == site;
      case 'clothes':
        _require(value, clothes, 'clothes');
        return (c) => c.clothing.type.idName == value;
      case 'weapon':
        _require(value, weapons, 'weapon');
        return (c) => c.weapon.type.idName == value;
      case 'ccsState':
        final stage = _known(
          CCSStrength.values.asNameMap(),
          value,
          'CCS stage',
        );
        return (_) => ccsState == stage;
      default:
        final law = _known(Law.values.asNameMap(), pair.first, 'law');
        final alignment = _known(
          DeepAlignment.values.asNameMap(),
          value,
          'law level',
        );
        return (_) => laws[law] == alignment;
    }
  }

  _Check _match(XmlElement node) {
    checkAttributes(node, const {'when', 'oneIn'});
    final conditions =
        node
            .getAttribute('when')
            ?.trim()
            .split(RegExp(r'\s+'))
            .map(_condition)
            .toList() ??
        [];
    final chance = xmlInt(node, 'oneIn', 1, 1000000, or: 0);
    return (c) =>
        conditions.every((test) => test(c)) && (chance == 0 || oneIn(chance));
  }

  List<XmlElement> _branches(XmlElement node) {
    checkContainer(node);
    final cases = node.childElements.toList();
    if (cases.isEmpty || cases.any((child) => child.localName != 'case')) {
      throw FormatException('Expected <case> in <${node.localName}>.');
    }
    return cases;
  }

  CreatureEffect _select(XmlElement node) {
    checkAttributes(node, const {});
    final choices = [
      for (final child in _branches(node)) (_match(child), _sequence(child)),
    ];
    return (c) {
      for (final (match, apply) in choices) {
        if (match(c)) {
          apply(c);
          return;
        }
      }
    };
  }

  /// A single draw, optionally using one weight per law level. The CCS
  /// progression table slides a fixed-size draw along the weighted options.
  CreatureEffect _roll(XmlElement node) {
    checkAttributes(node, const {'law', 'ccsWindow'});
    final lawId = node.getAttribute('law');
    final law = lawId == null
        ? null
        : _known(Law.values.asNameMap(), lawId, 'law');
    final window = xmlInt(node, 'ccsWindow', 1, 5000000, or: 0);
    final actions = <CreatureEffect>[];
    final thresholds = List.generate(
      law == null ? 1 : DeepAlignment.values.length,
      (_) => <int>[],
    );
    for (final child in _branches(node)) {
      checkAttributes(child, const {'weight'});
      final weights = (child.getAttribute('weight') ?? '1').trim().split(
        RegExp(r'\s+'),
      );
      if (weights.length != 1 && weights.length != thresholds.length) {
        throw const FormatException(
          'Use one weight or a weight for each law level.',
        );
      }
      for (int i = 0; i < thresholds.length; i++) {
        final n = int.tryParse(weights[weights.length == 1 ? 0 : i], radix: 10);
        if (n == null || n < 0 || n > 10000) {
          throw const FormatException('Invalid variant weight.');
        }
        final list = thresholds[i];
        list.add((list.lastOrNull ?? 0) + n);
      }
      actions.add(_sequence(child));
    }
    if (thresholds.any((list) => list.last == 0 || list.last < window)) {
      throw const FormatException(
        'A variant roll needs enough positive weights.',
      );
    }
    return (c) {
      final list = thresholds[law == null ? 0 : laws[law]!.index];
      final draw = window > 0
          ? (lcsRandom(window) + ccsState.index).clamp(0, list.last - 1)
          : lcsRandom(list.last);
      actions[list.indexWhere((limit) => draw < limit)](c);
    };
  }

  String _require(String id, Set<String> choices, String kind) {
    if (!choices.contains(id)) throw FormatException('Unknown $kind "$id".');
    return id;
  }

  /// A fixed value consumes no random draw. A range includes both endpoints.
  int Function() _number(XmlElement node, int low, int high) {
    if (node.getAttribute('value') != null) {
      if (node.getAttribute('min') != null ||
          node.getAttribute('max') != null) {
        throw const FormatException('Use value or min and max.');
      }
      final n = xmlInt(node, 'value', low, high);
      return () => n;
    }
    final min = xmlInt(node, 'min', low, high);
    final max = xmlInt(node, 'max', min, high);
    return () => min + lcsRandom(max - min + 1);
  }

  CreatureEffect _effect(XmlElement node) {
    switch (node.localName) {
      case 'if':
        final match = _match(node);
        final apply = _sequence(node);
        return (c) {
          if (match(c)) apply(c);
        };
      case 'select':
        return _select(node);
      case 'roll':
        return _roll(node);
    }
    checkContainer(node);
    if (node.childElements.isNotEmpty) {
      throw FormatException('Unexpected child in <${node.localName}>.');
    }
    final type = node.getAttribute('type');
    List<String> options() => xmlLabel(node, 'type', 640).split(RegExp(r'\s+'));
    T choose<T>(List<T> list) => list.length == 1 ? list.first : list.random;
    switch (node.localName) {
      case 'use':
        checkAttributes(node, const {'variant'});
        final id = xmlLabel(node, 'variant', 96);
        final effect = _resolve(id);
        _cost += _sizes[id]!;
        return effect;
      case 'weapon':
        checkAttributes(node, const {'type', 'ammo', 'reload'});
        final list = options()
            .map((id) => _require(id, weapons, 'weapon'))
            .toList();
        final count = xmlInt(node, 'ammo', 0, 99, or: 4);
        final reload = xmlBool(node, 'reload', or: false);
        return (c) {
          c.giveWeaponAndAmmo(choose(list), count);
          if (reload) c.reload(false);
        };
      case 'clothes':
        checkAttributes(node, const {'type', 'armor'});
        final list = options()
            .map((id) => _require(id, clothes, 'clothes'))
            .toList();
        final upgrade = node.getAttribute('armor');
        if (upgrade != null) _require(upgrade, armor, 'armor');
        return (c) {
          final id = choose(list);
          if (upgrade == null) {
            c.giveClothingType(id);
          } else {
            c.equippedClothing = Clothing(id, stackSize: 1, armorId: upgrade);
          }
        };
      case 'skill':
        checkAttributes(node, const {'type', 'value', 'min', 'max'});
        final key = _known(Skill.values.asNameMap(), type, 'skill');
        final value = _number(node, 0, 100);
        return (c) => c.rawSkill[key] = value();
      case 'attribute':
        checkAttributes(node, const {'type', 'value', 'min', 'max', 'add'});
        final key = _known(Attribute.values.asNameMap(), type, 'attribute');
        final add = xmlBool(node, 'add', or: false);
        final value = _number(node, add ? -100 : 1, 100);
        return (c) {
          final initial = add ? c.rawAttributes[key]! : 0;
          c.rawAttributes[key] = (initial + value()).clamp(1, 100);
        };
      case 'infiltration':
        checkAttributes(node, const {'min', 'max', 'step'});
        final min = xmlInt(node, 'min', 0, 100);
        final max = xmlInt(node, 'max', min, 100);
        final step = xmlInt(node, 'step', 1, 100, or: 1);
        return (c) => c.infiltration =
            min / 100 + (step / 100) * lcsRandom((max - min) ~/ step + 1);
      case 'money':
        checkAttributes(node, const {'value', 'min', 'max'});
        final cash = _number(node, 0, 999999);
        return (c) => c.money = cash();
      case 'crime':
        checkAttributes(node, const {'type'});
        final crimes = options()
            .map((id) => _known(Crime.values.asNameMap(), id, 'crime'))
            .toList();
        return (c) => criminalize(c, choose(crimes));
      case 'alignment':
        checkAttributes(node, const {'type', 'convert'});
        final align = _known(Alignment.values.asNameMap(), type, 'alignment');
        final convert = xmlBool(node, 'convert', or: false);
        if (!convert) return (c) => c.align = align;
        return switch (align) {
          Alignment.conservative => conservatize,
          Alignment.liberal => liberalize,
          Alignment.moderate => throw const FormatException(
            'Moderate alignment cannot use convert.',
          ),
        };
      case 'name':
        checkAttributes(node, const {'text', 'append'});
        final value = node.getAttribute('text');
        if (value == null || value.length > 1024) {
          throw const FormatException('Expected name text.');
        }
        final list = value.split('|');
        if (list.any(
          (s) => s.length > 50 || s.contains(RegExp(r'[\x00-\x1f]')),
        )) {
          throw const FormatException(
            'Each name can have up to 50 characters.',
          );
        }
        final append = xmlBool(node, 'append', or: false);
        return (c) => c.name = (append ? c.name : '') + choose(list);
      case 'identity':
        checkAttributes(node, const {'title', 'gender'});
        final title = xmlLabel(node, 'title', 24);
        final gender = _known(
          Gender.values.asNameMap(),
          node.getAttribute('gender') ?? 'nonbinary',
          'gender',
        );
        return (c) {
          c.properName = generateFullName(gender).firstLast;
          c.name = '$title ${c.properName}';
          c.alreadyNamed = true;
        };
      case 'body':
        checkAttributes(node, const {'type', 'naturalWeapon'});
        final body = _known(_bodies, type, 'body');
        final weapon = node.getAttribute('naturalWeapon');
        if (weapon != null) {
          _require(weapon, weapons, 'natural weapon');
          final kind = type == 'dog'
              ? BodyType.canine
              : BodyType.values.byName(type!);
          if (kind == BodyType.tank ||
              naturalWeapons.putIfAbsent(kind, () => weapon) != weapon) {
            throw FormatException('Invalid or conflicting natural weapon for $type.');
          }
        }
        return (c) => c.body = body()..applyNaturalWeapon();
      case 'disarm':
        checkAttributes(node, const {});
        return (c) => c.equippedWeapon = null;
      default:
        throw FormatException('Unknown variant action <${node.localName}>.');
    }
  }
}

final _bodies = <String, Body Function()>{
  'tank': TankBody.new,
  'dog': dogBody,
  'monster': monsterBody,
  'flamingRabbit': flamingRabbitBody,
  'madCow': madCowBody,
  'giantMosquito': giantMosquitoBody,
  'sixLeggedPig': sixLeggedPigBody,
  'purpleGorilla': purpleGorillaBody,
  'warpedBear': warpedBearBody,
  'pinkElephant': pinkElephantBody,
};
