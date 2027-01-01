import 'package:lcs_new_age/politics/alignment.dart';
import 'package:xml/xml.dart';

class JuiceRank {
  const JuiceRank(
    this.minJuice,
    this.recruits,
    this.attributePercent,
    this.liberal,
    this.moderate,
    this.conservative,
  );
  final int minJuice;
  final int recruits;
  final int attributePercent;
  final String liberal;
  final String moderate;
  final String conservative;

  String title(Alignment alignment) => switch (alignment) {
    Alignment.liberal => liberal,
    Alignment.moderate => moderate,
    Alignment.conservative => conservative,
  };
}

class JuiceRanks {
  JuiceRanks._(this._rows) {
    // Attribute rolls, skill caps and health queries all look up ranks.
    // Expand the bounded juice range once to keep those lookups constant-time.
    for (int i = 0; i < _rows.length; i++) {
      final end = i + 1 == _rows.length ? maxJuice + 1 : _rows[i + 1].minJuice;
      _levels.fillRange(
        _rows[i].minJuice - minJuice,
        end - minJuice,
        i + minLevel,
      );
    }
  }

  factory JuiceRanks.fromXml(String xml) {
    final root = XmlDocument.parse(xml).childElements.firstOrNull;
    if (root == null ||
        root.localName != 'juiceRanks' ||
        root.childElements.length != maxLevel - minLevel + 1) {
      throw const FormatException('Expected <juiceRanks> with 10 ranks');
    }
    final rows = <JuiceRank>[];
    for (final row in root.childElements) {
      final level = rows.length + minLevel;
      if (row.localName != 'rank' || row.getAttribute('level') != '$level') {
        throw FormatException('Expected rank level $level');
      }

      int number(String key, int min, int max) {
        final value = int.tryParse(row.getAttribute(key) ?? '', radix: 10);
        if (value == null || value < min || value > max) {
          throw FormatException(
            'Expected $key from $min to $max at level $level',
          );
        }
        return value;
      }

      String title(String key) {
        final text = row.getAttribute(key)?.trim() ?? '';
        if (text.isEmpty ||
            text.length > 30 ||
            text.contains(RegExp(r'[\r\n\t]'))) {
          throw FormatException('Invalid $key title at level $level');
        }
        return text;
      }

      final minimum = number(
        'minJuice',
        rows.isEmpty ? minJuice : rows.last.minJuice + 1,
        maxJuice,
      );
      if ((level == minLevel && minimum != minJuice) ||
          (level == 1 && minimum != 0) ||
          (level == maxLevel && minimum != maxJuice)) {
        throw FormatException('Invalid minJuice at level $level');
      }
      rows.add(
        JuiceRank(
          minimum,
          number('recruits', 0, 30),
          number('attributePercent', 0, 300),
          title('liberal'),
          title('moderate'),
          title('conservative'),
        ),
      );
    }
    return JuiceRanks._(rows);
  }

  static const int minLevel = -2;
  static const int maxLevel = 7;
  static const int minJuice = -50;
  static const int maxJuice = 1000;

  // Keep the game playable even when a mod has invalid or incomplete data.
  static final JuiceRanks standard = JuiceRanks._(const [
    JuiceRank(-50, 0, 0, 'In Crisis', 'In Crisis', 'In Crisis'),
    JuiceRank(-49, 0, 60, 'Unstable', 'Unstable', 'Unstable'),
    JuiceRank(-9, 0, 80, 'Struggling', 'Struggling', 'Struggling'),
    JuiceRank(0, 0, 100, 'Civilian', 'Civilian', 'Mindless Conservative'),
    JuiceRank(10, 0, 110, 'Activist', 'Hard Worker', 'Heckler'),
    JuiceRank(50, 1, 120, 'Socialist Threat', 'Respected', 'Right-Wing Goon'),
    JuiceRank(
      100,
      3,
      130,
      'Revolutionary',
      'Upstanding Citizen',
      'Violent Vigilante',
    ),
    JuiceRank(
      200,
      5,
      140,
      'Urban Commando',
      'Great Person',
      'Rural Reactionary',
    ),
    JuiceRank(
      500,
      6,
      150,
      'Liberal Guardian',
      'Peacemaker',
      'Conservative Crusader',
    ),
    JuiceRank(
      1000,
      6,
      160,
      'Elite Liberal',
      'Peace Prize Winner',
      'Arch Conservative',
    ),
  ]);
  final List<JuiceRank> _rows;
  final List<int> _levels = List.filled(maxJuice - minJuice + 1, 0);

  JuiceRank operator [](int level) => _rows[level - minLevel];
  int levelFor(int juice, {int percent = 100}) {
    final effective = juice > 0 ? juice * percent ~/ 100 : juice;
    return _levels[effective.clamp(minJuice, maxJuice) - minJuice];
  }

  int? nextTarget(int juice, {int percent = 100}) {
    // For members in crisis, the stats page shows the recovery target.
    if (juice < 0) return 0;
    if (percent == 0) return null;
    final level = levelFor(juice, percent: percent);
    if (level == maxLevel) return null;
    final target = (this[level + 1].minJuice * 100 + percent - 1) ~/ percent;
    return target > maxJuice ? null : target;
  }
}

JuiceRanks juiceRanks = JuiceRanks.standard;
