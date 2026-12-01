import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/auth_status.dart';
import '../features/home/home_screen.dart';
import '../features/library/favorites_screen.dart';
import '../features/library/library_screen.dart';
import '../features/library/playlist_detail_screen.dart';
import '../features/profile/profile_stub_screen.dart';
import '../features/search/search_screen.dart';
import '../features/shell/main_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Listenable bridge so go_router refreshes on auth changes.
class _AuthRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen<AuthSession>(authControllerProvider, (previous, next) {
    refresh.ping();
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final onAuth = loc == '/auth';

      if (session.status == AuthStatus.loading) {
        // Stay put while restoring session / guest flag.
        return null;
      }

      if (!session.canEnterApp && !onAuth) {
        return '/auth';
      }

      if (session.canEnterApp && onAuth) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        parentNavigatorKey: _rootKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const AuthScreen(),
          transitionsBuilder: (context, animation, secondary, child) {
            final reduce = MediaQuery.disableAnimationsOf(context);
            if (reduce) return child;
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: MainShell(navigationShell: navigationShell),
            transitionsBuilder: (context, animation, secondary, child) {
              final reduce = MediaQuery.disableAnimationsOf(context);
              if (reduce) return child;
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                  child: child,
                ),
              );
            },
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  GoRoute(
                    path: 'favorites',
                    builder: (context, state) => const FavoritesScreen(),
                  ),
                  GoRoute(
                    path: 'playlist/:playlistId',
                    builder: (context, state) {
                      final id = state.pathParameters['playlistId'] ?? '';
                      return PlaylistDetailScreen(playlistId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileStubScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
