import 'package:lcs_new_age/content/map_document.dart';
import 'package:lcs_new_age/content/map_format.dart';
import 'package:lcs_new_age/engine/installation.dart';
import 'package:xml/xml.dart';

typedef ReadText = Future<String> Function(String path);
typedef ReadBytes = Future<List<int>> Function(String path);
typedef DefinitionKey = (String, String);

/// The engine constructs Dart objects only after all XML layers validate.
/// Ordering matters for random choices, so replace definitions in place.
class ContentCatalog {
  ContentCatalog._(this._readBytes);

  final ReadBytes? _readBytes;
  final _maps = <String, MapDocument>{};
  Map<String, MapDocument> get maps => Map.unmodifiable(_maps);

  static const tables = {
    'clothing': 'clothingtype',
    'armor_upgrades': 'armorupgrade',
    'loot': 'loottype',
    'flags': 'flagtype',
    'creatures': 'creaturetype',
    'weapons': 'weapontype',
    'ammo': 'ammotype',
    'vehicles': 'vehicletype',
    'oubliette': 'shop',
    'deptstore': 'shop',
    'armsdealer': 'shop',
    'pawnshop': 'shop',
  };

  final _entries = <DefinitionKey, XmlElement>{};
  final _sources = <DefinitionKey, String>{};
  final _loaded = <String>{};

  Iterable<XmlElement> get entries => _entries.values;
  Iterable<String> get layers => _loaded;
  XmlElement? lookup(String type, String id) => _entries[(type, id)];

  static Future<ContentCatalog> load(
    ReadText read, {
    String pack = '',
    ReadBytes? readBytes,
    void Function(String file)? onFile,
  }) async {
    final catalog = ContentCatalog._(readBytes);
    for (final table in tables.entries) {
      final file = '${table.key}.xml';
      onFile?.call(file);
      final root = await _read(read, 'assets/xml/$file');
      final elements = table.value == 'shop' ? [root] : root.childElements;
      if (elements.isEmpty) throw FormatException('$file is empty');
      for (final entry in elements) {
        if (entry.localName != table.value) {
          throw FormatException(
            '$file expected <${table.value}>, found <${entry.name}>',
          );
        }
        catalog._apply('add', entry, file);
      }
    }
    if (pack.isNotEmpty) {
      await catalog._loadLayer(pack, read, <String>{}, onFile);
    }
    catalog._validateReferences();
    return catalog;
  }

  static Future<XmlElement> _read(ReadText read, String path) async {
    try {
      return XmlDocument.parse(await read(path)).rootElement;
    } catch (error) {
      throw FormatException('$path — $error');
    }
  }

