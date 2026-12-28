import 'dart:math' as math;
import 'dart:typed_data';

enum SoundEffect {
  popStep0,
  popStep1,
  popStep2,
  popStep3,
  completeBell,
  perfectFanfare,
  mistakeBuzzer,
  feverFanfare,
  stageClear,
  gameOver,
  boosterSmile,
  boosterAutoChef,
  boosterBerryRush,
  angryLeave,
  uiTap,
  coinPurchase,
  serveSwoosh,
}

enum SynthWave { sine, triangle, square, saw }

class SynthTone {
  const SynthTone({
    required this.startSec,
    required this.durationSec,
    required this.freqStart,
    double? freqEnd,
    this.volume = 0.28,
    this.wave = SynthWave.sine,
  }) : freqEnd = freqEnd ?? freqStart;

  final double startSec;
  final double durationSec;
  final double freqStart;
  final double freqEnd;
  final double volume;
  final SynthWave wave;
}

/// 全効果音の楽譜・波形定義（Web Audio API / モバイルWAV合成の両方で共通利用）
abstract final class SoundRecipes {
  static String assetPathFor(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.popStep0:
        return 'audio/se_pop_step_0.wav';
      case SoundEffect.popStep1:
        return 'audio/se_pop_step_1.wav';
      case SoundEffect.popStep2:
        return 'audio/se_pop_step_2.wav';
      case SoundEffect.popStep3:
        return 'audio/se_pop_step_3.wav';
      case SoundEffect.completeBell:
        return 'audio/se_complete_bell.wav';
      case SoundEffect.perfectFanfare:
        return 'audio/se_perfect_fanfare.wav';
      case SoundEffect.mistakeBuzzer:
        return 'audio/se_mistake_buzzer.wav';
      case SoundEffect.feverFanfare:
        return 'audio/se_fever_fanfare.wav';
      case SoundEffect.stageClear:
        return 'audio/se_stage_clear.wav';
      case SoundEffect.gameOver:
        return 'audio/se_game_over.wav';
      case SoundEffect.boosterSmile:
        return 'audio/se_booster_smile.wav';
      case SoundEffect.boosterAutoChef:
        return 'audio/se_booster_auto_chef.wav';
      case SoundEffect.boosterBerryRush:
        return 'audio/se_booster_berry_rush.wav';
      case SoundEffect.angryLeave:
        return 'audio/se_angry_leave.wav';
      case SoundEffect.uiTap:
        return 'audio/se_ui_tap.wav';
      case SoundEffect.coinPurchase:
        return 'audio/se_coin_purchase.wav';
      case SoundEffect.serveSwoosh:
        return 'audio/se_serve_swoosh.wav';
    }
  }

  static List<SynthTone> tonesFor(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.popStep0:
        return const <SynthTone>[
          SynthTone(startSec: 0.0, durationSec: 0.11, freqStart: 440, freqEnd: 620, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.02, durationSec: 0.08, freqStart: 880, freqEnd: 990, volume: 0.12, wave: SynthWave.triangle),
        ];
      case SoundEffect.popStep1:
        return const <SynthTone>[
          SynthTone(startSec: 0.0, durationSec: 0.11, freqStart: 554, freqEnd: 740, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.02, durationSec: 0.08, freqStart: 1108, freqEnd: 1240, volume: 0.12, wave: SynthWave.triangle),
        ];
      case SoundEffect.popStep2:
        return const <SynthTone>[
          SynthTone(startSec: 0.0, durationSec: 0.12, freqStart: 659, freqEnd: 880, volume: 0.32, wave: SynthWave.sine),
          SynthTone(startSec: 0.02, durationSec: 0.09, freqStart: 1318, freqEnd: 1480, volume: 0.14, wave: SynthWave.triangle),
        ];
      case SoundEffect.popStep3:
        return const <SynthTone>[
          SynthTone(startSec: 0.0, durationSec: 0.14, freqStart: 784, freqEnd: 1046, volume: 0.34, wave: SynthWave.sine),
          SynthTone(startSec: 0.02, durationSec: 0.11, freqStart: 1568, freqEnd: 1760, volume: 0.16, wave: SynthWave.triangle),
        ];
      case SoundEffect.completeBell:
        return const <SynthTone>[
          SynthTone(startSec: 0.0, durationSec: 0.28, freqStart: 1046.5, volume: 0.26, wave: SynthWave.sine),
          SynthTone(startSec: 0.0, durationSec: 0.20, freqStart: 2093.0, volume: 0.14, wave: SynthWave.triangle),
          SynthTone(startSec: 0.07, durationSec: 0.34, freqStart: 1568.0, volume: 0.28, wave: SynthWave.sine),
          SynthTone(startSec: 0.07, durationSec: 0.24, freqStart: 3136.0, volume: 0.10, wave: SynthWave.sine),
        ];
      case SoundEffect.perfectFanfare:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.11, freqStart: 523.25, volume: 0.25, wave: SynthWave.triangle),
          SynthTone(startSec: 0.07, durationSec: 0.11, freqStart: 659.25, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.14, durationSec: 0.12, freqStart: 783.99, volume: 0.28, wave: SynthWave.triangle),
          SynthTone(startSec: 0.21, durationSec: 0.32, freqStart: 1046.5, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.21, durationSec: 0.28, freqStart: 1318.5, volume: 0.18, wave: SynthWave.triangle),
          SynthTone(startSec: 0.21, durationSec: 0.25, freqStart: 1568.0, volume: 0.14, wave: SynthWave.sine),
        ];
      case SoundEffect.mistakeBuzzer:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.13, freqStart: 220, freqEnd: 175, volume: 0.22, wave: SynthWave.saw),
          SynthTone(startSec: 0.11, durationSec: 0.17, freqStart: 165, freqEnd: 120, volume: 0.22, wave: SynthWave.square),
        ];
      case SoundEffect.feverFanfare:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.10, freqStart: 523.25, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.07, durationSec: 0.10, freqStart: 659.25, volume: 0.25, wave: SynthWave.triangle),
          SynthTone(startSec: 0.14, durationSec: 0.10, freqStart: 783.99, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.21, durationSec: 0.10, freqStart: 1046.5, volume: 0.28, wave: SynthWave.triangle),
          SynthTone(startSec: 0.28, durationSec: 0.12, freqStart: 1318.5, volume: 0.28, wave: SynthWave.sine),
          SynthTone(startSec: 0.36, durationSec: 0.42, freqStart: 1568.0, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.36, durationSec: 0.42, freqStart: 1046.5, volume: 0.20, wave: SynthWave.triangle),
          SynthTone(startSec: 0.36, durationSec: 0.42, freqStart: 2093.0, volume: 0.14, wave: SynthWave.sine),
        ];
      case SoundEffect.stageClear:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.12, freqStart: 523.25, volume: 0.25, wave: SynthWave.triangle),
          SynthTone(startSec: 0.10, durationSec: 0.12, freqStart: 659.25, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.20, durationSec: 0.12, freqStart: 783.99, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.30, durationSec: 0.18, freqStart: 1046.5, volume: 0.28, wave: SynthWave.sine),
          SynthTone(startSec: 0.44, durationSec: 0.12, freqStart: 880.0, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.54, durationSec: 0.48, freqStart: 1046.5, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.54, durationSec: 0.48, freqStart: 1318.5, volume: 0.20, wave: SynthWave.sine),
          SynthTone(startSec: 0.54, durationSec: 0.48, freqStart: 1568.0, volume: 0.16, wave: SynthWave.triangle),
        ];
      case SoundEffect.gameOver:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.18, freqStart: 440, freqEnd: 415, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.18, durationSec: 0.18, freqStart: 392, freqEnd: 370, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.36, durationSec: 0.20, freqStart: 349, freqEnd: 330, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.56, durationSec: 0.42, freqStart: 293.66, freqEnd: 246.94, volume: 0.25, wave: SynthWave.sine),
        ];
      case SoundEffect.boosterSmile:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.14, freqStart: 587.33, volume: 0.24, wave: SynthWave.sine),
          SynthTone(startSec: 0.08, durationSec: 0.14, freqStart: 739.99, volume: 0.24, wave: SynthWave.sine),
          SynthTone(startSec: 0.16, durationSec: 0.16, freqStart: 880.00, volume: 0.26, wave: SynthWave.sine),
          SynthTone(startSec: 0.24, durationSec: 0.30, freqStart: 1174.66, volume: 0.28, wave: SynthWave.sine),
        ];
      case SoundEffect.boosterAutoChef:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.10, freqStart: 659.25, volume: 0.24, wave: SynthWave.triangle),
          SynthTone(startSec: 0.07, durationSec: 0.10, freqStart: 987.77, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.15, durationSec: 0.24, freqStart: 1318.51, volume: 0.28, wave: SynthWave.sine),
        ];
      case SoundEffect.boosterBerryRush:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.12, freqStart: 523.25, freqEnd: 783.99, volume: 0.26, wave: SynthWave.triangle),
          SynthTone(startSec: 0.08, durationSec: 0.14, freqStart: 783.99, freqEnd: 1046.5, volume: 0.28, wave: SynthWave.triangle),
          SynthTone(startSec: 0.16, durationSec: 0.34, freqStart: 1046.5, freqEnd: 1568.0, volume: 0.30, wave: SynthWave.sine),
          SynthTone(startSec: 0.22, durationSec: 0.32, freqStart: 2093.0, volume: 0.16, wave: SynthWave.sine),
        ];
      case SoundEffect.angryLeave:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.15, freqStart: 310, freqEnd: 200, volume: 0.24, wave: SynthWave.saw),
          SynthTone(startSec: 0.12, durationSec: 0.22, freqStart: 210, freqEnd: 130, volume: 0.24, wave: SynthWave.saw),
        ];
      case SoundEffect.uiTap:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.07, freqStart: 740, freqEnd: 920, volume: 0.20, wave: SynthWave.sine),
        ];
      case SoundEffect.coinPurchase:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.12, freqStart: 987.77, volume: 0.24, wave: SynthWave.sine),
          SynthTone(startSec: 0.08, durationSec: 0.26, freqStart: 1318.51, volume: 0.28, wave: SynthWave.sine),
        ];
      case SoundEffect.serveSwoosh:
        return const <SynthTone>[
          SynthTone(startSec: 0.00, durationSec: 0.14, freqStart: 520, freqEnd: 980, volume: 0.24, wave: SynthWave.sine),
        ];
    }
  }
}

