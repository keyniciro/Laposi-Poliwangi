import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/server_simulasi.dart';
import 'package:laposi_poliwangi/features/auth/gerbang_sesi.dart';
import 'package:laposi_poliwangi/features/auth/sesi_notifier.dart';
import 'package:flutter/material.dart';

import 'palsu.dart';

Widget buka(ServiceAmanPalsu aman, ServerSimulasi server) => MaterialApp(
  home: GerbangSesi(aman: aman, server: server),
);

Future<void> masuk(WidgetTester tester, String nama, String sandi) async {
  await tester.enterText(find.byType(TextField).at(0), nama);
  await tester.enterText(find.byType(TextField).at(1), sandi);
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mahasiswa masuk ke beranda mahasiswa', (tester) async {
    final aman = ServiceAmanPalsu();
    await tester.pumpWidget(buka(aman, ServerSimulasi(jeda: Duration.zero)));
    await tester.pumpAndSettle();
    await masuk(tester, 'mahasiswa', 'latihan');
    expect(find.text('Beranda Mahasiswa'), findsOneWidget);
    expect(find.text('AC ruang kelas tidak dingin'), findsOneWidget);
    expect(aman.isi.containsKey(SesiNotifier.kunciToken), isTrue);
  });

  testWidgets('admin masuk ke beranda admin', (tester) async {
    await tester.pumpWidget(
      buka(ServiceAmanPalsu(), ServerSimulasi(jeda: Duration.zero)),
    );
    await tester.pumpAndSettle();
    await masuk(tester, 'admin', 'latihan');
    expect(find.text('Beranda Admin'), findsOneWidget);
  });

  testWidgets('sandi salah menampilkan pesan umum', (tester) async {
    await tester.pumpWidget(
      buka(ServiceAmanPalsu(), ServerSimulasi(jeda: Duration.zero)),
    );
    await tester.pumpAndSettle();
    await masuk(tester, 'mahasiswa', 'salah');
    expect(find.text('Login gagal. Periksa nama dan sandi.'), findsOneWidget);
    expect(find.text('Beranda Mahasiswa'), findsNothing);
  });

  testWidgets('token basi dibersihkan dan kembali ke form masuk', (tester) async {
    final aman = ServiceAmanPalsu()..isi[SesiNotifier.kunciToken] = 'tkn-basi';
    await tester.pumpWidget(buka(aman, ServerSimulasi(jeda: Duration.zero)));
    await tester.pumpAndSettle();
    expect(find.text(SesiNotifier.pesanSesiBerakhir), findsOneWidget);
    expect(aman.isi, isEmpty);
  });

  testWidgets('keluar menghapus token dan kembali ke form masuk', (tester) async {
    final aman = ServiceAmanPalsu();
    await tester.pumpWidget(buka(aman, ServerSimulasi(jeda: Duration.zero)));
    await tester.pumpAndSettle();
    await masuk(tester, 'mahasiswa', 'latihan');
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Anda sudah keluar.'), findsOneWidget);
    expect(aman.isi, isEmpty);
  });

  testWidgets('sesi dicabut server: permintaan berikutnya memicu 401',
      (tester) async {
    final server = ServerSimulasi(jeda: Duration.zero);
    final aman = ServiceAmanPalsu();
    await tester.pumpWidget(buka(aman, server));
    await tester.pumpAndSettle();
    await masuk(tester, 'mahasiswa', 'latihan');
    // Server mencabut sesi, lalu pengguna membuka ulang aplikasi.
    server.akhiriSemuaSesi();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buka(aman, server));
    await tester.pumpAndSettle();
    expect(find.text(SesiNotifier.pesanSesiBerakhir), findsOneWidget);
    expect(aman.isi, isEmpty);
  });
}
