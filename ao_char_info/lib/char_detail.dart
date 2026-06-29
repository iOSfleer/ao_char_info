import 'package:flutter/material.dart';
import 'storage.dart';

class CharDetailPage extends StatefulWidget {
  const CharDetailPage({super.key, required this.account, required this.char});

  final String account;
  final String char;

  @override
  State<CharDetailPage> createState() => _CharDetailPageState();
}

class _CharDetailPageState extends State<CharDetailPage> {
  final Storage _storage = Storage();
  final Map<int, SlotInfo> _slotInfos = {};

  final List<String> _slotLabels = [
    'Head',
    'Shoulder',
    'Back',
    'Chest',
    'Hands',
    'Waist',
    'Legs',
    'Feet',
    'Ears',
    'Ears',
    'Neck',
    'Slot 12',
    'Shirt',
    'Wrists',
    'Finger',
    'Finger',
    'Main Hand',
    'Ranged weapon',
    'Off-Hand',
  ];

  Future<void> _showValueDialog(int index) async {
    final initialInfo = _slotInfos[index];
    final TextEditingController controller = TextEditingController(
      text: initialInfo != null ? initialInfo.value.toString() : '',
    );
    final List<Color> colors = [
      Colors.green.shade300,
      Colors.blue.shade300,
      Colors.purple.shade300,
      Colors.orange.shade300,
    ];
    final List<String> colorNames = ['Grün', 'Blau', 'Violett', 'Orange'];
    int selectedColorIndex = initialInfo?.colorIndex ?? 0;
    String? errorText;

    final SlotInfo? result = await showDialog<SlotInfo>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text('Wert für ${_slotLabels[index]} eingeben'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: controller,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Zahl zwischen 80 und 110',
                          errorText: errorText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(colors.length, (colorIndex) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2.0,
                              ),
                              child: ChoiceChip(
                                label: Text(
                                  colorNames[colorIndex],
                                  style: TextStyle(
                                    color: selectedColorIndex == colorIndex
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                                selected: selectedColorIndex == colorIndex,
                                selectedColor: colors[colorIndex],
                                backgroundColor: colors[colorIndex].withAlpha(
                                  128,
                                ),
                                onSelected: (bool selected) {
                                  setState(() {
                                    if (selected) {
                                      selectedColorIndex = colorIndex;
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(null);
                      },
                      child: const Text('Abbrechen'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final int? value = int.tryParse(controller.text.trim());
                        if (value == null || value < 80 || value > 110) {
                          setState(() {
                            errorText =
                                'Bitte eine Zahl zwischen 80 und 110 eingeben';
                          });
                          return;
                        }
                        Navigator.of(context).pop(
                          SlotInfo(
                            value: value,
                            colorIndex: selectedColorIndex,
                          ),
                        );
                      },
                      child: const Text('Speichern'),
                    ),
                  ],
                );
              },
        );
      },
    );

    if (result == null) {
      return;
    }

    setState(() {
      _slotInfos[index] = result;
    });
    await _saveSlotInfo();
  }

