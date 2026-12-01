import 'dart:convert';

import 'package:http/http.dart' as http;

/// Mobile / desktop / tests — plain HTTP to Deezer.
Future<Map<String, dynamic>?> deezerGetJson(String url) async {
  final res = await http.get(Uri.parse(url));
  if (res.statusCode < 200 || res.statusCode >= 300) return null;
  final decoded = jsonDecode(res.body);
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) return Map<String, dynamic>.from(decoded);
  return null;
}
