import 'package:flutter/material.dart';

import '../../models/laporan.dart';
import 'admin_view_model.dart';

class DetailLaporanAdmin extends StatefulWidget {
  const DetailLaporanAdmin({super.key, required this.vm, required this.id});

  final AdminViewModel vm;
  final String id;

  @override
  State<DetailLaporanAdmin> createState() => _DetailLaporanAdminState();
}

class _DetailLaporanAdminState extends State<DetailLaporanAdmin> {
  final _form = GlobalKey<FormState>();
  final _tanggapan = TextEditingController();
  StatusLaporan _status = StatusLaporan.diproses;

  @override
  void dispose() {
    _tanggapan.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    final berhasil = await widget.vm.tanggapi(
      widget.id,
      _status,
      _tanggapan.text.trim(),
    );
    if (!mounted) return;
    if (berhasil) _tanggapan.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          berhasil ? 'Tanggapan tersimpan.' : 'Tanggapan gagal disimpan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail laporan')),
      body: ListenableBuilder(
        listenable: widget.vm,
        builder: (context, _) {
          final l = widget.vm.cari(widget.id);
          final tgl = l.dibuat;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.judul, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Status: ${l.status.label}'),
              Text('Kategori: ${l.kategori.label}'),
              Text('Lokasi: ${l.lokasi}'),
              Text('Pelapor: ${l.pelaporNama}'),
              Text('Tanggal: ${tgl.day}/${tgl.month}/${tgl.year}'),
              const SizedBox(height: 16),
              Text(l.deskripsi),
              const SizedBox(height: 16),
              Text('Tanggapan: ${l.tanggapanAdmin ?? 'Belum ada'}'),
              const Divider(height: 32),
              if (l.status.tertutup)
                const Text('Laporan sudah ditutup.')
              else
                _formTanggapan(),
            ],
          );
        },
      ),
    );
  }

  Widget _formTanggapan() {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final s in const [
                StatusLaporan.diproses,
                StatusLaporan.selesai,
                StatusLaporan.ditolak,
              ])
                ChoiceChip(
                  label: Text(s.label),
                  selected: _status == s,
                  onSelected: (_) => setState(() => _status = s),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _tanggapan,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Tanggapan'),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Tanggapan wajib diisi.'
                : null,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: widget.vm.mengirim ? null : _kirim,
            child: Text(
              widget.vm.mengirim ? 'Menyimpan…' : 'Simpan tanggapan',
            ),
          ),
        ],
      ),
    );
  }
}
