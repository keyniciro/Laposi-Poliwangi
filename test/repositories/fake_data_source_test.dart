import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/repositori_laporan_impl.dart';
import 'package:laposi_poliwangi/models/laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/data/datasources/server_simulasi.dart';
import 'package:laposi_poliwangi/data/datasources/service_laporan.dart';

void main() {
  test('hapus menghilangkan laporan milik sendiri', () async {
    final server = ServerSimulasi(jeda: Duration.zero);
    final token =
        (await server.login('mahasiswa', 'latihan'))['token'] as String;
    final repo = RepositoriLaporanImpl(
      ServiceLaporanSimulasi(server, token: token),
    );
    final dibuat = await repo.buat(
      const LaporanBaru(
        judul: 'Lampu mati',
        deskripsi: 'Lampu koridor mati total.',
        kategori: KategoriLaporan.rusak,
        lokasi: 'GKT',
      ),
    );
    await repo.hapus(dibuat.id);
    final sisa = await repo.ambilMilikSaya();
    expect(sisa.any((l) => l.id == dibuat.id), isFalse);
  });
}