/// 純Dart PCM 16-bit WAV シンセサイザー（Android / iOS 向けオフライン効果音生成）
abstract final class WavSynth {
  static const int _sampleRate = 22050;

  static Uint8List synthesize(SoundEffect effect) {
    final tones = SoundRecipes.tonesFor(effect);
    double maxSec = 0.08;
    for (final tone in tones) {
      final end = tone.startSec + tone.durationSec;
      if (end > maxSec) maxSec = end;
    }

    final totalSamples = ((maxSec + 0.02) * _sampleRate).ceil();
    final mix = Float64List(totalSamples);

    for (final tone in tones) {
      final startIdx = (tone.startSec * _sampleRate).floor();
      final count = (tone.durationSec * _sampleRate).ceil();
      double phase = 0.0;
      for (int i = 0; i < count; i++) {
        final idx = startIdx + i;
        if (idx < 0 || idx >= totalSamples) continue;
        final progress = i / math.max(1, count - 1);
        final freq = tone.freqStart + (tone.freqEnd - tone.freqStart) * progress;
        phase += 2.0 * math.pi * freq / _sampleRate;

        final attack = (progress / 0.06).clamp(0.0, 1.0);
        final decay = math.pow(1.0 - progress, 1.35).toDouble();
        final env = attack * decay;

        final sample = _sampleWave(tone.wave, phase);
        mix[idx] += sample * tone.volume * env;
      }
    }

    return _encodePcm16Wav(mix, _sampleRate);
  }

  static double _sampleWave(SynthWave wave, double phase) {
    final norm = (phase / (2.0 * math.pi)) % 1.0;
    switch (wave) {
      case SynthWave.sine:
        return math.sin(phase);
      case SynthWave.triangle:
        return 4.0 * (norm - 0.5).abs() - 1.0;
      case SynthWave.square:
        return norm < 0.5 ? 0.8 : -0.8;
      case SynthWave.saw:
        return 2.0 * norm - 1.0;
    }
  }

  static Uint8List _encodePcm16Wav(Float64List samples, int sampleRate) {
    final dataSize = samples.length * 2;
    final bytes = ByteData(44 + dataSize);

    void writeAscii(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        bytes.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little); // PCM header size
    bytes.setUint16(20, 1, Endian.little); // PCM format
    bytes.setUint16(22, 1, Endian.little); // Mono
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    bytes.setUint16(32, 2, Endian.little); // Block align
    bytes.setUint16(34, 16, Endian.little); // Bits per sample
    writeAscii(36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-0.98, 0.98);
      bytes.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
    }

    return bytes.buffer.asUint8List();
  }
}
