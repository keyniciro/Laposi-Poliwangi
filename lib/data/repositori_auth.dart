import '../models/pengguna.dart';
import 'service_auth.dart';
import 'tipe_data.dart';

class SesiPengguna {
  final String token;
  final Pengguna pengguna;

  const SesiPengguna({required this.token, required this.pengguna});
}

/// Memetakan baris mentah dari [ServiceAuth] menjadi model aplikasi.
class RepositoriAuth {
  final ServiceAuth _service;

  RepositoriAuth(this._service);

  Future<SesiPengguna> masuk(String nama, String sandi) async {
    final b = await _service.masuk(nama, sandi);
    return SesiPengguna(token: b['token'] as String, pengguna: _petakan(b));
  }

  Future<Pengguna> profil(String token) async =>
      _petakan(await _service.profil(token));

  Future<void> keluar(String token) => _service.keluar(token);

  static Pengguna _petakan(BarisMentah b) => Pengguna(
    id: b['id'] as String,
    nama: b['nama'] as String,
    peran: Peran.values.byName(b['peran'] as String),
  );
}
