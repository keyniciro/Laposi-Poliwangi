import 'package:flutter/material.dart';

import '../../data/klien_api.dart';
import '../../data/repositori_auth.dart';
import '../../data/repositori_laporan.dart';
import '../../data/server_simulasi.dart';
import '../../data/service_aman.dart';
import '../../data/service_auth.dart';
import '../../data/service_auth_api.dart';
import '../../data/service_laporan.dart';
import '../../data/service_laporan_api.dart';
import '../../data/tipe_data.dart';
import '../../models/pengguna.dart';
import '../admin/beranda_admin.dart';
import '../mahasiswa/beranda_mahasiswa.dart';
import 'daftar_layar.dart';
import 'masuk_layar.dart';
import 'sesi_notifier.dart';

/// Memilih layar dari state sesi: pemulihan, form masuk, atau beranda sesuai
/// peran. Satu-satunya tempat yang merakit Service dan Repository; parameter
/// opsional ada agar pengujian dapat menyuntikkan fake.
///
/// Tanpa [server] (aplikasi sungguhan) data diambil dari API + MySQL. Dengan
/// [server] yang disuntikkan (pengujian) dipakai server simulasi.
class GerbangSesi extends StatefulWidget {
  final ServiceAman? aman;
  final ServerSimulasi? server;

  const GerbangSesi({super.key, this.aman, this.server});

  @override
  State<GerbangSesi> createState() => _GerbangSesiState();
}

class _GerbangSesiState extends State<GerbangSesi> {
  late final bool _pakaiApi = widget.server == null;
  late final KlienApi _klien = KlienApi();
  late final ServiceAuthApi _authApi = ServiceAuthApi(_klien);
  late final ServerSimulasi _server = widget.server ?? ServerSimulasi();
  late final ServiceAuth _serviceAuth =
      _pakaiApi ? _authApi : ServiceAuthSimulasi(_server);
  late final SesiNotifier _sesi = SesiNotifier(
    RepositoriAuth(_serviceAuth),
    widget.aman ?? const ServiceAmanPlatform(),
  );
  final _nama = TextEditingController();
  final _sandi = TextEditingController();

  // Repositori dibuat sekali per token agar layar B/C tidak menerima
  // instance baru setiap kali gerbang dibangun ulang.
  String? _tokenRepo;
  RepositoriLaporan? _repo;

  @override
  void initState() {
    super.initState();
    _sesi.pulihkan();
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

  // Jalur tunggal untuk Keluar dan 401. Layar yang sedang di-push (form,
  // detail) ditutup dulu; kalau tidak, ia tetap tampil di atas form masuk.
  void _akhiri(String pesan) {
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    _sandi.clear();
    _tokenRepo = null;
    _repo = null;
    _sesi.akhiri(pesan);
  }

  Future<void> _bukaDaftar() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => DaftarLayar(onDaftar: _daftar)),
  );

  /// Mengembalikan pesan galat, atau null bila berhasil (lalu langsung masuk).
  Future<String?> _daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  }) async {
    try {
      await _authApi.daftar(
        nama: nama,
        nimNip: nimNip,
        email: email,
        sandi: sandi,
      );
    } on GalatHttp catch (e) {
      return switch (e.kode) {
        409 => 'NIM atau email sudah terdaftar.',
        422 => 'Isian tidak valid. Periksa email dan sandi (minimal 6 karakter).',
        _ => 'Server tidak dapat dihubungi. Coba lagi.',
      };
    } catch (_) {
      return 'Server tidak dapat dihubungi. Coba lagi.';
    }
    await _sesi.masuk(nimNip, sandi);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    return null;
  }

  RepositoriLaporan _repositori(String token) {
    if (_tokenRepo != token) {
      _tokenRepo = token;
      void sesiDitolak() => _akhiri(SesiNotifier.pesanSesiBerakhir);
      final ServiceLaporan service = _pakaiApi
          ? ServiceLaporanApi(_klien, token: token, sesiDitolak: sesiDitolak)
          : ServiceLaporanSimulasi(
              _server,
              token: token,
              sesiDitolak: sesiDitolak,
            );
      _repo = RepositoriLaporanImpl(service);
    }
    return _repo!;
  }

  Widget _beranda(Pengguna p, RepositoriLaporan repo) {
    void keluar() => _akhiri('Anda sudah keluar.');
    return switch (p.peran) {
      Peran.mahasiswa => BerandaMahasiswa(
        pengguna: p,
        repositori: repo,
        onKeluar: keluar,
      ),
      Peran.admin => BerandaAdmin(
        pengguna: p,
        repositori: repo,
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
        final token = _sesi.token;
        if (pengguna != null && token != null) {
          return _beranda(pengguna, _repositori(token));
        }
        return MasukLayar(
          nama: _nama,
          sandi: _sandi,
          memuat: _sesi.memuat,
          pesan: _sesi.pesan,
          onMasuk: _masuk,
          onDaftar: _pakaiApi ? _bukaDaftar : null,
        );
      },
    );
  }
}