  Future<void> _loadLayer(
    String name,
    ReadText read,
    Set<String> stack,
    void Function(String file)? onFile,
  ) async {
    if (name.isEmpty) throw const FormatException('Missing pack name');
    Installation(name); // Also checks included names before constructing paths.
    if (!stack.add(name)) {
      throw FormatException(
        'Circular pack reference: ${[...stack, name].join(" -> ")}',
      );
    }
    if (_loaded.contains(name)) {
      stack.remove(name);
      return;
    }
    final file = 'mods/$name.xml';
    onFile?.call(file);
    final root = await _read(read, 'assets/$file');
    if (root.name.toString() != 'pack' || root.getAttribute('format') != '1') {
      throw FormatException('$file must start with <pack format="1">');
    }
    var hasChanges = false;
    final sites = <String>{};
    for (final operation in root.childElements) {
      final action = operation.name.toString();
      if (action == 'include') {
        if (hasChanges || operation.childElements.isNotEmpty) {
          throw FormatException(
            '$file expects empty <include> tags before changes',
          );
        }
        await _loadLayer(
          operation.getAttribute('pack') ?? '',
          read,
          stack,
          onFile,
        );
        continue;
      }
      hasChanges = true;
      if (action == 'map') {
        final archive = operation.getAttribute('archive') ?? '';
        if (operation.childElements.isNotEmpty ||
            !RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_-]*\.zip$').hasMatch(archive)) {
          throw FormatException(
            '$file needs a map ZIP filename in <map archive="…"/>',
          );
        }
        final loader = _readBytes;
        if (loader == null) throw FormatException('No map reader for $archive');
        final MapDocument document;
        try {
          onFile?.call('mods/$archive');
          document = MapDocument.fromZip(await loader('assets/mods/$archive'));
        } catch (error) {
          throw FormatException('$file ($archive) — $error');
        }
        if (!siteForMap.containsKey(document.name)) {
          throw FormatException(
            '$file ($archive) — unknown site ${document.name}',
          );
        }
        if (!sites.add(document.name)) {
          throw FormatException('$file has two maps for ${document.name}');
        }
        _maps[document.name] = document;
        continue;
      }
      if (!const {'add', 'replace', 'patch'}.contains(action) ||
          operation.childElements.isEmpty) {
        throw FormatException('$file has an unknown or empty <$action> block');
      }
      for (final entry in operation.childElements) {
        _apply(action, entry, file);
      }
    }
    stack.remove(name);
    _loaded.add(name);
  }

  void _apply(String action, XmlElement entry, String source) {
    final type = entry.name.toString();
    if (!tables.containsValue(type)) {
      throw FormatException('$source has unknown definition <$type>');
    }
    final attr = type == 'shop' ? 'name' : 'idname';
    final id = entry.getAttribute(attr);
    if (id == null || id.trim().isEmpty || id != id.trim()) {
      throw FormatException('$source needs a valid $attr on <$type>');
    }
    final key = (type, id);
    final existing = _entries[key];
    if (action == 'add' && existing != null) {
      throw FormatException('$source duplicates $id from ${_sources[key]}');
    }
    if (action != 'add' && existing == null) {
      throw FormatException('$source cannot $action missing <$type> $id');
    }
    if (action == 'patch') {
      if (entry.childElements.isEmpty) {
        throw FormatException('$source has an empty patch for $id');
      }
      // A repeated field such as <attack> is one ordered list. Never append
      // new attacks accidentally or leave the previous list in the object.
      final patched = existing!.copy();
      final fields = <String, List<XmlElement>>{};
      for (final field in entry.childElements) {
        (fields[field.name.toString()] ??= []).add(field.copy());
      }
      for (final field in fields.entries) {
        final old = patched.findElements(field.key).toList();
        if (old.isEmpty) {
          throw FormatException(
            '$source cannot patch missing <${field.key}> on $id. Use replace to add fields.',
          );
        }
        final first = patched.children.indexOf(old.first);
        for (final previous in old) {
          previous.remove();
        }
        patched.children.insertAll(first, field.value);
      }
      _entries[key] = patched;
    } else {
      _entries[key] = entry;
    }
    _sources[key] = source;
  }

  void _validateReferences() {
    // The item serializer uses a bare ID, even though the catalog keys
    // include the kind. Two kinds cannot claim the same serialized name.
    const itemKinds = {
      'loottype',
      'flagtype',
      'clothingtype',
      'weapontype',
      'ammotype',
    };
    final itemIds = <String, String>{};
    final cartridges = {
      for (final entry in entries.where((e) => e.localName == 'ammotype'))
        entry.getElement('cartridge')?.innerText,
    };
    for (final pair in _entries.entries) {
      final (type, id) = pair.key;
      final element = pair.value;
      Never invalid(String error) =>
          throw FormatException('${_sources[pair.key]} ($id) — $error');
      void check(String table, String value) {
        if (!_entries.containsKey((table, value))) {
          invalid('missing <$table> $value');
        }
      }

      if (itemKinds.contains(type)) {
        final previous = itemIds[id];
        if (previous != null) {
          invalid('item ID is shared by <$previous> and <$type>');
        }
        itemIds[id] = type;
      }

      switch (type) {
        case 'flagtype':
          final asset = element.getElement('asset')?.innerText;
          if (asset == null ||
              !RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_.-]*\.svg$').hasMatch(asset)) {
            invalid('expected an SVG filename in <asset>');
          }
        case 'creaturetype':
          for (final w in element.findElements('weapon')) {
            if (w.innerText != 'CIVILIAN' && w.innerText.isNotEmpty) {
              check('weapontype', w.innerText);
            }
          }
          for (final a in element.findElements('armor')) {
            if (a.innerText.isNotEmpty) check('clothingtype', a.innerText);
          }
        case 'weapontype':
          for (final c in element.findAllElements('cartridge')) {
            if (!cartridges.contains(c.innerText)) {
              invalid('no ammunition for ${c.innerText}');
            }
          }
        case 'clothingtype':
          for (final child in element.childElements) {
            switch (child.localName) {
              case 'modification_of':
                check('clothingtype', child.innerText);
              case 'intrinsic_armor' || 'armor_allowed':
                check('armorupgrade', child.innerText);
              case 'appropriate_weapon':
                check('weapontype', child.innerText);
            }
          }
        case 'shop':
          for (final item in element.findAllElements('item')) {
            final kind = item.getElement('class')?.innerText;
            final target = item.getElement('type')?.innerText;
            final table = switch (kind) {
              'WEAPON' => 'weapontype',
              'AMMO' || 'CLIP' => 'ammotype',
              'ARMOR' => 'clothingtype',
              'LOOT' => 'loottype',
              _ => invalid('unknown shop class $kind'),
            };
            if (target == null) invalid('item has no <type>');
            check(table, target);
            final price = item.getElement('price')?.innerText;
            if ((price != null && int.tryParse(price) == null) ||
                (price == null && kind != 'WEAPON' && kind != 'AMMO')) {
              invalid('invalid price for $target');
            }
          }
      }
    }
    _validateClothingInheritance();
  }

  /// Parent references were checked above. A chain may point forward, but
  /// cannot reach itself, even via a parent supplied by another layer.
  void _validateClothingInheritance() {
    final complete = <String>{};
    final visiting = <String>{};
    void visit(String id) {
      if (complete.contains(id)) return;
      if (!visiting.add(id)) {
        final source = _sources[('clothingtype', id)];
        final chain = [...visiting, id].join(' -> ');
        throw FormatException(
          '$source — circular clothing inheritance: $chain',
        );
      }
      for (final reference in lookup(
        'clothingtype',
        id,
      )!.findElements('modification_of')) {
        visit(reference.innerText);
      }
      visiting.remove(id);
      complete.add(id);
    }

    for (final (kind, id) in _entries.keys) {
      if (kind == 'clothingtype') visit(id);
    }
  }
}
