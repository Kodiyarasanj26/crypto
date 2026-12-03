import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureKeyStorage {
  Future<void> saveBinanceApiKey(String apiKey);
  Future<String?> getBinanceApiKey();
  Future<void> deleteBinanceApiKey();
  Future<bool> hasBinanceApiKey();
  Future<void> seedFromEnvironmentIfPresent();
}

/// Stores sensitive API credentials in hardware-backed encrypted storage
/// (Android EncryptedSharedPreferences + Keystore, iOS Keychain).
class FlutterSecureKeyStorageImpl implements SecureKeyStorage {
  FlutterSecureKeyStorageImpl({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String _binanceApiKeySlot = 'binance_api_key_v1';
  static const String _envBinanceKey =
      String.fromEnvironment('BINANCE_API_KEY');

  final FlutterSecureStorage _storage;

  @override
  Future<void> saveBinanceApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await deleteBinanceApiKey();
      return;
    }
    await _storage.write(key: _binanceApiKeySlot, value: trimmed);
  }

  @override
  Future<String?> getBinanceApiKey() async {
    final value = await _storage.read(key: _binanceApiKeySlot);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  @override
  Future<void> deleteBinanceApiKey() async {
    await _storage.delete(key: _binanceApiKeySlot);
  }

  @override
  Future<bool> hasBinanceApiKey() async {
    final key = await getBinanceApiKey();
    return key != null && key.isNotEmpty;
  }

  /// Optionally imports a key provided via `--dart-define-from-file=secrets.json`
  /// on first run and persists it into encrypted device storage.
  @override
  Future<void> seedFromEnvironmentIfPresent() async {
    if (_envBinanceKey.trim().isEmpty) return;
    final existing = await getBinanceApiKey();
    if (existing == null) {
      await saveBinanceApiKey(_envBinanceKey);
    }
  }

  /// Returns a safe display mask (e.g. `7PYQ••••••vB6H`) without exposing the secret.
  static String maskKey(String key) {
    final trimmed = key.trim();
    if (trimmed.length <= 8) return '••••••••';
    final prefix = trimmed.substring(0, 4);
    final suffix = trimmed.substring(trimmed.length - 4);
    return '$prefix••••••••$suffix';
  }
}
