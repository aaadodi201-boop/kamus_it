import 'package:flutter/material.dart';

import '../models/istilah.dart';
import '../services/istilah_storage.dart';
import 'detail_istilah_page.dart';
import 'form_istilah_page.dart';

// Fungsi pengurut tunggal agar daftar istilah selalu urut abjad
// tanpa membedakan huruf besar dan kecil.
List<Istilah> urutkanIstilah(List<Istilah> daftar) {
  final hasil = List<Istilah>.from(daftar);
  hasil.sort(
    (a, b) => a.istilah.trim().toLowerCase().compareTo(
      b.istilah.trim().toLowerCase(),
    ),
  );
  return hasil;
}

// Halaman utama yang menampilkan daftar istilah IT secara terurut abjad.
class DaftarIstilahPage extends StatefulWidget {
  const DaftarIstilahPage({super.key});

  @override
  State<DaftarIstilahPage> createState() => _DaftarIstilahPageState();
}

class _DaftarIstilahPageState extends State<DaftarIstilahPage> {
  final IstilahStorage _storage = IstilahStorage();
  final TextEditingController _cariController = TextEditingController();

  List<Istilah> _daftarIstilah = [];
  String _kataKunci = '';
  bool _sedangMemuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muatDaftarIstilah();
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  // Mengosongkan kolom pencarian dan menampilkan kembali seluruh daftar.
  void _kosongkanPencarian() {
    _cariController.clear();
    setState(() {
      _kataKunci = '';
    });
  }

  // Memfilter tampilan berdasarkan kata kunci tanpa mengubah data asli,
  // lalu tetap mengurutkan hasilnya melalui fungsi pengurut tunggal.
  List<Istilah> _ambilDaftarTampil() {
    final query = _kataKunci.trim().toLowerCase();
    if (query.isEmpty) {
      return urutkanIstilah(_daftarIstilah);
    }

    final hasilFilter = _daftarIstilah
        .where((item) => item.istilah.toLowerCase().contains(query))
        .toList();
    return urutkanIstilah(hasilFilter);
  }

  // Memuat data dari SharedPreferences saat halaman dibuka.
  Future<void> _muatDaftarIstilah() async {
    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });

    try {
      final dataTersimpan = await _storage.loadIstilah();

      if (!mounted) return;
      setState(() {
        _daftarIstilah = urutkanIstilah(dataTersimpan);
        _sedangMemuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal memuat data istilah dari penyimpanan lokal.';
        _sedangMemuat = false;
      });
    }
  }

  // Membuka halaman form tambah istilah, lalu menyimpan hasilnya jika ada.
  Future<void> _bukaFormTambah() async {
    final istilahBaru = await Navigator.push<Istilah>(
      context,
      MaterialPageRoute(
        builder: (context) => FormIstilahPage(daftarIstilah: _daftarIstilah),
      ),
    );

    if (istilahBaru == null) return;

    final daftarBaru = urutkanIstilah([..._daftarIstilah, istilahBaru]);
    try {
      await _storage.saveIstilah(daftarBaru);
      if (!mounted) return;
      setState(() {
        _daftarIstilah = daftarBaru;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan istilah baru ke penyimpanan lokal.'),
          ),
        );
    }
  }

  // Membuka halaman detail, lalu memperbarui atau menghapus data berdasarkan id.
  Future<void> _bukaDetailIstilah(Istilah istilah) async {
    final hasil = await Navigator.push<HasilDetailIstilah>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailIstilahPage(
          istilah: istilah,
          daftarIstilah: _daftarIstilah,
        ),
      ),
    );

    if (hasil == null) return;

    List<Istilah> daftarBaru;
    if (hasil.dihapus) {
      // Hapus berdasarkan id istilah, bukan indeks daftar.
      daftarBaru = _daftarIstilah
          .where((item) => item.id != istilah.id)
          .toList();
    } else if (hasil.istilahDiperbarui != null) {
      final diperbarui = hasil.istilahDiperbarui!;
      // Ubah berdasarkan id istilah, bukan indeks daftar.
      daftarBaru = _daftarIstilah
          .map((item) => item.id == diperbarui.id ? diperbarui : item)
          .toList();
    } else {
      return;
    }

    final daftarTerurut = urutkanIstilah(daftarBaru);
    try {
      await _storage.saveIstilah(daftarTerurut);
      if (!mounted) return;
      setState(() {
        _daftarIstilah = daftarTerurut;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui data di penyimpanan lokal.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Daftar tampil selalu difilter dari data asli dan diurutkan lewat satu fungsi pengurut.
    final daftarTampil = _ambilDaftarTampil();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Kamus Istilah IT'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        scrolledUnderElevation: 1,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFDCE1E8)),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _bangunKonten(daftarTampil),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        tooltip: 'Tambah istilah',
        backgroundColor: const Color(0xFF0F5C6E),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Kolom pencarian langsung saat mengetik dengan tombol hapus teks.
  Widget _bangunKolomPencarian() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _cariController,
        textInputAction: TextInputAction.search,
        onChanged: (nilai) {
          setState(() {
            _kataKunci = nilai;
          });
        },
        decoration: InputDecoration(
          labelText: 'Cari istilah',
          hintText: 'Ketik nama istilah...',
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(color: Color(0xFF374151)),
          hintStyle: const TextStyle(color: Color(0xFF6B7280)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF4B5563)),
          suffixIcon: _kataKunci.isNotEmpty
              ? IconButton(
                  onPressed: _kosongkanPencarian,
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, color: Color(0xFF4B5563)),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF6B7280)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF0F5C6E), width: 2),
          ),
        ),
      ),
    );
  }

  // Memilih tampilan sesuai state: memuat, gagal, atau kolom pencarian + daftar.
  Widget _bangunKonten(List<Istilah> daftarTampil) {
    if (_sedangMemuat) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF0F5C6E)),
            SizedBox(height: 12),
            Text(
              'Memuat daftar istilah...',
              style: TextStyle(color: Color(0xFF374151), fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _pesanError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _muatDaftarIstilah,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F5C6E),
                  minimumSize: const Size(120, 48),
                ),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _bangunKolomPencarian(),
        Expanded(child: _bangunAreaDaftar(daftarTampil)),
      ],
    );
  }

  // Menampilkan pesan kosong sesuai kondisi (data kosong vs hasil cari kosong) atau daftar istilah.
  Widget _bangunAreaDaftar(List<Istilah> daftarTampil) {
    if (_daftarIstilah.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Belum ada data',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Daftar istilah IT masih kosong. Gunakan tombol tambah untuk mulai mencatat istilah.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (daftarTampil.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Istilah tidak ditemukan',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tidak ada istilah yang cocok dengan "${_kataKunci.trim()}".',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _kosongkanPencarian,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0F5C6E),
                  minimumSize: const Size(120, 44),
                ),
                child: const Text('Hapus pencarian'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      // Beri ruang bawah agar item terakhir tidak tertutup FloatingActionButton.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: daftarTampil.length,
      itemBuilder: (context, index) {
        final item = daftarTampil[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _bangunItemIstilah(item),
        );
      },
    );
  }

  // Membangun satu kartu istilah berisi nama istilah, kategori, dan cuplikan arti.
  Widget _bangunItemIstilah(Istilah item) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => _bukaDetailIstilah(item),
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFDCE1E8)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.istilah,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F2F5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.kategori,
                      style: const TextStyle(
                        color: Color(0xFF0D4C5B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.arti,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF374151),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
