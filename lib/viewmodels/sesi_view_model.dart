import 'package:flutter/foundation.dart';

import '../data/repositories/repositori_auth.dart';
import '../data/datasources/service_aman.dart';
import '../models/tipe_data.dart';
import '../models/pengguna.dart';
import '../data/repositories/repositori_laporan.dart';
import 'pabrik_view_model.dart';

/// State sesi: memulihkan, belum masuk, memeriksa, atau sudah masuk.
/// Token disimpan di [ServiceAman]; siapa pemilik token dan perannya
/// diputuskan server lewat `profil`, bukan dibaca dari penyimpanan lokal.
class SesiViewModel extends ChangeNotifier {
  static const kunciToken = 'token_sesi';
  static const pesanSesiBerakhir =
      'Sesi berakhir (401). Silakan masuk kembali.';

  final RepositoriAuth _auth;
  final ServiceAman _aman;

  bool _ditutup = false;
  bool _memulihkan = true;
  bool _memuat = false;
  String? _token;
  Pengguna? _pengguna;
  String? _pesan;

  SesiViewModel(
    this._auth,
    this._aman, {
    this.buatRepoLaporan,
    this.bisaDaftar = false,
  });

  final RepositoriLaporan Function(String token, void Function() sesiDitolak)?
  buatRepoLaporan;
  final bool bisaDaftar;
  String? _tokenPabrik;
  PabrikViewModel? _pabrik;

  /// Satu pabrik per token, agar layar tidak menerima instance baru terus.
  PabrikViewModel get pabrik {
    if (_tokenPabrik != _token) {
      _tokenPabrik = _token;
      _pabrik = PabrikViewModel(
        buatRepoLaporan!(_token!, () => akhiri(pesanSesiBerakhir)),
      );
    }
    return _pabrik!;
  }

  static String? validasiWajib(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  static String? validasiEmail(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? validasiSandi(String? v) {
    if (v == null || v.isEmpty) return 'Wajib diisi';
    if (v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  /// Mengembalikan pesan galat, atau null bila berhasil (langsung masuk).
  Future<String?> daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  }) async {
    try {
      await _auth.daftar(
        nama: nama,
        nimNip: nimNip,
        email: email,
        sandi: sandi,
      );
    } on GalatHttp catch (e) {
      return switch (e.kode) {
        409 => 'NIM atau email sudah terdaftar.',
        422 =>
          'Isian tidak valid. Periksa email dan sandi (minimal 6 karakter).',
        _ => 'Server tidak dapat dihubungi. Coba lagi.',
      };
    } catch (_) {
      return 'Server tidak dapat dihubungi. Coba lagi.';
    }
    await masuk(nimNip, sandi);
    return null;
  }

  bool get memulihkan => _memulihkan;
  bool get memuat => _memuat;
  String? get token => _token;
  Pengguna? get pengguna => _pengguna;
  String? get pesan => _pesan;
  bool get aktif => _token != null && _pengguna != null;

  /// Dipanggil sekali saat aplikasi dibuka. Token tersimpan divalidasi ke
  /// server: 401 membersihkan token, gangguan lain membiarkannya.
  Future<void> pulihkan() async {
    try {
      final tersimpan = await _aman.baca(kunciToken);
      if (tersimpan != null) {
        final pengguna = await _auth.profil(tersimpan);
        if (_ditutup) return;
        _token = tersimpan;
        _pengguna = pengguna;
      }
    } on GalatHttp catch (e) {
      if (e.kode == 401) {
        await _hapusToken();
        if (!_ditutup) _pesan = pesanSesiBerakhir;
      } else if (!_ditutup) {
        _pesan = 'Server tidak dapat dihubungi. Silakan masuk kembali.';
      }
    } catch (_) {
      if (!_ditutup) _pesan = 'Sesi tidak dapat dipulihkan. Silakan masuk.';
    } finally {
      if (!_ditutup) {
        _memulihkan = false;
        notifyListeners();
      }
    }
  }

  Future<void> masuk(String nama, String sandi) async {
    if (_memuat) return;
    _memuat = true;
    _pesan = null;
    notifyListeners();
    try {
      final sesi = await _auth.masuk(nama, sandi);
      if (_ditutup) return;
      _token = sesi.token;
      _pengguna = sesi.pengguna;
      await _aman.tulis(kunciToken, sesi.token);
    } catch (_) {
      // Pesan umum: tidak membocorkan apakah nama atau sandi yang salah.
      if (!_ditutup && _token == null) {
        _pesan = 'Login gagal. Periksa nama dan sandi.';
      }
    } finally {
      if (!_ditutup) {
        _memuat = false;
        notifyListeners();
      }
    }
  }

  /// Satu jalur untuk tombol Keluar dan jawaban 401.
  Future<void> akhiri(String pesan) async {
    if (_ditutup || _token == null) return;
    final token = _token!;
    _token = null;
    _pengguna = null;
    _pesan = pesan;
    notifyListeners();
    try {
      await _auth.keluar(token);
    } catch (_) {
      // Token lokal sudah dibuang; pencabutan di server dicoba sekali saja.
    }
    await _hapusToken();
  }

  Future<void> _hapusToken() async {
    try {
      await _aman.hapus(kunciToken);
    } catch (_) {
      // Jika gagal, token tetap di perangkat; server tetap pemutus akhirnya.
    }
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
