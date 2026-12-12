import 'rating_utils.dart';
import 'package:flutter/material.dart';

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

  final Map<String, String> kondisi = {};
  final Map<String, TextEditingController> catatan = {};

  @override
  void initState() {
    super.initState();

    for (final item in komponen) {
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
    final kode = widget.unit['kode'] ?? 'PC';

    return Scaffold(
      appBar: AppBar(
        title: Text('Pemeriksaan $kode'),
        backgroundColor: const Color(0xFF123B63),
        foregroundColor: Colors.white,
        actions: [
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

          // =================================
          // GAMBAR PC DAN LIGHT SWEEP
          // =================================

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

                  const Text(
                    'Pemeriksaan Komponen PC',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // =================================
          // JUDUL DAFTAR KOMPONEN
          // =================================

          const Text(
            'DAFTAR KOMPONEN',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // =================================
          // LIST KOMPONEN PC
          // =================================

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

          // =================================
          // TOMBOL SELESAI PEMERIKSAAN
          // =================================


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
                    'Pemeriksaan selesai. Rating PC: $hasil/5 bintang.',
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


// ==========================================
// LIGHT SWEEP EFFECT - VERSI PERTAMA
// ==========================================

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

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(
      period: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final beamWidth = width * 0.30;

          return SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Gambar utama
                Positioned.fill(
                  child: widget.child,
                ),

                // Cahaya bergerak
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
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
