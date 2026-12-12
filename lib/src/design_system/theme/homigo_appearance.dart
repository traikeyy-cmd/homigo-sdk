import 'package:flutter/material.dart';

/// Opt-in visual policy; preserves the host's color scheme and typography.
@immutable
class HomiGoAppearance extends ThemeExtension<HomiGoAppearance> {
  const HomiGoAppearance({
    this.radius = 16,
    this.spacing = 12,
    this.buttonHeight = 36,
    this.verificationColor = const Color(0xFF1769D0),
  }) : assert(radius >= 0),
       assert(spacing >= 0),
       assert(buttonHeight >= 32);

  final double radius, spacing, buttonHeight;
  final Color verificationColor;

  static HomiGoAppearance of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<HomiGoAppearance>() ??
        HomiGoAppearance(
          verificationColor: theme.brightness == Brightness.dark
              ? const Color(0xFF91BEFF)
              : const Color(0xFF1769D0),
        );
  }

  /// Small visual controls with a padded Material touch target.
  ButtonStyle compactStyle(ThemeData theme) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(44, buttonHeight)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
    textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium),
    tapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    elevation: const WidgetStatePropertyAll(0.0),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius * .75)),
    ),
    animationDuration: const Duration(milliseconds: 120),
  );

  /// Apply only when the host opts in. Keep existing theme extensions,
  /// color roles, fonts, navigation transitions and button color states.
  static ThemeData apply(ThemeData base, {HomiGoAppearance? appearance}) {
    final s = base.colorScheme;
    final a =
        appearance ??
        HomiGoAppearance(
          verificationColor: s.brightness == Brightness.dark
              ? const Color(0xFF91BEFF)
              : const Color(0xFF1769D0),
        );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(a.radius),
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(a.radius),
      borderSide: BorderSide(color: s.outlineVariant),
    );
    ButtonStyle style(ButtonStyle? old) =>
        (old ?? const ButtonStyle()).merge(a.compactStyle(base));

    return base.copyWith(
      extensions: [
        ...base.extensions.values.where((e) => e is! HomiGoAppearance),
        a,
      ],
      cardTheme: base.cardTheme.copyWith(
        color: s.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: shape.copyWith(side: BorderSide(color: s.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: style(base.filledButtonTheme.style),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: style(base.elevatedButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: style(base.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style: style(base.textButtonTheme.style),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: s.surfaceContainerLow,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: s.primary, width: 2),
        ),
        errorBorder: border.copyWith(borderSide: BorderSide(color: s.error)),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: s.error, width: 2),
        ),
      ),
      dialogTheme: base.dialogTheme.copyWith(shape: shape, elevation: 0),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(a.radius)),
        ),
        showDragHandle: true,
      ),
    );
  }

  @override
  HomiGoAppearance copyWith({
    double? radius,
    double? spacing,
    double? buttonHeight,
    Color? verificationColor,
  }) => HomiGoAppearance(
    radius: radius ?? this.radius,
    spacing: spacing ?? this.spacing,
    buttonHeight: buttonHeight ?? this.buttonHeight,
    verificationColor: verificationColor ?? this.verificationColor,
  );

  @override
  HomiGoAppearance lerp(covariant HomiGoAppearance? other, double t) {
    if (other == null) return this;
    final f = t.clamp(0.0, 1.0).toDouble();
    double mix(double a, double b) => a + (b - a) * f;
    return HomiGoAppearance(
      radius: mix(radius, other.radius),
      spacing: mix(spacing, other.spacing),
      buttonHeight: mix(buttonHeight, other.buttonHeight),
      verificationColor: Color.lerp(
        verificationColor,
        other.verificationColor,
        f,
      )!,
    );
  }
}
