import 'package:flutter/material.dart';

import 'giris_ekrani.dart';

/// Dinamik Drawer ornegini bagimsiz olarak calistirmak istersek
/// kullanilabilecek main fonksiyonu.
///
/// Projenin asil main.dart'i Supabase Auth uygulamasini calistirir;
/// hocanin verdigi ornegi ayri test etmek icin bu dosyayi entry-point
/// olarak gosterebiliriz:
///
/// flutter run -t lib/dinamik_drawer/dinamik_drawer_app.dart
void main() {
  runApp(const DinamikDrawerApp());
}

class DinamikDrawerApp extends StatelessWidget {
  const DinamikDrawerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dinamik Drawer Menu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
        useMaterial3: true,
      ),
      home: const GirisEkrani(),
    );
  }
}
