# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter pub get          # Install dependencies
flutter analyze          # Run linter/static analysis
flutter test             # Run all tests
flutter test test/widget_test.dart  # Run a single test file
flutter run              # Run on connected device/emulator
flutter build apk        # Build Android APK
flutter build web        # Build for web
flutter build windows    # Build for Windows
```

## Architecture

This is a Flutter conference management app for UDM (Université de Montréal), using Firebase as the backend. The architecture follows a clean layered pattern:

```
Services → Repositories → Providers → Screens → Widgets
```

**Services** (`lib/services/`) — direct Firebase SDK wrappers (auth, firestore, storage, notifications, payment). These are singletons accessed via Riverpod providers.

**Repositories** (`lib/repositories/`) — business logic layer that wraps services, exposed via Riverpod `Provider`. Keep data-fetching and mutation logic here.

**Providers** (`lib/providers/`) — Riverpod state (streams, futures, notifiers) consumed by the UI. Key providers: `authStateProvider`, `currentUserProvider`, `isAdminProvider`.

**Screens** (`lib/screens/`) — all screens use `ConsumerWidget` or `ConsumerStatefulWidget`. Organized by feature: `auth/`, `home/`, `conferences/`, `registration/`, `payment/`, `articles/`, `admin/`, `profile/`.

**Models** (`lib/models/`) — immutable data classes with Firestore `fromMap`/`toMap` serialization. `enums.dart` defines `Role`, `TypeParticipation`, `RegistrationStatus`, `ArticleStatus`, `PaymentStatus`, `PaymentMode`.

## Navigation

GoRouter is configured in `lib/config/routes.dart` via `routerProvider`. The router enforces auth-based redirects: unauthenticated users land on `/login`. The 14 routes include admin-only routes (`/admin/*`) and feature flows like `conference/:id → register-conference/:conferenceId → payment/:registrationId → receipt/:paymentId`.

## Firebase

- **Project ID**: `udm-conference`
- **Collections**: `users`, `conferences`, `registrations`, `articles`, `payments`
- Firebase is initialized in `main.dart` before `runApp`. FCM is skipped on Windows/Linux.
- Multi-platform Firebase config lives in `lib/firebase_options.dart`.

## Theme & Design

Defined in `lib/config/theme.dart`. Uses Material 3 with the Poppins font.
- Primary: `#1B4F72`, Secondary: `#2E75B6`, Accent: `#C0392B`
- Standard border radius: 12px

## Localization

The app targets French (Canadian) users. Date formatting is set to `fr_CA` in `main.dart`. Use the `intl` package for any date/number formatting.
