import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/fake_repositori_laporan.dart';
import 'package:laposi_poliwangi/models/laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/viewmodels/admin_view_model.dart';
import 'package:laposi_poliwangi/viewmodels/form_laporan_view_model.dart';
import 'package:laposi_poliwangi/viewmodels/mahasiswa_view_model.dart';

void main() {
  test('data kosong: daftar kosong tanpa galat', () async {
    final vm = MahasiswaViewModel(FakeRepositoriLaporan());
    await vm.muat();
    expect(vm.daftar, isEmpty);
    expect(vm.gagal, isFalse);
  });

  test('admin gagal memuat saat server bermasalah', () async {
    final repo = FakeRepositoriLaporan()..galat = const GalatHttp(503);
    final vm = AdminViewModel(repo);
    await vm.muat();
    expect(vm.gagal, isTrue);
  });

  test('validasi menolak isian pendek', () {
    expect(FormLaporanViewModel.validasiJudul('abc'), isNotNull);
    expect(FormLaporanViewModel.validasiDeskripsi('pendek'), isNotNull);
    expect(FormLaporanViewModel.validasiGedung(''), isNotNull);
    expect(AdminViewModel.validasiTanggapan('  '), isNotNull);
    expect(FormLaporanViewModel.validasiJudul('Lampu mati'), isNull);
  });
}
