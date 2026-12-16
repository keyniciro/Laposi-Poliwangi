import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/repositori_laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/viewmodels/form_laporan_view_model.dart';
import 'package:laposi_poliwangi/models/laporan.dart';

/// Fake repositori: mencatat isian terakhir, bisa dibuat melempar galat.
class RepositoriPalsu implements RepositoriLaporan {
  LaporanBaru? terakhir;
  GalatHttp? lempar;
  String? dihapus;

  static final contoh = Laporan(
    id: 'L1',
    judul: 'J',
    deskripsi: 'D',
    kategori: KategoriLaporan.rusak,
    lokasi: 'Aula',
    status: StatusLaporan.menunggu,
    pelaporId: 'u1',
    pelaporNama: 'Tes',
    dibuat: DateTime(2026, 12, 1),
  );

  @override
  Future<List<Laporan>> ambilMilikSaya() async => [contoh];
  @override
  Future<List<Laporan>> ambilSemua() async => [contoh];
  @override
  Future<Laporan> ambilDetail(String id) async => contoh;
  @override
  Future<Laporan> buat(LaporanBaru data) async {
    if (lempar != null) throw lempar!;
    terakhir = data;
    return contoh;
  }

  @override
  Future<Laporan> tanggapi(
    String id, {
    required StatusLaporan status,
    required String tanggapan,
  }) async => contoh;

  @override
  Future<void> hapus(String id) async {
    if (lempar != null) throw lempar!;
    dihapus = id;
  }
}

void main() {
  test('kirim menggabungkan gedung dan detail menjadi satu lokasi', () async {
    final repo = RepositoriPalsu();
    final vm = FormLaporanViewModel(repo)..setKategori(KategoriLaporan.rusak);
    final ok = await vm.kirim(
      judul: '  Pintu macet ',
      deskripsi: 'Pintu lab macet sejak kemarin.',
      gedung: 'Gedung GKT',
      detail: 'R. 204',
    );
    expect(ok, isTrue);
    expect(repo.terakhir!.judul, 'Pintu macet');
    expect(repo.terakhir!.lokasi, 'Gedung GKT, R. 204');
    expect(repo.terakhir!.kategori == KategoriLaporan.rusak, isTrue);
  });

  test('tanpa detail, lokasi hanya nama gedung', () async {
    final repo = RepositoriPalsu();
    final vm = FormLaporanViewModel(repo)..setKategori(KategoriLaporan.dirusak);
    await vm.kirim(
      judul: 'Kursi patah',
      deskripsi: 'Kursi kantin patah.',
      gedung: 'Kantin',
    );
    expect(repo.terakhir!.lokasi, 'Kantin');
  });

  test('tanpa kategori, laporan tidak dikirim', () async {
    final repo = RepositoriPalsu();
    final vm = FormLaporanViewModel(repo);
    final ok = await vm.kirim(
      judul: 'Judul',
      deskripsi: 'Deskripsi',
      gedung: 'Aula',
    );
    expect(ok, isFalse);
    expect(repo.terakhir, isNull);
    expect(vm.galat, isNotNull);
  });

  test('isian ditolak server (422) menampilkan pesan galat', () async {
    final repo = RepositoriPalsu()..lempar = const GalatHttp(422);
    final vm = FormLaporanViewModel(repo)..setKategori(KategoriLaporan.rusak);
    final ok = await vm.kirim(
      judul: 'Judul',
      deskripsi: 'Deskripsi',
      gedung: 'Aula',
    );
    expect(ok, isFalse);
    expect(vm.galat, isNotNull);
    expect(vm.mengirim, isFalse);
  });

  test('sesi berakhir (401) tidak menampilkan pesan galat di form', () async {
    final repo = RepositoriPalsu()..lempar = const GalatHttp(401);
    final vm = FormLaporanViewModel(repo)..setKategori(KategoriLaporan.rusak);
    final ok = await vm.kirim(
      judul: 'Judul',
      deskripsi: 'Deskripsi',
      gedung: 'Aula',
    );
    expect(ok, isFalse);
    expect(vm.galat, isNull);
  });
}
