import 'package:flutter/material.dart';

import '../../viewmodels/pabrik_view_model.dart';
import '../../models/laporan.dart';
import '../widgets/foto_laporan.dart';
import '../widgets/lencana_status.dart';
import '../../viewmodels/mahasiswa_view_model.dart';

String _tanggal(DateTime d) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}';
}

/// Detail satu laporan milik mahasiswa: isi, tanggapan admin, dan
/// perkembangan statusnya.
class DetailMahasiswa extends StatefulWidget {
  const DetailMahasiswa({
    super.key,
    required this.pabrik,
    required this.laporan,
  });

  final PabrikViewModel pabrik;
  final Laporan laporan;

  @override
  State<DetailMahasiswa> createState() => _DetailMahasiswaState();
}

class _DetailMahasiswaState extends State<DetailMahasiswa> {
  late final DetailMahasiswaViewModel _vm = widget.pabrik.detail(
    widget.laporan,
  );

  @override
  void initState() {
    super.initState();
    _vm.segarkan();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus laporan?'),
        content: const Text('Laporan ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    final ok = await _vm.hapus();
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail laporan'),
        actions: [
          ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => _vm.bisaHapus
                ? IconButton(
                    tooltip: 'Hapus laporan',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _vm.menghapus ? null : _hapus,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final l = _vm.laporan;
          final foto = l.fotoPath;
          final tema = Theme.of(context);
          return Column(
            children: [
              if (_vm.memuat) const LinearProgressIndicator(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (foto != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FotoLaporan(sumber: foto, tinggi: 220),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            l.judul,
                            style: tema.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        LencanaStatus(status: l.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Baris(
                      ikon: Icons.category_outlined,
                      teks: l.kategori.label,
                    ),
                    _Baris(ikon: Icons.place_outlined, teks: l.lokasi),
                    _Baris(ikon: Icons.schedule, teks: _tanggal(l.dibuat)),
                    const Divider(height: 32),
                    Text('Deskripsi', style: tema.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(l.deskripsi),
                    const SizedBox(height: 24),
                    Text('Tanggapan admin', style: tema.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          l.tanggapanAdmin ?? 'Belum ada tanggapan dari admin.',
                          style: l.tanggapanAdmin == null
                              ? TextStyle(color: tema.colorScheme.outline)
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Perkembangan laporan',
                      style: tema.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    _Perkembangan(status: l.status),
                    if (_vm.galatHapus != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _vm.galatHapus!,
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                    ],
                    if (_vm.gagal) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Data terbaru gagal dimuat.',
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                      TextButton(
                        onPressed: _vm.segarkan,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(ikon, size: 18, color: Theme.of(context).colorScheme.outline),
          const SizedBox(width: 8),
          Expanded(child: Text(teks)),
        ],
      ),
    );
  }
}

/// Tahapan diturunkan dari status saat ini (menunggu -> diproses ->
/// selesai/ditolak). Server belum menyimpan riwayat per tahap.
class _Perkembangan extends StatelessWidget {
  const _Perkembangan({required this.status});

  final StatusLaporan status;

  @override
  Widget build(BuildContext context) {
    final ditolak = status == StatusLaporan.ditolak;
    final tahap = switch (status) {
      StatusLaporan.menunggu => 0,
      StatusLaporan.diproses => 1,
      StatusLaporan.selesai || StatusLaporan.ditolak => 2,
    };
    final langkah = [
      'Laporan dikirim',
      'Sedang diproses admin',
      ditolak ? 'Laporan ditolak' : 'Selesai ditindaklanjuti',
    ];
    final pudar = Theme.of(context).colorScheme.outline;
    return Column(
      children: [
        for (var i = 0; i < langkah.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  i <= tahap
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: i > tahap
                      ? pudar
                      : (ditolak && i == 2 ? Colors.red : Colors.green),
                ),
                const SizedBox(width: 12),
                Text(
                  langkah[i],
                  style: TextStyle(
                    fontWeight: i == tahap
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: i > tahap ? pudar : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
