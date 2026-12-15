import 'dart:io';

import 'package:flutter/material.dart';

/// Menampilkan foto dari path berkas lokal, atau dari URL (http/blob) bila
/// nanti server menyimpan foto. Path blob: dipakai saat aplikasi jalan di web.
class FotoLaporan extends StatelessWidget {
  const FotoLaporan({
    super.key,
    required this.sumber,
    this.lebar,
    this.tinggi,
  });

  final String sumber;
  final double? lebar;
  final double? tinggi;

  bool get _daring => sumber.startsWith('http') || sumber.startsWith('blob:');

  @override
  Widget build(BuildContext context) {
    Widget galat(BuildContext context, Object error, StackTrace? jejak) =>
        SizedBox(
          width: lebar,
          height: tinggi,
          child: const Center(child: Icon(Icons.broken_image, size: 40)),
        );

    if (_daring) {
      return Image.network(
        sumber,
        width: lebar,
        height: tinggi,
        fit: BoxFit.cover,
        errorBuilder: galat,
      );
    }
    return Image.file(
      File(sumber),
      width: lebar,
      height: tinggi,
      fit: BoxFit.cover,
      errorBuilder: galat,
    );
  }
}
