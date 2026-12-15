import 'package:flutter/material.dart';

import '../../data/repositori_laporan.dart';
import '../../models/pengguna.dart';
import 'detail_mahasiswa.dart';
import 'form_laporan.dart';
import 'lencana_status.dart';
import 'mahasiswa_view_model.dart';

/// Bagian B. Daftar "Laporan Saya", tombol buat laporan, dan detail.
/// Tanda tangan konstruktor sama dengan yang dipanggil GerbangSesi.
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
  late final MahasiswaViewModel _vm = MahasiswaViewModel(widget.repositori);

  @override
  void initState() {
    super.initState();
    _vm.muat();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _buatBaru() async {
    final terkirim = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormLaporan(repositori: widget.repositori),
      ),
    );
    if (terkirim == true) _vm.muat();
  }

  Future<void> _buka(int indeks) async {
    final terhapus = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DetailMahasiswa(
          repositori: widget.repositori,
          laporan: _vm.daftar[indeks],
        ),
      ),
    );
    if (terhapus == true) _vm.muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Mahasiswa'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _vm.muat,
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: widget.onKeluar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _buatBaru,
        icon: const Icon(Icons.add),
        label: const Text('Buat laporan'),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (_vm.memuat && _vm.daftar.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_vm.gagal && _vm.daftar.isEmpty) {
            return Center(
              child: FilledButton(
                onPressed: _vm.muat,
                child: const Text('Gagal memuat. Coba lagi'),
              ),
            );
          }
          final data = _vm.daftar;
          return RefreshIndicator(
            onRefresh: _vm.muat,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text(
                  'Halo, ${widget.pengguna.nama}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('${data.length} laporan Anda'),
                const SizedBox(height: 12),
                if (data.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(
                      child: Text(
                        'Belum ada laporan.\nKetuk "Buat laporan" untuk mulai.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                for (var i = 0; i < data.length; i++)
                  Card(
                    child: ListTile(
                      onTap: () => _buka(i),
                      title: Text(
                        data[i].judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${data[i].kategori.label} · ${data[i].lokasi}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: LencanaStatus(status: data[i].status),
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
