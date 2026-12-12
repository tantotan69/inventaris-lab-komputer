
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rive/rive.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'providers/barang_provider.dart';

/// Fungsi utama yang dijalankan pertama kali ketika aplikasi dibuka.
/// Melakukan inisialisasi Flutter, Rive, Firebase, dan Provider.
Future<void> main() async {
  // Memastikan seluruh layanan Flutter siap sebelum proses inisialisasi.
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi library Rive untuk menjalankan animasi pada aplikasi.
  await RiveNative.init();

  // Menghubungkan aplikasi dengan Firebase sesuai platform yang digunakan.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Mendaftarkan BarangProvider agar dapat digunakan oleh seluruh widget
  // di dalam aplikasi untuk mengambil dan mengelola data inventaris.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BarangProvider(),
        ),
      ],
      child: const InventarisApp(),
    ),
  );
}

/// Widget utama yang mengatur konfigurasi dan tampilan aplikasi.
class InventarisApp extends StatelessWidget {
  const InventarisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventaris Lab Komputer',

      // Menjadikan halaman login sebagai halaman pertama aplikasi.
      home: const LoginPage(),
    );
  }
}
