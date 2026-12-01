// Melodix Home brand filter — urbano español / latino actual.
// Seed artists drive catalog ranking; off-brand noise is dropped.

const urbanSeedArtists = <String>[
  'Quevedo',
  'Saiko',
  'Clarent',
  'Don Kbrn',
  'Morad',
  'RVFV',
  'Omar Montes',
  'Lola Indigo',
  'Dellafuente',
  'Recycled J',
  'Haze',
  'Cruz Cafune',
  'Sticky M.A.',
  'Abhir Hathi',
  'Guleed',
  'Beny Jr',
  'Bad Bunny',
  'Eladio Carrion',
  'Feid',
  'Rauw Alejandro',
  'Myke Towers',
  'Mora',
  'Jhayco',
  'Ozuna',
  'Anuel AA',
  'Karol G',
  'J Balvin',
  'Bryant Myers',
  'Arcangel',
  'Young Miko',
  'Tainy',
  'Sech',
  'Duki',
  'Nicki Nicole',
  'Tiago PZK',
  'Peso Pluma',
  'Farruko',
  'Nicky Jam',
  'Maluma',
  'Daddy Yankee',
  'Jowell & Randy',
  'Lunay',
  'Chencho Corleone',
  'Omar Courtz',
  'Dei V',
  'Cris Mj',
  'Blessd',
  'Kapo',
  'FloyyMenor',
  'Jhony Beltran',
];

/// Subconjunto “caliente” para álbumes recientes (API artist/albums).
const urbanHotArtists = <String>[
  'Quevedo',
  'Saiko',
  'Feid',
  'Bad Bunny',
  'Eladio Carrion',
  'Rauw Alejandro',
  'Myke Towers',
  'Mora',
  'Young Miko',
  'Duki',
  'Clarent',
  'Don Kbrn',
  'Omar Courtz',
  'Dei V',
  'Blessd',
  'Karol G',
  'Anuel AA',
  'Peso Pluma',
  'Cris Mj',
  'FloyyMenor',
];

final _offBrand = RegExp(
  r'soundtrack|original motion picture|original score|\bscore\b|broadway|cast recording|orchestra|philharmonic|symphon|opera\b|ballet|video game|disney|pixar|lofi beats|study beats|meditation|yoga|white noise|audiobook|podcast|christmas hits|kids songs|nursery rhymes|classical hits|mozart|beethoven|bach\b|deathcore|metalcore|\bpunk\b|\bmetal\b|marimba|noise colectivo',
  caseSensitive: false,
);

final _compilationNoise = RegExp(
  r'reggaeton 20\d{2}|trap 20\d{2}|éxitos urbanos|exitos urbanos|grandes éxitos|grandes exitos|lo mejor de|best of|hits of|summer hits|verano 20\d{2}|party mix|workout|gym hits',
  caseSensitive: false,
);

final _onBrandHint = RegExp(
  r'reggaeton|reggaet[oó]n|urbano|latin(?:o|a)?|dembow|perreo|espa[nñ]ol|castellano|corrido|salsa|bachata|cumbia|trap (?:latino|espa[nñ]ol)|latin trap|pop latino|musica urbana|música urbana',
  caseSensitive: false,
);

final _blockedArtists = RegExp(
  r'^(planet b|the locust|dead cross|kool keith|dr\.?\s*octagon|noise colectivo|la mejor musica|various artists|varios artistas)$',
  caseSensitive: false,
);

String _normalizeArtist(String name) {
  const map = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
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
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
  };
  final lower = name.toLowerCase().trim();
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(map[ch] ?? ch);
  }
  return buf.toString().replaceAll(RegExp(r'[\u0300-\u036f]'), '');
}

final _seedNormalized = urbanSeedArtists.map(_normalizeArtist).toList();

String _primaryArtist(String artistName) {
  final parts = artistName.split(RegExp(r'[,&]| feat\.? | ft\.? |\s+x\s+', caseSensitive: false));
  final primary = parts.isNotEmpty ? parts.first.trim() : artistName;
  return primary;
}

bool isBlockedHomeArtist([String artistName = '']) {
  final raw = artistName.trim();
  if (raw.isEmpty) return false;
  if (_blockedArtists.hasMatch(raw)) return true;
  final primary = _primaryArtist(raw);
  return primary != raw && _blockedArtists.hasMatch(primary);
}

/// True if artist (or primary) matches a seed (accent-insensitive).
bool matchesUrbanSeed(String artistName) {
  final primary = _normalizeArtist(_primaryArtist(artistName));
  if (primary.isEmpty) return false;
  return _seedNormalized.any(
    (seed) =>
        primary == seed || primary.contains(seed) || seed.contains(primary),
  );
}

bool isOnBrandHomeItem(String title, String artist) {
  if (isBlockedHomeArtist(artist)) return false;
  final blob = '$title $artist';
  if (_offBrand.hasMatch(blob)) return false;
  if (_compilationNoise.hasMatch(title) && !matchesUrbanSeed(artist)) {
    return false;
  }
  if (RegExp(
    r'various artists|varios artistas|multi-?artists|compilation',
    caseSensitive: false,
  ).hasMatch(artist)) {
    return _onBrandHint.hasMatch(blob);
  }
  return true;
}

bool prefersUrbanHint(String title, String artist) {
  if (matchesUrbanSeed(artist)) return true;
  return _onBrandHint.hasMatch('$title $artist');
}

/// Rank: seed artist first, then urban keyword hints.
int urbanRankScore(String title, String artist) {
  if (matchesUrbanSeed(artist)) return 0;
  if (_onBrandHint.hasMatch('$title $artist')) return 1;
  return 2;
}

/// Lower = fresher. Missing date sorts last among same brand rank.
int releaseFreshnessScore(String? releaseDate) {
  if (releaseDate == null || releaseDate.isEmpty) return 9999;
  final t = DateTime.tryParse(releaseDate);
  if (t == null) return 9999;
  final ageDays =
      DateTime.now().difference(t).inMilliseconds / (1000 * 60 * 60 * 24);
  if (ageDays < 0) return 0;
  return ageDays.round().clamp(0, 1 << 30);
}
