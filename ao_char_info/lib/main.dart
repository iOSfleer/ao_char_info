import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/file_export.dart';
import 'core/file_import.dart';
import 'core/storage.dart';
import 'features/chars.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return MaterialApp(
      title: l10n.appTitle,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('de'),
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(title: l10n.accounts),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<String> _items = [];
  final Storage _storage = Storage();
  bool _loaded = false;

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _exportData() async {
    final Map<String, dynamic> exportData = await _storage.exportAllData();
    final String jsonText = const JsonEncoder.withIndent(
      '  ',
    ).convert(exportData);
    final String fileName =
        'ao_char_export_${DateTime.now().toIso8601String().replaceAll(':', '-')}.json';
    String resultMessage;

    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      final String savedPath = await saveJsonToFile(fileName, jsonText);
      resultMessage = l10n.translate(
        'exportSuccess',
        params: {'path': savedPath},
      );
    } catch (error) {
      resultMessage = l10n.translate(
        'exportError',
        params: {'error': error.toString()},
      );
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.exportDataTitle),
          content: Text(resultMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  Future<void> _importData() async {
    final TextEditingController pathController = TextEditingController();
    final TextEditingController jsonController = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text(l10n.importDataTitle),
                  content: SingleChildScrollView(
                    child: SizedBox(
                      width: double.maxFinite,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (!kIsWeb) ...[
                            TextField(
                              controller: pathController,
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                labelText: l10n.jsonFilePathLabel,
                                hintText: l10n.jsonFilePathHint,
                                errorText: errorText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.jsonPathHelp,
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextField(
                            controller: jsonController,
                            maxLines: null,
                            minLines: 10,
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              labelText: l10n.jsonPasteLabel,
                              errorText: errorText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.jsonImportHelp,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.cancel),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        String rawJson = jsonController.text.trim();
                        if (!kIsWeb && rawJson.isEmpty) {
                          final String path = pathController.text.trim();
                          if (path.isEmpty) {
                            setState(() {
                              errorText = l10n.pathOrJsonRequired;
                            });
                            return;
                          }
                          try {
                            rawJson = await readJsonFromFile(path);
                          } catch (error) {
                            setState(() {
                              errorText = l10n.translate(
                                'readFileError',
                                params: {'error': error.toString()},
                              );
                            });
                            return;
                          }
                        }

                        try {
                          final Map<String, dynamic> data =
                              json.decode(rawJson) as Map<String, dynamic>;
                          final NavigatorState dialogNavigator = Navigator.of(
                            context,
                          );
                          await _storage.importAllData(data);
                          await _loadItems();
                          if (!mounted) return;
                          dialogNavigator.pop();
                        } catch (error) {
                          setState(() {
                            errorText = l10n.invalidJson;
                          });
                        }
                      },
                      child: Text(l10n.import),
                    ),
                  ],
                );
              },
        );
      },
    );
  }

  Future<void> _loadItems() async {
    try {
      final savedItems = await _storage.loadAccounts();
      if (!mounted) return;
      setState(() {
        _items.clear();
        _items.addAll(savedItems);
        _loaded = true;
      });
    } catch (error, stack) {
      debugPrint('Failed to load accounts: $error\n$stack');
      if (!mounted) return;
      setState(() {
        _items.clear();
        _loaded = true;
      });
    }
  }

  Future<void> _saveItems() async {
    await _storage.saveAccounts(_items);
  }

  void _showAddDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).addAccountTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).accountNameHint,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) {
                  return;
                }
                final String newItem = controller.text.trim();
                final navigator = Navigator.of(context);
                setState(() {
                  _items.add(newItem);
                });
                await _saveItems();
                if (!mounted) return;
                navigator.pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(String oldAccount) {
    final TextEditingController controller = TextEditingController(
      text: oldAccount,
    );
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text(AppLocalizations.of(context).editAccountTitle),
                  content: TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).accountNameLabel,
                      errorText: errorText,
                    ),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.cancel),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final String newAccount = controller.text.trim();
                        if (newAccount.isEmpty) {
                          setState(() {
                            errorText = AppLocalizations.of(
                              context,
                            ).charNameRequired;
                          });
                          return;
                        }
                        if (newAccount == oldAccount) {
                          Navigator.of(context).pop();
                          return;
                        }
                        if (_items.contains(newAccount)) {
                          setState(() {
                            errorText = AppLocalizations.of(
                              context,
                            ).accountExists;
                          });
                          return;
                        }

                        final NavigatorState dialogNavigator = Navigator.of(
                          context,
                        );
                        await _storage.renameAccount(oldAccount, newAccount);
                        await _loadItems();
                        if (!mounted) return;
                        dialogNavigator.pop();
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                );
              },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: AppLocalizations.of(context).exportDataTitle,
            onPressed: _exportData,
          ),
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: AppLocalizations.of(context).importDataTitle,
            onPressed: _importData,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(AppLocalizations.of(context).savedEntries),
            const SizedBox(height: 8),
            Expanded(
              child: _items.isEmpty
                  ? Center(
                      child: Text(
                        _loaded
                            ? AppLocalizations.of(context).noEntries
                            : AppLocalizations.of(context).loadingEntries,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          leading: const Icon(Icons.note),
                          title: Text(_items[index]),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  _showEditDialog(_items[index]);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  final String account = _items[index];
                                  final bool?
                                  confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).deleteAccountTitle,
                                        ),
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'deleteAccountConfirm',
                                            params: {'accountName': account},
                                          ),
                                        ),
                                        actions: <Widget>[
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop(false);
                                            },
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).cancel,
                                            ),
                                          ),
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.of(context).pop(true);
                                            },
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).delete,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  if (confirmed == true) {
                                    await _storage.deleteAccount(account);
                                    await _loadItems();
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    CharsPage(title: _items[index]),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Neues Element hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }
}
