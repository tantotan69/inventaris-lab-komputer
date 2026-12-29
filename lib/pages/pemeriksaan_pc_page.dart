import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ======================================================
/// HALAMAN PEMERIKSAAN KOMPUTER PC DAN SERVER
/// ======================================================
/// Halaman ini digunakan untuk pemeriksaan PC dan server.
/// ======================================================

class PemeriksaanPcPage extends StatefulWidget {
  // Data unit perangkat yang dikirim dari halaman DetailBarangPage.
  // Contoh: kode PC-001, kondisi, rating, dan hasil pemeriksaan.
  final Map unit;

  const PemeriksaanPcPage({super.key, required this.unit});

  @override
  State<PemeriksaanPcPage> createState() => _PemeriksaanPcPageState();
}

class _PemeriksaanPcPageState extends State<PemeriksaanPcPage> {
  // ======================================================
  // 1. INISIALISASI FIRESTORE
  // ======================================================

  // Digunakan untuk mengakses koleksi dan dokumen Firestore.
  // Semua proses baca dan tulis data pemeriksaan menggunakan
  // instance database yang sama.
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ======================================================
  // 2. DAFTAR KOMPONEN YANG DIPERIKSA
  // ======================================================

  // Daftar komponen utama komputer.
  // Setiap komponen harus memiliki kondisi sebelum pemeriksaan
  // dapat diselesaikan.
  final List<String> komponen = [
    'Processor',
    'Motherboard',
    'RAM',
    'Harddisk / SSD',
    'Power Supply',
    'VGA',
    'CPU Cooler',
    'Kabel Internal',
  ];

  // ======================================================
  // 3. PENAMPUNG DATA PEMERIKSAAN
  // ======================================================

  // Menyimpan kondisi setiap komponen.

  // Data ini digunakan untuk menghitung rating.
  final Map<String, String> kondisi = {};

  // TextEditingController digunakan agar catatan lama
  // dapat ditampilkan kembali pada formulir.
  final Map<String, TextEditingController> catatan = {};

  // Penanda bahwa proses penyimpanan sedang berlangsung.
  // Digunakan untuk mencegah pengguna menekan tombol simpan
  // berkali-kali sebelum proses sebelumnya selesai.
  bool sedangMenyimpan = false;

  // Penilaian fungsi perangkat secara keseluruhan.
  // Nilai ini berbeda dari kondisi masing-masing komponen.
  // Pilihan wajib diisi sebelum pemeriksaan dapat disimpan.
  String? fungsiPerangkat;

  // ======================================================
  // 4. MEMUAT DATA PEMERIKSAAN SEBELUMNYA
  // ======================================================

  @override
  void initState() {
    super.initState();

    // Data pemeriksaan terakhir diterima melalui widget.unit.
    //
    // Field hasil_komponen berasal dari dokumen barang
    // di Firestore yang dibaca melalui BarangProvider.
    //
    // Jika unit belum pernah diperiksa, daftar ini kosong.
    final List hasilLama = widget.unit['hasil_komponen'] as List? ?? [];

    // Memulihkan penilaian fungsi perangkat dari pemeriksaan terakhir.
    // Data lama yang belum memiliki field ini akan meminta petugas memilih ulang.
    fungsiPerangkat = widget.unit['fungsi_perangkat']?.toString();

    // Mengubah daftar hasil pemeriksaan menjadi Map
    // agar pencarian berdasarkan nama komponen lebih mudah.

    final Map<String, Map<String, dynamic>> dataLama = {};

    for (final item in hasilLama) {
      if (item is Map) {
        final data = Map<String, dynamic>.from(item);

        final nama = data['nama']?.toString();

        if (nama != null) {
          dataLama[nama] = data;
        }
      }
    }

    // Menginisialisasi formulir berdasarkan data sebelumnya.
    //
    // Jika data ditemukan:
    // - Kondisi mengikuti hasil pemeriksaan terakhir.
    // - Catatan mengikuti catatan pemeriksaan terakhir.
    //
    // Jika data tidak ditemukan:
    // - Kondisi menggunakan Belum diperiksa.
    // - Catatan dikosongkan.
    for (final item in komponen) {
      final data = dataLama[item];

      kondisi[item] = data?['kondisi']?.toString() ?? 'Belum diperiksa';

      catatan[item] = TextEditingController(
        text: data?['catatan']?.toString() ?? '',
      );
    }
  }

