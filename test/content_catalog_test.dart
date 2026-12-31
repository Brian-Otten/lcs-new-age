import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/content/content_catalog.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/clothing_type_xml.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:xml/xml.dart';

void main() {
  final base = <String, String>{};
  setUpAll(() async {
    for (final name in ContentCatalog.tables.keys) {
      final path = 'assets/xml/$name.xml';
      base[path] = await File(path).readAsString();
    }
  });

  Future<ContentCatalog> load(
    Map<String, String> mods, {
    String pack = 'example',
  }) {
    return ContentCatalog.load((path) async {
      if (base.containsKey(path)) return base[path]!;
      final name = path.split('/').last.split('.').first;
      return '<pack format="1">${mods[name] ?? (throw StateError("No such mod"))}</pack>';
    }, pack: pack);
  }

  test(
    'unmodified load preserves every definition and its original order',
    () async {
      final catalog = await load({}, pack: '');
      final original = <String>[];
      for (final text in base.values) {
        final root = XmlDocument.parse(text).rootElement;
        for (final element
            in root.localName == 'shop' ? [root] : root.childElements) {
          original.add(element.toXmlString());
        }
      }
      expect(
        catalog.entries.map((e) => e.toXmlString()),
        orderedEquals(original),
      );
      expect(catalog.layers, isEmpty);
    },
  );

  test(
    'dependencies resolve once, later layers patch without mutating defaults',
    () async {
      final vanilla = await load({}, pack: '');
      final mod = await load({
        'example': '''
        <include pack="left"/><include pack="right"/>
        <patch><loottype idname="LOOT_DEMO"><name>Renamed</name></loottype></patch>
      ''',
        'left': '<include pack="common"/>',
        'right': '<include pack="common"/>',
        'common': '''
        <add><loottype idname="LOOT_DEMO"><name>Demo</name><fencevalue>3</fencevalue></loottype></add>
      ''',
      });
      expect(mod.layers, ['common', 'left', 'right', 'example']);
      expect(vanilla.lookup('loottype', 'LOOT_DEMO'), isNull);
      final edited = mod.lookup('loottype', 'LOOT_DEMO')!;
      expect(edited.getElement('name')!.innerText, 'Renamed');
      expect(edited.getElement('fencevalue')!.innerText, '3');
      expect(mod.entries.length, vanilla.entries.length + 1);
    },
  );

  test(
    'repeated fields form a list and replacement keeps selection order',
    () async {
      final vanilla = await load({}, pack: '');
      final mod = await load({
        'example': '''
        <replace><loottype idname="LOOT_CHEAPJEWELRY"><name>Test</name></loottype></replace>
        <patch>
          <weapontype idname="WEAPON_22_REVOLVER">
            <attack preset="PISTOL_WHIP"/>
          </weapontype>
        </patch>
      ''',
      });
      final weapon = mod.lookup('weapontype', 'WEAPON_22_REVOLVER')!;
      expect(weapon.findElements('attack'), hasLength(1));
      expect(
        weapon.getElement('attack')!.getAttribute('preset'),
        'PISTOL_WHIP',
      );
      expect(mod.lookup('loottype', 'LOOT_CHEAPJEWELRY')!.innerText, 'Test');
      expect(
        mod.entries.map((e) => e.getAttribute('idname')),
        orderedEquals(vanilla.entries.map((e) => e.getAttribute('idname'))),
      );
    },
  );

  test(
    'clothing can inherit from a later entry in the finished pack',
    () async {
      final catalog = await load({
        'example': '''
        <add>
          <clothingtype idname="CHILD">
            <modification_of>PARENT</modification_of>
            <name>Child</name>
          </clothingtype>
          <clothingtype idname="PARENT"><name>Parent</name><durability>9</durability></clothingtype>
        </add>
        <patch><clothingtype idname="PARENT"><durability>12</durability></clothingtype></patch>
      ''',
      });
      final clothing = ClothingType('CHILD');
      addTearDown(() {
        clothingTypes.remove('CHILD');
        itemTypes.remove('CHILD');
      });
      XmlElement resolve(String id) => catalog.lookup('clothingtype', id)!;
      parseClothingType(clothing, resolve('CHILD'), resolve);
      expect(clothing.name, 'Child');
      expect(clothing.durability, 12);
    },
  );

  const mistakes = <String, String>{
    'Circular pack': '<include pack="example"/>',
    'Missing pack': '<include/>',
    'unknown definition': '<add><mystery idname="X"/></add>',
    'duplicates': '<add><weapontype idname="WEAPON_NONE"/></add>',
    'item ID is shared':
        '<add><loottype idname="WEAPON_NONE"><name>Bad</name></loottype></add>',
    'circular clothing inheritance': '''
      <add>
        <clothingtype idname="A"><modification_of>B</modification_of></clothingtype>
        <clothingtype idname="B"><modification_of>A</modification_of></clothingtype>
      </add>
    ''',
    'SVG filename':
        '<add><flagtype idname="BAD"><asset>../name.svg</asset></flagtype></add>',
    'cannot replace': '<replace><loottype idname="ABSENT"/></replace>',
    'cannot patch missing <typo>':
        '<patch><weapontype idname="WEAPON_NONE"><typo>bad</typo></weapontype></patch>',
    'missing <clothingtype>':
        '<add><creaturetype idname="TEST"><armor>NO_CLOTHES</armor></creaturetype></add>',
    'missing <weapontype>':
        '<add><shop name="TEST"><department><item><class>WEAPON</class><type>NO_ITEM</type></item></department></shop></add>',
    'no ammunition':
        '<add><weapontype idname="TEST"><attack><cartridge>NONE</cartridge></attack></weapontype></add>',
  };
  for (final mistake in mistakes.entries) {
    test('report the faulty definition — ${mistake.key}', () async {
      await expectLater(
        load({'example': mistake.value}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains(mistake.key),
          ),
        ),
      );
    });
  }

  test(
    'a malformed layer reports its filename and fails before activation',
    () async {
      await expectLater(
        load({'example': '<add>'}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('mods/example.xml'),
          ),
        ),
      );
      await expectLater(
        load({'example': '<include pack="../another"/>'}),
        throwsFormatException,
      );
    },
  );
}
