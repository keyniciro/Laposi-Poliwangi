import '../../models/laporan.dart';

/// KONTRAK yang dipakai Bagian B (mahasiswa) dan Bagian C (admin).
/// Jangan diubah tanpa kesepakatan bertiga.
///
/// Galat yang mungkin: GalatHttp(401) sesi berakhir (sudah ditangani
/// GerbangSesi, layar cukup menampilkan pesan umum), 403 tidak berhak,
/// 404 tidak ada, 422 isian tidak valid.
abstract interface class RepositoriLaporan {
  /// Laporan milik pengguna yang sedang masuk, terbaru dulu (mahasiswa).
  Future<List<Laporan>> ambilMilikSaya();

  /// Semua laporan, terbaru dulu. Hanya admin, selain itu 403.
  Future<List<Laporan>> ambilSemua();

  Future<Laporan> ambilDetail(String id);

  /// Membuat laporan berstatus menunggu. Hanya mahasiswa.
  Future<Laporan> buat(LaporanBaru data);

  /// Admin menanggapi dan mengubah status (diproses/selesai/ditolak).
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  });

  /// Mahasiswa menghapus laporannya sendiri yang masih berstatus menunggu.
  /// Galat: 403 bukan miliknya atau sudah diproses, 404 tidak ada.
  Future<void> hapus(String id);
}
