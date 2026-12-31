import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/modding/xml_validation.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

XmlMod mod(String source) => XmlMod.parse('test.xml', source);
void main() {
  setUpAll(ensureGameDataLoaded);
  tearDown(() => PreparedGameData.fromMods([]).publish());

  test('example XML puts a new item in the pawnshop and changes prices', () {
    final mod = XmlMod.parse(
      'neighborhood.xml',
      File('mods/neighborhood.xml').readAsStringSync(),
    );
    final before = shopTypes['PAWNSHOP']!.departments.length;
    PreparedGameData.fromMods([mod]).publish();
    expect(economy.upgrade(CompoundUpgrade.generator), 500);
    expect(economy.rent(SiteType.tenement), 100);
    final shop = shopTypes['PAWNSHOP']!;
    expect(shop.departments, hasLength(before + 1));
    final record = shop.departments.last.items.single;
    expect(record.itemId, 'LOOT_RECORD');
    expect(record.price(false), 15);
    expect(record.description, 'Used Vinyl Record');
  });

  test('every XML file in the bundle is importable as an ordinary mod', () {
    final mods = <XmlMod>[];
    for (final file in Directory('assets/xml').listSync().whereType<File>()) {
      if (!file.path.endsWith('.xml')) continue;
      final pack = XmlMod.parse(
        file.uri.pathSegments.last,
        file.readAsStringSync(),
      );
      validateModFields(pack);
      mods.add(pack);
    }
    final shopping = shopTypes['ARMSDEALER']!.departments.length;
    final original = weaponTypes['WEAPON_9MM_HANDGUN']!;
    final candidate = PreparedGameData.fromMods(mods);
    expect(weaponTypes['WEAPON_9MM_HANDGUN'], same(original));
    candidate.publish();
    expect(shopTypes['ARMSDEALER']!.departments, hasLength(shopping));
    expect(
      weaponTypes['WEAPON_9MM_HANDGUN']!.attacks,
      hasLength(original.attacks.length),
    );
  });

  test(
    'apply partial records, preserve unrelated fields, remove added types and keep money',
    () {
      final cash = Money(11);
      final revolver = weaponTypes['WEAPON_22_REVOLVER']!;
      final stockMask = economy.mask;
      final early = mod('''<mod id="first" name="Daily Special" version="1">
      <economy><price idname="mask" value="8"/></economy>
      <weapons><weapontype idname="WEAPON_22_REVOLVER"><price>35</price></weapontype></weapons>
      <loot><loottype idname="LOOT_RECORD"><name>Record</name><fencevalue>23</fencevalue></loottype></loot>
      </mod>''');
      final later = mod('''<weapons><weapontype idname="WEAPON_22_REVOLVER">
        <name>Special</name></weapontype></weapons>''');
      final next = PreparedGameData.fromMods([early, later]);
      expect(itemTypes.containsKey('LOOT_RECORD'), isFalse);
      expect(economy.mask, stockMask);
      next.publish();
      expect(economy.mask, 8);
      final changed = weaponTypes[revolver.idName]!;
      expect(changed.name, 'Special');
      expect(changed.price, 35);
      expect(changed.attacks.length, revolver.attacks.length);
      expect(Item('LOOT_RECORD').type, same(lootTypes['LOOT_RECORD']));
      expect(Item('LOOT_RECORD').fenceValue, 23);
      expect(cash.type, same(money));
      PreparedGameData.fromMods([]).publish();
      expect(weaponTypes[revolver.idName]!.price, revolver.price);
      expect(itemTypes.containsKey('LOOT_RECORD'), isFalse);
      expect(economy.mask, stockMask);
      expect(cash.type, same(money));
    },
  );

  test('clothing can inherit forward and repeated fields replace lists', () {
    final xml = mod('''<mod id="fashion"><clothes>
      <clothingtype idname="CLOTHING_CHILD"><modification_of>CLOTHING_NEW</modification_of><name>Kid</name></clothingtype>
      <clothingtype idname="CLOTHING_NEW"><name>Uniform</name><durability>79</durability></clothingtype>
      </clothes><creatures>
      <creaturetype idname="CREATURE_BOUNCER"><armor>CLOTHING_CHILD</armor><weapon>WEAPON_NONE</weapon></creaturetype>
      </creatures></mod>''');
    for (int i = 0; i < 2; i++) {
      PreparedGameData.fromMods([xml]).publish();
      expect(clothingTypes['CLOTHING_CHILD']!.durability, 79);
      final npc = creatureTypes['CREATURE_BOUNCER']!;
      expect(npc.armorTypeIds, ['CLOTHING_CHILD']);
      expect(npc.weaponTypeIds, ['WEAPON_NONE']);
      expect(npc.name, isNotEmpty);
    }
  });

  test('invalid input fails without leaking partial changes into live data', () {
    final before = clothingTypes['CLOTHING_CLOTHES'];
    final original = economy;
    for (final source in [
      '<nope/>',
      '<loot/>',
      '<loot><lol/></loot>',
      '<loot>',
      '<!DOCTYPE mod><loot/>',
      '<mod id="x"><creatures><creaturetype idname="C"><weapon>MISSING</weapon></creaturetype></creatures></mod>',
      '<flags><flagtype idname="FLAG_X"><asset>missing.svg</asset></flagtype></flags>',
      '<clothes><clothingtype idname="A"><modification_of>A</modification_of></clothingtype></clothes>',
      '<weapons><weapontype idname="WEAPON_NONE"><price>-5</price></weapontype></weapons>',
      '<weapons><weapontype idname="WEAPON_NONE"><pirce>22</pirce></weapontype></weapons>',
      '<shop name="PAWNSHOP"><item><class>WEAPON</class><type>X</type></item></shop>',
      '<economy><price idname="generator" value="-1"/></economy>',
      '<loot><loottype idname="MONEY"/></loot>',
      '<loot><loottype idname="WEAPON_NONE"><name>X</name></loottype></loot>',
      '<loot><loottype idname="X"/><loottype idname="X"/></loot>',
      '<juiceRanks><rank level="2" minJuice="999"/></juiceRanks>',
      '<newsWeights><action idname="typo" points="10"/></newsWeights>',
      '<creatures><creaturetype idname="X"><age>70-11</age></creaturetype></creatures>',
    ]) {
      expect(
        () => PreparedGameData.fromMods([mod(source)]),
        throwsFormatException,
        reason: source,
      );
      expect(clothingTypes['CLOTHING_CLOTHES'], same(before));
      expect(economy, same(original));
    }
  });
}
