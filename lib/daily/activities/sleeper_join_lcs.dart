import 'package:collection/collection.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/site.dart';

Future<void> doActivitySleeperJoinLCS(List<Creature> people) async {
  List<Site> viableSafehouses = sites
      .where((s) => s.controller == SiteController.lcs && !s.siege.underSiege)
      .toList();
  for (Creature p in people) {
    // Sleepers without a specific work site still have a city or district.
    final city = p.location?.city;
    Site? location = viableSafehouses.firstWhereOrNull(
            (s) => s.city == city && s.numberEating > 0) ??
        viableSafehouses.firstWhereOrNull((s) => s.city == city) ??
        viableSafehouses.firstOrNull;
    if (location == null) continue;
    p.activity = Activity.none();
    p.sleeperAgent = false;
    p.location = p.base = location;
    await activityNotice("${p.name} is reporting in at the ${location.name}.");
  }
}
