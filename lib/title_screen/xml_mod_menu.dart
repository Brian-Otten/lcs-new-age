import 'dart:convert';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/modding/mod_examples.dart';
import 'package:lcs_new_age/modding/mod_library.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/interface_options.dart';

String _clip(String s, int width) {
  final clean = s.replaceAll(RegExp(r'[\r\n\t]'), ' ');
  return clean.length > width ? '${clean.substring(0, width - 3)}...' : clean;
}

Future<bool> _confirm(String title, String detail) async {
  erase();
  mvaddstrc(8, 4, yellow, _clip(title, 72));
  mvaddstrc(10, 4, lightGray, _clip(detail, 72));
  addOptionText(13, 4, 'Y', 'Y - Yes');
  addOptionText(13, 24, 'N', 'N - Cancel');
  return await getKey() == Key.y;
}

Future<void> _problem(String message) async {
  erase();
  mvaddstrc(4, 4, yellow, 'XML MODS   /   No changes applied');
  setColor(lightGray);
  addparagraph(7, 4, _clip(message, 480), x2: 74, y2: 16);
  addOptionText(19, 4, 'Enter', 'Enter - Return to the draft');
  await getKey();
}

Future<List<XmlMod>> _pick() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['xml'],
    allowMultiple: true,
    withData: true,
    dialogTitle: 'Import XML mods',
  );
  if (result == null) return [];
  final selected = <XmlMod>[];
  int size = 0;
  for (final file in result.files) {
    final bytes = file.bytes;
    if (bytes == null) throw FormatException('Could not read ${file.name}.');
    size += bytes.length;
    if (size > XmlMod.maxBytes) {
      throw const FormatException('Select up to 2 MB of XML at once.');
    }
    try {
      selected.add(XmlMod.parse(file.name, utf8.decode(bytes)));
    } on FormatException catch (error) {
      throw FormatException('${file.name} - ${error.message}');
    }
  }
  return selected;
}

Future<List<XmlMod>> _paste() async {
  final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
  if (text == null || text.isEmpty) {
    throw const FormatException('Copy XML text first or import a file with I.');
  }
  final mod = XmlMod.parse('clipboard.xml', text);
  // A wrapped mod already has its own persistent identity. Raw XML uses the
  // table name, so pasting a revision updates its previous entry.
  final name = mod.id == 'clipboard' ? mod.records.keys.first.table : mod.id;
  return [XmlMod.parse('$name.xml', text)];
}

Future<void> _details(ModDraft draft, int selected) async {
  final entry = draft.entries[selected];
  final mod = entry.mod;
  final rows = mod.records.keys.toList();
  const length = 13;
  final pages = (rows.length + length - 1) ~/ length;
  final others = <XmlKey, List<String>>{};
  for (final e in draft.entries.where((e) => e != entry && e.enabled)) {
    for (final key in e.mod.records.keys) {
      (others[key] ??= []).add(e.mod.name);
    }
  }
  int page = 0;
  while (true) {
    erase();
    mvaddstrc(1, 3, lightGreen, _clip(mod.name, 73));
    mvaddstrc(
      2,
      3,
      midGray,
      _clip('${mod.filename}    ${mod.id}    ${mod.version}', 73),
    );
    mvaddstrc(
      4,
      3,
      lightGray,
      'Table             Record                          Also edited by',
    );
    int y = 5;
    for (final row in rows.skip(page * length).take(length)) {
      final overlap = others[row];
      mvaddstrc(y, 3, white, _clip(row.table, 17));
      mvaddstrc(y, 21, lightGray, _clip(row.id, 31));
      if (overlap != null) {
        mvaddstrc(y, 53, yellow, _clip(overlap.join(', '), 24));
      }
      y++;
    }
    mvaddstrc(
      19,
      3,
      midGray,
      'Later files take priority when they change the same field.',
    );
    if (pages > 1) addPageButtons(y: 21, x: 3, current: page + 1, max: pages);
    addBackButton(y: 23, x: 3);
    final key = await getKey();
    if (isBackKey(key)) return;
    if (isPageUp(key)) page = (page - 1) % pages;
    if (isPageDown(key)) page = (page + 1) % pages;
  }
}

Future<List<XmlMod>> _example() async {
  while (true) {
    erase();
    mvaddstrc(0, 3, lightGreen, 'XML MODS   /   Examples');
    mvaddstrc(
      2,
      3,
      lightGray,
      'Pick a mod to add it to your draft. Export it with E to edit a copy.',
    );
    for (final (i, sample) in ModExample.values.indexed) {
      final y = 5 + i * 3;
      final key = '${i + 1}';
      addOptionText(y, 3, key, '$key - ${sample.title}');
      mvaddstrc(y + 1, 7, midGray, sample.summary);
      registerMouseRegion(y, 3, 74, 2, key);
    }
    mvaddstrc(
      19,
      3,
      lightGray,
      'After adding a mod, press Enter to apply it or Esc to discard your draft.',
    );
    addBackButton(y: 23, x: 3);
    final key = await getKey();
    if (isBackKey(key)) return [];
    final index = key - Key.num1;
    if (index >= 0 && index < ModExample.values.length) {
      return [await ModExample.values[index].load()];
    }
  }
}

