import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> saveJsonToFile(String fileName, String jsonText) async {
  final Directory directory = await getApplicationDocumentsDirectory();
  final File file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsString(jsonText);
  return file.path;
}
