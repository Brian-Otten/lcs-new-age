import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/saveload/parse_value.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('stock negative juice values survive XML loading', () {
    expect(creatureTypes[CreatureTypeIds.sweatshopWorker]!.juice, (-20, -20));
    expect(creatureTypes[CreatureTypeIds.crackhead]!.juice, (-20, -20));
    expect(creatureTypes[CreatureTypeIds.prisoner]!.juice, (-5, -5));
  });

  test('the range delimiter is distinct from the signs on either bound', () {
    expect(parseRange(' -20 '), (-20, -20));
    expect(parseRange('-20--5'), (-20, -5));
    expect(parseRange('-5-10'), (-5, 10));
    expect(parseRange('18-57'), (18, 57));
    expect(parseRange('0'), (0, 0));
    expect(parseRange(' '), isNull);
    expect(parseRange('MATURE'), isNull);
  });
}