Future<String?> _backup(ModDraft draft) async {
  while (true) {
    erase();
    mvaddstrc(0, 3, lightGreen, 'XML MODS   /   Library backup');
    mvaddstrc(
      3,
      3,
      lightGray,
      'Keep a copy of the XML, load order and enabled settings in one JSON file.',
    );
    mvaddstrc(
      5,
      3,
      midGray,
      'Includes the current draft. Campaign saves and presets are separate.',
    );
    addOptionText(
      9,
      3,
      'E',
      'E - Export ${draft.entries.length} files as a backup',
      enabledWhen: draft.entries.isNotEmpty,
    );
    addOptionText(11, 3, 'I', 'I - Restore a backup to this draft');
    mvaddstrc(
      15,
      3,
      midGray,
      'Restoring replaces the draft. Review the list before applying it.',
    );
    addBackButton(y: 23, x: 3);
    final key = await getKey();
    if (isBackKey(key)) return null;
    if (key == Key.e && draft.entries.isNotEmpty) {
      await FileSaver.instance.saveFile(
        name: 'new-age-mod-library.json',
        bytes: utf8.encode(draft.backup()),
      );
      return 'Exported the XML mod library.';
    }
    if (key == Key.i) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
        dialogTitle: 'Restore XML mod library backup',
      );
      if (result == null) continue;
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        throw const FormatException('Could not read the backup.');
      }
      final list = ModDraft.readBackup(bytes);
      if (await _confirm(
        'Replace this draft with ${list.length} files from the backup?',
        'You can still cancel with Esc at the mod list.',
      )) {
        draft.replace(list);
        return 'Backup staged. Press Enter to validate and apply.';
      }
    }
  }
}

