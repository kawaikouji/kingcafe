import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import '../models/shop_catalog.dart';
import 'decor_painter.dart';
import 'draw_helpers.dart';

/// Nano Banana 表情スプライト（6種動物×4表情・シェフ×4表情）と注文吹き出し・銀トレイを描画するペインター
abstract final class CafeCharactersPainter {
  static final Paint _spritePaint = Paint()..filterQuality = FilterQuality.medium;

  static void paintCustomers(Canvas canvas, CafeGameController game) {
    for (int i = 0; i < game.customers.length; i++) {
      final slot = game.customers[i];
      final cx = CafeLayout.customerCenterX[i];
      final isTarget = game.phase == GamePhase.playing &&
          !slot.isEmpty &&
          game.targetSlotIndex == i;

      _drawAnimalSlot(canvas, game, slot, cx, isTarget);

      if (!slot.isEmpty &&
          game.phase != GamePhase.title &&
          game.phase != GamePhase.howToPlay) {
        _drawOrderBubble(canvas, game, slot, cx, isTarget);
      }
    }
  }

  static void _drawAnimalSlot(
    Canvas canvas,
    CafeGameController game,
    CustomerSlot slot,
    double cx,
    bool isTarget,
  ) {
    // 退店フェードアウト（喜・怒）
    if (slot.isEmpty) {
      if (slot.happyTimer > 0) {
        final alpha = (slot.happyTimer / 0.65).clamp(0.0, 1.0);
        final lift = (1.0 - alpha) * 16.0;
        _drawAnimalSprite(
          canvas,
          game,
          slot.animal,
          CustomerExpression.happy,
          bottomCenter: Offset(cx, 267 - lift),
          scaleX: 1.0 + (1.0 - alpha) * 0.05,
          scaleY: 1.0 + (1.0 - alpha) * 0.05,
          opacity: alpha,
        );
      } else if (slot.angryTimer > 0) {
        final alpha = (slot.angryTimer / 0.85).clamp(0.0, 1.0);
        final shake = math.sin(game.elapsedTotal * 48.0) * 3.2;
        _drawAnimalSprite(
          canvas,
          game,
          slot.animal,
          CustomerExpression.angry,
          bottomCenter: Offset(cx + shake, 267),
          scaleX: 1.0,
          scaleY: 1.0,
          opacity: alpha,
        );
      }
      return;
    }

    // 表情選択（通常 / 喜 / 焦り / 怒）
    final CustomerExpression expression;
    if (slot.happyTimer > 0 || game.isFever) {
      expression = CustomerExpression.happy;
    } else if (slot.patience < 0.35) {
      expression = CustomerExpression.hurry;
    } else {
      expression = CustomerExpression.normal;
    }

    // 登場アニメ＆呼吸スカッシュ＆ストレッチ＆焦りブルブル
    final easeOut = 1.0 - math.pow(1.0 - slot.enterProgress, 3).toDouble();
    final enterOffsetY = (1.0 - easeOut) * 26.0;
    final breathWave = math.sin(game.elapsedTotal * 3.1 + slot.slotIndex * 1.6);
    final bounce = slot.bounceTimer > 0
        ? math.sin(slot.bounceTimer * math.pi * 4) * 5.0
        : 0.0;
    final urgentShake = (game.phase == GamePhase.playing &&
            !game.isPendingGameOver &&
            !game.isFever &&
            slot.patience < 0.25)
        ? math.sin(game.elapsedTotal * 30.0) * 1.9
        : 0.0;

    final sx = 1.0 - breathWave * 0.018 + (bounce > 0 ? 0.03 : 0.0);
    final sy = 1.0 + breathWave * 0.022 + (bounce > 0 ? 0.04 : 0.0);

    _drawAnimalSprite(
      canvas,
      game,
      slot.animal,
      expression,
      bottomCenter: Offset(cx + urgentShake, 267 + enterOffsetY - bounce.abs() * 0.6),
      scaleX: sx,
      scaleY: sy,
      opacity: easeOut.clamp(0.0, 1.0),
    );

    if (isTarget) {
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx - 38, 222),
        5.5,
        color: CafePalette.hudGoldLight,
        rotation: game.elapsedTotal * 2.2,
        glow: true,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx + 38, 222),
        5.0,
        color: CafePalette.hudPinkLight,
        rotation: -game.elapsedTotal * 2.2,
        glow: true,
      );
    }
  }

  static void _drawAnimalSprite(
    Canvas canvas,
    CafeGameController game,
    AnimalType animal,
    CustomerExpression expression, {
    required Offset bottomCenter,
    required double scaleX,
    required double scaleY,
    required double opacity,
  }) {
    final ui.Image? image = game.sprites.animalSprite(animal, expression);
    // カウンター上に自然な影を添える
    canvas.drawOval(
      Rect.fromCenter(
        center: bottomCenter.translate(0, -1),
        width: 58 * scaleX,
        height: 9,
      ),
      CafeDrawHelpers.softBlurPaint(
        CafePalette.outlineBrown.withValues(alpha: 0.16 * opacity),
        2.5,
      ),
    );

    const double spriteSize = 78.0;
    canvas.save();
    canvas.translate(bottomCenter.dx, bottomCenter.dy);
    canvas.scale(scaleX, scaleY);

    if (image != null) {
      final src = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      final dst = Rect.fromLTWH(
        -spriteSize / 2,
        -spriteSize + 2,
        spriteSize,
        spriteSize,
      );
      if (opacity < 0.999) {
        final p = Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Colors.white.withValues(alpha: opacity);
        canvas.drawImageRect(image, src, dst, p);
      } else {
        canvas.drawImageRect(image, src, dst, _spritePaint);
      }
    } else {
      // アセット未ロード時（ロード直後の数フレームやテスト環境）の軽量プレースホルダ
      canvas.drawCircle(
        const Offset(0, -32),
        22,
        Paint()..color = CafePalette.pastelCream.withValues(alpha: opacity),
      );
      canvas.drawCircle(
        const Offset(0, -32),
        22,
        CafeDrawHelpers.outlinePaint(width: 1.5),
      );
    }

    canvas.restore();
  }

  /// 頭上の注文吹き出し（完成スイーツイラスト＋順番レシピアイコン＋待ち時間バー）
  static void _drawOrderBubble(
    Canvas canvas,
    CafeGameController game,
    CustomerSlot slot,
    double cx,
    bool isTarget,
  ) {
    final bubbleRect = Rect.fromCenter(center: Offset(cx, 143), width: 100, height: 80);
    final rrect = RRect.fromRectAndRadius(bubbleRect, const Radius.circular(14));

    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.16), 3.0),
    );

    final tail = Path()
      ..moveTo(cx - 6.5, bubbleRect.bottom - 1)
      ..lineTo(cx, bubbleRect.bottom + 7)
      ..lineTo(cx + 6.5, bubbleRect.bottom - 1)
      ..close();

    final fillColor = isTarget ? const Color(0xFFFFFDF6) : const Color(0xFFFFFEFA);
    final fillPaint = Paint()..color = fillColor;
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawPath(tail, fillPaint);

    // 外枠（外光ストローク限定で吹き出し内はクリアなクリーム白）
    if (isTarget) {
      final glowPulse = 0.5 + 0.5 * math.sin(game.elapsedTotal * 7.0);
      canvas.drawRRect(
        rrect.inflate(2.2),
        CafeDrawHelpers.softBlurPaint(
          CafePalette.hudPink.withValues(alpha: 0.30 + glowPulse * 0.25),
          3.2,
        )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0,
      );
      canvas.drawRRect(
        rrect,
        CafeDrawHelpers.outlinePaint(width: 2.3, color: CafePalette.hudPink),
      );
    } else {
      canvas.drawRRect(
        rrect,
        CafeDrawHelpers.outlinePaint(width: 1.4, color: CafeDrawHelpers.softLine),
      );
    }
    canvas.drawPath(
      tail,
      CafeDrawHelpers.outlinePaint(
        width: isTarget ? 2.0 : 1.4,
        color: isTarget ? CafePalette.hudPink : CafeDrawHelpers.softLine,
      ),
    );
    canvas.drawLine(
      Offset(cx - 5.8, bubbleRect.bottom - 0.5),
      Offset(cx + 5.8, bubbleRect.bottom - 0.5),
      Paint()
        ..color = fillColor
        ..strokeWidth = 3.2,
    );

    if (isTarget) {
      final bob = math.sin(game.elapsedTotal * 7.5) * 1.0;
      final tagRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, bubbleRect.top + 1 + bob), width: 46, height: 12.5),
        const Radius.circular(6.5),
      );
      canvas.drawRRect(tagRect, Paint()..color = CafePalette.hudPink);
      canvas.drawRRect(
        tagRect,
        CafeDrawHelpers.outlinePaint(width: 1.1, color: CafePalette.hudGoldLight),
      );
      CafeDrawHelpers.drawLabel(
        canvas,
        'ORDER ▼',
        Offset(cx, bubbleRect.top + 1 + bob),
        fontSize: 7.2,
        color: Colors.white,
        fontWeight: FontWeight.w900,
      );
    }

    // 1) 上段: 完成スイーツイラスト
    CafeDrawHelpers.drawFinishedSweet(
      canvas,
      slot.recipe.style,
      Offset(cx, 125.5),
      35.0,
      isFeverSpecial: game.isFever,
    );

    // 2) 中段: 順番レシピミニアイコン列
    final steps = slot.recipe.steps;
    final count = steps.length;
    final slotSize = count <= 3 ? 21.0 : 19.5;
    final gap = count <= 3 ? 5.0 : 2.5;
    final totalW = count * slotSize + (count - 1) * gap;
    final startX = cx - totalW / 2 + slotSize / 2;
    const rowY = 157.0;

    for (int s = 0; s < count; s++) {
      final ix = startX + s * (slotSize + gap);
      final done = isTarget && s < game.traySteps.length;
      final isNext = isTarget && !game.trayReadyToServe && s == game.traySteps.length;

      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(ix, rowY), width: slotSize, height: slotSize),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        pill,
        Paint()
          ..color = done
              ? const Color(0xFFDCFCE7)
              : steps[s].cardColor.withValues(alpha: 0.92),
      );
      canvas.drawRRect(
        pill,
        CafeDrawHelpers.outlinePaint(
          width: isNext ? 1.9 : 1.0,
          color: isNext
              ? CafePalette.hudPink
              : (done ? CafePalette.leafGreenDark : steps[s].borderColor),
        ),
      );

      CafeDrawHelpers.drawIngredientIcon(
        canvas,
        steps[s],
        Offset(ix, rowY),
        slotSize * 0.74,
      );

      if (done) {
        canvas.drawCircle(
          Offset(ix + slotSize * 0.34, rowY - slotSize * 0.34),
          4.5,
          Paint()..color = CafePalette.leafGreenDark,
        );
        final chk = Path()
          ..moveTo(ix + slotSize * 0.34 - 2.1, rowY - slotSize * 0.34)
          ..lineTo(ix + slotSize * 0.34 - 0.5, rowY - slotSize * 0.34 + 1.7)
          ..lineTo(ix + slotSize * 0.34 + 2.3, rowY - slotSize * 0.34 - 1.7);
        canvas.drawPath(
          chk,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // 3) 下段: ぷっくり待ち時間バー
    final barRect = Rect.fromCenter(center: Offset(cx, 175.5), width: 82, height: 8.5);
    final barRRect = RRect.fromRectAndRadius(barRect, const Radius.circular(4.5));
    canvas.drawRRect(barRRect, Paint()..color = const Color(0xFF8C6854));

    final p = slot.patience.clamp(0.0, 1.0);
    if (p > 0.01) {
      final fillW = barRect.width * p;
      final fillRect = Rect.fromLTWH(barRect.left, barRect.top, fillW, barRect.height);
      final fillRRect = RRect.fromRectAndRadius(fillRect, const Radius.circular(4.5));

      final List<Color> barColors;
      if (game.isFever) {
        barColors = const <Color>[Color(0xFFF472B6), Color(0xFFFACC15), Color(0xFF38BDF8)];
      } else if (p > 0.55) {
        barColors = const <Color>[Color(0xFF4ADE80), Color(0xFFA3E635), Color(0xFFFACC15)];
      } else if (p > 0.28) {
        barColors = const <Color>[Color(0xFFFACC15), Color(0xFFFB923C)];
      } else {
        barColors = const <Color>[Color(0xFFF97316), CafePalette.patienceRed];
      }

      canvas.drawRRect(
        fillRRect,
        Paint()..shader = LinearGradient(colors: barColors).createShader(barRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barRect.left + 2.5, barRect.top + 1.3, math.max(0, fillW - 5), 2.3),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.52),
      );
    }
    canvas.drawRRect(barRRect, CafeDrawHelpers.outlinePaint(width: 1.3));
  }

  /// 主役シェフ「いちごの王さま」（アイコン同一絵柄のNano Banana 4表情スプライト）＆銀トレイ盛り付け
  static void paintStrawberryKingAndTray(Canvas canvas, CafeGameController game) {
    final ChefExpression expr;
    switch (game.kingMood) {
      case KingMood.fever:
        expr = ChefExpression.fever;
      case KingMood.happy:
        expr = ChefExpression.happy;
      case KingMood.mistake:
        expr = ChefExpression.mistake;
      case KingMood.idle:
      case KingMood.cooking:
        expr = ChefExpression.normal;
    }

    final bounceArc = math.sin(game.kingBounce * math.pi);
    final breathWave = math.sin(game.elapsedTotal * 3.4);
    final mistakeShake = game.kingMood == KingMood.mistake
        ? math.sin(game.elapsedTotal * 44.0) * 2.5
        : 0.0;

    final sx = 1.0 - breathWave * 0.015 + bounceArc * 0.045;
    final sy = 1.0 + breathWave * 0.018 + bounceArc * 0.055;
    final bottomCenter = Offset(
      CafeLayout.kingCenter.dx + mistakeShake,
      385.0 - bounceArc * 8.0,
    );

    // 装備中のアバターオーラ（シェフの背後に描画）
    final auraItem = game.storage.equippedItem(ShopCategory.avatarAura);
    if (auraItem != null) {
      CafeDecorPainter.paintChefAura(
        canvas,
        bottomCenter.translate(0, -50),
        game.elapsedTotal,
        auraItem,
      );
    }

    // FEVER中は王さまの背後に黄金＆ピンクオーラ
    if (game.isFever) {
      canvas.drawCircle(
        bottomCenter.translate(0, -50),
        58,
        CafeDrawHelpers.softBlurPaint(CafePalette.hudGoldLight.withValues(alpha: 0.65), 14),
      );
    }

    // 柔らかい接地シャドウ
    canvas.drawOval(
      Rect.fromCenter(center: bottomCenter.translate(0, -2), width: 66, height: 11),
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.18), 3.0),
    );

    const double chefSize = 104.0;
    final ui.Image? chefImg = game.sprites.chefSprite(expr);

    canvas.save();
    canvas.translate(bottomCenter.dx, bottomCenter.dy);
    canvas.scale(sx, sy);

    if (chefImg != null) {
      final src = Rect.fromLTWH(
        0,
        0,
        chefImg.width.toDouble(),
        chefImg.height.toDouble(),
      );
      const dst = Rect.fromLTWH(-chefSize / 2, -chefSize + 2, chefSize, chefSize);
      canvas.drawImageRect(chefImg, src, dst, _spritePaint);
    } else {
      // アセット未ロード時の軽量フォールバック
      canvas.drawCircle(const Offset(0, -48), 32, Paint()..color = CafePalette.strawberryRed);
      canvas.drawCircle(const Offset(0, -48), 32, CafeDrawHelpers.outlinePaint(width: 1.8));
    }

    // 装備中のアバター頭飾り＆胸元アクセ（シェフの動きに完全追従！）
    final headItem = game.storage.equippedItem(ShopCategory.avatarHead);
    if (headItem != null) {
      CafeDecorPainter.paintChefHeadAccessory(
        canvas,
        const Offset(0, -96),
        game.elapsedTotal,
        headItem,
      );
    }
    final neckItem = game.storage.equippedItem(ShopCategory.avatarNeck);
    if (neckItem != null) {
      CafeDecorPainter.paintChefNeckAccessory(
        canvas,
        const Offset(0, -22),
        game.elapsedTotal,
        neckItem,
      );
    }

    canvas.restore();

    // 銀トレイ上のスイーツ描画
    if (game.phase == GamePhase.title || game.phase == GamePhase.howToPlay) {
      CafeDrawHelpers.drawFinishedSweet(
        canvas,
        SweetStyle.parfait,
        CafeLayout.trayCenter.translate(0, -10),
        60.0,
        isFeverSpecial: false,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(-34, -22),
        7.5,
        rotation: game.elapsedTotal * 1.8,
        glow: true,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(32, -12),
        6.5,
        rotation: -game.elapsedTotal * 1.8,
        glow: true,
      );
    } else {
      final targetStyle = game.activeTargetCustomer?.recipe.style ?? SweetStyle.parfait;
      CafeDrawHelpers.drawTrayAssembly(
        canvas,
        CafeLayout.trayCenter.translate(0, 4),
        game.traySteps,
        isCompleted: game.trayReadyToServe,
        targetStyle: targetStyle,
        isFever: game.isFever,
        pulse: game.elapsedTotal,
      );
      if (game.trayReadyToServe && !game.storage.autoServe) {
        final bob = math.sin(game.elapsedTotal * 8) * 3;
        CafeDrawHelpers.drawStrokedText(
          canvas,
          '↑ SWIPE / TAP!',
          CafeLayout.trayCenter.translate(0, -48 + bob),
          fontSize: 12,
          fillColor: CafePalette.hudGoldLight,
          strokeWidth: 3.0,
        );
      }
    }
  }
}
