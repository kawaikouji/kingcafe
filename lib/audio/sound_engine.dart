import 'wav_synth.dart';
import 'sound_engine_stub.dart'
    if (dart.library.js_interop) 'sound_engine_web.dart'
    if (dart.library.io) 'sound_engine_io.dart';

export 'wav_synth.dart' show SoundEffect;

/// Web では Web Audio API、Android/iOS では純Dart合成WAV + AudioPlayers で再生する効果音エンジン
abstract class SoundEngine {
  SoundEngine();

  factory SoundEngine.create() => createPlatformSoundEngine();

  bool get enabled;
  set enabled(bool value);

  /// 初回ユーザー操作時に AudioContext やネイティブプレイヤーを初期化
  void unlock();

  void startBgm();

  void stopBgm();

  void setBgmPaused(bool paused);

  void play(SoundEffect effect);

  void playStepPop(int stepIndex) {
    final idx = stepIndex.clamp(0, 3);
    switch (idx) {
      case 0:
        play(SoundEffect.popStep0);
      case 1:
        play(SoundEffect.popStep1);
      case 2:
        play(SoundEffect.popStep2);
      default:
        play(SoundEffect.popStep3);
    }
  }

  void dispose();
}
