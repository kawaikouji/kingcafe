import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import 'draw_helpers.dart';

/// 3匹の動物お客さん（吹き出し注文＋レシピアイコン＋待ち時間バー）と
/// 主役「いちごの王さま」＆銀トレイ盛り付けを描画するペインター
abstract final class CafeCharactersPainter {
  static void paintCustomers(Canvas canvas, CafeGameController game) {
    for (int i = 0; i < game.customers.length; i++) {
      final slot = game.customers[i];
      final cx = CafeLayout.customerCenterX[i];
      final isTarget = game.phase == GamePhase.playing &&
          !slot.isEmpty &&
          game.targetSlotIndex == i;

      _drawAnimalSlot(canvas, game, slot, cx, isTarget);

      if (!slot.isEmpty) {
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
    // 退店中（笑顔または怒りフェードアウト）
    if (slot.isEmpty) {
      if (slot.happyTimer > 0) {
        final alpha = (slot.happyTimer / 0.65).clamp(0.0, 1.0);
        canvas.saveLayer(
          Rect.fromCenter(center: Offset(cx, 232), width: 100, height: 110),
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
        _drawAnimalBody(
          canvas,
          slot.animal,
          Offset(cx, 236 - (1 - alpha) * 14),
          happy: true,
          angry: false,
          sweating: false,
          time: game.elapsedTotal,
        );
        canvas.restore();
      } else if (slot.angryTimer > 0) {
        final alpha = (slot.angryTimer / 0.85).clamp(0.0, 1.0);
        canvas.saveLayer(
          Rect.fromCenter(center: Offset(cx, 232), width: 100, height: 110),
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
        final shake = math.sin(game.elapsedTotal * 45) * 3.0;
        _drawAnimalBody(
          canvas,
          slot.animal,
          Offset(cx + shake, 236),
          happy: false,
          angry: true,
          sweating: false,
          time: game.elapsedTotal,
        );
        canvas.restore();
      }
      return;
    }

    // 登場アニメ＆呼吸揺れ
    final easeOut = 1.0 - math.pow(1.0 - slot.enterProgress, 3).toDouble();
    final enterOffsetY = (1.0 - easeOut) * 26.0;
    final breath = math.sin(game.elapsedTotal * 3.0 + slot.slotIndex * 1.6) * 1.8;
    final bounce = slot.bounceTimer > 0
        ? -math.sin(slot.bounceTimer * math.pi * 4) * 5.0
        : 0.0;
    final urgentShake = (!game.isFever && slot.patience < 0.25)
        ? math.sin(game.elapsedTotal * 28.0) * 1.8
        : 0.0;

    final pos = Offset(cx + urgentShake, 236 + enterOffsetY + breath + bounce);
    _drawAnimalBody(
      canvas,
      slot.animal,
      pos,
      happy: slot.happyTimer > 0 || game.isFever,
      angry: false,
      sweating: !game.isFever && slot.patience < 0.30,
      time: game.elapsedTotal,
    );

    // ターゲット中のお客さんにはカウンター上にキラキラハイライト
    if (isTarget) {
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx - 34, 224),
        5.5,
        color: CafePalette.hudGoldLight,
        rotation: game.elapsedTotal * 2.4,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx + 34, 224),
        5.0,
        color: CafePalette.hudPinkLight,
        rotation: -game.elapsedTotal * 2.4,
      );
    }
  }

  static void _drawAnimalBody(
    Canvas canvas,
    AnimalType animal,
    Offset center, {
    required bool happy,
    required bool angry,
    required bool sweating,
    required double time,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (animal) {
      case AnimalType.rabbit:
        _drawRabbit(canvas, happy: happy, angry: angry, sweating: sweating);
      case AnimalType.bear:
        _drawBear(canvas, happy: happy, angry: angry, sweating: sweating);
      case AnimalType.chick:
        _drawChick(canvas, happy: happy, angry: angry, sweating: sweating);
    }

    // 焦り汗マーク
    if (sweating) {
      final dropPath = Path()
        ..moveTo(24, -14)
        ..quadraticBezierTo(30, -4, 24, -1)
        ..quadraticBezierTo(18, -4, 24, -14)
        ..close();
      canvas.drawPath(dropPath, Paint()..color = const Color(0xFF38BDF8));
      canvas.drawPath(dropPath, CafeDrawHelpers.outlinePaint(width: 1.1));
    }

    // 怒り青筋マーク
    if (angry) {
      final angryPaint = CafeDrawHelpers.outlinePaint(
        width: 2.2,
        color: CafePalette.strawberryRed,
      );
      canvas.drawLine(const Offset(18, -22), const Offset(24, -18), angryPaint);
      canvas.drawLine(const Offset(24, -22), const Offset(18, -18), angryPaint);
    }

    canvas.restore();
  }

  static void _drawRabbit(
    Canvas canvas, {
    required bool happy,
    required bool angry,
    required bool sweating,
  }) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.9);

    // 長い両耳
    void drawEar(double x, double tilt) {
      canvas.save();
      canvas.translate(x, -26);
      canvas.rotate(tilt);
      final outer = const Rect.fromLTWH(-7.5, -26, 15, 32);
      canvas.drawOval(outer, Paint()..color = Colors.white);
      canvas.drawOval(outer, stroke);
      final inner = const Rect.fromLTWH(-4.0, -21, 8, 22);
      canvas.drawOval(inner, Paint()..color = const Color(0xFFFBCFE8));
      canvas.restore();
    }

    drawEar(-12, -0.14);
    drawEar(12, 0.14);

    // 胴体（白い肩）
    final body = Path()
      ..moveTo(-22, 30)
      ..quadraticBezierTo(-18, 12, 0, 12)
      ..quadraticBezierTo(18, 12, 22, 30)
      ..close();
    canvas.drawPath(body, Paint()..color = Colors.white);
    canvas.drawPath(body, stroke);

    // 顔
    final head = const Rect.fromLTWH(-26, -24, 52, 42);
    canvas.drawOval(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.3),
          colors: <Color>[Colors.white, Color(0xFFFFF5F5)],
        ).createShader(head),
    );
    canvas.drawOval(head, stroke);

    // 右耳元の可愛いピンクのリボン
    canvas.save();
    canvas.translate(12, -24);
    canvas.rotate(0.28);
    final ribbonPaint = Paint()..color = const Color(0xFFF9A8D4);
    canvas.drawOval(const Rect.fromLTWH(-12, -5, 11, 10), ribbonPaint);
    canvas.drawOval(const Rect.fromLTWH(-12, -5, 11, 10), CafeDrawHelpers.outlinePaint(width: 1.4));
    canvas.drawOval(const Rect.fromLTWH(1, -5, 11, 10), ribbonPaint);
    canvas.drawOval(const Rect.fromLTWH(1, -5, 11, 10), CafeDrawHelpers.outlinePaint(width: 1.4));
    canvas.drawCircle(Offset.zero, 3.6, Paint()..color = const Color(0xFFF472B6));
    canvas.drawCircle(Offset.zero, 3.6, CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.restore();

    _drawCuteFace(
      canvas,
      eyeY: -3,
      eyeSpan: 11,
      cheekColor: const Color(0xFFFDA4AF),
      happy: happy,
      angry: angry,
      sweating: sweating,
      hasMuzzle: false,
    );
  }

  static void _drawBear(
    Canvas canvas, {
    required bool happy,
    required bool angry,
    required bool sweating,
  }) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.9);
    const bearBrown = Color(0xFFC59369);
    const bearLight = Color(0xFFE6C5A3);

    // 丸耳
    for (final ex in <double>[-20.0, 20.0]) {
      canvas.drawCircle(Offset(ex, -20), 9.5, Paint()..color = bearBrown);
      canvas.drawCircle(Offset(ex, -20), 9.5, stroke);
      canvas.drawCircle(Offset(ex, -20), 5.0, Paint()..color = bearLight);
    }

    // 胴体
    final body = Path()
      ..moveTo(-25, 30)
      ..quadraticBezierTo(-22, 12, 0, 12)
      ..quadraticBezierTo(22, 12, 25, 30)
      ..close();
    canvas.drawPath(body, Paint()..color = bearBrown);
    canvas.drawPath(body, stroke);

    // 水玉バンダナ
    final scarf = Path()
      ..moveTo(-16, 15)
      ..quadraticBezierTo(0, 20, 16, 15)
      ..lineTo(0, 30)
      ..close();
    canvas.drawPath(scarf, Paint()..color = const Color(0xFFFDE8D4));
    canvas.drawPath(scarf, CafeDrawHelpers.outlinePaint(width: 1.4));

    // 顔
    final head = const Rect.fromLTWH(-27, -23, 54, 42);
    canvas.drawOval(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          colors: <Color>[Color(0xFFD6A880), bearBrown],
        ).createShader(head),
    );
    canvas.drawOval(head, stroke);

    // クリーム色の口周り
    canvas.drawOval(
      const Rect.fromLTWH(-11, -1, 22, 15),
      Paint()..color = const Color(0xFFFFF3E0),
    );

    _drawCuteFace(
      canvas,
      eyeY: -4,
      eyeSpan: 12,
      cheekColor: const Color(0xFFFCA5A5),
      happy: happy,
      angry: angry,
      sweating: sweating,
      hasMuzzle: true,
    );
  }

  static void _drawChick(
    Canvas canvas, {
    required bool happy,
    required bool angry,
    required bool sweating,
  }) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.9);

    // まん丸ひよこボディ
    final body = Path()
      ..moveTo(-26, 30)
      ..quadraticBezierTo(-26, 10, -20, 4)
      ..quadraticBezierTo(0, 8, 20, 4)
      ..quadraticBezierTo(26, 10, 26, 30)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFFDE047));
    canvas.drawPath(body, stroke);

    // 顔
    final head = const Rect.fromLTWH(-25, -22, 50, 42);
    canvas.drawOval(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          colors: <Color>[Color(0xFFFEF08A), Color(0xFFFACC15)],
        ).createShader(head),
    );
    canvas.drawOval(head, stroke);

    // 頭の真っ赤ないちご帽！
    canvas.save();
    canvas.translate(9, -22);
    canvas.rotate(0.28);
    final hatRect = const Rect.fromLTWH(-15, -10, 30, 18);
    canvas.drawOval(
      hatRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: <Color>[Color(0xFFFF6B7A), CafePalette.strawberryRed],
        ).createShader(hatRect),
    );
    canvas.drawOval(hatRect, CafeDrawHelpers.outlinePaint(width: 1.5));
    // 種
    final seed = Paint()..color = const Color(0xFFFEF08A);
    canvas.drawCircle(const Offset(-6, -1), 1.2, seed);
    canvas.drawCircle(const Offset(0, 2), 1.2, seed);
    canvas.drawCircle(const Offset(6, -1), 1.2, seed);
    // 緑ヘタ
    final leaf = Path()
      ..moveTo(0, -10)
      ..lineTo(-8, -14)
      ..lineTo(-2, -7)
      ..lineTo(0, -13)
      ..lineTo(2, -7)
      ..lineTo(8, -14)
      ..close();
    canvas.drawPath(leaf, Paint()..color = CafePalette.leafGreen);
    canvas.drawPath(leaf, CafeDrawHelpers.outlinePaint(width: 1.1));
    canvas.restore();

    // 瞳＆ほっぺ
    final eyePaint = Paint()..color = CafePalette.outlineBrown;
    if (happy) {
      for (final ex in <double>[-11.0, 11.0]) {
        final arc = Path()
          ..moveTo(ex - 4, -2)
          ..quadraticBezierTo(ex, -7, ex + 4, -2);
        canvas.drawPath(arc, CafeDrawHelpers.outlinePaint(width: 2.0));
      }
    } else {
      for (final ex in <double>[-11.0, 11.0]) {
        canvas.drawCircle(Offset(ex, -3), 3.1, eyePaint);
        canvas.drawCircle(Offset(ex - 1, -4.2), 1.0, Paint()..color = Colors.white);
      }
      if (angry) {
        canvas.drawLine(const Offset(-15, -8), const Offset(-7, -5), stroke);
        canvas.drawLine(const Offset(15, -8), const Offset(7, -5), stroke);
      }
    }
    canvas.drawOval(
      const Rect.fromLTWH(-20, 1, 8, 5),
      Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.75),
    );
    canvas.drawOval(
      const Rect.fromLTWH(12, 1, 8, 5),
      Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.75),
    );

    // オレンジのくちばし
    final beak = Path()
      ..moveTo(-6, 1)
      ..quadraticBezierTo(0, -4, 6, 1)
      ..quadraticBezierTo(0, 7, -6, 1)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFFB923C));
    canvas.drawPath(beak, CafeDrawHelpers.outlinePaint(width: 1.4));
  }

  static void _drawCuteFace(
    Canvas canvas, {
    required double eyeY,
    required double eyeSpan,
    required Color cheekColor,
    required bool happy,
    required bool angry,
    required bool sweating,
    required bool hasMuzzle,
  }) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.8);
    final eyePaint = Paint()..color = CafePalette.outlineBrown;

    if (happy) {
      for (final ex in <double>[-eyeSpan, eyeSpan]) {
        final arc = Path()
          ..moveTo(ex - 4, eyeY + 1)
          ..quadraticBezierTo(ex, eyeY - 4.5, ex + 4, eyeY + 1);
        canvas.drawPath(arc, stroke);
      }
    } else {
      for (final ex in <double>[-eyeSpan, eyeSpan]) {
        canvas.drawCircle(Offset(ex, eyeY), 3.2, eyePaint);
        canvas.drawCircle(Offset(ex - 1.1, eyeY - 1.2), 1.1, Paint()..color = Colors.white);
      }
      if (angry) {
        canvas.drawLine(Offset(-eyeSpan - 4, eyeY - 6), Offset(-eyeSpan + 4, eyeY - 3), stroke);
        canvas.drawLine(Offset(eyeSpan + 4, eyeY - 6), Offset(eyeSpan - 4, eyeY - 3), stroke);
      }
    }

    // ほっぺ
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-eyeSpan - 5, eyeY + 6), width: 9, height: 5.5),
      Paint()..color = cheekColor.withValues(alpha: 0.7),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(eyeSpan + 5, eyeY + 6), width: 9, height: 5.5),
      Paint()..color = cheekColor.withValues(alpha: 0.7),
    );

    // 鼻＆口
    if (hasMuzzle) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, eyeY + 5), width: 6, height: 4.5),
        eyePaint,
      );
    } else {
      canvas.drawCircle(Offset(0, eyeY + 3.5), 1.7, Paint()..color = const Color(0xFFF472B6));
    }

    if (angry || sweating) {
      // への字または焦り口
      final mouth = Path()
        ..moveTo(-4, eyeY + 11)
        ..quadraticBezierTo(0, eyeY + 7.5, 4, eyeY + 11);
      canvas.drawPath(mouth, stroke);
    } else {
      // にっこり猫口
      final smile = Path()
        ..moveTo(-4.5, eyeY + 8)
        ..quadraticBezierTo(0, eyeY + 13.5, 4.5, eyeY + 8);
      canvas.drawPath(smile, stroke);
      if (happy) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(0, eyeY + 10.5), width: 5.5, height: 4.5),
          Paint()..color = const Color(0xFFFB7185),
        );
      }
    }
  }

  /// 頭上の注文吹き出し（スイーツイラスト＋順番レシピアイコン＋待ち時間バー）
  static void _drawOrderBubble(
    Canvas canvas,
    CafeGameController game,
    CustomerSlot slot,
    double cx,
    bool isTarget,
  ) {
    // 吹き出し位置を少し下げて上部ステータス行（y: 90..105）と確実に分離
    final bubbleRect = Rect.fromCenter(center: Offset(cx, 157), width: 100, height: 80);
    final rrect = RRect.fromRectAndRadius(bubbleRect, const Radius.circular(13));

    // ドロップシャドウ
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      Paint()..color = CafePalette.outlineBrown.withValues(alpha: 0.16),
    );

    // 吹き出し本体＋しっぽパス
    final tail = Path()
      ..moveTo(cx - 7, bubbleRect.bottom - 1)
      ..lineTo(cx, bubbleRect.bottom + 10)
      ..lineTo(cx + 7, bubbleRect.bottom - 1)
      ..close();

    final fillPaint = Paint()
      ..color = isTarget ? const Color(0xFFFFFBF2) : const Color(0xFFFFFDF9);
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawPath(tail, fillPaint);

    // 外枠（ターゲット中はピンクゴールド太枠でくっきり強調）
    if (isTarget) {
      final glowPulse = 0.5 + 0.5 * math.sin(game.elapsedTotal * 7.0);
      canvas.drawRRect(
        rrect.inflate(2.5),
        Paint()
          ..color = CafePalette.hudPink.withValues(alpha: 0.25 + glowPulse * 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0,
      );
      canvas.drawRRect(
        rrect,
        CafeDrawHelpers.outlinePaint(width: 2.6, color: CafePalette.hudPink),
      );
    } else {
      canvas.drawRRect(rrect, CafeDrawHelpers.outlinePaint(width: 1.8));
    }
    canvas.drawPath(
      tail,
      CafeDrawHelpers.outlinePaint(
        width: isTarget ? 2.2 : 1.7,
        color: isTarget ? CafePalette.hudPink : CafePalette.outlineBrown,
      ),
    );
    // しっぽの境界線を白で自然に繋ぐ
    canvas.drawLine(
      Offset(cx - 5.5, bubbleRect.bottom - 0.5),
      Offset(cx + 5.5, bubbleRect.bottom - 0.5),
      Paint()
        ..color = fillPaint.color
        ..strokeWidth = 3.0,
    );

    // ターゲット中バッジ（吹き出し上辺に綺麗に収め、タイマー・ライフと絶対に重ならない配置）
    if (isTarget) {
      final bob = math.sin(game.elapsedTotal * 8.0) * 1.2;
      final tagRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, bubbleRect.top + 2 + bob), width: 48, height: 13),
        const Radius.circular(7),
      );
      canvas.drawRRect(tagRect, Paint()..color = CafePalette.hudPink);
      canvas.drawRRect(tagRect, CafeDrawHelpers.outlinePaint(width: 1.2, color: CafePalette.hudGold));
      CafeDrawHelpers.drawLabel(
        canvas,
        'ORDER ▼',
        Offset(cx, bubbleRect.top + 2 + bob),
        fontSize: 7.5,
        color: Colors.white,
        fontWeight: FontWeight.w900,
      );
    }

    // 1) 上段: 完成イメージのスイーツイラスト
    CafeDrawHelpers.drawFinishedSweet(
      canvas,
      slot.recipe.style,
      Offset(cx, 139),
      33.0,
      isFeverSpecial: game.isFever,
    );

    // 2) 中段: 順番レシピのミニ材料アイコン列（左→右にタップする順番！）
    final steps = slot.recipe.steps;
    final count = steps.length;
    final slotSize = count <= 3 ? 21.0 : 19.5;
    final gap = count <= 3 ? 5.0 : 2.5;
    final totalW = count * slotSize + (count - 1) * gap;
    final startX = cx - totalW / 2 + slotSize / 2;
    final rowY = 169.0;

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
              : steps[s].cardColor.withValues(alpha: 0.9),
      );
      canvas.drawRRect(
        pill,
        CafeDrawHelpers.outlinePaint(
          width: isNext ? 2.0 : 1.1,
          color: isNext
              ? CafePalette.hudPink
              : (done ? CafePalette.leafGreenDark : steps[s].borderColor),
        ),
      );

      CafeDrawHelpers.drawIngredientIcon(
        canvas,
        steps[s],
        Offset(ix, rowY),
        slotSize * 0.72,
      );

      if (done) {
        // 完了チェックマーク
        canvas.drawCircle(
          Offset(ix + slotSize * 0.34, rowY - slotSize * 0.34),
          4.6,
          Paint()..color = CafePalette.leafGreenDark,
        );
        final chk = Path()
          ..moveTo(ix + slotSize * 0.34 - 2.2, rowY - slotSize * 0.34)
          ..lineTo(ix + slotSize * 0.34 - 0.5, rowY - slotSize * 0.34 + 1.8)
          ..lineTo(ix + slotSize * 0.34 + 2.4, rowY - slotSize * 0.34 - 1.8);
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

    // 3) 下段: 待ち時間バー（緑→黄→赤グラデーション）
    final barRect = Rect.fromCenter(center: Offset(cx, 188), width: 82, height: 8.5);
    final barRRect = RRect.fromRectAndRadius(barRect, const Radius.circular(4.5));
    canvas.drawRRect(barRRect, Paint()..color = const Color(0xFF7C5A4B));

    final p = slot.patience.clamp(0.0, 1.0);
    if (p > 0.01) {
      final fillW = barRect.width * p;
      final fillRect = Rect.fromLTWH(barRect.left, barRect.top, fillW, barRect.height);
      final fillRRect = RRect.fromRectAndRadius(fillRect, const Radius.circular(4.5));

      final List<Color> barColors;
      if (game.isFever) {
        barColors = const <Color>[
          Color(0xFFF472B6),
          Color(0xFFFACC15),
          Color(0xFF38BDF8),
        ];
      } else if (p > 0.55) {
        barColors = const <Color>[CafePalette.patienceGreen, Color(0xFFA3E635)];
      } else if (p > 0.28) {
        barColors = const <Color>[CafePalette.patienceYellow, Color(0xFFFB923C)];
      } else {
        barColors = const <Color>[Color(0xFFF97316), CafePalette.patienceRed];
      }

      canvas.drawRRect(
        fillRRect,
        Paint()
          ..shader = LinearGradient(colors: barColors).createShader(barRect),
      );
      // 上端ハイライト
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barRect.left + 2, barRect.top + 1.2, math.max(0, fillW - 4), 2.2),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
    }
    canvas.drawRRect(barRRect, CafeDrawHelpers.outlinePaint(width: 1.4));
  }

  /// 主役「いちごの王さま」＆銀トレイの盛り付けスイーツ描画
  static void paintStrawberryKingAndTray(Canvas canvas, CafeGameController game) {
    final bounceY = -math.sin(game.kingBounce * math.pi) * 10.0;
    final idleBob = math.sin(game.elapsedTotal * 3.4) * 2.0;
    final kingCenter = CafeLayout.kingCenter.translate(0, bounceY + idleBob);

    canvas.save();
    canvas.translate(kingCenter.dx, kingCenter.dy);

    // FEVER中は王さまの背後に黄金オーラ
    if (game.isFever) {
      canvas.drawCircle(
        const Offset(0, -4),
        52,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              CafePalette.hudGoldLight.withValues(alpha: 0.65),
              CafePalette.hudPinkLight.withValues(alpha: 0.25),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: const Offset(0, -4), radius: 52)),
      );
    }

    final stroke = CafeDrawHelpers.outlinePaint(width: 2.2);

    // 白いコック服の胴体
    final coat = Path()
      ..moveTo(-28, 42)
      ..quadraticBezierTo(-28, 12, 0, 12)
      ..quadraticBezierTo(28, 12, 28, 42)
      ..close();
    canvas.drawPath(
      coat,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFF1F5F9)],
        ).createShader(const Rect.fromLTWH(-28, 12, 56, 32)),
    );
    canvas.drawPath(coat, stroke);

    // コック服の赤いボタン＆スカーフ
    final scarf = Path()
      ..moveTo(-13, 16)
      ..quadraticBezierTo(0, 25, 13, 16)
      ..lineTo(5, 29)
      ..lineTo(-5, 29)
      ..close();
    canvas.drawPath(scarf, Paint()..color = CafePalette.strawberryRed);
    canvas.drawPath(scarf, CafeDrawHelpers.outlinePaint(width: 1.5));

    // 真っ赤ないちご頭巾
    final hoodPath = Path()
      ..moveTo(0, -34)
      ..cubicTo(36, -34, 42, -2, 28, 18)
      ..cubicTo(16, 28, -16, 28, -28, 18)
      ..cubicTo(-42, -2, -36, -34, 0, -34)
      ..close();
    canvas.drawPath(
      hoodPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          colors: <Color>[Color(0xFFFF6B7A), CafePalette.strawberryRed, CafePalette.strawberryRedDark],
        ).createShader(const Rect.fromLTWH(-40, -36, 80, 66)),
    );
    canvas.drawPath(hoodPath, stroke);

    // 頭巾の黄色い種つぶつぶ
    final seedPaint = Paint()..color = const Color(0xFFFEF08A);
    const seedOffsets = <Offset>[
      Offset(-26, -12),
      Offset(-30, 2),
      Offset(-22, 12),
      Offset(26, -12),
      Offset(30, 2),
      Offset(22, 12),
      Offset(-16, -24),
      Offset(16, -24),
    ];
    for (final s in seedOffsets) {
      canvas.drawOval(
        Rect.fromCenter(center: s, width: 3.0, height: 4.5),
        seedPaint,
      );
    }

    // くり抜かれた可愛いお顔
    final faceRect = const Rect.fromLTWH(-23, -15, 46, 36);
    canvas.drawOval(
      faceRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.3),
          colors: <Color>[Color(0xFFFFF1E6), Color(0xFFFFDFC8)],
        ).createShader(faceRect),
    );
    canvas.drawOval(faceRect, CafeDrawHelpers.outlinePaint(width: 1.8));

    // 額の緑のいちごヘタ前髪
    final bangs = Path()
      ..moveTo(-16, -11)
      ..quadraticBezierTo(-8, -22, 0, -14)
      ..quadraticBezierTo(8, -22, 16, -11)
      ..quadraticBezierTo(6, -3, 0, -9)
      ..quadraticBezierTo(-6, -3, -16, -11)
      ..close();
    canvas.drawPath(bangs, Paint()..color = CafePalette.leafGreen);
    canvas.drawPath(bangs, CafeDrawHelpers.outlinePaint(width: 1.5));

    // 表情（idle / cooking / happy / mistake / fever）
    _drawKingFace(canvas, game.kingMood, game.elapsedTotal);

    // 左上に輝く黄金王冠！
    CafeDrawHelpers.drawCrown(canvas, const Offset(-19, -36), 30, tilt: -0.22);

    // 右上にふわっとした白いコック帽！
    CafeDrawHelpers.drawChefHat(canvas, const Offset(19, -37), 34, tilt: 0.20);

    // 両手（銀トレイに添える可愛い丸手）
    final handLift = game.kingMood == KingMood.happy || game.kingMood == KingMood.fever ? -6.0 : 0.0;
    for (final hx in <double>[-25.0, 25.0]) {
      canvas.drawCircle(Offset(hx, 30 + handLift), 7.5, Paint()..color = const Color(0xFFFFE4D1));
      canvas.drawCircle(Offset(hx, 30 + handLift), 7.5, CafeDrawHelpers.outlinePaint(width: 1.7));
    }

    canvas.restore();

    // 銀トレイ上のスイーツ描画
    if (game.phase == GamePhase.title) {
      // タイトル画面では画面イメージのように豪華いちごパフェをディスプレイ！
      CafeDrawHelpers.drawFinishedSweet(
        canvas,
        SweetStyle.parfait,
        CafeLayout.trayCenter.translate(0, -14),
        60.0,
        isFeverSpecial: false,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(-32, -26),
        7.0,
        rotation: game.elapsedTotal * 1.8,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(30, -16),
        6.0,
        rotation: -game.elapsedTotal * 1.8,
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

  static void _drawKingFace(Canvas canvas, KingMood mood, double time) {
    final eyePaint = Paint()..color = CafePalette.outlineBrown;
    final stroke = CafeDrawHelpers.outlinePaint(width: 2.0);

    // ピンクのほっぺ
    canvas.drawOval(
      const Rect.fromLTWH(-18, 3, 9, 5.5),
      Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.78),
    );
    canvas.drawOval(
      const Rect.fromLTWH(9, 3, 9, 5.5),
      Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.78),
    );

    switch (mood) {
      case KingMood.happy:
        for (final ex in <double>[-9.5, 9.5]) {
          final arc = Path()
            ..moveTo(ex - 4, 0)
            ..quadraticBezierTo(ex, -6, ex + 4, 0);
          canvas.drawPath(arc, stroke);
        }
        // 満面の笑顔の口
        final openMouth = Path()
          ..moveTo(-5.5, 5)
          ..quadraticBezierTo(0, 15, 5.5, 5)
          ..close();
        canvas.drawPath(openMouth, Paint()..color = const Color(0xFFFB7185));
        canvas.drawPath(openMouth, CafeDrawHelpers.outlinePaint(width: 1.5));

      case KingMood.fever:
        for (final ex in <double>[-9.5, 9.5]) {
          CafeDrawHelpers.drawStar5(
            canvas,
            Offset(ex, -1),
            5.0,
            fill: CafePalette.hudGold,
            rotation: time * 3.0,
          );
        }
        final openMouth = Path()
          ..moveTo(-6, 5)
          ..quadraticBezierTo(0, 16, 6, 5)
          ..close();
        canvas.drawPath(openMouth, Paint()..color = const Color(0xFFF43F5E));
        canvas.drawPath(openMouth, CafeDrawHelpers.outlinePaint(width: 1.5));

      case KingMood.mistake:
        // > < のびっくり目
        canvas.drawLine(const Offset(-13, -4), const Offset(-7, -1), stroke);
        canvas.drawLine(const Offset(-7, -1), const Offset(-13, 2), stroke);
        canvas.drawLine(const Offset(13, -4), const Offset(7, -1), stroke);
        canvas.drawLine(const Offset(7, -1), const Offset(13, 2), stroke);
        // 焦り口
        canvas.drawOval(
          const Rect.fromLTWH(-4, 6, 8, 6),
          Paint()..color = const Color(0xFFFB7185),
        );
        canvas.drawOval(const Rect.fromLTWH(-4, 6, 8, 6), CafeDrawHelpers.outlinePaint(width: 1.4));
        // 青い汗
        final sweat = Path()
          ..moveTo(19, -8)
          ..quadraticBezierTo(24, 0, 19, 3)
          ..quadraticBezierTo(14, 0, 19, -8)
          ..close();
        canvas.drawPath(sweat, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawPath(sweat, CafeDrawHelpers.outlinePaint(width: 1.1));

      case KingMood.idle:
      case KingMood.cooking:
        for (final ex in <double>[-9.5, 9.5]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(ex, -1), width: 5.8, height: 6.8),
            eyePaint,
          );
          canvas.drawCircle(Offset(ex - 1.2, -2.5), 1.4, Paint()..color = Colors.white);
        }
        final smile = Path()
          ..moveTo(-4.8, 5.5)
          ..quadraticBezierTo(0, 13.5, 4.8, 5.5)
          ..close();
        canvas.drawPath(smile, Paint()..color = const Color(0xFFFB7185));
        canvas.drawPath(smile, CafeDrawHelpers.outlinePaint(width: 1.4));
    }
  }
}
