
import 'package:flutter/material.dart';
import 'pemeriksaan_pc_page.dart';
import 'rating_utils.dart';

/// Halaman pemeriksaan untuk perangkat Keyboard.
/// Konfigurasi pemeriksaan menggunakan halaman umum PemeriksaanPerangkatPage.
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

/// Halaman pemeriksaan untuk perangkat Mouse.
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

/// Halaman pemeriksaan untuk perangkat Monitor.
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

/// Halaman pemeriksaan umum yang digunakan bersama oleh Keyboard,
/// Mouse, dan Monitor. Daftar komponen disesuaikan dengan perangkat.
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

  // Menyimpan kondisi dan catatan untuk setiap komponen perangkat.
  final Map<String, String> kondisi = {};
  final Map<String, TextEditingController> catatan = {};

  // Pilihan kondisi yang tersedia dalam pemeriksaan perangkat.
  final List<String> pilihanKondisi = [
    'Belum diperiksa',
    'Baik',
    'Rusak Ringan',
    'Rusak Berat',
  ];

  @override
  void initState() {
    super.initState();

    // Menginisialisasi kondisi awal dan controller catatan
    // sesuai daftar komponen perangkat yang diterima.
    for (final item in widget.komponen) {
      kondisi[item] = 'Belum diperiksa';
      catatan[item] = TextEditingController();
    }
  }

  @override
  void dispose() {
    // Melepaskan controller catatan ketika halaman ditutup.
    for (final controller in catatan.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Menentukan warna berdasarkan kondisi komponen.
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
    // Mengambil kode unik unit yang sedang diperiksa.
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
          // Menampilkan gambar perangkat dengan efek LightSweep.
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
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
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
                  Text('Pemeriksaan ${widget.namaPerangkat}'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'DAFTAR KOMPONEN',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          // Menampilkan komponen sesuai jenis perangkat.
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

                        // Dropdown untuk memilih kondisi setiap komponen.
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
                          onChanged: (value) {
                            if (value != null) {
                              // Memperbarui kondisi dan tampilan halaman.
                              setState(() {
                                kondisi[item] = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        // Kolom untuk menuliskan catatan pemeriksaan.
                        TextField(
                          controller: catatan[item],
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

          // Menyelesaikan pemeriksaan dan menyimpan hasil rating unit.
          ElevatedButton.icon(
            onPressed: () {
              // Menghitung rating berdasarkan kondisi seluruh komponen.
              final hasil = RatingUtils.hitungRating(kondisi);

              // Mencegah penyelesaian jika masih ada komponen
              // yang belum diperiksa.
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

              // Menyimpan rating berdasarkan kode unik perangkat.
              RatingUtils.simpan(
                widget.unit['kode'].toString(),
                hasil,
              );

              // Memberikan informasi bahwa pemeriksaan telah selesai.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pemeriksaan ${widget.namaPerangkat} selesai. Rating: $hasil/5 bintang.',
                  ),
                ),
              );

              // Kembali ke halaman detail dengan tanda pemeriksaan selesai.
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
