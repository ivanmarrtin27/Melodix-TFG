import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_status.dart';
import 'package:melodix/features/library/library_controller.dart';
import 'package:melodix/features/library/library_models.dart';
import 'package:melodix/features/library/library_screen.dart';
import 'package:melodix/features/library/library_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GuestAuth extends AuthController {
  @override
  AuthSession build() => AuthSession.guest;
}

class _StaticLibrary extends LibraryController {
  @override
  LibraryState build() {
    final now = DateTime.utc(2026, 1, 1);
    return LibraryState(
      favoritesLoaded: true,
      playlistsLoaded: true,
      backend: LibraryBackendKind.local,
      playlists: [
        PlaylistSummary(
          id: 'p1',
          name: 'Rock local',
          createdAt: now,
          updatedAt: now,
          trackCount: 2,
        ),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LibraryScreen shows Me gusta and playlist row', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_GuestAuth.new),
          libraryControllerProvider.overrideWith(_StaticLibrary.new),
        ],
        child: const MaterialApp(
          home: LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('library_screen')), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Me gusta'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('Rock local'), findsOneWidget);
    expect(find.textContaining('invitado'), findsOneWidget);
  });
}
