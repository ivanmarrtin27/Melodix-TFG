import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../library/library_controller.dart';
import '../library/widgets/add_to_playlist_sheet.dart';
import '../music/models/track.dart';
import '../player/mini_player.dart';
import '../player/player_queue_controller.dart';
import '../player/youtube_iframe_bridge.dart';
import '../shell/now_playing_stub.dart';
import 'search_controller.dart';
import 'search_state.dart';
import 'widgets/search_result_row.dart';

/// F6 Buscar — debounce + EF youtube-search + cola F5.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _field;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _field = TextEditingController();
    _focus = FocusNode();
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _playAt(List<Track> results, int index) {
    ref.read(playerQueueControllerProvider.notifier).playTracks(
          results,
          startIndex: index,
        );
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Reproduciendo · ${results[index].title}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
        duration: const Duration(milliseconds: 1200),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      ),
    );
  }

  void _applyHistory(String query) {
    _field.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    ref.read(searchControllerProvider.notifier).submit(query);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final nowPlaying = ref.watch(nowPlayingStubProvider);
    final hasVideo = (nowPlaying?.youtubeVideoId ?? '').isNotEmpty;
    final fullOpen = ref.watch(playerUiOpenProvider);
    final bottomClearance = hasVideo && !fullOpen
        ? MiniPlayer.chromeHeight + MiniPlayer.embedHeight + 24
        : MiniPlayer.chromeHeight + 24;

    // Keep field in sync if cleared from controller.
    if (_field.text != state.query && state.query.isEmpty && _field.text.isNotEmpty) {
      _field.clear();
    }

    return Scaffold(
      key: const ValueKey('search_screen'),
      backgroundColor: MelodixColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF16090C),
              MelodixColors.background,
              MelodixColors.background,
            ],
            stops: [0.0, 0.28, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buscar',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: MelodixColors.text,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Melodix · YouTube oficial',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: MelodixColors.muted,
                          ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: _SearchField(
                  controller: _field,
                  focusNode: _focus,
                  onChanged: (v) =>
                      ref.read(searchControllerProvider.notifier).onQueryChanged(v),
                  onSubmitted: (v) =>
                      ref.read(searchControllerProvider.notifier).submit(v),
                  onClear: () {
                    _field.clear();
                    ref.read(searchControllerProvider.notifier).clearQuery();
                  },
                ),
              ),
              Expanded(
                child: _SearchBody(
                  state: state,
                  bottomClearance: bottomClearance,
                  onPlayAt: _playAt,
                  onHistoryTap: _applyHistory,
                  onClearHistory: () =>
                      ref.read(searchControllerProvider.notifier).clearHistory(),
                  onRemoveHistory: (q) => ref
                      .read(searchControllerProvider.notifier)
                      .removeHistoryItem(q),
                  onRetry: () =>
                      ref.read(searchControllerProvider.notifier).retry(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('search_field'),
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: MelodixColors.text, fontSize: 16),
      cursorColor: MelodixColors.accent,
      decoration: InputDecoration(
        hintText: 'Canciones, artistas, vídeos…',
        hintStyle: const TextStyle(color: MelodixColors.faint),
        prefixIcon: const Icon(Icons.search_rounded, color: MelodixColors.muted),
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            if (controller.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              key: const ValueKey('search_clear'),
              tooltip: 'Limpiar',
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, color: MelodixColors.muted),
            );
          },
        ),
        filled: true,
        fillColor: MelodixColors.elevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MelodixColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MelodixColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MelodixColors.accent, width: 1.4),
        ),
      ),
    );
  }
}

class _SearchBody extends ConsumerWidget {
  const _SearchBody({
    required this.state,
    required this.bottomClearance,
    required this.onPlayAt,
    required this.onHistoryTap,
    required this.onClearHistory,
    required this.onRemoveHistory,
    required this.onRetry,
  });

