import 'sound_engine.dart';

SoundEngine createPlatformSoundEngine() => _NoopSoundEngine();

class _NoopSoundEngine extends SoundEngine {
  @override
  bool enabled = true;

  @override
  void unlock() {}

  @override
  void startBgm() {}

  @override
  void stopBgm() {}

  @override
  void setBgmPaused(bool paused) {}

  @override
  void play(SoundEffect effect) {}

  @override
  void dispose() {}
}
