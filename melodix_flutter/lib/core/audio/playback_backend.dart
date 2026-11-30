/// Which engine owns actual audio/video output.
///
/// - [youtubeIframe]: official YouTube IFrame Player (Path A).
/// - [localAudio]: just_audio for device files / authorized streams (Path B).
/// - [none]: selection only / idle chrome (mini-player stub era).
enum PlaybackBackend {
  none,
  youtubeIframe,
  localAudio,
}
