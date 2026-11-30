import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../music/models/deezer_models.dart';
import 'cover_art.dart';
import 'home_section_header.dart';

class HomeArtistRail extends StatelessWidget {
  const HomeArtistRail({
    super.key,
    required this.artists,
    required this.onArtistTap,
  });

  final List<DeezerArtistHit> artists;
  final ValueChanged<DeezerArtistHit> onArtistTap;

  @override
  Widget build(BuildContext context) {
    if (artists.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(
          title: 'Artistas en tendencia',
          subtitle: 'Urbano ES y LATAM',
        ),
        SizedBox(
          height: 132,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: artists.length,
            itemBuilder: (context, index) {
              final artist = artists[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 4 : 0,
                  right: 14,
                ),
                child: _ArtistChip(
                  artist: artist,
                  onTap: () => onArtistTap(artist),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ArtistChip extends StatelessWidget {
  const _ArtistChip({required this.artist, required this.onTap});

  final DeezerArtistHit artist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(44),
          child: Column(
            children: [
              ClipOval(
                child: CoverArt(
                  url: artist.imageUrl,
                  size: 80,
                  borderRadius: 40,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MelodixColors.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
