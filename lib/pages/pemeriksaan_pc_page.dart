
import 'rating_utils.dart';
import 'package:flutter/material.dart';

/// Halaman untuk melakukan pemeriksaan kondisi komponen komputer PC.
class PemeriksaanPcPage extends StatefulWidget {
  final Map unit;

  const PemeriksaanPcPage({
    super.key,
    required this.unit,
  });

  @override
  State<PemeriksaanPcPage> createState() =>
      _PemeriksaanPcPageState();
}

class _PemeriksaanPcPageState
    extends State<PemeriksaanPcPage> {

  // Daftar komponen PC yang harus diperiksa oleh petugas.
  final List<String> komponen = [
    'Processor',
    'Motherboard',
    'RAM',
    'Harddisk / SSD',
    'Power Supply',
    'VGA',
    'CPU Cooler',
    'Kabel Internal',
  ];

  // Menyimpan kondisi dan catatan pemeriksaan setiap komponen.
  final Map<String, String> kondisi = {};
  final Map<String, TextEditingController> catatan = {};

  @override
  void initState() {
    super.initState();

    // Menginisialisasi seluruh komponen dengan kondisi awal
    // dan menyiapkan controller untuk catatan pemeriksaan.
    for (final item in komponen) {
      kondisi[item] = 'Belum diperiksa';
      catatan[item] = TextEditingController();
    }
  }

  @override
  void dispose() {
    // Melepaskan seluruh controller untuk mencegah kebocoran memori.
    for (final controller in catatan.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // Menentukan warna tampilan berdasarkan kondisi komponen.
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

  @override
  Widget build(BuildContext context) {
    // Mengambil kode unit PC yang sedang diperiksa.
    final kode = widget.unit['kode'] ?? 'PC';

    return Scaffold(
      appBar: AppBar(
        title: Text('Pemeriksaan $kode'),
        backgroundColor: const Color(0xFF123B63),
        foregroundColor: Colors.white,
        actions: [
          // Tombol untuk kembali ke halaman daftar PC.
          IconButton(
            tooltip: 'Kembali ke Daftar PC',
            icon: const Icon(Icons.computer),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Menampilkan gambar ilustrasi PC dengan efek cahaya LightSweep.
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
                        'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/main/pc-3d.webp',
                        height: 280,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        loadingBuilder: (
                            context,
                            child,
                            progress,
                            ) {
                          if (progress == null) {
                            return child;
                          }

                          // Menampilkan indikator saat gambar sedang dimuat.
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (
                            context,
                            error,
                            stackTrace,
                            ) {
                          // Menampilkan ikon jika gambar gagal dimuat.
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

                  const Text(
                    'Pemeriksaan Komponen PC',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Judul bagian daftar komponen yang akan diperiksa.
          const Text(
            'DAFTAR KOMPONEN',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // Menampilkan setiap komponen menggunakan ExpansionTile.
          // Pengguna dapat membuka komponen untuk mengisi hasil pemeriksaan.
          ...komponen.map((item) {
            return Card(
              child: ExpansionTile(
                leading: const Icon(
                  Icons.memory,
                  color: Color(0xFF123B63),
                ),

                title: Text(
                  item,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Menampilkan kondisi komponen dengan warna yang sesuai.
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
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        const Text(
                          'Kondisi komponen',
                        ),

                        const SizedBox(height: 8),

                        // Dropdown untuk memilih kondisi setiap komponen.
                        DropdownButtonFormField<String>(
                          initialValue: kondisi[item],
                          isExpanded: true,
                          decoration:
                          const InputDecoration(
                            border: OutlineInputBorder(),
                          ),

                          items: [
                            'Belum diperiksa',
                            'Baik',
                            'Rusak Ringan',
                            'Rusak Berat',
                          ].map((value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),

                          // Memperbarui kondisi ketika pengguna memilih opsi.
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                kondisi[item] = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 12),

                        // Kolom untuk mencatat hasil atau kerusakan komponen.
                        TextField(
                          controller: catatan[item],
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Catatan kerusakan',
                            hintText:
                            'Tuliskan hasil pemeriksaan...',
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

          // Tombol untuk menyelesaikan pemeriksaan dan menghitung rating.
          ElevatedButton.icon(
            onPressed: () {
              // Menghitung rating berdasarkan kondisi seluruh komponen.
              final hasil = RatingUtils.hitungRating(kondisi);

              // Pemeriksaan tidak dapat diselesaikan jika masih ada
              // komponen yang belum diperiksa.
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

              // Menyimpan rating berdasarkan kode unik unit PC.
              RatingUtils.simpan(
                widget.unit['kode'].toString(),
                hasil,
              );

              // Memberikan informasi bahwa pemeriksaan berhasil diselesaikan.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pemeriksaan selesai. Rating PC: $hasil/5 bintang.',
                  ),
                ),
              );

              // Kembali ke halaman sebelumnya dengan nilai true
              // sebagai tanda bahwa pemeriksaan telah selesai.
              Navigator.pop(context, true);
            },
            icon: const Icon(Icons.check_circle),
            label: const Text('Selesai Pemeriksaan'),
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

/// Widget untuk memberikan efek cahaya yang bergerak
/// melintasi gambar perangkat.
class LightSweep extends StatefulWidget {
  final Widget child;

  const LightSweep({
    super.key,
    required this.child,
  });

  @override
  State<LightSweep> createState() =>
      _LightSweepState();
}

class _LightSweepState extends State<LightSweep>
    with SingleTickerProviderStateMixin {

  // Controller untuk mengatur pergerakan animasi cahaya.
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // Menjalankan animasi secara berulang dengan durasi satu detik.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(
      period: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    // Menghentikan animasi dan melepaskan controller.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Menentukan ukuran cahaya berdasarkan lebar gambar.
          final width = constraints.maxWidth;
          final beamWidth = width * 0.30;

          return SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Menampilkan gambar utama sebagai latar animasi.
                Positioned.fill(
                  child: widget.child,
                ),

                // Membuat lapisan cahaya yang bergerak di atas gambar.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {

                        // Menghitung posisi cahaya berdasarkan nilai animasi.
                        final position =
                            -beamWidth +
                                (width + beamWidth * 2) *
                                    _controller.value;

                        return Stack(
                          children: [
                            Positioned(
                              left: position,
                              top: -40,
                              bottom: -40,
                              width: beamWidth,
                              child: Transform.rotate(
                                angle: 0.20,
                                child: Container(
                                  // Membuat gradasi transparan untuk
                                  // menghasilkan efek pantulan cahaya.
                                  decoration:
                                  const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin:
                                      Alignment.centerLeft,
                                      end:
                                      Alignment.centerRight,
                                      colors: [
                                        Colors.transparent,
                                        Color(0x22FFFFFF),
                                        Color(0x88FFFFFF),
                                        Color(0x22FFFFFF),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
