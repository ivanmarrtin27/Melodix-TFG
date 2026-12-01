import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';

class StubScreen extends StatelessWidget {
  const StubScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLogo = false,
  });

  final String title;
  final String subtitle;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showLogo) ...[
              Image.asset(
                'assets/branding/melodix-logo.png',
                width: 72,
                height: 72,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
            ],
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: MelodixColors.muted,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
