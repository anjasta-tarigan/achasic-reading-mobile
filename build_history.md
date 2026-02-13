# Build History — Baca Komik

## Project Purpose

A Flutter WebView wrapper for **komiku.org** that provides an ad-free comic reading experience with data usage tracking and persistent notification support.

## Tech Stack

- **Framework**: Flutter 3.x (Dart SDK ^3.11.0)
- **State Management**: StatefulWidget (no external SM library; project scope is single-screen WebView)
- **WebView**: `webview_flutter` ^4.10.0 + `webview_flutter_android` ^4.3.0
- **Notifications**: `flutter_local_notifications` ^18.0.1
- **Icons**: `flutter_launcher_icons` ^0.14.3
- **Linting**: `flutter_lints` ^6.0.0

## Architectural Decisions

| Decision                                    | Rationale                                                                                                            |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| StatefulWidget over Riverpod/Bloc           | Single-screen app with minimal state; adding a SM library would violate YAGNI                                        |
| Abstract Repository interfaces in `domain/` | DIP compliance — data layer implements domain contracts                                                              |
| JS-based ad blocking with MutationObserver  | Client-side removal without proxy; safe selectors avoid breaking site layout                                         |
| Native Kotlin foreground service            | Android requires foreground service for persistent notifications; TrafficStats for accurate per-UID data measurement |
| MethodChannel bridge                        | Clean separation between Dart logic and native Android service                                                       |
| CustomPainter splash screen                 | Lightweight animated cosmic visuals without heavy animation libraries                                                |
| Edge-to-edge system UI                      | Modern Android UX with transparent status/nav bars                                                                   |
| JS pull-to-refresh                          | Native pull-to-refresh not available in webview_flutter; touchstart/touchmove detection provides equivalent UX       |

## Modified Files

| File                                        | Rationale                                                                     |
| ------------------------------------------- | ----------------------------------------------------------------------------- |
| `pubspec.yaml`                              | Dependencies, assets, app metadata                                            |
| `analysis_options.yaml`                     | Strict linter rules per guidelines                                            |
| `flutter_launcher_icons.yaml`               | Icon generation config with adaptive icon support                             |
| `android/app/build.gradle.kts`              | minSdk 21, Kotlin 17 target                                                   |
| `android/app/src/main/AndroidManifest.xml`  | Internet, foreground service, notification permissions; app name "Baca Komik" |
| `android/.../MainActivity.kt`               | MethodChannel handler for usage tracking bridge                               |
| `android/.../UsageTrackingService.kt`       | Foreground service with TrafficStats monitoring                               |
| `lib/core/constants.dart`                   | Global constants (URLs, channel names, thresholds)                            |
| `lib/core/colors.dart`                      | Cosmic color palette derived from logo                                        |
| `lib/core/theme.dart`                       | Material 3 dark theme                                                         |
| `lib/core/formatters.dart`                  | Byte/duration formatting utilities                                            |
| `lib/domain/ad_block_repository.dart`       | Abstract interface for ad blocking                                            |
| `lib/domain/notification_repository.dart`   | Abstract interface for notifications                                          |
| `lib/domain/usage_tracking_repository.dart` | Abstract interface for usage tracking                                         |
| `lib/data/ad_block_service.dart`            | JS injection with MutationObserver + safe selectors                           |
| `lib/data/notification_service.dart`        | flutter_local_notifications wrapper                                           |
| `lib/data/usage_tracking_service.dart`      | MethodChannel bridge to native Kotlin                                         |
| `lib/presentation/cosmic_painter.dart`      | CustomPainter with animated cosmic geometric shapes                           |
| `lib/presentation/splash_screen.dart`       | Animated splash with logo, brand text, loading indicator                      |
| `lib/presentation/home_screen.dart`         | Full-screen WebView, edge-swipe nav, JS pull-to-refresh, double-back-to-exit  |
| `lib/main.dart`                             | MaterialApp shell, edge-to-edge mode, splash→home flow                        |

## Performance Considerations

- `prefer_const_constructors` enforced throughout for widget tree optimization
- Ad blocker uses `display:none` + `height:0` instead of DOM removal to avoid layout thrash
- MutationObserver scoped to `document.body` with `childList + subtree` only
- Usage polling at 30-second intervals to minimize battery impact
- Foreground service uses `IMPORTANCE_LOW` to avoid user disruption
- WebView hardware acceleration enabled via AndroidManifest
