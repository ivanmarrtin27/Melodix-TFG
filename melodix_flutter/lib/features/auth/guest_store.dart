import 'package:shared_preferences/shared_preferences.dart';

/// Local guest flag — persists across restarts (no Supabase session).
class GuestStore {
  GuestStore({this._prefs});

  static const key = 'melodix_guest_mode';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<bool> isGuest() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(key) ?? false;
  }

  Future<void> setGuest(bool value) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(key, value);
  }

  Future<void> clear() => setGuest(false);
}
