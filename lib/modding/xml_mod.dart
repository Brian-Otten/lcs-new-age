import 'dart:convert';

import 'package:archive/archive.dart' show getCrc32;
import 'package:xml/xml.dart';

/// The native XML root maps to the row element, without a file naming rule.
/// A shop is one record, identified by its name on the root.
const xmlRows = {
  'clothes': 'clothingtype',
  'armorupgrades': 'armorupgrade',
  'loot': 'loottype',
  'flags': 'flagtype',
  'creatures': 'creaturetype',
  'weapons': 'weapontype',
  'ammos': 'ammotype',
  'vehicles': 'vehicletype',
  'shop': 'shop',
  'economy': 'price',
  'juiceRanks': 'rank',
  'siteNews': 'site',
  'newsWeights': 'action',
  'encounters': 'pool',
  'siteLoot': 'table',
  'origins': 'question',
  'sites': 'site',
  'world': 'city',
  'maps': 'map',
  'variants': 'variant',
  'backgrounds': 'background',
  'worldConditions': 'condition',
  'gameplay': 'rule',
  'scenarios': 'scenario',
  'courses': 'course',
  'residents': 'personality',
  'patientVisits': 'visit',
  'securityPosts': 'post',
  'siteRewards': 'cache',
  'pursuits': 'pursuit',
  'crimes': 'crime',
  'disguises': 'code',
  'siegeUnits': 'unit',
  'fundraising': 'activity',
};

typedef XmlKey = ({String table, String id});

String xmlLabel(XmlElement e, String key, int max, {String? or}) {
  final value = (e.getAttribute(key) ?? or ?? '').trim();
  if (value.isEmpty ||
      value.length > max ||
      value.codeUnits.any((unit) => unit < 32 || unit == 127)) {
    throw FormatException(
      'Expected $key of 1 to $max characters on <${e.localName}>.',
    );
  }
  return value;
}

int xmlInt(XmlElement e, String key, int min, int max, {int? or}) {
  final raw = e.getAttribute(key);
  if (raw == null && or != null) return or;
  final n = int.tryParse(raw ?? '', radix: 10);
  if (n == null || n < min || n > max) {
    throw FormatException(
      'Expected $key from $min to $max in <${e.localName}>.',
    );
  }
  return n;
}

bool xmlBool(XmlElement e, String key, {required bool or}) {
  final text = e.getAttribute(key);
  if (text == null) return or;
  final value = bool.tryParse(text);
  if (value == null) {
    throw FormatException(
      'Expected true or false for $key in <${e.localName}>.',
    );
  }
  return value;
}

/// One importable UTF-8 file. Keep its exact source for export and updates.
class XmlMod {
  XmlMod._(
    this.filename,
    this.id,
    this.name,
    this.version,
    this.source,
    this.records,
    this.size,
    this.checksum,
  );

