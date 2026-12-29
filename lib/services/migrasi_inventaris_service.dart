
import 'package:cloud_firestore/cloud_firestore.dart';

class MigrasiInventarisService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<int> migrasiAwal() async {
    final kategoriRef = _db.collection('kategori_barang');
    final barangRef = _db.collection('barang');

    // 1. Data kategori inventaris.
    final kategori = [
      {
        'id': 'PC',
        'nama': 'Komputer PC',
        'jumlah': 20,
        'ikon': 'computer',
        'gambar': '',
      },
      {
        'id': 'SERVER',
        'nama': 'Server',
        'jumlah': 1,
        'ikon': 'dns',
        'gambar': '',
      },
      {
        'id': 'MON',
        'nama': 'Monitor',
        'jumlah': 23,
        'ikon': 'monitor',
        'gambar': '',
      },
      {
        'id': 'KEY',
        'nama': 'Keyboard',
        'jumlah': 21,
        'ikon': 'keyboard',
        'gambar': '',
      },
      {
        'id': 'MOU',
        'nama': 'Mouse',
        'jumlah': 21,
        'ikon': 'mouse',
        'gambar': '',
      },
      {
        'id': 'CAM',
        'nama': 'Webcam',
        'jumlah': 10,
        'ikon': 'camera',
        'gambar': '',
      },
      {
        'id': 'HEADSET',
        'nama': 'Headset',
        'jumlah': 20,
        'ikon': 'headphones',
        'gambar': '',
      },
    ];

    // Membuat kategori tanpa menimpa data yang sudah ada.
    for (final item in kategori) {
      final id = item['id'] as String;
      final doc = await kategoriRef.doc(id).get();

      if (!doc.exists) {
        await kategoriRef.doc(id).set({
          ...item,
          'dibuat_pada': FieldValue.serverTimestamp(),
        });
      }
    }

    final List<Map<String, dynamic>> perangkat = [];

    // Fungsi untuk membuat data setiap unit perangkat.
    void tambah({
      required String prefix,
      required int mulai,
      required int jumlah,
      required String nama,
      required String kategori,
      String status = 'terpasang',
      String? terpasangPada,
      List<String>? perangkatPendukung,
    }) {
      for (int i = mulai; i < mulai + jumlah; i++) {
        final kode = '$prefix-${i.toString().padLeft(3, '0')}';

        perangkat.add({
          'kode': kode,
          'nama': nama,
          'kategori': kategori,
          'kondisi': 'Belum diperiksa',
          'status_penggunaan': status,
          'terpasang_pada': terpasangPada,
          'perangkat_pendukung': perangkatPendukung,
          'dibuat_pada': FieldValue.serverTimestamp(),
        });
      }
    }

    // 2. Membuat 20 komputer client.
    for (int i = 1; i <= 20; i++) {
      final nomor = i.toString().padLeft(3, '0');

      tambah(
        prefix: 'PC',
        mulai: i,
        jumlah: 1,
        nama: 'Komputer PC',
        kategori: 'PC',
        perangkatPendukung: [
          'MON-$nomor',
          'KEY-$nomor',
          'MOU-$nomor',
        ],
      );
    }

    // 3. Membuat 1 server.
    tambah(
      prefix: 'SERVER',
      mulai: 1,
      jumlah: 1,
      nama: 'Server',
      kategori: 'SERVER',
      perangkatPendukung: [
        'MON-021',
        'KEY-021',
        'MOU-021',
      ],
    );

    // 4. Membuat 21 monitor terpasang.
    for (int i = 1; i <= 21; i++) {
      final nomor = i.toString().padLeft(3, '0');

      final pemilik =
      i <= 20 ? 'PC-$nomor' : 'SERVER-001';

      tambah(
        prefix: 'MON',
        mulai: i,
        jumlah: 1,
        nama: 'Monitor',
        kategori: 'MON',
        terpasangPada: pemilik,
      );
    }

    // 5. Membuat 2 monitor cadangan.
    tambah(
      prefix: 'MON',
      mulai: 22,
      jumlah: 2,
      nama: 'Monitor',
      kategori: 'MON',
      status: 'cadangan',
    );

    // 6. Membuat keyboard dan mouse.
    for (int i = 1; i <= 21; i++) {
      final nomor = i.toString().padLeft(3, '0');

      final pemilik =
      i <= 20 ? 'PC-$nomor' : 'SERVER-001';

      tambah(
        prefix: 'KEY',
        mulai: i,
        jumlah: 1,
        nama: 'Keyboard',
        kategori: 'KEY',
        terpasangPada: pemilik,
      );

      tambah(
        prefix: 'MOU',
        mulai: i,
        jumlah: 1,
        nama: 'Mouse',
        kategori: 'MOU',
        terpasangPada: pemilik,
      );
    }

    // 7. Membuat 10 webcam.
    tambah(
      prefix: 'CAM',
      mulai: 1,
      jumlah: 10,
      nama: 'Webcam',
      kategori: 'CAM',
      status: 'terpasang',
    );

    // 8. Membuat 20 headset.
    // Kondisi awal seluruh headset: Belum diperiksa.
    tambah(
      prefix: 'HEADSET',
      mulai: 1,
      jumlah: 20,
      nama: 'Headset',
      kategori: 'HEADSET',
      status: 'terpasang',
    );

    // 9. Periksa ID perangkat yang sudah ada.
    final existing = await barangRef.get();

    final existingIds = existing.docs
        .map((doc) => doc.id)
        .toSet();

    // Hanya memasukkan perangkat yang belum ada.
    final belumAda = perangkat
        .where((item) => !existingIds.contains(item['kode']))
        .toList();

    // 10. Simpan perangkat menggunakan batch.
    for (int i = 0; i < belumAda.length; i += 450) {
      final batch = _db.batch();

      final akhir = (i + 450 < belumAda.length)
          ? i + 450
          : belumAda.length;

      for (final item in belumAda.sublist(i, akhir)) {
        final kode = item['kode'] as String;

        batch.set(barangRef.doc(kode), item);
      }

      await batch.commit();
    }

    return belumAda.length;
  }
}
