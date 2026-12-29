
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RiwayatPemeriksaanPage extends StatelessWidget {
  const RiwayatPemeriksaanPage({super.key});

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

  String formatTanggal(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat(
        'dd MMMM yyyy, HH:mm',
        'id_ID',
      ).format(timestamp.toDate());
    }

    return 'Tanggal belum tersedia';
  }

  void tampilkanDetail(BuildContext context, Map<String, dynamic> data) {
    final komponen = data['hasil_komponen'] as List? ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Detail ${data['kode_barang'] ?? '-'}',
          ),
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

                  if (komponen.isEmpty)
                    const Text('Tidak ada detail komponen.'),

                  ...komponen.map((item) {
                    final hasil = Map<String, dynamic>.from(item);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasil['nama'] ?? '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Kondisi: ${hasil['kondisi'] ?? '-'}',
                          ),
                          Text(
                            'Catatan: ${hasil['catatan'] ?? '-'}',
                          ),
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
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('pemeriksaan')
            .orderBy(
          'tanggal_pemeriksaan',
          descending: true,
        )
            .snapshots(),
        builder: (context, snapshot) {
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

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final dokumen = snapshot.data?.docs ?? [];

          if (dokumen.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat pemeriksaan.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: dokumen.length,
            itemBuilder: (context, index) {
              final data = dokumen[index].data();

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
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kategori.toString()),
                      Text(formatTanggal(data['tanggal_pemeriksaan'])),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 17,
                            color: Colors.amber,
                          ),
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
                  trailing: const Icon(Icons.chevron_right),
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
