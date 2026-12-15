/// Alamat API (folder `api/` di ServBay). Boleh diganti tanpa mengubah kode:
///   flutter run -d edge --dart-define=API_URL=http://laposi-api.servbay.demo/index.php
class KonfigurasiApi {
  static const alamat = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://laposi-api.servbay.demo/index.php',
  );

  /// Batas waktu satu permintaan ke server.
  static const batasWaktu = Duration(seconds: 20);
}