  Widget buildStatBox(int index) {
    final String label = _slotLabels[index];
    final SlotInfo? info = _slotInfos[index];
    final List<Color> colors = [
      Colors.green.shade300,
      Colors.blue.shade300,
      Colors.purple.shade300,
      Colors.orange.shade300,
    ];

    final bool isDisabled = index == 11;
    final Color backgroundColor = isDisabled
        ? Colors.grey.shade300
        : info != null
            ? colors[info.colorIndex]
            : Colors.grey.shade200;
    final Color textColor = isDisabled ? Colors.grey.shade700 : Colors.black;

    return GestureDetector(
      onTap: isDisabled ? null : () => _showValueDialog(index),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Center(
            child: Text(
              info != null ? '${info.value}%' : label,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: textColor),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadSlotInfo();
  }

  Future<void> _loadSlotInfo() async {
    final raw = await _storage.loadSlotInfo(widget.account, widget.char);
    final parsed = <int, SlotInfo>{};
    for (final entry in raw.entries) {
      final index = int.tryParse(entry.key);
      if (index == null) continue;
      final valueMap = entry.value;
      if (valueMap is Map<String, dynamic>) {
        final int? value = valueMap['value'] as int?;
        final int? colorIndex = valueMap['colorIndex'] as int?;
        if (value != null && colorIndex != null) {
          parsed[index] = SlotInfo(value: value, colorIndex: colorIndex);
        }
      }
    }
    setState(() {
      _slotInfos.clear();
      _slotInfos.addAll(parsed);
    });
  }

  Future<void> _saveSlotInfo() async {
    final Map<String, dynamic> jsonMap = {};
    for (final entry in _slotInfos.entries) {
      jsonMap[entry.key.toString()] = {
        'value': entry.value.value,
        'colorIndex': entry.value.colorIndex,
      };
    }
    await _storage.saveSlotInfo(widget.account, widget.char, jsonMap);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: ${widget.char}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(widget.char, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(8, (index) => buildStatBox(index)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      8,
                      (index) => buildStatBox(index + 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                buildStatBox(16),
                const SizedBox(width: 8),
                buildStatBox(17),
                const SizedBox(width: 8),
                buildStatBox(18),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => DraconicPage(
                        account: widget.account,
                        char: widget.char,
                        level: 1,
                      ),
                    ),
                  );
                },
                child: const Text('Draconic Aspect I'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SlotInfo {
  SlotInfo({required this.value, required this.colorIndex});

  final int value;
  final int colorIndex;
}

class DraconicPage extends StatefulWidget {
  const DraconicPage({
    super.key,
    required this.account,
    required this.char,
    required this.level,
  });

  final String account;
  final String char;
  final int level;

  @override
  State<DraconicPage> createState() => _DraconicPageState();
}

class _DraconicPageState extends State<DraconicPage> {
  final Storage _storage = Storage();
  final Map<int, SlotInfo> _slotInfos = {};

  final List<String> _slotLabels = [
    'Head',
    'Shoulder',
    'Back',
    'Chest',
    'Hands',
    'Waist',
    'Legs',
    'Feet',
    'Ears',
    'Ears',
    'Neck',
    'Slot 12',
    'Shirt',
    'Wrists',
    'Finger',
    'Finger',
    'Main Hand',
    'Ranged weapon',
    'Off-Hand',
  ];

  String get _title => 'Draconic Aspect ${['I', 'II', 'III'][widget.level - 1]}';

  String get _draconicKey =>
      '${widget.char}_draconic_${['I', 'II', 'III'][widget.level - 1]}';

  @override
  void initState() {
    super.initState();
    _loadSlotInfo();
  }

  Future<void> _loadSlotInfo() async {
    final raw = await _storage.loadSlotInfo(widget.account, _draconicKey);
    final parsed = <int, SlotInfo>{};
    for (final entry in raw.entries) {
      final index = int.tryParse(entry.key);
      if (index == null) continue;
      final valueMap = entry.value;
      if (valueMap is Map<String, dynamic>) {
        final int? value = valueMap['value'] as int?;
        final int? colorIndex = valueMap['colorIndex'] as int?;
        if (value != null && colorIndex != null) {
          parsed[index] = SlotInfo(value: value, colorIndex: colorIndex);
        }
      }
    }
    setState(() {
      _slotInfos.clear();
      _slotInfos.addAll(parsed);
    });
  }

  Future<void> _saveSlotInfo() async {
    final Map<String, dynamic> jsonMap = {};
    for (final entry in _slotInfos.entries) {
      jsonMap[entry.key.toString()] = {
        'value': entry.value.value,
        'colorIndex': entry.value.colorIndex,
      };
    }
    await _storage.saveSlotInfo(widget.account, _draconicKey, jsonMap);
  }

  Widget buildStatBox(int index) {
    final String label = _slotLabels[index];
    final SlotInfo? info = _slotInfos[index];
    final List<Color> colors = [
      Colors.green.shade300,
      Colors.blue.shade300,
      Colors.purple.shade300,
      Colors.orange.shade300,
    ];

    return GestureDetector(
      onTap: () => _showValueDialog(index),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: info != null
                ? colors[info.colorIndex]
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Center(
            child: Text(
              info != null ? '${info.value}%' : label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showValueDialog(int index) async {
    final initialInfo = _slotInfos[index];
    final TextEditingController controller = TextEditingController(
      text: initialInfo != null ? initialInfo.value.toString() : '',
    );
    final List<Color> colors = [
      Colors.green.shade300,
      Colors.blue.shade300,
      Colors.purple.shade300,
      Colors.orange.shade300,
    ];
    final List<String> colorNames = ['Grün', 'Blau', 'Violett', 'Orange'];
    int selectedColorIndex = initialInfo?.colorIndex ?? 0;
    String? errorText;

    final SlotInfo? result = await showDialog<SlotInfo>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text('Wert für ${_slotLabels[index]} eingeben'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: controller,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Zahl zwischen 80 und 110',
                          errorText: errorText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(colors.length, (colorIndex) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2.0,
                              ),
                              child: ChoiceChip(
                                label: Text(
                                  colorNames[colorIndex],
                                  style: TextStyle(
                                    color: selectedColorIndex == colorIndex
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                                selected: selectedColorIndex == colorIndex,
                                selectedColor: colors[colorIndex],
                                backgroundColor: colors[colorIndex].withAlpha(
                                  128,
                                ),
                                onSelected: (bool selected) {
                                  setState(() {
                                    if (selected) {
                                      selectedColorIndex = colorIndex;
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(null);
                      },
                      child: const Text('Abbrechen'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final int? value = int.tryParse(controller.text.trim());
                        if (value == null || value < 80 || value > 110) {
                          setState(() {
                            errorText =
                                'Bitte eine Zahl zwischen 80 und 110 eingeben';
                          });
                          return;
                        }
                        Navigator.of(context).pop(
                          SlotInfo(
                            value: value,
                            colorIndex: selectedColorIndex,
                          ),
                        );
                      },
                      child: const Text('Speichern'),
                    ),
                  ],
                );
              },
        );
      },
    );

    if (result == null) {
      return;
    }

    setState(() {
      _slotInfos[index] = result;
    });
    await _saveSlotInfo();
  }

  void _navigateToLevel(int targetLevel) {
    if (targetLevel == widget.level) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => DraconicPage(
          account: widget.account,
          char: widget.char,
          level: targetLevel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$_title: ${widget.char}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children:
                                List.generate(8, (index) => buildStatBox(index)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              8,
                              (index) => buildStatBox(index + 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        buildStatBox(16),
                        const SizedBox(width: 8),
                        buildStatBox(17),
                        const SizedBox(width: 8),
                        buildStatBox(18),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        IconButton(
                          onPressed: () {
                            final previous = widget.level == 1 ? 3 : widget.level - 1;
                            _navigateToLevel(previous);
                          },
                          icon: const Icon(Icons.chevron_left),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(_title),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: () {
                            final next = widget.level == 3 ? 1 : widget.level + 1;
                            _navigateToLevel(next);
                          },
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
