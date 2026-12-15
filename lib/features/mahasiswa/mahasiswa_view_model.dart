import 'package:flutter/foundation.dart';

import '../../data/repositori_laporan.dart';
import '../../models/laporan.dart';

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
  bool _ditutup = false;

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
