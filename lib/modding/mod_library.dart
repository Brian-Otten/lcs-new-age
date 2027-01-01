import 'dart:convert';

import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/modding/xml_validation.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

final xmlMods = ModLibrary();

typedef InstalledMod = ({XmlMod mod, bool enabled});

/// A draft is private to the menu until the caller explicitly applies it.
/// Enabling or removing dependent mods can therefore be done in a single edit.
class ModDraft {
  ModDraft(Iterable<InstalledMod> source) : entries = source.toList();

  final List<InstalledMod> entries;
  bool dirty = false;

  static const backupFormat = 'new-age-xml-library-v1';
  // A JSON escape can expand one byte to six. Allow room for all file names.
  static const maxBackupBytes = 6 * XmlMod.maxBytes + 65536;

  String backup() {
    _checkLimits(entries);
    return jsonEncode({
      'format': backupFormat,
      'mods': _encodeEntries(entries),
    });
  }

  static List<InstalledMod> readBackup(List<int> bytes) {
    if (bytes.length > maxBackupBytes) {
      throw const FormatException('The mod backup exceeds the library limit.');
    }
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map<String, dynamic> || json['format'] != backupFormat) {
      throw const FormatException('Choose an XML mod library backup.');
    }
    final items = _readEntries(json['mods']);
    for (final item in items) {
      validateModFields(item.mod);
    }
    return items;
  }

  void replace(List<InstalledMod> items) {
    _checkLimits(items);
    entries
      ..clear()
      ..addAll(items);
    dirty = true;
  }

  void install(Iterable<XmlMod> imports) {
    final next = entries.toList();
    final added = <String>{};
    for (final pack in imports) {
      if (!added.add(pack.id)) {
        throw FormatException('Two selected files use the ID ${pack.id}.');
      }
      validateModFields(pack);
      final pos = next.indexWhere((e) => e.mod.id == pack.id);
      final entry = (mod: pack, enabled: true);
      if (pos == -1) {
        next.add(entry);
      } else {
        next[pos] = entry;
      }
    }
    replace(next);
  }

  void toggle(int i) {
    final item = entries[i];
    entries[i] = (mod: item.mod, enabled: !item.enabled);
    dirty = true;
  }

  void move(int i, int target) {
    if (target < 0 || target >= entries.length || target == i) return;
    entries.insert(target, entries.removeAt(i));
    dirty = true;
  }

  void remove(int i) {
    entries.removeAt(i);
    dirty = true;
  }

  void disableAll() {
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].enabled) toggle(i);
    }
  }

  void clear() {
    entries.clear();
    dirty = true;
  }

  int get overlaps {
    final seen = <XmlKey>{};
    int count = 0;
    for (final entry in entries.where((e) => e.enabled)) {
      for (final key in entry.mod.records.keys) {
        if (!seen.add(key)) count++;
      }
    }
    return count;
  }
}

List<Map<String, Object>> _encodeEntries(Iterable<InstalledMod> entries) => [
  for (final e in entries) {...e.mod.toJson(), 'enabled': e.enabled},
];

List<InstalledMod> _readEntries(Object? json) {
  if (json is! List || json.length > XmlMod.maxFiles) {
    throw const FormatException('Invalid mod library.');
  }
  final entries = <InstalledMod>[];
  int size = 0;
  for (final slot in json) {
    if (slot case {
      'file': String file,
      'source': String source,
      'enabled': bool enabled,
    }) {
      final mod = XmlMod.parse(file, source);
      size += mod.size;
      if (size > XmlMod.maxBytes) {
        throw const FormatException('The mod library exceeds 2 MB of XML.');
      }
      entries.add((mod: mod, enabled: enabled));
    } else {
      throw const FormatException('Invalid mod entry.');
    }
  }
  _checkLimits(entries);
  return entries;
}

void _checkLimits(List<InstalledMod> entries) {
  if (entries.length > XmlMod.maxFiles ||
      entries.fold<int>(0, (n, e) => n + e.mod.size) > XmlMod.maxBytes) {
    throw const FormatException(
      'The mod library can store up to 64 XML files and 2 MB in total.',
    );
  }
  if (entries.map((e) => e.mod.id).toSet().length != entries.length) {
    throw const FormatException('Duplicate mod IDs in this library.');
  }
}

/// Save the whole ordered list as one preference. Saves stay in their normal
/// storage and never supply executable code or XML to the game's loaders.
class ModLibrary {
  static const storageKey = 'newAgeXmlMods.v1';
  List<InstalledMod> _installed = const [];
  List<InstalledMod> get installed => _installed;
  Iterable<XmlMod> get active =>
      _installed.where((e) => e.enabled).map((e) => e.mod);
  Object? _previous;
  String? warning;

  Future<void> restore() async {
    // At launch the standard XML has already been published.
    _installed = const [];
    warning = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.get(storageKey);
      _previous = saved;
      if (saved == null) return;
      if (saved is! String) throw const FormatException('Invalid mod library.');
      _installed = List.unmodifiable(_readEntries(jsonDecode(saved)));
      if (active.isNotEmpty) PreparedGameData.fromMods(active).publish();
    } catch (error) {
      // Preserve recoverable sources, including invalid references after an
      // update. Do not write anything back without an explicit user choice.
      _installed = List.unmodifiable(
        _installed.map((e) => (mod: e.mod, enabled: false)),
      );
      warning = 'Mods paused. ${modError(error)}';
    }
  }

  Future<void> apply(ModDraft draft) async {
    final entries = List<InstalledMod>.unmodifiable(draft.entries);
    _checkLimits(entries);
    final data = PreparedGameData.fromMods(
      entries.where((e) => e.enabled).map((e) => e.mod),
    );
    final encoded = jsonEncode(_encodeEntries(entries));
    final prefs = await SharedPreferences.getInstance();
    // Do not overwrite another tab's changes with a stale draft.
    await prefs.reload();
    if (prefs.get(storageKey) != _previous) {
      throw const FormatException(
        'Another window changed the mod library. Reload this game before editing it.',
      );
    }
    if (!await prefs.setString(storageKey, encoded)) {
      throw const FormatException(
        'Storage is full. Free space or remove unused mods.',
      );
    }
    _previous = encoded;
    data.publish();
    _installed = entries;
    warning = null;
    draft.dirty = false;
  }
}

String modError(Object error) {
  if (error is FormatException) return error.message;
  return 'Could not load or store this selection. Check the files and available storage.';
}
