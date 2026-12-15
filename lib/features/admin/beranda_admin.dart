import 'package:flutter/material.dart';

import '../../data/repositori_laporan.dart';
import '../../models/laporan.dart';
import '../../models/pengguna.dart';

/// PLACEHOLDER Bagian A. Bagian C menimpa isi berkas ini (dashboard, daftar
/// semua laporan, tanggapan, ubah status). Tanda tangan konstruktor JANGAN
/// diubah: GerbangSesi memanggilnya persis seperti ini.
class BerandaAdmin extends StatefulWidget {
  final Pengguna pengguna;
  final RepositoriLaporan repositori;
  final VoidCallback onKeluar;

  const BerandaAdmin({
    super.key,
    required this.pengguna,
    required this.repositori,
    required this.onKeluar,
  });

  @override
  State<BerandaAdmin> createState() => _BerandaAdminState();
}

class _BerandaAdminState extends State<BerandaAdmin> {
  late final Future<List<Laporan>> _muat = widget.repositori.ambilSemua();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Admin'),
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
                  subtitle: Text(
                    '${l.pelaporNama} · ${l.kategori.label} · ${l.status.label}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
