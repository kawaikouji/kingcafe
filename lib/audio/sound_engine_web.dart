import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:web/web.dart' as web;
import 'sound_engine.dart';
import 'wav_synth.dart';

SoundEngine createPlatformSoundEngine() => _WebAudioSoundEngine();

/// Web Audio API / AudioPlayers 効果音＋BGMエンジン
class _WebAudioSoundEngine extends SoundEngine {
  static const double _bgmVolume = 0.35;
  static const double _seVolume = 0.90;

  web.AudioContext? _ctx;
  final Map<SoundEffect, Future<AudioPool>> _poolFutures =
      <SoundEffect, Future<AudioPool>>{};
  AudioPlayer? _bgmPlayer;
  bool _initialized = false;
  bool _bgmStarted = false;
  bool _bgmPaused = false;
  bool _enabled = true;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    if (!value) {
      unawaited(_pauseBgmSafe());
    } else if (!_bgmPaused) {
      startBgm();
    }
  }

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
    if (!_initialized) {
      _initialized = true;
      try {
        for (final effect in SoundEffect.values) {
          _getOrCreatePool(effect);
        }
        final bgm = AudioPlayer();
        unawaited(bgm.setReleaseMode(ReleaseMode.loop));
        unawaited(bgm.setVolume(_bgmVolume));
        _bgmPlayer = bgm;
      } catch (_) {}
    }
    if (_enabled && !_bgmStarted && !_bgmPaused) {
      startBgm();
    }
  }

  Future<AudioPool> _getOrCreatePool(SoundEffect effect) {
    return _poolFutures.putIfAbsent(effect, () {
      return AudioPool.create(
        source: AssetSource(SoundRecipes.assetPathFor(effect)),
        minPlayers: 1,
        maxPlayers: 3,
        playerMode: PlayerMode.mediaPlayer,
      );
    });
  }

  @override
  void startBgm() {
    if (!_enabled) return;
    if (_bgmPlayer == null) {
      unlock();
      return;
    }
    final bgm = _bgmPlayer;
    if (bgm == null) return;
    _bgmPaused = false;
    unawaited(_startBgmSafe(bgm));
  }

  Future<void> _startBgmSafe(AudioPlayer bgm) async {
    try {
      if (!_bgmStarted) {
        _bgmStarted = true;
        await bgm.play(AssetSource('audio/cafe_bgm.wav'), volume: _bgmVolume);
      } else {
        await bgm.resume();
      }
    } catch (_) {
      _bgmStarted = false;
    }
  }

  Future<void> _pauseBgmSafe() async {
    try {
      await _bgmPlayer?.pause();
    } catch (_) {}
  }

  @override
  void stopBgm() {
    _bgmStarted = false;
    _bgmPaused = false;
    try {
      unawaited(_bgmPlayer?.stop());
    } catch (_) {}
  }

  @override
  void setBgmPaused(bool paused) {
    _bgmPaused = paused;
    if (paused) {
      unawaited(_pauseBgmSafe());
    } else if (_enabled) {
      startBgm();
    }
  }

  @override
  void play(SoundEffect effect) {
    if (!_enabled) return;
    if (!_initialized) unlock();
    unawaited(_playSeAsset(effect));
  }

  Future<void> _playSeAsset(SoundEffect effect) async {
    try {
      final pool = await _getOrCreatePool(effect);
      await pool.start(volume: _seVolume);
    } catch (_) {
      _playWebAudioFallback(effect);
    }
  }

  void _playWebAudioFallback(SoundEffect effect) {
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
    for (final future in _poolFutures.values) {
      unawaited(future.then((AudioPool pool) => pool.dispose()).catchError((_) {}));
    }
    _poolFutures.clear();
    try {
      unawaited(_bgmPlayer?.dispose());
    } catch (_) {}
    _bgmPlayer = null;
  }
}
