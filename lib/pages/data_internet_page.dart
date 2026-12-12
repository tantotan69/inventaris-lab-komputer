
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Halaman DataInternetPage digunakan untuk menampilkan
// data produk yang diambil langsung dari internet melalui API.
class DataInternetPage extends StatefulWidget {
  const DataInternetPage({super.key});

  @override
  State<DataInternetPage> createState() => _DataInternetPageState();
}

class _DataInternetPageState extends State<DataInternetPage> {

  // Variabel ini menampung proses pengambilan data dari API.
  // Future digunakan karena proses internet membutuhkan waktu.
  late Future<List<dynamic>> futureProduk;

  @override
  void initState() {
    super.initState();

    // Memanggil fungsi ambilDataProduk ketika halaman pertama kali dibuka.
    // Hasil prosesnya disimpan ke dalam variabel futureProduk.
    futureProduk = ambilDataProduk();
  }

  // Fungsi untuk mengambil daftar produk dari API DummyJSON.
  // async memungkinkan fungsi menjalankan proses asynchronous.
  Future<List<dynamic>> ambilDataProduk() async {

    // Menentukan alamat API yang menyediakan data produk dalam format JSON.
    final url = Uri.parse('https://dummyjson.com/products');

    // Mengirim permintaan HTTP GET ke alamat API.
    // await digunakan agar program menunggu sampai server memberikan respons.
    final response = await http.get(url);

    // Memeriksa kode status HTTP dari server.
    // Status 200 berarti permintaan berhasil diproses.
    if (response.statusCode == 200) {

      // Mengubah teks JSON dari server menjadi struktur data Dart.
      final data = jsonDecode(response.body);

      // API DummyJSON membungkus daftar produk di dalam properti 'products'.
      // Data tersebut dikembalikan agar dapat ditampilkan oleh halaman.
      return data['products'];

    } else {

      // Jika server memberikan status selain 200,
      // fungsi menghasilkan error agar bisa ditangani FutureBuilder.
      throw Exception('Gagal mengambil data dari internet');
    }
  }

  // Fungsi untuk mengambil ulang data ketika tombol refresh ditekan.
  void muatUlang() {
    setState(() {

      // Memanggil kembali API dan memperbarui proses Future.
      futureProduk = ambilDataProduk();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // AppBar menampilkan judul halaman dan tombol refresh.
      appBar: AppBar(
        title: const Text('Data dari Internet'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            // Memanggil fungsi muatUlang ketika tombol ditekan.
            onPressed: muatUlang,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang data',
          ),
        ],
      ),

      // FutureBuilder digunakan untuk mengelola tampilan
      // berdasarkan keadaan proses pengambilan data dari internet.
      body: FutureBuilder<List<dynamic>>(
        future: futureProduk,

        builder: (context, snapshot) {

          // Jika data masih dalam proses pengambilan,
          // tampilkan animasi loading.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Jika terjadi kesalahan ketika mengambil data,
          // tampilkan pesan error dan tombol untuk mencoba kembali.
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.red,
                  ),

                  const SizedBox(height: 10),

                  Text('Terjadi kesalahan: ${snapshot.error}'),

                  ElevatedButton(
                    onPressed: muatUlang,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          // Mengambil daftar produk dari hasil Future yang berhasil.
          // Jika tidak ada data, gunakan daftar kosong.
          final produk = snapshot.data ?? [];

          // ListView.builder menampilkan data produk satu per satu.
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: produk.length,

            itemBuilder: (context, index) {

              // Mengambil satu produk berdasarkan posisi index.
              final barang = produk[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),

                child: ListTile(

                  // Menampilkan gambar produk dari URL yang diberikan API.
                  leading: Image.network(
                    barang['thumbnail'],
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,

                    // Jika gambar gagal dimuat, tampilkan ikon pengganti.
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.image_not_supported);
                    },
                  ),

                  // Menampilkan nama produk.
                  title: Text(
                    barang['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // Menampilkan kategori, harga, dan stok produk.
                  subtitle: Text(
                    'Kategori: ${barang['category']}\n'
                        'Harga: \$${barang['price']}\n'
                        'Stok: ${barang['stock']}',
                  ),

                  // Memberi ruang yang cukup untuk informasi produk.
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
