import '../models/laporan.dart';
import 'service_laporan.dart';
import 'tipe_data.dart';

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

class RepositoriLaporanImpl implements RepositoriLaporan {
  final ServiceLaporan _service;

  RepositoriLaporanImpl(this._service);

  @override
  Future<List<Laporan>> ambilMilikSaya() async =>
      [for (final b in await _service.daftarMilik()) _petakan(b)];

  @override
  Future<List<Laporan>> ambilSemua() async =>
      [for (final b in await _service.daftarSemua()) _petakan(b)];

  @override
  Future<Laporan> ambilDetail(String id) async =>
      _petakan(await _service.detail(id));

  @override
  Future<Laporan> buat(LaporanBaru data) async => _petakan(
    await _service.kirim({
      'judul': data.judul,
      'deskripsi': data.deskripsi,
      'kategori': data.kategori.name,
      'lokasi': data.lokasi,
      'fotoPath': data.fotoPath,
    }),
  );

  @override
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  }) async => _petakan(
    await _service.tanggapi(id, {'status': status.name, 'tanggapan': tanggapan}),
  );

  @override
  Future<void> hapus(String id) => _service.hapus(id);

  static Laporan _petakan(BarisMentah b) => Laporan(
    id: b['id'] as String,
    judul: b['judul'] as String,
    deskripsi: b['deskripsi'] as String,
    kategori: KategoriLaporan.values.byName(b['kategori'] as String),
    lokasi: b['lokasi'] as String,
    fotoPath: b['fotoPath'] as String?,
    status: StatusLaporan.values.byName(b['status'] as String),
    tanggapanAdmin: b['tanggapanAdmin'] as String?,
    pelaporId: b['pelaporId'] as String,
    pelaporNama: b['pelaporNama'] as String,
    dibuat: DateTime.parse(b['dibuat'] as String),
  );
}
