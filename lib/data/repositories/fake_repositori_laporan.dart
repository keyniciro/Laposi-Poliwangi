import '../../models/laporan.dart';
import '../../models/tipe_data.dart';
import 'repositori_laporan.dart';

/// Data palsu di memori agar ViewModel dan View bisa dikerjakan dan diuji
/// tanpa server. Isi [galat] untuk mensimulasikan kegagalan.
class FakeRepositoriLaporan implements RepositoriLaporan {
  FakeRepositoriLaporan([List<Laporan> awal = const []]) : data = List.of(awal);

  final List<Laporan> data;
  GalatHttp? galat;

  void _cek() {
    if (galat != null) throw galat!;
  }

  @override
  Future<List<Laporan>> ambilMilikSaya() async {
    _cek();
    return List.of(data);
  }

  @override
  Future<List<Laporan>> ambilSemua() => ambilMilikSaya();

  @override
  Future<Laporan> ambilDetail(String id) async {
    _cek();
    return data.firstWhere((l) => l.id == id);
  }

  @override
  Future<Laporan> buat(LaporanBaru d) async {
    _cek();
    final baru = Laporan.fromMap({
      ...d.toMap(),
      'id': 'F${data.length + 1}',
      'status': 'menunggu',
      'pelaporId': 'u1',
      'pelaporNama': 'Fake',
      'dibuat': DateTime.now().toIso8601String(),
    });
    data.add(baru);
    return baru;
  }

  @override
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  }) async {
    _cek();
    final i = data.indexWhere((l) => l.id == id);
    return data[i] = data[i].copyWith(
      status: status,
      tanggapanAdmin: tanggapan,
    );
  }

  @override
  Future<void> hapus(String id) async {
    _cek();
    data.removeWhere((l) => l.id == id);
  }
}
