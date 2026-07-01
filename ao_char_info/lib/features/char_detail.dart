import 'package:flutter/material.dart';
import '../core/storage.dart';
import '../l10n/app_localizations.dart';

const List<String> _sharedSlotLabels = [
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

const List<Color> _slotValueColors = [
  Color.fromARGB(255, 143, 238, 88),
  Color.fromARGB(255, 64, 81, 241),
  Color.fromARGB(255, 205, 29, 236),
  Color(0xFFFFB74D),
];

class SlotBox extends StatelessWidget {
  const SlotBox({
    super.key,
    required this.child,
    this.onTap,
    this.backgroundColor = const Color(0xFFEEEEEE),
    this.borderColor = const Color(0xFFBDBDBD),
    this.margin = const EdgeInsets.symmetric(vertical: 4),
    this.badge,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final EdgeInsetsGeometry margin;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      height: 48,
      width: 48,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Center(child: child),
          if (badge != null) Positioned(bottom: 0, right: 0, child: badge!),
        ],
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Align(alignment: Alignment.center, child: content),
    );
  }
}

Widget _buildStatGrid(List<Widget> boxes, Widget bottomControls) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: boxes.sublist(0, 8),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: boxes.sublist(8, 16),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children:
            boxes
                .sublist(16, 19)
                .expand(
                  (Widget widget) => <Widget>[widget, const SizedBox(width: 8)],
                )
                .toList()
              ..removeLast(),
      ),
      const SizedBox(height: 16),
      bottomControls,
    ],
  );
}

Widget _buildSlotPageBody(
  BuildContext context,
  String charName,
  Widget gridAndControls,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(charName, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      gridAndControls,
    ],
  );
}

Widget _buildStatBox({
  required BuildContext context,
  required Widget child,
  VoidCallback? onTap,
  Color backgroundColor = const Color(0xFFEEEEEE),
  Color borderColor = const Color(0xFFBDBDBD),
  Widget? badge,
}) {
  return SlotBox(
    onTap: onTap,
    backgroundColor: backgroundColor,
    borderColor: borderColor,
    child: child,
    badge: badge,
  );
}

