// mixcolor.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MixColorPage extends StatefulWidget {
  const MixColorPage({super.key});

  @override
  State<MixColorPage> createState() => _MixColorPageState();
}

class _MixColorPageState extends State<MixColorPage> {
  Color color1 = Colors.red;
  Color color2 = Colors.blue;
  double mixPercent = 0.5; // 0..1
  final TextEditingController nameController = TextEditingController();

  List<Map<String, dynamic>> savedColors = []; // {name: string, value: int}

  @override
  void initState() {
    super.initState();
    loadSavedColors();
  }

  Color mixColors(Color a, Color b, double t) {
    int r = (a.red + (b.red - a.red) * t).round();
    int g = (a.green + (b.green - a.green) * t).round();
    int bl = (a.blue + (b.blue - a.blue) * t).round();
    return Color.fromARGB(255, r, g, bl);
  }

  String colorToHex(Color c, {bool includeAlpha = false}) {
    if (includeAlpha) {
      return '#${c.value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
    } else {
      final rgb = c.value & 0x00FFFFFF;
      return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
    }
  }

  String colorToRGBString(Color c) {
    return 'RGB(${c.red}, ${c.green}, ${c.blue})';
  }

  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // store as JSON string list of objects {name, value}
    final encoded = jsonEncode(savedColors);
    await prefs.setString('saved_colors_v1', encoded);
  }

  Future<void> loadSavedColors() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_colors_v1');
    if (raw == null) return;
    try {
      final List decoded = jsonDecode(raw);
      savedColors = decoded.map<Map<String, dynamic>>((e) {
        return {
          'name': e['name'],
          'value': e['value'],
        };
      }).toList();
      setState(() {});
    } catch (e) {
      // ignore decode errors
    }
  }

  Future<void> addSavedColor(String name, Color color) async {
    savedColors.add({'name': name, 'value': color.value});
    await saveToPrefs();
    setState(() {});
  }

  Future<void> deleteSavedColor(int index) async {
    savedColors.removeAt(index);
    await saveToPrefs();
    setState(() {});
  }

  Future<Color?> pickColorDialog(Color current) async {
    Color tmp = current;
    return showDialog<Color>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Pick Color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tmp,
              onColorChanged: (c) => tmp = c,
              enableAlpha: false,
              displayThumbColor: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              onPressed: () => Navigator.of(ctx).pop(tmp),
              child: const Text('Select'),
            ),
          ],
        );
      },
    );
  }

  Future<void> copyToClipboard(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label: $text')),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mixed = mixColors(color1, color2, mixPercent);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mix Color'),
        backgroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Colors', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: _colorSelector('Color 1', color1, () async {
                    final c = await pickColorDialog(color1);
                    if (c != null) setState(() => color1 = c);
                  })),
                  const SizedBox(width: 12),
                  Expanded(child: _colorSelector('Color 2', color2, () async {
                    final c = await pickColorDialog(color2);
                    if (c != null) setState(() => color2 = c);
                  })),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Mix Percent', style: TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: mixPercent,
                onChanged: (v) => setState(() => mixPercent = v),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Color1: ${(100 * (1 - mixPercent)).round()}%'),
                  Text('Color2: ${(100 * mixPercent).round()}%'),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Preview', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: mixed,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.indigo, width: 2),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('HEX: ${colorToHex(mixed)}')),
                  IconButton(
                    tooltip: 'Copy HEX',
                    icon: const Icon(Icons.copy),
                    onPressed: () => copyToClipboard(colorToHex(mixed), 'HEX'),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(child: Text('RGB: ${colorToRGBString(mixed)}')),
                  IconButton(
                    tooltip: 'Copy RGB',
                    icon: const Icon(Icons.copy_all),
                    onPressed: () => copyToClipboard(colorToRGBString(mixed), 'RGB'),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name mixed color',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a name')),
                      );
                      return;
                    }
                    await addSavedColor(name, mixed);
                    nameController.clear();
                    FocusScope.of(context).unfocus();
                  },
                  child: const Text('Save Color'),
                ),
              ),

              const SizedBox(height: 20),
              const Text('Saved Colors', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // fixed height list to avoid nested scroll issues
              SizedBox(
                height: 360,
                child: savedColors.isEmpty
                    ? const Center(child: Text('No saved colors yet'))
                    : ListView.separated(
                        itemCount: savedColors.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) {
                          final item = savedColors[i];
                          final Color col = Color((item['value'] as int));
                          final hex = colorToHex(col);
                          final rgb = colorToRGBString(col);

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.indigo),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: col,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(hex),
                                      Text(rgb),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.copy),
                                      tooltip: 'Copy HEX',
                                      onPressed: () => copyToClipboard(hex, 'HEX'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.copy_all),
                                      tooltip: 'Copy RGB',
                                      onPressed: () => copyToClipboard(rgb, 'RGB'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Delete color',
                                      onPressed: () async {
                                        final confirmed = await showDialog<bool>(
                                          context: context,
                                          builder: (dctx) => AlertDialog(
                                            title: const Text('Delete color?'),
                                            content: Text('Delete "${item['name']}"?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.of(dctx).pop(false), child: const Text('Cancel')),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                                                onPressed: () => Navigator.of(dctx).pop(true),
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmed == true) await deleteSavedColor(i);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorSelector(String label, Color color, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo, width: 2),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 6, offset: const Offset(0, 3))],
            ),
          ),
        ),
      ],
    );
  }
}
