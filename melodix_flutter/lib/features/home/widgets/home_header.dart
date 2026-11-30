import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../home_greeting.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.greeting});

  /// Override for tests; defaults to live local greeting.
  final String? greeting;

  @override
  Widget build(BuildContext context) {
    final copy = greeting ?? homeGreetingNow();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Image.asset(
            'assets/branding/melodix-logo.png',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Melodix',
                  style: TextStyle(
                    color: MelodixColors.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  copy,
                  key: const ValueKey('home_greeting'),
                  style: const TextStyle(
                    color: MelodixColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
