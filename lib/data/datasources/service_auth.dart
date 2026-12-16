import 'server_simulasi.dart';
import '../../models/tipe_data.dart';

/// Service autentikasi: data mentah, tanpa state, tidak mengenal `Pengguna`.
abstract interface class ServiceAuth {
  /// Mengembalikan {token, id, nama, peran}. Melempar GalatHttp(401).
  Future<BarisMentah> masuk(String nama, String sandi);

  /// Memvalidasi token ke server. Mengembalikan {id, nama, peran}.
  Future<BarisMentah> profil(String token);

  Future<void> keluar(String token);
}

/// Pengganti sementara. Nanti: ServiceAuthApi (modul 13) dengan kontrak sama.
class ServiceAuthSimulasi implements ServiceAuth {
  final ServerSimulasi _server;

  ServiceAuthSimulasi(this._server);

  @override
  Future<BarisMentah> masuk(String nama, String sandi) =>
      _server.login(nama, sandi);

  @override
  Future<BarisMentah> profil(String token) => _server.profil(token);

  @override
  Future<void> keluar(String token) => _server.logout(token);
}
