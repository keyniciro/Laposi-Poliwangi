import '../../models/laporan.dart';
import '../datasources/service_laporan.dart';
import 'repositori_laporan.dart';

class RepositoriLaporanImpl implements RepositoriLaporan {
  final ServiceLaporan _service;

  RepositoriLaporanImpl(this._service);

  @override
  Future<List<Laporan>> ambilMilikSaya() async => [
    for (final b in await _service.daftarMilik()) Laporan.fromMap(b),
  ];

  @override
  Future<List<Laporan>> ambilSemua() async => [
    for (final b in await _service.daftarSemua()) Laporan.fromMap(b),
  ];

  @override
  Future<Laporan> ambilDetail(String id) async =>
      Laporan.fromMap(await _service.detail(id));

  @override
  Future<Laporan> buat(LaporanBaru data) async =>
      Laporan.fromMap(await _service.kirim(data.toMap()));

  @override
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  }) async => Laporan.fromMap(
    await _service.tanggapi(id, {
      'status': status.name,
      'tanggapan': tanggapan,
    }),
  );

  @override
  Future<void> hapus(String id) => _service.hapus(id);
}