  factory XmlMod.parse(String filename, String source) {
    final bytes = utf8.encode(source);
    if (bytes.length > maxBytes) {
      throw const FormatException('XML exceeds the 2 MB library limit.');
    }
    if (filename.length > 128 ||
        !filename.toLowerCase().endsWith('.xml') ||
        filename.contains(RegExp(r'[/\\:\x00-\x1f]'))) {
      throw const FormatException('Choose a local .xml file.');
    }
    if (RegExp(
      r'<!\s*(DOCTYPE|ENTITY)',
      caseSensitive: false,
    ).hasMatch(source)) {
      throw const FormatException(
        'XML must not contain document types or entity declarations.',
      );
    }
    final doc = XmlDocument.parse(source);
    final root = doc.childElements.singleOrNull;
    if (root == null) throw const FormatException('Expected one XML root.');
    void checkTree(XmlElement node, int depth) {
      if (depth > 24) throw const FormatException('XML is nested too deeply.');
      if (node.name.prefix != null ||
          node.attributes.any(
            (a) => a.name.prefix != null || a.localName == 'xmlns',
          )) {
        throw const FormatException('Use plain XML without namespaces.');
      }
      for (final child in node.childElements) {
        checkTree(child, depth + 1);
      }
    }

    checkTree(root, 0);
    final wrapped = root.localName == 'mod';
    final stem = filename.substring(0, filename.length - 4);
    final id = wrapped
        ? root.getAttribute('id') ?? ''
        : stem.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_.-]+'), '-');
    if (!_idPattern.hasMatch(id)) {
      throw const FormatException(
        'Use a mod ID or file name starting with a letter or digit and containing only letters, digits, dot, dash or underscore.',
      );
    }
    final name = wrapped ? (root.getAttribute('name') ?? id) : stem;
    final version = wrapped ? (root.getAttribute('version') ?? '') : '';
    if (name.trim().isEmpty ||
        name.length > 100 ||
        version.length > 30 ||
        '$name$version'.contains(RegExp(r'[\x00-\x1f]'))) {
      throw const FormatException('Invalid mod name or version.');
    }
    if (wrapped) {
      checkAttributes(root, const {'name', 'id', 'version'});
      checkContainer(root);
    }
    final records = <XmlKey, XmlElement>{};
    for (final table in wrapped ? root.childElements : [root]) {
      readTable(records, table);
    }
    if (records.isEmpty) {
      throw const FormatException('This mod has no definitions.');
    }
    return XmlMod._(
      filename,
      id,
      name,
      version,
      source,
      Map.unmodifiable(records),
      bytes.length,
      getCrc32(bytes).toRadixString(16).padLeft(8, '0'),
    );
  }

  static const maxBytes = 2 * 1024 * 1024;
  static const maxFiles = 64;
  final String filename;
  final String id;
  final String name;
  final String version;
  final String source;
  final Map<XmlKey, XmlElement> records;
  final int size;
  final String checksum;

  static final _idPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.-]{0,79}$');

  Map<String, Object> toJson() => {'file': filename, 'source': source};
}

void checkAttributes(XmlElement node, Set<String> allowed) {
  final seen = <String>{};
  for (final attr in node.attributes) {
    if (!allowed.contains(attr.localName) || !seen.add(attr.localName)) {
      throw FormatException(
        'Invalid attribute ${attr.localName} on <${node.localName}>.',
      );
    }
  }
}

void checkContainer(XmlElement node) {
  if (node.children.any(
    (c) => (c is XmlText || c is XmlCDATA) && c.value!.trim().isNotEmpty,
  )) {
    throw FormatException('Unexpected text in <${node.localName}>.');
  }
}

/// Parse both bundled files and mod files through the same keying rules.
void readTable(Map<XmlKey, XmlElement> output, XmlElement table) {
  final tag = table.localName;
  final entry = xmlRows[tag];
  if (entry == null) throw FormatException('Unknown XML table <$tag>.');
  final field = switch (tag) {
    'juiceRanks' => 'level',
    'shop' => 'name',
    _ => 'idname',
  };
  if (tag != 'shop') checkAttributes(table, const {});
  checkContainer(table);
  for (final row in tag == 'shop' ? [table] : table.childElements) {
    if (row.localName != entry) {
      throw FormatException(
        'Expected <$entry> in <$tag>, found <${row.localName}>.',
      );
    }
    final id = row.getAttribute(field) ?? '';
    if (!RegExp(r'^[A-Za-z0-9_.-]{1,96}$').hasMatch(id) || id == 'MONEY') {
      throw FormatException('Invalid $field "$id" in <$entry>.');
    }
    final key = (table: tag, id: id);
    if (output.containsKey(key)) {
      throw FormatException('Duplicate $tag entry "$id".');
    }
    final mode = row.getAttribute('mode');
    if (mode != null && mode != 'merge' && mode != 'replace') {
      throw FormatException('Expected mode="merge" or mode="replace" on $id.');
    }
    output[key] = row;
  }
}

