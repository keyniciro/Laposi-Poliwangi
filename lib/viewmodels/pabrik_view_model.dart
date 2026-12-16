import '../data/repositories/repositori_laporan.dart';
import '../models/laporan.dart';
import 'admin_view_model.dart';
import 'form_laporan_view_model.dart';
import 'mahasiswa_view_model.dart';

/// Membuat ViewModel untuk layar, sehingga View tidak memegang repository.
class PabrikViewModel {
  PabrikViewModel(this._repo);

  final RepositoriLaporan _repo;

  MahasiswaViewModel daftarSaya() => MahasiswaViewModel(_repo);
  DetailMahasiswaViewModel detail(Laporan l) =>
      DetailMahasiswaViewModel(_repo, l);
  FormLaporanViewModel form() => FormLaporanViewModel(_repo);
  AdminViewModel admin() => AdminViewModel(_repo);
}
