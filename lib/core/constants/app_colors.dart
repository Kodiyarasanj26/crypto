import 'package:flutter/material.dart';

/// Centralized semantic color palette for both dark and light themes.
abstract final class AppColors {
  // Brand & Accent
  static const Color primary = Color(0xFF3861FB);
  static const Color secondary = Color(0xFF16C784);

  // Market Trend Colors
  static const Color bullish = Color(0xFF16C784);
  static const Color bullishSurface = Color(0x1F16C784);
  static const Color bearish = Color(0xFFEA3943);
  static const Color bearishSurface = Color(0x1FEA3943);
  static const Color warning = Color(0xFFF5A623);

  // Dark Palette
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceElevated = Color(0xFF1F2630);
  static const Color darkBorder = Color(0xFF2B323D);
  static const Color darkTextPrimary = Color(0xFFF0F6FC);
  static const Color darkTextSecondary = Color(0xFF8B949E);

  // Light Palette
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEF2F6);
  static const Color lightBorder = Color(0xFFD0D7DE);
  static const Color lightTextPrimary = Color(0xFF1F2328);
  static const Color lightTextSecondary = Color(0xFF57606A);

  // Dominance & Chart Accents
  static const Color btcAccent = Color(0xFFF7931A);
  static const Color ethAccent = Color(0xFF627EEA);
  static const Color othersAccent = Color(0xFF6E7681);
  static const Color watchlistStar = Color(0xFFF5B400);

  // Shimmer Colors
  static const Color shimmerBaseDark = Color(0xFF1F2630);
  static const Color shimmerHighlightDark = Color(0xFF2D3644);
  static const Color shimmerBaseLight = Color(0xFFE6EAF0);
  static const Color shimmerHighlightLight = Color(0xFFF4F6F9);
}
