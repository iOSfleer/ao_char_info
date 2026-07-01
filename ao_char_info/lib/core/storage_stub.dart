class Storage {
  Future<List<String>> loadAccounts() async {
    return <String>[];
  }

  Future<void> saveAccounts(List<String> accounts) async {
    // Fallback stub: no persistence available.
  }

  Future<List<String>> loadChars(String account) async {
    return <String>[];
  }

  Future<void> saveChars(String account, List<String> chars) async {
    // Fallback stub: no persistence available.
  }

  Future<Map<String, dynamic>> loadSlotInfo(
    String account,
    String charName,
  ) async {
    return <String, dynamic>{};
  }

  Future<void> saveSlotInfo(
    String account,
    String charName,
    Map<String, dynamic> slotInfo,
  ) async {
    // Fallback stub: no persistence available.
  }

  Future<void> deleteSlotInfo(String account, String charName) async {
    // Fallback stub: no persistence available.
  }

  Future<void> deleteChar(String account, String charName) async {
    // Fallback stub: no persistence available.
  }

  Future<void> deleteAccount(String account) async {
    // Fallback stub: no persistence available.
  }

  Future<void> renameAccount(String oldAccount, String newAccount) async {
    // Fallback stub: no persistence available.
  }

  Future<void> renameChar(
    String account,
    String oldChar,
    String newChar,
  ) async {
    // Fallback stub: no persistence available.
  }

  Future<Map<String, dynamic>> exportAllData() async {
    return <String, dynamic>{
      'accounts': <String>[],
      'chars': <String, dynamic>{},
      'slotInfo': <String, dynamic>{},
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    // Fallback stub: no persistence available.
  }
}
