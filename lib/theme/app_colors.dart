import 'package:flutter/material.dart';

/// Palet warna terpusat untuk mode terang dan gelap.
class AppColors {
  AppColors._();

  // Accent (dipakai kedua mode)
  static const Color accent = Color(0xFFFF9F0A);

  // ---------- Light Mode ----------
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightDisplayBg = Color(0xFFFFFFFF);
  static const Color lightNumberBg = Color(0xFFFFFFFF);
  static const Color lightFunctionBg = Color(0xFFE5E5EA);
  static const Color lightOperatorBg = Color(0xFFFF9F0A);
  static const Color lightEqualBg = Color(0xFFFF9F0A);
  static const Color lightTextPrimary = Color(0xFF1C1C1E);
  static const Color lightTextSecondary = Color(0xFF8E8E93);

  // ---------- Dark Mode ----------
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkDisplayBg = Color(0xFF1C1C1E);
  static const Color darkNumberBg = Color(0xFF333333);
  static const Color darkFunctionBg = Color(0xFF505050);
  static const Color darkOperatorBg = Color(0xFFFF9F0A);
  static const Color darkEqualBg = Color(0xFFFF9F0A);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF8E8E93);
}
