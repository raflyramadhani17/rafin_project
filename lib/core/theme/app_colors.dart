import 'package:flutter/material.dart';

/// Semua warna aplikasi dikumpulkan di sini supaya mudah diganti.
class AppColors {
  AppColors._();

  // Warna utama (emerald green & dark green)
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color deepGreen = Color(0xFF022C22);
  static const Color mint = Color(0xFFD1FAE5);
  static const Color mintSoft = Color(0xFFECFDF5);

  // Netral
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF6FBF9);
  static const Color border = Color(0xFFE3EFEA);
  static const Color textPrimary = Color(0xFF0F2A22);
  static const Color textSecondary = Color(0xFF6B7F77);

  // Status
  static const Color income = Color(0xFF10B981);
  static const Color expense = Color(0xFFEF4444);
  static const Color expenseSoft = Color(0xFFFEE2E2);

  // Peringatan anggaran (mulai 80%)
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFF92400E);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGreen, emeraldDark],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [darkGreen, deepGreen],
  );
}
