import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reading_apps/core/colors.dart';
import 'package:reading_apps/core/constants.dart';
import 'package:reading_apps/data/ad_block_service.dart';
import 'package:reading_apps/data/notification_service.dart';
import 'package:reading_apps/data/shake_detector.dart';
import 'package:reading_apps/data/url_settings_service.dart';
import 'package:reading_apps/data/usage_tracking_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:reading_apps/core/formatters.dart';
import 'package:reading_apps/presentation/settings_bottom_sheet.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late WebViewController _webViewController;
  final AdBlockService _adBlockService = AdBlockService();
  final NotificationService _notificationService = NotificationService();
  final UsageTrackingService _usageTrackingService = UsageTrackingService();
  final UrlSettingsService _urlSettingsService = UrlSettingsService();
  late final ShakeDetector _shakeDetector;

  bool _isInitialized = false;
  bool _isLoading = true;
  int _loadingProgress = 0;
  DateTime? _lastBackPress;
  Timer? _usageTimer;
  bool _isOnHomePage = true;
  String _activeBaseUrl = kBaseUrl;
  bool _isBottomSheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shakeDetector = ShakeDetector(onShake: _onShake);
    _loadSavedUrlAndInit();
  }

  Future<void> _loadSavedUrlAndInit() async {
    final savedUrl = await _urlSettingsService.getBaseUrl();
    setState(() {
      _activeBaseUrl = savedUrl;
    });
    _initWebView(savedUrl);
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
    _initServices();
    _shakeDetector.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shakeDetector.stop();
    _usageTimer?.cancel();
    _usageTrackingService.stopTracking();
    _notificationService.cancelNotification(kNotificationId);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _updateUsageNotification();
    }
  }

  void _initWebView(String baseUrl) {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: _onPageStarted,
          onProgress: _onProgress,
          onPageFinished: _onPageFinished,
          onWebResourceError: _onWebResourceError,
          onHttpError: _onHttpError,
          onNavigationRequest: _onNavigationRequest,
        ),
      )
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 13) '
        'AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/120.0.0.0 Mobile Safari/537.36',
      )
      ..setOnJavaScriptAlertDialog((request) async {
        return;
      })
      ..loadRequest(Uri.parse(baseUrl));

    // Enable media autoplay and permissions on Android.
    if (Platform.isAndroid) {
      final androidController =
          _webViewController.platform as AndroidWebViewController;
      androidController.setMediaPlaybackRequiresUserGesture(false);
      androidController.setOnShowFileSelector((params) async => []);
    }
  }

  Future<void> _initServices() async {
    await _notificationService.initialize();
    await _requestNotificationPermission();
    await _usageTrackingService.startTracking();
    _startUsagePolling();
  }

  Future<void> _requestNotificationPermission() async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      final androidPlugin = _notificationService.plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
    } on Exception catch (e) {
      debugPrint('Notification permission error: $e');
    }
  }

  void _startUsagePolling() {
    _usageTimer = Timer.periodic(
      const Duration(seconds: kUsageUpdateIntervalSec),
      (_) => _updateUsageNotification(),
    );
  }

  Future<void> _updateUsageNotification() async {
    try {
      final usage = await _usageTrackingService.getUsageData();
      final received = usage['bytesReceived'] ?? 0;
      final transmitted = usage['bytesTransmitted'] ?? 0;
      final durationSec = usage['sessionDurationSec'] ?? 0;

      final totalBytes = received + transmitted;
      final duration = Duration(seconds: durationSec);

      await _notificationService.showUsageNotification(
        title: '$kAppName - Aktif',
        body:
            'Data: ${formatBytes(totalBytes)} | '
            'Waktu: ${formatDuration(duration)}',
      );
    } on Exception catch (e) {
      debugPrint('Usage notification error: $e');
    }
  }

  void _onPageStarted(String url) {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadingProgress = 0;
        _isOnHomePage = _checkIsHomePage(url);
      });
    }
  }

  void _onProgress(int progress) {
    if (mounted) {
      setState(() {
        _loadingProgress = progress;
      });
    }
  }

  void _onPageFinished(String url) {
    if (mounted) {
      setState(() {
        _isLoading = false;
        _isOnHomePage = _checkIsHomePage(url);
      });
    }
    _injectAdBlocker();
    _injectPullToRefresh();
  }

  bool _checkIsHomePage(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return false;
    }
    final baseUri = Uri.tryParse(_activeBaseUrl);
    if (baseUri == null) {
      return false;
    }
    return uri.host == baseUri.host && (uri.path == '/' || uri.path.isEmpty);
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final requestUri = Uri.tryParse(request.url);
    final baseUri = Uri.tryParse(_activeBaseUrl);
    if (requestUri == null || baseUri == null) {
      return NavigationDecision.navigate;
    }

    final baseHost = baseUri.host.replaceFirst('www.', '');
    final requestHost = requestUri.host.replaceFirst('www.', '');

    // Allow same-domain navigation.
    if (requestHost == baseHost || requestHost.endsWith('.$baseHost')) {
      return NavigationDecision.navigate;
    }

    // Allow known safe schemes (tel, mailto, etc.).
    final safeSchemes = {'tel', 'mailto', 'sms'};
    if (safeSchemes.contains(requestUri.scheme)) {
      return NavigationDecision.navigate;
    }

    // Allow CDN / image / asset hosts commonly used by
    // the site (adjust as needed).
    final allowedHosts = {
      'cdn.komiku.org',
      'cdn.komiku.ch',
      'cdn.komiku.id',
      'i.imgur.com',
    };
    if (allowedHosts.contains(requestHost)) {
      return NavigationDecision.navigate;
    }

    // Allow OAuth / login provider domains.
    final authHosts = {
      'accounts.google.com',
      'www.facebook.com',
      'facebook.com',
      'api.twitter.com',
      'twitter.com',
      'x.com',
      'appleid.apple.com',
      'github.com',
      'discord.com',
      'login.microsoftonline.com',
      'oauth.vk.com',
    };
    if (authHosts.contains(requestHost)) {
      return NavigationDecision.navigate;
    }

    // Allow Firebase Auth handler domains
    // (e.g. komiku-plus.firebaseapp.com/__/auth/...).
    if (requestHost.endsWith('.firebaseapp.com') ||
        requestHost.endsWith('.firebaseio.com') ||
        requestHost.endsWith('.googleapis.com')) {
      return NavigationDecision.navigate;
    }

    // Allow login-related paths on any host
    // (e.g. /oauth, /login, /auth, /signin).
    final authPaths = [
      '/oauth',
      '/login',
      '/auth',
      '/signin',
      '/sso',
      '/__/auth',
    ];
    final isAuthPath = authPaths.any((p) => requestUri.path.startsWith(p));
    if (isAuthPath) {
      return NavigationDecision.navigate;
    }

    debugPrint('Blocked redirect to: ${request.url}');
    return NavigationDecision.prevent;
  }

  void _onWebResourceError(WebResourceError error) {
    debugPrint(
      'WebResourceError: ${error.errorCode} '
      '${error.description}',
    );
    // SSL/connection reset errors (-101, -6, -21)
    // Try resolving an alternate domain automatically.
    final sslErrors = {-101, -6, -21, -12, -202};
    if (sslErrors.contains(error.errorCode) &&
        (error.isForMainFrame ?? false)) {
      _tryResolveFallbackDomain();
    }
  }

  void _onHttpError(HttpResponseError error) {
    debugPrint(
      'HttpError: ${error.response?.statusCode} '
      '${error.response?.uri}',
    );
  }

  Future<void> _tryResolveFallbackDomain() async {
    final resolved = await _urlSettingsService.resolveWorkingUrl(
      _activeBaseUrl,
    );
    if (resolved != _activeBaseUrl && mounted) {
      await _urlSettingsService.setBaseUrl(resolved);
      setState(() {
        _activeBaseUrl = resolved;
      });
      _webViewController.loadRequest(Uri.parse(resolved));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Domain dialihkan ke $resolved'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _onShake() {
    if (_isBottomSheetOpen) {
      return;
    }
    _showSettingsSheet();
  }

  void _showSettingsSheet() {
    setState(() {
      _isBottomSheetOpen = true;
    });
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SettingsBottomSheet(
          currentUrl: _activeBaseUrl,
          onUrlChanged: _onUrlChanged,
        );
      },
    ).whenComplete(() {
      setState(() {
        _isBottomSheetOpen = false;
      });
    });
  }

  void _onUrlChanged(String newUrl) {
    // Re-create WebView to fully clear back/forward
    // history so swipe-back won't go to old URL.
    _initWebView(newUrl);
    setState(() {
      _activeBaseUrl = newUrl;
    });
  }

  Future<void> _injectAdBlocker() async {
    final script = _adBlockService.getInjectionScript();
    await _webViewController.runJavaScript(script);
  }

  Future<void> _injectPullToRefresh() async {
    const script = '''
(function() {
  var startY = 0;
  var pulling = false;
  document.addEventListener('touchstart', function(e) {
    if (window.scrollY === 0) {
      startY = e.touches[0].clientY;
      pulling = true;
    }
  }, {passive: true});
  document.addEventListener('touchmove', function(e) {
    if (!pulling) return;
    var diff = e.touches[0].clientY - startY;
    if (diff > 120 && window.scrollY === 0) {
      pulling = false;
      window.location.reload();
    }
  }, {passive: true});
  document.addEventListener('touchend', function() {
    pulling = false;
  }, {passive: true});
})();
''';
    await _webViewController.runJavaScript(script);
  }

  Future<bool> _handleBackPress() async {
    if (await _webViewController.canGoBack()) {
      await _webViewController.goBack();
      return false;
    }

    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!).inMilliseconds < kDoubleTapExitMs) {
      return true;
    }

    _lastBackPress = now;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tekan sekali lagi untuk keluar'),
          duration: Duration(milliseconds: kDoubleTapExitMs),
        ),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          return;
        }
        final shouldPop = await _handleBackPress();
        if (shouldPop && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: !_isInitialized
          ? const Scaffold(
              backgroundColor: AppColors.deepNavy,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.stellarCyan),
              ),
            )
          : Scaffold(
              backgroundColor: AppColors.deepNavy,
              floatingActionButton: _isOnHomePage
                  ? null
                  : FloatingActionButton(
                      mini: true,
                      backgroundColor: AppColors.stellarCyan.withValues(
                        alpha: 0.85,
                      ),
                      onPressed: () {
                        _webViewController.loadRequest(
                          Uri.parse(_activeBaseUrl),
                        );
                      },
                      child: const Icon(
                        Icons.home_rounded,
                        color: AppColors.deepNavy,
                      ),
                    ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              body: Stack(
                children: [_buildSwipeNavigation(), _buildLoadingBar()],
              ),
            ),
    ); // PopScope
  }

  Widget _buildSwipeNavigation() {
    return SafeArea(
      child: Stack(
        children: [
          WebViewWidget(controller: _webViewController),
          _buildEdgeSwipe(
            alignment: Alignment.centerLeft,
            onSwipe: () => _webViewController.goBack(),
            isForward: false,
          ),
          _buildEdgeSwipe(
            alignment: Alignment.centerRight,
            onSwipe: () => _webViewController.goForward(),
            isForward: true,
          ),
        ],
      ),
    );
  }

  Widget _buildEdgeSwipe({
    required Alignment alignment,
    required VoidCallback onSwipe,
    required bool isForward,
  }) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          final triggered = isForward
              ? velocity < -kSwipeThreshold
              : velocity > kSwipeThreshold;
          if (triggered) {
            onSwipe();
          }
        },
        child: const SizedBox(width: kSwipeEdgeWidth, height: double.infinity),
      ),
    );
  }

  Widget _buildLoadingBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: AnimatedOpacity(
          opacity: _isLoading ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: LinearProgressIndicator(
            value: _loadingProgress / 100,
            backgroundColor: AppColors.transparent,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.stellarCyan,
            ),
            minHeight: 2,
          ),
        ),
      ),
    );
  }
}
