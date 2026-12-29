
import 'package:flutter/material.dart';
import '../services/migrasi_inventaris_service.dart';

class MigrasiPage extends StatefulWidget {
  const MigrasiPage({super.key});

  @override
  State<MigrasiPage> createState() => _MigrasiPageState();
}

class _MigrasiPageState extends State<MigrasiPage> {
  bool sedangMigrasi = false;
  String pesan = 'Siap menjalankan migrasi inventaris.';

  Future<void> jalankanMigrasi() async {
    setState(() {
      sedangMigrasi = true;
      pesan = 'Sedang memasukkan data ke Firestore...';
    });

    try {
      final jumlah =
      await MigrasiInventarisService().migrasiAwal();

      if (!mounted) return;

      setState(() {
        pesan = 'Migrasi selesai. $jumlah perangkat baru ditambahkan.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        pesan = 'Migrasi gagal: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          sedangMigrasi = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Migrasi Inventaris'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2,
                  size: 64, color: Colors.blue),
              const SizedBox(height: 20),
              Text(
                pesan,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: sedangMigrasi ? null : jalankanMigrasi,
                child: sedangMigrasi
                    ? const CircularProgressIndicator()
                    : const Text('Jalankan Migrasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
