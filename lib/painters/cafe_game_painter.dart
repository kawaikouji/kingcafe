import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import 'background_painter.dart';
import 'characters_painter.dart';
import 'hud_and_controls_painter.dart';

/// 論理サイズ 360x640（9:16）を高精細スケーリングで統括描画する CustomPainter
class CafeGamePainter extends CustomPainter {
  CafeGamePainter({required this.controller}) : super(repaint: controller);

  final CafeGameController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / CafeLayout.width;
    final scaleY = size.height / CafeLayout.height;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(scaleX, scaleY);

    // ミス・怒り退店時の画面シェイク演出
    if (controller.screenShake > 0.1) {
      final sx = math.sin(controller.elapsedTotal * 65.0) * controller.screenShake;
      final sy = math.cos(controller.elapsedTotal * 55.0) * controller.screenShake * 0.5;
      canvas.translate(sx, sy);
    }

    // 1. カフェ内装・カウンター・厨房・銀トレイ（100種インテリア装備をリアルタイム反映）
    CafeBackgroundPainter.paint(
      canvas,
      storage: controller.storage,
      time: controller.elapsedTotal,
      isFever: controller.isFever,
      smileTeaFlash: controller.smileTeaFlash,
      berryRushFlash: controller.berryRushFlash,
    );

    // 2. 動物お客さん3匹 & 吹き出し注文
    CafeCharactersPainter.paintCustomers(canvas, controller);

    // 3. 主役「いちごの王さま」 & 銀トレイ盛り付けスイーツ
    CafeCharactersPainter.paintStrawberryKingAndTray(canvas, controller);

    // 4. 上部HUD・4食材ボタン・下部濃紺操作パネル・エフェクト
    CafeHudAndControlsPainter.paintAll(canvas, controller);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CafeGamePainter oldDelegate) {
    return oldDelegate.controller != controller;
  }
}
