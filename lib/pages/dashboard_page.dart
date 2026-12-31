import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'laporan_inventaris_page.dart';
import 'daftar_barang_page.dart';
import 'riwayat_pemeriksaan_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // Palet warna utama aplikasi.
  static const Color navy = Color(0xFF142E4E);
  static const Color navyLight = Color(0xFF203F62);
  static const Color green = Color(0xFF16A078);
  static const Color background = Color(0xFFF4F7FA);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textGrey = Color(0xFF64748B);

  // Mengakhiri sesi Firebase dan mengembalikan pengguna ke halaman login.
  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // Pastikan widget masih aktif sebelum menggunakan context.
    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  // Mengubah Timestamp Firestore menjadi format tanggal Indonesia.
  String formatTanggal(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Waktu belum tersedia';
    }

    final tanggal = timestamp.toDate();

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final hari = tanggal.day.toString().padLeft(2, '0');
    final namaBulan = bulan[tanggal.month - 1];
    final tahun = tanggal.year;
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');

    return '$hari $namaBulan $tahun, $jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil pengguna yang sedang login melalui Firebase Authentication.
    final user = FirebaseAuth.instance.currentUser;

    // Prioritas nama pengguna:
    // 1. Display name Firebase.
    // 2. Bagian email sebelum karakter @.
    // 3. Administrator jika data pengguna tidak tersedia.
    final namaPengguna = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : user?.email?.split('@').first ?? 'Administrator';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.computer_rounded, size: 25),
            SizedBox(width: 10),
            Text(
              'INVENTARIS LAB',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // StreamBuilder memperbarui dashboard otomatis ketika data barang
      // pada koleksi Firestore berubah.
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('barang').snapshots(),
        builder: (context, snapshot) {
          // Menampilkan informasi jika pengambilan data gagal.
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal memuat inventaris:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // Menampilkan indikator selama data sedang dimuat.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: green));
          }

          final docs = snapshot.data?.docs ?? [];

          // Menghitung jumlah barang berdasarkan kondisi pemeriksaan.
          final int total = docs.length;
          int baik = 0;
          int ringan = 0;
          int berat = 0;
          int belum = 0;

          for (final doc in docs) {
            final kondisi = doc.data()['kondisi'] ?? 'Belum diperiksa';

            switch (kondisi) {
              case 'Baik':
                baik++;
                break;
              case 'Rusak Ringan':
                ringan++;
                break;
              case 'Rusak Berat':
                berat++;
                break;
              default:
                belum++;
            }
          }

          // Barang yang sudah diperiksa adalah total dikurangi
          // barang yang belum diperiksa.
          final sudahDiperiksa = total - belum;

          // Mencegah pembagian dengan nol ketika inventaris masih kosong.
          final persentase = total == 0 ? 0.0 : sudahDiperiksa / total;

          // LayoutBuilder menyesuaikan susunan dashboard berdasarkan
          // lebar dan tinggi layar perangkat.
          return LayoutBuilder(
            builder: (context, constraints) {
              final lebar = constraints.maxWidth;
              final tinggi = constraints.maxHeight;

              // Mendeteksi layar landscape yang pendek.
              final landscapePendek = lebar > tinggi && tinggi < 550;

              final desktop = lebar >= 1000 && !landscapePendek;
              final tablet = lebar >= 600 && !landscapePendek;

              final padding = desktop ? 28.0 : 16.0;

              // Jumlah kolom kartu statistik.
              final jumlahKolom = desktop
                  ? 4
                  : tablet
                  ? 3
                  : 2;

              // Mengatur tinggi kartu sesuai ukuran layar.
              final rasioKartu = desktop
                  ? 1.65
                  : landscapePendek
                  ? 1.75
                  : tablet
                  ? 1.45
                  : 1.20;

              return SingleChildScrollView(
                padding: EdgeInsets.all(padding),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER SAMBUTAN
                        _buildWelcome(namaPengguna, desktop),

                        const SizedBox(height: 28),

                        // JUDUL RINGKASAN
                        _sectionTitle(
                          'Ringkasan Inventaris',
                          'Pantau kondisi seluruh perangkat laboratorium.',
                        ),

                        const SizedBox(height: 16),

                        // KARTU STATISTIK
                        GridView.count(
                          crossAxisCount: jumlahKolom,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: rasioKartu,
                          children: [
                            _statCard(
                              'Total Barang',
                              total,
                              Icons.inventory_2_rounded,
                              const Color(0xFF3B82F6),
                              'Unit inventaris',
                            ),
                            _statCard(
                              'Kondisi Baik',
                              baik,
                              Icons.check_circle_rounded,
                              green,
                              'Berfungsi normal',
                            ),
                            _statCard(
                              'Rusak Ringan',
                              ringan,
                              Icons.warning_rounded,
                              const Color(0xFFF59E0B),
                              'Perlu perhatian',
                            ),
                            _statCard(
                              'Rusak Berat',
                              berat,
                              Icons.error_rounded,
                              const Color(0xFFEF4444),
                              'Perlu perbaikan',
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // KONDISI DAN PROGRES
                        // Desktop menggunakan dua kartu berdampingan.
                        // Tablet dan ponsel menampilkan kartu secara vertikal.
                        if (desktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _conditionCard(
                                  total,
                                  baik,
                                  ringan,
                                  berat,
                                  belum,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 4,
                                child: _progressCard(
                                  total,
                                  sudahDiperiksa,
                                  belum,
                                  persentase,
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _conditionCard(total, baik, ringan, berat, belum),
                              const SizedBox(height: 14),
                              _progressCard(
                                total,
                                sudahDiperiksa,
                                belum,
                                persentase,
                              ),
                            ],
                          ),

                        const SizedBox(height: 28),

                        // MENU UTAMA
                        _sectionTitle(
                          'Menu Utama',
                          'Kelola dan pantau inventaris laboratorium.',
                        ),

                        const SizedBox(height: 16),

                        GridView.count(
                          crossAxisCount: tablet ? 2 : 1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: tablet ? 2.7 : 3.2,
                          children: [
                            // Navigasi menuju daftar barang.
                            _menuCard(
                              context,
                              title: 'Daftar Barang',
                              subtitle:
                                  'Lihat dan periksa perangkat inventaris.',
                              icon: Icons.devices_rounded,
                              color: const Color(0xFF2563EB),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const DaftarBarangPage(),
                                  ),
                                );
                              },
                            ),

                            // Navigasi menuju riwayat pemeriksaan.
                            _menuCard(
                              context,
                              title: 'Riwayat Pemeriksaan',
                              subtitle:
                                  'Lihat seluruh hasil pemeriksaan perangkat.',
                              icon: Icons.history_rounded,
                              color: green,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const RiwayatPemeriksaanPage(),
                                  ),
                                );
                              },
                            ),

                            // Navigasi menuju laporan inventaris PDF.
                            _menuCard(
                              context,
                              title: 'Laporan Inventaris',
                              subtitle:
                                  'Buat dan cetak laporan inventaris PDF.',
                              icon: Icons.picture_as_pdf_rounded,
                              color: const Color(0xFFDC2626),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const LaporanInventarisPage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // AKTIVITAS TERAKHIR
                        _sectionTitle(
                          'Aktivitas Terakhir',
                          'Pemeriksaan perangkat terbaru.',
                        ),

                        const SizedBox(height: 14),

                        _latestActivity(),

                        const SizedBox(height: 24),

                        // FOOTER
                        const Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.computer_rounded,
                                color: Color(0xFF94A3B8),
                                size: 25,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'INVENTARIS LAB KOMPUTER',
                                style: TextStyle(
                                  color: textGrey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'SMA IKIP VETERAN III TAMBAKROMO',
                                style: TextStyle(color: textGrey, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // HEADER SAMBUTAN
  Widget _buildWelcome(String nama, bool desktop) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SELAMAT DATANG',
                  style: TextStyle(
                    color: Color(0xFF9FE8CF),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: desktop ? 27 : 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pantau dan kelola inventaris laboratorium komputer dengan mudah.',
                  style: TextStyle(
                    color: Color(0xFFD5E1ED),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(
                      Icons.school_rounded,
                      color: Color(0xFF9FE8CF),
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'SMA IKIP VETERAN III TAMBAKROMO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/ilc_logo.png',
              width: desktop ? 75 : 82,
              height: desktop ? 75 : 82,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  // JUDUL BAGIAN
  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: textGrey, fontSize: 12)),
      ],
    );
  }

  // KARTU STATISTIK
  Widget _statCard(
    String title,
    int value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8EDF3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value.toString(),
            style: const TextStyle(
              color: textDark,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: textGrey, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // KARTU DIAGRAM KONDISI
  Widget _conditionCard(int total, int baik, int ringan, int berat, int belum) {
    // Menyiapkan data dan warna untuk setiap kategori kondisi.
    final data = [
      _ChartPart('Baik', baik, green),
      _ChartPart('Rusak Ringan', ringan, const Color(0xFFF59E0B)),
      _ChartPart('Rusak Berat', berat, const Color(0xFFEF4444)),
      _ChartPart('Belum diperiksa', belum, const Color(0xFFCBD5E1)),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kondisi Inventaris',
            style: TextStyle(
              color: textDark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // CustomPainter menggambar diagram donat.
                    CustomPaint(
                      size: const Size(120, 120),
                      painter: _DonutPainter(
                        values: data.map((e) => e.value.toDouble()).toList(),
                        colors: data.map((e) => e.color).toList(),
                      ),
                    ),

                    // Angka total ditampilkan di tengah diagram.
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          total.toString(),
                          style: const TextStyle(
                            color: textDark,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Unit',
                          style: TextStyle(color: textGrey, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: data.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: item.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                color: textGrey,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Text(
                            item.value.toString(),
                            style: const TextStyle(
                              color: textDark,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KARTU PROGRES PEMERIKSAAN
  Widget _progressCard(int total, int diperiksa, int belum, double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Progres Pemeriksaan',
            style: TextStyle(
              color: textDark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: green,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$diperiksa dari $total unit',
                style: const TextStyle(color: textGrey, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Nilai progress menggunakan rentang 0.0 sampai 1.0.
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: const Color(0xFFE8EDF3),
              valueColor: const AlwaysStoppedAnimation<Color>(green),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.pending_actions_rounded,
                color: Color(0xFF94A3B8),
                size: 19,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Menunggu pemeriksaan',
                  style: TextStyle(color: textGrey, fontSize: 12),
                ),
              ),
              Text(
                '$belum unit',
                style: const TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KARTU MENU NAVIGASI
  Widget _menuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE8EDF3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: textGrey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF94A3B8),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // AKTIVITAS PEMERIKSAAN TERAKHIR
  Widget _latestActivity() {
    // Mengambil satu dokumen pemeriksaan dengan tanggal terbaru.
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('pemeriksaan')
          .orderBy('tanggal_pemeriksaan', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _activityEmpty('Aktivitas tidak dapat dimuat.');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: green),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        // Menampilkan informasi jika belum ada pemeriksaan.
        if (docs.isEmpty) {
          return _activityEmpty('Belum ada aktivitas pemeriksaan.');
        }

        final data = docs.first.data();

        // Membaca informasi aktivitas terakhir dari Firestore.
        final kode = data['kode_barang'] ?? '-';
        final kategori = data['kategori'] ?? '-';
        final kondisi = data['kondisi'] ?? '-';
        final rating = data['rating'] ?? 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE8EDF3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: green.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: green,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kode.toString(),
                      style: const TextStyle(
                        color: textDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kategori.toString(),
                      style: const TextStyle(color: textGrey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatTanggal(data['tanggal_pemeriksaan']),
                      style: const TextStyle(color: textGrey, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$rating/5',
                    style: const TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: green.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kondisi.toString(),
                      style: const TextStyle(
                        color: green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Tampilan pengganti ketika aktivitas kosong atau tidak tersedia.
  Widget _activityEmpty(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, color: textGrey),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: textGrey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// MODEL DATA DIAGRAM
// Menyimpan nama kategori, jumlah barang, dan warna diagram.
class _ChartPart {
  final String title;
  final int value;
  final Color color;

  const _ChartPart(this.title, this.value, this.color);
}

// CUSTOM PAINTER DIAGRAM DONAT
// Menggambar diagram secara manual menggunakan Canvas Flutter.
class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  const _DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    // Menentukan titik pusat diagram.
    final center = Offset(size.width / 2, size.height / 2);

    // Radius menyesuaikan ukuran area gambar.
    final radius = math.min(size.width, size.height) / 2;

    const strokeWidth = 13.0;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

    // Menjumlahkan seluruh nilai kategori.
    final total = values.fold<double>(
      0,
      (akumulasi, value) => akumulasi + value,
    );

    // Menggambar lingkaran dasar sebelum segmen diagram.
    final backgroundPaint = Paint()
      ..color = const Color(0xFFE8EDF3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius - strokeWidth / 2, backgroundPaint);

    // Jika belum ada data, cukup tampilkan lingkaran dasar.
    if (total <= 0) return;

    // Diagram dimulai dari posisi atas lingkaran.
    double startAngle = -math.pi / 2;

    // Menggambar setiap segmen sesuai proporsi nilainya.
    for (int i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;

      final sweepAngle = (values[i] / total) * math.pi * 2;

      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

      // Posisi awal segmen berikutnya.
      startAngle += sweepAngle;
    }
  }

  // Meminta Flutter menggambar ulang diagram jika data berubah.
  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}
