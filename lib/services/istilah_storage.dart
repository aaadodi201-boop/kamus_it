import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/istilah.dart';

// Layanan penyimpanan lokal untuk membaca dan menyimpan daftar istilah sebagai satu string JSON.
class IstilahStorage {
  static const String _storageKey = 'daftar_istilah_it';

  // Membaca seluruh daftar istilah dari SharedPreferences.
  // Mengembalikan list kosong jika belum ada data atau format JSON tidak valid.
  Future<List<Istilah>> loadIstilah() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null || jsonString.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Istilah.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  // Menyimpan seluruh daftar istilah ke SharedPreferences sebagai satu string JSON.
  Future<void> saveIstilah(List<Istilah> daftarIstilah) async {
    final prefs = await SharedPreferences.getInstance();
    final listMap = daftarIstilah.map((item) => item.toJson()).toList();
    final jsonString = jsonEncode(listMap);
    await prefs.setString(_storageKey, jsonString);
  }
}
