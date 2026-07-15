# Pernit ERP — Agent Instructions

## One-time setup

- Flutter SDK at `C:\flutter` (pinned in `.vscode/settings.json`; file is gitignored so this is a local-only path).
- `flutter pub get` to restore dependencies. No `build_runner`, codegen, or migrations exist.
- Firebase config files (`GoogleService-Info.plist`, `google-services.json`) are gitignored; must be provided locally.

## Run

`API_BASE_URL` is **required** at build/run time (no default):

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api-domain.com
```

Optional `--dart-define`s (see `lib/core/config/env_config.dart`): `ENV_NAME` (default `dev`), `WS_BASE_URL`, `ENABLE_LOGGING` (default `true`), `APP_VERSION`, `TIMEZONE_NAME` (default `Africa/Cairo`).

## Verify

```powershell
flutter analyze   # lints + static analysis (no separate typecheck step)
flutter test      # all tests
```

Single test file: `flutter test test/features/auth/`. Tests exist for 6 of 9 features (`auth`, `home`, `notifications`, `quality`, `raw_material_entry`, `settings`); none for `orders`, `production`, `screen_records`.

## Architecture

Read `skill-addnewfeature/SKILL.md` **before** adding or changing features — it is the binding architecture contract.

**Clean Architecture**: `Presentation -> Domain`, `Data -> Domain`, `Domain -> nothing`.

- **Domain** is pure Dart: no Flutter, Dio, Drift, or `AppLocalizations`.
- Flow: `UI -> Cubit -> UseCase -> Repository -> RemoteDataSource -> Dio`.
- **State**: Cubit-only with Dart `sealed` states + `Equatable`. No Freezed, GetX, Riverpod, Provider.
- **DI**: `get_it`, instance named **`sl`** (`lib/core/di/dependency_injection.dart`). Shared infra = `LazySingleton`; screen Cubits = `Factory`. Register in `configureDependencies()`.
- **`safeEmit()`** (`lib/core/bloc/safe_cubit.dart`), never raw `emit()`.
- All API calls return `ApiResult<T>` (`lib/core/errors/api_result.dart`). Network errors map through **`ApiErrorHandler`** (`lib/core/errors/api_error_handler.dart`).
- `Failure` carries a `messageKey` (not translated text). UI translates via `AppLocalizations`.
- Tokens in `FlutterSecureStorage` only. `CancelToken` for overlapping **GET** only.
- ERP writes are **pessimistic** — never show success before server success. Block offline writes.
- No hard-coded API/WS URLs (use `EnvConfig`). No duplicate code (scan `lib/core/`, `lib/design_system/`, existing features first; SKILL.md Rule Zero).
- Feature classification (Level 1–4, SKILL.md §0) required before implementing any feature.

### Critical: Drift / codegen not yet adopted

SKILL.md describes Drift, `json_serializable`, `build_runner`, per-environment SQLite — **none in `pubspec.yaml`**. Models are hand-written JSON serialization. Do NOT run `build_runner` or import drift/json_serializable. Treat any feature needing local persistence as blocked — ask the user.

Also absent: Crashlytics, Analytics, FCM token reg endpoint, SharedPreferences, SSL pinning. No CI pipelines (no `.github/`).

## Feature structure

```
feature/
  data/datasources/   # Dio inside RemoteDataSource only
  data/models/         # hand-written JSON + toEntity
  data/mappers/
  data/repos/          # RepositoryImpl
  domain/entities/     # pure Dart
  domain/repos/        # abstract repository
  domain/usecases/
  domain/validators/
  presentation/bloc/   # Cubit + sealed state
  presentation/screens/
  presentation/widgets/
```

Existing features: `auth`, `home`, `notifications`, `orders`, `production`, `quality` (hub with `raw-materials` + `production` sub-features), `raw_material_entry`, `screen_records`, `settings`.

## Key wiring

- Entry: `lib/main.dart` -> `Firebase.initializeApp()` -> `configureDependencies()` -> notification services -> auth-Cubit stream (WS connect on login, cleanup on logout) -> `runApp(PernitApp())`.
- `lib/app/app.dart`: `ScreenUtilInit` design **375×812**, `minTextAdapt: false`, `splitScreenMode: true`, `TextScaler.noScaling`. Font: Cairo 700 only. `navigatorKey` for context-free FCM navigation.
- Routes in `lib/core/routing/routes.dart`; `AppRouter` (`LazySingleton`). Backend contract: `PernitAPI.yaml` (OpenAPI 3.0.3) at repo root.

### Notification delivery

| App state | Delivery |
|---|---|
| **Foreground** | WebSocket → `NotificationWebSocketService.events` (broadcast) → `NotificationEventListener` (system notif) + badge + `NotificationCubit` (live list, scoped to `/notifications`) |
| **Background / Terminated** | FCM → `firebaseMessagingBackgroundHandler` (separate isolate) → `flutter_local_notifications`. Tap → `NotificationRouter` stores intent → `navigatorKey` pushes `/notifications`. |
| **FCM token reg** | No backend endpoint yet. |

`NotificationWebSocketService.connect()` is idempotent (no-op if connecting/connected). Forces `wss://` in production.

## Localization

- ARB source: `lib/core/localization/l10n/app_en.arb` (template) + `app_ar.arb`. Config in `l10n.yaml`.
- `flutter gen-l10n` auto-runs with `flutter run`/`build` (`generate: true` in `pubspec.yaml`). Output: `lib/core/localization/generated/app_localizations.dart`.
- Supported locales: Arabic (`ar`, **default**) and English (`en`). `PernitApp` hard-codes `locale: Locale('ar')`.
- No hard-coded user-facing strings. Codes/IDs/SKUs render stable LTR even in Arabic UI.

## PDF: Arabic font validation

`InventoryPdfExporter.generateReport` checks Arabic range (0x0600–0x06FF) and throws if Arabic content found without a loaded `fontData`.

## Design system

`lib/design_system/` holds tokens, widgets, forms, feedback, dialogs, status indicators. `PernitLookupAutocompleteField<T>` is a 400ms-debounce async search field.
