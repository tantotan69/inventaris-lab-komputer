import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/barang_model.dart';

/// Satu pintu akses data kategori dan unit inventaris.
/// Skema yang dipakai tetap koleksi lama: kategori_barang dan barang.
class BarangProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<BarangModel> _daftarBarang = [];
  bool _isLoading = false;
  String? _error;

  List<BarangModel> get daftarBarang => _daftarBarang;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CollectionReference<Map<String, dynamic>> get _kategoriRef =>
      _db.collection('kategori_barang');

  CollectionReference<Map<String, dynamic>> get _barangRef =>
      _db.collection('barang');

  Future<void> fetchBarang() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final kategoriSnapshot = await _kategoriRef.get();
      final barangSnapshot = await _barangRef.get();

      final hasil = <BarangModel>[];

      for (final kategoriDoc in kategoriSnapshot.docs) {
        final dataKategori = kategoriDoc.data();
        final idKategori = kategoriDoc.id;

        final unitKategori = barangSnapshot.docs
            .where((doc) {
              final data = doc.data();
              // Dokumen lama tanpa field aktif tetap dianggap aktif.
              return data['kategori']?.toString() == idKategori &&
                  data['aktif'] != false;
            })
            .map((doc) {
              final data = doc.data();
              return BarangUnit(
                kode: data['kode']?.toString().isNotEmpty == true
                    ? data['kode'].toString()
                    : doc.id,
                kondisi: data['kondisi']?.toString() ?? 'Belum diperiksa',
                ratingTerakhir: data['rating_terakhir'] is num
                    ? (data['rating_terakhir'] as num).toInt()
                    : null,
                hasilKomponen:
                    (data['hasil_komponen'] as List<dynamic>? ?? [])
                        .map((item) =>
                            Map<String, dynamic>.from(item as Map))
                        .toList(),
                diperiksaPada: _toDateTime(data['diperiksa_pada']),
                diperiksaOleh: data['diperiksa_oleh']?.toString(),
              );
            })
            .toList();

        hasil.add(
          BarangModel(
            id: idKategori,
            nama: dataKategori['nama']?.toString() ?? idKategori,
            ikon: dataKategori['ikon']?.toString() ?? 'inventory_2',
            gambar: dataKategori['gambar']?.toString() ?? '',
            jumlah: unitKategori.length,
            barang: unitKategori,
          ),
        );
      }

      hasil.sort((a, b) => a.nama.compareTo(b.nama));
      _daftarBarang = hasil;
    } catch (e, stackTrace) {
      debugPrint('Gagal memuat inventaris: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = 'Gagal memuat data inventaris: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------- KATEGORI ----------------

  Future<void> tambahKategori({
    required String id,
    required String nama,
    required String ikon,
    required String gambar,
  }) async {
    final key = id.trim().toUpperCase();
    if (key.isEmpty || nama.trim().isEmpty) {
      throw Exception('Kode dan nama kategori wajib diisi.');
    }

    final ref = _kategoriRef.doc(key);
    if ((await ref.get()).exists) {
      throw Exception('Kode kategori sudah digunakan.');
    }

    await ref.set({
      'id': key,
      'nama': nama.trim(),
      'ikon': ikon.trim().isEmpty ? 'inventory_2' : ikon.trim(),
      'gambar': gambar.trim(),
      'dibuat_pada': FieldValue.serverTimestamp(),
    });
    await fetchBarang();
  }

  Future<void> editKategori({
    required String id,
    required String nama,
    required String ikon,
    required String gambar,
  }) async {
    await _kategoriRef.doc(id).update({
      'nama': nama.trim(),
      'ikon': ikon.trim().isEmpty ? 'inventory_2' : ikon.trim(),
      'gambar': gambar.trim(),
      'diperbarui_pada': FieldValue.serverTimestamp(),
    });
    await fetchBarang();
  }


  Future<void> hapusKategori(String id) async {
    // Ambil seluruh unit dalam kategori tersebut.
    final unit = await _barangRef
        .where('kategori', isEqualTo: id)
        .get();

    // Periksa hanya unit yang masih aktif.
    final masihAdaUnitAktif = unit.docs.any((doc) {
      final data = doc.data();

      // Data lama tanpa field aktif tetap dianggap aktif.
      return data['aktif'] != false;
    });

    if (masihAdaUnitAktif) {
      throw Exception(
        'Kategori masih memiliki unit aktif. '
            'Arsipkan seluruh unit terlebih dahulu.',
      );
    }

    // Kategori boleh dihapus jika semua unit sudah diarsipkan.
    await _kategoriRef.doc(id).delete();

    await fetchBarang();
  }


  // ---------------- UNIT BARANG ----------------

  Future<void> tambahUnit({
    required String kode,
    required String kategoriId,
    required String nama,
    String merek = '',
    String model = '',
    String nomorSeri = '',
    String lokasi = 'Lab Komputer',
    int? tahunPembelian,
  }) async {
    final key = kode.trim().toUpperCase();
    if (key.isEmpty) throw Exception('Kode unit wajib diisi.');

    final ref = _barangRef.doc(key);
    if ((await ref.get()).exists) {
      throw Exception('Kode unit sudah digunakan.');
    }

    await ref.set({
      'kode': key,
      'nama': nama,
      'kategori': kategoriId,
      'merek': merek.trim(),
      'model': model.trim(),
      'nomor_seri': nomorSeri.trim(),
      'lokasi': lokasi.trim(),
      'tahun_pembelian': tahunPembelian,
      'kondisi': 'Belum diperiksa',
      'rating_terakhir': null,
      'hasil_komponen': [],
      'diperiksa_pada': null,
      'diperiksa_oleh': null,
      'aktif': true,
      'dibuat_pada': FieldValue.serverTimestamp(),
    });
    await fetchBarang();
  }

  Future<void> editUnit({
    required String kode,
    required String merek,
    required String model,
    required String nomorSeri,
    required String lokasi,
    int? tahunPembelian,
  }) async {
    await _barangRef.doc(kode).update({
      'merek': merek.trim(),
      'model': model.trim(),
      'nomor_seri': nomorSeri.trim(),
      'lokasi': lokasi.trim(),
      'tahun_pembelian': tahunPembelian,
      'diperbarui_pada': FieldValue.serverTimestamp(),
    });
    await fetchBarang();
  }

  /// Soft delete menjaga dokumen dan seluruh riwayat pemeriksaannya.
  Future<void> arsipkanUnit(String kode) async {
    await _barangRef.doc(kode).update({
      'aktif': false,
      'diarsipkan_pada': FieldValue.serverTimestamp(),
    });
    await fetchBarang();
  }

  Future<void> pulihkanUnit(String kode) async {
    await _barangRef.doc(kode).update({
      'aktif': true,
      'diarsipkan_pada': FieldValue.delete(),
    });
    await fetchBarang();
  }

  DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
