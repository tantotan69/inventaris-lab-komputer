
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pemeriksaan_pc_page.dart';
import 'rating_utils.dart';

/// =======================================================
/// HALAMAN PEMERIKSAAN KEYBOARD
/// =======================================================

class PemeriksaanKeyboardPage extends StatelessWidget {
  final Map unit;
  final String gambar;

  const PemeriksaanKeyboardPage({
    super.key,
    required this.unit,
    required this.gambar,
  });

  @override
  Widget build(BuildContext context) {
    return PemeriksaanPerangkatPage(
      unit: unit,
      gambar: gambar,
      namaPerangkat: 'Keyboard',
      ikon: Icons.keyboard,
      komponen: [
        'Kondisi fisik keyboard',
        'Huruf dan angka pada tombol',
        'Tombol huruf dan angka',
        'Tombol khusus (Enter, Shift, Ctrl, Alt)',
        'Respons tombol saat ditekan',
        'Kabel USB dan konektor',
      ],
    );
  }
}

/// =======================================================
/// HALAMAN PEMERIKSAAN MOUSE
/// =======================================================

class PemeriksaanMousePage extends StatelessWidget {
  final Map unit;
  final String gambar;

  const PemeriksaanMousePage({
    super.key,
    required this.unit,
    required this.gambar,
  });

  @override
  Widget build(BuildContext context) {
    return PemeriksaanPerangkatPage(
      unit: unit,
      gambar: gambar,
      namaPerangkat: 'Mouse',
      ikon: Icons.mouse,
      komponen: [
        'Kondisi fisik mouse',
        'Klik kiri',
        'Klik kanan',
        'Scroll wheel',
        'Sensor optik',
        'Pergerakan kursor',
        'Kabel USB dan konektor',
      ],
    );
  }
}

/// =======================================================
/// HALAMAN PEMERIKSAAN MONITOR
/// =======================================================

class PemeriksaanMonitorPage extends StatelessWidget {
  final Map unit;
  final String gambar;

  const PemeriksaanMonitorPage({
    super.key,
    required this.unit,
    required this.gambar,
  });

  @override
  Widget build(BuildContext context) {
    return PemeriksaanPerangkatPage(
      unit: unit,
      gambar: gambar,
      namaPerangkat: 'Monitor',
      ikon: Icons.monitor,
      komponen: [
        'Kondisi fisik layar',
        'Tampilan gambar',
        'Resolusi dan ketajaman',
        'Warna layar',
        'Titik mati (Dead Pixel)',
        'Tombol Power',
        'Tombol pengaturan (OSD)',
        'Port HDMI / VGA',
        'Kabel daya dan kabel display',
        'Dudukan monitor',
      ],
    );
  }
}

/// =======================================================
/// HALAMAN PEMERIKSAAN UMUM PERANGKAT
/// =======================================================

class PemeriksaanPerangkatPage extends StatefulWidget {
  final Map unit;
  final String gambar;
  final String namaPerangkat;
  final IconData ikon;
  final List<String> komponen;

  const PemeriksaanPerangkatPage({
    super.key,
    required this.unit,
    required this.gambar,
    required this.namaPerangkat,
    required this.ikon,
    required this.komponen,
  });

  @override
  State<PemeriksaanPerangkatPage> createState() =>
      _PemeriksaanPerangkatPageState();
}

