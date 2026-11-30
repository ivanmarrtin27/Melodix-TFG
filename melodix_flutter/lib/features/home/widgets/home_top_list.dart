import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../music/models/deezer_models.dart';
import 'cover_art.dart';
import 'home_section_header.dart';

class HomeTopList extends StatelessWidget {
  const HomeTopList({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tracks,
    required this.onTrackTap,
    this.maxItems = 12,
  });

  final String title;
  final String subtitle;
  final List<DeezerChartTrack> tracks;
  final ValueChanged<DeezerChartTrack> onTrackTap;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final visible = tracks.take(maxItems).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(title: title, subtitle: subtitle),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final track = visible[index];
            return _TopRow(
              index: index + 1,
              track: track,
              onTap: () => onTrackTap(track),
            );
          },
        ),
      ],
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({
    required this.index,
    required this.track,
    required this.onTap,
  });

  final int index;
  final DeezerChartTrack track;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$index',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: index <= 3
                        ? MelodixColors.accentSoft
                        : MelodixColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CoverArt(url: track.coverUrl, size: 52, borderRadius: 8),
              const SizedBox(width: 12),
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
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      track.artist,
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
              const Icon(
                Icons.play_arrow_rounded,
                color: MelodixColors.muted,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
