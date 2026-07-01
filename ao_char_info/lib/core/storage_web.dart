// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:convert';
import 'dart:html' as html;

class Storage {
  static const String _accountsKey = 'accounts';

  static String _charsKey(String account) =>
      'chars_${Uri.encodeComponent(account)}';

  static String _slotInfoKey(String account, String charName) =>
      'slotinfo_${Uri.encodeComponent(account)}_${Uri.encodeComponent(charName)}';

  Future<List<String>> loadAccounts() async {
    final String? data = html.window.localStorage[_accountsKey];
    if (data == null || data.isEmpty) {
      return <String>[];
    }
    try {
      final dynamic decoded = json.decode(data);
      return List<String>.from(decoded as List<dynamic>);
    } catch (_) {
      return <String>[];
    }
  }

  Future<void> saveAccounts(List<String> accounts) async {
    html.window.localStorage[_accountsKey] = json.encode(accounts);
  }

  Future<List<String>> loadChars(String account) async {
    final String? data = html.window.localStorage[_charsKey(account)];
    if (data == null || data.isEmpty) {
      return <String>[];
    }
    try {
      final dynamic decoded = json.decode(data);
      return List<String>.from(decoded as List<dynamic>);
    } catch (_) {
      return <String>[];
    }
  }

  Future<void> saveChars(String account, List<String> chars) async {
    html.window.localStorage[_charsKey(account)] = json.encode(chars);
  }

