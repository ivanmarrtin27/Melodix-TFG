// Pure YouTube search ranking helpers (no network / Supabase).

abstract class MatchableSearchHit {
  String get title;
  String get channelTitle;
}

/// Strip combining marks after a light NFD-style accent fold.
String _foldAccents(String value) {
  const map = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'ã': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
    'ç': 'c',
  };
  final buf = StringBuffer();
  for (final rune in value.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(map[ch] ?? ch);
  }
  // Drop leftover combining marks if any.
  return buf.toString().replaceAll(RegExp(r'[\u0300-\u036f]'), '');
}

List<String> normalizeTokens(String value) {
  final folded = _foldAccents(value.toLowerCase());
  final cleaned = folded.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
  return cleaned
      .split(RegExp(r'\s+'))
      .where((t) => t.length > 2)
      .toList();
}

/// Score how well a YouTube hit matches the requested title+artist.
int scoreSearchMatch(
  MatchableSearchHit result,
  String title,
  String artist,
) {
  final hay = '${result.title} ${result.channelTitle}'.toLowerCase();
  var score = 0;
  for (final token in normalizeTokens(title)) {
    if (hay.contains(token)) score += 2;
  }
  for (final token in normalizeTokens(artist)) {
    if (hay.contains(token)) score += 3;
  }
  return score;
}

T? pickBestSearchMatch<T extends MatchableSearchHit>(
  List<T> results,
  String title,
  String artist,
) {
  if (results.isEmpty) return null;

  var best = results.first;
  var bestScore = scoreSearchMatch(best, title, artist);

  for (var i = 1; i < results.length; i++) {
    final candidate = results[i];
    final score = scoreSearchMatch(candidate, title, artist);
    if (score > bestScore) {
      best = candidate;
      bestScore = score;
    }
  }

  if (bestScore < 2) return null;
  return best;
}

/// Adapter for ranking YouTube search hits.
class SearchHitView implements MatchableSearchHit {
  const SearchHitView({
    required this.title,
    required this.channelTitle,
  });

  @override
  final String title;
  @override
  final String channelTitle;
}
