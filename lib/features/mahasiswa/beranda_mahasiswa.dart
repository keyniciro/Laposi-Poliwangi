import 'package:flutter/material.dart';

import '../../data/repositori_laporan.dart';
import '../../models/laporan.dart';
import '../../models/pengguna.dart';

/// PLACEHOLDER Bagian A. Bagian B menimpa isi berkas ini (daftar "Laporan
/// Saya", tombol buat laporan, detail). Tanda tangan konstruktor JANGAN
/// diubah: GerbangSesi memanggilnya persis seperti ini.
class BerandaMahasiswa extends StatefulWidget {
  final Pengguna pengguna;
  final RepositoriLaporan repositori;
  final VoidCallback onKeluar;

  const BerandaMahasiswa({
    super.key,
    required this.pengguna,
    required this.repositori,
    required this.onKeluar,
  });

  @override
  State<BerandaMahasiswa> createState() => _BerandaMahasiswaState();
}

class _BerandaMahasiswaState extends State<BerandaMahasiswa> {
  late final Future<List<Laporan>> _muat = widget.repositori.ambilMilikSaya();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Mahasiswa'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: widget.onKeluar,
          ),
        ],
      ),
      body: FutureBuilder<List<Laporan>>(
        future: _muat,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Laporan tidak dapat dimuat.'));
          }
          final data = snap.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              ListTile(title: Text('Halo, ${widget.pengguna.nama}')),
              for (final l in data)
                ListTile(
                  title: Text(l.judul),
                  subtitle: Text('${l.kategori.label} · ${l.status.label}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
