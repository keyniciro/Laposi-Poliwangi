import 'package:flutter/material.dart';

import '../../models/laporan.dart';

Color warnaStatus(StatusLaporan s) => switch (s) {
  StatusLaporan.menunggu => Colors.orange,
  StatusLaporan.diproses => Colors.blue,
  StatusLaporan.selesai => Colors.green,
  StatusLaporan.ditolak => Colors.red,
};

/// Lencana kecil berwarna untuk menampilkan status laporan.
class LencanaStatus extends StatelessWidget {
  const LencanaStatus({super.key, required this.status});

  final StatusLaporan status;

  @override
  Widget build(BuildContext context) {
    final (Color latar, Color teks) = switch (status) {
      StatusLaporan.menunggu => (
        Colors.orange.shade100,
        Colors.orange.shade900,
      ),
      StatusLaporan.diproses => (Colors.blue.shade100, Colors.blue.shade900),
      StatusLaporan.selesai => (Colors.green.shade100, Colors.green.shade900),
      StatusLaporan.ditolak => (Colors.red.shade100, Colors.red.shade900),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: teks,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
