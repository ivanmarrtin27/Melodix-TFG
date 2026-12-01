/// What a [MediaProvider] can do. Playback is split by legal path.
enum MediaCapability {
  /// Metadata / chart / browse catalogs (e.g. Deezer charts).
  catalog,

  /// Text search returning playable or resolvable hits.
  search,

  /// Cover / artist imagery URLs.
  artwork,

  /// Official YouTube IFrame session (Path A).
  playbackIframe,

  /// Local files or authorized HTTP streams via just_audio (Path B).
  playbackLocal,
}
