
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/barang_model.dart';

class BarangProvider extends ChangeNotifier {
  static const String urlInventaris =
      'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/refs/heads/main/inventaris.json';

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
      final response = await http.get(Uri.parse(urlInventaris));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _daftarBarang = BarangModel.dariJson(
          Map<String, dynamic>.from(data),
        );
      } else {
        throw Exception(
          'Gagal mengambil data. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      _error = 'Gagal memuat data inventaris: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
