import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static String _charsKey(String account) =>
      'chars_${Uri.encodeComponent(account)}';

  static String _slotInfoKey(String account, String charName) =>
      'slotinfo_${Uri.encodeComponent(account)}_${Uri.encodeComponent(charName)}';

  Future<List<String>> loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('accounts') ?? <String>[];
  }

  Future<void> saveAccounts(List<String> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('accounts', accounts);
  }

  Future<List<String>> loadChars(String account) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_charsKey(account)) ?? <String>[];
  }

  Future<void> saveChars(String account, List<String> chars) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_charsKey(account), chars);
  }

  Future<Map<String, dynamic>> loadSlotInfo(
    String account,
    String charName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_slotInfoKey(account, charName));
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _slotInfoKey(account, charName),
      json.encode(slotInfo),
    );
  }
}
