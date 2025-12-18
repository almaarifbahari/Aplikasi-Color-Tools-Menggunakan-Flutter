import 'package:flutter/material.dart';

class DesColorPage extends StatelessWidget {
  DesColorPage({super.key});

  final List<Map<String, dynamic>> colorData = [
    {
      "name": "Merah (Red)",
      "color": Colors.red,
      "character": "Melambangkan energi, kekuatan, keberanian, dan emosi yang kuat. Sering digunakan untuk menarik perhatian."
    },
    {
      "name": "Biru (Blue)",
      "color": Colors.blue,
      "character": "Memberikan kesan tenang, stabil, profesional, dan dapat dipercaya. Warna yang menenangkan."
    },
    {
      "name": "Kuning (Yellow)",
      "color": Colors.yellow,
      "character": "Warna yang ceria, penuh harapan, optimisme, dan kreativitas. Mudah terlihat dari jarak jauh."
    },
    {
      "name": "Hijau (Green)",
      "color": Colors.green,
      "character": "Simbol keseimbangan, alam, pertumbuhan, dan kesehatan. Menenangkan dan segar."
    },
    {
      "name": "Oranye (Orange)",
      "color": Colors.orange,
      "character": "Menggambarkan antusiasme, keceriaan, dan semangat. Ramah dan energik."
    },
    {
      "name": "Ungu (Purple)",
      "color": Colors.purple,
      "character": "Mewakili kemewahan, kreativitas, spiritual, dan misteri. Kesan elegan dan premium."
    },
    {
      "name": "Hitam (Black)",
      "color": Colors.black,
      "character": "Kuat, tegas, elegan, dan formal. Memberikan kesan misterius dan modern."
    },
    {
      "name": "Putih (White)",
      "color": Colors.white,
      "character": "Melambangkan kesucian, kesederhanaan, kebersihan, dan minimalisme."
    },
    {
      "name": "Coklat (Brown)",
      "color": Colors.brown,
      "character": "Hangat, membumi, stabil, dan natural. Memberikan rasa nyaman."
    },
    {
      "name": "Abu-Abu (Grey)",
      "color": Colors.grey,
      "character": "Netral, modern, profesional, dan minimalis. Melambangkan keseimbangan."
    },
    {
      "name": "Pink (Magenta)",
      "color": Colors.pink,
      "character": "Lembut, manis, penuh kasih sayang dan kehangatan. Memberikan kesan feminin."
    },
    {
      "name": "Indigo",
      "color": Colors.indigo,
      "character": "Dalam, misterius, elegan dan cerdas. Sering digunakan untuk tema modern dan profesional."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Deskripsi Warna"),
        backgroundColor: Colors.black87,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: colorData.length,
        itemBuilder: (context, index) {
          final item = colorData[index];

          return Card(
            color: Colors.grey.shade900,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: item["color"],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24),
                ),
              ),
              title: Text(
                item["name"],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              subtitle: Text(
                item["character"],
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
