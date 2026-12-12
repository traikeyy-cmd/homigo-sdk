# Changelog

## 2.0.0-dev.3 (development preview)

- Bounded, instance-scoped read cache with TTL, LRU, in-flight deduplication and invalidation. Clear on account, role or country changes; never use it to authorize financial operations.
- Resilient network client automatically retries GET requests only. All writes require host reconciliation on ambiguous failure; no automatic token-refresh replay for writes.
- Network logs no longer include full request URLs or raw transport exceptions.
- Opt-in attachment validation before reading bytes; size and extension checks are not content scanning or a substitute for backend enforcement.
- Added regression tests for cache concurrency, expiration and invalidation, safe replay and attachment limits. No new dependencies.

## 2.0.0-dev.2 (development preview)

- Added `HomiGoOrderCard`, `HomiGoServiceCard`, `HomiGoCompactStatus` and `HomiGoOrderTimeline` for host-owned order states and presentation.
- Added `HomiGoFinancialSummary` and controlled `HomiGoBalanceCard` with optional display masking; no monetary arithmetic or authentication in widgets.
- Added controlled `HomiGoFilterGroup`, `HomiGoStatePanel` and `HomiGoAttachmentTile` without automatic requests, uploads or retries.
- Added regression tests for Arabic/RTL, light/dark, large text, hidden balances and independent callbacks.
- No additional dependencies; existing APIs and application business logic unchanged.

## 2.0.0-dev.1 (development preview)

- Opt-in `HomiGoAppearance` for compact native Material controls and host-controlled colors.
- `HomiGoCompactAction`, `HomiGoPanel`, `HomiGoMetricTile`, `HomiGoVerificationMark` and `HomiGoProviderCard`.
- `HomiGoAsyncAction` reflects real asynchronous completion, suppresses duplicate taps and forwards errors without retrying.
- Added widget tests covering light/dark, RTL/LTR, compact sizing and asynchronous actions.
- Existing public components and application business logic remain unchanged. No new dependencies.

## 1.1.1

### Changed

- HomiGo visual primitives now resolve their runtime primary and secondary accents from the host application's active `ColorScheme`.
- Added `HomiGoDynamicColors` as the shared runtime color resolver.
- Added `HomiGoTheme.fromColorScheme(...)` and optional `colorScheme` parameters for `HomiGoTheme.light(...)` and `HomiGoTheme.dark(...)`.
- Updated buttons, text fields, dropdowns, segmented controls, selection controls, elevated icons, navigation, feedback, progress, action, display, and advanced input components to follow the active theme colors while preserving explicit per-component color overrides.
- Brand colors remain the default seed/fallback when HomiGo builds its own theme.

### Fixed

- Fixed HomiGo components staying on the configured static brand color when a host application supplied Material dynamic colors or a custom `ColorScheme`.

## 1.1.0

### Added

- Introduced the official `HomiGoCard` generic card primitive.
- Introduced the official `HomiGoSegmentedControl` API.
- Added canonical native `HomiGoCheckbox`, `HomiGoSwitch`, and `HomiGoRadio` exports.
- Added `HomiGoMotion` tokens for shared interaction timings, curves, and press scales.
- Added `HomiGoElevation` tokens for shared native shadow values.
- Added compatibility and native-design regression tests.

### Changed

- Migrated the HomiGo visual system to lightweight native solid surfaces with subtle borders, shadows, elevated icons, and micro-animations.
- Removed runtime Glass/Liquid blur from HomiGo component internals.
- Standardized core cards, buttons, navigation, selection controls, actions, inputs, progress components, and overlays on shared design tokens where values match the established visual system.
- Updated the example application to demonstrate composing application-specific UI from generic HomiGo primitives rather than relying on a predefined application structure.
- Updated documentation for the Native UI toolkit architecture.

### Compatibility

- `HomiGoGlassCard` remains available and delegates to `HomiGoCard`.
- `HomiGoLiquidSegmentedControl` remains available and delegates to `HomiGoSegmentedControl`.
- `HomiGoLiquidSurface` remains available as a compatibility wrapper around the native surface.
- The legacy `homigo_liquid_controls.dart` import path re-exports the canonical native selection controls.
- Legacy glass-related configuration fields remain source-compatible for this minor release.

## 1.0.1

### Changed

- Improved compatibility with Flutter environments using Dart 3.11 or newer.
- Changed `flutter_secure_storage` dependency to `^10.3.1`.
- Changed `permission_handler` dependency to `^12.0.3`.
- Updated the example application dependencies to use HomiGo SDK 1.0.1.

## 1.0.0

Initial production release of HomiGo SDK.

### Added

- Central SDK configuration and branding
- Complete design token system
- Material 3 light, dark, and system themes
- Liquid / Water Glass UI system
- Reusable UI component library
- Edge-to-edge System UI infrastructure
- Safe area and keyboard inset handling
- Storage and secure storage abstractions
- SharedPreferences adapter
- Flutter Secure Storage adapter
- Session management
- HTTP network client
- Connectivity abstraction and adapter
- Permissions abstraction and adapter
- Localization foundation
- Validation and formatting utilities
- Device information adapter
- Package information adapter
- File picker adapter
- Image picker adapter
- Retry policies
- Exponential backoff
- Timeout policies
- Cancellation tokens
- Network interceptors
- Offline request protection
- Token refresh coordination
- Central error mapping
- `HomiGoResult<T>`
- Application lifecycle monitoring
- Diagnostics
- Health checks
- Unified `HomiGoBootstrap`
- Optional Firebase companion package
- Firebase Authentication integration
- Firebase Cloud Messaging integration
- Firebase Analytics integration
- Firebase Crashlytics integration
- Firebase Remote Config integration
- Automated Core SDK and Firebase SDK CI
- Example Flutter application
