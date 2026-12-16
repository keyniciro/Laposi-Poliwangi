import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/repositori_laporan.dart';
import 'package:laposi_poliwangi/data/datasources/server_simulasi.dart';
import 'package:laposi_poliwangi/data/datasources/service_laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/main.dart';
import 'package:laposi_poliwangi/viewmodels/mahasiswa_view_model.dart';
import 'package:laposi_poliwangi/models/laporan.dart';

import '../palsu.dart';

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
  group('ServerSimulasi.hapus', () {
    late ServerSimulasi server;
    setUp(() => server = ServerSimulasi(jeda: Duration.zero));

    Future<ServiceLaporan> layanan(String nama) async {
      final t = (await server.login(nama, 'latihan'))['token'] as String;
      return ServiceLaporanSimulasi(server, token: t);
    }

    test('pemilik menghapus laporan berstatus menunggu', () async {
      final budi = await layanan('mahasiswa');
      await budi.hapus('L001');
      expect(await kodeGalat(() => budi.detail('L001')), 404);
    });

    test('laporan yang sudah diproses tidak boleh dihapus (403)', () async {
      final budi = await layanan('mahasiswa');
      expect(await kodeGalat(() => budi.hapus('L002')), 403);
      expect((await budi.detail('L002'))['id'], 'L002');
    });

    test('laporan milik orang lain tidak boleh dihapus (403)', () async {
      final budi = await layanan('mahasiswa');
      expect(await kodeGalat(() => budi.hapus('L004')), 403);
    });

    test('admin tidak boleh menghapus (403)', () async {
      final admin = await layanan('admin');
      expect(await kodeGalat(() => admin.hapus('L001')), 403);
    });

    test('id tidak ada menghasilkan 404', () async {
      final budi = await layanan('mahasiswa');
      expect(await kodeGalat(() => budi.hapus('L999')), 404);
    });
  });

  group('DetailMahasiswaViewModel.hapus', () {
    test('menghapus laporan menunggu lewat repositori', () async {
      final repo = RepositoriDaftarPalsu([
        _lap('A', 'Satu', StatusLaporan.menunggu, KategoriLaporan.rusak),
      ]);
      final vm = DetailMahasiswaViewModel(repo, repo.data.first);
      expect(vm.bisaHapus, isTrue);
      expect(await vm.hapus(), isTrue);
      expect(repo.data, isEmpty);
    });

    test(
      'laporan diproses: tidak bisa dihapus dan repositori tidak dipanggil',
      () async {
        final repo = RepositoriDaftarPalsu([
          _lap('A', 'Satu', StatusLaporan.diproses, KategoriLaporan.rusak),
        ]);
        final vm = DetailMahasiswaViewModel(repo, repo.data.first);
        expect(vm.bisaHapus, isFalse);
        expect(await vm.hapus(), isFalse);
        expect(repo.data, hasLength(1));
      },
    );

    test('403 dari server menjadi pesan galat', () async {
      final repo = RepositoriDaftarPalsu([
        _lap('A', 'Satu', StatusLaporan.menunggu, KategoriLaporan.rusak),
      ])..lempar = const GalatHttp(403);
      final vm = DetailMahasiswaViewModel(repo, repo.data.first);
      expect(await vm.hapus(), isFalse);
      expect(vm.galatHapus, isNotNull);
      expect(vm.menghapus, isFalse);
    });

    test('401 tidak menampilkan pesan (ditangani GerbangSesi)', () async {
      final repo = RepositoriDaftarPalsu([
        _lap('A', 'Satu', StatusLaporan.menunggu, KategoriLaporan.rusak),
      ])..lempar = const GalatHttp(401);
      final vm = DetailMahasiswaViewModel(repo, repo.data.first);
      expect(await vm.hapus(), isFalse);
      expect(vm.galatHapus, isNull);
    });
  });

  group('Widget: hapus laporan', () {
    Widget buka(ServerSimulasi server) =>
        AplikasiLapor(aman: ServiceAmanPalsu(), server: server);

    Future<void> masukBudi(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).at(0), 'mahasiswa');
      await tester.enterText(find.byType(TextField).at(1), 'latihan');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
    }

    testWidgets('laporan menunggu bisa dihapus dan hilang dari daftar', (
      tester,
    ) async {
      await tester.pumpWidget(buka(ServerSimulasi(jeda: Duration.zero)));
      await tester.pumpAndSettle();
      await masukBudi(tester);

      await tester.tap(find.text('AC ruang kelas tidak dingin'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus laporan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Beranda Mahasiswa'), findsOneWidget);
      expect(find.text('AC ruang kelas tidak dingin'), findsNothing);
      expect(find.text('Kursi laboratorium patah'), findsOneWidget);
    });

    testWidgets('laporan diproses tidak punya tombol hapus', (tester) async {
      await tester.pumpWidget(buka(ServerSimulasi(jeda: Duration.zero)));
      await tester.pumpAndSettle();
      await masukBudi(tester);

      await tester.tap(find.text('Kursi laboratorium patah'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hapus laporan'), findsNothing);
    });
  });
}
