# Achasic

A full-featured Flutter WebView application for reading comics, wrapping sites like [komiku.org](https://komiku.org) into a native mobile experience with ad blocking, smart domain resolution, and a cosmic-themed UI.

## Features

### Core

- **Full-screen WebView** — Unrestricted JavaScript, custom Chrome 120 User-Agent, media autoplay support
- **Ad Blocking** — CSS-selector-based JS injection removes AdSense, GPT ads, Doubleclick iframes, ad containers, and gambling/scam links. A `MutationObserver` catches dynamically-inserted ads. Login/auth elements are whitelisted
- **Navigation Guard** — Blocks redirects to external domains while whitelisting same-domain, CDN hosts, OAuth providers (Google, Facebook, Twitter/X, Apple, GitHub, Discord, Microsoft), and Firebase Auth

### Smart Domain Management

- **Configurable Base URL** — Change the home URL via a shake-triggered settings sheet. Input is auto-normalized (`https://` prepended, trailing slash stripped)
- **Domain Auto-Resolution** — When a domain is unreachable (SSL error, connection refused), automatically probes alternate TLDs (`.org`, `.ch`, `.id`, `.com`, `.net`, `.me`) via DNS + HTTP HEAD and redirects with a snackbar notification
- **URL Persistence** — Custom URL saved in `SharedPreferences`, survives app restarts

### Navigation & UX

- **Edge-Swipe Navigation** — 24 px invisible touch strips on screen edges for browser-style back/forward
- **Floating Home Button** — Mini FAB appears only when not on the home page
- **Pull-to-Refresh** — JS-based touch detection reloads the page on a >120 px downward drag at scroll top
- **Double-Back to Exit** — First back press shows a confirmation snackbar; second press within 2 s exits the app
- **Loading Progress Bar** — 2 px animated bar at the top with smooth fade-out on completion

### Monitoring

- **Usage Tracking** — Native Android foreground service tracks bytes received/transmitted and session duration via `MethodChannel`
- **Persistent Notification** — Low-priority, ongoing, silent notification showing real-time data usage and session time (updates every 10 s)

### Visual Design

- **Cosmic Dark Theme** — Material 3 dark theme with custom palette: Deep Navy, Cosmic Blue, Stellar Cyan, Nebula Purple, Star White, Cosmic Gold
- **Animated Splash Screen** — 2.5 s splash with a `CustomPainter` drawing 80 twinkling stars, orbit rings, hexagons, triangles, diamonds, and a center glow
- **Edge-to-Edge Display** — Transparent status bar and navigation bar

## Architecture

Layered architecture following SRP/DIP principles:

```
lib/
├── core/              # Shared utilities
│   ├── colors.dart         # Color palette
│   ├── constants.dart      # App-wide constants
│   ├── formatters.dart     # formatBytes(), formatDuration()
│   └── theme.dart          # Material 3 ThemeData
├── data/              # Service implementations
│   ├── ad_block_service.dart
│   ├── notification_service.dart
│   ├── shake_detector.dart
│   ├── url_settings_service.dart
│   └── usage_tracking_service.dart
├── domain/            # Abstract repository interfaces
│   ├── ad_block_repository.dart
│   ├── notification_repository.dart
│   └── usage_tracking_repository.dart
├── presentation/      # UI layer
│   ├── cosmic_painter.dart
│   ├── home_screen.dart
│   ├── settings_bottom_sheet.dart
│   └── splash_screen.dart
└── main.dart
```

## Dependencies

| Package                       | Version | Purpose                     |
| ----------------------------- | ------- | --------------------------- |
| `webview_flutter`             | ^4.10.0 | WebView widget              |
| `webview_flutter_android`     | ^4.3.0  | Android-specific controller |
| `flutter_local_notifications` | ^18.0.1 | Usage notification          |
| `sensors_plus`                | ^6.1.1  | Shake detection             |
| `shared_preferences`          | ^2.3.4  | URL persistence             |
| `flutter_lints`               | ^6.0.0  | Static analysis             |
| `flutter_launcher_icons`      | ^0.14.3 | App icon generation         |

## Android Configuration

| Setting                 | Value                              |
| ----------------------- | ---------------------------------- |
| Min SDK                 | Flutter default                    |
| Java                    | 17                                 |
| Core library desugaring | Enabled (`desugar_jdk_libs:2.1.4`) |
| Cleartext traffic       | Enabled                            |

### Permissions

`INTERNET`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `POST_NOTIFICATIONS`, `CAMERA`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`, `WAKE_LOCK`

## Getting Started

```bash
# Install dependencies
flutter pub get

# Generate app icons
dart run flutter_launcher_icons

# Build APK
flutter build apk

# Run static analysis
dart analyze
```

## License

This project is for personal/educational use.
