import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/app.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_status.dart';
import 'package:melodix/features/auth/guest_store.dart';
import 'package:melodix/features/music/home_catalog.dart';
import 'package:melodix/features/music/music_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Auth screen shows Melodix branding when signed out',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestStoreProvider.overrideWithValue(_FakeGuestStore(false)),
          authControllerProvider.overrideWith(_SignedOutAuthController.new),
        ],
        child: const MelodixApp(),
      ),
    );
    // Auth uses a repeating ambient ticker — avoid pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Melodix'), findsWidgets);
    expect(find.text('Continuar con Google'), findsOneWidget);
    expect(find.text('Entrar sin iniciar sesión'), findsOneWidget);
  });

  testWidgets('Guest session opens shell tabs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestStoreProvider.overrideWithValue(_FakeGuestStore(true)),
          authControllerProvider.overrideWith(_GuestAuthController.new),
          homeCatalogProvider.overrideWith(
            (ref) async => emptyHomeCatalog,
          ),
        ],
        child: const MelodixApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Buscar'), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Melodix'), findsWidgets);
  });
}

class _FakeGuestStore extends GuestStore {
  _FakeGuestStore(this._guest);

  bool _guest;

  @override
  Future<bool> isGuest() async => _guest;

  @override
  Future<void> setGuest(bool value) async {
    _guest = value;
  }
}

class _SignedOutAuthController extends AuthController {
  @override
  AuthSession build() => AuthSession.signedOut;
}

class _GuestAuthController extends AuthController {
  @override
  AuthSession build() => AuthSession.guest;
}
