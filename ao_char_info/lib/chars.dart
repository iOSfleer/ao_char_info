import 'package:flutter/material.dart';
import 'char_detail.dart';

class CharsPage extends StatefulWidget {
  const CharsPage({super.key, required this.title});

  final String title;

  @override
  State<CharsPage> createState() => _CharsPageState();
}

class _CharsPageState extends State<CharsPage> {
  final List<String> _chars = [];

  void _showAddDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Neues Char hinzufügen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Char eingeben'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }
                setState(() {
                  _chars.add(controller.text.trim());
                });
                Navigator.of(context).pop();
              },
              child: const Text('Speichern'),
            ),
          ],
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
            const Text('Chars Liste:'),
            const SizedBox(height: 8),
            Expanded(
              child: _chars.isEmpty
                  ? const Center(child: Text('Noch keine Chars vorhanden.'))
                  : ListView.builder(
                      itemCount: _chars.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(_chars[index]),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    CharDetailPage(char: _chars[index]),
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
        tooltip: 'Neues Char hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }
}
