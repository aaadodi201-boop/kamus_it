import 'package:flutter/material.dart';

import '../models/istilah.dart';
import '../services/istilah_storage.dart';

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

  List<Istilah> _daftarIstilah = [];
  bool _sedangMemuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muatDaftarIstilah();
  }

  // Memuat data dari SharedPreferences saat halaman dibuka.
  Future<void> _muatDaftarIstilah() async {
    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });

    try {
      final dataTersimpan = await _storage.loadIstilah();

      // TODO hapus dummy
      final dataAwal = dataTersimpan.isEmpty ? _buatDataDummy() : dataTersimpan;

      if (!mounted) return;
      setState(() {
        _daftarIstilah = urutkanIstilah(dataAwal);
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

  // TODO hapus dummy
  List<Istilah> _buatDataDummy() {
    return const [
      Istilah(
        id: 'dummy-1',
        istilah: 'Router',
        arti:
            'Perangkat jaringan yang meneruskan paket data antar jaringan berdasarkan alamat IP tujuan.',
        contohPenggunaan:
            'Router di rumah menghubungkan laptop dan ponsel ke jaringan internet.',
        kategori: 'Jaringan',
      ),
      Istilah(
        id: 'dummy-2',
        istilah: 'Variabel',
        arti:
            'Wadah bernama di dalam memori untuk menyimpan nilai yang dapat dibaca atau diubah saat program berjalan.',
        contohPenggunaan:
            'Variabel jumlahData digunakan untuk menghitung total istilah yang tersimpan.',
        kategori: 'Pemrograman',
      ),
      Istilah(
        id: 'dummy-3',
        istilah: 'Primary Key',
        arti:
            'Kolom atau kombinasi kolom yang mengidentifikasi setiap baris data secara unik di dalam tabel.',
        contohPenggunaan:
            'Kolom id_mahasiswa dijadikan primary key pada tabel mahasiswa.',
        kategori: 'Basis Data',
      ),
    ];
  }

  // Placeholder sementara untuk tombol tambah sebelum halaman form dibuat.
  void _tampilkanInfoTambahSementara() {
    // TODO: arahkan ke halaman form tambah istilah dengan Navigator.push.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Form tambah istilah belum tersedia pada tahap ini.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Pastikan daftar yang ditampilkan selalu melewati satu fungsi pengurut.
    final daftarTerurut = urutkanIstilah(_daftarIstilah);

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
            child: _bangunKonten(daftarTerurut),
          ),
        ),
      ),
      // TODO: sambungkan tombol ini ke halaman form istilah pada tahap berikutnya.
      floatingActionButton: FloatingActionButton(
        onPressed: _tampilkanInfoTambahSementara,
        tooltip: 'Tambah istilah (segera hadir)',
        backgroundColor: const Color(0xFF0F5C6E),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Memilih tampilan sesuai state: memuat, gagal, kosong, atau berisi data.
  Widget _bangunKonten(List<Istilah> daftarTerurut) {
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

    if (daftarTerurut.isEmpty) {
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

    return ListView.builder(
      // Beri ruang bawah agar item terakhir tidak tertutup FloatingActionButton.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: daftarTerurut.length,
      itemBuilder: (context, index) {
        final item = daftarTerurut[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _bangunItemIstilah(item),
        );
      },
    );
  }

  // Membangun satu kartu istilah berisi nama istilah, kategori, dan cuplikan arti.
  Widget _bangunItemIstilah(Istilah item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
    );
  }
}
