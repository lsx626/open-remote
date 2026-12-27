// SPDX-License-Identifier: GPL-3.0-only
// OpenRemote original portions only. Copyright (c) 2026 pepedd864.
// See LICENSE and NOTICE (GPLv3 section 7(b) attribution). No warranty.
// Third-party materials retain their own licenses. See THIRD_PARTY.md.

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Spacing scale. Components must take spacing from here instead of literals,
/// so a density change is a one-file edit.
abstract final class ORSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double cardGap = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double inset = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Mobile header metrics, excluding the system status inset.
abstract final class ORHeaderSize {
  static const double action = 44;
  static const double icon = 24;
  static const double homeInset = 9;
  static const double toolbar = 62;
  static const double compact = action;
}

/// Corner radius scale (Material 3 expressive / canonical panes).
abstract final class ORRadius {
  static const double sm = 8;
  static const double group = 12;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Motion tokens.
abstract final class ORMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration refreshFeedback = Duration(milliseconds: 420);
  static const Curve standard = Curves.easeOutCubic;
}

/// Opacity tokens shared across disabled controls.
abstract final class OROpacity {
  static const double disabled = 0.45;
}

/// Preset accent ("theme") colours offered to users.
///
/// Each preset carries a light and a dark variant; the dark one is lifted so it
/// keeps contrast on dark surfaces.
enum ORAccent {
  blue(Color(0xFF3378F6), Color(0xFF4C8DFF)),
  indigo(Color(0xFF5B5BD6), Color(0xFF7C7CF0)),
  purple(Color(0xFF8E4EC6), Color(0xFFA875E0)),
  pink(Color(0xFFD6409F), Color(0xFFE66BB8)),
  red(Color(0xFFE5484D), Color(0xFFFF6369)),
  orange(Color(0xFFF76B15), Color(0xFFFF8B3E)),
  green(Color(0xFF30A46C), Color(0xFF3DD68C)),
  teal(Color(0xFF12A594), Color(0xFF2EC4B0));

  const ORAccent(this.light, this.dark);

  final Color light;
  final Color dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// Semantic colour roles. Widgets never reference raw hex values; they ask for
/// a role here. Add a role rather than hard-coding a colour in a widget.
@immutable
class ORColors extends ThemeExtension<ORColors> {
  const ORColors({
    required this.brightness,
    double? darkFactor,
    required this.background,
    required this.sidebar,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceRaised,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.online,
    required this.offline,
    required this.danger,
    required this.warning,
    required this.pillBackground,
    required this.pillForeground,
    required this.hover,
    required this.pressed,
    required this.selected,
    required this.scrim,
  }) : darkFactor = darkFactor ?? (brightness == Brightness.dark ? 1.0 : 0.0);

  factory ORColors.light(ORAccent accent) {
    final a = accent.resolve(Brightness.light);
    return ORColors(
      brightness: Brightness.light,
      background: const Color(0xFFEEF1F8),
      sidebar: const Color(0xFFE6EAF4),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFF3F5FC),
      surfaceRaised: const Color(0xFFFFFFFF),
      border: const Color(0xFFDCE1EE),
      divider: const Color(0xFFE3E7F2),
      textPrimary: const Color(0xFF181B22),
      textSecondary: const Color(0xFF4E5566),
      textTertiary: const Color(0xFF858C9E),
      accent: a,
      accentSoft: a.withValues(alpha: 0.14),
      onAccent: const Color(0xFFFFFFFF),
      online: const Color(0xFF16A34A),
      offline: const Color(0xFF949CB0),
      danger: const Color(0xFFD93025),
      warning: const Color(0xFFE37400),
      pillBackground: const Color(0xFF181B22),
      pillForeground: const Color(0xFFFFFFFF),
      hover: const Color(0x0A181B22),
      pressed: const Color(0x14181B22),
      selected: a.withValues(alpha: 0.14),
      scrim: const Color(0x66000000),
    );
  }

