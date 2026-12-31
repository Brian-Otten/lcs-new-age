import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/items/money.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('saved cash can load before a Money object has been created', () {
    final item = Item.fromJson({'typeName': 'MONEY', 'stackSize': 125});
    expect(item, isA<Money>());
    expect(item.stackSize, 125);
    expect(item.type.isMoney, isTrue);
  });

  test('the generic constructor preserves the count for every item type', () {
    expect(Item('MONEY', stackSize: 50).stackSize, 50);
    for (final id in itemTypes.keys) {
      final item = Item(id, stackSize: 3);
      expect(item.stackSize, 3, reason: id);
      expect(Item.fromJson(item.toJson()).stackSize, 3, reason: id);
    }
  });
}
