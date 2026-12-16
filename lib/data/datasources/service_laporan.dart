import 'server_simulasi.dart';
import '../../models/tipe_data.dart';

/// Service laporan: data mentah, tanpa state, tidak mengenal `Laporan`.
abstract interface class ServiceLaporan {
  Future<List<BarisMentah>> daftarMilik();
  Future<List<BarisMentah>> daftarSemua();
  Future<BarisMentah> detail(String id);
  Future<BarisMentah> kirim(BarisMentah isi);
  Future<BarisMentah> tanggapi(String id, BarisMentah isi);
  Future<void> hapus(String id);
}

/// Pengganti sementara. Nanti: ServiceLaporanApi (modul 13) dengan kontrak sama.
class ServiceLaporanSimulasi implements ServiceLaporan {
  final ServerSimulasi _server;
  final String token;

  /// Dipanggil sekali per jawaban 401, di SATU tempat ini, agar semua layar
  /// (mahasiswa maupun admin) diperlakukan sama (modul 14.4).
  final void Function()? sesiDitolak;

  ServiceLaporanSimulasi(this._server, {required this.token, this.sesiDitolak});

  Future<T> _lindungi<T>(Future<T> Function() aksi) async {
    try {
      return await aksi();
    } on GalatHttp catch (e) {
      if (e.kode == 401) sesiDitolak?.call();
      rethrow;
    }
  }

  @override
  Future<List<BarisMentah>> daftarMilik() =>
      _lindungi(() => _server.daftarMilik(token));

  @override
  Future<List<BarisMentah>> daftarSemua() =>
      _lindungi(() => _server.daftarSemua(token));

  @override
  Future<BarisMentah> detail(String id) =>
      _lindungi(() => _server.detail(token, id));

  @override
  Future<BarisMentah> kirim(BarisMentah isi) =>
      _lindungi(() => _server.kirim(token, isi));

  @override
  Future<BarisMentah> tanggapi(String id, BarisMentah isi) =>
      _lindungi(() => _server.tanggapi(token, id, isi));

  @override
  Future<void> hapus(String id) => _lindungi(() => _server.hapus(token, id));
}
