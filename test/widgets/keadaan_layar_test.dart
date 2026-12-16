import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/fake_repositori_laporan.dart';
import 'package:laposi_poliwangi/models/pengguna.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/viewmodels/pabrik_view_model.dart';
import 'package:laposi_poliwangi/views/screens/beranda_mahasiswa.dart';

Widget buka(FakeRepositoriLaporan repo) => MaterialApp(
  home: BerandaMahasiswa(
    pengguna: const Pengguna(id: 'u1', nama: 'Uji', peran: Peran.mahasiswa),
    pabrik: PabrikViewModel(repo),
    onKeluar: () {},
  ),
);

void main() {
  testWidgets('menampilkan keadaan kosong', (tester) async {
    await tester.pumpWidget(buka(FakeRepositoriLaporan()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada laporan.'), findsOneWidget);
  });

  testWidgets('menampilkan keadaan galat', (tester) async {
    final repo = FakeRepositoriLaporan()..galat = const GalatHttp(503);
    await tester.pumpWidget(buka(repo));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat. Coba lagi'), findsOneWidget);
  });
}
