import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/barang_model.dart';
import '../providers/barang_provider.dart';
import 'detail_barang_page.dart';

class DaftarBarangPage extends StatefulWidget {
  const DaftarBarangPage({super.key});

  @override
  State<DaftarBarangPage> createState() => _DaftarBarangPageState();
}

class _DaftarBarangPageState extends State<DaftarBarangPage> {
  static const String _baseUrl =
      'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/main/';

  static const Map<String, String> _gambarKategori = {
    'PC': 'pc.webp',
    'SERVER': 'server.webp',
    'MON': 'monitor.webp',
    'KEY': 'keyboard.webp',
    'MOU': 'mouse.webp',
    'CAM': 'webcam.webp',
    'HEADSET': 'headset.webp',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BarangProvider>().fetchBarang();
    });
  }

  String _gambarUrl(BarangModel barang) {
    final file = _gambarKategori[barang.id.toUpperCase()];
    return file == null ? barang.gambar : '$_baseUrl$file?v=2';
  }

  Future<void> _formKategori(
    BuildContext context, {
    BarangModel? kategori,
  }) async {
    final id = TextEditingController(text: kategori?.id ?? '');
    final nama = TextEditingController(text: kategori?.nama ?? '');
    final ikon = TextEditingController(text: kategori?.ikon ?? 'inventory_2');
    final gambar = TextEditingController(text: kategori?.gambar ?? '');

    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(kategori == null ? 'Tambah Kategori' : 'Edit Kategori'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: id,
                enabled: kategori == null,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Kode kategori (contoh MON)',
                ),
              ),
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama kategori'),
              ),
              TextField(
                controller: ikon,
                decoration: const InputDecoration(labelText: 'Nama ikon'),
              ),
              TextField(
                controller: gambar,
                decoration: const InputDecoration(labelText: 'URL gambar (opsional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (id.text.trim().isEmpty || nama.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, {
                'id': id.text.trim().toUpperCase(),
                'nama': nama.text.trim(),
                'ikon': ikon.text.trim(),
                'gambar': gambar.text.trim(),
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    id.dispose();
    nama.dispose();
    ikon.dispose();
    gambar.dispose();

    if (hasil == null || !context.mounted) return;

    try {
      final provider = context.read<BarangProvider>();
      if (kategori == null) {
        await provider.tambahKategori(
          id: hasil['id']!,
          nama: hasil['nama']!,
          ikon: hasil['ikon']!,
          gambar: hasil['gambar']!,
        );
      } else {
        await provider.editKategori(
          id: kategori.id,
          nama: hasil['nama']!,
          ikon: hasil['ikon']!,
          gambar: hasil['gambar']!,
        );
      }
      if (!context.mounted) return;
      _pesan(context, 'Kategori berhasil disimpan.');
    } catch (e) {
      if (!context.mounted) return;
      _pesan(context, 'Gagal: $e');
    }
  }

  Future<void> _hapusKategori(BuildContext context, BarangModel item) async {
    final yakin = await _konfirmasi(
      context,
      'Hapus kategori ${item.nama}?',
      'Kategori hanya dapat dihapus jika tidak memiliki unit barang.',
    );
    if (!yakin || !context.mounted) return;

    try {
      await context.read<BarangProvider>().hapusKategori(item.id);
      if (!context.mounted) return;
      _pesan(context, 'Kategori berhasil dihapus.');
    } catch (e) {
      if (!context.mounted) return;
      _pesan(context, 'Gagal: $e');
    }
  }

  Future<bool> _konfirmasi(
    BuildContext context,
    String judul,
    String isi,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(judul),
            content: Text(isi),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Lanjutkan'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _pesan(BuildContext context, String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Inventaris'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => context.read<BarangProvider>().fetchBarang(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formKategori(context),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Kategori'),
      ),
      body: Consumer<BarangProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.error!),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.fetchBarang,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final daftar = provider.daftarBarang;
          if (daftar.isEmpty) {
            return const Center(child: Text('Belum ada kategori inventaris.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: daftar.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final item = daftar[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 3,
                child: Column(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailBarangPage(
                              barang: {
                                'id': item.id,
                                'nama': item.nama,
                                'ikon': item.ikon,
                                'gambar': _gambarUrl(item),
                                'jumlah': item.jumlah,
                              },
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.network(
                            _gambarUrl(item),
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(Icons.inventory_2, size: 55),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      item.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${item.jumlah} Unit',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailBarangPage(
                                barang: {
                                  'id': item.id,
                                  'nama': item.nama,
                                  'ikon': item.ikon,
                                  'gambar': _gambarUrl(item),
                                  'jumlah': item.jumlah,
                                },
                              ),
                            ),
                          ),
                          child: const Text('Detail'),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Kelola kategori',
                          onSelected: (value) {
                            if (value == 'edit') {
                              _formKategori(context, kategori: item);
                            } else {
                              _hapusKategori(context, item);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                dense: true,
                                leading: Icon(Icons.edit),
                                title: Text('Edit kategori'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'hapus',
                              child: ListTile(
                                dense: true,
                                leading: Icon(Icons.delete_outline),
                                title: Text('Hapus kategori'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
