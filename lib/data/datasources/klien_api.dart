import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'konfigurasi_api.dart';
import '../../models/tipe_data.dart';

/// Satu-satunya tempat yang berbicara HTTP dengan API. Jawaban non-2xx
/// diubah menjadi [GalatHttp] agar kontrak Service/Repository tidak berubah.
class KlienApi {
  final http.Client _klien;
  final String _alamat;

  KlienApi({http.Client? klien, String? alamat})
    : _klien = klien ?? http.Client(),
      _alamat = alamat ?? KonfigurasiApi.alamat;

  /// Rute memakai query `?r=`, misalnya `auth/masuk` atau `laporan/saya`.
  Future<Object?> panggil(
    String metode,
    String rute, {
    String? token,
    Map<String, String>? query,
    Object? isi,
  }) async {
    final uri = Uri.parse(_alamat)
        .replace(queryParameters: {'r': rute, ...?query});
    final permintaan = http.Request(metode, uri)
      ..headers['Accept'] = 'application/json';
    if (token != null) permintaan.headers['Authorization'] = 'Bearer $token';
    if (isi != null) {
      permintaan.headers['Content-Type'] = 'application/json; charset=utf-8';
      permintaan.body = jsonEncode(isi);
    }

    final http.Response jawaban;
    try {
      final stream = await _klien
          .send(permintaan)
          .timeout(KonfigurasiApi.batasWaktu);
      jawaban = await http.Response.fromStream(stream);
    } on GalatHttp {
      rethrow;
    } catch (_) {
      // Tidak ada jaringan, server mati, atau waktu habis.
      throw const GalatHttp(503);
    }

    if (jawaban.statusCode < 200 || jawaban.statusCode >= 300) {
      throw GalatHttp(jawaban.statusCode);
    }
    if (jawaban.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(jawaban.bodyBytes));
    } on FormatException {
      throw const GalatHttp(502);
    }
  }

  /// Jawaban berbentuk objek JSON -> [BarisMentah].
  static BarisMentah objek(Object? v) {
    if (v is! Map) throw const GalatHttp(502);
    return Map<String, Object?>.from(v);
  }

  /// Jawaban berbentuk larik JSON -> daftar [BarisMentah].
  static List<BarisMentah> larik(Object? v) {
    if (v is! List) throw const GalatHttp(502);
    return [for (final e in v) objek(e)];
  }
}
