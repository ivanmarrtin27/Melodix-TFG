import 'package:material_ui/material_ui.dart';

/// Melodix design tokens (Flutter ThemeData source of truth).
abstract final class MelodixColors {
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF121212);
  static const Color elevated = Color(0xFF181818);
  static const Color dock = Color(0xFF1A1A1A);

  /// AMOLED stub tokens (pure black).
  static const Color amoledBackground = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF050505);

  static const Color accent = Color(0xFFE11D2E);
  static const Color accentSoft = Color(0xFFF43F52);
  static const Color accentMuted = Color(0x38E11D2E);
  static const Color text = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFFB3B3B3);
  static const Color faint = Color(0x61FFFFFF);
  static const Color border = Color(0x1AFFFFFF);
  static const Color overlay = Color(0x8C000000);
}
