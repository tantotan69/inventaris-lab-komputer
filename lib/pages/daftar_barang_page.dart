
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/barang_model.dart';
import '../providers/barang_provider.dart';
import 'detail_barang_page.dart';

class DaftarBarangPage extends StatefulWidget {
  const DaftarBarangPage({super.key});

  @override
  State<DaftarBarangPage> createState() => _DaftarBarangPageState();
}

class _DaftarBarangPageState extends State<DaftarBarangPage> {
  static const String _baseUrl =
      'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/main/';

  // Nama file gambar berdasarkan ID kategori inventaris.
  static const Map<String, String> _gambarKategori = {
    'PC': 'pc.webp',
    'SERVER': 'server.webp',
    'MON': 'monitor.webp',
    'KEY': 'keyboard.webp',
    'MOU': 'mouse.webp',
    'CAM': 'webcam.webp',
    'HEADSET': 'headset.webp',
  };

  @override
  void initState() {
    super.initState();

    // Memuat inventaris ketika halaman pertama kali dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BarangProvider>().fetchBarang();
      }
    });
  }

  // ======================================================
  // MENGUBAH MODEL BARANG MENJADI MAP
  // ======================================================
  // Data tambahan pemeriksaan ikut dikirim ke halaman detail.
  // Dengan demikian, rating dan hasil komponen tidak hilang
  // ketika berpindah halaman.
  Map<String, dynamic> barangToMap(BarangModel barang) {
    return {
      'id': barang.id,
      'nama': barang.nama,
      'ikon': barang.ikon,
      'gambar': _gambarUrl(barang),
      'jumlah': barang.jumlah,

      'barang': barang.barang.map((unit) {
        return {
          'kode': unit.kode,
          'kondisi': unit.kondisi,
          'rating_terakhir': unit.ratingTerakhir,
          'hasil_komponen': unit.hasilKomponen,
          'diperiksa_pada': unit.diperiksaPada,
          'diperiksa_oleh': unit.diperiksaOleh,
        };
      }).toList(),
    };
  }

  // ======================================================
  // MENENTUKAN URL GAMBAR KATEGORI
  // ======================================================
  String _gambarUrl(BarangModel barang) {
    final idKategori = barang.id.toUpperCase();
    final namaFile = _gambarKategori[idKategori];

    if (namaFile != null) {
      return '$_baseUrl$namaFile?v=2';
    }

    return barang.gambar;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Inventaris'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              context.read<BarangProvider>().fetchBarang();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: Consumer<BarangProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat data inventaris'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: provider.fetchBarang,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final daftarBarang = provider.daftarBarang;

          if (daftarBarang.isEmpty) {
            return const Center(
              child: Text('Data inventaris belum tersedia'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: daftarBarang.length,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final barang = daftarBarang[index];
              final urlGambar = _gambarUrl(barang);

              return Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailBarangPage(
                          barang: barangToMap(barang),
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.network(
                          urlGambar,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          loadingBuilder:
                              (context, child, progress) {
                            if (progress == null) return child;

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder:
                              (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 35,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Gambar tidak tersedia',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    barang.id,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            Text(
                              barang.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${barang.jumlah} Unit',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Lihat Detail →',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
