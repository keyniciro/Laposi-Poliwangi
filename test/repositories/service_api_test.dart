import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laposi_poliwangi/data/datasources/klien_api.dart';
import 'package:laposi_poliwangi/data/datasources/service_auth_api.dart';
import 'package:laposi_poliwangi/data/datasources/service_laporan_api.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';

import '../palsu.dart';

http.Response json(Object isi, [int kode = 200]) => http.Response(
  jsonEncode(isi),
  kode,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

KlienApi klienDengan(Future<http.Response> Function(http.Request) aksi) =>
    KlienApi(klien: MockClient(aksi), alamat: 'http://uji.test/index.php');

void main() {
  group('ServiceAuthApi', () {
    test('masuk mengirim rute dan isian yang benar', () async {
      late http.Request diterima;
      final service = ServiceAuthApi(
        klienDengan((r) async {
          diterima = r;
          return json({
            'token': 'abc',
            'id': 'u1',
            'nama': 'Budi',
            'peran': 'mahasiswa',
          });
        }),
      );
      final hasil = await service.masuk('2201001', 'latihan');
      expect(hasil['token'], 'abc');
      expect(diterima.url.queryParameters['r'], 'auth/masuk');
      expect(jsonDecode(diterima.body), {
        'nama': '2201001',
        'sandi': 'latihan',
      });
    });

    test('sandi salah menjadi GalatHttp 401', () async {
      final service = ServiceAuthApi(
        klienDengan((_) async => json({'pesan': 'Login gagal.'}, 401)),
      );
      expect(await kodeGalat(() => service.masuk('x', 'y')), 401);
    });

    test('server mati menjadi GalatHttp 503', () async {
      final service = ServiceAuthApi(
        klienDengan((_) async => throw http.ClientException('putus')),
      );
      expect(await kodeGalat(() => service.masuk('x', 'y')), 503);
    });
  });

  group('ServiceLaporanApi', () {
    test('daftarMilik membawa token dan membaca larik', () async {
      late http.Request diterima;
      final service = ServiceLaporanApi(
        klienDengan((r) async {
          diterima = r;
          return json([
            {'id': '1', 'judul': 'AC'},
          ]);
        }),
        token: 'tkn-1',
      );
      final daftar = await service.daftarMilik();
      expect(daftar.single['judul'], 'AC');
      expect(diterima.headers['Authorization'], 'Bearer tkn-1');
      expect(diterima.url.queryParameters['r'], 'laporan/saya');
    });

    test('401 memanggil sesiDitolak tepat sekali', () async {
      var dipanggil = 0;
      final service = ServiceLaporanApi(
        klienDengan((_) async => json({'pesan': 'x'}, 401)),
        token: 'basi',
        sesiDitolak: () => dipanggil++,
      );
      expect(await kodeGalat(service.daftarMilik), 401);
      expect(dipanggil, 1);
    });

    test('kirim tanpa foto tidak membawa fotoBase64', () async {
      late Map<String, dynamic> badan;
      final service = ServiceLaporanApi(
        klienDengan((r) async {
          badan = jsonDecode(r.body) as Map<String, dynamic>;
          return json({'id': '9'}, 201);
        }),
        token: 'tkn',
      );
      await service.kirim({
        'judul': 'Lampu mati',
        'deskripsi': 'Lorong lt 2',
        'kategori': 'rusak',
        'lokasi': 'Gedung GKT, R. 204',
        'fotoPath': null,
      });
      expect(badan['judul'], 'Lampu mati');
      expect(badan['lokasi'], 'Gedung GKT, R. 204');
      expect(badan.containsKey('fotoBase64'), isFalse);
    });

    test('tanggapi mengirim id lewat query dan isi lewat badan', () async {
      late http.Request diterima;
      final service = ServiceLaporanApi(
        klienDengan((r) async {
          diterima = r;
          return json({'id': '3'});
        }),
        token: 'tkn',
      );
      await service.tanggapi('3', {'status': 'selesai', 'tanggapan': 'Beres'});
      expect(diterima.url.queryParameters['r'], 'laporan/tanggapi');
      expect(diterima.url.queryParameters['id'], '3');
      expect(jsonDecode(diterima.body), {
        'status': 'selesai',
        'tanggapan': 'Beres',
      });
    });
  });

  test('jawaban bukan JSON menjadi GalatHttp 502', () async {
    final service = ServiceAuthApi(
      klienDengan((_) async => http.Response('<html>oops</html>', 200)),
    );
    expect(await kodeGalat(() => service.profil('t')), 502);
  });
}
