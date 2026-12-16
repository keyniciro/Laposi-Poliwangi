import '../../models/pengguna.dart';

class SesiPengguna {
  final String token;
  final Pengguna pengguna;

  const SesiPengguna({required this.token, required this.pengguna});
}

abstract interface class RepositoriAuth {
  Future<SesiPengguna> masuk(String nama, String sandi);
  Future<Pengguna> profil(String token);
  Future<void> keluar(String token);

  /// Hanya didukung server sungguhan.
  Future<void> daftar({
    required String nama,
    required String nimNip,
    required String email,
    required String sandi,
  });
}
