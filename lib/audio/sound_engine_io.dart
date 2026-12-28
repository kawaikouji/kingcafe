import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'sound_engine.dart';
import 'wav_synth.dart';

SoundEngine createPlatformSoundEngine() => _MobileSoundEngine();

/// Android / iOS 向け：AudioPool事前ロード＋AudioContext非競合設定による確実な効果音＆BGM再生
class _MobileSoundEngine extends SoundEngine {
  static const double _bgmVolume = 0.35;
  static const double _seVolume = 0.90;

  static final AudioContext _gameAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const <AVAudioSessionOptions>{
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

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

  @override
  void unlock() {
    if (_initialized) {
      if (_enabled && !_bgmStarted && !_bgmPaused) {
        startBgm();
      }
      return;
    }
    _initialized = true;
    try {
      unawaited(AudioPlayer.global.setAudioContext(_gameAudioContext));

      // 全効果音を AudioPool で事前プリロード（初回再生時の遅延・取りこぼしを防止）
      for (final effect in SoundEffect.values) {
        _getOrCreatePool(effect);
      }

      final bgm = AudioPlayer();
      unawaited(bgm.setAudioContext(_gameAudioContext));
      unawaited(bgm.setReleaseMode(ReleaseMode.loop));
      unawaited(bgm.setVolume(_bgmVolume));
      _bgmPlayer = bgm;
      if (_enabled && !_bgmPaused) {
        startBgm();
      }
    } catch (_) {
      // テスト環境等でプラットフォームチャネル未登録でも安全に無視
    }
  }

  Future<AudioPool> _getOrCreatePool(SoundEffect effect) {
    return _poolFutures.putIfAbsent(effect, () {
      return AudioPool.create(
        source: AssetSource(SoundRecipes.assetPathFor(effect)),
        minPlayers: 1,
        maxPlayers: 3,
        audioContext: _gameAudioContext,
        playerMode: PlayerMode.mediaPlayer,
      );
    });
  }

  @override
  void startBgm() {
    if (!_enabled) return;
    if (!_initialized) {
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
    unawaited(_playSafe(effect));
  }

  Future<void> _playSafe(SoundEffect effect) async {
    try {
      final pool = await _getOrCreatePool(effect);
      await pool.start(volume: _seVolume);
    } catch (_) {
      // 再生失敗でもゲームを止めない
    }
  }

  @override
  void dispose() {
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
