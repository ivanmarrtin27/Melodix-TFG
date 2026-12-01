import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';

import 'package:web/web.dart' as web;

var _deezerJsonpSeq = 0;

/// Browser — Deezer blocks CORS XHR/fetch; use official JSONP (`output=jsonp`).
Future<Map<String, dynamic>?> deezerGetJson(String url) async {
  // Parallel Future.wait can share the same microsecond — must be unique.
  final cb =
      'melodixDz_${_deezerJsonpSeq++}_${Random().nextInt(1 << 30)}';
  final sep = url.contains('?') ? '&' : '?';
  final src = '$url${sep}output=jsonp&callback=$cb';

  final completer = Completer<Map<String, dynamic>?>();
  web.HTMLScriptElement? script;

  void finish(Map<String, dynamic>? value) {
    if (completer.isCompleted) return;
    try {
      globalContext.delete(cb.toJS);
    } catch (_) {}
    script?.remove();
    completer.complete(value);
  }

  final jsCb = ((JSAny data) {
    try {
      final raw = data.dartify();
      if (raw is Map<String, dynamic>) {
        finish(raw);
      } else if (raw is Map) {
        finish(Map<String, dynamic>.from(raw));
      } else {
        finish(null);
      }
    } catch (_) {
      finish(null);
    }
  }).toJS;

  globalContext.setProperty(cb.toJS, jsCb);

  script = web.document.createElement('script') as web.HTMLScriptElement;
  script.async = true;
  script.src = src;
  web.document.head?.append(script);

  return completer.future.timeout(
    const Duration(seconds: 15),
    onTimeout: () {
      finish(null);
      return null;
    },
  );
}
