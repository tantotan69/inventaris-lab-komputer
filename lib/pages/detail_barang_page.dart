
import 'package:flutter/material.dart';
import 'pemeriksaan_pc_page.dart';
import 'pemeriksaan_perangkat_page.dart';
import 'rating_utils.dart';

class DetailBarangPage extends StatelessWidget {
  final Map<String, dynamic> barang;

  const DetailBarangPage({
    super.key,
    required this.barang,
  });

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

  Widget halamanPemeriksaan(Map unit) {
    final nama = (barang['nama'] ?? '').toString().toLowerCase();
    final gambar = (barang['gambar'] ?? '').toString();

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
    final List daftarUnit = barang['barang'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(barang['nama'] ?? 'Detail Barang'),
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
                  barang['nama'] ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Total: ${barang['jumlah']} unit'),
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
              itemCount: daftarUnit.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final unit = daftarUnit[index];
                final kondisi =
                    unit['kondisi'] ?? 'Belum diperiksa';
                final rating =
                RatingUtils.ambil(unit['kode'].toString());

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
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              halamanPemeriksaan(unit),
                        ),
                      );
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