  final SearchState state;
  final double bottomClearance;
  final void Function(List<Track> results, int index) onPlayAt;
  final ValueChanged<String> onHistoryTap;
  final VoidCallback onClearHistory;
  final ValueChanged<String> onRemoveHistory;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (state.phase) {
      case SearchPhase.idle:
        return _IdleBody(
          history: state.history,
          bottomClearance: bottomClearance,
          onHistoryTap: onHistoryTap,
          onClearHistory: onClearHistory,
          onRemoveHistory: onRemoveHistory,
        );
      case SearchPhase.loading:
        return const Center(
          child: CircularProgressIndicator(
            key: ValueKey('search_loading'),
            color: MelodixColors.accent,
            strokeWidth: 2.5,
          ),
        );
      case SearchPhase.empty:
        return _MessageBody(
          icon: Icons.search_off_rounded,
          title: 'Sin resultados',
          subtitle: 'Prueba otra consulta o revisa la ortografía.',
          bottomClearance: bottomClearance,
        );
      case SearchPhase.error:
        return _MessageBody(
          icon: Icons.error_outline_rounded,
          title: 'No se pudo buscar',
          subtitle: state.errorMessage ?? 'Inténtalo de nuevo.',
          bottomClearance: bottomClearance,
          actionLabel: 'Reintentar',
          onAction: onRetry,
        );
      case SearchPhase.results:
        final likedIds =
            ref.watch(libraryControllerProvider).favoriteVideoIds;
        return ListView.builder(
          key: const ValueKey('search_results_list'),
          padding: EdgeInsets.only(bottom: bottomClearance, top: 4),
          itemCount: state.results.length,
          itemBuilder: (context, index) {
            final track = state.results[index];
            return SearchResultRow(
              key: ValueKey('search_hit_${track.videoId}'),
              track: track,
              isFavorite: likedIds.contains(track.videoId),
              onTap: () => onPlayAt(state.results, index),
              onFavorite: () => ref
                  .read(libraryControllerProvider.notifier)
                  .toggleFavorite(track),
              onAddToPlaylist: () =>
                  showAddToPlaylistSheet(context, ref, track),
            );
          },
        );
    }
  }
}

class _IdleBody extends StatelessWidget {
  const _IdleBody({
    required this.history,
    required this.bottomClearance,
    required this.onHistoryTap,
    required this.onClearHistory,
    required this.onRemoveHistory,
  });

  final List<String> history;
  final double bottomClearance;
  final ValueChanged<String> onHistoryTap;
  final VoidCallback onClearHistory;
  final ValueChanged<String> onRemoveHistory;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return _MessageBody(
        icon: Icons.music_note_rounded,
        title: 'Busca tu música',
        subtitle:
            'Escribe un título o artista. Usamos la API oficial de YouTube '
            '(sin scrapear).',
        bottomClearance: bottomClearance,
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomClearance),
      children: [
        Row(
          children: [
            Text(
              'Recientes',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: MelodixColors.text,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton(
              key: const ValueKey('search_clear_history'),
              onPressed: onClearHistory,
              child: const Text(
                'Borrar',
                style: TextStyle(color: MelodixColors.accentSoft),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ...history.map(
          (q) => ListTile(
            key: ValueKey('search_history_$q'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_rounded, color: MelodixColors.muted),
            title: Text(
              q,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: MelodixColors.text),
            ),
            trailing: IconButton(
              tooltip: 'Quitar',
              onPressed: () => onRemoveHistory(q),
              icon: const Icon(Icons.close_rounded, color: MelodixColors.faint),
            ),
            onTap: () => onHistoryTap(q),
          ),
        ),
      ],
    );
  }
}

class _MessageBody extends StatelessWidget {
  const _MessageBody({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bottomClearance,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double bottomClearance;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(32, 48, 32, bottomClearance),
      child: Column(
        children: [
          Icon(icon, size: 48, color: MelodixColors.faint),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MelodixColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MelodixColors.muted,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            TextButton(
              key: const ValueKey('search_retry'),
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: MelodixColors.accent),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
