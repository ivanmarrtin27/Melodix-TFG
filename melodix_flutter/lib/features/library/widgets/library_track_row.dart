import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../home/widgets/cover_art.dart';
import '../../music/models/track.dart';

class LibraryTrackRow extends StatelessWidget {
  const LibraryTrackRow({
    super.key,
    required this.track,
    required this.onTap,
    this.onFavorite,
    this.isFavorite = false,
    this.onMore,
    this.trailing,
  });

  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;
  final VoidCallback? onMore;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              CoverArt(
                url: track.thumbnailUrl,
                size: 56,
                borderRadius: 8,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MelodixColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MelodixColors.muted,
                        fontSize: 13,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (onFavorite != null)
                IconButton(
                  tooltip: isFavorite ? 'Quitar de Me gusta' : 'Me gusta',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? MelodixColors.accent
                        : MelodixColors.muted,
                  ),
                ),
              if (onMore != null)
                IconButton(
                  tooltip: 'Más opciones',
                  onPressed: onMore,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: MelodixColors.muted,
                  ),
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
