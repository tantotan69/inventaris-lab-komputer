
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/barang_model.dart';

/// Mengelola data inventaris dari Firestore menggunakan Provider.
class BarangProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<BarangModel> _daftarBarang = [];
  bool _isLoading = false;
  String? _error;

  // Getter untuk mengakses data dan status Provider.
  List<BarangModel> get daftarBarang => _daftarBarang;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Mengambil dan mengelompokkan data kategori serta barang.
  Future<void> fetchBarang() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Mengambil data dari dua koleksi Firestore.
      final kategoriSnapshot =
      await _db.collection('kategori_barang').get();

      final barangSnapshot =
      await _db.collection('barang').get();

      final List<BarangModel> hasil = [];

      // Mengelompokkan unit barang berdasarkan ID kategori.
      for (final kategoriDoc in kategoriSnapshot.docs) {
        final dataKategori = kategoriDoc.data();
        final idKategori = kategoriDoc.id;

        final unitKategori = barangSnapshot.docs
            .where((doc) {
          final data = doc.data();
          return data['kategori']?.toString() == idKategori;
        })
            .map((doc) {
          final data = doc.data();

          // Menggunakan ID dokumen jika kode barang kosong.
          final kode = data['kode']?.toString().isNotEmpty == true
              ? data['kode'].toString()
              : doc.id;

          return BarangUnit(
            kode: kode,
            kondisi: data['kondisi']?.toString() ??
                'Belum diperiksa',

            // Membaca nilai rating pemeriksaan terakhir.
            ratingTerakhir:
            data['rating_terakhir'] is num
                ? (data['rating_terakhir'] as num).toInt()
                : null,

            // Mengambil detail hasil pemeriksaan komponen.
            hasilKomponen:
            (data['hasil_komponen'] as List<dynamic>? ?? [])
                .map(
                  (item) => Map<String, dynamic>.from(
                item as Map,
              ),
            )
                .toList(),

            diperiksaPada:
            _toDateTime(data['diperiksa_pada']),

            diperiksaOleh:
            data['diperiksa_oleh']?.toString(),
          );
        })
            .toList();

        // Membentuk objek kategori beserta daftar unit barang.
        hasil.add(
          BarangModel(
            id: idKategori,
            nama: dataKategori['nama']?.toString() ?? '',
            ikon: dataKategori['ikon']?.toString() ?? '',
            gambar: dataKategori['gambar']?.toString() ?? '',
            jumlah: unitKategori.length,
            barang: unitKategori,
          ),
        );
      }

      // Memperbarui daftar inventaris setelah data berhasil diambil.
      _daftarBarang = hasil;

    } catch (e, stackTrace) {
      // Menangani kesalahan pengambilan data dari Firestore.
      debugPrint('Gagal memuat inventaris: $e');
      debugPrintStack(stackTrace: stackTrace);

      _error = 'Gagal memuat data inventaris: $e';
    } finally {
      // Mengakhiri loading dan memperbarui tampilan aplikasi.
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengonversi Timestamp Firestore menjadi DateTime.
  DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}
