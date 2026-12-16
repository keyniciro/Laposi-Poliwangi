import 'package:flutter/foundation.dart';

import '../data/repositories/repositori_laporan.dart';
import '../models/laporan.dart';

/// State bersama untuk dashboard, daftar, dan detail admin.
class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._repo);

  final RepositoriLaporan _repo;
  List<Laporan> _semua = const [];
  bool _ditutup = false;
  bool memuat = false;
  bool gagal = false;
  bool mengirim = false;

  String _kata = '';
  StatusLaporan? filterStatus;
  KategoriLaporan? filterKategori;
  bool terlamaDulu = false;

  int get total => _semua.length;
  int jumlahStatus(StatusLaporan s) =>
      _semua.where((l) => l.status == s).length;
  int jumlahKategori(KategoriLaporan k) =>
      _semua.where((l) => l.kategori == k).length;
  Laporan cari(String id) => _semua.firstWhere((l) => l.id == id);

  /// Hasil pencarian, filter, dan urutan.
  List<Laporan> get tampil {
    final kata = _kata.trim().toLowerCase();
    final hasil = _semua.where((l) {
      return (filterStatus == null || l.status == filterStatus) &&
          (filterKategori == null || l.kategori == filterKategori) &&
          '${l.judul} ${l.lokasi} ${l.pelaporNama}'.toLowerCase().contains(
            kata,
          );
    }).toList();
    hasil.sort(
      (a, b) => terlamaDulu
          ? a.dibuat.compareTo(b.dibuat)
          : b.dibuat.compareTo(a.dibuat),
    );
    return hasil;
  }

  static String? validasiTanggapan(String? v) =>
      v == null || v.trim().isEmpty ? 'Tanggapan wajib diisi.' : null;

  void saring({
    required StatusLaporan? status,
    required KategoriLaporan? kategori,
  }) {
    filterStatus = status;
    filterKategori = kategori;
    _kabari();
  }

  void cariKata(String kata) {
    _kata = kata;
    _kabari();
  }

  void balikUrutan() {
    terlamaDulu = !terlamaDulu;
    _kabari();
  }

  Future<void> muat() async {
    if (memuat) return;
    memuat = true;
    gagal = false;
    _kabari();
    try {
      _semua = await _repo.ambilSemua();
    } catch (_) {
      gagal = true;
    } finally {
      memuat = false;
      _kabari();
    }
  }

  /// Mengembalikan true jika tanggapan tersimpan.
  Future<bool> tanggapi(
    String id,
    StatusLaporan status,
    String tanggapan,
  ) async {
    if (mengirim) return false;
    mengirim = true;
    _kabari();
    try {
      final baru = await _repo.tanggapi(
        id,
        status: status,
        tanggapan: tanggapan,
      );
      _semua = [for (final l in _semua) l.id == id ? baru : l];
      return true;
    } catch (_) {
      return false;
    } finally {
      mengirim = false;
      _kabari();
    }
  }

  // Sesi bisa berakhir (401) saat permintaan masih berjalan.
  void _kabari() {
    if (!_ditutup) notifyListeners();
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
