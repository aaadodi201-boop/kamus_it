// Model data untuk satu istilah IT beserta arti, contoh penggunaan, dan kategorinya.
class Istilah {
  // Daftar kategori tetap yang diizinkan di aplikasi.
  static const List<String> daftarKategori = [
    'Jaringan',
    'Pemrograman',
    'Basis Data',
    'Lainnya',
  ];

  final String id;
  final String istilah;
  final String arti;
  final String contohPenggunaan;
  final String kategori;

  const Istilah({
    required this.id,
    required this.istilah,
    required this.arti,
    required this.contohPenggunaan,
    required this.kategori,
  });

  // Mengubah objek Istilah menjadi Map agar bisa disimpan ke JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'istilah': istilah,
      'arti': arti,
      'contohPenggunaan': contohPenggunaan,
      'kategori': kategori,
    };
  }

  // Membuat objek Istilah dari Map JSON dengan nilai default jika ada field yang hilang.
  factory Istilah.fromJson(Map<String, dynamic> json) {
    final kategoriMentah = json['kategori']?.toString() ?? '';
    final kategoriValid = daftarKategori.contains(kategoriMentah)
        ? kategoriMentah
        : 'Lainnya';

    return Istilah(
      id: json['id']?.toString() ?? '',
      istilah: json['istilah']?.toString() ?? '',
      arti: json['arti']?.toString() ?? '',
      contohPenggunaan: json['contohPenggunaan']?.toString() ?? '',
      kategori: kategoriValid,
    );
  }

  // Membuat salinan Istilah baru dengan sebagian field yang diubah.
  Istilah copyWith({
    String? id,
    String? istilah,
    String? arti,
    String? contohPenggunaan,
    String? kategori,
  }) {
    return Istilah(
      id: id ?? this.id,
      istilah: istilah ?? this.istilah,
      arti: arti ?? this.arti,
      contohPenggunaan: contohPenggunaan ?? this.contohPenggunaan,
      kategori: kategori ?? this.kategori,
    );
  }
}
