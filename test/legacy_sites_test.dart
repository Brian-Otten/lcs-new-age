import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  const landmarks = {
    SiteType.insuranceOffice: SiteType.bank,
    SiteType.nursingHome: SiteType.universityHospital,
  };

  for (final file in [
    'felix_1_0.json',
    'EQ_1_1.json',
    'ebony_1_2_9.json',
    'eevee_1_4_5.json',
  ]) {
    test(
      '1.5 sites are placed once per city and survive reload in $file',
      () async {
        final raw = jsonDecode(await File('test/saves/$file').readAsString());
        final save = SaveFile.fromJson(raw);
        gameState = GameState.fromJson(save.saveData);
        final original = {for (final site in sites) site.id: site};
        final bySite = siteMap;
        final byLocation = locationMap;

        applyBugFixes(save.version);

        expect(sites.length, original.length + 2 * cities.length);
        expect(sites.map((site) => site.id).toSet().length, sites.length);
        for (final city in cities) {
          for (final entry in landmarks.entries) {
            final added = city.sites.singleWhere(
              (site) => site.type == entry.key,
            );
            final landmark = city.sites.singleWhere(
              (site) => site.type == entry.value,
            );
            expect(added.district, same(landmark.district));
            expect(bySite[added.idString], same(added));
            expect(byLocation[added.idString], same(added));
          }
        }
        for (final site in original.values) {
          expect(siteMap[site.idString], same(site));
        }

        final nextId = gameState.nextSiteId;
        final migrated = jsonEncode(cities);
        gameState = GameState.fromJson(jsonDecode(jsonEncode(gameState)));
        // Even if the original version is supplied again, do not duplicate or
        // rename the new sites or advance the ID counter.
        applyBugFixes(save.version);
        expect(gameState.nextSiteId, nextId);
        expect(jsonEncode(cities), migrated);
      },
    );
  }
}
