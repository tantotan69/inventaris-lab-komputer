
/// Model untuk menyimpan data setiap unit barang.
class BarangUnit {
  final String kode;
  final String kondisi;
  final int? ratingTerakhir;
  final List<Map<String, dynamic>> hasilKomponen;
  final DateTime? diperiksaPada;
  final String? diperiksaOleh;

  BarangUnit({
    required this.kode,
    required this.kondisi,
    this.ratingTerakhir,
    this.hasilKomponen = const [],
    this.diperiksaPada,
    this.diperiksaOleh,
  });

  /// Mengubah data JSON menjadi objek BarangUnit.
  factory BarangUnit.fromJson(Map<String, dynamic> json) {
    final hasil = json['hasil_komponen'] as List<dynamic>? ?? [];

    return BarangUnit(
      kode: json['kode']?.toString() ?? '',
      kondisi: json['kondisi']?.toString() ?? 'Belum diperiksa',

      // Mengonversi rating menjadi integer.
      ratingTerakhir: json['rating_terakhir'] is num
          ? (json['rating_terakhir'] as num).toInt()
          : null,

      // Mengubah daftar komponen JSON menjadi List Map.
      hasilKomponen: hasil
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(),

      diperiksaPada: _parseDate(json['diperiksa_pada']),
      diperiksaOleh: json['diperiksa_oleh']?.toString(),
    );
  }

  /// Mengonversi data tanggal ke DateTime.
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value;

    // Mendukung format Timestamp hasil konversi JSON.
    if (value is Map && value['_seconds'] is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        (value['_seconds'] as num).toInt() * 1000,
      );
    }

    return null;
  }
}

/// Model untuk menyimpan data kategori inventaris.
class BarangModel {
  final String id;
  final String nama;
  final String ikon;
  final String gambar;
  final int jumlah;
  final List<BarangUnit> barang;

  BarangModel({
    required this.id,
    required this.nama,
    required this.ikon,
    required this.gambar,
    required this.jumlah,
    required this.barang,
  });

  /// Mengubah data JSON menjadi objek BarangModel.
  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      ikon: json['ikon']?.toString() ?? '',
      gambar: json['gambar']?.toString() ?? '',
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 0,

      // Mengubah daftar JSON menjadi kumpulan objek BarangUnit.
      barang: (json['barang'] as List<dynamic>? ?? [])
          .map(
            (item) => BarangUnit.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList(),
    );
  }

  /// Mengambil daftar kategori dari struktur JSON utama.
  static List<BarangModel> dariJson(Map<String, dynamic> json) {
    return (json['kategori'] as List<dynamic>? ?? [])
        .map(
          (item) => BarangModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      ),
    )
        .toList();
  }
}
