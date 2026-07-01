import 'dart:convert';
import 'dart:html' as html;

Future<String> saveJsonToFile(String fileName, String jsonText) async {
  final List<int> bytes = utf8.encode(jsonText);
  final html.Blob blob = html.Blob([bytes], 'application/json');
  final String url = html.Url.createObjectUrlFromBlob(blob);
  final html.AnchorElement anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
  return 'Download gestartet: $fileName';
}
