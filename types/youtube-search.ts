/** Result item from Edge Function `youtube-search` (server-shaped). */
export type YoutubeSearchResult = {
  videoId: string;
  title: string;
  channelTitle: string;
  thumbnailUrl: string | null;
};

export type YoutubeSearchSuccess = {
  results: YoutubeSearchResult[];
  query: string;
};

export type YoutubeSearchErrorCode =
  | 'missing_auth'
  | 'invalid_auth'
  | 'rate_limited'
  | 'misconfigured'
  | 'invalid_query'
  | 'invalid_body'
  | 'quota_exceeded'
  | 'upstream_error'
  | 'method_not_allowed'
  | 'internal'
  | 'network'
  | 'unknown';

export type YoutubeSearchFailure = {
  error: YoutubeSearchErrorCode | string;
  message: string;
};
