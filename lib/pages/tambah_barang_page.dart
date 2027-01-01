import 'package:flutter/material.dart';

/// Form tambah/edit satu unit inventaris.
/// Hasil form dikembalikan ke DetailBarangPage untuk disimpan Provider.
class TambahBarangPage extends StatefulWidget {
  final Map<String, dynamic>? barang;
  final String kategoriId;
  final String kategoriNama;

  const TambahBarangPage({
    super.key,
    this.barang,
    required this.kategoriId,
    required this.kategoriNama,
  });

  @override
  State<TambahBarangPage> createState() => _TambahBarangPageState();
}

class _TambahBarangPageState extends State<TambahBarangPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kode;
  late final TextEditingController _merek;
  late final TextEditingController _model;
  late final TextEditingController _serial;
  late final TextEditingController _lokasi;
  late final TextEditingController _tahun;

  bool get modeEdit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    final data = widget.barang ?? {};
    _kode = TextEditingController(text: data['kode']?.toString() ?? '');
    _merek = TextEditingController(text: data['merek']?.toString() ?? '');
    _model = TextEditingController(text: data['model']?.toString() ?? '');
    _serial = TextEditingController(text: data['nomor_seri']?.toString() ?? '');
    _lokasi = TextEditingController(
      text: data['lokasi']?.toString() ?? 'Lab Komputer',
    );
    _tahun = TextEditingController(
      text: data['tahun_pembelian']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _kode.dispose();
    _merek.dispose();
    _model.dispose();
    _serial.dispose();
    _lokasi.dispose();
    _tahun.dispose();
    super.dispose();
  }

  String? _wajib(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi' : null;

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'kode': _kode.text.trim().toUpperCase(),
      'merek': _merek.text.trim(),
      'model': _model.text.trim(),
      'nomor_seri': _serial.text.trim(),
      'lokasi': _lokasi.text.trim(),
      'tahun_pembelian': int.tryParse(_tahun.text.trim()),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(modeEdit ? 'Edit Unit' : 'Tambah Unit'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              child: Text(widget.kategoriNama),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kode,
              readOnly: modeEdit,
              textCapitalization: TextCapitalization.characters,
              validator: _wajib,
              decoration: const InputDecoration(
                labelText: 'Kode unit',
                hintText: 'Contoh: MON-024',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _merek,
              decoration: const InputDecoration(
                labelText: 'Merek',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _model,
              decoration: const InputDecoration(
                labelText: 'Model / Tipe',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _serial,
              decoration: const InputDecoration(
                labelText: 'Nomor seri',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lokasi,
              validator: _wajib,
              decoration: const InputDecoration(
                labelText: 'Lokasi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tahun,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tahun pembelian',
                hintText: 'Contoh: 2024',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _simpan,
              icon: Icon(modeEdit ? Icons.save : Icons.add),
              label: Text(modeEdit ? 'SIMPAN PERUBAHAN' : 'TAMBAH UNIT'),
            ),
          ],
        ),
      ),
    );
  }
}
