import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class ImgColorPickerPage extends StatefulWidget {
  const ImgColorPickerPage({super.key});

  @override
  State<ImgColorPickerPage> createState() => _ImgColorPickerPageState();
}

class _ImgColorPickerPageState extends State<ImgColorPickerPage> {
  Uint8List? imageBytes;
  img.Image? decodedImage;

  Color pickedColor = Colors.black;
  Offset? cursorPos;

  bool isImageLoading = false;

  /* ================= IMAGE PICK ================= */

  Future<void> pickImage() async {
    setState(() {
      isImageLoading = true;
    });

    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);

    if (file == null) {
      setState(() => isImageLoading = false);
      return;
    }

    // Jeda loading agar UX terasa
    await Future.delayed(const Duration(milliseconds: 500));

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);

    if (decoded == null) {
      setState(() => isImageLoading = false);
      return;
    }

    setState(() {
      imageBytes = bytes;
      decodedImage = decoded;
      cursorPos = null;
      pickedColor = Colors.black;
      isImageLoading = false;
    });
  }

  /* ================= PIXEL COLOR ================= */

  Color getPixelColor(int x, int y) {
    final pixel = decodedImage!.getPixelSafe(x, y);
    return Color.fromARGB(
      pixel.a.toInt(),
      pixel.r.toInt(),
      pixel.g.toInt(),
      pixel.b.toInt(),
    );
  }

  void handleTouch(Offset pos, double viewW, double viewH) {
    if (decodedImage == null) return;

    double imgW = decodedImage!.width.toDouble();
    double imgH = decodedImage!.height.toDouble();

    // Scale BoxFit.contain
    double scale =
        (imgW / viewW > imgH / viewH) ? imgW / viewW : imgH / viewH;

    int px = (pos.dx * scale).toInt();
    int py = (pos.dy * scale).toInt();

    if (px < 0 || py < 0 || px >= imgW || py >= imgH) return;

    setState(() {
      cursorPos = Offset(px / scale, py / scale);
      pickedColor = getPixelColor(px, py);
    });
  }

  /* ================= COPY ================= */

  void copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Copied: $text")),
    );
  }

  String get hex =>
      "#${pickedColor.value.toRadixString(16).substring(2).toUpperCase()}";

  String get rgb =>
      "RGB(${pickedColor.red}, ${pickedColor.green}, ${pickedColor.blue})";

  /* ================= UI ================= */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Image Color Picker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: isImageLoading ? null : pickImage,
              child: const Text("Pick Image"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Center(
                child: isImageLoading
                    ? _buildLoading()
                    : imageBytes == null
                        ? const Text("No image selected")
                        : _buildImagePicker(),
              ),
            ),

            const SizedBox(height: 20),

            _buildColorInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text("Loading image..."),
      ],
    );
  }

  Widget _buildImagePicker() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double viewW = constraints.maxWidth;
        double viewH = 300;

        return GestureDetector(
          onTapDown: (d) => handleTouch(d.localPosition, viewW, viewH),
          onPanUpdate: (d) => handleTouch(d.localPosition, viewW, viewH),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  imageBytes!,
                  width: viewW,
                  height: viewH,
                  fit: BoxFit.contain,
                ),
              ),

              if (cursorPos != null)
                Positioned(
                  left: cursorPos!.dx - 12,
                  top: cursorPos!.dy - 12,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      color: pickedColor,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 6,
                        )
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildColorInfo() {
    return Column(
      children: [
        Container(
          width: 160,
          height: 60,
          decoration: BoxDecoration(
            color: pickedColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 12),

        Text(hex, style: const TextStyle(fontSize: 16)),
        ElevatedButton(
          onPressed: () => copyText(hex),
          child: const Text("Copy HEX"),
        ),

        const SizedBox(height: 8),

        Text(rgb, style: const TextStyle(fontSize: 16)),
        ElevatedButton(
          onPressed: () => copyText(rgb),
          child: const Text("Copy RGB"),
        ),
      ],
    );
  }
}
