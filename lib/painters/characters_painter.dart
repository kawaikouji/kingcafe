import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import 'draw_helpers.dart';

/// 画面イメージ準拠の絵本＆パステル調 動物お客さん3匹・吹き出し・いちごの王さまペインター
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
    if (slot.isEmpty) {
      if (slot.happyTimer > 0) {
        final alpha = (slot.happyTimer / 0.65).clamp(0.0, 1.0);
        canvas.saveLayer(
          Rect.fromCenter(center: Offset(cx, 232), width: 108, height: 118),
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
        _drawAnimalBody(
          canvas,
          slot.animal,
          Offset(cx, 236 - (1 - alpha) * 14),
          happy: true,
          angry: false,
          sweating: false,
        );
        canvas.restore();
      } else if (slot.angryTimer > 0) {
        final alpha = (slot.angryTimer / 0.85).clamp(0.0, 1.0);
        canvas.saveLayer(
          Rect.fromCenter(center: Offset(cx, 232), width: 108, height: 118),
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
        );
        canvas.restore();
      }
      return;
    }

    final easeOut = 1.0 - math.pow(1.0 - slot.enterProgress, 3).toDouble();
    final enterOffsetY = (1.0 - easeOut) * 26.0;
    final breath = math.sin(game.elapsedTotal * 3.0 + slot.slotIndex * 1.6) * 1.6;
    final bounce = slot.bounceTimer > 0
        ? -math.sin(slot.bounceTimer * math.pi * 4) * 5.0
        : 0.0;
    final urgentShake = (!game.isFever && slot.patience < 0.25)
        ? math.sin(game.elapsedTotal * 28.0) * 1.8
        : 0.0;

    final pos = Offset(cx + urgentShake, 235 + enterOffsetY + breath + bounce);
    _drawAnimalBody(
      canvas,
      slot.animal,
      pos,
      happy: slot.happyTimer > 0 || game.isFever,
      angry: false,
      sweating: !game.isFever && slot.patience < 0.30,
    );

    if (isTarget) {
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx - 35, 224),
        5.5,
        color: CafePalette.hudGoldLight,
        rotation: game.elapsedTotal * 2.2,
        glow: true,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(cx + 35, 224),
        5.0,
        color: CafePalette.hudPinkLight,
        rotation: -game.elapsedTotal * 2.2,
        glow: true,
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
        ..moveTo(25, -14)
        ..quadraticBezierTo(31, -4, 25, -1)
        ..quadraticBezierTo(19, -4, 25, -14)
        ..close();
      canvas.drawPath(dropPath, Paint()..color = const Color(0xFF38BDF8));
      canvas.drawPath(dropPath, CafeDrawHelpers.outlinePaint(width: 1.0));
    }

    // 怒り青筋マーク
    if (angry) {
      final angryPaint = CafeDrawHelpers.outlinePaint(
        width: 2.0,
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
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.6);

    // 長い両耳（少し外へ開いた愛らしいシルエット）
    void drawEar(double x, double tilt) {
      canvas.save();
      canvas.translate(x, -25);
      canvas.rotate(tilt);
      const outer = Rect.fromLTWH(-7.5, -28, 15, 34);
      canvas.drawOval(
        outer,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.white, Color(0xFFFFF1F2)],
          ).createShader(outer),
      );
      canvas.drawOval(outer, stroke);
      const inner = Rect.fromLTWH(-4.0, -22, 8, 22);
      canvas.drawOval(
        inner,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFCE7F3), Color(0xFFF9A8D4)],
          ).createShader(inner),
      );
      canvas.restore();
    }

    drawEar(-12, -0.18);
    drawEar(12, 0.18);

    // 白い丸い肩＆体
    final body = Path()
      ..moveTo(-23, 30)
      ..quadraticBezierTo(-19, 12, 0, 12)
      ..quadraticBezierTo(19, 12, 23, 30)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFF8ECEE)],
        ).createShader(const Rect.fromLTWH(-23, 12, 46, 18)),
    );
    canvas.drawPath(body, stroke);

    // カウンターに乗せた小さな前足
    for (final px in <double>[-13.0, 13.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(px, 27), width: 11, height: 8), Paint()..color = Colors.white);
      canvas.drawOval(Rect.fromCenter(center: Offset(px, 27), width: 11, height: 8), CafeDrawHelpers.outlinePaint(width: 1.3));
    }

    // あご下の柔らかい影
    canvas.drawOval(
      const Rect.fromLTWH(-18, 13, 36, 8),
      CafeDrawHelpers.softBlurPaint(const Color(0xFFD6A8B2).withValues(alpha: 0.32), 3.0),
    );

    // ふっくらウサギ顔（下ぶくれの可愛らしい頬ライン）
    final head = Path()
      ..moveTo(0, -24)
      ..cubicTo(24, -24, 29, -4, 26, 9)
      ..cubicTo(22, 20, -22, 20, -26, 9)
      ..cubicTo(-29, -4, -24, -24, 0, -24)
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.95,
          colors: <Color>[Colors.white, Color(0xFFFFFAFA), Color(0xFFFCEAEF)],
        ).createShader(const Rect.fromLTWH(-28, -24, 56, 44)),
    );
    canvas.drawPath(head, stroke);

    // 右耳付け根のふっくらピンク立体リボン
    canvas.save();
    canvas.translate(13, -22);
    canvas.rotate(0.32);
    final bowGrad = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFFFBCFE8), Color(0xFFF472B6)],
    ).createShader(const Rect.fromLTWH(-13, -6, 26, 12));
    final bowPaint = Paint()..shader = bowGrad;
    canvas.drawOval(const Rect.fromLTWH(-13, -5.5, 11.5, 10.5), bowPaint);
    canvas.drawOval(const Rect.fromLTWH(-13, -5.5, 11.5, 10.5), CafeDrawHelpers.outlinePaint(width: 1.2));
    canvas.drawOval(const Rect.fromLTWH(1.5, -5.5, 11.5, 10.5), bowPaint);
    canvas.drawOval(const Rect.fromLTWH(1.5, -5.5, 11.5, 10.5), CafeDrawHelpers.outlinePaint(width: 1.2));
    canvas.drawCircle(Offset.zero, 3.8, Paint()..color = const Color(0xFFF472B6));
    canvas.drawCircle(Offset.zero, 3.8, CafeDrawHelpers.outlinePaint(width: 1.2));
    canvas.restore();

    _drawCuteAnimalFace(
      canvas,
      eyeY: -2,
      eyeSpan: 11.5,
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
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.6);
    const bearLight = Color(0xFFD9AE86);
    const bearMid = Color(0xFFC39268);
    const bearDark = Color(0xFFA8764F);

    // 立体丸耳
    for (final ex in <double>[-20.5, 20.5]) {
      canvas.drawCircle(
        Offset(ex, -19),
        10.0,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.2, -0.3),
            colors: const <Color>[bearLight, bearMid],
          ).createShader(Rect.fromCircle(center: Offset(ex, -19), radius: 10.0)),
      );
      canvas.drawCircle(Offset(ex, -19), 10.0, stroke);
      canvas.drawCircle(Offset(ex, -19), 5.4, Paint()..color = const Color(0xFFF5D8BA));
    }

    // 胴体
    final body = Path()
      ..moveTo(-25, 30)
      ..quadraticBezierTo(-22, 12, 0, 12)
      ..quadraticBezierTo(22, 12, 25, 30)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[bearMid, bearDark],
        ).createShader(const Rect.fromLTWH(-25, 12, 50, 18)),
    );
    canvas.drawPath(body, stroke);

    // 水玉バンダナ（クリーム色＆小ドット）
    final scarf = Path()
      ..moveTo(-17, 14)
      ..quadraticBezierTo(0, 19, 17, 14)
      ..lineTo(0, 30)
      ..close();
    canvas.drawPath(scarf, Paint()..color = const Color(0xFFFFF1E0));
    final sDot = Paint()..color = const Color(0xFFE6C2A0);
    canvas.drawCircle(const Offset(-6, 19), 1.5, sDot);
    canvas.drawCircle(const Offset(5, 19), 1.5, sDot);
    canvas.drawCircle(const Offset(0, 24), 1.5, sDot);
    canvas.drawPath(scarf, CafeDrawHelpers.outlinePaint(width: 1.2));

    // 前足
    for (final px in <double>[-16.0, 16.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(px, 27), width: 11, height: 8), Paint()..color = bearMid);
      canvas.drawOval(Rect.fromCenter(center: Offset(px, 27), width: 11, height: 8), CafeDrawHelpers.outlinePaint(width: 1.3));
    }

    // 顔
    final head = Path()
      ..moveTo(0, -23)
      ..cubicTo(26, -23, 30, -3, 27, 9)
      ..cubicTo(22, 20, -22, 20, -27, 9)
      ..cubicTo(-30, -3, -26, -23, 0, -23)
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.95,
          colors: <Color>[bearLight, bearMid, bearDark],
          stops: <double>[0.0, 0.65, 1.0],
        ).createShader(const Rect.fromLTWH(-29, -23, 58, 43)),
    );
    canvas.drawPath(head, stroke);

    // クリームマズル
    canvas.drawOval(
      const Rect.fromLTWH(-12, -1, 24, 16),
      Paint()..color = const Color(0xFFFFF5E8),
    );

    _drawCuteAnimalFace(
      canvas,
      eyeY: -4,
      eyeSpan: 12.5,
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
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.6);

    // まん丸ひよこボディ
    final body = Path()
      ..moveTo(-27, 30)
      ..quadraticBezierTo(-27, 10, -20, 4)
      ..quadraticBezierTo(0, 8, 20, 4)
      ..quadraticBezierTo(27, 10, 27, 30)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFEF08A), Color(0xFFFACC15)],
        ).createShader(const Rect.fromLTWH(-27, 4, 54, 26)),
    );
    canvas.drawPath(body, stroke);

    // ふっくら丸顔
    const headRect = Rect.fromLTWH(-26, -22, 52, 42);
    canvas.drawOval(
      headRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.95,
          colors: <Color>[Color(0xFFFFF9C4), Color(0xFFFDE047), Color(0xFFF59E0B)],
          stops: <double>[0.0, 0.68, 1.0],
        ).createShader(headRect),
    );
    canvas.drawOval(headRect, stroke);

    // 頭のつやつや立体いちごベレー帽！
    canvas.save();
    canvas.translate(9, -22);
    canvas.rotate(0.28);
    const hatRect = Rect.fromLTWH(-16, -10, 32, 19);
    canvas.drawOval(
      hatRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.35),
          colors: <Color>[Color(0xFFFF7A85), Color(0xFFEF4444), Color(0xFFB91C1C)],
        ).createShader(hatRect),
    );
    // 光沢
    canvas.drawOval(
      const Rect.fromLTWH(-9, -7, 8, 4),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );
    // 種つぶつぶ
    final seed = Paint()..color = const Color(0xFFFEF08A);
    for (final s in const <Offset>[
      Offset(-7, 0),
      Offset(-1, 3),
      Offset(6, 0),
      Offset(2, -4),
      Offset(10, 2),
    ]) {
      canvas.drawCircle(s, 1.2, seed);
    }
    canvas.drawOval(hatRect, CafeDrawHelpers.outlinePaint(width: 1.3));
    // 5枚緑ヘタ
    final leaf = Path()
      ..moveTo(0, -10)
      ..lineTo(-9, -14)
      ..lineTo(-3, -7)
      ..lineTo(0, -14)
      ..lineTo(3, -7)
      ..lineTo(9, -14)
      ..close();
    canvas.drawPath(leaf, Paint()..color = CafePalette.leafGreen);
    canvas.drawPath(leaf, CafeDrawHelpers.outlinePaint(width: 1.0));
    canvas.restore();

    // ぼかしほっぺ
    canvas.drawOval(
      const Rect.fromLTWH(-22, 0, 10, 6.5),
      CafeDrawHelpers.softBlurPaint(const Color(0xFFFDA4AF).withValues(alpha: 0.72), 2.5),
    );
    canvas.drawOval(
      const Rect.fromLTWH(12, 0, 10, 6.5),
      CafeDrawHelpers.softBlurPaint(const Color(0xFFFDA4AF).withValues(alpha: 0.72), 2.5),
    );

    // ウルウル2点ハイライト瞳
    if (happy) {
      for (final ex in <double>[-11.5, 11.5]) {
        final arc = Path()
          ..moveTo(ex - 4, -1.5)
          ..quadraticBezierTo(ex, -7, ex + 4, -1.5);
        canvas.drawPath(arc, CafeDrawHelpers.outlinePaint(width: 1.8));
      }
    } else {
      for (final ex in <double>[-11.5, 11.5]) {
        canvas.drawCircle(Offset(ex, -2.5), 3.3, Paint()..color = CafeDrawHelpers.warmLine);
        canvas.drawCircle(Offset(ex - 1.1, -3.7), 1.15, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(ex + 1.0, -1.4), 0.55, Paint()..color = Colors.white.withValues(alpha: 0.8));
      }
      if (angry) {
        canvas.drawLine(const Offset(-15, -8), const Offset(-7, -5), stroke);
        canvas.drawLine(const Offset(15, -8), const Offset(7, -5), stroke);
      }
    }

    // ぷっくりオレンジくちばし
    final beak = Path()
      ..moveTo(-6.5, 1.5)
      ..quadraticBezierTo(0, -4.5, 6.5, 1.5)
      ..quadraticBezierTo(0, 7.5, -6.5, 1.5)
      ..close();
    canvas.drawPath(
      beak,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFDBA74), Color(0xFFF97316)],
        ).createShader(const Rect.fromLTWH(-7, -4, 14, 12)),
    );
    canvas.drawPath(beak, CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.drawLine(
      const Offset(-4, 2),
      const Offset(4, 2),
      CafeDrawHelpers.outlinePaint(width: 0.9, color: const Color(0xFFC2410C)),
    );
  }

  static void _drawCuteAnimalFace(
    Canvas canvas, {
    required double eyeY,
    required double eyeSpan,
    required Color cheekColor,
    required bool happy,
    required bool angry,
    required bool sweating,
    required bool hasMuzzle,
  }) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.6);

    // ふんわりエアブラシほっぺ（ブラー効果）
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-eyeSpan - 5, eyeY + 6.5), width: 11, height: 6.5),
      CafeDrawHelpers.softBlurPaint(cheekColor.withValues(alpha: 0.72), 2.8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(eyeSpan + 5, eyeY + 6.5), width: 11, height: 6.5),
      CafeDrawHelpers.softBlurPaint(cheekColor.withValues(alpha: 0.72), 2.8),
    );

    if (happy) {
      for (final ex in <double>[-eyeSpan, eyeSpan]) {
        final arc = Path()
          ..moveTo(ex - 4, eyeY + 1)
          ..quadraticBezierTo(ex, eyeY - 5, ex + 4, eyeY + 1);
        canvas.drawPath(arc, stroke);
      }
    } else {
      for (final ex in <double>[-eyeSpan, eyeSpan]) {
        canvas.drawCircle(Offset(ex, eyeY), 3.4, Paint()..color = CafeDrawHelpers.warmLine);
        canvas.drawCircle(Offset(ex - 1.1, eyeY - 1.2), 1.2, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(ex + 1.0, eyeY + 1.0), 0.55, Paint()..color = Colors.white.withValues(alpha: 0.8));
      }
      if (angry) {
        canvas.drawLine(Offset(-eyeSpan - 4, eyeY - 6), Offset(-eyeSpan + 4, eyeY - 3), stroke);
        canvas.drawLine(Offset(eyeSpan + 4, eyeY - 6), Offset(eyeSpan - 4, eyeY - 3), stroke);
      }
    }

    // 鼻＆笑顔の口（ピンクの小さな舌付き）
    if (hasMuzzle) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, eyeY + 5), width: 6.5, height: 4.8),
        Paint()..color = CafeDrawHelpers.warmLine,
      );
      canvas.drawCircle(Offset(-1.0, eyeY + 4.0), 0.9, Paint()..color = Colors.white.withValues(alpha: 0.7));
    } else {
      canvas.drawCircle(Offset(0, eyeY + 3.8), 1.7, Paint()..color = const Color(0xFFF472B6));
    }

    if (angry || sweating) {
      final mouth = Path()
        ..moveTo(-4, eyeY + 11)
        ..quadraticBezierTo(0, eyeY + 7.5, 4, eyeY + 11);
      canvas.drawPath(mouth, stroke);
    } else {
      final smile = Path()
        ..moveTo(-4.8, eyeY + 7.8)
        ..quadraticBezierTo(-2.2, eyeY + 11.2, 0, eyeY + 9.0)
        ..quadraticBezierTo(2.2, eyeY + 11.2, 4.8, eyeY + 7.8);
      canvas.drawPath(smile, stroke);
      // 可愛いピンクの舌
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, eyeY + 11.5), width: 5.0, height: 4.0),
        Paint()..color = const Color(0xFFFB7185),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, eyeY + 11.5), width: 5.0, height: 4.0),
        CafeDrawHelpers.outlinePaint(width: 1.0),
      );
    }
  }

  /// 頭上の注文吹き出し（元画像風の優雅なクリーム吹き出し＋レシピ手順＋待ち時間バー）
  static void _drawOrderBubble(
    Canvas canvas,
    CafeGameController game,
    CustomerSlot slot,
    double cx,
    bool isTarget,
  ) {
    final bubbleRect = Rect.fromCenter(center: Offset(cx, 152), width: 100, height: 84);
    final rrect = RRect.fromRectAndRadius(bubbleRect, const Radius.circular(14));

    // 柔らかいドロップシャドウ
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.16), 3.0),
    );

    final tail = Path()
      ..moveTo(cx - 7, bubbleRect.bottom - 1)
      ..lineTo(cx, bubbleRect.bottom + 10)
      ..lineTo(cx + 7, bubbleRect.bottom - 1)
      ..close();

    final fillColor = isTarget ? const Color(0xFFFFFDF6) : const Color(0xFFFFFEFA);
    final fillPaint = Paint()..color = fillColor;
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawPath(tail, fillPaint);

    // 外枠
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
      canvas.drawRRect(rrect, CafeDrawHelpers.outlinePaint(width: 1.4, color: CafeDrawHelpers.softLine));
    }
    canvas.drawPath(
      tail,
      CafeDrawHelpers.outlinePaint(
        width: isTarget ? 2.0 : 1.4,
        color: isTarget ? CafePalette.hudPink : CafeDrawHelpers.softLine,
      ),
    );
    // しっぽ付け根を自然に馴染ませる
    canvas.drawLine(
      Offset(cx - 5.8, bubbleRect.bottom - 0.5),
      Offset(cx + 5.8, bubbleRect.bottom - 0.5),
      Paint()
        ..color = fillColor
        ..strokeWidth = 3.2,
    );

    // ターゲット中バッジ（吹き出し上辺に綺麗に収まる配置）
    if (isTarget) {
      final bob = math.sin(game.elapsedTotal * 7.5) * 1.0;
      final tagRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, bubbleRect.top + 1 + bob), width: 46, height: 12.5),
        const Radius.circular(6.5),
      );
      canvas.drawRRect(tagRect, Paint()..color = CafePalette.hudPink);
      canvas.drawRRect(tagRect, CafeDrawHelpers.outlinePaint(width: 1.1, color: CafePalette.hudGoldLight));
      CafeDrawHelpers.drawLabel(
        canvas,
        'ORDER ▼',
        Offset(cx, bubbleRect.top + 1 + bob),
        fontSize: 7.2,
        color: Colors.white,
        fontWeight: FontWeight.w900,
      );
    }

    // 1) 上段: 超リッチ完成スイーツイラスト
    CafeDrawHelpers.drawFinishedSweet(
      canvas,
      slot.recipe.style,
      Offset(cx, 134),
      37.0,
      isFeverSpecial: game.isFever,
    );

    // 2) 中段: 順番レシピミニアイコン列
    final steps = slot.recipe.steps;
    final count = steps.length;
    final slotSize = count <= 3 ? 21.0 : 19.5;
    final gap = count <= 3 ? 5.0 : 2.5;
    final totalW = count * slotSize + (count - 1) * gap;
    final startX = cx - totalW / 2 + slotSize / 2;
    const rowY = 166.5;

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

    // 3) 下段: 元画像そっくりのぷっくり待ち時間バー
    final barRect = Rect.fromCenter(center: Offset(cx, 185), width: 82, height: 8.5);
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
      // ぷっくりツヤハイライト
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

  /// 主役「いちごの王さま」（元画像準拠の愛らしい2頭身＆豪華王冠＋コック帽）＆銀トレイ盛り付け
  static void paintStrawberryKingAndTray(Canvas canvas, CafeGameController game) {
    final bounceY = -math.sin(game.kingBounce * math.pi) * 10.0;
    final idleBob = math.sin(game.elapsedTotal * 3.4) * 1.8;
    final kingCenter = CafeLayout.kingCenter.translate(0, -3 + bounceY + idleBob);

    canvas.save();
    canvas.translate(kingCenter.dx, kingCenter.dy);

    // FEVER中は王さまの背後に虹色＆黄金オーラ
    if (game.isFever) {
      canvas.drawCircle(
        const Offset(0, -4),
        58,
        CafeDrawHelpers.softBlurPaint(CafePalette.hudGoldLight.withValues(alpha: 0.65), 14),
      );
    }

    final stroke = CafeDrawHelpers.outlinePaint(width: 1.8);

    // 白いコック服の胴体（ぷっくり袖付き）
    final coat = Path()
      ..moveTo(-31, 45)
      ..quadraticBezierTo(-31, 13, 0, 13)
      ..quadraticBezierTo(31, 13, 31, 45)
      ..close();
    canvas.drawPath(
      coat,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
        ).createShader(const Rect.fromLTWH(-31, 13, 62, 32)),
    );
    canvas.drawPath(coat, stroke);

    // コック服の襟＆赤いスカーフ＆ボタン
    final scarf = Path()
      ..moveTo(-14, 17)
      ..quadraticBezierTo(0, 26, 14, 17)
      ..lineTo(6, 30)
      ..lineTo(-6, 30)
      ..close();
    canvas.drawPath(scarf, Paint()..color = CafePalette.strawberryRed);
    canvas.drawPath(scarf, CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.drawCircle(const Offset(-7, 35), 2.0, Paint()..color = const Color(0xFF94A3B8));
    canvas.drawCircle(const Offset(7, 35), 2.0, Paint()..color = const Color(0xFF94A3B8));

    // 真っ赤なふっくらいちご頭巾（大きめ2頭身・球体ツヤグラデ！）
    final hoodPath = Path()
      ..moveTo(0, -39)
      ..cubicTo(40, -39, 46, -4, 32, 18)
      ..cubicTo(18, 30, -18, 30, -32, 18)
      ..cubicTo(-46, -4, -40, -39, 0, -39)
      ..close();
    canvas.drawPath(
      hoodPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.28, -0.38),
          radius: 0.92,
          colors: <Color>[
            Color(0xFFFF7A85),
            CafePalette.strawberryRed,
            CafePalette.strawberryRedDark,
            Color(0xFFB91C1C),
          ],
          stops: <double>[0.0, 0.45, 0.80, 1.0],
        ).createShader(const Rect.fromLTWH(-44, -40, 88, 72)),
    );

    // 頭巾のツヤ反射ハイライト
    canvas.drawOval(
      const Rect.fromLTWH(-30, -28, 12, 18),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    canvas.drawOval(
      const Rect.fromLTWH(20, -26, 9, 14),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // 頭巾の黄色い種つぶつぶ（くぼみ付き）
    final seedDimple = Paint()..color = const Color(0xFF991B1B).withValues(alpha: 0.45);
    final seedPaint = Paint()..color = const Color(0xFFFEF08A);
    const seedOffsets = <Offset>[
      Offset(-29, -14),
      Offset(-34, 0),
      Offset(-27, 13),
      Offset(29, -14),
      Offset(34, 0),
      Offset(27, 13),
      Offset(-18, -28),
      Offset(18, -28),
      Offset(-3, -31),
    ];
    for (final s in seedOffsets) {
      canvas.drawOval(Rect.fromCenter(center: s.translate(0, 0.8), width: 3.4, height: 4.8), seedDimple);
      canvas.drawOval(Rect.fromCenter(center: s, width: 2.8, height: 4.2), seedPaint);
    }
    canvas.drawPath(hoodPath, stroke);

    // くり抜かれた愛らしいお顔（柔らかな肌色グラデ）
    const faceRect = Rect.fromLTWH(-25, -16, 50, 39);
    canvas.drawOval(
      faceRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.95,
          colors: <Color>[Color(0xFFFFF5EC), Color(0xFFFFE5D2), Color(0xFFFCD6BE)],
        ).createShader(faceRect),
    );
    canvas.drawOval(faceRect, CafeDrawHelpers.outlinePaint(width: 1.6));

    // 額の立体いちごヘタ前髪
    final bangs = Path()
      ..moveTo(-18, -11)
      ..quadraticBezierTo(-10, -24, 0, -15)
      ..quadraticBezierTo(10, -24, 18, -11)
      ..quadraticBezierTo(8, -2, 0, -9)
      ..quadraticBezierTo(-8, -2, -18, -11)
      ..close();
    canvas.drawPath(
      bangs,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF86EFAC), CafePalette.leafGreen, Color(0xFF22C55E)],
        ).createShader(const Rect.fromLTWH(-18, -24, 36, 22)),
    );
    canvas.drawPath(bangs, CafeDrawHelpers.outlinePaint(width: 1.4));

    // 表情（うるうる瞳・ぼかしほっぺ・笑顔）
    _drawKingFace(canvas, game.kingMood, game.elapsedTotal);

    // 左上に輝く宝石付き黄金王冠！
    CafeDrawHelpers.drawCrown(canvas, const Offset(-21, -40), 34, tilt: -0.24);

    // 右上にふっくらひだ付き白いコック帽！
    CafeDrawHelpers.drawChefHat(canvas, const Offset(21, -41), 38, tilt: 0.20);

    // 両手（銀トレイのスイーツを優しく支える）
    final handLift = game.kingMood == KingMood.happy || game.kingMood == KingMood.fever ? -5.0 : 0.0;
    for (final hx in <double>[-27.0, 27.0]) {
      // 白い袖口
      canvas.drawOval(
        Rect.fromCenter(center: Offset(hx * 0.96, 33 + handLift), width: 15, height: 12),
        Paint()..color = Colors.white,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(hx * 0.96, 33 + handLift), width: 15, height: 12),
        CafeDrawHelpers.outlinePaint(width: 1.4),
      );
      // 丸い手
      canvas.drawCircle(Offset(hx, 34 + handLift), 7.2, Paint()..color = const Color(0xFFFFE4D1));
      canvas.drawCircle(Offset(hx, 34 + handLift), 7.2, CafeDrawHelpers.outlinePaint(width: 1.5));
    }

    canvas.restore();

    // 銀トレイ上のスイーツ描画
    if (game.phase == GamePhase.title) {
      CafeDrawHelpers.drawFinishedSweet(
        canvas,
        SweetStyle.parfait,
        CafeLayout.trayCenter.translate(0, -14),
        62.0,
        isFeverSpecial: false,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(-34, -26),
        7.5,
        rotation: game.elapsedTotal * 1.8,
        glow: true,
      );
      CafeDrawHelpers.drawSparkle(
        canvas,
        CafeLayout.trayCenter.translate(32, -16),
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

  static void _drawKingFace(Canvas canvas, KingMood mood, double time) {
    final eyePaint = Paint()..color = CafeDrawHelpers.warmLine;
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.9);

    // ふんわりエアブラシピンクほっぺ
    canvas.drawOval(
      const Rect.fromLTWH(-20, 3, 11, 7),
      CafeDrawHelpers.softBlurPaint(const Color(0xFFFDA4AF).withValues(alpha: 0.78), 3.0),
    );
    canvas.drawOval(
      const Rect.fromLTWH(9, 3, 11, 7),
      CafeDrawHelpers.softBlurPaint(const Color(0xFFFDA4AF).withValues(alpha: 0.78), 3.0),
    );

    switch (mood) {
      case KingMood.happy:
        for (final ex in <double>[-10.0, 10.0]) {
          final arc = Path()
            ..moveTo(ex - 4.2, 0.5)
            ..quadraticBezierTo(ex, -6, ex + 4.2, 0.5);
          canvas.drawPath(arc, stroke);
        }
        final openMouth = Path()
          ..moveTo(-5.8, 5.5)
          ..quadraticBezierTo(0, 16, 5.8, 5.5)
          ..close();
        canvas.drawPath(openMouth, Paint()..color = const Color(0xFFFB7185));
        canvas.drawPath(openMouth, CafeDrawHelpers.outlinePaint(width: 1.4));

      case KingMood.fever:
        for (final ex in <double>[-10.0, 10.0]) {
          CafeDrawHelpers.drawStar5(
            canvas,
            Offset(ex, -1),
            5.5,
            fill: CafePalette.hudGold,
            rotation: time * 3.0,
          );
        }
        final openMouth = Path()
          ..moveTo(-6.2, 5.5)
          ..quadraticBezierTo(0, 17, 6.2, 5.5)
          ..close();
        canvas.drawPath(openMouth, Paint()..color = const Color(0xFFF43F5E));
        canvas.drawPath(openMouth, CafeDrawHelpers.outlinePaint(width: 1.4));

      case KingMood.mistake:
        canvas.drawLine(const Offset(-14, -4), const Offset(-7.5, -1), stroke);
        canvas.drawLine(const Offset(-7.5, -1), const Offset(-14, 2), stroke);
        canvas.drawLine(const Offset(14, -4), const Offset(7.5, -1), stroke);
        canvas.drawLine(const Offset(7.5, -1), const Offset(14, 2), stroke);
        canvas.drawOval(
          const Rect.fromLTWH(-4.2, 6, 8.4, 6.2),
          Paint()..color = const Color(0xFFFB7185),
        );
        canvas.drawOval(const Rect.fromLTWH(-4.2, 6, 8.4, 6.2), CafeDrawHelpers.outlinePaint(width: 1.3));
        final sweat = Path()
          ..moveTo(20, -8)
          ..quadraticBezierTo(25, 0, 20, 3)
          ..quadraticBezierTo(15, 0, 20, -8)
          ..close();
        canvas.drawPath(sweat, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawPath(sweat, CafeDrawHelpers.outlinePaint(width: 1.0));

      case KingMood.idle:
      case KingMood.cooking:
        for (final ex in <double>[-10.0, 10.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(ex, -1), width: 6.4, height: 7.4),
            eyePaint,
          );
          canvas.drawCircle(Offset(ex - 1.3, -2.7), 1.6, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(ex + 1.2, 0.8), 0.75, Paint()..color = Colors.white.withValues(alpha: 0.85));
        }
        final smile = Path()
          ..moveTo(-5.0, 6)
          ..quadraticBezierTo(0, 14.5, 5.0, 6)
          ..close();
        canvas.drawPath(smile, Paint()..color = const Color(0xFFFB7185));
        canvas.drawPath(smile, CafeDrawHelpers.outlinePaint(width: 1.3));
    }
  }
}
