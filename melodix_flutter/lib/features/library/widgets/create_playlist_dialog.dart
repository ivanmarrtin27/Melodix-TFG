import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';

Future<String?> showCreatePlaylistDialog(
  BuildContext context, {
  String title = 'Nueva playlist',
  String? initialName,
  String confirmLabel = 'Crear',
}) async {
  final controller = TextEditingController(text: initialName ?? '');
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: MelodixColors.elevated,
        title: Text(
          title,
          style: const TextStyle(color: MelodixColors.text),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: MelodixColors.text),
          cursorColor: MelodixColors.accent,
          decoration: const InputDecoration(
            hintText: 'Nombre de la playlist',
            hintStyle: TextStyle(color: MelodixColors.muted),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: MelodixColors.border),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: MelodixColors.accent),
            ),
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (v) {
            final t = v.trim();
            if (t.isNotEmpty) Navigator.of(ctx).pop(t);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: MelodixColors.muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MelodixColors.accent,
              foregroundColor: MelodixColors.text,
            ),
            onPressed: () {
              final t = controller.text.trim();
              if (t.isNotEmpty) Navigator.of(ctx).pop(t);
            },
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  controller.dispose();
  return result;
}
