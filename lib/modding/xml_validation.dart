import 'package:lcs_new_age/creature/creature_type_xml.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/parse_value.dart';
import 'package:xml/xml.dart';

/// The old readers intentionally ignore unknown fields and malformed numbers.
/// At the import boundary that would turn spelling errors into silent no-ops.
final _fields = <String, Set<String>>{
  'ammotype': _words(
    'name name_future cartridge damage multihit recoil fencevalue boxsize boxprice',
  ),
  'loottype': _words('name stackable no_quick_fencing cloth fencevalue'),
  'flagtype': _words(
    'name shortname category description asset buyable make_difficulty make_price fencevalue',
  ),
  'armorupgrade': _words(
    'name description visible make_difficulty make_price dodgepenalty accuracypenalty armor restricted',
  ),
  'armor': _words('body head limbs fireprotection'),
  'clothingtype': _words(
    'make_difficulty make_price deathsquad_legality lawenforcement can_get_bloody can_get_damaged body_covering stealth_value name shortname fencevalue interrogation modification_of professionalism conceal_weapon_size appropriate_weapon durability description alarming upgradable intrinsic_armor allow_visible_armor armor_allowed culture gendered',
  ),
  'body_covering': _words('body head arms legs conceals_face'),
  'interrogation': _words(
    'basepower assaultbonus drugbonus assault_bonus drug_bonus',
  ),
  'vehicletype': _words(
    'year colors drivebonus longname shortname stealing available_at_dealership price sleeperprice',
  ),
  'year': _words(
    'start_at_current_year start_at_year add_random_up_to_current_year add_random add',
  ),
  'colors': _words('color display_color'),
  'stealing': _words(
    'difficulty_to_find juice extra_heat sense_alarm_chance touch_alarm_chance',
  ),
  'weapontype': _words(
    'name name_future name_large_subtype name_small_subtype name_large_subtype_future name_small_subtype_future shortname shortname_future description looks_dangerous suspicious can_take_hostages threatening can_threaten_hostages protects_against_kidnapping instrument graffiti banned_at_gun_control price fencevalue auto_break_locks size attack magazine_size ammo_plus_one found_loaded',
  ),
  'attack': _words(
    'priority ranged thrown cartridge initiative attack_description hit_description always_describe_hit hit_punctuation skill accuracy_bonus can_backstab number_attacks successive_attacks_difficulty strentgh_min strength_min strength_max damage stun_chance armor_penetration blood_drain_percent bruises tears cuts burns shoots bleeding stuns alignment_restriction severtype social_damage no_damage_reduction_for_limbs_chance fire',
  ),
  'fire': _words('chance chance_causes_debris'),
  'creaturetype': _words(
    'workplaces roles freeable_when death_opinion variant '
    'alignment age attribute_points attributes juice infiltration skills seethroughdisguise gender money armor weapon encounter_name type_name talkreceptive seethroughstealth seeThroughStealth seeThroughDisguise kidnap_resistant reports_to_police intimidation_resistant can_perform_arrests bodyguard animal dog recruit_activity_difficulty edgelord social_attack',
  ),
  'attributes': _words(
    'strength intelligence agility charisma heart wisdom health',
  ),
  'shop': _words(
    'only_sell_legal_items ui allow_selling increase_prices_with_illegality exit entry letter department item',
  ),
  'item': _words('class type price description letter'),
};
Set<String> _words(String list) => list.split(' ').toSet();

