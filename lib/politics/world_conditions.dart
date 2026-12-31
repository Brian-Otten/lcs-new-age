import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:xml/xml.dart';

/// Conditions are evaluated against the current laws, including midgame votes.
enum WorldCondition {
  noProfanity,
  gangUnitsActive,
  deathSquadsActive,
  mutantsPossible,
  mutantsCommon,
  unionWorkers,
  nonUnionWorkers,
  fahrenheit451,
  nineteenEightyFour,
  animalsArePeopleToo,
  corporateFeudalism,
  utterNightmare,
}

typedef LawTest = bool Function(Map<Law, DeepAlignment>);
typedef WorldConditions = Map<WorldCondition, LawTest>;

late WorldConditions worldConditions;

WorldConditions readWorldConditions(Map<String, XmlElement> rows) {
  final conditions = WorldCondition.values.asNameMap();
  final result = <WorldCondition, LawTest>{};
  for (final entry in rows.entries) {
    final id = conditions[entry.key];
    if (id == null) {
      throw FormatException('Unknown world condition "${entry.key}".');
    }
    result[id] = _readCondition(entry.value);
  }
  for (final id in WorldCondition.values) {
    if (!result.containsKey(id)) {
      throw FormatException('Missing world condition "${id.name}".');
    }
  }
  return result;
}

LawTest _readCondition(XmlElement row) {
  checkContainer(row);
  if (row.getAttribute('value') != null) {
    checkAttributes(row, const {'idname', 'value'});
    if (row.childElements.isNotEmpty) {
      throw const FormatException('Use either a fixed value or law checks.');
    }
    final value = xmlBool(row, 'value', or: false);
    return (_) => value;
  }
  checkAttributes(row, const {'idname', 'match'});
  final any = switch (row.getAttribute('match')) {
    'any' => true,
    null || 'all' => false,
    _ => throw const FormatException('Condition match must be all or any.'),
  };
  final checks = <Law, ({int min, int max})>{};
  final lawsById = Law.values.asNameMap();
  final levels = DeepAlignment.values.asNameMap();
  for (final e in row.childElements) {
    if (e.localName != 'law' || e.childElements.isNotEmpty) {
      throw const FormatException('Expected an empty <law> in a condition.');
    }
    checkAttributes(e, const {'idname', 'min', 'max'});
    checkContainer(e);
    final id = xmlLabel(e, 'idname', 64);
    final low = e.getAttribute('min');
    final high = e.getAttribute('max');
    final min = low == null ? 0 : levels[low]?.index;
    final max = high == null ? levels.length - 1 : levels[high]?.index;
    if ((low == null && high == null) ||
        min == null ||
        max == null ||
        min > max) {
      throw FormatException('Invalid alignment bounds on law "$id".');
    }
    final target = lawsById[id];
    if (id != '*' && target == null) {
      throw FormatException('Unknown law "$id".');
    }
    for (final law in target == null ? Law.values : [target]) {
      if (checks.containsKey(law)) {
        throw FormatException('Duplicate law "${law.name}" in condition.');
      }
      checks[law] = (min: min, max: max);
    }
  }
  if (checks.isEmpty) {
    throw const FormatException(
      'A condition needs a value or at least one law.',
    );
  }
  final tests = checks.entries.toList(growable: false);
  return (laws) {
    for (final test in tests) {
      final level = laws[test.key]?.index;
      final matches =
          level != null && level >= test.value.min && level <= test.value.max;
      if (matches == any) return any;
    }
    return !any;
  };
}
