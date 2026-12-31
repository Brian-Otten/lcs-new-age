import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late SecurityPosts securityPosts;
typedef _Guard = ({String type, int min, int max, bool Function(Site) when});

class SecurityPosts {
  SecurityPosts._(this._posts);
  final Map<String, List<_Guard>> _posts;

  static SecurityPosts read(
    Map<String, XmlElement> rows,
    Set<String> creatures,
  ) {
    final posts = <String, List<_Guard>>{};
    const defaults = {'default', 'armory', 'trap'};
    final ids = {
      ...defaults,
      for (final site in SiteType.values) ...[
        site.xmlId,
        'armory.${site.xmlId}',
        'trap.${site.xmlId}',
      ],
    };
    for (final entry in rows.entries) {
      final id = entry.key;
      if (!ids.contains(id)) {
        throw FormatException('Unknown security post "$id".');
      }
      final row = entry.value;
      checkAttributes(row, const {'idname'});
      checkContainer(row);
      final guards = posts[id] = <_Guard>[];
      int maximum = 0;
      for (final e in row.childElements) {
        checkAttributes(e, const {'type', 'min', 'max', 'when'});
        checkContainer(e);
        final type = xmlLabel(e, 'type', 96);
        if (e.localName != 'guard' ||
            e.childElements.isNotEmpty ||
            !creatures.contains(type)) {
          throw FormatException(
            'Expected an existing guard type in $id, got "$type".',
          );
        }
        final low = xmlInt(e, 'min', 0, ENCMAX, or: 1);
        final high = xmlInt(e, 'max', low, ENCMAX, or: low);
        maximum += high;
        if (maximum > ENCMAX || guards.length >= 32) {
          throw FormatException('Too many guards at $id. Limit is $ENCMAX.');
        }
        final bool Function(Site) when = switch (e.getAttribute('when')) {
          null => (_) => true,
          'ccs' => (Site s) => s.controller == SiteController.ccs,
          'lcs' => (Site s) => s.controller == SiteController.lcs,
          'security' => (Site s) => s.hasHighSecurity,
          '!security' => (Site s) => !s.hasHighSecurity,
          'deathSquads' => (_) => deathSquadsActive,
          'gangUnits' => (_) => gangUnitsActive,
          _ => throw FormatException('Unknown guard condition at $id.'),
        };
        guards.add((type: type, min: low, max: high, when: when));
      }
    }
    if (!defaults.every(posts.containsKey)) {
      throw const FormatException(
        'Security posts need default, trap and armory.',
      );
    }
    return SecurityPosts._(posts);
  }

  /// Spawn one group at a time so NPC generation stays interleaved with rolls.
  Iterable<String> roll(Site site, {bool? trap}) sync* {
    final group = trap == null ? 'default' : (trap ? 'trap' : 'armory');
    final key = trap == null ? site.type.xmlId : '$group.${site.type.xmlId}';
    for (final guard in _posts[key] ?? _posts[group]!) {
      if (!guard.when(site)) continue;
      final n = guard.min == guard.max
          ? guard.min
          : guard.min + lcsRandom(guard.max - guard.min + 1);
      for (int i = 0; i < n; i++) {
        yield guard.type;
      }
    }
  }
}
