import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/di/injection_container.dart';
import 'package:crypto_currency/core/security/secure_key_storage.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Secure credential modal storing the user's Binance API key in hardware-backed
/// Keystore / Keychain via [SecureKeyStorage].
class ApiKeyVaultDialog extends StatefulWidget {
  const ApiKeyVaultDialog({super.key, this.keyStorage});

  final SecureKeyStorage? keyStorage;

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<MarketsBloc>(),
        child: const ApiKeyVaultDialog(),
      ),
    );
  }

  @override
  State<ApiKeyVaultDialog> createState() => _ApiKeyVaultDialogState();
}

class _ApiKeyVaultDialogState extends State<ApiKeyVaultDialog> {
  final TextEditingController _controller = TextEditingController();
  late final SecureKeyStorage _storage =
      widget.keyStorage ?? sl<SecureKeyStorage>();

  String? _maskedKey;
  bool _isLoading = true;
  bool _obscureInput = true;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final key = await _storage.getBinanceApiKey();
    if (!mounted) return;
    setState(() {
      _maskedKey =
          key != null ? FlutterSecureKeyStorageImpl.maskKey(key) : null;
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) return;

    await _storage.saveBinanceApiKey(value);
    if (!mounted) return;

    context.read<MarketsBloc>().add(const MarketsRefreshed());
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.apiKeySavedMessage)),
    );
  }

  Future<void> _delete() async {
    await _storage.deleteBinanceApiKey();
    if (!mounted) return;

    context.read<MarketsBloc>().add(const MarketsRefreshed());
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.apiKeyRemovedMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.bullish),
          SizedBox(width: AppSizes.xs),
          Expanded(child: Text(AppStrings.apiKeyVaultTitle)),
        ],
      ),
      content: _isLoading
          ? const SizedBox(
              height: 64,
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.apiKeyVaultDescription,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSizes.sm),
                    decoration: BoxDecoration(
                      color: (_maskedKey != null
                              ? AppColors.bullish
                              : AppColors.warning)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Text(
                      _maskedKey != null
                          ? '${AppStrings.apiKeySavedStatus}: $_maskedKey'
                          : AppStrings.apiKeyNotSetStatus,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _maskedKey != null
                            ? AppColors.bullish
                            : AppColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  TextField(
                    controller: _controller,
                    obscureText: _obscureInput,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      hintText: AppStrings.apiKeyInputHint,
                      prefixIcon: const Icon(Icons.vpn_key_outlined),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _obscureInput = !_obscureInput);
                        },
                        icon: Icon(
                          _obscureInput
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      actions: [
        if (_maskedKey != null)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: AppColors.bearish),
            child: const Text(AppStrings.removeKey),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.close),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text(AppStrings.saveKey),
        ),
      ],
    );
  }
}
