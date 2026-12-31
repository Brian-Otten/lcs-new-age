import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void giveWorkLocation(Creature cr, CreatureType type) {
  final site = activeSite;
  if (site == null) return;
  final types = type.workplaces;
  if (types.contains(site.type)) {
    cr.workLocation = site;
    return;
  }

  // Keep the city's order and give each matching site one chance to be picked.
  final matches = <Site>[
    if (types.isNotEmpty)
      for (final candidate in site.city.sites)
        if (types.contains(candidate.type)) candidate,
  ];
  cr.workLocation = matches.randomOrNull ?? site.district;
}
