import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/melodix_theme_mode.dart';
import 'router/app_router.dart';

class MelodixApp extends ConsumerWidget {
  const MelodixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final mode = ref.watch(melodixThemeModeProvider);

    return MaterialApp.router(
      title: 'Melodix',
      debugShowCheckedModeBanner: false,
      theme: themeDataFor(mode),
      routerConfig: router,
    );
  }
}
