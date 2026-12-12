
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/barang_model.dart';
import '../providers/barang_provider.dart';
import 'detail_barang_page.dart';

/// Halaman untuk menampilkan daftar kategori inventaris
/// yang datanya diperoleh dari BarangProvider.
class DaftarBarangPage extends StatefulWidget {
  const DaftarBarangPage({super.key});

  @override
  State<DaftarBarangPage> createState() => _DaftarBarangPageState();
}

class _DaftarBarangPageState extends State<DaftarBarangPage> {
  @override
  void initState() {
    super.initState();

    // Mengambil data inventaris ketika halaman pertama kali dibuka.
    // Post-frame callback memastikan proses dijalankan setelah widget selesai dibangun.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BarangProvider>().fetchBarang();
      }
    });
  }

  // Mengubah objek BarangModel menjadi Map agar tetap kompatibel
  // dengan DetailBarangPage yang menggunakan struktur data Map.
  Map<String, dynamic> barangToMap(BarangModel barang) {
    return {
      'id': barang.id,
      'nama': barang.nama,
      'ikon': barang.ikon,
      'gambar': barang.gambar,
      'jumlah': barang.jumlah,
      'barang': barang.barang.map((unit) {
        return {
          'kode': unit.kode,
          'kondisi': unit.kondisi,
        };
      }).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Inventaris'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Tombol untuk mengambil ulang data dari sumber internet.
          IconButton(
            onPressed: () {
              context.read<BarangProvider>().fetchBarang();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      // Consumer mendengarkan perubahan state BarangProvider
      // dan membangun ulang tampilan ketika data berubah.
      body: Consumer<BarangProvider>(
        builder: (context, provider, child) {

          // Menampilkan indikator ketika data sedang diambil.
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Menampilkan pesan kesalahan dan tombol untuk mencoba kembali.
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
                    onPressed: () {
                      provider.fetchBarang();
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          // Mengambil daftar kategori inventaris dari Provider.
          final daftarBarang = provider.daftarBarang;

          // Menampilkan pesan apabila belum ada data yang tersedia.
          if (daftarBarang.isEmpty) {
            return const Center(
              child: Text('Data inventaris belum tersedia'),
            );
          }

          // Menampilkan kategori inventaris dalam bentuk grid dua kolom.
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

              // Membuat kartu untuk setiap kategori inventaris.
              return Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    // Membuka halaman detail kategori yang dipilih.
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
                      // Menampilkan gambar kategori dari internet.
                      Expanded(
                        child: Image.network(
                          barang.gambar,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder:
                              (context, child, progress) {
                            if (progress == null) return child;

                            // Menampilkan indikator selama gambar dimuat.
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // Menampilkan pengganti apabila gambar gagal dimuat.
                            return Container(
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const Text(
                                'Gambar tidak tersedia',
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            // Menampilkan nama kategori dan jumlah unit.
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
