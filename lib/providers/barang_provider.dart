
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/barang_model.dart';

class BarangProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<BarangModel> _daftarBarang = [];
  bool _isLoading = false;
  String? _error;

  List<BarangModel> get daftarBarang => _daftarBarang;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBarang() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final kategoriSnapshot =
      await _db.collection('kategori_barang').get();

      final barangSnapshot =
      await _db.collection('barang').get();

      final List<BarangModel> hasil = [];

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

          // Menggunakan ID dokumen jika field kode kosong.
          final kode = data['kode']?.toString().isNotEmpty == true
              ? data['kode'].toString()
              : doc.id;

          return BarangUnit(
            kode: kode,
            kondisi: data['kondisi']?.toString() ??
                'Belum diperiksa',

            // Membaca rating terakhir dari Firestore.
            ratingTerakhir:
            data['rating_terakhir'] is num
                ? (data['rating_terakhir'] as num).toInt()
                : null,

            // Membaca detail pemeriksaan terakhir.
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
