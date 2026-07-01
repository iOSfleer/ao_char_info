import 'package:flutter/material.dart';
import 'char_detail.dart';
import '../core/storage.dart';
import '../l10n/app_localizations.dart';

class CharsPage extends StatefulWidget {
  const CharsPage({super.key, required this.title});

  final String title;

  @override
  State<CharsPage> createState() => _CharsPageState();
}

class _CharsPageState extends State<CharsPage> {
  final Storage _storage = Storage();
  final List<String> _chars = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadChars();
  }

  Future<void> _loadChars() async {
    final savedChars = await _storage.loadChars(widget.title);
    setState(() {
      _chars.clear();
      _chars.addAll(savedChars);
      _loaded = true;
    });
  }

  Future<void> _saveChars() async {
    await _storage.saveChars(widget.title, _chars);
  }

  void _showAddDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).addCharTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).charNameHint,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context).cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) {
                  return;
                }
                final String newChar = controller.text.trim();
                setState(() {
                  _chars.add(newChar);
                });
                final NavigatorState navigator = Navigator.of(context);
                await _saveChars();
                if (!mounted) {
                  return;
                }
                navigator.pop();
              },
              child: Text(AppLocalizations.of(context).save),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(String oldChar) {
    final TextEditingController controller = TextEditingController(
      text: oldChar,
    );
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text(AppLocalizations.of(context).editCharTitle),
                  content: TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).charNameLabel,
                      errorText: errorText,
                    ),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(AppLocalizations.of(context).cancel),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final String newChar = controller.text.trim();
                        if (newChar.isEmpty) {
                          setState(() {
                            errorText = AppLocalizations.of(
                              context,
                            ).charNameRequired;
                          });
                          return;
                        }
                        if (newChar == oldChar) {
                          Navigator.of(context).pop();
                          return;
                        }
                        if (_chars.contains(newChar)) {
                          setState(() {
                            errorText = AppLocalizations.of(
                              context,
                            ).charNameExists;
                          });
                          return;
                        }

                        final NavigatorState dialogNavigator = Navigator.of(
                          context,
                        );
                        await _storage.renameChar(
                          widget.title,
                          oldChar,
                          newChar,
                        );
                        await _loadChars();
                        if (!mounted) return;
                        dialogNavigator.pop();
                      },
                      child: Text(AppLocalizations.of(context).save),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(AppLocalizations.of(context).charsList),
            const SizedBox(height: 8),
            Expanded(
              child: _chars.isEmpty
                  ? Center(
                      child: Text(
                        _loaded
                            ? AppLocalizations.of(context).noChars
                            : AppLocalizations.of(context).loadingChars,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _chars.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(_chars[index]),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  _showEditDialog(_chars[index]);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  final String charName = _chars[index];
                                  final bool?
                                  confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).deleteCharTitle,
                                        ),
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'deleteCharConfirm',
                                            params: {'charName': charName},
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
                                    await _storage.deleteChar(
                                      widget.title,
                                      charName,
                                    );
                                    _loadChars();
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(context)
                                .push<bool>(
                                  MaterialPageRoute<bool>(
                                    builder: (BuildContext context) =>
                                        CharDetailPage(
                                          account: widget.title,
                                          char: _chars[index],
                                        ),
                                  ),
                                )
                                .then((bool? didDelete) {
                                  if (didDelete == true) {
                                    _loadChars();
                                  }
                                });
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
        tooltip: AppLocalizations.of(context).tooltipAddChar,
        child: const Icon(Icons.add),
      ),
    );
  }
}
