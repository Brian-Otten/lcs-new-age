import 'dart:convert';

import 'package:idb_shim/idb_browser.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Web backend backed by a single IndexedDB database with one object store
/// holding one record per save, keyed by gameId.
class WebStorage implements GameStorage {
  static const String _dbName = 'lcs_new_age';
  static const String _storeName = 'saves';
  static const int _version = 1;

  Database? _db;

  Database get _database => _db!;

  @override
  Future<void> init() async {
    final idbFactory = getIdbFactory()!;
    _db = await idbFactory.open(_dbName, version: _version,
        onUpgradeNeeded: (event) {
      final Database db = event.database;
      if (!db.objectStoreNames.contains(_storeName)) {
        db.createObjectStore(_storeName);
      }
    });
  }

  @override
  Future<void> saveGame(SaveFile saveFile) async {
    final txn = _database.transaction(_storeName, idbModeReadWrite);
    final store = txn.objectStore(_storeName);
    await store.put(jsonEncode(saveFile.toJson()), saveFile.gameId);
    await txn.completed;
  }

  @override
  Future<bool> saveGameIfAbsent(SaveFile saveFile) async {
    // Keep the check and insert in one transaction across browser tabs.
    final txn = _database.transaction(_storeName, idbModeReadWrite);
    final store = txn.objectStore(_storeName);
    try {
      if (await store.count(saveFile.gameId) != 0) return false;
      await store.add(jsonEncode(saveFile.toJson()), saveFile.gameId);
      return true;
    } finally {
      await txn.completed;
    }
  }

  @override
  Future<SaveFile?> loadGame(String gameId) async {
    final txn = _database.transaction(_storeName, idbModeReadOnly);
    final store = txn.objectStore(_storeName);
    final dynamic data = await store.getObject(gameId);
    return data is String ? SaveFile.fromStoredText(gameId, data) : null;
  }

  @override
  Future<List<SaveFile>> loadGames() async {
    final txn = _database.transaction(_storeName, idbModeReadOnly);
    final store = txn.objectStore(_storeName);
    final keys = (await store.getAllKeys()).whereType<String>().toList();
    // Queue every read while this transaction is active. Another tab can
    // change the saves between transactions, even before the list is drawn.
    final records = await Future.wait(keys.map(store.getObject));
    await txn.completed;
    return [
      for (int i = 0; i < keys.length; i++)
        if (records[i] case String data) SaveFile.fromStoredText(keys[i], data),
    ];
  }

  @override
  Future<void> deleteGame(String gameId) async {
    final txn = _database.transaction(_storeName, idbModeReadWrite);
    final store = txn.objectStore(_storeName);
    await store.delete(gameId);
    await txn.completed;
  }

  @override
  Future<void> close() async {
    _db?.close();
    _db = null;
  }

  @override
  Future<void> updateLastGameId(String gameId) async {
    final int? id = int.tryParse(gameId);
    if (id == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('lastGameId', id);
  }
}
