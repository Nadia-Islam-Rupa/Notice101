# AI Usage Log

This file documents the step-by-step prompts used with AI coding assistants while designing, building, and verifying **Notice 101**.

---

## Prompt 1 — Feature-First Clean Architecture Scaffolding
> *"Set up a Feature-First Clean Architecture folder structure inside `lib/` for Notice 101 with `app/`, `core/`, and `features/notices/{data,domain,presentation}` layers, plus `pubspec.yaml` dependencies for `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed`, `json_serializable`, `easy_localization`, and `shared_preferences`."*

**Outcome**:
- Configured `pubspec.yaml`, `analysis_options.yaml`, and `devtools_options.yaml`.
- Created the modular directory layout separating `domain` (entities, repository interface, use cases), `data` (models, local/remote data sources, repository implementation), and `presentation` (state, providers, screens, widgets).

---

## Prompt 2 — Bilingual Mock Dataset & Localization Files
> *"Create the mock JSON dataset in `assets/data/notices.json` with 12 realistic school notices in both English and Bangla (covering `classes`, `exams`, and `general` categories, read flags, timestamps, and optional attachment URLs), and set up `assets/translations/en-US.json` and `assets/translations/bn-BD.json` so there is zero hard-coded user-facing text."*

**Outcome**:
- Added 12 bilingual notices in `assets/data/notices.json`.
- Created complete `en-US.json` and `bn-BD.json` translation maps covering headers, filter chips, read/unread badges, empty/error states, snackbars, and debug actions.
- Added `LocalizationConfig` in `lib/core/localization/localization_config.dart`.

---

## Prompt 3 — Theme System & Design Palette
> *"Implement the light and dark theme system using the assessment palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) with centralized `AppColors`, `AppSpacing`, `AppTextStyles`, and a `NoticeColors` `ThemeExtension` supporting smooth animated theme transitions."*

**Outcome**:
- Built `lib/core/theme/` (`app_colors.dart`, `app_spacing.dart`, `app_text_styles.dart`, `app_theme_colors.dart`, `app_theme.dart`).
- Ensured unread vs. read notice surfaces, borders, and accents adapt cleanly in both light and dark mode without hardcoded `isDark` checks in widgets.

---

## Prompt 4 — Dio Mock API Interceptor & Local Storage
> *"Build a `Dio` client with a custom `MockNoticeInterceptor` supporting `GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/{id}/unread`, and `POST /notices/read-all`, with configurable latency (5s default for loading verification, 500ms debug toggle) and one-shot debug switches to simulate load failures, save failures, and empty responses. Also implement `LocalStorage` with `SharedPreferences` so read states persist across app restarts and corrupted JSON is handled safely."*

**Outcome**:
- Implemented `MockApiConfig`, `DioClient` (with `PrettyDioLogger` and `MockNoticeInterceptor`), and `AppException`.
- Implemented `LocalStorage` and its `@riverpod` provider, safely handling malformed JSON without throwing.

---

## Prompt 5 — Notices Domain & Data Layers
> *"Implement the `Notice` Freezed entity, `NoticeRepository` contract, and use cases (`GetNotices`, `MarkNoticeRead`, `MarkAllRead`), followed by `NoticeModel` (`freezed` + `json_serializable`), `NoticeRemoteDataSource`, `NoticeLocalDataSource`, and `NoticeRepositoryImpl` merging persisted local read overrides over mock API payloads."*

**Outcome**:
- Created pure Dart domain entities, repository interface, and use cases.
- Implemented `NoticeRepositoryImpl` so locally persisted read/unread states are never overwritten by initial mock JSON defaults on restart.

---

## Prompt 6 — Riverpod State, Optimistic Updates & Rollback
> *"Create `NoticeState` (Freezed) and `NoticeController` (`@riverpod`) with optimistic mark-as-read on notice tap, optimistic Mark All Read, double-tap / concurrent-request protection (`pendingNoticeIds`, `isBulkMarking`), and automatic rollback with a typed `NoticeActionError` and retry callback when the mock save fails."*

**Outcome**:
- Implemented `NoticeState`, `notice_dependencies.dart`, and `NoticeController` with clean state transitions, rollback on failure, and swipe-to-toggle read/unread with undo support.

---

## Prompt 7 — Notices Screen, In-Place Expansion & Required UI States
> *"Build the single-screen `NoticesScreen` using `GoRouter` and modular widgets (`NoticeHeader`, `NoticeFilterChips`, `NoticeCard`, `NoticeUnreadBadge`, `NoticeSkeleton`, `NoticeEmptyState`, `NoticeErrorState`, `NoticeBody`). Tapping a notice must expand it in place and mark it read immediately; unread items must be distinct without relying on color alone; and Loading, Empty, Unread-Empty, Error, and Save-Failed Rollback snackbars must all be implemented."*

**Outcome**:
- Built all presentation widgets strictly importing only `domain` and `core` (never `data`).
- Added bonus category filter chips (`Exams`, `Classes`, `General`), swipe-to-toggle read/unread with Undo snackbar, and clickable attachment chips for notices with links.
- Added a `kDebugMode`-only debug menu in the header for toggling 5s/500ms latency and arming one-shot simulated failures.

---

## Prompt 8 — Unit, Repository, Provider & Widget Tests
> *"Write comprehensive tests covering `LocalStorage` corrupted JSON handling, `DioClient` interceptor ordering and logging, `NoticeColors` theme interpolation, `NoticeRepositoryImpl` caching/overrides/validation, `NoticeController` optimistic updates and failure rollback, and `NoticesScreen` widget tests for loading skeletons, in-place expansion, localization switching, error retry, and empty states."*

**Outcome**:
- Added 24 unit, repository, provider, theme, and widget tests across `test/core/` and `test/features/notices/`.
- Verified `flutter analyze`, `dart format`, and `flutter test` all pass with zero issues.
