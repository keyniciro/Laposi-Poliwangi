import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../data/repositories/repositori_laporan.dart';
import '../models/tipe_data.dart';
import '../models/laporan.dart';

/// State form "Buat laporan".
class FormLaporanViewModel extends ChangeNotifier {
  FormLaporanViewModel(this._repo);

  /// Saran saat mengetik lokasi. Mahasiswa tetap boleh mengetik lokasi lain.
  static const saranLokasi = [
    'Gedung GKT',
    'Gedung Prata',
    'Gedung GLT',
    'Kantin',
    'Area Parkir',
    'Lab',
    'Aula',
    'Perpustakaan',
    'Sekretariat',
    'Lapangan',
    'Mushola',
  ];

  final RepositoriLaporan _repo;
  final ImagePicker _picker = ImagePicker();

  KategoriLaporan? kategori;
  String? fotoPath;
  bool mengirim = false;
  String? galat;
  bool _ditutup = false;

  /// Gabungan gedung dan detail, contoh: "Gedung GKT, R. 204".
  static String susunLokasi(String gedung, String detail) {
    final g = gedung.trim();
    final d = detail.trim();
    return d.isEmpty ? g : '$g, $d';
  }

  static String? validasiJudul(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Judul wajib diisi';
    if (t.length < 5) return 'Judul minimal 5 karakter';
    return null;
  }

  static String? validasiGedung(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Gedung / area wajib diisi';
    return validasiDetail(t);
  }

  static String? validasiDetail(String? v) =>
      (v?.trim().length ?? 0) > 100 ? 'Maksimal 100 karakter' : null;

  static String? validasiDeskripsi(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Deskripsi wajib diisi';
    if (t.length < 15) return 'Jelaskan minimal 15 karakter';
    return null;
  }

  void setKategori(KategoriLaporan? nilai) {
    kategori = nilai;
    _kabari();
  }

  Future<void> ambilFoto(ImageSource sumber) async {
    try {
      final berkas = await _picker.pickImage(
        source: sumber,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (berkas != null) {
        fotoPath = berkas.path;
        galat = null;
        _kabari();
      }
    } catch (_) {
      galat = 'Tidak bisa mengakses kamera atau galeri. Periksa izin aplikasi.';
      _kabari();
    }
  }

  void hapusFoto() {
    fotoPath = null;
    _kabari();
  }

  /// Mengembalikan true jika laporan berhasil dikirim.
  Future<bool> kirim({
    required String judul,
    required String deskripsi,
    required String gedung,
    String detail = '',
  }) async {
    final k = kategori;
    if (k == null) {
      galat = 'Pilih kategori terlebih dahulu.';
      _kabari();
      return false;
    }
    if (mengirim) return false;
    mengirim = true;
    galat = null;
    _kabari();
    try {
      await _repo.buat(
        LaporanBaru(
          judul: judul.trim(),
          deskripsi: deskripsi.trim(),
          kategori: k,
          lokasi: susunLokasi(gedung, detail),
          fotoPath: fotoPath,
        ),
      );
      return true;
    } on GalatHttp catch (e) {
      // 401 sudah ditangani GerbangSesi (kembali ke form masuk).
      galat = switch (e.kode) {
        401 => null,
        403 => 'Akun ini tidak berhak membuat laporan.',
        422 => 'Isian tidak valid. Periksa kembali.',
        _ => 'Gagal mengirim laporan. Coba lagi.',
      };
      return false;
    } catch (_) {
      galat = 'Gagal mengirim laporan. Coba lagi.';
      return false;
    } finally {
      mengirim = false;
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
