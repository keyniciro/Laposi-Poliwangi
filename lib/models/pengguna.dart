/// Peran menentukan layar yang dibuka setelah masuk (Bagian B atau C).
enum Peran { mahasiswa, admin }

class Pengguna {
  final String id;
  final String nama;
  final Peran peran;

  const Pengguna({required this.id, required this.nama, required this.peran});
}