final _flags = _words(
  'visible restricted fireprotection deathsquad_legality lawenforcement can_get_bloody can_get_damaged alarming upgradable allow_visible_armor start_at_current_year add_random_up_to_current_year display_color available_at_dealership looks_dangerous suspicious can_take_hostages threatening can_threaten_hostages protects_against_kidnapping instrument graffiti auto_break_locks ammo_plus_one found_loaded ranged thrown always_describe_hit can_backstab bruises tears cuts burns shoots bleeding stuns social_damage talkreceptive kidnap_resistant reports_to_police intimidation_resistant can_perform_arrests bodyguard animal dog edgelord only_sell_legal_items allow_selling increase_prices_with_illegality',
);
final _integers = _words(
  'damage multihit recoil boxsize boxprice make_difficulty make_price dodgepenalty accuracypenalty body head limbs stealth_value professionalism conceal_weapon_size durability basepower assaultbonus drugbonus assault_bonus drug_bonus drivebonus price sleeperprice start_at_year add_random add difficulty_to_find extra_heat sense_alarm_chance touch_alarm_chance size magazine_size priority initiative accuracy_bonus number_attacks successive_attacks_difficulty strentgh_min strength_min strength_max no_damage_reduction_for_limbs_chance chance chance_causes_debris seethroughdisguise seethroughstealth seeThroughStealth seeThroughDisguise recruit_activity_difficulty',
);
final _positive = _words(
  'boxsize multihit durability magazine_size difficulty_to_find number_attacks',
);
final _costs = _words('price make_price boxprice sleeperprice damage size');
final _ranges = _words('age attribute_points juice infiltration money');
final _ages = _words(
  'DOGYEARS CHILD TEENAGER YOUNGADULT MATURE GRADUATE MIDDLEAGED SENIOR',
);
final _repeated = _words(
  'attack social_attack attack_description armor_allowed appropriate_weapon culture weapon encounter_name color item department',
);
const _levels = {'LIBERAL', 'MODERATE', 'CONSERVATIVE'};

void validateModFields(XmlMod mod) {
  for (final entry in mod.records.entries) {
    final row = entry.value;
    try {
      switch (entry.key.table) {
        case 'economy':
          checkAttributes(row, const {
            'idname',
            'mode',
            'value',
            'law',
            'archConservative',
            'conservative',
            'moderate',
            'liberal',
            'eliteLiberal',
          });
        case 'juiceRanks':
          checkAttributes(row, const {
            'level',
            'mode',
            'minJuice',
            'recruits',
            'attributePercent',
            'conservative',
            'moderate',
            'liberal',
          });
        case 'siteNews':
          checkAttributes(row, const {
            'idname',
            'mode',
            'issues',
            'focus',
            'priority',
            'actionPriority',
            'censorshipIssues',
          });
        case 'newsWeights':
          checkAttributes(row, const {'idname', 'mode', 'points', 'limit'});
        case 'encounters':
        case 'siteLoot':
        case 'origins':
        case 'sites':
        case 'world':
        case 'maps':
        case 'variants':
        case 'backgrounds':
        case 'worldConditions':
        case 'gameplay':
        case 'fundraising':
        case 'siegeUnits':
        case 'disguises':
        case 'crimes':
        case 'pursuits':
        case 'siteRewards':
        case 'securityPosts':
        case 'patientVisits':
        case 'residents':
        case 'courses':
        case 'scenarios':
          // These have their own strict parser after cross-file resolution.
          checkContainer(row);
          continue;
        default:
          checkAttributes(
            row,
            row.localName == 'shop'
                ? const {'name', 'mode'}
                : const {'idname', 'mode'},
          );
          _checkFields(row);
          continue;
      }
      if (row.childElements.isNotEmpty || row.innerText.trim().isNotEmpty) {
        throw FormatException('Unexpected content in <${row.localName}>.');
      }
    } on FormatException catch (error) {
      throw FormatException('${mod.name} / ${entry.key.id} — ${error.message}');
    }
  }
}

void _checkFields(XmlElement node) {
  final parent = switch (node.localName) {
    'department' => 'shop',
    'social_attack' => 'attack',
    _ => node.localName,
  };
  final seen = <String>{};
  checkContainer(node);
  if (parent == 'item') {
    final kind = node.getElement('class')?.innerText;
    if (node.getElement('type') == null ||
        kind == null ||
        (!{'WEAPON', 'AMMO'}.contains(kind) &&
            node.getElement('price') == null)) {
      throw const FormatException(
        'A shop item needs a class, type and price (price optional for WEAPON and AMMO).',
      );
    }
  }
  for (final child in node.childElements) {
    final field = child.localName;
    if (parent == 'skills'
        ? parseSkill(field) == null
        : !_fields[parent]!.contains(field)) {
      throw FormatException('Unknown <$field> in <$parent>.');
    }
    // Some original creature definitions set age more than once.
    if (!seen.add(field) &&
        !_repeated.contains(field) &&
        !(parent == 'creaturetype' && (field == 'armor' || field == 'age'))) {
      throw FormatException('Duplicate <$field> in <$parent>.');
    }
    if (field == 'attack' || field == 'social_attack') {
      checkAttributes(child, const {'preset'});
      final preset = child.getAttribute('preset');
      if (preset != null &&
          !{'FIRE_GUN', 'PISTOL_WHIP', 'BUTT_STROKE'}.contains(preset)) {
        throw FormatException('Unknown attack preset $preset.');
      }
    } else {
      checkAttributes(child, const {});
    }
    if ((_fields.containsKey(field) ||
            field == 'skills' ||
            field == 'department' ||
            field == 'social_attack') &&
        !(field == 'armor' && parent == 'creaturetype') &&
        parent != 'skills') {
      _checkFields(child);
    } else if (child.childElements.isNotEmpty ||
        !_validValue(parent, field, child.innerText)) {
      throw FormatException(
        'Invalid <$field> value "${child.innerText.substring(0, child.innerText.length.clamp(0, 60))}".',
      );
    }
  }
}

