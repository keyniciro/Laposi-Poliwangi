import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/repositori_laporan.dart';
import '../../models/laporan.dart';
import 'foto_laporan.dart';
import 'form_laporan_view_model.dart';

/// Form membuat laporan. Menutup dengan hasil `true` jika laporan terkirim.
class FormLaporan extends StatefulWidget {
  const FormLaporan({super.key, required this.repositori});

  final RepositoriLaporan repositori;

  @override
  State<FormLaporan> createState() => _FormLaporanState();
}

class _FormLaporanState extends State<FormLaporan> {
  final _form = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  final _gedung = TextEditingController();
  final _gedungFokus = FocusNode();
  final _detail = TextEditingController();
  late final FormLaporanViewModel _vm = FormLaporanViewModel(
    widget.repositori,
  );

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    _gedung.dispose();
    _gedungFokus.dispose();
    _detail.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _pilihSumberFoto() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari kamera'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (sumber != null) await _vm.ambilFoto(sumber);
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    final berhasil = await _vm.kirim(
      judul: _judul.text,
      deskripsi: _deskripsi.text,
      gedung: _gedung.text,
      detail: _detail.text,
    );
    if (!mounted) return;
    if (berhasil) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Laporan terkirim.')));
      Navigator.of(context).pop(true);
    } else if (_vm.galat != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_vm.galat!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat laporan')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _judul,
                  decoration: const InputDecoration(
                    labelText: 'Judul laporan',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Judul wajib diisi';
                    if (t.length < 5) return 'Judul minimal 5 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<KategoriLaporan>(
                  initialValue: _vm.kategori,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final k in KategoriLaporan.values)
                      DropdownMenuItem(value: k, child: Text(k.label)),
                  ],
                  onChanged: _vm.setKategori,
                  validator: (v) => v == null ? 'Pilih kategori' : null,
                ),
                const SizedBox(height: 16),
                Text('Lokasi', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Autocomplete<String>(
                  textEditingController: _gedung,
                  focusNode: _gedungFokus,
                  optionsBuilder: (nilai) {
                    final kata = nilai.text.trim().toLowerCase();
                    if (kata.isEmpty) return FormLaporanViewModel.saranLokasi;
                    return FormLaporanViewModel.saranLokasi.where(
                      (s) => s.toLowerCase().contains(kata),
                    );
                  },
                  fieldViewBuilder: (context, kontrol, fokus, kirimIsian) {
                    return TextFormField(
                      controller: kontrol,
                      focusNode: fokus,
                      decoration: const InputDecoration(
                        labelText: 'Gedung / area',
                        hintText: 'Ketik, atau pilih dari saran',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'Gedung / area wajib diisi';
                        if (t.length > 100) return 'Maksimal 100 karakter';
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detail,
                  decoration: const InputDecoration(
                    labelText: 'Ruangan / detail lokasi',
                    hintText: 'Opsional, contoh: R. 204 atau Lt. 2',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v != null && v.trim().length > 100)
                      ? 'Maksimal 100 karakter'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deskripsi,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Deskripsi wajib diisi';
                    if (t.length < 15) return 'Jelaskan minimal 15 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _BagianFoto(
                  fotoPath: _vm.fotoPath,
                  onPilih: _pilihSumberFoto,
                  onHapus: _vm.hapusFoto,
                ),
                if (_vm.galat != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _vm.galat!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _vm.mengirim ? null : _kirim,
                  icon: _vm.mengirim
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(_vm.mengirim ? 'Mengirim...' : 'Kirim laporan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BagianFoto extends StatelessWidget {
  const _BagianFoto({
    required this.fotoPath,
    required this.onPilih,
    required this.onHapus,
  });

  final String? fotoPath;
  final VoidCallback onPilih;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final path = fotoPath;
    if (path == null) {
      return OutlinedButton.icon(
        onPressed: onPilih,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Tambah foto bukti (opsional)'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      );
    }
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: FotoLaporan(sumber: path, tinggi: 200),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: onPilih,
                icon: const Icon(Icons.edit),
                tooltip: 'Ganti foto',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: onHapus,
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus foto',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
