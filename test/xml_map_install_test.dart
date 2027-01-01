import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/map_editor_screen.dart';
import 'package:lcs_new_age/modding/mod_library.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/xml_maps.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  testWidgets(
    'the editor can install an enabled XML map and decline replacing it',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await xmlMods.restore();
      addTearDown(() {
        PreparedGameData.fromMods([]).publish();
      });
      await tester.pumpWidget(const MaterialApp(home: MapEditorScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New blank map'));
      await tester.pumpAndSettle();

      Future<void> start() async {
        await tester.tap(find.byTooltip('Export map'));
        await tester.pumpAndSettle();
        expect(find.text('CSV floors (.zip)'), findsOneWidget);
        await tester.tap(find.text('Install in XML Mods'));
        await tester.pumpAndSettle();
      }

      await start();
      expect(xmlMods.active, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(xmlMods.active, isEmpty);

      await start();
      await tester.tap(find.text('Install and enable'));
      await tester.pumpAndSettle();
      expect(xmlMods.active.single.id, 'map-bank');
      expect(SiteType.bank.profile.map, 'map-bank');
      expect(xmlSiteMaps['map-bank']!.floorCount, 1);
      final library = ModLibrary();
      await library.restore();
      expect(library.active.single.checksum, xmlMods.active.single.checksum);

      await start();
      expect(find.text('Replace map-bank?'), findsOneWidget);
      final before = xmlMods.installed;
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(xmlMods.installed, same(before));
    },
  );
}
