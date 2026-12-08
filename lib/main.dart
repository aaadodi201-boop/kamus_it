import 'package:flutter/material.dart';

import 'screens/daftar_istilah_page.dart';

void main() {
  runApp(const MyApp());
}

// Widget utama aplikasi Kamus Istilah IT.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kamus Istilah IT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F5C6E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      ),
      home: const DaftarIstilahPage(),
    );
  }
}