/// Edits happen at the title screen, never during a running campaign.
/// A draft may be temporarily inconsistent while dependencies are being added.
Future<void> xmlModMenu({ModLibrary? library}) async {
  final manager = library ?? xmlMods;
  final draft = ModDraft(manager.installed);
  final entries = draft.entries;
  const length = 9;
  int selected = 0;
  String? status = manager.warning;
  if (status != null) await _problem(status);
  while (true) {
    erase();
    selected = selected.clamp(0, max(0, entries.length - 1));
    final current = entries.isEmpty ? null : entries[selected];
    final page = selected ~/ length;
    final pages = (entries.length + length - 1) ~/ length;
    final enabled = entries.where((e) => e.enabled).length;
    final kb = (entries.fold<int>(0, (n, e) => n + e.mod.size) / 1024).ceil();
    final overlaps = draft.overlaps;
    mvaddstrc(0, 3, lightGreen, 'XML MODS');
    mvaddstrc(0, 18, lightGray, '$enabled enabled   $kb / 2048 KB');
    if (draft.dirty) mvaddstrc(0, 60, yellow, 'Unsaved changes');
    addOptionText(2, 3, 'I', 'I - Import XML');
    addOptionText(2, 23, 'P', 'P - Paste XML');
    addOptionText(2, 42, 'B', 'B - Disable all', enabledWhen: enabled > 0);
    addOptionText(
      2,
      61,
      'C',
      'C - Clear list',
      enabledWhen: entries.isNotEmpty || manager.warning != null,
    );
    if (current == null) {
      mvaddstrc(
        5,
        3,
        white,
        'Load a local XML file or paste a mod. You can select multiple files.',
      );
      mvaddstrc(
        7,
        3,
        midGray,
        'For example, this changes the price of a safehouse generator to \$500.',
      );
      mvaddstrc(9, 5, lightGreen, '<economy>');
      mvaddstrc(10, 5, lightGreen, '  <price idname="generator" value="500"/>');
      mvaddstrc(11, 5, lightGreen, '</economy>');
      mvaddstrc(
        14,
        3,
        lightGray,
        'Press Enter to check the files, save the list and apply the changes.',
      );
      mvaddstrc(
        16,
        3,
        midGray,
        'Mods stay in this browser or installation. Keep your original files.',
      );
    } else {
      mvaddstrc(
        4,
        3,
        midGray,
        'Key   State   Mod name                              Version      Records',
      );
      for (int i = 0; i < length && page * length + i < entries.length; i++) {
        final index = page * length + i;
        final e = entries[index];
        final row = 5 + i;
        final key = '${i + 1}';
        mvaddstrc(
          row,
          2,
          index == selected ? lightGreen : blue,
          index == selected ? '> $key' : '  $key',
        );
        mvaddstrc(
          row,
          9,
          e.enabled ? lightGreen : midGray,
          e.enabled ? 'On' : 'Off',
        );
        mvaddstrc(
          row,
          17,
          index == selected ? white : lightGray,
          _clip(e.mod.name, 36),
        );
        mvaddstrc(row, 55, midGray, _clip(e.mod.version, 11));
        mvaddstrc(row, 68, lightGray, '${e.mod.records.length}');
        registerMouseRegion(row, 2, 75, 1, key);
      }
      if (pages > 1) {
        addPageButtons(y: 14, x: 3, current: page + 1, max: pages, short: true);
      }
      mvaddstrc(
        14,
        40,
        overlaps > 0 ? yellow : midGray,
        overlaps > 0
            ? '$overlaps shared records. See details.'
            : 'Later files take priority.',
      );
      mvaddstrc(
        16,
        3,
        lightGray,
        _clip('${current.mod.filename}   /   ID ${current.mod.id}', 74),
      );
      addOptionText(17, 3, 'T', current.enabled ? 'T - Disable' : 'T - Enable');
      addOptionText(17, 23, 'U', 'U - Move up', enabledWhen: selected > 0);
      addOptionText(
        17,
        42,
        'D',
        'D - Move down',
        enabledWhen: selected + 1 < entries.length,
      );
      addOptionText(18, 3, 'V', 'V - Details');
      addOptionText(18, 23, 'E', 'E - Export file');
      addOptionText(18, 42, 'R', 'R - Remove');
    }
    addOptionText(21, 3, 'S', 'S - Examples');
    addOptionText(21, 23, 'X', 'X - Export XML kit');
    addOptionText(21, 49, 'K', 'K - Library backup');
    mvaddstrc(
      20,
      3,
      status != null ? yellow : midGray,
      _clip(
        status ?? 'Enabled mods affect both new and existing campaigns.',
        74,
      ),
    );
    addOptionText(
      23,
      3,
      'Enter',
      draft.dirty ? 'Enter - Apply and return' : 'Enter - Return',
    );
    addOptionText(23, 50, 'Esc', 'Esc - Cancel');
    final key = await getKey();
    status = null;
    try {
      if (key == Key.enter) {
        if (draft.dirty) await manager.apply(draft);
        return;
      }
      if (key == Key.escape) return;
      if (key == Key.k) {
        status = await _backup(draft);
        continue;
      }
      if (key == Key.x) {
        await FileSaver.instance.saveFile(
          name: 'new-age-xml-kit.zip',
          bytes: await buildModKit(),
          mimeType: MimeType.zip,
        );
        status =
            'Exported stock XML, sample mods and guides. Open mods/README.md.';
        continue;
      }
      if (key == Key.i || key == Key.p || key == Key.s) {
        final imports = await switch (key) {
          Key.i => _pick(),
          Key.p => _paste(),
          _ => _example(),
        };
        if (imports.isEmpty) continue;
        final replacements = imports
            .where((m) => entries.any((e) => e.mod.id == m.id))
            .toList();
        if (replacements.isNotEmpty &&
            !await _confirm(
              'Update ${replacements.length} installed file(s)?',
              replacements.map((m) => m.id).join(', '),
            )) {
          continue;
        }
        draft.install(imports);
        selected = entries.indexWhere((e) => e.mod.id == imports.first.id);
        status =
            'Staged ${imports.length} file(s). Press Enter to validate and apply.';
        continue;
      }
      if (key == Key.c && (entries.isNotEmpty || manager.warning != null)) {
        if (await _confirm(
          'Clear the entire XML mod list?',
          'Your original files and saved campaigns will stay on disk.',
        )) {
          draft.clear();
        }
        continue;
      }
      if (current == null) continue;
      if (key >= Key.num1 && key <= Key.num9) {
        final index = page * length + key - Key.num1;
        if (index < entries.length) selected = index;
      } else if (isPageDown(key)) {
        selected = ((page + 1) % pages) * length;
      } else if (isPageUp(key)) {
        selected = ((page - 1) % pages) * length;
      } else if (key == Key.upArrow || key == Key.downArrow) {
        selected = (selected + (key == Key.upArrow ? -1 : 1)) % entries.length;
      } else if (key == Key.t || key == Key.space) {
        draft.toggle(selected);
      } else if (key == Key.u || key == Key.d) {
        final pos = (selected + (key == Key.u ? -1 : 1)).clamp(
          0,
          entries.length - 1,
        );
        draft.move(selected, pos);
        selected = pos;
      } else if (key == Key.b) {
        draft.disableAll();
      } else if (key == Key.r) {
        if (await _confirm(
          'Remove ${current.mod.name}?',
          'This removes the installed copy only.',
        )) {
          draft.remove(selected);
        }
      } else if (key == Key.v) {
        await _details(draft, selected);
      } else if (key == Key.e) {
        await FileSaver.instance.saveFile(
          name: current.mod.filename,
          bytes: utf8.encode(current.mod.source),
        );
        status = 'Exported ${current.mod.filename}.';
      }
    } catch (error) {
      await _problem(modError(error));
    }
  }
}
