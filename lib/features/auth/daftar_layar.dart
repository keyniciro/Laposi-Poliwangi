import 'package:flutter/material.dart';

/// Form pendaftaran akun mahasiswa. Pemanggil ([GerbangSesi]) yang menghubungi
/// server; fungsi [onDaftar] mengembalikan pesan galat, atau null bila berhasil
/// (layar ini ditutup oleh pemanggil setelah berhasil masuk).
class DaftarLayar extends StatefulWidget {
  final Future<String?> Function({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  })
  onDaftar;

  const DaftarLayar({super.key, required this.onDaftar});

  @override
  State<DaftarLayar> createState() => _DaftarLayarState();
}

class _DaftarLayarState extends State<DaftarLayar> {
  final _kunci = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nimNip = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();
  bool _memuat = false;
  String? _pesan;

  @override
  void dispose() {
    _nama.dispose();
    _nimNip.dispose();
    _email.dispose();
    _sandi.dispose();
    _ulang.dispose();
    super.dispose();
  }

  String? _wajib(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  String? _cekEmail(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _cekSandi(String? v) {
    if (v == null || v.isEmpty) return 'Wajib diisi';
    if (v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  String? _cekUlang(String? v) =>
      v != _sandi.text ? 'Kata sandi tidak sama' : null;

  Future<void> _kirim() async {
    if (_memuat || !_kunci.currentState!.validate()) return;
    setState(() {
      _memuat = true;
      _pesan = null;
    });
    final galat = await widget.onDaftar(
      nama: _nama.text.trim(),
      nimNip: _nimNip.text.trim(),
      email: _email.text.trim(),
      sandi: _sandi.text,
    );
    if (!mounted) return;
    setState(() {
      _memuat = false;
      _pesan = galat;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: Form(
        key: _kunci,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Akun baru terdaftar sebagai mahasiswa.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nama,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
              validator: _wajib,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nimNip,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'NIM'),
              validator: _wajib,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: _cekEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sandi,
              obscureText: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Kata sandi (minimal 6 karakter)',
              ),
              validator: _cekSandi,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ulang,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Ulangi kata sandi',
              ),
              validator: _cekUlang,
              onFieldSubmitted: (_) => _kirim(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _memuat ? null : _kirim,
              child: Text(_memuat ? 'Mendaftarkan…' : 'Daftar'),
            ),
            if (_pesan != null) ...[
              const SizedBox(height: 12),
              Text(
                _pesan!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
