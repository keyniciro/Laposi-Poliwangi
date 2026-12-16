/// Baris data mentah, bentuknya mirip JSON hasil decode.
typedef BarisMentah = Map<String, Object?>;

/// Galat berstatus HTTP. 401 = sesi tidak sah, 403 = tidak berhak,
/// 404 = tidak ditemukan, 422 = isian tidak valid.
class GalatHttp implements Exception {
  final int kode;
  const GalatHttp(this.kode);

  @override
  String toString() => 'GalatHttp($kode)';
}
