import 'package:laposi_poliwangi/data/datasources/service_aman.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';

/// Fake penyimpanan aman: peta dalam memori.
class ServiceAmanPalsu implements ServiceAman {
  final isi = <String, String>{};

  @override
  Future<String?> baca(String kunci) async => isi[kunci];
  @override
  Future<void> tulis(String kunci, String nilai) async => isi[kunci] = nilai;
  @override
  Future<void> hapus(String kunci) async => isi.remove(kunci);
}

/// Mengembalikan kode GalatHttp yang dilempar [aksi], atau null jika berhasil.
Future<int?> kodeGalat(Future<Object?> Function() aksi) async {
  try {
    await aksi();
    return null;
  } on GalatHttp catch (e) {
    return e.kode;
  }
}
