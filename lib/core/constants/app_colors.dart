import 'package:flutter/material.dart';

/// Centralized semantic color palette inspired by Binance & Binomo terminals.
abstract final class AppColors {
  // Brand & Accent (Binance Gold + Pro Indigo)
  static const Color primary = Color(0xFFFCD535);
  static const Color primaryInk = Color(0xFF181A20);
  static const Color accentBlue = Color(0xFF3861FB);
  static const Color secondary = Color(0xFF0ECB81);

  // Market Trend Colors
  static const Color bullish = Color(0xFF0ECB81);
  static const Color bullishSurface = Color(0x1F0ECB81);
  static const Color bearish = Color(0xFFF6465D);
  static const Color bearishSurface = Color(0x1FF6465D);
  static const Color warning = Color(0xFFF0B90B);

  // Dark Terminal Palette
  static const Color darkBackground = Color(0xFF0B0E11);
  static const Color darkSurface = Color(0xFF181A20);
  static const Color darkSurfaceElevated = Color(0xFF202630);
  static const Color darkBorder = Color(0xFF2B3139);
  static const Color darkTextPrimary = Color(0xFFEAECEF);
  static const Color darkTextSecondary = Color(0xFF848E9C);

  // Light Palette
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEDF1F5);
  static const Color lightBorder = Color(0xFFE1E6EC);
  static const Color lightTextPrimary = Color(0xFF1E2329);
  static const Color lightTextSecondary = Color(0xFF707A8A);

  // Dominance & Chart Accents
  static const Color btcAccent = Color(0xFFF7931A);
  static const Color ethAccent = Color(0xFF627EEA);
  static const Color othersAccent = Color(0xFF5E6673);
  static const Color movingAverage = Color(0xFFF0B90B);
  static const Color watchlistStar = Color(0xFFFCD535);

  // Shimmer Colors
  static const Color shimmerBaseDark = Color(0xFF1E2329);
  static const Color shimmerHighlightDark = Color(0xFF2B3139);
  static const Color shimmerBaseLight = Color(0xFFE6EAF0);
  static const Color shimmerHighlightLight = Color(0xFFF4F6F9);
}
