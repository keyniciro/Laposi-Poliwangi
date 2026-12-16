import 'tipe_data.dart';

enum KategoriLaporan {
  rusak('Rusak'),
  dirusak('Dirusak'),
  disalahgunakan('Disalahgunakan');

  const KategoriLaporan(this.label);
  final String label;
}

/// Alur: menunggu -> diproses -> selesai (atau ditolak).
enum StatusLaporan {
  menunggu('Menunggu'),
  diproses('Diproses'),
  selesai('Selesai'),
  ditolak('Ditolak');

  const StatusLaporan(this.label);
  final String label;

  /// Laporan yang sudah tidak perlu ditindaklanjuti lagi.
  bool get tertutup => this == selesai || this == ditolak;
}

/// Laporan yang sudah tersimpan di sumber data.
class Laporan {
  final String id;
  final String judul;
  final String deskripsi;
  final KategoriLaporan kategori;
  final String lokasi;
  final String? fotoPath;
  final StatusLaporan status;
  final String? tanggapanAdmin;
  final String pelaporId;
  final String pelaporNama;
  final DateTime dibuat;

  const Laporan({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.lokasi,
    required this.status,
    required this.pelaporId,
    required this.pelaporNama,
    required this.dibuat,
    this.fotoPath,
    this.tanggapanAdmin,
  });

  factory Laporan.fromMap(BarisMentah b) => Laporan(
    id: b['id'] as String,
    judul: b['judul'] as String,
    deskripsi: b['deskripsi'] as String,
    kategori: KategoriLaporan.values.byName(b['kategori'] as String),
    lokasi: b['lokasi'] as String,
    fotoPath: b['fotoPath'] as String?,
    status: StatusLaporan.values.byName(b['status'] as String),
    tanggapanAdmin: b['tanggapanAdmin'] as String?,
    pelaporId: b['pelaporId'] as String,
    pelaporNama: b['pelaporNama'] as String,
    dibuat: DateTime.parse(b['dibuat'] as String),
  );

  BarisMentah toMap() => {
    'id': id,
    'judul': judul,
    'deskripsi': deskripsi,
    'kategori': kategori.name,
    'lokasi': lokasi,
    'fotoPath': fotoPath,
    'status': status.name,
    'tanggapanAdmin': tanggapanAdmin,
    'pelaporId': pelaporId,
    'pelaporNama': pelaporNama,
    'dibuat': dibuat.toIso8601String(),
  };

  Laporan copyWith({StatusLaporan? status, String? tanggapanAdmin}) => Laporan(
    id: id,
    judul: judul,
    deskripsi: deskripsi,
    kategori: kategori,
    lokasi: lokasi,
    fotoPath: fotoPath,
    status: status ?? this.status,
    tanggapanAdmin: tanggapanAdmin ?? this.tanggapanAdmin,
    pelaporId: pelaporId,
    pelaporNama: pelaporNama,
    dibuat: dibuat,
  );
}

/// Isian form laporan. Pelapor TIDAK dikirim dari klien: server mengambilnya
/// dari token, sehingga mahasiswa tidak bisa melapor atas nama orang lain.
class LaporanBaru {
  final String judul;
  final String deskripsi;
  final KategoriLaporan kategori;
  final String lokasi;
  final String? fotoPath;

  const LaporanBaru({
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.lokasi,
    this.fotoPath,
  });

  BarisMentah toMap() => {
    'judul': judul,
    'deskripsi': deskripsi,
    'kategori': kategori.name,
    'lokasi': lokasi,
    'fotoPath': fotoPath,
  };
}
