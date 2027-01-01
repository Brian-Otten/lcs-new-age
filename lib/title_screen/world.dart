import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/site.dart';

import 'package:lcs_new_age/location/world_layout.dart';

void makeWorld() {
  for (final plan in worldCities.values) {
    final city = City(plan.name, plan.id, plan.description);
    cities.add(city);
    for (final district in plan.districts) {
      city
          .addDistrict(
            district.short,
            district.name,
            outOfTown: district.outOfTown,
          )
          .addSites(district.sites);
    }
  }
  if (ccsActive) assignCCSBases();
}
