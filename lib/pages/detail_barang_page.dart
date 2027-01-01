import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/barang_model.dart';
import '../providers/barang_provider.dart';
import 'pemeriksaan_pc_page.dart';
import 'pemeriksaan_perangkat_page.dart';
import 'tambah_barang_page.dart';

class DetailBarangPage extends StatefulWidget {
  final Map<String, dynamic> barang;

  const DetailBarangPage({super.key, required this.barang});

  @override
  State<DetailBarangPage> createState() => _DetailBarangPageState();
}

class _DetailBarangPageState extends State<DetailBarangPage> {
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

  Map<String, dynamic> _unitToMap(BarangUnit unit) => {
        'kode': unit.kode,
        'kondisi': unit.kondisi,
        'rating_terakhir': unit.ratingTerakhir,
        'hasil_komponen': unit.hasilKomponen,
        'diperiksa_pada': unit.diperiksaPada,
        'diperiksa_oleh': unit.diperiksaOleh,
      };

  Future<void> _tambahUnit() async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => TambahBarangPage(
          kategoriId: widget.barang['id'].toString(),
          kategoriNama: widget.barang['nama'].toString(),
        ),
      ),
    );
    if (hasil == null || !mounted) return;

    try {
      await context.read<BarangProvider>().tambahUnit(
            kode: hasil['kode'] as String,
            kategoriId: widget.barang['id'].toString(),
            nama: widget.barang['nama'].toString(),
            merek: hasil['merek'] as String,
            model: hasil['model'] as String,
            nomorSeri: hasil['nomor_seri'] as String,
            lokasi: hasil['lokasi'] as String,
            tahunPembelian: hasil['tahun_pembelian'] as int?,
          );
      _pesan('Unit berhasil ditambahkan.');
    } catch (e) {
      _pesan('Gagal menambahkan unit: $e');
    }
  }

  Future<void> _editUnit(Map<String, dynamic> unit) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => TambahBarangPage(
          barang: unit,
          kategoriId: widget.barang['id'].toString(),
          kategoriNama: widget.barang['nama'].toString(),
        ),
      ),
    );
    if (hasil == null || !mounted) return;

    try {
      await context.read<BarangProvider>().editUnit(
            kode: unit['kode'].toString(),
            merek: hasil['merek'] as String,
            model: hasil['model'] as String,
            nomorSeri: hasil['nomor_seri'] as String,
            lokasi: hasil['lokasi'] as String,
            tahunPembelian: hasil['tahun_pembelian'] as int?,
          );
      _pesan('Data unit berhasil diperbarui.');
    } catch (e) {
      _pesan('Gagal mengubah unit: $e');
    }
  }

  Future<void> _arsipkanUnit(Map<String, dynamic> unit) async {
    final kode = unit['kode'].toString();
    final yakin = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Arsipkan unit?'),
            content: Text(
              '$kode akan disembunyikan dari daftar aktif. '
              'Riwayat pemeriksaannya tetap disimpan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Arsipkan'),
              ),
            ],
          ),
        ) ??
        false;
    if (!yakin || !mounted) return;

    try {
      await context.read<BarangProvider>().arsipkanUnit(kode);
      _pesan('Unit $kode berhasil diarsipkan.');
    } catch (e) {
      _pesan('Gagal mengarsipkan unit: $e');
    }
  }

  void _pesan(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Widget _halamanPemeriksaan(Map unit) {
    final nama = widget.barang['nama'].toString().toLowerCase();
    final gambar = widget.barang['gambar']?.toString() ?? '';

    if (nama.contains('keyboard')) {
      return PemeriksaanKeyboardPage(unit: unit, gambar: gambar);
    }
    if (nama.contains('mouse')) {
      return PemeriksaanMousePage(unit: unit, gambar: gambar);
    }
    if (nama.contains('monitor')) {
      return PemeriksaanMonitorPage(unit: unit, gambar: gambar);
    }
    if (nama.contains('webcam')) {
      return PemeriksaanPerangkatPage(
        unit: unit,
        gambar: gambar,
        namaPerangkat: 'Webcam',
        ikon: Icons.camera_alt,
        komponen: [
          'Kondisi fisik webcam',
          'Kondisi lensa kamera',
          'Kualitas gambar',
          'Sensor kamera',
          'Kabel USB',
          'Konektor USB',
          'Mikrofon (jika tersedia)',
          'Dudukan atau penjepit webcam',
        ],
      );
    }
    if (nama.contains('server') ||
        nama.contains('komputer') ||
        nama.contains('pc')) {
      return PemeriksaanPcPage(
        unit: Map<String, dynamic>.from(unit),
      );
    }
    return PemeriksaanPerangkatPage(
      unit: unit,
      gambar: gambar,
      namaPerangkat: widget.barang['nama'] ?? 'Perangkat',
      ikon: Icons.devices_other,
      komponen: [
        'Kondisi fisik perangkat',
        'Kondisi kabel dan konektor',
        'Fungsi perangkat',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategoriId = widget.barang['id'].toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.barang['nama'] ?? 'Detail Barang'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahUnit,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Unit'),
      ),
      body: Consumer<BarangProvider>(
        builder: (context, provider, child) {
          BarangModel? kategori;
          for (final item in provider.daftarBarang) {
            if (item.id == kategoriId) {
              kategori = item;
              break;
            }
          }

          final units = kategori?.barang ?? <BarangUnit>[];

          if (provider.isLoading && kategori == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    Text('Total: ${units.length} unit aktif'),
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
                child: units.isEmpty
                    ? const Center(child: Text('Belum ada unit pada kategori ini.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                        itemCount: units.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final unit = units[index];
                          final map = _unitToMap(unit);
                          final rating = unit.ratingTerakhir;
                          final warna = warnaKondisi(unit.kondisi);

                          return Card(
                            child: ListTile(
                              leading: Icon(
                                Icons.inventory_2,
                                color: warna,
                              ),
                              title: Text(
                                unit.kode,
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
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _editUnit(map);
                                  } else if (value == 'arsip') {
                                    _arsipkanUnit(map);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit unit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'arsip',
                                    child: Text('Arsipkan unit'),
                                  ),
                                ],
                              ),
                              onTap: () async {
                                final hasil = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _halamanPemeriksaan(map),
                                  ),
                                );
                                if (hasil == true && context.mounted) {
                                  await context
                                      .read<BarangProvider>()
                                      .fetchBarang();
                                }
                              },
                              isThreeLine: rating != null,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
