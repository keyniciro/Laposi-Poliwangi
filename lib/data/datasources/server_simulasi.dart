import '../../models/tipe_data.dart';

/// Server tiruan di dalam aplikasi (pola ServerLatihan pada modul 13/14).
///
/// Aturan akses ditegakkan DI SINI, bukan di layar: menyembunyikan tombol
/// tidak melindungi data. Nanti diganti REST API sungguhan tanpa mengubah
/// layar, karena layar hanya mengenal kontrak Repository.
///
/// Akun latihan (sandi semuanya `latihan`):
///   mahasiswa (Budi, u1), sari (Sari, u2), admin (Admin Sarpras, u3).
class ServerSimulasi {
  ServerSimulasi({this.jeda = const Duration(milliseconds: 300)}) {
    _isiAwal();
  }

  final Duration jeda;

  static const _akun = <String, Map<String, String>>{
    'mahasiswa': {
      'sandi': 'latihan',
      'id': 'u1',
      'nama': 'Budi Santoso',
      'peran': 'mahasiswa',
    },
    'sari': {
      'sandi': 'latihan',
      'id': 'u2',
      'nama': 'Sari Dewi',
      'peran': 'mahasiswa',
    },
    'admin': {
      'sandi': 'latihan',
      'id': 'u3',
      'nama': 'Admin Sarpras',
      'peran': 'admin',
    },
  };
  static const _kategoriSah = {'rusak', 'dirusak', 'disalahgunakan'};
  static const _statusTanggapan = {'diproses', 'selesai', 'ditolak'};

  final _sesi = <String, String>{}; // token -> nama akun
  final _laporan = <BarisMentah>[];
  int _urutToken = 0;
  int _urutLaporan = 0;

  Future<void> _tunggu() => Future<void>.delayed(jeda);

  // ---- autentikasi ----

  Future<BarisMentah> login(String nama, String sandi) async {
    await _tunggu();
    final akun = _akun[nama];
    if (akun == null || akun['sandi'] != sandi) throw const GalatHttp(401);
    final token = 'tkn-$nama-${++_urutToken}';
    _sesi[token] = nama;
    return {'token': token, ..._profilDari(nama)};
  }

  Future<BarisMentah> profil(String token) async {
    await _tunggu();
    return _pengguna(token);
  }

  Future<void> logout(String token) async {
    await _tunggu();
    _sesi.remove(token);
  }

  /// Untuk uji dan demo: semua token langsung tidak berlaku (memicu 401).
  void akhiriSemuaSesi() => _sesi.clear();

  // ---- laporan ----

  Future<List<BarisMentah>> daftarMilik(String token) async {
    await _tunggu();
    final p = _pengguna(token);
    return _terbaru(_laporan.where((l) => l['pelaporId'] == p['id']));
  }

  Future<List<BarisMentah>> daftarSemua(String token) async {
    await _tunggu();
    _wajibAdmin(_pengguna(token));
    return _terbaru(_laporan);
  }

  Future<BarisMentah> detail(String token, String id) async {
    await _tunggu();
    final p = _pengguna(token);
    final l = _cari(id);
    if (p['peran'] != 'admin' && l['pelaporId'] != p['id']) {
      throw const GalatHttp(403);
    }
    return _salin(l);
  }

  Future<BarisMentah> kirim(String token, BarisMentah isi) async {
    await _tunggu();
    final p = _pengguna(token);
    if (p['peran'] != 'mahasiswa') throw const GalatHttp(403);
    final judul = _teks(isi['judul']);
    final deskripsi = _teks(isi['deskripsi']);
    final lokasi = _teks(isi['lokasi']);
    if (judul.isEmpty ||
        deskripsi.isEmpty ||
        lokasi.isEmpty ||
        !_kategoriSah.contains(isi['kategori'])) {
      throw const GalatHttp(422);
    }
    final baris = <String, Object?>{
      'id': 'L${(++_urutLaporan).toString().padLeft(3, '0')}',
      'judul': judul,
      'deskripsi': deskripsi,
      'kategori': isi['kategori'],
      'lokasi': lokasi,
      'fotoPath': isi['fotoPath'],
      'status': 'menunggu',
      'tanggapanAdmin': null,
      // Pelapor diambil dari token, bukan dari isian klien.
      'pelaporId': p['id'],
      'pelaporNama': p['nama'],
      'dibuat': DateTime.now().toIso8601String(),
    };
    _laporan.add(baris);
    return _salin(baris);
  }

