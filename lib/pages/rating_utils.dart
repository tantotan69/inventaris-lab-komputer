
class RatingUtils {
  // Penyimpanan sementara selama aplikasi berjalan.
  static final Map<String, int> ratingUnit = {};

  static int? hitungRating(Map<String, String> kondisi) {
    if (kondisi.isEmpty ||
        kondisi.values.any((value) => value == 'Belum diperiksa')) {
      return null;
    }

    int total = 0;

    for (final value in kondisi.values) {
      switch (value) {
        case 'Baik':
          total += 5;
          break;
        case 'Rusak Ringan':
          total += 3;
          break;
        case 'Rusak Berat':
          total += 1;
          break;
      }
    }

    return (total / kondisi.length).round().clamp(1, 5);
  }

  static void simpan(String kode, int rating) {
    ratingUnit[kode] = rating;
  }

  static int? ambil(String kode) {
    return ratingUnit[kode];
  }
}
