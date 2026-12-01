import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../music/models/deezer_models.dart';
import 'cover_art.dart';
import 'home_section_header.dart';

class HomeAlbumRail extends StatelessWidget {
  const HomeAlbumRail({
    super.key,
    required this.title,
    required this.subtitle,
    required this.albums,
    required this.onAlbumTap,
  });

  final String title;
  final String subtitle;
  final List<DeezerAlbumHit> albums;
  final ValueChanged<DeezerAlbumHit> onAlbumTap;

  @override
  Widget build(BuildContext context) {
    if (albums.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(title: title, subtitle: subtitle),
        SizedBox(
          height: 212,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: albums.length,
            itemBuilder: (context, index) {
              final album = albums[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 4 : 0,
                  right: 12,
                ),
                child: _AlbumCard(
                  album: album,
                  onTap: () => onAlbumTap(album),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album, required this.onTap});

  final DeezerAlbumHit album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  CoverArt(url: album.coverUrl, size: 132, borderRadius: 12),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xE01A1A1A),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: MelodixColors.border),
                      ),
                      child: Text(
                        album.recordTypeLabel,
                        style: const TextStyle(
                          color: MelodixColors.accentSoft,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                album.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: MelodixColors.text,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                album.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: MelodixColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
