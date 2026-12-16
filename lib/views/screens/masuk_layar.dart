import 'package:flutter/material.dart';

/// Form masuk. Controller dimiliki pemanggil agar nama tetap terisi
/// setelah pengguna keluar.
class MasukLayar extends StatelessWidget {
  final TextEditingController nama;
  final TextEditingController sandi;
  final bool memuat;
  final String? pesan;
  final VoidCallback onMasuk;

  /// Kalau diisi, form menampilkan tombol "Daftar" (mode API sungguhan).
  /// Kalau null (server simulasi), tampilan sama seperti sebelumnya.
  final VoidCallback? onDaftar;

  const MasukLayar({
    super.key,
    required this.nama,
    required this.sandi,
    required this.memuat,
    required this.pesan,
    required this.onMasuk,
    this.onDaftar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapor Fasilitas Kampus')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Laporkan fasilitas kampus yang rusak, dirusak, atau disalahgunakan.',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: nama,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: onDaftar != null
                  ? 'NIM / NIP atau email'
                  : 'Nama pengguna',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: sandi,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Kata sandi'),
            onSubmitted: (_) {
              if (!memuat) onMasuk();
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: memuat ? null : onMasuk,
            child: Text(memuat ? 'Memeriksa…' : 'Masuk'),
          ),
          if (pesan != null) ...[
            const SizedBox(height: 12),
            Text(
              pesan!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (onDaftar != null)
            TextButton(
              onPressed: memuat ? null : onDaftar,
              child: const Text('Belum punya akun? Daftar'),
            )
          else ...[
            const SizedBox(height: 24),
            const Text(
              'Akun latihan: mahasiswa / sari / admin. Sandi: latihan',
            ),
          ],
        ],
      ),
    );
  }
}
