import '../../models/pengguna.dart';
import '../../models/tipe_data.dart';
import '../datasources/service_auth.dart';
import '../datasources/service_auth_api.dart';
import 'repositori_auth.dart';

class RepositoriAuthImpl implements RepositoriAuth {
  RepositoriAuthImpl(this._service);

  final ServiceAuth _service;

  @override
  Future<SesiPengguna> masuk(String nama, String sandi) async {
    final b = await _service.masuk(nama, sandi);
    return SesiPengguna(
      token: b['token'] as String,
      pengguna: Pengguna.fromMap(b),
    );
  }

  @override
  Future<Pengguna> profil(String token) async =>
      Pengguna.fromMap(await _service.profil(token));

  @override
  Future<void> keluar(String token) => _service.keluar(token);

  @override
  Future<void> daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  }) async {
    final service = _service;
    if (service is! ServiceAuthApi) throw const GalatHttp(403);
    await service.daftar(
      nama: nama,
      nimNip: nimNip,
      email: email,
      sandi: sandi,
    );
  }
}
