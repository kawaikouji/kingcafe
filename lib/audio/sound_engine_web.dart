import 'package:web/web.dart' as web;
import 'sound_engine.dart';
import 'wav_synth.dart';

SoundEngine createPlatformSoundEngine() => _WebAudioSoundEngine();

/// Web Audio API によるゼロ遅延プロシージャル効果音エンジン
class _WebAudioSoundEngine extends SoundEngine {
  web.AudioContext? _ctx;

  @override
  bool enabled = true;

  web.AudioContext? _ensureContext() {
    try {
      _ctx ??= web.AudioContext();
      final ctx = _ctx;
      if (ctx != null && ctx.state == 'suspended') {
        ctx.resume();
      }
      return ctx;
    } catch (_) {
      return null;
    }
  }

  @override
  void unlock() {
    _ensureContext();
  }

  @override
  void play(SoundEffect effect) {
    if (!enabled) return;
    final ctx = _ensureContext();
    if (ctx == null) return;

    final now = ctx.currentTime;
    final tones = SoundRecipes.tonesFor(effect);

    for (final tone in tones) {
      try {
        final osc = ctx.createOscillator();
        final gain = ctx.createGain();

        osc.type = _waveName(tone.wave);

        final t0 = now + tone.startSec;
        final t1 = t0 + tone.durationSec;
        final attackEnd = t0 + (tone.durationSec * 0.08).clamp(0.005, 0.025);

        osc.frequency.setValueAtTime(tone.freqStart, t0);
        if ((tone.freqEnd - tone.freqStart).abs() > 0.1) {
          osc.frequency.linearRampToValueAtTime(tone.freqEnd, t1);
        }

        gain.gain.setValueAtTime(0.0001, t0);
        gain.gain.linearRampToValueAtTime(tone.volume, attackEnd);
        gain.gain.exponentialRampToValueAtTime(0.0001, t1);

        osc.connect(gain);
        gain.connect(ctx.destination);

        osc.start(t0);
        osc.stop(t1 + 0.02);
      } catch (_) {
        // ブラウザ制限や非対応環境でも例外を握りつぶしゲーム進行を阻害しない
      }
    }
  }

  String _waveName(SynthWave wave) {
    switch (wave) {
      case SynthWave.sine:
        return 'sine';
      case SynthWave.triangle:
        return 'triangle';
      case SynthWave.square:
        return 'square';
      case SynthWave.saw:
        return 'sawtooth';
    }
  }

  @override
  void dispose() {
    try {
      _ctx?.close();
    } catch (_) {}
    _ctx = null;
  }
}
