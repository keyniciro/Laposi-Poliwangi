import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/repositori_laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/viewmodels/admin_view_model.dart';
import 'package:laposi_poliwangi/viewmodels/mahasiswa_view_model.dart';
import 'package:laposi_poliwangi/models/laporan.dart';

Laporan _lap(
  String id,
  String judul,
  StatusLaporan status,
  KategoriLaporan kategori, {
  String lokasi = 'Aula',
  int hari = 0,
}) => Laporan(
  id: id,
  judul: judul,
  deskripsi: 'desk',
  kategori: kategori,
  lokasi: lokasi,
  status: status,
  pelaporId: 'u1',
  pelaporNama: 'Budi',
  dibuat: DateTime(2026, 12, 10).subtract(Duration(days: hari)),
);

/// Fake repositori dengan daftar dalam memori.
class RepositoriDaftarPalsu implements RepositoriLaporan {
  RepositoriDaftarPalsu(this.data);

  final List<Laporan> data;
  GalatHttp? lempar;

  void _cek() {
    if (lempar != null) throw lempar!;
  }

  @override
  Future<List<Laporan>> ambilMilikSaya() async {
    _cek();
    return List.of(data);
  }

  @override
  Future<List<Laporan>> ambilSemua() async {
    _cek();
    return List.of(data);
  }

  @override
  Future<Laporan> ambilDetail(String id) async {
    _cek();
    return data.firstWhere((l) => l.id == id);
  }

  @override
  Future<Laporan> buat(LaporanBaru d) => throw UnimplementedError();

  @override
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  }) async {
    _cek();
    final i = data.indexWhere((l) => l.id == id);
    data[i] = data[i].copyWith(status: status, tanggapanAdmin: tanggapan);
    return data[i];
  }

  @override
  Future<void> hapus(String id) async {
    _cek();
    data.removeWhere((l) => l.id == id);
  }
}

void main() {
  group('MahasiswaViewModel', () {
    test('muat mengisi daftar', () async {
      final repo = RepositoriDaftarPalsu([
        _lap('A', 'Satu', StatusLaporan.menunggu, KategoriLaporan.rusak),
      ]);
      final vm = MahasiswaViewModel(repo);
      await vm.muat();
      expect(vm.daftar, hasLength(1));
      expect(vm.gagal, isFalse);
      expect(vm.memuat, isFalse);
    });

    test('galat jaringan menandai gagal', () async {
      final repo = RepositoriDaftarPalsu([])..lempar = const GalatHttp(503);
      final vm = MahasiswaViewModel(repo);
      await vm.muat();
      expect(vm.gagal, isTrue);
      expect(vm.daftar, isEmpty);
    });
  });

  group('AdminViewModel: pencarian dan filter', () {
    late AdminViewModel vm;

    setUp(() async {
      vm = AdminViewModel(
        RepositoriDaftarPalsu([
          _lap(
            'A',
            'AC mati',
            StatusLaporan.menunggu,
            KategoriLaporan.rusak,
            lokasi: 'Gedung GKT',
            hari: 1,
          ),
          _lap(
            'B',
            'Kursi patah',
            StatusLaporan.diproses,
            KategoriLaporan.dirusak,
            lokasi: 'Lab',
            hari: 2,
          ),
          _lap(
            'C',
            'Proyektor disalahgunakan',
            StatusLaporan.selesai,
            KategoriLaporan.disalahgunakan,
            lokasi: 'Aula',
            hari: 3,
          ),
        ]),
      );
      await vm.muat();
    });

    test('tanpa filter menampilkan semua, terbaru dulu', () {
      expect(vm.tampil.map((l) => l.id), ['A', 'B', 'C']);
      expect(vm.total, 3);
    });

    test('pencarian kata kunci tidak peka huruf besar', () {
      vm.cariKata('kursi');
      expect(vm.tampil.map((l) => l.id), ['B']);
    });

    test('pencarian juga mencocokkan lokasi', () {
      vm.cariKata('gkt');
      expect(vm.tampil.map((l) => l.id), ['A']);
    });

    test('filter status', () {
      vm.saring(status: StatusLaporan.selesai, kategori: null);
      expect(vm.tampil.map((l) => l.id), ['C']);
    });

    test('filter kategori digabung dengan kata kunci', () {
      vm.saring(status: null, kategori: KategoriLaporan.rusak);
      vm.cariKata('kursi');
      expect(vm.tampil, isEmpty);
    });

    test('balikUrutan menampilkan terlama dulu', () {
      vm.balikUrutan();
      expect(vm.tampil.map((l) => l.id), ['C', 'B', 'A']);
    });

    test('tanggapi memperbarui status laporan', () async {
      final ok = await vm.tanggapi('A', StatusLaporan.selesai, 'Beres');
      expect(ok, isTrue);
      expect(vm.cari('A').status == StatusLaporan.selesai, isTrue);
      expect(vm.jumlahStatus(StatusLaporan.selesai), 2);
    });
  });
}
