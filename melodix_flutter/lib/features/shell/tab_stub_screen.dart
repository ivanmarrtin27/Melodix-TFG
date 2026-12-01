import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';

/// Empty branded tab body for F2 (product UI arrives in later phases).
class TabStubScreen extends StatelessWidget {
  const TabStubScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.music_note_outlined,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: MelodixColors.elevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MelodixColors.border),
                ),
                child: Icon(icon, color: MelodixColors.accentSoft, size: 24),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: MelodixColors.muted,
                      height: 1.45,
                    ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MelodixColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MelodixColors.border),
                ),
                child: Text(
                  'Contenido de producto en una fase posterior.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: MelodixColors.faint,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
