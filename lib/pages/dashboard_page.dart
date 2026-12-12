
import 'package:flutter/material.dart';
import 'daftar_barang_page.dart';


// Dashboard utama aplikasi Inventaris Laboratorium Komputer.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold merupakan kerangka utama halaman.
    return Scaffold(
      // Bagian atas aplikasi.
      appBar: AppBar(
        title: const Text('Dashboard Inventaris'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,

        // Tombol untuk keluar dari dashboard.
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              // Kembali ke halaman login dan menghapus riwayat halaman.
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                    (route) => false,
              );
            },
          ),
        ],
      ),

      // Mengatur tampilan berdasarkan ukuran layar.
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Menentukan apakah perangkat memiliki layar lebar.
          final bool layarLebar = constraints.maxWidth >= 600;

          // Membuat halaman dapat digulir.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bagian sambutan dashboard.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Menampilkan gambar komputer dari assets.
                      Image.asset(
                        'assets/images/komputer.png',
                        width: layarLebar ? 150 : 100,
                        height: layarLebar ? 150 : 100,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(width: 16),

                      // Menampilkan tulisan sambutan.
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Aplikasi Inventaris Laboratorium Komputer',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Judul ringkasan inventaris.
                const Text(
                  'Ringkasan Inventaris',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Menampilkan kartu ringkasan dalam bentuk grid.
                GridView.count(
                  crossAxisCount: layarLebar ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: layarLebar ? 1.5 : 1.3,
                  children: [
                    kartuRingkasan(
                      'Total Barang',
                      '80',
                      Icons.inventory,
                    ),
                    kartuRingkasan(
                      'Kondisi Baik',
                      '60',
                      Icons.check_circle,
                    ),
                    kartuRingkasan(
                      'Rusak Ringan',
                      '20',
                      Icons.warning,
                    ),
                    kartuRingkasan(
                      'Rusak Berat',
                      '0',
                      Icons.error,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Tombol pertama untuk membuka daftar barang lokal.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Membuka halaman daftar barang lokal.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const DaftarBarangPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.inventory),
                    label: const Text('Lihat Daftar Barang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ),

                const SizedBox(height: 12),


              ],
            ),
          );
        },
      ),
    );
  }

  // Fungsi untuk membuat kartu ringkasan inventaris.
  Widget kartuRingkasan(
      String judul,
      String jumlah,
      IconData ikon,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.green.shade200,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ikon kartu.
          Icon(
            ikon,
            size: 30,
            color: Colors.green,
          ),

          const SizedBox(height: 8),

          // Jumlah barang.
          Text(
            jumlah,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Judul kartu.
          Text(
            judul,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