  // ======================================================
  // 5. MEMBERSIHKAN RESOURCE
  // ======================================================

  @override
  void dispose() {
    // Melepaskan seluruh TextEditingController ketika halaman
    // ditutup agar tidak terjadi kebocoran memori.
    for (final controller in catatan.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // ======================================================
  // 6. MENCARI DOKUMEN BARANG DI FIRESTORE
  // ======================================================

  /// Mencari dokumen inventaris berdasarkan kode unit.

  Future<DocumentReference<Map<String, dynamic>>> cariDokumenBarang(
    String kode,
  ) async {
    // Mencoba mencari dokumen menggunakan ID dokumen.
    final dokumenId = await _db.collection('barang').doc(kode).get();

    // Memastikan dokumen memang ada dan field kode cocok.
    if (dokumenId.exists) {
      final data = dokumenId.data();

      if (data?['kode']?.toString() == kode) {
        return dokumenId.reference;
      }
    }

    // Jika ID dokumen tidak cocok, lakukan pencarian
    // berdasarkan field kode.
    //
    // Limit 2 digunakan agar kita dapat mendeteksi
    // kemungkinan adanya dokumen dengan kode duplikat.
    final hasilQuery = await _db
        .collection('barang')
        .where('kode', isEqualTo: kode)
        .limit(2)
        .get();

    // Jika hanya ditemukan satu dokumen, gunakan dokumen tersebut.
    if (hasilQuery.docs.length == 1) {
      return hasilQuery.docs.first.reference;
    }

    // Jika tidak ditemukan, proses penyimpanan dihentikan.
    if (hasilQuery.docs.isEmpty) {
      throw Exception('Dokumen barang dengan kode $kode tidak ditemukan.');
    }

    // Jika terdapat lebih dari satu dokumen dengan kode sama,
    // jangan memilih secara otomatis karena dapat menyebabkan
    // pemeriksaan masuk ke unit yang salah.
    throw Exception(
      'Ditemukan lebih dari satu dokumen dengan kode $kode. '
      'Periksa data Firestore terlebih dahulu.',
    );
  }

  // ======================================================
  // 7. MENGUBAH RATING MENJADI KONDISI AKHIR
  // ======================================================

  /// Kondisi akhir ini akan disimpan pada dokumen barang.
  String kondisiDariRating(int rating) {
    if (rating == 5) {
      return 'Baik';
    }

    if (rating >= 3) {
      return 'Rusak Ringan';
    }

    return 'Rusak Berat';
  }

  // ======================================================
  // 7A. MENGHITUNG RATING AKHIR BERDASARKAN FUNGSI PC
  // ======================================================

  /// Menggabungkan hasil pemeriksaan komponen dengan kemampuan PC digunakan.
  ///
  /// Normal: rating 5 jika semua komponen baik, selain itu rating 3.
  /// Gangguan: rating 3 karena PC masih dapat digunakan.
  /// Tidak dapat digunakan: rating 1 (Rusak Berat).
  int? hitungRatingAkhir() {
    // Semua komponen harus sudah diperiksa terlebih dahulu.
    if (kondisi.values.length != komponen.length ||
        kondisi.values.any((value) => value == 'Belum diperiksa')) {
      return null;
    }

    // Petugas wajib menentukan kemampuan PC secara keseluruhan.
    if (fungsiPerangkat == null) return null;

    switch (fungsiPerangkat) {
      case 'Normal':
        // Jika ada komponen yang perlu perbaikan, status keseluruhan
        // tidak diberi nilai Baik meskipun PC masih bisa digunakan.
        return kondisi.values.every((value) => value == 'Baik') ? 5 : 3;
      case 'Masih Bisa Digunakan dengan Gangguan':
        return 3;
      case 'Tidak Bisa Digunakan':
        return 1;
      default:
        return null;
    }
  }

  // ======================================================
  // 8. MENYIMPAN HASIL PEMERIKSAAN KE FIRESTORE
  // ======================================================

  Future<void> simpanPemeriksaan(int rating) async {
    // Mengambil kode unik perangkat yang sedang diperiksa.
    final kode = widget.unit['kode'].toString();

    // Menentukan nama kategori perangkat untuk riwayat.
    // Jika tidak tersedia, gunakan nama umum Komputer PC.
    final namaPerangkat = widget.unit['nama']?.toString() ?? 'Komputer PC';

    // Mengambil UID pengguna yang sedang login.
    // Nilai null digunakan jika tidak ada pengguna terautentikasi.
    final uid = FirebaseAuth.instance.currentUser?.uid;

    // Mengubah hasil rating menjadi kondisi keseluruhan perangkat.
    final kondisiAkhir = kondisiDariRating(rating);

    final hasilKomponen = komponen.map((item) {
      return {
        'nama': item,
        'kondisi': kondisi[item],
        'catatan': catatan[item]?.text.trim() ?? '',
      };
    }).toList();

    // Mencari dokumen barang yang benar sebelum melakukan update.
    // Jika dokumen tidak ditemukan, fungsi akan menghasilkan error.
    final barangRef = await cariDokumenBarang(kode);

    // Membuat batch untuk menggabungkan operasi penyimpanan.
    final batch = _db.batch();

    // ====================================================
    // 8A. MENYIMPAN RIWAYAT PEMERIKSAAN
    // ====================================================

    // Pemeriksaan baru tidak akan menimpa pemeriksaan lama.
    final riwayatRef = _db.collection('pemeriksaan').doc();

    batch.set(riwayatRef, {
      // Identitas unit yang diperiksa.
      'kode_barang': kode,

      // Nama kategori perangkat.
      'kategori': namaPerangkat,

      // Nilai rating hasil pemeriksaan.
      'rating': rating,

      // Kondisi keseluruhan perangkat dan penilaian fungsinya.
      'kondisi': kondisiAkhir,
      'fungsi_perangkat': fungsiPerangkat,

      // Detail kondisi dan catatan setiap komponen.
      'hasil_komponen': hasilKomponen,

      // Waktu pemeriksaan menggunakan waktu server Firebase.
      'tanggal_pemeriksaan': FieldValue.serverTimestamp(),

      // Identitas pengguna yang melakukan pemeriksaan.
      'pemeriksa_uid': uid,
    });

    // ====================================================
    // 8B. MEMPERBARUI DATA TERAKHIR PADA KOLEKSI BARANG
    // ====================================================

    batch.update(barangRef, {
      // Kondisi keseluruhan perangkat dan penilaian fungsinya.
      'kondisi': kondisiAkhir,
      'fungsi_perangkat': fungsiPerangkat,

      // Nilai rating terakhir.
      'rating_terakhir': rating,

      // Detail pemeriksaan terakhir setiap komponen.
      'hasil_komponen': hasilKomponen,

      // Waktu pemeriksaan terakhir.
      'diperiksa_pada': FieldValue.serverTimestamp(),

      // UID pemeriksa terakhir.
      'diperiksa_oleh': uid,
    });

    // ====================================================
    // 8C. MENJALANKAN PENYIMPANAN
    // ====================================================

    await batch.commit();
  }

  // ======================================================
  // 9. PROSES VALIDASI DAN PENYELESAIAN PEMERIKSAAN
  // ======================================================

  Future<void> selesaikanPemeriksaan() async {
    // Mencegah pemanggilan fungsi berulang ketika proses simpan aktif.
    if (sedangMenyimpan) return;

    // Rating akhir mempertimbangkan kondisi komponen dan fungsi PC.
    final hasil = hitungRatingAkhir();

    if (hasil == null) {
      final semuaKomponenDiperiksa =
          kondisi.values.length == komponen.length &&
          kondisi.values.every((value) => value != 'Belum diperiksa');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            semuaKomponenDiperiksa
                ? 'Pilih fungsi perangkat sebelum menyelesaikan pemeriksaan.'
                : 'Periksa semua komponen sebelum menyelesaikan pemeriksaan.',
          ),
        ),
      );
      return;
    }