bool _validValue(String parent, String field, String value) {
  if (parent == 'body_covering' || _flags.contains(field)) {
    return parseBool(value) != null;
  }
  if (parent == 'attributes' ||
      parent == 'skills' ||
      parent == 'creaturetype' && _ranges.contains(field)) {
    if (field == 'age' && _ages.contains(value)) return true;
    if (!RegExp(r'^-?\d+(?:--?\d+)?$').hasMatch(value.trim())) return false;
    final range = parseRange(value);
    final (min, max) = switch (field) {
      'age' => (0, 150),
      'money' => (0, 999999),
      'juice' => (-1000, 1000),
      'attribute_points' => (0, 500),
      _ => (0, parent == 'attributes' ? 500 : 100),
    };
    return range != null &&
        range.$1 >= min &&
        range.$2 <= max &&
        range.$2 >= range.$1;
  }
  if (field == 'stun_chance' ||
      field == 'armor_penetration' ||
      field == 'blood_drain_percent' ||
      field == 'seethroughstealth' ||
      field == 'seeThroughStealth' ||
      field == 'seethroughdisguise' ||
      field == 'seeThroughDisguise') {
    final n = int.tryParse(value, radix: 10);
    return n != null && n >= 0 && n <= 100;
  }
  if (field == 'recruit_activity_difficulty') {
    final n = int.tryParse(value, radix: 10);
    return n != null && n >= 0 && n <= 9;
  }
  if (_integers.contains(field) || field == 'juice') {
    final n = int.tryParse(value, radix: 10);
    final min = _positive.contains(field)
        ? 1
        : _costs.contains(field)
        ? 0
        : -9999;
    final max = switch (field) {
      'chance' ||
      'chance_causes_debris' ||
      'number_attacks' ||
      'multihit' => 100,
      'magazine_size' || 'boxsize' => 10000,
      _ => 999999,
    };
    return n != null && n >= min && n <= max;
  }
  return switch (field) {
    'stackable' ||
    'buyable' ||
    'cloth' ||
    'no_quick_fencing' => bool.tryParse(value) != null,
    'fencevalue' =>
      (double.tryParse(value) ?? -1) >= 0 && double.parse(value) <= 999999,
    'banned_at_gun_control' => parseAlignment(value) != null,
    'skill' => parseSkill(value) != null,
    'category' => FlagCategory.values.asNameMap().containsKey(value),
    'alignment' => _levels.contains(value) || value == 'PUBLIC MOOD',
    'alignment_restriction' => _levels.contains(value.toUpperCase()),
    'severtype' => {'CLEAN', 'NASTY', 'NONE'}.contains(value.toUpperCase()),
    'gender' => {
      'RANDOM',
      'NEUTRAL',
      'MALE',
      'FEMALE',
      'MALE BIAS',
      'FEMALE BIAS',
      'GENDER_WHITEMALEPATRIARCH',
    }.contains(value),
    'ui' => {
      'standard',
      'fullscreen',
      'weapons',
      'ammo',
      'clothing',
      'clothes',
    }.contains(value.toLowerCase()),
    'class' => {'WEAPON', 'AMMO', 'CLIP', 'ARMOR', 'LOOT'}.contains(value),
    'letter' => RegExp(r'^[!-~]$').hasMatch(value),
    'weapon' || 'armor' || 'hit_punctuation' || 'description' => true,
    _ => value.trim().isNotEmpty,
  };
}
