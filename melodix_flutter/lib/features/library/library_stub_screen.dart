import 'package:material_ui/material_ui.dart';

import '../shell/tab_stub_screen.dart';

class LibraryStubScreen extends StatelessWidget {
  const LibraryStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabStubScreen(
      title: 'Biblioteca',
      subtitle: 'Favoritos y playlists (CRUD + RLS) llegan en F7.',
      icon: Icons.library_music_outlined,
    );
  }
}
