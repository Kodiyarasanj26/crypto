import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFormatters', () {
    test('formats large, standard, and micro-cap prices with dynamic precision', () {
      expect(AppFormatters.formatPrice(0), '\$0.00');
      expect(AppFormatters.formatPrice(95420.15), '\$95,420.15');
      expect(AppFormatters.formatPrice(2.38), '\$2.38');
      expect(AppFormatters.formatPrice(0.342), '\$0.3420');
      expect(AppFormatters.formatPrice(0.000412), '\$0.000412');
      expect(AppFormatters.formatPrice(0.0000184), '\$0.00001840');
    });

    test('formats compact currency and supply figures', () {
      expect(
        AppFormatters.formatCompactCurrency(1889400000000),
        '\$1.89T',
      );
      expect(
        AppFormatters.formatCompactCurrency(48250000000),
        '\$48.25B',
      );
      expect(
        AppFormatters.formatCompactCurrency(null),
        AppStrings.notAvailable,
      );
      expect(
        AppFormatters.formatSupply(19800450, symbol: 'btc'),
        '19.80M BTC',
      );
    });

    test('formats percentage with optional sign', () {
      expect(AppFormatters.formatPercentage(4.59), '+4.59%');
      expect(AppFormatters.formatPercentage(-1.18), '-1.18%');
      expect(
        AppFormatters.formatPercentage(-3.42, includeSign: false),
        '-3.42%',
      );
    });
  });
}
