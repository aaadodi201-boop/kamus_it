import 'package:flutter/material.dart';

import '../models/istilah.dart';
import 'form_istilah_page.dart';

// Hasil aksi yang dikembalikan dari halaman detail ke halaman daftar.
class HasilDetailIstilah {
  final bool dihapus;
  final Istilah? istilahDiperbarui;

  const HasilDetailIstilah({this.dihapus = false, this.istilahDiperbarui});
}

// Halaman untuk melihat detail satu istilah, mengubahnya, atau menghapusnya.
class DetailIstilahPage extends StatefulWidget {
  final Istilah istilah;
  final List<Istilah> daftarIstilah;

  const DetailIstilahPage({
    super.key,
    required this.istilah,
    required this.daftarIstilah,
  });

  @override
  State<DetailIstilahPage> createState() => _DetailIstilahPageState();
}

class _DetailIstilahPageState extends State<DetailIstilahPage> {
  late Istilah _istilah;
  late List<Istilah> _daftarSaatIni;
  bool _sudahDiubah = false;

  @override
  void initState() {
    super.initState();
    _istilah = widget.istilah;
    _daftarSaatIni = List<Istilah>.from(widget.daftarIstilah);
  }

  // Membuka halaman form dalam mode ubah lalu memperbarui tampilan detail berdasarkan id.
  Future<void> _bukaFormUbah() async {
    final hasil = await Navigator.push<Istilah>(
      context,
      MaterialPageRoute(
        builder: (context) => FormIstilahPage(
          istilahAwal: _istilah,
          daftarIstilah: _daftarSaatIni,
        ),
      ),
    );

    if (hasil == null || !mounted) return;

    setState(() {
      _istilah = hasil;
      _daftarSaatIni = _daftarSaatIni
          .map((item) => item.id == hasil.id ? hasil : item)
          .toList();
      _sudahDiubah = true;
    });
  }

  // Menampilkan dialog konfirmasi sebelum menghapus istilah.
  Future<void> _konfirmasiHapus() async {
    final yakinHapus = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Hapus Istilah',
            style: TextStyle(
              color: Color(0xFF111827),
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Yakin ingin menghapus istilah "${_istilah.istilah}"? Data yang dihapus tidak bisa dikembalikan.',
            style: const TextStyle(color: Color(0xFF374151), height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                minimumSize: const Size(64, 44),
              ),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB91C1C),
                foregroundColor: Colors.white,
                minimumSize: const Size(76, 44),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakinHapus != true || !mounted) return;

    Navigator.pop(context, const HasilDetailIstilah(dihapus: true));
  }

  // Mengembalikan hasil perubahan saat pengguna menekan tombol kembali.
  void _kembaliKeDaftar() {
    Navigator.pop(
      context,
      _sudahDiubah ? HasilDetailIstilah(istilahDiperbarui: _istilah) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<HasilDetailIstilah>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _kembaliKeDaftar();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: AppBar(
          title: const Text('Detail Istilah'),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFDCE1E8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F2F5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _istilah.kategori,
                              style: const TextStyle(
                                color: Color(0xFF0D4C5B),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _istilah.istilah,
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFDCE1E8),
                            ),
                          ),
                          const Text(
                            'Arti',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _istilah.arti,
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 15,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Contoh Penggunaan',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F8FA),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFDCE1E8),
                              ),
                            ),
                            child: Text(
                              _istilah.contohPenggunaan,
                              style: const TextStyle(
                                color: Color(0xFF374151),
                                fontSize: 15,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _bukaFormUbah,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Ubah'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0F5C6E),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _konfirmasiHapus,
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Hapus'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB91C1C),
                              side: const BorderSide(
                                color: Color(0xFFB91C1C),
                                width: 1.5,
                              ),
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
