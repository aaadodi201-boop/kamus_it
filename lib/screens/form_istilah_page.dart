import 'package:flutter/material.dart';

import '../models/istilah.dart';

// Halaman form untuk menambah istilah baru atau mengubah istilah yang sudah ada.
class FormIstilahPage extends StatefulWidget {
  final Istilah? istilahAwal;
  final List<Istilah> daftarIstilah;

  const FormIstilahPage({
    super.key,
    this.istilahAwal,
    required this.daftarIstilah,
  });

  @override
  State<FormIstilahPage> createState() => _FormIstilahPageState();
}

class _FormIstilahPageState extends State<FormIstilahPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _istilahController;
  late final TextEditingController _artiController;
  late final TextEditingController _contohController;
  late String _kategoriTerpilih;

  bool get _modeUbah => widget.istilahAwal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.istilahAwal;
    _istilahController = TextEditingController(text: awal?.istilah ?? '');
    _artiController = TextEditingController(text: awal?.arti ?? '');
    _contohController = TextEditingController(
      text: awal?.contohPenggunaan ?? '',
    );
    _kategoriTerpilih =
        awal != null && Istilah.daftarKategori.contains(awal.kategori)
        ? awal.kategori
        : Istilah.daftarKategori.first;
  }

  @override
  void dispose() {
    _istilahController.dispose();
    _artiController.dispose();
    _contohController.dispose();
    super.dispose();
  }

  // Memeriksa apakah istilah sudah dipakai item lain (abaikan huruf besar/kecil dan spasi).
  bool _sudahAdaDuplikat(String teksMasukan) {
    final target = teksMasukan.trim().toLowerCase();
    final idSedangDiubah = widget.istilahAwal?.id;

    for (final item in widget.daftarIstilah) {
      if (idSedangDiubah != null && item.id == idSedangDiubah) {
        continue;
      }
      if (item.istilah.trim().toLowerCase() == target) {
        return true;
      }
    }
    return false;
  }

  // Memvalidasi form lalu mengembalikan objek Istilah ke halaman sebelumnya.
  void _simpanIstilah() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final istilahBersih = _istilahController.text.trim();
    final artiBersih = _artiController.text.trim();
    final contohBersih = _contohController.text.trim();

    final hasilIstilah = _modeUbah
        ? widget.istilahAwal!.copyWith(
            istilah: istilahBersih,
            arti: artiBersih,
            contohPenggunaan: contohBersih,
            kategori: _kategoriTerpilih,
          )
        : Istilah(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            istilah: istilahBersih,
            arti: artiBersih,
            contohPenggunaan: contohBersih,
            kategori: _kategoriTerpilih,
          );

    Navigator.pop(context, hasilIstilah);
  }

  // Dekorasi input seragam dengan kontras batas >= 3:1 dan label terlihat jelas.
  InputDecoration _dekorasiInput({
    required String label,
    String? petunjuk,
    bool rataAtas = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: petunjuk,
      alignLabelWithHint: rataAtas,
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: Color(0xFF374151)),
      hintStyle: const TextStyle(color: Color(0xFF6B7280)),
      errorStyle: const TextStyle(
        color: Color(0xFFB91C1C),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF6B7280)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF0F5C6E), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFB91C1C), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFB91C1C), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Istilah' : 'Tambah Istilah'),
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
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDCE1E8)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _istilahController,
                        textInputAction: TextInputAction.next,
                        decoration: _dekorasiInput(
                          label: 'Istilah',
                          petunjuk: 'Contoh: DNS atau Firewall',
                        ),
                        validator: (value) {
                          final teks = value?.trim() ?? '';
                          if (teks.isEmpty) {
                            return 'Istilah wajib diisi';
                          }
                          if (_sudahAdaDuplikat(teks)) {
                            return 'Istilah sudah ada di kamus';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _artiController,
                        minLines: 3,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        decoration: _dekorasiInput(
                          label: 'Arti',
                          petunjuk: 'Tulis penjelasan singkat dari istilah ini',
                          rataAtas: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Arti istilah wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contohController,
                        minLines: 3,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        decoration: _dekorasiInput(
                          label: 'Contoh Penggunaan',
                          petunjuk: 'Tulis contoh penerapan istilah ini',
                          rataAtas: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Contoh penggunaan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _kategoriTerpilih,
                        decoration: _dekorasiInput(label: 'Kategori'),
                        items: Istilah.daftarKategori
                            .map(
                              (kategori) => DropdownMenuItem<String>(
                                value: kategori,
                                child: Text(kategori),
                              ),
                            )
                            .toList(),
                        onChanged: (nilaiBaru) {
                          if (nilaiBaru == null) return;
                          setState(() {
                            _kategoriTerpilih = nilaiBaru;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kategori wajib dipilih';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _simpanIstilah,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0F5C6E),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
