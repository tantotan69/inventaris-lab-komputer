
// ======================================================
// RATING UTILS - SISTEM PENILAIAN KONDISI INVENTARIS
// ======================================================
//
// Fungsi utama:
// 1. Memvalidasi hasil pemeriksaan komponen.
// 2. Menghitung rating berdasarkan kondisi terburuk.
// 3. Menyediakan fungsi penyimpanan rating sementara
//    untuk kompatibilitas dengan halaman lama.
//
// METODE PENILAIAN:
// - Semua komponen Baik       = Rating 5
// - Ada Rusak Ringan          = Rating 3
// - Ada Rusak Berat           = Rating 1
//
// CATATAN:
// Sistem ini menggunakan kondisi terburuk, bukan rata-rata.
// Dengan demikian, kerusakan berat tidak dapat tertutupi
// oleh banyaknya komponen yang masih dalam kondisi baik.
// ======================================================

class RatingUtils {

  // ======================================================
  // 1. PENYIMPANAN RATING SEMENTARA
  // ======================================================

  static final Map<String, int> ratingUnit = {};


  // ======================================================
  // 2. MENGHITUNG RATING BERDASARKAN KONDISI TERBURUK
  // ======================================================

  /// Menghitung rating akhir dari seluruh komponen perangkat.
  ///
  /// Parameter:
  /// kondisi = Map berisi nama komponen dan kondisi pemeriksaan.
  ///
  /// Contoh:
  /// {
  ///   'Processor': 'Baik',
  ///   'RAM': 'Baik',
  ///   'Harddisk / SSD': 'Rusak Berat'
  /// }
  ///
  /// Hasil:
  /// 5 = Baik
  /// 3 = Rusak Ringan
  /// 1 = Rusak Berat
  ///
  /// Menghasilkan null jika:
  /// - Data kosong.
  /// - Masih ada komponen belum diperiksa.
  /// - Ada nilai kondisi yang tidak dikenal.
  static int? hitungRating(Map<String, String> kondisi) {

    // Validasi pertama: harus ada komponen yang diperiksa.
    if (kondisi.isEmpty) {
      return null;
    }

    // Variabel penanda untuk mengetahui apakah terdapat
    // minimal satu komponen dengan kerusakan ringan.
    bool adaRusakRingan = false;


    // Memeriksa kondisi setiap komponen.
    for (final value in kondisi.values) {

      // Pemeriksaan harus lengkap sebelum rating dihitung.
      if (value == 'Belum diperiksa') {
        return null;
      }

      // Jika terdapat satu saja kerusakan berat,
      // kondisi keseluruhan langsung dikategorikan Rusak Berat.
      //
      // Tidak perlu menghitung komponen lainnya karena
      // kerusakan berat memiliki prioritas tertinggi.
      if (value == 'Rusak Berat') {
        return 1;
      }

      // Jika ditemukan kerusakan ringan, tandai dahulu.
      //
      // Pemeriksaan tetap dilanjutkan untuk memastikan
      // tidak ada komponen lain yang mengalami kerusakan berat.
      if (value == 'Rusak Ringan') {
        adaRusakRingan = true;
      }

      // Mencegah kondisi yang tidak dikenal menghasilkan
      // rating yang keliru.
      if (value != 'Baik' && value != 'Rusak Ringan') {
        return null;
      }
    }


    // Jika tidak ada kerusakan berat tetapi terdapat
    // minimal satu kerusakan ringan, hasilnya Rusak Ringan.
    if (adaRusakRingan) {
      return 3;
    }

    // Jika seluruh komponen sudah diperiksa dan semuanya baik,
    // perangkat mendapatkan rating tertinggi.
    return 5;
  }


  // ======================================================
  // 3. MENYIMPAN RATING SEMENTARA
  // ======================================================

  /// Menyimpan rating berdasarkan kode unit.
  ///
  /// Fungsi ini masih dipertahankan untuk mendukung
  /// bagian aplikasi lama yang belum dimigrasikan.
  ///
  /// Penyimpanan permanen dilakukan melalui Firestore.
  static void simpan(String kode, int rating) {
    ratingUnit[kode] = rating;
  }


  // ======================================================
  // 4. MENGAMBIL RATING SEMENTARA
  // ======================================================

  /// Mengambil rating berdasarkan kode unit.
  ///
  /// Menghasilkan null jika rating tidak ditemukan
  /// di penyimpanan sementara.
  static int? ambil(String kode) {
    return ratingUnit[kode];
  }
}