  factory ORColors.dark(ORAccent accent) {
    final a = accent.resolve(Brightness.dark);
    return ORColors(
      brightness: Brightness.dark,
      background: const Color(0xFF0F1117),
      sidebar: const Color(0xFF161922),
      surface: const Color(0xFF1B1F2A),
      surfaceMuted: const Color(0xFF222735),
      surfaceRaised: const Color(0xFF282E3E),
      border: const Color(0xFF2E3548),
      divider: const Color(0xFF262C3D),
      textPrimary: const Color(0xFFE8ECF5),
      textSecondary: const Color(0xFFA7B0C4),
      textTertiary: const Color(0xFF6F788E),
      accent: a,
      accentSoft: a.withValues(alpha: 0.22),
      onAccent: const Color(0xFFFFFFFF),
      online: const Color(0xFF34D399),
      offline: const Color(0xFF6F788E),
      danger: const Color(0xFFFF6B6B),
      warning: const Color(0xFFFFB74D),
      pillBackground: const Color(0xFFE8ECF5),
      pillForeground: const Color(0xFF111318),
      hover: const Color(0x12FFFFFF),
      pressed: const Color(0x1EFFFFFF),
      selected: a.withValues(alpha: 0.22),
      scrim: const Color(0x99000000),
    );
  }

  final Brightness brightness;

  /// Smooth 0.0 (light) → 1.0 (dark) progress interpolated by [lerp], avoiding
  /// a hard halfway jump on shadows and translucent glass surfaces.
  final double darkFactor;
  final Color background;
  final Color sidebar;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceRaised;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color online;
  final Color offline;
  final Color danger;
  final Color warning;
  final Color pillBackground;
  final Color pillForeground;
  final Color hover;
  final Color pressed;
  final Color selected;
  final Color scrim;

  // Session stats sit on the remote picture, independent of the local theme.
  Color get statsBackground => const Color(0x140B0C0E);
  Color get statsShadow => const Color(0xA40B0C0E);
  Color get statsText => const Color(0xABF2F3F5);
  Color get statsTextOnLight => const Color(0xAB202C3A);
  Color get statsShadowOnLight => const Color(0x65FFFFFF);
  Color get statsWarning => ORAccent.red.dark;
  Color get statsWarningShadow => const Color(0x6B0B0C0E);

  bool get isDark => brightness == Brightness.dark;

  @override
  ORColors copyWith({Color? accent, Color? accentSoft}) => ORColors(
        brightness: brightness,
        darkFactor: darkFactor,
        background: background,
        sidebar: sidebar,
        surface: surface,
        surfaceMuted: surfaceMuted,
        surfaceRaised: surfaceRaised,
        border: border,
        divider: divider,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        textTertiary: textTertiary,
        accent: accent ?? this.accent,
        accentSoft: accentSoft ?? this.accentSoft,
        onAccent: onAccent,
        online: online,
        offline: offline,
        danger: danger,
        warning: warning,
        pillBackground: pillBackground,
        pillForeground: pillForeground,
        hover: hover,
        pressed: pressed,
        selected: selected,
        scrim: scrim,
      );

  @override
  ORColors lerp(covariant ORColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return ORColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      darkFactor: lerpDouble(darkFactor, other.darkFactor, t)!,
      background: l(background, other.background),
      sidebar: l(sidebar, other.sidebar),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      border: l(border, other.border),
      divider: l(divider, other.divider),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccent: l(onAccent, other.onAccent),
      online: l(online, other.online),
      offline: l(offline, other.offline),
      danger: l(danger, other.danger),
      warning: l(warning, other.warning),
      pillBackground: l(pillBackground, other.pillBackground),
      pillForeground: l(pillForeground, other.pillForeground),
      hover: l(hover, other.hover),
      pressed: l(pressed, other.pressed),
      selected: l(selected, other.selected),
      scrim: l(scrim, other.scrim),
    );
  }
}
