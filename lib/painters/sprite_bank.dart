import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../models/game_models.dart';

/// Nano Banana で生成したシェフ＆6種動物の透過表情スプライト（計28枚）を管理するキャッシュ
class CafeSpriteBank {
  final Map<String, ui.Image> _images = <String, ui.Image>{};
  bool _loaded = false;
  bool _disposed = false;

  bool get isLoaded => _loaded;

  static String _animalKey(AnimalType animal, CustomerExpression expr) =>
      '${animal.name}_${expr.name}';

  static String _chefKey(ChefExpression expr) => 'chef_${expr.name}';

  ui.Image? animalSprite(AnimalType animal, CustomerExpression expr) =>
      _images[_animalKey(animal, expr)];

  ui.Image? chefSprite(ChefExpression expr) => _images[_chefKey(expr)];

  /// 全28スプライトを並列プリロードする（テスト環境等で失敗しても安全に継続）
  Future<void> loadAll() async {
    if (_loaded || _disposed) return;

    final keys = <String>[
      for (final expr in ChefExpression.values) _chefKey(expr),
      for (final animal in AnimalType.values)
        for (final expr in CustomerExpression.values) _animalKey(animal, expr),
    ];

    await Future.wait(keys.map(_loadOne));
    if (!_disposed) {
      _loaded = true;
    }
  }

  Future<void> _loadOne(String key) async {
    try {
      final data = await rootBundle.load('assets/sprites/$key.png');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (_disposed) {
        frame.image.dispose();
        return;
      }
      _images[key] = frame.image;
    } catch (_) {
      // アセット未同梱の単体テスト環境などではフォールバック描画に任せる
    }
  }

  void dispose() {
    _disposed = true;
    for (final img in _images.values) {
      img.dispose();
    }
    _images.clear();
  }
}
