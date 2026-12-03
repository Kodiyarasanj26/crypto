import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:intl/intl.dart';

/// Centralized number, currency, percentage, and date formatting helpers.
abstract final class AppFormatters {
  static final NumberFormat _standardCurrency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final NumberFormat _integerFormat = NumberFormat.decimalPattern();

  /// Formats prices with dynamic decimal precision so micro-cap tokens
  /// (e.g. $0.0000184) do not collapse to $0.00.
  static String formatPrice(double value) {
    if (value == 0) return '\$0.00';
    final abs = value.abs();
    if (abs >= 1000) {
      return _standardCurrency.format(value);
    }
    if (abs >= 1) {
      return '\$${value.toStringAsFixed(2)}';
    }
    if (abs >= 0.01) {
      return '\$${value.toStringAsFixed(4)}';
    }
    if (abs >= 0.0001) {
      return '\$${value.toStringAsFixed(6)}';
    }
    return '\$${value.toStringAsFixed(8)}';
  }

  /// Formats large dollar figures compactly (e.g. $1.89T, $48.25B, $960.00M).
  static String formatCompactCurrency(double? value) {
    if (value == null || value <= 0) return AppStrings.notAvailable;
    return _formatCompact(value, prefix: '\$');
  }

  /// Formats large token supply counts compactly (e.g. 19.80M BTC).
  static String formatSupply(double? value, {String? symbol}) {
    if (value == null || value <= 0) return AppStrings.notAvailable;
    final compact = _formatCompact(value);
    if (symbol == null || symbol.isEmpty) return compact;
    return '$compact ${symbol.toUpperCase()}';
  }

  static String formatCount(int value) => _integerFormat.format(value);

  static String formatPercentage(double value, {bool includeSign = true}) {
    final sign = includeSign && value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  static String formatChartDate(int timestampMs, {required int days}) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    if (days <= 1) {
      return DateFormat('HH:mm').format(date);
    }
    if (days <= 30) {
      return DateFormat('MMM d, HH:mm').format(date);
    }
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String _formatCompact(double value, {String prefix = ''}) {
    final abs = value.abs();
    if (abs >= 1e12) {
      return '$prefix${(value / 1e12).toStringAsFixed(2)}T';
    }
    if (abs >= 1e9) {
      return '$prefix${(value / 1e9).toStringAsFixed(2)}B';
    }
    if (abs >= 1e6) {
      return '$prefix${(value / 1e6).toStringAsFixed(2)}M';
    }
    if (abs >= 1e3) {
      return '$prefix${(value / 1e3).toStringAsFixed(2)}K';
    }
    return '$prefix${value.toStringAsFixed(2)}';
  }
}
