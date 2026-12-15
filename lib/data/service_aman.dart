import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan aman untuk rahasia (token). Keychain di iOS/macOS,
/// Android Keystore di Android. Token tidak boleh lewat shared_preferences.
abstract interface class ServiceAman {
  Future<String?> baca(String kunci);
  Future<void> tulis(String kunci, String nilai);
  Future<void> hapus(String kunci);
}

class ServiceAmanPlatform implements ServiceAman {
  final FlutterSecureStorage _penyimpanan;

  const ServiceAmanPlatform([this._penyimpanan = const FlutterSecureStorage()]);

  @override
  Future<String?> baca(String kunci) => _penyimpanan.read(key: kunci);

  @override
  Future<void> tulis(String kunci, String nilai) =>
      _penyimpanan.write(key: kunci, value: nilai);

  @override
  Future<void> hapus(String kunci) => _penyimpanan.delete(key: kunci);
}
