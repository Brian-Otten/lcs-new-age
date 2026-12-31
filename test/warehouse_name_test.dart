import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  setUp(() => gameState = GameState());

  test('all nineteen warehouse names are reachable with matching labels', () {
    final site = Site(SiteType.warehouse);
    final labels = <String, String>{};
    reseedRNG(seed: 41);
    for (var i = 0; i < 512; i++) {
      initSiteName(site);
      labels[site.name.substring(site.name.indexOf(' ') + 1)] = site.shortName;
    }
    expect(labels, hasLength(19));
    expect(labels['Schoolhouse'], 'School');
    expect(labels['Office Building'], 'Offices');
    expect(labels['Clinic'], 'Old Clinic');
    expect(labels['Restaurant'], 'Restaurant');
  });

  test('a repeated initial draw still rerolls a duplicate name', () {
    final city = City('Test', 'T', '');
    cities.add(city);
    final district = city.addDistrict('A', 'A');
    reseedRNG(seed: 17);
    district.addSites([SiteType.warehouse]);
    reseedRNG(seed: 17);
    district.addSites([SiteType.warehouse]);
    expect(district.sites.first.name, isNot(district.sites.last.name));
  });
}
