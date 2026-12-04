# CryptoPulse — CoinGecko-Style Crypto Research App

A Flutter cryptocurrency market research application integrating directly with **CoinGecko Public REST API** and **Binance Spot API**, built with **MVVM Clean Architecture**, **BLoC**, **Dio**, hardware-backed **Encrypted Key Storage**, and a centralized design system.

---

## Architecture (`lib/`)

```text
lib/
├── main.dart                                  # App bootstrap & global MultiBlocProvider
├── core/
│   ├── config/api_config.dart                 # CoinGecko & Binance base URLs + cache TTLs
│   ├── constants/                             # Centralized AppColors, AppStrings, AppSizes
│   ├── di/injection_container.dart            # GetIt dependency injection
│   ├── error/failures.dart                    # Typed NetworkFailure / ServerFailure / CacheFailure
│   ├── network/
│   │   ├── dio_client.dart                    # Dio wrapper with redacting logger & error mapping
│   │   └── binance_api_key_interceptor.dart   # Injects X-MBX-APIKEY solely for Binance hosts
│   ├── security/secure_key_storage.dart       # Android Keystore / iOS Keychain storage
│   ├── theme/app_theme.dart                   # Material 3 Dark & Light themes
│   └── utils/app_formatters.dart              # Dynamic price precision, compact caps & supply
├── domain/
│   ├── entities/                              # Pure immutable domain entities & MarketQuery
│   └── repositories/                          # Abstract repository contracts
├── data/
│   ├── datasources/                           # CoinGecko + Binance remote & SharedPreferences local
│   ├── models/                                # JSON DTOs extending domain entities
│   └── repositories/                          # TTL-cached MarketRepositoryImpl & WatchlistRepositoryImpl
└── presentation/
    ├── blocs/                                 # MarketsBloc, CoinDetailBloc, MarketStatsBloc, WatchlistBloc, ThemeCubit
    ├── screens/                               # HomeShell, MarketsScreen, CoinDetailScreen, MarketStatsScreen, WatchlistScreen
    └── widgets/                               # Reusable CoinListTile, InteractivePriceChart, ApiKeyVaultDialog, etc.
```

---

## Highlights & Research Features
- **Compare Assets (`CompareCoinsScreen`):** Side-by-side comparison of any two coins with a normalized `%` return overlay chart (`1D`–`1Y`), market cap multiplier, liquidity ratio (`Vol / MCap`), and ATH drawdown.
- **Trading-Grade Charts:** Area + Moving Average and OHLC Candlestick modes (`1D`–`1Y`) with touch crosshair scrubbing and a 24h Low–High price range bar.

---

## API Integration & Credential Security

- **CoinGecko (`https://api.coingecko.com/api/v3`):** Market cap, rank, circulating/total/max supply, coin metadata, global stats, and charts.
- **Binance (`https://api.binance.com/api/v3` & `https://data-api.binance.vision/api/v3`):** Live 24h ticker price enrichment (`/ticker/24hr`) and historical chart fallback (`/klines`) when CoinGecko rate-limits (`429`).
- **High-Security Key Storage:**
  - API keys are **never hardcoded** in source code or committed to Git (`.gitignore` excludes `.env`, `secrets.json`, `*.key`).
  - Keys are stored on-device in **Android `EncryptedSharedPreferences` (Keystore)** / **iOS Keychain** via `flutter_secure_storage`.
  - `BinanceApiKeyInterceptor` attaches `X-MBX-APIKEY` **only** to `api.binance.com` / `data-api.binance.vision` hosts, and `DioClient` redacts the header from debug logs.
  - Tap the **Key** icon in the AppBar to store, mask-inspect, or delete your Binance API key at runtime, or pass it locally via a gitignored `secrets.json`:
    ```bash
    cp secrets.example.json secrets.json
    # Add your BINANCE_API_KEY inside secrets.json (never commit)
    flutter run --dart-define-from-file=secrets.json
    ```

---

## Running & Verification

```bash
# Install packages
flutter pub get

# Run in debug
flutter run

# Build release APK
flutter build apk --release

# Analyze & run tests
flutter analyze
flutter test
```
