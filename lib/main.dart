import 'package:flutter/material.dart';

import 'core/tema.dart';
import 'features/auth/gerbang_sesi.dart';

void main() => runApp(
  MaterialApp(
    title: 'Lapor Fasilitas Kampus',
    theme: temaAplikasi(),
    home: const GerbangSesi(),
  ),
);
