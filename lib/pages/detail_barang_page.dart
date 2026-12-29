
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/barang_model.dart';
import '../providers/barang_provider.dart';
import 'pemeriksaan_pc_page.dart';
import 'pemeriksaan_perangkat_page.dart';

class DetailBarangPage extends StatefulWidget {
  final Map<String, dynamic> barang;

  const DetailBarangPage({
    super.key,
    required this.barang,
  });

  @override
  State<DetailBarangPage> createState() => _DetailBarangPageState();
}

class _DetailBarangPageState extends State<DetailBarangPage> {
  // Data unit yang sedang ditampilkan pada halaman detail.
  // Data ini diperbarui kembali setelah pemeriksaan selesai.
  late List<Map<String, dynamic>> _daftarUnit;

  @override
  void initState() {
    super.initState();

    _daftarUnit = (widget.barang['barang'] as List<dynamic>? ?? [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // ======================================================
  // MENGUBAH DATA MODEL UNIT MENJADI MAP
  // ======================================================
  // Digunakan ketika data terbaru diambil kembali dari Provider.
  Map<String, dynamic> _unitToMap(BarangUnit unit) {
    return {
      'kode': unit.kode,
      'kondisi': unit.kondisi,
      'rating_terakhir': unit.ratingTerakhir,
      'hasil_komponen': unit.hasilKomponen,
      'diperiksa_pada': unit.diperiksaPada,
      'diperiksa_oleh': unit.diperiksaOleh,
    };
  }

  // ======================================================
  // MEMUAT ULANG DATA UNIT SETELAH PEMERIKSAAN
  // ======================================================
  // Halaman pemeriksaan mengembalikan nilai true jika berhasil.
  // Provider kemudian mengambil data terbaru dari Firestore.
  Future<void> _muatUlangUnit(String kode) async {
    final provider = context.read<BarangProvider>();

    await provider.fetchBarang();

    if (!mounted) return;

    // Mencari kategori yang sedang dibuka.
    for (final kategori in provider.daftarBarang) {
      if (kategori.id != widget.barang['id']) continue;

      // Mencari unit berdasarkan kode unik.
      for (final unit in kategori.barang) {
        if (unit.kode == kode) {
          final index = _daftarUnit.indexWhere(
                (item) => item['kode']?.toString() == kode,
          );

          if (index != -1) {
            setState(() {
              _daftarUnit[index] = _unitToMap(unit);
            });
          }

          return;
        }
      }
    }
  }

  // ======================================================
  // WARNA LABEL KONDISI
  // ======================================================
  Color warnaKondisi(String kondisi) {
    switch (kondisi) {
      case 'Baik':
        return Colors.green;
      case 'Rusak Ringan':
        return Colors.orange;
      case 'Rusak Berat':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ======================================================
  // MENENTUKAN HALAMAN PEMERIKSAAN BERDASARKAN KATEGORI
  // ======================================================
  Widget halamanPemeriksaan(Map unit) {
    final nama =
    (widget.barang['nama'] ?? '').toString().toLowerCase();

    final gambar =
    (widget.barang['gambar'] ?? '').toString();

    if (nama.contains('keyboard')) {
      return PemeriksaanKeyboardPage(
        unit: unit,
        gambar: gambar,
      );
    }

    if (nama.contains('mouse')) {
      return PemeriksaanMousePage(
        unit: unit,
        gambar: gambar,
      );
    }

    if (nama.contains('monitor')) {
      return PemeriksaanMonitorPage(
        unit: unit,
        gambar: gambar,
      );
    }

    if (nama.contains('webcam')) {
      return PemeriksaanPerangkatPage(
        unit: unit,
        gambar: gambar,
        namaPerangkat: 'Webcam',
        ikon: Icons.camera_alt,
        komponen: [
          'Kondisi fisik webcam',
          'Kondisi lensa kamera',
          'Kualitas gambar',
          'Sensor kamera',
          'Kabel USB',
          'Konektor USB',
          'Mikrofon (jika tersedia)',
          'Dudukan atau penjepit webcam',
        ],
      );
    }

    if (nama.contains('server') ||
        nama.contains('komputer') ||
        nama.contains('pc')) {
      return PemeriksaanPcPage(
        unit: Map<String, dynamic>.from(unit),
      );
    }

    return PemeriksaanPerangkatPage(
      unit: unit,
      gambar: gambar,
      namaPerangkat: widget.barang['nama'] ?? 'Perangkat',
      ikon: Icons.devices_other,
      komponen: [
        'Kondisi fisik perangkat',
        'Kondisi kabel dan konektor',
        'Fungsi perangkat',
      ],
    );
  }

  // ======================================================
  // MEMBACA RATING DARI FIRESTORE
  // ======================================================
  int? _ambilRating(Map unit) {
    final nilai = unit['rating_terakhir'];

    if (nilai is num) {
      return nilai.toInt();
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.barang['nama'] ?? 'Detail Barang'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.barang['nama'] ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Total: ${widget.barang['jumlah']} unit'),
                const SizedBox(height: 8),
                const Text(
                  'Daftar Kondisi Unit:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _daftarUnit.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final unit = _daftarUnit[index];

                final kode = unit['kode']?.toString() ?? '';
                final rating = _ambilRating(unit);

                final kondisi =
                    unit['kondisi']?.toString() ??
                        'Belum diperiksa';

                final warna = warnaKondisi(kondisi);

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.inventory_2,
                      color: Colors.green,
                    ),
                    title: Text(
                      kode,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Bintang hanya ditampilkan jika rating tersedia.
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ketuk untuk pemeriksaan'),
                        if (rating != null)
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                    (i) => Icon(
                                  i < rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text('$rating/5'),
                            ],
                          ),
                      ],
                    ),

                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kondisi,
                        style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // Membuka halaman pemeriksaan unit.
                    onTap: () async {
                      final hasil = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              halamanPemeriksaan(unit),
                        ),
                      );

                      // Jika pemeriksaan berhasil, ambil data terbaru.
                      if (hasil == true && mounted) {
                        await _muatUlangUnit(kode);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
