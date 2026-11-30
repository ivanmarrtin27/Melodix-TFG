/// Lightweight cancel flag for Deezer / catalog fetches (AbortSignal equivalent).
class CancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;

  void throwIfCancelled() {
    if (_cancelled) {
      throw const CancelledException();
    }
  }
}

class CancelledException implements Exception {
  const CancelledException();

  @override
  String toString() => 'CancelledException';
}
