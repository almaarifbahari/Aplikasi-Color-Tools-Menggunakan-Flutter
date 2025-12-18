import 'package:flutter/material.dart';
import 'colorpicker.dart';
import 'imgcolorpicker.dart';
import 'mixcolor.dart';
import 'descolor.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: ThemeData.dark().colorScheme.copyWith(
              secondary: Colors.indigo,
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black87,
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  /// Semua halaman utama aplikasi
  final pages = [
    ColorPickerPage(),
    ImgColorPickerPage(),
    MixColorPage(),     // ← sudah mendukung penyimpanan SharedPreferences
    DesColorPage(),     // ← halaman baru “12 warna standar”
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.white70,
        backgroundColor: Colors.black,

        onTap: (i) => setState(() => _index = i),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.color_lens),
            label: "Color Picker",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image),
            label: "Image Picker",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.palette),
            label: "Mix Color",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Deskripsi",
          ),
        ],
      ),
    );
  }
}
