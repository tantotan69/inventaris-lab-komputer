
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class LaporanInventarisPage extends StatefulWidget {
  const LaporanInventarisPage({super.key});

  @override
  State<LaporanInventarisPage> createState() =>
      _LaporanInventarisPageState();
}

class _LaporanInventarisPageState
    extends State<LaporanInventarisPage> {
  bool _loading = true;
  bool _mencetak = false;

  List<Map<String, dynamic>> _dataBarang = [];

  int _total = 0;
  int _baik = 0;
  int _rusakRingan = 0;
  int _rusakBerat = 0;
  int _belumDiperiksa = 0;

  final Map<String, String> _namaKategori = {
    'PC': 'Komputer PC',
    'SERVER': 'Server',
    'MON': 'Monitor',
    'KEY': 'Keyboard',
    'MOU': 'Mouse',
    'CAM': 'Webcam',
  };

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  Future<void> _ambilData() async {
    setState(() {
      _loading = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('barang')
          .get();

      final List<Map<String, dynamic>> data = [];

      int baik = 0;
      int ringan = 0;
      int berat = 0;
      int belum = 0;

      for (final doc in snapshot.docs) {
        final item = doc.data();

        final kode = item['kode']?.toString() ?? doc.id;
        final kategori = item['kategori']?.toString() ?? '-';
        final kondisi =
            item['kondisi']?.toString() ?? 'Belum diperiksa';

        data.add({
          'kode': kode,
          'kategori': kategori,
          'kondisi': kondisi,
        });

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

      data.sort((a, b) =>
          a['kode'].toString().compareTo(b['kode'].toString()));

      if (!mounted) return;

      setState(() {
        _dataBarang = data;
        _total = data.length;
        _baik = baik;
        _rusakRingan = ringan;
        _rusakBerat = berat;
        _belumDiperiksa = belum;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _namaKategoriBarang(String kode) {
    return _namaKategori[kode] ?? kode;
  }

  String _formatTanggal(DateTime tanggal) {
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

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  Map<String, Map<String, int>> _hitungKategori() {
    final Map<String, Map<String, int>> hasil = {};

    for (final kode in _namaKategori.keys) {
      hasil[kode] = {
        'total': 0,
        'baik': 0,
        'ringan': 0,
        'berat': 0,
        'belum': 0,
      };
    }

    for (final item in _dataBarang) {
      final kategori = item['kategori'].toString();
      final kondisi = item['kondisi'].toString();

      hasil.putIfAbsent(
        kategori,
            () => {
          'total': 0,
          'baik': 0,
          'ringan': 0,
          'berat': 0,
          'belum': 0,
        },
      );

      hasil[kategori]!['total'] =
          hasil[kategori]!['total']! + 1;

      switch (kondisi) {
        case 'Baik':
          hasil[kategori]!['baik'] =
              hasil[kategori]!['baik']! + 1;
          break;
        case 'Rusak Ringan':
          hasil[kategori]!['ringan'] =
              hasil[kategori]!['ringan']! + 1;
          break;
        case 'Rusak Berat':
          hasil[kategori]!['berat'] =
              hasil[kategori]!['berat']! + 1;
          break;
        default:
          hasil[kategori]!['belum'] =
              hasil[kategori]!['belum']! + 1;
      }
    }

    return hasil;
  }

  Future<void> _cetakPdf() async {
    if (_dataBarang.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data inventaris untuk dicetak.'),
        ),
      );
      return;
    }

    setState(() {
      _mencetak = true;
    });

    try {
      final pdf = pw.Document();
      final tanggal = _formatTanggal(DateTime.now());
      final kategori = _hitungKategori();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(32),
          footer: (context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: pw.EdgeInsets.only(top: 12),
              child: pw.Text(
                'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
            );
          },
          build: (context) {
            return [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'SMA IKIP VETERAN III TAMBAKROMO',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'LAPORAN INVENTARIS LABORATORIUM KOMPUTER',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Tanggal laporan: $tanggal',
                      style: pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              _judulPdf('A. RINGKASAN INVENTARIS'),

              _tabelPdf(
                ['Keterangan', 'Jumlah'],
                [
                  ['Total perangkat', '$_total'],
                  ['Kondisi baik', '$_baik'],
                  ['Rusak ringan', '$_rusakRingan'],
                  ['Rusak berat', '$_rusakBerat'],
                  ['Belum diperiksa', '$_belumDiperiksa'],
                ],
              ),

              pw.SizedBox(height: 18),

              _judulPdf('B. REKAPITULASI PER KATEGORI'),

              _tabelPdf(
                [
                  'Kategori',
                  'Total',
                  'Baik',
                  'Rusak Ringan',
                  'Rusak Berat',
                  'Belum',
                ],
                kategori.entries.map((entry) {
                  final item = entry.value;

                  return [
                    _namaKategoriBarang(entry.key),
                    '${item['total']}',
                    '${item['baik']}',
                    '${item['ringan']}',
                    '${item['berat']}',
                    '${item['belum']}',
                  ];
                }).toList(),
              ),

              pw.SizedBox(height: 18),

              _judulPdf('C. DAFTAR INVENTARIS PERANGKAT'),

              _tabelPdf(
                ['No.', 'Kode Barang', 'Kategori', 'Kondisi'],
                _dataBarang.asMap().entries.map((entry) {
                  final item = entry.value;

                  return [
                    '${entry.key + 1}',
                    item['kode'].toString(),
                    _namaKategoriBarang(
                      item['kategori'].toString(),
                    ),
                    item['kondisi'].toString(),
                  ];
                }).toList(),
                lebarKolom: [0.5, 1.4, 1.4, 1.7],
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                'Keterangan: Laporan ini dibuat berdasarkan data inventaris '
                    'yang tersimpan dalam sistem.',
                style: pw.TextStyle(fontSize: 9),
              ),

              pw.SizedBox(height: 35),

              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment:
                pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Column(
                    children: [
                      pw.Text(
                        'Mengetahui,',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        'Kepala Sekolah',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 65),
                      pw.Text(
                        '(....................................)',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text(
                        'Tambakromo, $tanggal',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        'Petugas Laboratorium',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 65),
                      pw.Text(
                        '(....................................)',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();

      await Printing.layoutPdf(
        onLayout: (format) async => bytes,
        name: 'Laporan_Inventaris_Laboratorium.pdf',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _mencetak = false;
        });
      }
    }
  }

  pw.Widget _judulPdf(String judul) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        judul,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _tabelPdf(
      List<String> header,
      List<List<String>> rows, {
        List<double>? lebarKolom,
      }) {
    final semuaBaris = <List<String>>[
      header,
      ...rows,
    ];

    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey500,
        width: 0.5,
      ),
      columnWidths: lebarKolom == null
          ? {
        0: pw.FlexColumnWidth(2),
      }
          : {
        for (int i = 0; i < lebarKolom.length; i++)
          i: pw.FlexColumnWidth(lebarKolom[i]),
      },
      children: semuaBaris.asMap().entries.map((entry) {
        final index = entry.key;
        final row = entry.value;

        return pw.TableRow(
          decoration: index == 0
              ? pw.BoxDecoration(
            color: PdfColors.grey300,
          )
              : null,
          children: row.map((cell) {
            return pw.Padding(
              padding: pw.EdgeInsets.all(5),
              child: pw.Text(
                cell,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: index == 0
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _kartuStatistik(
      String judul,
      int jumlah,
      Color warna,
      IconData ikon,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, color: warna),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$jumlah',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisKategori(
      String kode,
      Map<String, int> data,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _namaKategoriBarang(kode),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${data['total']} unit',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1D4ED8),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategori = _hitungKategori();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      appBar: AppBar(
        title: const Text(
          'Laporan Inventaris',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF102A43),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loading ? null : _ambilData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : RefreshIndicator(
        onRefresh: _ambilData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF102A43),
                    Color(0xFF1D4ED8),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LAPORAN INVENTARIS',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Laboratorium Komputer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'SMA IKIP VETERAN III TAMBAKROMO',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tanggal: ${_formatTanggal(DateTime.now())}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Ringkasan Kondisi Perangkat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: [
                _kartuStatistik(
                  'Total Perangkat',
                  _total,
                  const Color(0xFF2563EB),
                  Icons.devices,
                ),
                _kartuStatistik(
                  'Kondisi Baik',
                  _baik,
                  const Color(0xFF16A34A),
                  Icons.check_circle,
                ),
                _kartuStatistik(
                  'Rusak Ringan',
                  _rusakRingan,
                  const Color(0xFFF59E0B),
                  Icons.warning_amber,
                ),
                _kartuStatistik(
                  'Rusak Berat',
                  _rusakBerat,
                  const Color(0xFFDC2626),
                  Icons.error,
                ),
                _kartuStatistik(
                  'Belum Diperiksa',
                  _belumDiperiksa,
                  const Color(0xFF64748B),
                  Icons.pending_actions,
                ),
              ],
            ),

            const SizedBox(height: 22),

            const Text(
              'Rekapitulasi Kategori',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ...kategori.entries.map(
                  (entry) => _barisKategori(
                entry.key,
                entry.value,
              ),
            ),

            const SizedBox(height: 22),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _mencetak ? null : _cetakPdf,
                icon: _mencetak
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(
                  _mencetak
                      ? 'Menyiapkan PDF...'
                      : 'Cetak / Simpan Laporan PDF',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Laporan dibuat berdasarkan data perangkat '
                  'yang tersimpan di Firestore.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
