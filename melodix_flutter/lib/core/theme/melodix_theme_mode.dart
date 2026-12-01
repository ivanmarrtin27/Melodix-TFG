import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_theme.dart';

/// Product theme modes. Only [dark] is fully designed; others are API stubs.
enum MelodixThemeMode {
  dark,
  light,
  amoled,
}

final melodixThemeModeProvider =
    NotifierProvider<MelodixThemeModeNotifier, MelodixThemeMode>(
  MelodixThemeModeNotifier.new,
);

class MelodixThemeModeNotifier extends Notifier<MelodixThemeMode> {
  @override
  MelodixThemeMode build() => MelodixThemeMode.dark;

  void setMode(MelodixThemeMode mode) => state = mode;
}

/// Resolves [ThemeData] for the selected mode (light/AMOLED ≈ dark for now).
ThemeData themeDataFor(MelodixThemeMode mode) {
  switch (mode) {
    case MelodixThemeMode.dark:
      return buildMelodixTheme();
    case MelodixThemeMode.amoled:
      // Stub: pure black scaffold variant — still Melodix accent.
      return buildMelodixTheme(amoled: true);
    case MelodixThemeMode.light:
      // Stub: returns dark until a real light palette is designed.
      return buildMelodixTheme();
  }
}
