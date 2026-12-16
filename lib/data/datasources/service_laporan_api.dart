import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' show XFile;

import 'klien_api.dart';
import 'service_laporan.dart';
import '../../models/tipe_data.dart';

/// Laporan sungguhan lewat API (tabel `reports` dan kawan-kawan di MySQL).
/// Kontraknya sama dengan [ServiceLaporanSimulasi].
class ServiceLaporanApi implements ServiceLaporan {
  final KlienApi _api;
  final String token;

  /// Dipanggil sekali per jawaban 401, di SATU tempat ini (modul 14.4).
  final void Function()? sesiDitolak;

  ServiceLaporanApi(this._api, {required this.token, this.sesiDitolak});

  Future<T> _lindungi<T>(Future<T> Function() aksi) async {
    try {
      return await aksi();
    } on GalatHttp catch (e) {
      if (e.kode == 401) sesiDitolak?.call();
      rethrow;
    }
  }

  @override
  Future<List<BarisMentah>> daftarMilik() => _lindungi(
    () async =>
        KlienApi.larik(await _api.panggil('GET', 'laporan/saya', token: token)),
  );

  @override
  Future<List<BarisMentah>> daftarSemua() => _lindungi(
    () async => KlienApi.larik(
      await _api.panggil('GET', 'laporan/semua', token: token),
    ),
  );

  @override
  Future<BarisMentah> detail(String id) => _lindungi(
    () async => KlienApi.objek(
      await _api.panggil(
        'GET',
        'laporan/detail',
        token: token,
        query: {'id': id},
      ),
    ),
  );

  /// Foto (kalau ada) dibaca dari perangkat, lalu dikirim sebagai base64.
  /// Server menyimpannya sebagai berkas dan mengembalikan URL-nya di `fotoPath`.
  @override
  Future<BarisMentah> kirim(BarisMentah isi) => _lindungi(() async {
    final badan = <String, Object?>{
      'judul': isi['judul'],
      'deskripsi': isi['deskripsi'],
      'kategori': isi['kategori'],
      'lokasi': isi['lokasi'],
    };
    final foto = isi['fotoPath'];
    if (foto is String && foto.isNotEmpty) {
      badan['fotoBase64'] = base64Encode(await _bacaFoto(foto));
    }
    return KlienApi.objek(
      await _api.panggil('POST', 'laporan/kirim', token: token, isi: badan),
    );
  });

  @override
  Future<BarisMentah> tanggapi(String id, BarisMentah isi) => _lindungi(
    () async => KlienApi.objek(
      await _api.panggil(
        'POST',
        'laporan/tanggapi',
        token: token,
        query: {'id': id},
        isi: {'status': isi['status'], 'tanggapan': isi['tanggapan']},
      ),
    ),
  );

  @override
  Future<void> hapus(String id) => _lindungi(() async {
    await _api.panggil(
      'POST',
      'laporan/hapus',
      token: token,
      query: {'id': id},
    );
  });

  /// Di Chrome/Edge, pemilih foto memberi alamat `blob:`; di Android/iOS berupa
  /// path berkas. Keduanya dibaca dengan cara yang cocok.
  static Future<List<int>> _bacaFoto(String path) {
    if (path.startsWith('blob:') || path.startsWith('http')) {
      return http.readBytes(Uri.parse(path));
    }
    return XFile(path).readAsBytes();
  }
}