    // Mengaktifkan status penyimpanan.
    // Tombol dan input formulir akan dinonaktifkan sementara.
    setState(() {
      sedangMenyimpan = true;
    });

    try {
      // Menyimpan rating, kondisi, dan detail komponen.
      await simpanPemeriksaan(hasil);

      // Memastikan widget masih aktif sebelum mengakses context.
      if (!mounted) return;

      // Memberikan informasi keberhasilan kepada pengguna.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pemeriksaan berhasil disimpan. Rating: $hasil/5 bintang.',
          ),
        ),
      );

      // Kembali ke halaman detail.
      //
      // Nilai true menandakan bahwa pemeriksaan berhasil disimpan.
      // Halaman detail menggunakan nilai ini untuk memuat ulang data.
      Navigator.pop(context, true);
    } catch (e) {
      // Jika proses Firestore gagal, tampilkan pesan kesalahan.
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pemeriksaan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  // ======================================================
  // 10. MENENTUKAN WARNA KONDISI KOMPONEN
  // ======================================================

  Color warna(String value) {
    switch (value) {
      case 'Baik':
        return Colors.green;

      case 'Rusak Ringan':
        return Colors.orange;

      case 'Rusak Berat':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // ======================================================
  // 11. MEMBANGUN TAMPILAN HALAMAN PEMERIKSAAN
  // ======================================================

  @override
  Widget build(BuildContext context) {
    // Mengambil kode unit untuk ditampilkan pada AppBar.
    final kode = widget.unit['kode'] ?? 'PC';

    return Scaffold(
      // ==================================================
      // APP BAR
      // ==================================================
      appBar: AppBar(
        title: Text('Pemeriksaan $kode'),
        backgroundColor: const Color(0xFF123B63),
        foregroundColor: Colors.white,
      ),

      // ==================================================
      // DAFTAR KOMPONEN DAN FORM PEMERIKSAAN
      // ==================================================
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ----------------------------------------------
          // GAMBAR ILUSTRASI KOMPUTER
          // ----------------------------------------------
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Gambar PC menggunakan animasi LightSweep.
                  SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: LightSweep(
                      child: Image.network(
                        'https://raw.githubusercontent.com/tantotan69/inventaris-lab-api/main/pc-3d.webp',
                        fit: BoxFit.contain,

                        // Menampilkan indikator selama gambar dimuat.
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;

                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },

                        // Menampilkan ikon jika gambar gagal dimuat.
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.broken_image, size: 60),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Kode unik unit PC.
                  Text(
                    kode.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text('Pemeriksaan Komponen PC'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------
          // JUDUL DAFTAR KOMPONEN
          // ----------------------------------------------
          const Text(
            'DAFTAR KOMPONEN',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // ==================================================
          // FORM PEMERIKSAAN SETIAP KOMPONEN
          // ==================================================
          ...komponen.map((item) {
            return Card(
              child: ExpansionTile(
                // Ikon komponen komputer.
                leading: const Icon(Icons.memory, color: Color(0xFF123B63)),

                // Nama komponen yang sedang diperiksa.
                title: Text(
                  item,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),

                // Menampilkan kondisi yang sudah dipilih.
                // Warna mengikuti hasil kondisi komponen.
                subtitle: Text(
                  kondisi[item]!,
                  style: TextStyle(color: warna(kondisi[item]!)),
                ),

                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kondisi komponen'),

                        const SizedBox(height: 8),

                        // --------------------------------
                        // PILIHAN KONDISI KOMPONEN
                        // --------------------------------
                        DropdownButtonFormField<String>(
                          initialValue: kondisi[item],
                          isExpanded: true,

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),

                          // Pilihan kondisi yang tersedia.
                          items:
                              [
                                'Belum diperiksa',
                                'Baik',
                                'Rusak Ringan',
                                'Rusak Berat',
                              ].map((value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),

                          // Input dinonaktifkan ketika proses simpan.
                          onChanged: sedangMenyimpan
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      kondisi[item] = value;
                                    });
                                  }
                                },
                        ),

                        const SizedBox(height: 12),

                        // --------------------------------
                        // CATATAN PEMERIKSAAN
                        // --------------------------------
                        TextField(
                          controller: catatan[item],
                          enabled: !sedangMenyimpan,
                          maxLines: 2,

                          decoration: const InputDecoration(
                            labelText: 'Catatan kerusakan',
                            hintText: 'Tuliskan hasil pemeriksaan...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // ==================================================
          // PENILAIAN FUNGSI PERANGKAT SECARA KESELURUHAN
          // ==================================================
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'KONDISI FUNGSI KOMPUTER',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Setelah memeriksa komponen, tentukan apakah komputer masih dapat digunakan.',
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: fungsiPerangkat,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Fungsi perangkat',
                      hintText: 'Pilih kondisi fungsi komputer',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                      DropdownMenuItem(
                        value: 'Masih Bisa Digunakan dengan Gangguan',
                        child: Text('Masih Bisa Digunakan dengan Gangguan'),
                      ),
                      DropdownMenuItem(
                        value: 'Tidak Bisa Digunakan',
                        child: Text('Tidak Bisa Digunakan'),
                      ),
                    ],
                    onChanged: sedangMenyimpan
                        ? null
                        : (value) {
                            setState(() {
                              fungsiPerangkat = value;
                            });
                          },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ==================================================
          // TOMBOL MENYELESAIKAN PEMERIKSAAN
          // ==================================================
          ElevatedButton.icon(
            // Tombol tidak dapat digunakan selama penyimpanan.
            onPressed: sedangMenyimpan ? null : selesaikanPemeriksaan,

            // Mengganti ikon dengan loading saat menyimpan.
            icon: sedangMenyimpan
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle),

            // Mengubah tulisan tombol sesuai status proses.
            label: Text(
              sedangMenyimpan
                  ? 'Menyimpan Pemeriksaan...'
                  : 'Selesai Pemeriksaan',
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF123B63),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// 12. WIDGET ANIMASI LIGHT SWEEP
// ======================================================

class LightSweep extends StatefulWidget {
  final Widget child;

  const LightSweep({super.key, required this.child});

  @override
  State<LightSweep> createState() => _LightSweepState();
}

class _LightSweepState extends State<LightSweep>
    with SingleTickerProviderStateMixin {
  // Controller untuk mengatur pergerakan animasi cahaya.
  late final AnimationController _controller;

  // ======================================================
  // MEMULAI ANIMASI
  // ======================================================

  @override
  void initState() {
    super.initState();

    // Animasi berjalan terus menerus dengan jeda dua detik.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(period: const Duration(seconds: 2));
  }

  // ======================================================
  // MENGHENTIKAN ANIMASI
  // ======================================================

  @override
  void dispose() {
    // Melepaskan AnimationController ketika widget ditutup.
    _controller.dispose();

    super.dispose();
  }

  // ======================================================
  // MEMBANGUN EFEK CAHAYA
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),

      child: LayoutBuilder(
        builder: (context, constraints) {
          // Mengambil lebar area gambar.
          final width = constraints.maxWidth;

          // Lebar cahaya dibuat sebesar 30% dari gambar.
          final beamWidth = width * 0.30;

          return SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Gambar utama berada di lapisan paling bawah.
                Positioned.fill(child: widget.child),

                // Lapisan cahaya berada di atas gambar.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        // Menghitung posisi cahaya berdasarkan
                        // perkembangan nilai animasi.
                        final position =
                            -beamWidth +
                            (width + beamWidth * 2) * _controller.value;

                        return Stack(
                          children: [
                            // Mengatur posisi dan ukuran cahaya.
                            Positioned(
                              left: position,
                              top: -40,
                              bottom: -40,
                              width: beamWidth,

                              child: Transform.rotate(
                                angle: 0.20,

                                // Gradasi transparan menghasilkan
                                // efek pantulan cahaya pada gambar.
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Colors.transparent,
                                        Color(0x22FFFFFF),
                                        Color(0x88FFFFFF),
                                        Color(0x22FFFFFF),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
