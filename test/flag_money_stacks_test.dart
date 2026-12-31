import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/items/flag.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/money.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final cashFirst in [false, true]) {
    test(
      'consolidation keeps cash separate from flags (cash first $cashFirst)',
      () {
        final loot = <Item>[
          if (cashFirst) Money(100),
          Flag('FLAG_US', stackSize: 2),
          Money(25),
          Flag('FLAG_RAINBOW'),
          Flag('FLAG_US'),
          if (!cashFirst) Money(100),
        ];

        consolidateLoot(loot);

        expect(loot, hasLength(3));
        expect(loot.whereType<Money>().single.stackSize, 125);
        expect(
          {
            for (final flag in loot.whereType<Flag>())
              flag.typeName: flag.stackSize,
          },
          {'FLAG_RAINBOW': 1, 'FLAG_US': 3},
        );
      },
    );
  }
}
