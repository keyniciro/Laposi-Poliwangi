import 'package:flutter/material.dart';

import '../../models/pengguna.dart';
import '../../viewmodels/sesi_view_model.dart';
import 'beranda_admin.dart';
import 'beranda_mahasiswa.dart';
import 'daftar_layar.dart';
import 'masuk_layar.dart';

/// Memilih layar dari state sesi: pemulihan, form masuk, atau beranda.
class GerbangSesi extends StatefulWidget {
  const GerbangSesi({super.key, required this.buatSesi});

  final SesiViewModel Function() buatSesi;

  @override
  State<GerbangSesi> createState() => _GerbangSesiState();
}

class _GerbangSesiState extends State<GerbangSesi> {
  late final SesiViewModel _sesi = widget.buatSesi();
  final _nama = TextEditingController();
  final _sandi = TextEditingController();
  bool _pernahAktif = false;

  @override
  void initState() {
    super.initState();
    _sesi.addListener(_pantau);
    _sesi.pulihkan();
  }

  // Keluar atau 401: tutup layar yang masih terbuka di atas beranda.
  void _pantau() {
    if (_pernahAktif && !_sesi.aktif && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      _sandi.clear();
    }
    _pernahAktif = _sesi.aktif;
  }

  @override
  void dispose() {
    _sesi.dispose();
    _nama.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    await _sesi.masuk(_nama.text.trim(), _sandi.text);
    if (mounted && _sesi.aktif) _sandi.clear();
  }

  Future<void> _bukaDaftar() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => DaftarLayar(onDaftar: _daftar)),
  );

  Future<String?> _daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  }) async {
    final galat = await _sesi.daftar(
      nama: nama,
      nimNip: nimNip,
      email: email,
      sandi: sandi,
    );
    if (galat == null && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
    return galat;
  }

  Widget _beranda(Pengguna p) {
    void keluar() => _sesi.akhiri('Anda sudah keluar.');
    return switch (p.peran) {
      Peran.mahasiswa => BerandaMahasiswa(
        pengguna: p,
        pabrik: _sesi.pabrik,
        onKeluar: keluar,
      ),
      Peran.admin => BerandaAdmin(
        pengguna: p,
        pabrik: _sesi.pabrik,
        onKeluar: keluar,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sesi,
      builder: (context, _) {
        if (_sesi.memulihkan) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final pengguna = _sesi.pengguna;
        if (pengguna != null && _sesi.aktif) {
          return _beranda(pengguna);
        }
        return MasukLayar(
          nama: _nama,
          sandi: _sandi,
          memuat: _sesi.memuat,
          pesan: _sesi.pesan,
          onMasuk: _masuk,
          onDaftar: _sesi.bisaDaftar ? _bukaDaftar : null,
        );
      },
    );
  }
}
