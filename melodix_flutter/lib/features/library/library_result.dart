/// Result wrapper for library mutations / loads (no exceptions for UX paths).
sealed class LibraryResult<T> {
  const LibraryResult();

  bool get ok => this is LibraryOk<T>;

  T? get dataOrNull => switch (this) {
        LibraryOk<T>(:final data) => data,
        LibraryErr<T>() => null,
      };

  String? get messageOrNull => switch (this) {
        LibraryOk<T>() => null,
        LibraryErr<T>(:final message) => message,
      };
}

final class LibraryOk<T> extends LibraryResult<T> {
  const LibraryOk(this.data);
  final T data;
}

final class LibraryErr<T> extends LibraryResult<T> {
  const LibraryErr(this.message);
  final String message;
}

/// Success payload for delete / remove ops (avoid invalid `LibraryResult<true>`).
typedef LibraryDone = bool;
