import 'package:flutter_test/flutter_test.dart';
import 'package:laposi_poliwangi/data/repositories/repositori_laporan.dart';
import 'package:laposi_poliwangi/data/datasources/server_simulasi.dart';
import 'package:laposi_poliwangi/data/datasources/service_laporan.dart';
import 'package:laposi_poliwangi/models/tipe_data.dart';
import 'package:laposi_poliwangi/models/laporan.dart';

import 'package:laposi_poliwangi/data/repositories/repositori_laporan_impl.dart';

import '../palsu.dart';

/// Fake Service: baris mentah dan isian terakhir diatur/diperiksa oleh uji.
class ServiceLaporanPalsu implements ServiceLaporan {
  BarisMentah? terakhirDikirim;

  static const baris = <String, Object?>{
    'id': 'L777',
    'judul': 'Dari fake',
    'deskripsi': 'desk',
    'kategori': 'disalahgunakan',
    'lokasi': 'Aula',
    'fotoPath': null,
    'status': 'diproses',
    'tanggapanAdmin': 'Ditinjau',
    'pelaporId': 'u9',
    'pelaporNama': 'Tes',
    'dibuat': '2026-12-01T08:30:00.000',
  };

  @override
  Future<List<BarisMentah>> daftarMilik() async => [baris];
  @override
  Future<List<BarisMentah>> daftarSemua() async => [baris];
  @override
  Future<BarisMentah> detail(String id) async => baris;
  @override
  Future<BarisMentah> kirim(BarisMentah isi) async {
    terakhirDikirim = isi;
    return baris;
  }

  @override
  Future<BarisMentah> tanggapi(String id, BarisMentah isi) async {
    terakhirDikirim = isi;
    return baris;
  }

  String? dihapus;

  @override
  Future<void> hapus(String id) async => dihapus = id;
}

void main() {
  test('repositori memetakan baris mentah ke model Laporan', () async {
    final repo = RepositoriLaporanImpl(ServiceLaporanPalsu());
    final l = (await repo.ambilSemua()).single;
    expect(l.id, 'L777');
    expect(l.kategori == KategoriLaporan.disalahgunakan, isTrue);
    expect(l.status == StatusLaporan.diproses, isTrue);
    expect(l.tanggapanAdmin, 'Ditinjau');
    expect(l.fotoPath, null);
    expect(l.dibuat.year, 2026);
  });

  test('buat mengirim nama enum dan tanpa pelapor', () async {
    final fake = ServiceLaporanPalsu();
    await RepositoriLaporanImpl(fake).buat(
      const LaporanBaru(
        judul: 'J',
        deskripsi: 'D',
        kategori: KategoriLaporan.dirusak,
        lokasi: 'L',
      ),
    );
    expect(fake.terakhirDikirim!['kategori'], 'dirusak');
    expect(fake.terakhirDikirim!.containsKey('pelaporId'), isFalse);
  });

  test('tanggapi mengirim status dan tanggapan', () async {
    final fake = ServiceLaporanPalsu();
    await RepositoriLaporanImpl(fake)
        .tanggapi('L1', status: StatusLaporan.selesai, tanggapan: 'Beres');
    expect(fake.terakhirDikirim!['status'], 'selesai');
    expect(fake.terakhirDikirim!['tanggapan'], 'Beres');
  });

  test(
    'jawaban 401 memanggil sesiDitolak sekali dan galat diteruskan',
    () async {
      final server = ServerSimulasi(jeda: Duration.zero);
      var dipanggil = 0;
      final repo = RepositoriLaporanImpl(
        ServiceLaporanSimulasi(
          server,
          token: 'tkn-basi',
          sesiDitolak: () => dipanggil++,
        ),
      );
      expect(await kodeGalat(() => repo.ambilMilikSaya()), 401);
      expect(dipanggil, 1);
    },
  );

  test('403 tidak mengakhiri sesi', () async {
    final server = ServerSimulasi(jeda: Duration.zero);
    final token =
        (await server.login('mahasiswa', 'latihan'))['token'] as String;
    var dipanggil = 0;
    final repo = RepositoriLaporanImpl(
      ServiceLaporanSimulasi(
        server,
        token: token,
        sesiDitolak: () => dipanggil++,
      ),
    );
    expect(await kodeGalat(() => repo.ambilSemua()), 403);
    expect(dipanggil, 0);
  });

  test(
    'alur utuh: mahasiswa buat, admin tanggapi, mahasiswa melihat',
    () async {
      final server = ServerSimulasi(jeda: Duration.zero);
      Future<RepositoriLaporan> repoUntuk(String nama) async {
        final t = (await server.login(nama, 'latihan'))['token'] as String;
        return RepositoriLaporanImpl(ServiceLaporanSimulasi(server, token: t));
      }

      final mhs = await repoUntuk('mahasiswa');
      final admin = await repoUntuk('admin');
      final dibuat = await mhs.buat(
        const LaporanBaru(
          judul: 'Pintu macet',
          deskripsi: 'Pintu lab macet.',
          kategori: KategoriLaporan.rusak,
          lokasi: 'Lab 1',
        ),
      );
      expect(dibuat.status == StatusLaporan.menunggu, isTrue);
      await admin.tanggapi(
        dibuat.id,
        status: StatusLaporan.selesai,
        tanggapan: 'Engsel sudah diganti.',
      );
      final lihat = await mhs.ambilDetail(dibuat.id);
      expect(lihat.status == StatusLaporan.selesai, isTrue);
      expect(lihat.tanggapanAdmin, 'Engsel sudah diganti.');
    },
  );
}
