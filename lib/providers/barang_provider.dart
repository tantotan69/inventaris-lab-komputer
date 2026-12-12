
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/barang_model.dart';

/// Provider untuk mengambil dan mengelola data inventaris dari internet.
/// ChangeNotifier digunakan agar UI dapat diperbarui ketika state berubah.
class BarangProvider extends ChangeNotifier {

  // Alamat JSON inventaris yang disimpan di GitHub Raw.
  static const String urlInventaris =
      'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/refs/heads/main/inventaris.json';

  // Variabel untuk menyimpan data, status loading, dan pesan kesalahan.
  List<BarangModel> _daftarBarang = [];
  bool _isLoading = false;
  String? _error;

  // Getter agar halaman UI dapat membaca state dari Provider.
  List<BarangModel> get daftarBarang => _daftarBarang;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Mengambil data inventaris dari GitHub Raw menggunakan HTTP GET.
  Future<void> fetchBarang() async {

    // Mengaktifkan indikator loading dan menghapus pesan error sebelumnya.
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Mengirim permintaan HTTP ke alamat sumber data JSON.
      final response = await http.get(Uri.parse(urlInventaris));

      // Memeriksa respons server sebelum memproses data.
      if (response.statusCode == 200) {

        // Mengubah teks JSON menjadi objek Dart.
        final data = jsonDecode(response.body);

        // Mengubah data JSON menjadi daftar objek BarangModel.
        _daftarBarang = BarangModel.dariJson(
          Map<String, dynamic>.from(data),
        );
      } else {
        // Menampilkan kesalahan jika server tidak memberikan respons sukses.
        throw Exception(
          'Gagal mengambil data. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Menyimpan pesan kesalahan jika proses pengambilan atau parsing gagal.
      _error = 'Gagal memuat data inventaris: $e';
    } finally {
      // Mengakhiri loading dan memberi tahu UI bahwa state telah berubah.
      _isLoading = false;
      notifyListeners();
    }
  }
}
