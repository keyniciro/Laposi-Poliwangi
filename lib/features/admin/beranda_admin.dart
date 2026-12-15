import 'package:flutter/material.dart';

import '../../data/repositori_laporan.dart';
import '../../models/laporan.dart';
import '../../models/pengguna.dart';
import 'admin_view_model.dart';
import 'detail_laporan_admin.dart';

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
  late final AdminViewModel _vm = AdminViewModel(widget.repositori);
  final _pencarian = TextEditingController();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _vm.muat();
  }

  @override
  void dispose() {
    _vm.dispose();
    _pencarian.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Admin'),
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
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (_vm.memuat) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_vm.gagal) {
            return Center(
              child: FilledButton(
                onPressed: _vm.muat,
                child: const Text('Gagal memuat. Coba lagi'),
              ),
            );
          }
          return _tab == 0 ? _ringkasan() : _daftar();
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Ringkasan',
          ),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Laporan'),
        ],
      ),
    );
  }

  void _lihat({StatusLaporan? status, KategoriLaporan? kategori}) {
    _pencarian.clear();
    _vm.cariKata('');
    _vm.saring(status: status, kategori: kategori);
    setState(() => _tab = 1);
  }

  Widget _ringkasan() {
    final judul = Theme.of(context).textTheme.titleMedium;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Halo, ${widget.pengguna.nama}', style: judul),
        Text('${_vm.total} laporan masuk'),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, batas) {
            final kolom = batas.maxWidth >= 600 ? 4 : 2;
            final lebar = (batas.maxWidth - (kolom - 1) * 8) / kolom;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in StatusLaporan.values)
                  SizedBox(
                    width: lebar,
                    child: Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(
                          '${_vm.jumlahStatus(s)}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        subtitle: Text(s.label),
                        onTap: () => _lihat(status: s),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Text('Per kategori', style: judul),
        for (final k in KategoriLaporan.values)
          ListTile(
            title: Text(k.label),
            trailing: Text('${_vm.jumlahKategori(k)}'),
            onTap: () => _lihat(kategori: k),
          ),
      ],
    );
  }

  Widget _daftar() {
    final data = _vm.tampil;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _pencarian,
          onChanged: _vm.cariKata,
          decoration: const InputDecoration(
            labelText: 'Cari judul, lokasi, atau pelapor',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final s in StatusLaporan.values)
              FilterChip(
                label: Text(s.label),
                selected: _vm.filterStatus == s,
                onSelected: (pilih) => _vm.saring(
                  status: pilih ? s : null,
                  kategori: _vm.filterKategori,
                ),
              ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final k in KategoriLaporan.values)
              FilterChip(
                label: Text(k.label),
                selected: _vm.filterKategori == k,
                onSelected: (pilih) => _vm.saring(
                  status: _vm.filterStatus,
                  kategori: pilih ? k : null,
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.swap_vert),
            label: Text(
              _vm.terlamaDulu ? 'Terlama dulu' : 'Terbaru dulu',
            ),
            onPressed: _vm.balikUrutan,
          ),
        ),
        if (data.isEmpty)
          const Center(child: Text('Tidak ada laporan yang cocok.')),
        for (final l in data)
          Card(
            child: ListTile(
              title: Text(l.judul),
              subtitle: Text('${l.pelaporNama}, ${l.lokasi}'),
              trailing: Text(l.status.label),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DetailLaporanAdmin(vm: _vm, id: l.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
