import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_tabscript.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final original = sitemaps;
    addTearDown(() {
      sitemaps = original;
      resetSiteMap();
      reseedRNG();
    });
    sitemaps = [];
    resetSiteMap();
  });

  test('a guaranteed patient placement leaves the only files intact', () {
    final map = ConfigSiteMap()
      ..configure('NAME', 'TEST')
      ..configure('UNIQUE', 'NURSING_HOME_FILES')
      ..configure('SPECIAL', 'NURSING_HOME_PATIENT')
      ..configure('XSTART', '-5')
      ..configure('XEND', '5')
      ..configure('YSTART', '10')
      ..configure('YEND', '20');
    sitemaps.add(map);
    map.build();

    final floor = levelMap.allOnFloor(0);
    expect(
      floor.where((tile) => tile.special == TileSpecial.nursingHomeFiles),
      hasLength(1),
    );
    expect(
      floor.where((tile) => tile.special == TileSpecial.nursingHomePatient),
      hasLength(120),
    );
  });

  test(
    'inherited objectives keep their tile and consume the usual random draw',
    () {
      final parent = ConfigSiteMap()
        ..configure('NAME', 'BASE')
        ..configure('UNIQUE', 'INSURANCE_FILES');
      final child = ConfigSiteMap()
        ..configure('NAME', 'TEST')
        ..configure('USE', 'BASE')
        ..configure('SPECIAL', 'INSURANCE_CLAIMS_TERMINAL')
        ..configure('XSTART', '-5')
        ..configure('XEND', '5')
        ..configure('YSTART', '10')
        ..configure('YEND', '20');
      sitemaps.addAll([parent, child]);
      reseedRNG(seed: 7);
      parent.build();
      for (int i = 0; i < 121; i++) {
        lcsRandom(1);
      }
      final next = nextRngSeed;

      resetSiteMap();
      reseedRNG(seed: 7);
      child.build();
      expect(nextRngSeed, next);
      expect(
        levelMap.all.where(
          (tile) => tile.special == TileSpecial.insuranceFiles,
        ),
        hasLength(1),
      );
    },
  );

  test('ordinary specials can still overlay each other in script order', () {
    final map = ConfigSiteMap()
      ..configure('NAME', 'TEST')
      ..configure('SPECIAL', 'RESTAURANT_TABLE')
      ..configure('X', '0')
      ..configure('Y', '5')
      ..configure('SPECIAL', 'CAFE_COMPUTER')
      ..configure('X', '0')
      ..configure('Y', '5');
    sitemaps.add(map);
    map.build();
    expect(levelMap[MAPX ~/ 2][5][0].special, TileSpecial.computer);
  });

  for (final (name, files, office) in [
    (
      'NURSING_HOME',
      TileSpecial.nursingHomeFiles,
      TileSpecial.nursingHomeManager,
    ),
    ('INSURANCE_OFFICES', TileSpecial.insuranceFiles, TileSpecial.insuranceCEO),
  ]) {
    test('generated $name retains both unique objectives', () async {
      expect(await readConfigFile('assets/maps/sitemaps.txt'), isTrue);
      for (int seed = 0; seed < 32; seed++) {
        resetSiteMap(fillWithWalls: true);
        reseedRNG(seed: seed);
        buildSite(name);
        final floor = levelMap.allOnFloor(0);
        for (final special in [files, office]) {
          expect(
            floor.where((tile) => tile.special == special),
            hasLength(1),
            reason: '$name seed $seed lost $special',
          );
        }
      }
    });
  }
}
