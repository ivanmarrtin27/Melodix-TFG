/// Time-of-day greeting in Spanish (local clock).
String homeGreetingForHour(int hour) {
  final h = hour.clamp(0, 23);
  if (h >= 5 && h < 12) return 'Buenos días';
  if (h >= 12 && h < 20) return 'Buenas tardes';
  return 'Buenas noches';
}

String homeGreetingNow([DateTime? now]) {
  return homeGreetingForHour((now ?? DateTime.now()).hour);
}
