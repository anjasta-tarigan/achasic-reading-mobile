import 'package:flutter/material.dart';
import 'package:reading_apps/core/colors.dart';
import 'package:reading_apps/core/constants.dart';
import 'package:reading_apps/data/url_settings_service.dart';

class SettingsBottomSheet extends StatefulWidget {
  const SettingsBottomSheet({
    required this.currentUrl,
    required this.onUrlChanged,
    super.key,
  });

  final String currentUrl;
  final ValueChanged<String> onUrlChanged;

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  late final TextEditingController _urlController;
  final UrlSettingsService _urlService = UrlSettingsService();
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.currentUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    final rawInput = _urlController.text.trim();
    if (!_urlService.isValidUrl(rawInput)) {
      setState(() {
        _errorText = 'URL tidak valid';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final resolvedUrl = await _urlService.resolveWorkingUrl(rawInput);

    await _urlService.setBaseUrl(resolvedUrl);
    widget.onUrlChanged(resolvedUrl);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _resetToDefault() async {
    await _urlService.resetToDefault();
    _urlController.text = kBaseUrl;
    widget.onUrlChanged(kBaseUrl);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.cosmicBlue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dimStar,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.settings_rounded,
                color: AppColors.stellarCyan,
                size: 22,
              ),
              const SizedBox(width: 8),
              const Text(
                'Pengaturan',
                style: TextStyle(
                  color: AppColors.starWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                'Goyangkan untuk membuka',
                style: TextStyle(
                  color: AppColors.starWhite.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'URL Halaman Utama',
            style: TextStyle(
              color: AppColors.dimStar,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'https:// otomatis ditambahkan',
            style: TextStyle(
              color: AppColors.starWhite.withValues(alpha: 0.3),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            style: const TextStyle(color: AppColors.starWhite, fontSize: 14),
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'contoh.com',
              hintStyle: TextStyle(
                color: AppColors.starWhite.withValues(alpha: 0.3),
              ),
              errorText: _errorText,
              filled: true,
              fillColor: AppColors.deepNavy,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.stellarCyan,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: IconButton(
                icon: const Icon(
                  Icons.clear_rounded,
                  color: AppColors.dimStar,
                  size: 20,
                ),
                onPressed: () {
                  _urlController.clear();
                },
              ),
            ),
            onChanged: (_) {
              if (_errorText != null) {
                setState(() {
                  _errorText = null;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetToDefault,
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.dimStar,
                    side: const BorderSide(color: AppColors.dimStar),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveUrl,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.deepNavy,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 18),
                  label: Text(_isSaving ? 'Memeriksa...' : 'Simpan & Muat'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.stellarCyan,
                    foregroundColor: AppColors.deepNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
