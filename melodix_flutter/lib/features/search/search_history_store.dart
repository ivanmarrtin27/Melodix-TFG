import 'package:shared_preferences/shared_preferences.dart';

/// Local recent search queries (SharedPreferences). No server sync in F6.
class SearchHistoryStore {
  SearchHistoryStore({this._prefs});

  static const key = 'melodix_search_history';
  static const maxItems = 12;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<String>> load() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getStringList(key) ?? const <String>[];
    return List<String>.unmodifiable(
      raw.map((e) => e.trim()).where((e) => e.isNotEmpty),
    );
  }

  /// Inserts [query] at the front, de-duped (case-insensitive), capped.
  Future<List<String>> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return load();

    final prefs = await _ensurePrefs();
    final current = List<String>.from(prefs.getStringList(key) ?? const []);
    current.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    current.insert(0, q);
    if (current.length > maxItems) {
      current.removeRange(maxItems, current.length);
    }
    await prefs.setStringList(key, current);
    return List<String>.unmodifiable(current);
  }

  Future<List<String>> remove(String query) async {
    final q = query.trim();
    final prefs = await _ensurePrefs();
    final current = List<String>.from(prefs.getStringList(key) ?? const []);
    current.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    await prefs.setStringList(key, current);
    return List<String>.unmodifiable(current);
  }

  Future<void> clear() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(key);
  }
}
