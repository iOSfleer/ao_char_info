import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

class Storage {
  static const String _dbName = 'ao_char_info.db';
  static const String _dataRecordKey = 'data';

  Database? _db;
  final StoreRef<String, Map<String, dynamic>> _store =
      StoreRef<String, Map<String, dynamic>>.main();

  Future<Database> _openDatabase() async {
    if (_db != null) {
      return _db!;
    }
    final Directory appDir = await getApplicationSupportDirectory();
    final String dbPath = '${appDir.path}${Platform.pathSeparator}$_dbName';
    _db = await databaseFactoryIo.openDatabase(dbPath);
    return _db!;
  }

  Future<Map<String, dynamic>> _readData() async {
    final Database db = await _openDatabase();
    final dynamic raw = await _store.record(_dataRecordKey).get(db);
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{
      'accounts': <String>[],
      'chars': <String, dynamic>{},
      'slotInfo': <String, dynamic>{},
    };
  }

  Future<void> _writeData(Map<String, dynamic> data) async {
    final Database db = await _openDatabase();
    await _store.record(_dataRecordKey).put(db, data);
  }

  Future<List<String>> loadAccounts() async {
    final Map<String, dynamic> data = await _readData();
    final List<dynamic> accounts =
        data['accounts'] as List<dynamic>? ?? <dynamic>[];
    return accounts.map((dynamic item) => item.toString()).toList();
  }

  Future<void> saveAccounts(List<String> accounts) async {
    final Map<String, dynamic> data = await _readData();
    data['accounts'] = accounts;
    await _writeData(data);
  }

  Future<List<String>> loadChars(String account) async {
    final Map<String, dynamic> data = await _readData();
    final Map<String, dynamic> chars = Map<String, dynamic>.from(
      data['chars'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    final List<dynamic> accountChars =
        chars[account] as List<dynamic>? ?? <dynamic>[];
    return accountChars.map((dynamic item) => item.toString()).toList();
  }

  Future<void> saveChars(String account, List<String> chars) async {
    final Map<String, dynamic> data = await _readData();
    final Map<String, dynamic> allChars = Map<String, dynamic>.from(
      data['chars'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    allChars[account] = chars;
    data['chars'] = allChars;
    await _writeData(data);
  }

  Future<Map<String, dynamic>> loadSlotInfo(
    String account,
    String charName,
  ) async {
    final Map<String, dynamic> data = await _readData();
    final Map<String, dynamic> slotInfo = Map<String, dynamic>.from(
      data['slotInfo'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    final Map<String, dynamic> accountSlots = Map<String, dynamic>.from(
      slotInfo[account] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    return Map<String, dynamic>.from(
      accountSlots[charName] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
  }

  Future<void> saveSlotInfo(
    String account,
    String charName,
    Map<String, dynamic> slotInfo,
  ) async {
    final Map<String, dynamic> data = await _readData();
    final Map<String, dynamic> allSlotInfo = Map<String, dynamic>.from(
      data['slotInfo'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    final Map<String, dynamic> accountSlots = Map<String, dynamic>.from(
      allSlotInfo[account] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    accountSlots[charName] = slotInfo;
    allSlotInfo[account] = accountSlots;
    data['slotInfo'] = allSlotInfo;
    await _writeData(data);
  }

  Future<void> deleteSlotInfo(String account, String charName) async {
    final Map<String, dynamic> data = await _readData();
    final Map<String, dynamic> allSlotInfo = Map<String, dynamic>.from(
      data['slotInfo'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    final Map<String, dynamic> accountSlots = Map<String, dynamic>.from(
      allSlotInfo[account] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    accountSlots.remove(charName);
    if (accountSlots.isEmpty) {
      allSlotInfo.remove(account);
    } else {
      allSlotInfo[account] = accountSlots;
    }
    data['slotInfo'] = allSlotInfo;
    await _writeData(data);
  }

  Future<void> deleteChar(String account, String charName) async {
    final Map<String, dynamic> data = await _readData();

    final Map<String, dynamic> allChars = data['chars'] is Map
        ? Map<String, dynamic>.from(data['chars'] as Map)
        : <String, dynamic>{};
    final List<dynamic> accountChars = allChars[account] is List
        ? List<dynamic>.from(allChars[account] as List)
        : <dynamic>[];
    accountChars.remove(charName);
    if (accountChars.isEmpty) {
      allChars.remove(account);
    } else {
      allChars[account] = accountChars;
    }
    data['chars'] = allChars;

    final Map<String, dynamic> allSlotInfo = data['slotInfo'] is Map
        ? Map<String, dynamic>.from(data['slotInfo'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> accountSlots = allSlotInfo[account] is Map
        ? Map<String, dynamic>.from(allSlotInfo[account] as Map)
        : <String, dynamic>{};
    accountSlots.remove(charName);
    for (final String aspect in <String>['I', 'II', 'III']) {
      accountSlots.remove('${charName}_draconic_$aspect');
    }
    if (accountSlots.isEmpty) {
      allSlotInfo.remove(account);
    } else {
      allSlotInfo[account] = accountSlots;
    }
    data['slotInfo'] = allSlotInfo;

    await _writeData(data);
  }

  Future<void> deleteAccount(String account) async {
    final Map<String, dynamic> data = await _readData();

    final List<dynamic> accounts = data['accounts'] is List
        ? List<dynamic>.from(data['accounts'] as List)
        : <dynamic>[];
    accounts.remove(account);
    data['accounts'] = accounts;

    final Map<String, dynamic> allChars = data['chars'] is Map
        ? Map<String, dynamic>.from(data['chars'] as Map)
        : <String, dynamic>{};
    allChars.remove(account);
    data['chars'] = allChars;

    final Map<String, dynamic> allSlotInfo = data['slotInfo'] is Map
        ? Map<String, dynamic>.from(data['slotInfo'] as Map)
        : <String, dynamic>{};
    allSlotInfo.remove(account);
    data['slotInfo'] = allSlotInfo;

    await _writeData(data);
  }

  Future<Map<String, dynamic>> exportAllData() async {
    return await _readData();
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final Map<String, dynamic> sanitized = <String, dynamic>{
      'accounts': <String>[],
      'chars': <String, dynamic>{},
      'slotInfo': <String, dynamic>{},
    };

    if (data['accounts'] is List<dynamic>) {
      sanitized['accounts'] = (data['accounts'] as List<dynamic>)
          .map((dynamic item) => item.toString())
          .toList();
    }
    if (data['chars'] is Map<String, dynamic>) {
      sanitized['chars'] = Map<String, dynamic>.from(
        data['chars'] as Map<String, dynamic>,
      );
    }
    if (data['slotInfo'] is Map<String, dynamic>) {
      sanitized['slotInfo'] = Map<String, dynamic>.from(
        data['slotInfo'] as Map<String, dynamic>,
      );
    }

    await _writeData(sanitized);
  }
}