/// Rebuild from immutable stock records every time. A row changes only the
/// fields it provides. Repeated fields (attacks, equipment, etc.) are a list.
/// Explicit "replace" starts over from the type's constructor defaults.
class XmlCatalog {
  XmlCatalog(this.records);
  final Map<XmlKey, XmlElement> records;

  Map<String, XmlElement> rows(String table) => {
    for (final entry in records.entries)
      if (entry.key.table == table) entry.key.id: entry.value,
  };

  String serialize(String table) => XmlElement(
    XmlName(table),
    const [],
    rows(table).values.map((row) => row.copy()),
  ).toXmlString();

  XmlCatalog apply(Iterable<XmlMod> packs) {
    final next = Map.of(records);
    for (final pack in packs) {
      for (final entry in pack.records.entries) {
        final key = entry.key;
        final row = entry.value;
        final previous = next[key];
        final mode =
            row.getAttribute('mode') ??
            switch (key.table) {
              'shop' ||
              'siteNews' ||
              'newsWeights' ||
              'economy' ||
              'maps' ||
              'gameplay' ||
              'siegeUnits' ||
              'disguises' ||
              'siteRewards' ||
              'securityPosts' ||
              'variants' ||
              'backgrounds' ||
              'worldConditions' ||
              'encounters' ||
              'siteLoot' => 'replace',
              _ => 'merge',
            };
        if (key.table == 'shop' && previous == null) {
          throw FormatException(
            '${pack.name} refers to unknown shop ${key.id}.',
          );
        }
        next[key] = previous == null || mode == 'replace'
            ? (row.copy()..removeAttribute('mode'))
            : _merge(previous, row);
      }
    }
    return XmlCatalog(next);
  }
}

const _groups = {
  'body_covering',
  'interrogation',
  'attributes',
  'skills',
  'stealing',
  'year',
  'colors',
};

XmlElement _merge(XmlElement before, XmlElement patch) {
  final result = before.copy();
  for (final attr in patch.attributes) {
    if (attr.localName != 'mode') {
      result.setAttribute(attr.localName, attr.value);
    }
  }
  final replaced = <String>{};
  int first = 0;
  for (final field in patch.childElements) {
    final name = field.localName;
    final old = result.findElements(name).toList();
    final keyedByName = const {
      'scenario',
      'course',
      'crime',
      'personality',
    }.contains(before.localName);
    if ((name == 'answer' && before.localName == 'question') ||
        (name == 'district' && before.localName == 'city') ||
        keyedByName) {
      final match = keyedByName ? 'idname' : 'id';
      final id = field.getAttribute(match);
      if (!replaced.add('$name.$id')) {
        throw FormatException('Duplicate $name ID "$id".');
      }
      final previous = old
          .where((a) => a.getAttribute(match) == id)
          .firstOrNull;
      if (previous == null) {
        result.children.add(field.copy());
      } else {
        final next = field.copy();
        for (final attr in previous.attributes) {
          if (next.getAttribute(attr.localName) == null) {
            next.setAttribute(attr.localName, attr.value);
          }
        }
        if (field.childElements.isEmpty) {
          next.children.addAll(previous.childElements.map((e) => e.copy()));
        }
        result.children[result.children.indexOf(previous)] = next;
      }
    } else if (name == 'drop') {
      result.children.insert(first++, field.copy());
    } else if (name == 'item' ||
        name == 'department' ||
        name == 'spawn' ||
        before.localName == 'cache' ||
        before.localName == 'post' ||
        before.localName == 'code' ||
        before.localName == 'variant') {
      result.children.add(field.copy());
    } else if ((_groups.contains(name) ||
            name == 'armor' && before.localName == 'armorupgrade') &&
        old.length == 1) {
      result.children[result.children.indexOf(old.single)] = _merge(
        old.single,
        field,
      );
    } else {
      if (replaced.add(name)) {
        for (final node in old) {
          node.remove();
        }
      }
      result.children.add(field.copy());
    }
  }
  return result;
}
