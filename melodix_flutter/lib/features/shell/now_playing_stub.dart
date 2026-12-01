import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/playback_backend.dart';
import '../../core/audio/playback_controller.dart';
import '../../core/media/media_item.dart';

/// Lightweight selection for the mini-player chrome.
///
/// Bridge: also updates [playbackControllerProvider] so the state machine
/// stays the single source of truth.
class NowPlayingStub {
  const NowPlayingStub({
    required this.title,
    required this.artist,
    this.coverUrl,
    this.sourceId,
    this.youtubeVideoId,
  });

  final String title;
  final String artist;
  final String? coverUrl;
  final String? sourceId;
  final String? youtubeVideoId;

  MediaItem toMediaItem() {
    return MediaItem(
      id: sourceId ?? '${title}_$artist',
      title: title,
      artist: artist,
      artworkUrl: coverUrl,
      providerId: 'home_selection',
      youtubeVideoId: youtubeVideoId,
      preferredBackend: PlaybackBackend.youtubeIframe,
    );
  }
}

final nowPlayingStubProvider =
    NotifierProvider<NowPlayingStubNotifier, NowPlayingStub?>(
  NowPlayingStubNotifier.new,
);

class NowPlayingStubNotifier extends Notifier<NowPlayingStub?> {
  @override
  NowPlayingStub? build() => null;

  void select(NowPlayingStub item) {
    state = item;
    ref.read(playbackControllerProvider.notifier).select(item.toMediaItem());
  }

  void clear() {
    state = null;
    ref.read(playbackControllerProvider.notifier).clear();
  }
}
