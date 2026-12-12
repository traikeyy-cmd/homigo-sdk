
# Changelog

## 2.0.0

### Added — Design System and UI

- Added opt-in `HomiGoAppearance` for compact native Material controls and host-controlled colors.
- Added `HomiGoCompactAction`, `HomiGoPanel`, `HomiGoMetricTile`, `HomiGoVerificationMark` and `HomiGoProviderCard`.
- Added `HomiGoAsyncAction` to reflect real asynchronous completion, suppress duplicate taps and forward errors without automatic retries.
- Added `HomiGoOrderCard`, `HomiGoServiceCard`, `HomiGoCompactStatus` and `HomiGoOrderTimeline` for host-owned order states and presentation.
- Added `HomiGoFinancialSummary` and controlled `HomiGoBalanceCard` with optional balance masking.
- Added controlled `HomiGoFilterGroup`, `HomiGoStatePanel` and `HomiGoAttachmentTile`.
- Introduced compact, lightweight UI components with native interactions and support for host-controlled themes.
- Added support for responsive layouts, RTL/LTR, light/dark themes and large text.

### Added — Performance and Core Infrastructure

- Added `HomiGoMemoryCache` with bounded capacity, TTL, LRU eviction, in-flight request deduplication and invalidation.
- Added `HomiGoOperationMetrics` for local aggregate operation timing and failure tracking without external telemetry.
- Added `HomiGoAttachmentPolicy` for optional attachment name, extension and size validation before reading file bytes.
- Added stable localization keys for user-facing errors and ambiguous write failures.
- Cache instances must be cleared when account, role or country changes.
- Cached data must never be used to authorize financial operations.

### Changed — Networking and Reliability

- Improved network logging privacy by removing full request URLs and raw transport exceptions from logs.
- Improved error handling for sensitive and ambiguous write operations.
- Attachment validation remains optional and does not replace backend enforcement or content scanning.

### Breaking Changes

- `HomiGoResilientNetworkClient` now automatically retries GET requests only.
- Write operations are no longer automatically retried or replayed after token refresh.
- Applications must reconcile ambiguous write failures with the authoritative server before allowing another attempt.

### Testing and Quality

- Added regression tests for compact components, asynchronous actions, responsive layouts, RTL/LTR, light/dark themes and large text.
- Added tests for hidden balances, independent callbacks and controlled filters.
- Added tests for cache concurrency, expiration, invalidation, safe network replay, attachment limits and operation metrics.
- Corrected code formatting and static analysis issues.
- All 69 Core SDK regression tests passed.

### Compatibility

- Existing public UI components remain available.
- New appearance settings and composite components are opt-in.
- Application navigation, business logic, payment calculations and authorization remain host-owned.
- Financial widgets display host-provided values without performing monetary arithmetic or authentication.
- No additional package dependencies.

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
