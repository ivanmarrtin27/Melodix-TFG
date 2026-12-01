import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_status.dart';
import '../auth/widgets/auth_action_button.dart';

class ProfileStubScreen extends ConsumerWidget {
  const ProfileStubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider);
    final isGuest = session.status == AuthStatus.guest;
    final user = session.user;
    final title = isGuest
        ? 'Invitado'
        : (user?.userMetadata?['full_name'] as String?)?.trim().isNotEmpty ==
                true
            ? (user!.userMetadata!['full_name'] as String)
            : (user?.email ?? 'Cuenta Melodix');
    final subtitle = isGuest
        ? 'Estás explorando sin cuenta. Tus datos no se sincronizan.'
        : (user?.email ?? 'Sesión autenticada con Supabase.');

    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Perfil',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: MelodixColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: MelodixColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: MelodixColors.elevated,
                      backgroundImage: user?.userMetadata?['avatar_url'] is String
                          ? NetworkImage(user!.userMetadata!['avatar_url'] as String)
                          : null,
                      child: user?.userMetadata?['avatar_url'] is String
                          ? null
                          : Icon(
                              isGuest ? Icons.person_outline : Icons.person,
                              color: MelodixColors.accentSoft,
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: MelodixColors.muted,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: MelodixColors.accentMuted,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isGuest ? 'Modo invitado' : 'Autenticado',
                              style: const TextStyle(
                                color: MelodixColors.accentSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AuthActionButton(
                label: isGuest ? 'Salir del modo invitado' : 'Cerrar sesión',
                variant: AuthButtonVariant.secondary,
                enabled: !session.busy,
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
