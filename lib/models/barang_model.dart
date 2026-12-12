
class BarangUnit {
  final String kode;
  final String kondisi;

  BarangUnit({
    required this.kode,
    required this.kondisi,
  });

  factory BarangUnit.fromJson(Map<String, dynamic> json) {
    return BarangUnit(
      kode: json['kode'] ?? '',
      kondisi: json['kondisi'] ?? 'Belum diperiksa',
    );
  }
}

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

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
      ikon: json['ikon'] ?? '',
      gambar: json['gambar'] ?? '',
      jumlah: json['jumlah'] ?? 0,
      barang: (json['barang'] as List<dynamic>? ?? [])
          .map((item) => BarangUnit.fromJson(
        Map<String, dynamic>.from(item),
      ))
          .toList(),
    );
  }

  static List<BarangModel> dariJson(Map<String, dynamic> json) {
    return (json['kategori'] as List<dynamic>)
        .map((item) => BarangModel.fromJson(
      Map<String, dynamic>.from(item),
    ))
        .toList();
  }
}
