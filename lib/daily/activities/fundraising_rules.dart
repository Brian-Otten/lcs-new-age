import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:xml/xml.dart';

late Map<ActivityType, Fundraiser> fundraisers;

/// Applied equally to the assignment preview, automatic selection and earnings.
class Fundraiser {
  Fundraiser._(
    this.skills,
    this.pay,
    this.professional,
    this.noInstrument,
    this.influence,
    this.thresholds,
    this.mood,
    this.drugLaw,
  );

  final List<Skill> skills;
  final int pay;
  final bool professional;
  final int noInstrument;
  final Skill? influence;
  final List<double> thresholds;
  final List<double> mood;
  final List<double> drugLaw;

  String get skillText => skills
      .toSet()
      .map((skill) {
        final weight = skills.where((s) => s == skill).length;
        return '${skill.displayName}${weight > 1 ? " x$weight" : ""}';
      })
      .join(', ');

  double factor(Creature c) {
    final score = politics.publicMood();
    final index = thresholds.where((n) => score > n).length;
    double rate =
        pay /
        100 *
        (mood[index] / 100) *
        (drugLaw[laws[Law.drugs]!.index] / 100);
    if (professional) rate *= c.clothing.type.professionalism + 1;
    if (noInstrument != 100 && !c.weapon.type.instrument) {
      rate *= noInstrument / 100;
    }
    return rate;
  }

  static Map<ActivityType, Fundraiser> read(Map<String, XmlElement> rows) {
    const types = {
      ActivityType.donations,
      ActivityType.sellTshirts,
      ActivityType.sellArt,
      ActivityType.sellMusic,
      ActivityType.sellDrugs,
      ActivityType.prostitution,
    };
    final activities = <ActivityType, Fundraiser>{};
    final names = Skill.values.asNameMap();
    for (final entry in rows.entries) {
      final id = entry.key;
      final row = entry.value;
      final type = types.asNameMap()[id];
      if (type == null) throw FormatException('Unknown fundraiser $id.');
      checkAttributes(row, const {
        'idname',
        'skills',
        'pay',
        'professional',
        'noInstrument',
        'influence',
        'thresholds',
        'mood',
        'drugLaw',
      });
      checkContainer(row);
      if (row.childElements.isNotEmpty) {
        throw FormatException('Unexpected element in fundraiser $id.');
      }

      Skill skill(String name) =>
          names[name] ??
          (throw FormatException('Unknown fundraising skill $name in $id.'));
      final skills = xmlLabel(
        row,
        'skills',
        160,
      ).split(RegExp(r'\s+')).map(skill).toList();
      if (skills.length > 8 || skills.toSet().length > 4) {
        throw FormatException(
          '$id can use up to 4 skills and 8 total weights.',
        );
      }
      final influence = row.getAttribute('influence') ?? 'none';
      List<double> numbers(String key, String fallback, int count, int max) {
        final words = xmlLabel(
          row,
          key,
          100,
          or: fallback,
        ).split(RegExp(r'\s+'));
        final values = words.map((w) => double.tryParse(w) ?? -1).toList();
        if (values.length != count ||
            values.any((n) => !n.isFinite || n < 0 || n > max)) {
          throw FormatException(
            'Expected $count values in 0..$max for $id $key.',
          );
        }
        return List.unmodifiable(values);
      }

      final thresholds = numbers('thresholds', '10 35 65 90', 4, 100);
      for (int i = 1; i < thresholds.length; i++) {
        if (thresholds[i] <= thresholds[i - 1]) {
          throw FormatException('Mood thresholds must increase in $id.');
        }
      }
      activities[type] = Fundraiser._(
        List.unmodifiable(skills),
        xmlInt(row, 'pay', 0, 1000, or: 100),
        xmlBool(row, 'professional', or: false),
        xmlInt(row, 'noInstrument', 0, 1000, or: 100),
        influence == 'none' ? null : skill(influence),
        thresholds,
        numbers('mood', '100 100 100 100 100', 5, 1000),
        numbers('drugLaw', '100 100 100 100 100', 5, 1000),
      );
    }
    if (activities.length != types.length) {
      throw const FormatException('Incomplete fundraising table.');
    }
    return Map.unmodifiable(activities);
  }
}
