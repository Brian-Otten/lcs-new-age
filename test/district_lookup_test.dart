import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/district.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';

class _CountingCity extends City {
  _CountingCity() : super('Last', 'L', '');
  int reads = 0;
  @override
  List<District> get districts {
    reads++;
    return super.districts;
  }
}

void main() {
  late District first;
  late _CountingCity last;
  setUp(() {
    gameState = GameState();
    final city = City('First', 'F', '');
    last = _CountingCity();
    cities.addAll([city, last]);
    first = city.addDistrict('A', 'A');
    first.addSites([SiteType.bank]);
    last.reads = 0;
  });

  test('a first-city match skips later district lists', () {
    final bank = Site(SiteType.bank);
    expect(bank.district, same(first));
    expect(bank.isDuplicateLocation(), isTrue);
    expect(last.reads, 0);
    expect(first.sites.single.isDuplicateLocation(), isFalse);
    expect(last.reads, 1);
  });

  test(
    'lookups see new districts and name changes without rebuilding a cache',
    () {
      final bank = first.sites.single;
      expect(bank.isDuplicateLocation(), isFalse);
      final second = last.addDistrict('B', 'B');
      second.addSites([SiteType.bank]);
      expect(second.sites.single.district, same(second));
      expect(bank.isDuplicateLocation(), isTrue);
      second.sites.single.name = 'Second Bank';
      expect(bank.isDuplicateLocation(), isFalse);
    },
  );
}
