import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../theme/melodix_colors.dart';
import 'mini_player_stub.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Inicio',
    ),
    NavigationDestination(
      icon: Icon(Icons.search_outlined),
      selectedIcon: Icon(Icons.search),
      label: 'Buscar',
    ),
    NavigationDestination(
      icon: Icon(Icons.library_music_outlined),
      selectedIcon: Icon(Icons.library_music),
      label: 'Biblioteca',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Perfil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MiniPlayerStub(),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: MelodixColors.dock,
          border: Border(
            top: BorderSide(color: MelodixColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          height: 72,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedIndex: navigationShell.currentIndex,
          animationDuration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 320),
          indicatorColor: MelodixColors.accentMuted,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: _destinations,
        ),
      ),
    );
  }
}
