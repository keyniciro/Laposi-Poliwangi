import 'package:flutter/foundation.dart';

import '../data/repositories/repositori_laporan.dart';
import '../models/tipe_data.dart';
import '../models/laporan.dart';

/// State daftar "Laporan Saya".
class MahasiswaViewModel extends ChangeNotifier {
  MahasiswaViewModel(this._repo);

  final RepositoriLaporan _repo;
  List<Laporan> daftar = const [];
  bool memuat = false;
  bool gagal = false;
  bool _ditutup = false;

  Future<void> muat() async {
    if (memuat) return;
    memuat = true;
    gagal = false;
    _kabari();
    try {
      daftar = await _repo.ambilMilikSaya();
    } catch (_) {
      gagal = true;
    } finally {
      memuat = false;
      _kabari();
    }
  }

  // Sesi bisa berakhir (401) saat permintaan masih berjalan, dan layar
  // sudah ditutup oleh GerbangSesi.
  void _kabari() {
    if (!_ditutup) notifyListeners();
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}

/// State halaman detail: menyegarkan laporan agar tanggapan terbaru dari
/// admin ikut tampil.
class DetailMahasiswaViewModel extends ChangeNotifier {
  DetailMahasiswaViewModel(this._repo, this.laporan);

  final RepositoriLaporan _repo;
  Laporan laporan;
  bool memuat = false;
  bool gagal = false;
  bool menghapus = false;
  String? galatHapus;
  bool _ditutup = false;

  /// Hanya laporan yang masih menunggu boleh dihapus pemiliknya.
  bool get bisaHapus => laporan.status == StatusLaporan.menunggu;

  /// Mengembalikan true jika laporan terhapus.
  Future<bool> hapus() async {
    if (menghapus || !bisaHapus) return false;
    menghapus = true;
    galatHapus = null;
    _kabari();
    try {
      await _repo.hapus(laporan.id);
      return true;
    } on GalatHttp catch (e) {
      galatHapus = switch (e.kode) {
        401 => null,
        403 => 'Laporan yang sudah diproses tidak bisa dihapus.',
        404 => 'Laporan sudah tidak ada.',
        _ => 'Gagal menghapus laporan. Coba lagi.',
      };
      return false;
    } catch (_) {
      galatHapus = 'Gagal menghapus laporan. Coba lagi.';
      return false;
    } finally {
      menghapus = false;
      _kabari();
    }
  }

  Future<void> segarkan() async {
    if (memuat) return;
    memuat = true;
    gagal = false;
    _kabari();
    try {
      laporan = await _repo.ambilDetail(laporan.id);
    } catch (_) {
      gagal = true;
    } finally {
      memuat = false;
      _kabari();
    }
  }

  void _kabari() {
    if (!_ditutup) notifyListeners();
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
