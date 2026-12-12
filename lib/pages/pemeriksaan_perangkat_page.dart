
import 'package:flutter/material.dart';
import 'pemeriksaan_pc_page.dart';
import 'rating_utils.dart';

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
  final Map<String, String> kondisi = {};
  final Map<String, TextEditingController> catatan = {};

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
                          onChanged: (value) {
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
          ElevatedButton.icon(
            onPressed: () {
              final hasil = RatingUtils.hitungRating(kondisi);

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

              RatingUtils.simpan(
                widget.unit['kode'].toString(),
                hasil,
              );

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pemeriksaan ${widget.namaPerangkat} selesai. Rating: $hasil/5 bintang.',
                  ),
                ),
              );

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
