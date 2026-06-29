// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html' as html;

class Storage {
  static const String _accountsKey = 'accounts';

  static String _charsKey(String account) =>
      'chars_${Uri.encodeComponent(account)}';

  static String _slotInfoKey(String account, String charName) =>
      'slotinfo_${Uri.encodeComponent(account)}_${Uri.encodeComponent(charName)}';

  Future<List<String>> loadAccounts() async {
    final data = html.window.localStorage[_accountsKey];
    if (data == null || data.isEmpty) {
      return <String>[];
    }
    try {
      final value = json.decode(data);
      return List<String>.from(value as List<dynamic>);
    } catch (_) {
      return <String>[];
    }
  }

  Future<void> saveAccounts(List<String> accounts) async {
    html.window.localStorage[_accountsKey] = json.encode(accounts);
  }

  Future<List<String>> loadChars(String account) async {
    final data = html.window.localStorage[_charsKey(account)];
    if (data == null || data.isEmpty) {
      return <String>[];
    }
    try {
      final value = json.decode(data);
      return List<String>.from(value as List<dynamic>);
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
    final data = html.window.localStorage[_slotInfoKey(account, charName)];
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
}
