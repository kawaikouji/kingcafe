import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

import 'sound_engine.dart';
import 'wav_synth.dart';

SoundEngine createPlatformSoundEngine() => _MobileSoundEngine();

/// Android / iOS 向け：純Dart合成WAVを事前キャッシュして複数チャンネルで低遅延再生
class _MobileSoundEngine extends SoundEngine {
  static const int _poolSize = 4;

  final List<AudioPlayer> _players = <AudioPlayer>[];
  final Map<SoundEffect, Uint8List> _cache = <SoundEffect, Uint8List>{};
  int _nextIndex = 0;
  bool _initialized = false;

  @override
  bool enabled = true;

  @override
  void unlock() {
    if (_initialized) return;
    _initialized = true;
    try {
      for (int i = 0; i < _poolSize; i++) {
        final player = AudioPlayer();
        unawaited(player.setReleaseMode(ReleaseMode.stop));
        unawaited(player.setPlayerMode(PlayerMode.lowLatency));
        _players.add(player);
      }
      for (final effect in SoundEffect.values) {
        _cache[effect] = WavSynth.synthesize(effect);
      }
    } catch (_) {
      // テスト環境等でプラットフォームチャネル未登録でも安全に無視
    }
  }

  @override
  void play(SoundEffect effect) {
    if (!enabled) return;
    if (!_initialized) unlock();
    if (_players.isEmpty) return;

    final bytes = _cache.putIfAbsent(effect, () => WavSynth.synthesize(effect));
    final player = _players[_nextIndex];
    _nextIndex = (_nextIndex + 1) % _players.length;

    unawaited(_playSafe(player, bytes));
  }

  Future<void> _playSafe(AudioPlayer player, Uint8List bytes) async {
    try {
      await player.stop();
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {
      // 再生失敗でもゲームを止めない
    }
  }

  @override
  void dispose() {
    for (final player in _players) {
      unawaited(player.dispose());
    }
    _players.clear();
  }
}
