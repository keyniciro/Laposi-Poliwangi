import 'klien_api.dart';
import 'service_auth.dart';
import 'tipe_data.dart';

/// Autentikasi sungguhan ke API (tabel `users` di MySQL).
/// Kontraknya sama dengan [ServiceAuthSimulasi].
class ServiceAuthApi implements ServiceAuth {
  final KlienApi _api;

  ServiceAuthApi(this._api);

  /// [nama] boleh NIM/NIP atau email.
  @override
  Future<BarisMentah> masuk(String nama, String sandi) async =>
      KlienApi.objek(
        await _api.panggil('POST', 'auth/masuk', isi: {
          'nama': nama,
          'sandi': sandi,
        }),
      );

  @override
  Future<BarisMentah> profil(String token) async =>
      KlienApi.objek(await _api.panggil('GET', 'auth/profil', token: token));

  @override
  Future<void> keluar(String token) async {
    await _api.panggil('POST', 'auth/keluar', token: token);
  }

  /// Pendaftaran akun baru. Selalu menjadi mahasiswa; admin dibuat di database.
  /// GalatHttp 409 = NIM/NIP atau email sudah dipakai, 422 = isian tidak valid.
  Future<BarisMentah> daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  }) async => KlienApi.objek(
    await _api.panggil('POST', 'auth/daftar', isi: {
      'nama': nama,
      'nim_nip': nimNip,
      'email': email,
      'sandi': sandi,
    }),
  );
}
