import 'package:material_ui/material_ui.dart';

import '../shell/tab_stub_screen.dart';

/// Empty Search stub for F2. YouTube Edge Function client stays in `lib/features/music/`.
class SearchStubScreen extends StatelessWidget {
  const SearchStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabStubScreen(
      title: 'Buscar',
      subtitle:
          'La búsqueda UX se pulirá en F6. '
          'El cliente `youtube-search` (sin key en dispositivo) se conserva.',
      icon: Icons.search_outlined,
    );
  }
}
