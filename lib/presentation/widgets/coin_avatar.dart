import 'package:cached_network_image/cached_network_image.dart';
import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Reusable circular coin icon with graceful symbol fallback.
class CoinAvatar extends StatelessWidget {
  const CoinAvatar({
    super.key,
    required this.imageUrl,
    required this.symbol,
    this.size = AppSizes.coinIconMd,
  });

  final String imageUrl;
  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primary.withValues(alpha: 0.16),
      child: Text(
        symbol.isNotEmpty
            ? symbol.substring(0, symbol.length.clamp(1, 3)).toUpperCase()
            : '?',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (imageUrl.isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}
