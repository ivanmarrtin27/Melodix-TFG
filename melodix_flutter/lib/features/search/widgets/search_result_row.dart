import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../home/widgets/cover_art.dart';
import '../../music/models/track.dart';

/// Memo-friendly search hit row (primitive keys + compressed thumb).
class SearchResultRow extends StatelessWidget {
  const SearchResultRow({
    super.key,
    required this.track,
    required this.onTap,
    this.isFavorite = false,
    this.onFavorite,
    this.onAddToPlaylist,
  });

  final Track track;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onAddToPlaylist;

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
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? MelodixColors.accent
                        : MelodixColors.muted,
                    size: 22,
                  ),
                ),
              if (onAddToPlaylist != null)
                IconButton(
                  tooltip: 'Añadir a playlist',
                  onPressed: onAddToPlaylist,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.playlist_add_rounded,
                    color: MelodixColors.muted,
                    size: 22,
                  ),
                ),
              Icon(
                Icons.play_circle_outline_rounded,
                color: MelodixColors.accent.withValues(alpha: 0.9),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
