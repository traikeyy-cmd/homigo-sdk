HomiGo SDK
HomiGo SDK is a reusable Flutter foundation for building consistent, production-ready applications.
It provides a shared native design system, reusable UI primitives, platform adapters, core application services, networking infrastructure, reliability tools, and optional Firebase integrations.
Version
Release version: 2.0.0
SDK v2 migration guide
The new components are opt-in; the existing public widgets remain available. A host can apply the new compact theme using `HomiGoAppearance.apply(existingTheme)` without replacing its color scheme, fonts, or navigation transitions.
`HomiGoCompactAction` and `HomiGoAsyncAction`: content-width buttons, padded touch targets, actual asynchronous pending state and duplicate-tap protection.
`HomiGoProviderCard`, `HomiGoOrderCard`, `HomiGoServiceCard` and `HomiGoOrderTimeline`: host-controlled presentation, no network or Firestore access.
`HomiGoFinancialSummary` and `HomiGoBalanceCard`: display host-provided values; never calculate or authorize payments.
`HomiGoMemoryCache`: bounded read cache with TTL and in-flight deduplication. Use separate instances per account/role/country, invalidate after writes and clear on sign-out. Never use it for financial authorization.
`HomiGoResilientNetworkClient`: breaking behavioral change — automatic replay is limited to GET requests. On an ambiguous write failure, reconcile the operation with the authoritative server before offering a retry.
`HomiGoAttachmentPolicy`: optional client-side name, extension and size checks; not content scanning or a substitute for server-side policy.
`HomiGoOperationMetrics`: opt-in local aggregate operation timing, without telemetry or user data.
Compact asynchronous action
```dart
HomiGoAsyncAction(
  label: localizedConfirm,
  pendingLabel: localizedPending,
  onExecute: executeExistingAction,
  onError: handleExistingError,
)
```
The callback must complete only when the real operation completes. The widget does not introduce a delay or automatically retry. Localized strings and existing business logic remain host-owned.
Native Design System
HomiGo 2.0.0 uses a lightweight native UI language built around solid surfaces, elevated icon tiles, soft accent colors, subtle borders and shadows, and short micro-animations.
The design system intentionally avoids runtime glass/blur effects such as `BackdropFilter` and `ImageFilter.blur` in HomiGo components.
Core design tokens include:
`HomiGoColors`
`HomiGoSpacing`
`HomiGoRadius`
`HomiGoTypography`
`HomiGoMotion`
`HomiGoElevation`
Core visual primitives include:
`HomiGoNativeSurface`
`HomiGoCard`
`HomiGoElevatedIcon`
`HomiGoButton`
`HomiGoTextField`
`HomiGoAgreementTile`
`HomiGoCheckbox`
`HomiGoSwitch`
`HomiGoRadio`
`HomiGoSegmentedControl`
`HomiGoStatusBadge`
`HomiGoProgressBar`
`HomiGoStepper`
HomiGo SDK is a toolkit, not an application template. Applications decide their own navigation, screens, routes, data models, card content, dashboards, and feature structure. HomiGo components provide the visual language and interaction behavior used to compose those application-specific interfaces.
For example, an order card, clinic patient card, finance card, or project card can all be built from the same `HomiGoCard`, `HomiGoElevatedIcon`, status, typography, spacing, and action primitives without the SDK knowing the application's domain.
Dynamic Colors
HomiGo 2.0.0 resolves runtime component accents from the host application's active `ThemeData.colorScheme`. This means HomiGo buttons, inputs, segmented controls, elevated icons, navigation, progress indicators, informational states, and other accent-driven components automatically follow Material dynamic colors or any custom host `ColorScheme`.
Brand colors remain the default seed and fallback when HomiGo builds its own theme. Explicit component color overrides such as `tintColor` or `color` still take precedence.
If the host application already builds its own `ThemeData`, no special adapter is required: initialize HomiGo once, then use HomiGo components under that `MaterialApp` theme.
For applications using `dynamic_color`, HomiGo can also build its complete theme around the resolved schemes:
```dart
DynamicColorBuilder(
  builder: (lightDynamic, darkDynamic) {
    final lightScheme = lightDynamic ??
        ColorScheme.fromSeed(seedColor: const Color(0xFF4C8BF5));

    final darkScheme = darkDynamic ??
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF4C8BF5),
          brightness: Brightness.dark,
        );

    return MaterialApp(
      theme: HomiGoTheme.fromColorScheme(lightScheme),
      darkTheme: HomiGoTheme.fromColorScheme(darkScheme),
      themeMode: ThemeMode.system,
    );
  },
)
```
`HomiGoDynamicColors.primary(context)` and `HomiGoDynamicColors.secondary(context)` are also available when application-specific widgets need the exact same runtime accent colors as HomiGo components.
Compatibility
HomiGo 2.0.0 retains legacy public UI names for source compatibility. See the SDK v2 migration guide above for the breaking change to automatic network replay.
`HomiGoGlassCard` delegates to `HomiGoCard`.
`HomiGoLiquidSegmentedControl` delegates to `HomiGoSegmentedControl`.
`HomiGoLiquidSurface` is a compatibility wrapper around the native surface.
The legacy `homigo_liquid_controls.dart` path re-exports the canonical native checkbox, switch, and radio controls.
Legacy `blur`, `opacity`, and glass-related configuration fields remain available for source compatibility where applicable, but HomiGo's native component implementation no longer renders glass blur.
Other UI Components
HomiGo SDK also includes reusable components for:
Dropdowns and searchable dropdowns
Number and phone inputs
Tabs
List tiles and expansion tiles
Chips, badges, and avatars
App bars and navigation bars
Drawers
Bottom sheets and dialogs
Snackbars
Menus and tooltips
Sliders and range sliders
Progress indicators
Date and time pickers
Skeleton loading
Loading, empty, and error states
Core Services
Central SDK configuration
Service registry
Logging
Environment configuration
Validation utilities
Formatting utilities
Localization foundation
Storage abstraction
Secure storage abstraction
Session management
HTTP networking
Connectivity abstraction
Permission abstraction
Platform Adapters
SharedPreferences
Flutter Secure Storage
HTTP transport
Connectivity Plus
Permission Handler
File Picker
Image Picker
Device information
Package information
Production Infrastructure
Unified application bootstrap
`HomiGoResult<T>`
Central error mapping
Retry policies
Exponential backoff
Timeout policies
Cancellation tokens
Network interceptors
Offline request protection
Authentication token refresh coordination
Application lifecycle monitoring
Diagnostics
Health checks
Installation
Add HomiGo SDK to your Flutter project:
```bash
flutter pub add homigo_sdk
```
Or add it manually to your application's `pubspec.yaml`:
```yaml
dependencies:
  homigo_sdk: ^2.0.0
```
Then run:
```bash
flutter pub get
```
Basic Initialization
The recommended entry point is `HomiGoBootstrap` for applications that want the complete HomiGo infrastructure stack.
```dart
import 'package:flutter/material.dart';
import 'package:homigo_sdk/homigo_sdk.dart';

Future<void> main() async {
  await HomiGoBootstrap.initialize(
    config: HomiGoBootstrapConfig(
      sdkConfig: const HomiGoConfig(
        appName: 'My HomiGo App',
        environment: HomiGoEnvironment.production,
        themeMode: ThemeMode.system,
      ),
    ),
  );

  runApp(const MyApp());
}
```
Applications that only need the design system can initialize the Core SDK directly without opting into platform adapters or HomiGo networking:
```dart
await HomiGoSDK.initialize(
  config: const HomiGoConfig(
    appName: 'My App',
    brand: HomiGoBrand(
      primaryColor: Color(0xFF4C8BF5),
      secondaryColor: Color(0xFFFF8A00),
      fontFamily: 'Cairo',
    ),
  ),
);
```
Theme
Use the HomiGo theme directly with `MaterialApp`:
```dart
MaterialApp(
  theme: HomiGoTheme.light(),
  darkTheme: HomiGoTheme.dark(),
  themeMode: HomiGoTheme.mode,
);
```
Or use `HomiGoTheme.fromColorScheme(...)` to preserve an existing or dynamically generated Material `ColorScheme`.
Compose Application-Specific UI
Use HomiGo primitives inside ordinary Flutter layout widgets. The SDK does not require a specific dashboard or screen structure.
```dart
HomiGoCard(
  child: Row(
    children: [
      const HomiGoElevatedIcon(icon: Icons.schedule_rounded),
      const SizedBox(width: HomiGoSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Request #1042'),
            const SizedBox(height: HomiGoSpacing.sm),
            const HomiGoStatusBadge(
              label: 'In progress',
              status: HomiGoStatus.info,
            ),
          ],
        ),
      ),
    ],
  ),
)
```
For a small filter or view selector, use the component directly rather than wrapping it in a predefined screen:
```dart
HomiGoSegmentedControl<String>(
  value: selectedView,
  items: const [
    HomiGoSegmentItem(value: 'grid', label: 'Grid'),
    HomiGoSegmentItem(value: 'list', label: 'List'),
  ],
  onChanged: (value) {
    setState(() => selectedView = value);
  },
)
```
Branding
Custom branding can be supplied through `HomiGoBrand`:
```dart
const config = HomiGoConfig(
  appName: 'My App',
  brand: HomiGoBrand(
    primaryColor: Colors.blue,
    secondaryColor: Colors.cyan,
  ),
);
```
When an active host `ColorScheme` is present, runtime HomiGo component accents follow that scheme. The configured brand remains the seed/fallback and still provides non-color design configuration such as border radius and font family.
Networking
An API base URL can be registered during bootstrap:
```dart
await HomiGoBootstrap.initialize(
  config: HomiGoBootstrapConfig(
    sdkConfig: const HomiGoConfig(appName: 'My App'),
    apiBaseUrl: 'https://api.example.com',
  ),
);
```
The registered network client is available through:
```dart
final network = HomiGoServices.network;
```
The production networking layer supports retries, exponential backoff, timeouts, offline guards, interceptors, token refresh coordination, cancellation, and centralized API error handling. In version 2.0.0, automatic retries and token-refresh replay in `HomiGoResilientNetworkClient` are limited to GET requests. Applications must reconcile ambiguous write failures with the authoritative server before retrying.
Result Handling
Operations can use `HomiGoResult<T>` to represent success and failure without exposing raw exceptions to higher application layers.
```dart
final result = await HomiGoErrorMapper.guard(
  () async => 'HomiGo',
);

if (result.isSuccess) {
  final value = result.dataOrNull;
} else {
  final failure = result.failureOrNull;
}
```
Diagnostics
```dart
final snapshot = HomiGoDiagnostics.snapshot();
print(snapshot.toMap());

final report = await HomiGoHealthCheck.run();
```
Firebase Companion Package
Firebase integrations are intentionally kept outside the Core SDK so applications that do not use Firebase do not inherit Firebase dependencies.
The following installation example is for the existing published Firebase companion version 1.0.1, which depends on Core SDK 1.x. Local analysis and the companion test passed with Core SDK 2.0.0 using a temporary dependency override. A separately published compatible companion release is required before combining both packages at version 2.x of the Core SDK without overrides.
```yaml
dependencies:
  homigo_sdk: ^1.1.1
  homigo_sdk_firebase: ^1.0.1
```
The companion package provides Firebase Core, Authentication, Cloud Messaging, Analytics, Crashlytics, and Remote Config integrations.
```dart
import 'package:homigo_sdk_firebase/homigo_sdk_firebase.dart';

await HomiGoFirebase.initialize();
```
Applications configured with FlutterFire can pass platform-specific options:
```dart
await HomiGoFirebase.initialize(
  options: DefaultFirebaseOptions.currentPlatform,
);
```
Firebase project configuration remains the responsibility of the host application. HomiGo SDK Firebase does not embed application-specific Firebase credentials.
Example Application
A runnable Flutter application is available in `example/` and demonstrates composition with the public native primitives rather than a predefined application shell.
```bash
cd example
flutter pub get
flutter run
```
Development
```bash
flutter pub get
dart format lib test example/lib
flutter analyze lib test example/lib
flutter test
dart pub publish --dry-run
```
Firebase package validation:
```bash
cd packages/homigo_sdk_firebase
flutter pub get
flutter analyze
flutter test
```
Continuous Integration
GitHub Actions validates formatting, static analysis, automated tests, and Core SDK publication readiness. The Firebase companion package is validated independently.
SDK Requirements
Dart `>=3.11.0 <4.0.0`
Flutter compatible with Dart 3.11 or newer
Platform availability can depend on the configuration and platform support of the underlying Flutter plugins.
Issues
Report bugs and request features through the GitHub issue tracker.
License
HomiGo SDK is available under the BSD 3-Clause License.
Copyright © 2026 HomiGo.