import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/datasources/server_simulasi.dart';
import 'package:laposi_poliwangi/data/datasources/service_auth.dart';
import 'package:laposi_poliwangi/viewmodels/sesi_view_model.dart';
import 'package:laposi_poliwangi/models/pengguna.dart';

import 'package:laposi_poliwangi/data/repositories/repositori_auth_impl.dart';

import '../palsu.dart';

({SesiViewModel sesi, ServiceAmanPalsu aman, ServerSimulasi server}) rakit() {
  final server = ServerSimulasi(jeda: Duration.zero);
  final aman = ServiceAmanPalsu();
  final sesi = SesiViewModel(
    RepositoriAuthImpl(ServiceAuthSimulasi(server)),
    aman,
  );
  addTearDown(sesi.dispose);
  return (sesi: sesi, aman: aman, server: server);
}

void main() {
  test(
    'masuk benar: sesi aktif, peran terbaca, token di penyimpanan aman',
    () async {
      final r = rakit();
      await r.sesi.pulihkan();
      await r.sesi.masuk('mahasiswa', 'latihan');
      expect(r.sesi.aktif, isTrue);
      expect(r.sesi.pengguna!.peran == Peran.mahasiswa, isTrue);
      expect(r.aman.isi[SesiViewModel.kunciToken], r.sesi.token);
    },
  );

  test('masuk sebagai admin membawa peran admin', () async {
    final r = rakit();
    await r.sesi.masuk('admin', 'latihan');
    expect(r.sesi.pengguna!.peran == Peran.admin, isTrue);
  });

  test('masuk salah: pesan umum dan tidak ada token tersimpan', () async {
    final r = rakit();
    await r.sesi.masuk('mahasiswa', 'salah');
    expect(r.sesi.aktif, isFalse);
    expect(r.sesi.pesan, 'Login gagal. Periksa nama dan sandi.');
    expect(r.aman.isi, isEmpty);
    expect(r.sesi.memuat, isFalse);
  });

  test(
    'token tersimpan yang berlaku memulihkan sesi beserta perannya',
    () async {
      final r = rakit();
      final token =
          (await r.server.login('admin', 'latihan'))['token'] as String;
      r.aman.isi[SesiViewModel.kunciToken] = token;
      await r.sesi.pulihkan();
      expect(r.sesi.memulihkan, isFalse);
      expect(r.sesi.aktif, isTrue);
      expect(r.sesi.pengguna!.peran == Peran.admin, isTrue);
    },
  );

  test('token kedaluwarsa: dibersihkan dan pesan 401 tampil', () async {
    final r = rakit();
    r.aman.isi[SesiViewModel.kunciToken] = 'tkn-basi';
    await r.sesi.pulihkan();
    expect(r.sesi.aktif, isFalse);
    expect(r.sesi.pesan, SesiViewModel.pesanSesiBerakhir);
    expect(r.aman.isi, isEmpty);
  });

  test('akhiri: token lokal dan token server dicabut', () async {
    final r = rakit();
    await r.sesi.masuk('mahasiswa', 'latihan');
    final token = r.sesi.token!;
    await r.sesi.akhiri('Anda sudah keluar.');
    expect(r.sesi.aktif, isFalse);
    expect(r.sesi.pesan, 'Anda sudah keluar.');
    expect(r.aman.isi, isEmpty);
    expect(await kodeGalat(() => r.server.profil(token)), 401);
  });

  test('akhiri dua kali tidak menimpa pesan pertama', () async {
    final r = rakit();
    await r.sesi.masuk('mahasiswa', 'latihan');
    await r.sesi.akhiri(SesiViewModel.pesanSesiBerakhir);
    await r.sesi.akhiri('Anda sudah keluar.');
    expect(r.sesi.pesan, SesiViewModel.pesanSesiBerakhir);
  });
}
