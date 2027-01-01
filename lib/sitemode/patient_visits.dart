import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late Residents residents;

class PatientVisit {
  PatientVisit._(
    this.description,
    this.successMessage,
    this.failMessage,
    this.skill,
    this.difficulty,
    this.juice,
  );
  final String description, successMessage, failMessage;
  final Skill skill;
  final int difficulty, juice;

  static Map<String, PatientVisit> read(Map<String, XmlElement> rows) {
    final visits = <String, PatientVisit>{};
    if (rows.isEmpty || rows.length > 512) {
      throw const FormatException('Define 1 to 512 patient visits.');
    }
    for (final entry in rows.entries) {
      final e = entry.value;
      checkContainer(e);
      checkAttributes(e, const {
        'idname',
        'description',
        'success',
        'failure',
        'skill',
        'difficulty',
        'juice',
      });
      final skill = Skill.values.asNameMap()[e.getAttribute('skill')];
      if (e.childElements.isNotEmpty || skill == null) {
        throw FormatException(
          'Expected an empty visit with a valid skill on ${entry.key}.',
        );
      }
      String message(String attr, {String? or}) {
        final s = xmlLabel(e, attr, 78, or: or);
        for (final match in RegExp(r'%[a-zA-Z_]+%').allMatches(s)) {
          if (!const {
            '%FIRSTLAST%',
            '%FIRST%',
            '%HIS%',
            '%HIM%',
            '%HE%',
            '%HELPER%',
          }.contains(match[0])) {
            throw FormatException('Unknown patient message token ${match[0]}.');
          }
        }
        return s;
      }

      visits[entry.key] = PatientVisit._(
        message('description'),
        message('success'),
        message('failure', or: "%HELPER% isn't sure what to do about that."),
        skill,
        xmlInt(e, 'difficulty', 0, 40, or: 1),
        xmlInt(e, 'juice', 0, 1000, or: 5),
      );
    }
    return visits;
  }
}

/// Select the personality with the room's seed and the incident with the
/// campaign RNG. Preserving record order keeps stock visits reproducible.
class Residents {
  Residents._(this._choices);
  final Map<String, Map<PatientVisit, int>> _choices;
  String personality() => _choices.keys.random;
  PatientVisit visit(String id) => lcsRandomWeighted(_choices[id]!);

  static Residents read(
    Map<String, XmlElement> rows,
    Map<String, PatientVisit> visits,
  ) {
    if (rows.isEmpty || rows.length > 128) {
      throw const FormatException('Define 1 to 128 resident personalities.');
    }
    final result = <String, Map<PatientVisit, int>>{};
    for (final entry in rows.entries) {
      final row = entry.value;
      checkContainer(row);
      checkAttributes(row, const {'idname', 'defaultWeight'});
      final initial = xmlInt(row, 'defaultWeight', 0, 10000, or: 0);
      final weights = <PatientVisit, int>{
        if (initial > 0)
          for (final visit in visits.values) visit: initial,
      };
      final seen = <String>{};
      for (final e in row.childElements) {
        checkAttributes(e, const {'idname', 'weight'});
        checkContainer(e);
        final id = xmlLabel(e, 'idname', 96);
        final visit = visits[id];
        if (e.localName != 'case' ||
            e.childElements.isNotEmpty ||
            visit == null ||
            !seen.add(id)) {
          throw FormatException(
            'Invalid or repeated patient visit "$id" in ${entry.key}.',
          );
        }
        weights[visit] = xmlInt(e, 'weight', 0, 10000);
      }
      weights.removeWhere((_, weight) => weight == 0);
      if (weights.isEmpty) {
        throw FormatException('No visits for ${entry.key}.');
      }
      result[entry.key] = weights;
    }
    return Residents._(result);
  }
}
