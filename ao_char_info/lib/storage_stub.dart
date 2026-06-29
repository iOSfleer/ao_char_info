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
}