  Future<BarisMentah> tanggapi(String token, String id, BarisMentah isi) async {
    await _tunggu();
    _wajibAdmin(_pengguna(token));
    final l = _cari(id);
    final status = isi['status'];
    final tanggapan = _teks(isi['tanggapan']);
    if (!_statusTanggapan.contains(status) || tanggapan.isEmpty) {
      throw const GalatHttp(422);
    }
    l['status'] = status;
    l['tanggapanAdmin'] = tanggapan;
    return _salin(l);
  }

  /// Hanya pemilik laporan, dan hanya selama status masih `menunggu`.
  Future<void> hapus(String token, String id) async {
    await _tunggu();
    final p = _pengguna(token);
    final l = _cari(id);
    if (p['peran'] != 'mahasiswa' ||
        l['pelaporId'] != p['id'] ||
        l['status'] != 'menunggu') {
      throw const GalatHttp(403);
    }
    _laporan.remove(l);
  }

  // ---- bantuan internal ----

  BarisMentah _profilDari(String nama) {
    final a = _akun[nama]!;
    return {'id': a['id'], 'nama': a['nama'], 'peran': a['peran']};
  }

  BarisMentah _pengguna(String token) {
    final nama = _sesi[token];
    if (nama == null) throw const GalatHttp(401);
    return _profilDari(nama);
  }

  void _wajibAdmin(BarisMentah p) {
    if (p['peran'] != 'admin') throw const GalatHttp(403);
  }

  BarisMentah _cari(String id) {
    for (final l in _laporan) {
      if (l['id'] == id) return l;
    }
    throw const GalatHttp(404);
  }

  String _teks(Object? v) => v is String ? v.trim() : '';

  BarisMentah _salin(BarisMentah l) => Map<String, Object?>.of(l);

  List<BarisMentah> _terbaru(Iterable<BarisMentah> isi) =>
      isi.map(_salin).toList()..sort(
        (a, b) => (b['dibuat'] as String).compareTo(a['dibuat'] as String),
      );

  void _isiAwal() {
    void tambah(
      String pelaporId,
      String pelaporNama,
      String judul,
      String deskripsi,
      String kategori,
      String lokasi,
      String status,
      int hariLalu, [
      String? tanggapan,
    ]) {
      _laporan.add({
        'id': 'L${(++_urutLaporan).toString().padLeft(3, '0')}',
        'judul': judul,
        'deskripsi': deskripsi,
        'kategori': kategori,
        'lokasi': lokasi,
        'fotoPath': null,
        'status': status,
        'tanggapanAdmin': tanggapan,
        'pelaporId': pelaporId,
        'pelaporNama': pelaporNama,
        'dibuat': DateTime.now()
            .subtract(Duration(days: hariLalu))
            .toIso8601String(),
      });
    }

    tambah(
      'u1',
      'Budi Santoso',
      'AC ruang kelas tidak dingin',
      'AC di ruang B-204 mati sejak minggu lalu.',
      'rusak',
      'Gedung B, R. 204',
      'menunggu',
      3,
    );
    tambah(
      'u1',
      'Budi Santoso',
      'Kursi laboratorium patah',
      'Tiga kursi di lab jaringan patah sandarannya.',
      'dirusak',
      'Lab Jaringan',
      'diproses',
      6,
      'Sedang dijadwalkan teknisi.',
    );
    tambah(
      'u2',
      'Sari Dewi',
      'Proyektor dipakai kegiatan non-akademik',
      'Proyektor dipakai nonton film di luar jam kuliah.',
      'disalahgunakan',
      'Gedung A, R. 101',
      'selesai',
      10,
      'Sudah ditegur dan dipasang pengumuman.',
    );
    tambah(
      'u2',
      'Sari Dewi',
      'Keran toilet bocor',
      'Keran wastafel toilet lantai 2 terus menetes.',
      'rusak',
      'Gedung A, Toilet Lt. 2',
      'menunggu',
      1,
    );
  }
}
