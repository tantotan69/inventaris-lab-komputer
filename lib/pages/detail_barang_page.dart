
import 'package:flutter/material.dart';
import 'pemeriksaan_pc_page.dart';
import 'pemeriksaan_perangkat_page.dart';
import 'rating_utils.dart';

/// Halaman untuk menampilkan detail kategori dan daftar unit barang.
/// Pengguna dapat memilih unit untuk melakukan pemeriksaan perangkat.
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

  // Menentukan warna label berdasarkan kondisi perangkat.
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

  // Menentukan kondisi perangkat berdasarkan hasil rating pemeriksaan terbaru.
  // Jika belum ada rating, kondisi awal dari data JSON tetap digunakan.
  String kondisiDariRating(int? rating, String kondisiAwal) {
    if (rating == null) {
      return kondisiAwal;
    }

    if (rating == 5) {
      return 'Baik';
    } else if (rating >= 3) {
      return 'Rusak Ringan';
    } else {
      return 'Rusak Berat';
    }
  }

  // Memilih halaman pemeriksaan sesuai jenis kategori perangkat.
  // Keyboard, Mouse, Monitor, dan PC memiliki halaman pemeriksaan masing-masing.
  Widget halamanPemeriksaan(Map unit) {
    final nama =
    (widget.barang['nama'] ?? '').toString().toLowerCase();
    final gambar = (widget.barang['gambar'] ?? '').toString();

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

    return PemeriksaanPcPage(
      unit: Map<String, dynamic>.from(unit),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil daftar unit dari kategori barang yang dipilih.
    final List daftarUnit = widget.barang['barang'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.barang['nama'] ?? 'Detail Barang'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Menampilkan informasi kategori dan jumlah seluruh unit.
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

          // Menampilkan seluruh unit dalam bentuk daftar.
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: daftarUnit.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final unit = daftarUnit[index];

                // Mengambil rating hasil pemeriksaan berdasarkan kode unit.
                final rating =
                RatingUtils.ambil(unit['kode'].toString());

                // Menggunakan kondisi awal jika unit belum diperiksa.
                final kondisiAwal =
                    unit['kondisi'] ?? 'Belum diperiksa';

                // Menyesuaikan label kondisi dengan hasil rating terbaru.
                final kondisi = kondisiDariRating(
                  rating,
                  kondisiAwal,
                );

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.inventory_2,
                      color: Colors.green,
                    ),
                    title: Text(
                      unit['kode'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ketuk untuk pemeriksaan'),

                        // Menampilkan lima bintang jika unit sudah diperiksa.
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

                    // Menampilkan status kondisi dengan warna yang sesuai.
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: warnaKondisi(kondisi)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kondisi,
                        style: TextStyle(
                          color: warnaKondisi(kondisi),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    onTap: () async {
                      // Membuka halaman pemeriksaan sesuai jenis perangkat.
                      final hasil = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              halamanPemeriksaan(unit),
                        ),
                      );

                      // Memperbarui tampilan setelah pemeriksaan berhasil diselesaikan.
                      if (hasil == true && mounted) {
                        setState(() {});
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
