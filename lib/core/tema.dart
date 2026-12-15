import 'package:flutter/material.dart';

/// Tema bersama untuk seluruh aplikasi (dipakai Bagian B dan C).
ThemeData temaAplikasi() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5FA8)),
);
