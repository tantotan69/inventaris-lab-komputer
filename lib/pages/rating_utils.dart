
/// Kumpulan fungsi untuk menghitung dan mengelola rating
/// berdasarkan hasil pemeriksaan kondisi perangkat.
class RatingUtils {

  // Menyimpan rating setiap unit berdasarkan kode barang.
  // Penyimpanan ini hanya berlaku selama aplikasi berjalan.
  static final Map<String, int> ratingUnit = {};

  /// Menghitung rating berdasarkan kondisi seluruh komponen perangkat.
  /// Hasil akhir berupa nilai 1 sampai 5.
  static int? hitungRating(Map<String, String> kondisi) {

    // Rating belum dapat dihitung jika data kosong
    // atau masih ada komponen yang belum diperiksa.
    if (kondisi.isEmpty ||
        kondisi.values.any((value) => value == 'Belum diperiksa')) {
      return null;
    }

    int total = 0;

    // Memberikan nilai untuk setiap kondisi komponen.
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

    // Menghitung rata-rata, membulatkan hasil,
    // dan membatasi nilai rating antara 1 sampai 5.
    return (total / kondisi.length).round().clamp(1, 5);
  }

  // Menyimpan hasil rating berdasarkan kode unit perangkat.
  static void simpan(String kode, int rating) {
    ratingUnit[kode] = rating;
  }

  // Mengambil rating yang tersimpan berdasarkan kode unit.
  // Menghasilkan null jika unit belum memiliki rating.
  static int? ambil(String kode) {
    return ratingUnit[kode];
  }
}
