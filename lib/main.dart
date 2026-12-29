
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rive/rive.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'providers/barang_provider.dart';

/// Fungsi utama aplikasi.
Future<void> main() async {
  // Memastikan layanan Flutter siap.
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi library Rive.
  await RiveNative.init();

  // Inisialisasi Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi format tanggal bahasa Indonesia.
  await initializeDateFormatting('id_ID', null);

  // Menjalankan aplikasi dengan Provider.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => BarangProvider(),
        ),
      ],
      child: const InventarisApp(),
    ),
  );
}

/// Widget utama aplikasi Inventaris Lab Komputer.
class InventarisApp extends StatelessWidget {
  const InventarisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventaris Lab Komputer',

      // Halaman pertama aplikasi.
      home: const LoginPage(),
    );
  }
}
