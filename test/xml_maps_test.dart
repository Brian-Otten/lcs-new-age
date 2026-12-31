import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';
import 'package:lcs_new_age/sitemode/xml_maps.dart';

import 'test_support.dart';

PreparedGameData prepare(String source) =>
    PreparedGameData.fromMods([XmlMod.parse('test.xml', source)]);

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = gameState;
    final originalMode = oldMapMode;
    addTearDown(() {
      gameState = old;
      oldMapMode = originalMode;
      PreparedGameData.fromMods([]).publish();
      resetSiteMap();
    });
    gameState = GameState();
    squads.add(Squad());
    activeSquad = squads.single;
  });

  test(
    'every stock editor layout exports as a playable XML document',
    () async {
      final editor = MapEditorController(SiteType.bank);
      addTearDown(editor.dispose);
      final types = SiteType.values
          .where((t) => t.profile.map.isNotEmpty)
          .toList();
      expect(types, containsAll([SiteType.bank, SiteType.whiteHouse]));
      for (final type in types) {
        await editor.loadSiteType(type);
        final start = editor.entrancePoint;
        final levelCount = editor.floorCount;
        final expected = [
          for (final tile in levelMap.all)
            (csvIdForTile(tile), csvIdForSpecial(tile.special)),
        ];
        final xml = editor.exportXml();
        final data = prepare(xml);
        expect(data.maps.values.single.floorCount, levelCount);
        expect(data.maps.values.single.entrance, start);
        editor.newBlankMap();
        editor.loadImportedXml('copy.xml', xml);
        expect(editor.floorCount, levelCount);
        expect(editor.entrancePoint, start);
        expect(editor.exportXml(), xml);
        data.publish();
        resetSiteMap();
        expect(await tryBuildSiteFromDAME(Site(type)), isTrue);
        expect(
          [
            for (final tile in levelMap.all)
              (csvIdForTile(tile), csvIdForSpecial(tile.special)),
          ],
          expected,
          reason: type.xmlId,
        );
        PreparedGameData.fromMods([]).publish();
      }
    },
  );

  test(
    'floor plans, exits and a modded spawn survive editing and live site initialization',
    () async {
      final editor = MapEditorController(SiteType.publicPark)..newBlankMap();
      addTearDown(editor.dispose);
      levelMap[12][0][0].exit = true;
      levelMap[9][9][0].special = TileSpecial.parkBench;
      final xml = editor.exportXml().replaceFirst('x="35"', 'x="12"');
      final tile = levelMap[9][9][0];
      final data = prepare(xml);
      expect(tile.special, TileSpecial.parkBench);
      data.publish();
      tile.bloodCounter = 50;
      tile.siegeTrap = true;
      final park = Site(SiteType.publicPark);
      // No walls in this map. Missing graffiti spots must never hang the visit.
      await initsite(park);
      expect(park.changes, isEmpty);
      expect(tile.bloodCounter, 0);
      expect(tile.siegeTrap, isFalse);
      expect(tile.special, TileSpecial.parkBench);
      expect(levelMap[12][0][0].exit, isTrue);
      await editor.loadSiteType(SiteType.publicPark);
      editor.enterPreview();
      expect((editor.playerX, editor.playerY, editor.currentFloor), (12, 1, 0));
      expect(editor.validate(), isEmpty);
      final restored = MapEditorController(SiteType.bank);
      addTearDown(restored.dispose);
      restored.loadImportedXml('park.xml', xml);
      expect(restored.siteType, SiteType.publicPark);
      expect(restored.entrancePoint.x, 12);
      expect(xmlSiteMaps, hasLength(1));
    },
  );

  test('broken map data never overwrites editor work or an active mod', () {
    final editor = MapEditorController(SiteType.bank)..newBlankMap();
    addTearDown(editor.dispose);
    for (final tile in levelMap.allOnFloor(0).where((t) => t.exit)) {
      tile.wall = true;
    }
    expect(editor.exportXml, throwsFormatException, reason: 'No way out');
    levelMap[35][0][0]
      ..wall = false
      ..exit = true;
    final xml = editor.exportXml();
    prepare(xml).publish();
    final live = xmlSiteMaps;
    levelMap[35][1][0].wall = true;
    expect(editor.exportXml, throwsFormatException);
    levelMap[35][1][0].wall = false;
    levelMap[9][9][0].special = TileSpecial.stairsDown;
    expect(editor.exportXml, throwsFormatException);
    for (final source in [
      xml.replaceFirst('floor="1"', 'floor="2"'),
      xml.replaceFirst('x="35"', 'x="-1"'),
      xml.replaceFirst('0,0,0', '0,0'),
      xml.replaceFirst('0,0,0', '0,12,0'),
      xml.replaceFirst('0,0,0', '0,abc,0'),
      xml.replaceFirst(',3,', ',2,'),
      xml.replaceFirst('0,0,0', '0,0,0,0'),
    ]) {
      expect(() => prepare(source), throwsFormatException);
      expect(
        () => editor.loadImportedXml('broken.xml', source),
        throwsFormatException,
      );
      expect(levelMap[9][9][0].special, TileSpecial.stairsDown);
      expect(editor.dirty, isTrue);
      expect(xmlSiteMaps, same(live));
    }
  });

  test('a site can opt into scattered finds and set its density', () {
    prepare(
      '<sites><site idname="bank" scatterLoot="true" lootOneIn="1"/></sites>',
    ).publish();
    resetSiteMap();
    final eligible = levelMap[10][10][0]..restricted = true;
    addLoot(Site(SiteType.bank));
    expect(eligible.loot, isTrue);
    expect(levelMap[11][11][0].loot, isFalse);
  });
}