class _PemeriksaanPerangkatPageState
    extends State<PemeriksaanPerangkatPage> {

  // Menyimpan kondisi setiap komponen.
  final Map<String, String> kondisi = {};

  // Menyimpan catatan setiap komponen.
  final Map<String, TextEditingController> catatan = {};

  // Status proses penyimpanan.
  bool sedangMenyimpan = false;

  // Pilihan kondisi komponen.
  final List<String> pilihanKondisi = [
    'Belum diperiksa',
    'Baik',
    'Rusak Ringan',
    'Rusak Berat',
  ];

  @override
  void initState() {
    super.initState();

    for (final item in widget.komponen) {
      kondisi[item] = 'Belum diperiksa';
      catatan[item] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final controller in catatan.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // Menentukan warna berdasarkan kondisi.
  Color warna(String value) {
    switch (value) {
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

  // Mengubah rating menjadi kondisi akhir perangkat.
  String kondisiDariRating(int rating) {
    if (rating == 5) {
      return 'Baik';
    } else if (rating >= 3) {
      return 'Rusak Ringan';
    } else {
      return 'Rusak Berat';
    }
  }

  // Menyimpan hasil pemeriksaan ke Firestore.
  Future<void> simpanPemeriksaan(int rating) async {
    final kode = widget.unit['kode'].toString();

    final kondisiAkhir = kondisiDariRating(rating);

    final uid = FirebaseAuth.instance.currentUser?.uid;

    final hasilKomponen = widget.komponen.map((item) {
      return {
        'nama': item,
        'kondisi': kondisi[item],
        'catatan': catatan[item]?.text.trim() ?? '',
      };
    }).toList();

    final db = FirebaseFirestore.instance;

    final batch = db.batch();

    // Membuat dokumen riwayat pemeriksaan.
    final riwayatRef = db.collection('pemeriksaan').doc();

    batch.set(riwayatRef, {
      'kode_barang': kode,
      'kategori': widget.namaPerangkat,
      'rating': rating,
      'kondisi': kondisiAkhir,
      'hasil_komponen': hasilKomponen,
      'tanggal_pemeriksaan': FieldValue.serverTimestamp(),
      'pemeriksa_uid': uid,
    });

    // Memperbarui data perangkat.
    final barangRef = db.collection('barang').doc(kode);

    batch.update(barangRef, {
      'kondisi': kondisiAkhir,
      'rating_terakhir': rating,
      'diperiksa_pada': FieldValue.serverTimestamp(),
      'diperiksa_oleh': uid,
    });

    // Menjalankan penyimpanan secara bersamaan.
    await batch.commit();

    // Memperbarui cache rating.
    RatingUtils.simpan(kode, rating);
  }

  // Proses menyelesaikan pemeriksaan.
  Future<void> selesaikanPemeriksaan() async {
    if (sedangMenyimpan) return;

    final hasil = RatingUtils.hitungRating(kondisi);

    // Memastikan semua komponen sudah diperiksa.
    if (hasil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Periksa semua komponen sebelum menyelesaikan pemeriksaan.',
          ),
        ),
      );

      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await simpanPemeriksaan(hasil);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pemeriksaan ${widget.namaPerangkat} berhasil disimpan. '
                'Rating: $hasil/5 bintang.',
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pemeriksaan: $e'),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final kode = widget.unit['kode'] ?? widget.namaPerangkat;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pemeriksaan $kode'),
        backgroundColor: const Color(0xFF123B63),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // GAMBAR PERANGKAT
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: LightSweep(
                      child: Image.network(
                        widget.gambar,
                        fit: BoxFit.contain,

                        loadingBuilder: (
                            context,
                            child,
                            progress,
                            ) {
                          if (progress == null) return child;

                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },

                        errorBuilder: (
                            context,
                            error,
                            stackTrace,
                            ) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 60,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    kode.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    'Pemeriksaan ${widget.namaPerangkat}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // JUDUL DAFTAR KOMPONEN
          const Text(
            'DAFTAR KOMPONEN',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // DAFTAR KOMPONEN
          ...widget.komponen.map((item) {
            return Card(
              child: ExpansionTile(

                leading: Icon(
                  widget.ikon,
                  color: const Color(0xFF123B63),
                ),

                title: Text(
                  item,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                subtitle: Text(
                  kondisi[item]!,
                  style: TextStyle(
                    color: warna(kondisi[item]!),
                  ),
                ),

                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text('Kondisi komponen'),

                        const SizedBox(height: 8),

                        DropdownButtonFormField<String>(
                          initialValue: kondisi[item],
                          isExpanded: true,

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),

                          items: pilihanKondisi.map((value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),

                          onChanged: sedangMenyimpan
                              ? null
                              : (value) {
                            if (value != null) {
                              setState(() {
                                kondisi[item] = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: catatan[item],
                          enabled: !sedangMenyimpan,
                          maxLines: 2,

                          decoration: const InputDecoration(
                            labelText: 'Catatan kerusakan',
                            hintText: 'Tuliskan hasil pemeriksaan...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // TOMBOL SELESAI PEMERIKSAAN
          ElevatedButton.icon(
            onPressed: sedangMenyimpan
                ? null
                : selesaikanPemeriksaan,

            icon: sedangMenyimpan
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(Icons.check_circle),

            label: Text(
              sedangMenyimpan
                  ? 'Menyimpan Pemeriksaan...'
                  : 'Selesai Pemeriksaan',
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF123B63),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }
}
