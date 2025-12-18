import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter/services.dart';

class ColorPickerPage extends StatefulWidget {
  const ColorPickerPage({super.key});

  @override
  State<ColorPickerPage> createState() => _ColorPickerPageState();
}

class _ColorPickerPageState extends State<ColorPickerPage> {
  Color selectedColor = Colors.blue;

  void copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Copied: $text")));
  }

  String colorToHex(Color c) {
    return c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Color Picker")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            ColorPicker(
              pickerColor: selectedColor,
              onColorChanged: (color) => setState(() => selectedColor = color),
              pickerAreaHeightPercent: 0.7,
            ),
            const SizedBox(height: 20),
            
            // BOX PREVIEW DENGAN BORDER & SHADOW
            Container(
              width: 150,
              height: 60,
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text("HEX: #${colorToHex(selectedColor)}"),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () => copyText("#${colorToHex(selectedColor)}"),
              child: const Text("Copy HEX"),
            ),
            const SizedBox(height: 10),
            Text(
              "RGB: (${selectedColor.red}, ${selectedColor.green}, ${selectedColor.blue})",
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () => copyText(
                "RGB(${selectedColor.red}, ${selectedColor.green}, ${selectedColor.blue})",
              ),
              child: const Text("Copy RGB"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
