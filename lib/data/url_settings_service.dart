import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_apps/core/constants.dart';

class UrlSettingsService {
  static const _key = 'custom_base_url';

  static const List<String> _tldVariants = [
    '.org',
    '.ch',
    '.id',
    '.com',
    '.net',
    '.me',
  ];

  SharedPreferences? _prefs;

  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<String> getBaseUrl() async {
    await _ensureInitialized();
    return _prefs?.getString(_key) ?? kBaseUrl;
  }

  Future<void> setBaseUrl(String url) async {
    await _ensureInitialized();
    await _prefs?.setString(_key, url);
  }

  Future<void> resetToDefault() async {
    await _ensureInitialized();
    await _prefs?.remove(_key);
  }

  String normalizeUrl(String input) {
    var url = input.trim();
    if (url.isEmpty) {
      return url;
    }
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  bool isValidUrl(String url) {
    final normalized = normalizeUrl(url);
    final uri = Uri.tryParse(normalized);
    if (uri == null) {
      return false;
    }
    return uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        uri.host.contains('.');
  }

  /// Tries the given URL first, then attempts
  /// alternate TLDs if the domain is unreachable.
  Future<String> resolveWorkingUrl(String input) async {
    final normalized = normalizeUrl(input);
    if (await _canReach(normalized)) {
      return normalized;
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null) {
      return normalized;
    }

    final host = uri.host;
    final baseName = _stripTld(host);
    if (baseName.isEmpty) {
      return normalized;
    }

    for (final tld in _tldVariants) {
      final candidate = uri.replace(host: '$baseName$tld').toString();
      if (candidate == normalized) {
        continue;
      }
      if (await _canReach(candidate)) {
        return candidate;
      }
    }

    return normalized;
  }

  String _stripTld(String host) {
    final dotIndex = host.lastIndexOf('.');
    if (dotIndex <= 0) {
      return '';
    }
    return host.substring(0, dotIndex);
  }

  Future<bool> _canReach(String url) async {
    try {
      final uri = Uri.parse(url);
      // First check DNS resolves.
      final lookup = await InternetAddress.lookup(
        uri.host,
      ).timeout(const Duration(seconds: 3));
      if (lookup.isEmpty || lookup.first.rawAddress.isEmpty) {
        return false;
      }
      // Then verify the server actually accepts connections.
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5)
        ..badCertificateCallback = (cert, host, port) => true;
      try {
        final request = await client
            .headUrl(uri)
            .timeout(const Duration(seconds: 5));
        final response = await request.close().timeout(
          const Duration(seconds: 5),
        );
        await response.drain<void>();
        // Any response (even 4xx) means the server is alive.
        return response.statusCode < 500;
      } finally {
        client.close(force: true);
      }
    } on Exception {
      return false;
    }
  }
}
