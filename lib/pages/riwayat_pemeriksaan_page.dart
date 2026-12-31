import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RiwayatPemeriksaanPage extends StatelessWidget {
  const RiwayatPemeriksaanPage({super.key});

  // Menentukan warna berdasarkan kondisi perangkat.
  // Warna membantu pengguna mengenali kondisi perangkat dengan cepat.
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

  // Mengubah Firestore Timestamp menjadi tanggal dan waktu
  // dengan format Indonesia.
  String formatTanggal(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat(
        'dd MMMM yyyy, HH:mm',
        'id_ID',
      ).format(timestamp.toDate());
    }

    return 'Tanggal belum tersedia';
  }

  // Menampilkan detail pemeriksaan ketika pengguna
  // memilih salah satu riwayat pada daftar.
  void tampilkanDetail(BuildContext context, Map<String, dynamic> data) {
    // Mengambil daftar hasil pemeriksaan setiap komponen.
    final komponen = data['hasil_komponen'] as List? ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Detail ${data['kode_barang'] ?? '-'}'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Perangkat: ${data['kategori'] ?? '-'}'),
                  Text('Rating: ${data['rating'] ?? 0}/5'),
                  Text('Kondisi: ${data['kondisi'] ?? '-'}'),
                  const Divider(),

                  const Text(
                    'HASIL PEMERIKSAAN KOMPONEN',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  // Menampilkan pesan jika tidak ada data komponen.
                  if (komponen.isEmpty)
                    const Text('Tidak ada detail komponen.'),

                  // Menampilkan nama, kondisi, dan catatan
                  // untuk setiap komponen yang diperiksa.
                  ...komponen.map((item) {
                    final hasil = Map<String, dynamic>.from(item);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasil['nama'] ?? '-',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Kondisi: ${hasil['kondisi'] ?? '-'}'),
                          Text('Catatan: ${hasil['catatan'] ?? '-'}'),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemeriksaan'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      // StreamBuilder digunakan agar daftar riwayat
      // diperbarui secara otomatis ketika data Firestore berubah.
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('pemeriksaan')
            // Mengurutkan riwayat dari pemeriksaan terbaru.
            .orderBy('tanggal_pemeriksaan', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          // Menampilkan pesan apabila terjadi kesalahan
          // saat mengambil data dari Firestore.
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal memuat riwayat: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // Menampilkan indikator selama data masih dimuat.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Mengambil seluruh dokumen hasil pemeriksaan.
          final dokumen = snapshot.data?.docs ?? [];

          // Kondisi ketika belum ada riwayat pemeriksaan.
          if (dokumen.isEmpty) {
            return const Center(child: Text('Belum ada riwayat pemeriksaan.'));
          }

          // Menampilkan daftar riwayat pemeriksaan.
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: dokumen.length,
            itemBuilder: (context, index) {
              // Mengambil data setiap dokumen Firestore.
              final data = dokumen[index].data();

              // Mengambil informasi utama hasil pemeriksaan.
              final kode = data['kode_barang'] ?? '-';
              final kategori = data['kategori'] ?? '-';
              final kondisi = data['kondisi'] ?? '-';
              final rating = data['rating'] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(
                      Icons.assignment_turned_in,
                      color: Colors.green,
                    ),
                  ),
                  title: Text(
                    kode.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kategori.toString()),

                      // Menampilkan waktu pemeriksaan.
                      Text(formatTanggal(data['tanggal_pemeriksaan'])),

                      // Menampilkan rating dan kondisi perangkat.
                      Row(
                        children: [
                          const Icon(Icons.star, size: 17, color: Colors.amber),
                          Text(' $rating/5  '),
                          Text(
                            kondisi.toString(),
                            style: TextStyle(
                              color: warnaKondisi(kondisi.toString()),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Ikon penanda bahwa item dapat dibuka.
                  trailing: const Icon(Icons.chevron_right),

                  // Membuka dialog detail pemeriksaan.
                  onTap: () => tampilkanDetail(context, data),

                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
