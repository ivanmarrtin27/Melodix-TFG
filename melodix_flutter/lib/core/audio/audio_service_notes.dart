/// Notes for Path B background playback (`audio_service`).
///
/// Dependency is declared in `pubspec.yaml` for the local-files path.
/// Full [AudioHandler] wiring is deferred until:
/// 1) IFrame player (F5) exists for catalog streaming, and
/// 2) a local library scanner feeds [LocalFileMediaStub].
///
/// Do **not** use `audio_service` / `just_audio` to play ripped YouTube audio.
library;
