/// Result item from Edge Function `youtube-search` (server-shaped).
class YoutubeSearchResult {
  const YoutubeSearchResult({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    this.thumbnailUrl,
  });

  final String videoId;
  final String title;
  final String channelTitle;
  final String? thumbnailUrl;

  factory YoutubeSearchResult.fromJson(Map<String, dynamic> json) {
    return YoutubeSearchResult(
      videoId: json['videoId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      channelTitle: json['channelTitle'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }
}

class YoutubeSearchSuccess {
  const YoutubeSearchSuccess({
    required this.results,
    required this.query,
  });

  final List<YoutubeSearchResult> results;
  final String query;

  factory YoutubeSearchSuccess.fromJson(Map<String, dynamic> json) {
    final raw = json['results'];
    final results = <YoutubeSearchResult>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          results.add(YoutubeSearchResult.fromJson(item));
        } else if (item is Map) {
          results.add(
            YoutubeSearchResult.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    return YoutubeSearchSuccess(
      results: results,
      query: json['query'] as String? ?? '',
    );
  }
}

class YoutubeSearchFailure {
  const YoutubeSearchFailure({
    required this.error,
    required this.message,
  });

  final String error;
  final String message;

  factory YoutubeSearchFailure.fromJson(Map<String, dynamic> json) {
    return YoutubeSearchFailure(
      error: json['error']?.toString() ?? 'unknown',
      message: json['message']?.toString() ?? '',
    );
  }
}
