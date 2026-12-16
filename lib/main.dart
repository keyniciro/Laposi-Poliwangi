import 'package:flutter/material.dart';

import 'core/tema.dart';
import 'data/datasources/klien_api.dart';
import 'data/datasources/server_simulasi.dart';
import 'data/datasources/service_aman.dart';
import 'data/datasources/service_auth.dart';
import 'data/datasources/service_auth_api.dart';
import 'data/datasources/service_laporan.dart';
import 'data/datasources/service_laporan_api.dart';
import 'data/repositories/repositori_auth_impl.dart';
import 'data/repositories/repositori_laporan_impl.dart';
import 'viewmodels/sesi_view_model.dart';
import 'views/screens/gerbang_sesi.dart';

void main() => runApp(const AplikasiLapor());

/// Dependency injection. Tanpa [server] data diambil dari API + MySQL;
/// dengan [server] (pengujian) dipakai server simulasi.
class AplikasiLapor extends StatelessWidget {
  const AplikasiLapor({super.key, this.server, this.aman});

  final ServerSimulasi? server;
  final ServiceAman? aman;

  SesiViewModel _rakit() {
    final simulasi = server;
    final klien = KlienApi();
    return SesiViewModel(
      RepositoriAuthImpl(
        simulasi == null
            ? ServiceAuthApi(klien)
            : ServiceAuthSimulasi(simulasi),
      ),
      aman ?? const ServiceAmanPlatform(),
      bisaDaftar: simulasi == null,
      buatRepoLaporan: (token, sesiDitolak) => RepositoriLaporanImpl(
        simulasi == null
            ? ServiceLaporanApi(klien, token: token, sesiDitolak: sesiDitolak)
            : ServiceLaporanSimulasi(
                simulasi,
                token: token,
                sesiDitolak: sesiDitolak,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Lapor Fasilitas Kampus',
    theme: temaAplikasi(),
    home: GerbangSesi(buatSesi: _rakit),
  );
}
