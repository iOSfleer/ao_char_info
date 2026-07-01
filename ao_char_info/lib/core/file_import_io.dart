import 'dart:io';

Future<String> readJsonFromFile(String filePath) async {
  final File file = File(filePath);
  if (!await file.exists()) {
    throw FileSystemException('Datei existiert nicht', filePath);
  }
  return await file.readAsString();
}