  Future<Map<String, dynamic>> loadSlotInfo(
    String account,
    String charName,
  ) async {
    final String? data =
        html.window.localStorage[_slotInfoKey(account, charName)];
    if (data == null || data.isEmpty) {
      return <String, dynamic>{};
    }
    try {
      return Map<String, dynamic>.from(json.decode(data) as Map);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> saveSlotInfo(
    String account,
    String charName,
    Map<String, dynamic> slotInfo,
  ) async {
    html.window.localStorage[_slotInfoKey(account, charName)] = json.encode(
      slotInfo,
    );
  }

  Future<void> deleteSlotInfo(String account, String charName) async {
    html.window.localStorage.remove(_slotInfoKey(account, charName));
  }

  Future<void> deleteChar(String account, String charName) async {
    final List<String> chars = await loadChars(account);
    chars.remove(charName);
    await saveChars(account, chars);

    await deleteSlotInfo(account, charName);
    for (final String aspect in <String>['I', 'II', 'III']) {
      await deleteSlotInfo(account, '${charName}_draconic_$aspect');
    }
  }

  Future<void> deleteAccount(String account) async {
    final List<String> accounts = await loadAccounts();
    accounts.remove(account);
    await saveAccounts(accounts);

    html.window.localStorage.remove(_charsKey(account));

    final List<String> prefixKeys = <String>[];
    for (final String key in html.window.localStorage.keys) {
      if (key.startsWith('slotinfo_${Uri.encodeComponent(account)}_')) {
        prefixKeys.add(key);
      }
    }
    for (final String key in prefixKeys) {
      html.window.localStorage.remove(key);
    }
  }

  Future<void> renameAccount(String oldAccount, String newAccount) async {
    final List<String> accounts = await loadAccounts();
    final int existingIndex = accounts.indexOf(oldAccount);
    if (existingIndex != -1) {
      accounts[existingIndex] = newAccount;
      await saveAccounts(accounts);
    }

    final String? charData = html.window.localStorage[_charsKey(oldAccount)];
    if (charData != null) {
      html.window.localStorage[_charsKey(newAccount)] = charData;
      html.window.localStorage.remove(_charsKey(oldAccount));
    }

    final List<String> prefixKeys = <String>[];
    for (final String key in html.window.localStorage.keys) {
      if (key.startsWith('slotinfo_${Uri.encodeComponent(oldAccount)}_')) {
        prefixKeys.add(key);
      }
    }
    for (final String key in prefixKeys) {
      final String newKey = key.replaceFirst(
        'slotinfo_${Uri.encodeComponent(oldAccount)}_',
        'slotinfo_${Uri.encodeComponent(newAccount)}_',
      );
      html.window.localStorage[newKey] = html.window.localStorage[key]!;
      html.window.localStorage.remove(key);
    }
  }

  Future<void> renameChar(
    String account,
    String oldChar,
    String newChar,
  ) async {
    final List<String> chars = await loadChars(account);
    final int existingIndex = chars.indexOf(oldChar);
    if (existingIndex != -1) {
      chars[existingIndex] = newChar;
      await saveChars(account, chars);
    }

    final List<String> prefixKeys = <String>[];
    for (final String key in html.window.localStorage.keys) {
      if (key.startsWith('slotinfo_${Uri.encodeComponent(account)}_') &&
          key.contains('%5F${Uri.encodeComponent(oldChar)}')) {
        prefixKeys.add(key);
      }
    }

    for (final String key in prefixKeys) {
      final String encodedOldChar = Uri.encodeComponent(oldChar);
      final String encodedNewChar = Uri.encodeComponent(newChar);
      final String newKey = key.replaceFirst(encodedOldChar, encodedNewChar);
      html.window.localStorage[newKey] = html.window.localStorage[key]!;
      html.window.localStorage.remove(key);
    }
  }

  Future<Map<String, dynamic>> exportAllData() async {
    final List<String> accounts = await loadAccounts();
    final Map<String, dynamic> chars = {};
    final Map<String, dynamic> slotInfo = {};

    for (final String account in accounts) {
      final List<String> accountChars = await loadChars(account);
      chars[account] = accountChars;

      for (final String char in accountChars) {
        final Map<String, dynamic> regularSlots = await loadSlotInfo(
          account,
          char,
        );
        if (regularSlots.isNotEmpty) {
          slotInfo.putIfAbsent(account, () => <String, dynamic>{})[char] =
              regularSlots;
        }

        for (final String aspect in <String>['I', 'II', 'III']) {
          final String draconicKey = '${char}_draconic_$aspect';
          final Map<String, dynamic> draconicSlots = await loadSlotInfo(
            account,
            draconicKey,
          );
          if (draconicSlots.isNotEmpty) {
            slotInfo.putIfAbsent(
              account,
              () => <String, dynamic>{},
            )[draconicKey] = draconicSlots;
          }
        }
      }
    }

    return <String, dynamic>{
      'accounts': accounts,
      'chars': chars,
      'slotInfo': slotInfo,
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final List<dynamic>? accountsDynamic = data['accounts'] as List<dynamic>?;
    final Map<String, dynamic>? charsMap =
        data['chars'] as Map<String, dynamic>?;
    final Map<String, dynamic>? slotInfoMap =
        data['slotInfo'] as Map<String, dynamic>?;

    final List<String> accounts = accountsDynamic == null
        ? <String>[]
        : accountsDynamic.map((dynamic item) => item.toString()).toList();

    await saveAccounts(accounts);

    if (charsMap != null) {
      for (final MapEntry<String, dynamic> entry in charsMap.entries) {
        final String account = entry.key;
        final List<String> accountChars = List<String>.from(
          (entry.value as List<dynamic>).map((dynamic item) => item.toString()),
        );
        await saveChars(account, accountChars);
      }
    }

    if (slotInfoMap != null) {
      for (final MapEntry<String, dynamic> accountEntry
          in slotInfoMap.entries) {
        final String account = accountEntry.key;
        final Map<String, dynamic> charSlots = Map<String, dynamic>.from(
          accountEntry.value as Map,
        );
        for (final MapEntry<String, dynamic> slotEntry in charSlots.entries) {
          final String charName = slotEntry.key;
          final Map<String, dynamic> slotValues = Map<String, dynamic>.from(
            slotEntry.value as Map,
          );
          await saveSlotInfo(account, charName, slotValues);
        }
      }
    }
  }
}
