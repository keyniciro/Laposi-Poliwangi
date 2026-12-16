import 'tipe_data.dart';

/// Peran menentukan layar yang dibuka setelah masuk (Bagian B atau C).
enum Peran { mahasiswa, admin }

class Pengguna {
  final String id;
  final String nama;
  final Peran peran;

  const Pengguna({required this.id, required this.nama, required this.peran});

  factory Pengguna.fromMap(BarisMentah b) => Pengguna(
    id: b['id'] as String,
    nama: b['nama'] as String,
    peran: Peran.values.byName(b['peran'] as String),
  );
}
