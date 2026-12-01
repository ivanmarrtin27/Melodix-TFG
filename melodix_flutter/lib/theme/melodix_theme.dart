import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'melodix_colors.dart';

ThemeData buildMelodixTheme({bool amoled = false}) {
  final background =
      amoled ? MelodixColors.amoledBackground : MelodixColors.background;
  final surface = amoled ? MelodixColors.amoledSurface : MelodixColors.surface;

  final scheme = ColorScheme.dark(
    primary: MelodixColors.accent,
    onPrimary: MelodixColors.text,
    secondary: MelodixColors.accentSoft,
    onSecondary: MelodixColors.text,
    surface: surface,
    onSurface: MelodixColors.text,
    error: MelodixColors.accent,
    onError: MelodixColors.text,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: MelodixColors.background,
      foregroundColor: MelodixColors.text,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: MelodixColors.dock,
      indicatorColor: MelodixColors.accentMuted,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? MelodixColors.accent : MelodixColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? MelodixColors.accent : MelodixColors.muted,
        );
      }),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: MelodixColors.text,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: MelodixColors.text,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(color: MelodixColors.text),
      bodySmall: TextStyle(color: MelodixColors.muted),
    ),
    dividerColor: MelodixColors.border,
  );
}
