import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/datasources/server_simulasi.dart';

import '../palsu.dart';

Future<String> masukSebagai(ServerSimulasi s, String nama) async =>
    (await s.login(nama, 'latihan'))['token'] as String;

void main() {
  late ServerSimulasi server;
  setUp(() => server = ServerSimulasi(jeda: Duration.zero));

  test('login dengan sandi salah ditolak 401', () async {
    expect(await kodeGalat(() => server.login('mahasiswa', 'salah')), 401);
    expect(await kodeGalat(() => server.login('tidakada', 'latihan')), 401);
  });

  test('token tidak dikenal ditolak 401', () async {
    expect(await kodeGalat(() => server.profil('tkn-palsu')), 401);
    expect(await kodeGalat(() => server.daftarMilik('tkn-palsu')), 401);
  });

  test('mahasiswa hanya melihat laporan miliknya', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    final milik = await server.daftarMilik(t);
    expect(milik.length, 2);
    expect(milik.every((l) => l['pelaporId'] == 'u1'), isTrue);
  });

  test('mahasiswa tidak boleh daftar semua (403)', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    expect(await kodeGalat(() => server.daftarSemua(t)), 403);
  });

  test('mahasiswa tidak boleh membuka laporan orang lain (403)', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    expect(await kodeGalat(() => server.detail(t, 'L003')), 403);
    expect(await kodeGalat(() => server.detail(t, 'L001')), null);
    expect(await kodeGalat(() => server.detail(t, 'L999')), 404);
  });

  test('admin boleh melihat semua laporan', () async {
    final t = await masukSebagai(server, 'admin');
    expect((await server.daftarSemua(t)).length, 4);
  });

  test('kirim: pelapor diambil dari token, status menunggu', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    final baru = await server.kirim(t, {
      'judul': '  Lampu mati ',
      'deskripsi': 'Lampu koridor mati.',
      'kategori': 'rusak',
      'lokasi': 'Gedung C',
      'pelaporId': 'u2', // upaya memalsukan pelapor, harus diabaikan
    });
    expect(baru['pelaporId'], 'u1');
    expect(baru['status'], 'menunggu');
    expect(baru['judul'], 'Lampu mati');
    expect((await server.daftarMilik(t)).length, 3);
  });

  test('kirim dengan isian kosong atau kategori asing ditolak 422', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    final sah = {
      'judul': 'a',
      'deskripsi': 'b',
      'kategori': 'rusak',
      'lokasi': 'c',
    };
    expect(await kodeGalat(() => server.kirim(t, {...sah, 'judul': ' '})), 422);
    expect(
      await kodeGalat(() => server.kirim(t, {...sah, 'kategori': 'lain'})),
      422,
    );
  });

  test('admin tidak boleh melapor (403)', () async {
    final t = await masukSebagai(server, 'admin');
    final r = await kodeGalat(
      () => server.kirim(t, {
        'judul': 'a',
        'deskripsi': 'b',
        'kategori': 'rusak',
        'lokasi': 'c',
      }),
    );
    expect(r, 403);
  });

  test('admin menanggapi dan mengubah status', () async {
    final t = await masukSebagai(server, 'admin');
    final hasil = await server.tanggapi(t, 'L001', {
      'status': 'diproses',
      'tanggapan': 'Teknisi dijadwalkan besok.',
    });
    expect(hasil['status'], 'diproses');
    expect(hasil['tanggapanAdmin'], 'Teknisi dijadwalkan besok.');
  });

  test(
    'tanggapi: mahasiswa 403, status menunggu atau tanggapan kosong 422',
    () async {
      final m = await masukSebagai(server, 'mahasiswa');
      final a = await masukSebagai(server, 'admin');
      final isi = {'status': 'selesai', 'tanggapan': 'ok'};
      expect(await kodeGalat(() => server.tanggapi(m, 'L001', isi)), 403);
      expect(
        await kodeGalat(
          () => server.tanggapi(a, 'L001', {...isi, 'status': 'menunggu'}),
        ),
        422,
      );
      expect(
        await kodeGalat(
          () => server.tanggapi(a, 'L001', {...isi, 'tanggapan': ' '}),
        ),
        422,
      );
    },
  );

  test('logout dan akhiriSemuaSesi mencabut token (401)', () async {
    final t = await masukSebagai(server, 'mahasiswa');
    await server.logout(t);
    expect(await kodeGalat(() => server.profil(t)), 401);
    final t2 = await masukSebagai(server, 'admin');
    server.akhiriSemuaSesi();
    expect(await kodeGalat(() => server.profil(t2)), 401);
  });
}