Route<T> _fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return page;
        },
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(opacity: animation, child: child);
        },
  );
}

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

  Future<void> _showValueDialog(int index) async {
    final initialInfo = _slotInfos[index];
    final TextEditingController controller = TextEditingController(
      text: initialInfo != null ? initialInfo.value.toString() : '',
    );
    final List<Color> colors = [
      const Color.fromARGB(255, 207, 240, 209),
      const Color.fromARGB(255, 64, 165, 248),
      const Color.fromARGB(255, 223, 98, 245),
      const Color.fromARGB(255, 247, 150, 5),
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
                  title: Text(
                    AppLocalizations.of(context).translate(
                      'valueDialogTitle',
                      params: {'slotLabel': _sharedSlotLabels[index]},
                    ),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: controller,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).valueHint,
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
                      child: Text(AppLocalizations.of(context).cancel),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final int? value = int.tryParse(controller.text.trim());
                        if (value == null || value < 80 || value > 110) {
                          setState(() {
                            errorText = AppLocalizations.of(context).valueError;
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
                      child: Text(AppLocalizations.of(context).save),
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
        title: Text(
          AppLocalizations.of(
            context,
          ).translate('detailTitle', params: {'charName': widget.char}),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: AppLocalizations.of(context).deleteCharTooltip,
            onPressed: () async {
              final bool? confirmed = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text(AppLocalizations.of(context).deleteCharTitle),
                    content: Text(
                      AppLocalizations.of(context).translate(
                        'deleteCharConfirmDetail',
                        params: {'charName': widget.char},
                      ),
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        child: Text(AppLocalizations.of(context).cancel),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },
                        child: Text(AppLocalizations.of(context).delete),
                      ),
                    ],
                  );
                },
              );
              if (confirmed == true) {
                await _storage.deleteChar(widget.account, widget.char);
                if (!mounted) return;
                Navigator.of(context).pop(true);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: _buildSlotPageBody(
            context,
            widget.char,
            _buildStatGrid(
              List<Widget>.generate(19, (index) {
                final String label = _sharedSlotLabels[index];
                final SlotInfo? info = _slotInfos[index];
                final bool isDisabled = index == 11;
                final Color backgroundColor = isDisabled
                    ? Colors.grey.shade300
                    : info != null
                    ? _slotValueColors[info.colorIndex]
                    : Colors.grey.shade200;
                final Color textColor = isDisabled
                    ? Colors.grey.shade700
                    : Colors.black;

                return _buildStatBox(
                  context: context,
                  onTap: isDisabled ? null : () => _showValueDialog(index),
                  backgroundColor: backgroundColor,
                  borderColor: Colors.grey.shade400,
                  child: Text(
                    info != null ? '${info.value}%' : label,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: textColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                );
              }),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      _fadeRoute(
                        DraconicPage(
                          account: widget.account,
                          char: widget.char,
                          level: 1,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    AppLocalizations.of(context).draconicAspectButton,
                  ),
                ),
              ),
            ),
          ),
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

class DraconicSlotInfo {
  DraconicSlotInfo({required this.itemName, required this.level});

  final String itemName;
  final int level;
}

enum _DraconicDialogAction { cancel, save, delete }

class _DraconicDialogResult {
  const _DraconicDialogResult({required this.action, this.info});

  final _DraconicDialogAction action;
  final DraconicSlotInfo? info;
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
  final Map<int, DraconicSlotInfo> _slotInfos = {};
  static String? _lastSelectedDraconicItem;

  final List<String> _draconicItems = [
    'Eira',
    'Pyro',
    'Lightworld',
    'Garnecott',
    'Yukmed',
    'Stargar',
    'Atla',
    'Ardan',
    'Ditsu',
    'Lafia',
    'Ossu',
    'Zynn',
    'Kaybora',
    'Enod',
    'Eden',
    'Synth',
    'Carpey',
    'Wuump',
    'Oztra',
    'Yukira',
    'Almid',
    'Agwa',
    'Anrok',
    'Ptolia',
    '-',
  ];

  String get _title {
    final String aspect = ['I', 'II', 'III'][widget.level - 1];
    return AppLocalizations.of(
      context,
    ).translate('draconicAspectTitle', params: {'aspect': aspect});
  }

  String get _draconicKey =>
      '${widget.char}_draconic_${['I', 'II', 'III'][widget.level - 1]}';

  @override
  void initState() {
    super.initState();
    _loadSlotInfo();
  }

  Future<void> _loadSlotInfo() async {
    final raw = await _storage.loadSlotInfo(widget.account, _draconicKey);
    final parsed = <int, DraconicSlotInfo>{};
    for (final entry in raw.entries) {
      final index = int.tryParse(entry.key);
      if (index == null) continue;
      final valueMap = entry.value;
      if (valueMap is Map<String, dynamic>) {
        final String? itemName = valueMap['itemName'] as String?;
        final int? level = valueMap['level'] as int?;
        if (itemName != null && level != null) {
          parsed[index] = DraconicSlotInfo(itemName: itemName, level: level);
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
        'itemName': entry.value.itemName,
        'level': entry.value.level,
      };
    }
    await _storage.saveSlotInfo(widget.account, _draconicKey, jsonMap);
  }

  int _itemCount(String itemName) {
    return _slotInfos.values
        .where((DraconicSlotInfo info) => info.itemName == itemName)
        .length;
  }

  Future<void> _showValueDialog(int index) async {
    final DraconicSlotInfo? initialInfo = _slotInfos[index];
    String selectedItem =
        initialInfo?.itemName ??
        _lastSelectedDraconicItem ??
        _draconicItems.first;
    final TextEditingController controller = TextEditingController(
      text: initialInfo != null ? initialInfo.level.toString() : '',
    );
    String? errorText;

    final _DraconicDialogResult?
    result = await showDialog<_DraconicDialogResult>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder:
              (BuildContext context, void Function(void Function()) setState) {
                return AlertDialog(
                  title: Text(
                    AppLocalizations.of(context).translate(
                      'draconicItemDialogTitle',
                      params: {'slotLabel': _sharedSlotLabels[index]},
                    ),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        value: selectedItem,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          ).draconicItemLabel,
                        ),
                        items: _draconicItems
                            .map(
                              (item) => DropdownMenuItem<String>(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedItem = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: controller,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          ).draconicLevelLabel,
                          errorText: errorText,
                        ),
                      ),
                    ],
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          const _DraconicDialogResult(
                            action: _DraconicDialogAction.cancel,
                          ),
                        );
                      },
                      child: Text(AppLocalizations.of(context).cancel),
                    ),
                    if (initialInfo != null)
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(
                            const _DraconicDialogResult(
                              action: _DraconicDialogAction.delete,
                            ),
                          );
                        },
                        child: Text(AppLocalizations.of(context).delete),
                      ),
                    ElevatedButton(
                      onPressed: () {
                        /*if (selectedItem == '-') {
                          Navigator.of(context).pop(
                            const _DraconicDialogResult(
                              action: _DraconicDialogAction.delete,
                            ),
                          );
                          return;
                        }*/
                        final int? level = int.tryParse(controller.text.trim());
                        if (level == null || level <= 0) {
                          setState(() {
                            errorText = AppLocalizations.of(
                              context,
                            ).draconicLevelError;
                          });
                          return;
                        }
                        _lastSelectedDraconicItem = selectedItem;
                        Navigator.of(context).pop(
                          _DraconicDialogResult(
                            action: _DraconicDialogAction.save,
                            info: DraconicSlotInfo(
                              itemName: selectedItem,
                              level: level,
                            ),
                          ),
                        );
                      },
                      child: Text(AppLocalizations.of(context).save),
                    ),
                  ],
                );
              },
        );
      },
    );

    if (result == null || result.action == _DraconicDialogAction.cancel) {
      return;
    }

    if (result.action == _DraconicDialogAction.delete) {
      setState(() {
        _slotInfos.remove(index);
      });
      await _saveSlotInfo();
      return;
    }

    setState(() {
      _slotInfos[index] = result.info!;
    });
    await _saveSlotInfo();
  }

  void _navigateToLevel(int targetLevel) {
    if (targetLevel == widget.level) return;
    Navigator.of(context).pushReplacement(
      _fadeRoute(
        DraconicPage(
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
        child: SingleChildScrollView(
          child: _buildSlotPageBody(
            context,
            widget.char,
            _buildStatGrid(
              List<Widget>.generate(19, (index) {
                final String label = _sharedSlotLabels[index];
                final DraconicSlotInfo? info = _slotInfos[index];
                final int itemCount = info != null
                    ? _itemCount(info.itemName)
                    : 0;
                final bool isDisabled = index == 11;
                final Color backgroundColor = isDisabled
                    ? Colors.grey.shade300
                    : Colors.grey.shade200;
                final Color textColor = isDisabled
                    ? Colors.grey.shade700
                    : Colors.black;

                return _buildStatBox(
                  context: context,
                  onTap: isDisabled ? null : () => _showValueDialog(index),
                  backgroundColor: backgroundColor,
                  borderColor: Colors.grey.shade400,
                  child: Text(
                    info != null ? '${info.itemName}\n${info.level}' : label,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: textColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    softWrap: true,
                  ),
                  badge: info != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            itemCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : null,
                );
              }),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    padding: EdgeInsets.zero,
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
                    child: Text(AppLocalizations.of(context).back),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      final next = widget.level == 3 ? 1 : widget.level + 1;
                      _navigateToLevel(next);
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
