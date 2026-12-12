import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import 'draw_helpers.dart';

/// 上部HUDリボン・進捗/FEVERバー・4種食材ボタン・下部濃紺ブースターパネル・演出エフェクト描画
abstract final class CafeHudAndControlsPainter {
  static void paintAll(Canvas canvas, CafeGameController game) {
    _drawTopHud(canvas, game);
    _drawIngredientButtons(canvas, game);
    _drawBottomControlPanel(canvas, game);
    _drawFlyingSweets(canvas, game);
    _drawParticles(canvas, game);
    _drawFloatingEffects(canvas, game);
  }

  /// 上部HUD（y: 0..95）: 苺ピンクリボンバナー + ORDERSバー + 虹色FEVERバー
  static void _drawTopHud(Canvas canvas, CafeGameController game) {
    // 1) 下段濃紺プレート（ORDERS & FEVERバーの土台）
    final subPlate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(46, 56, 268, 33),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      subPlate.shift(const Offset(0, 3)),
      Paint()..color = CafePalette.outlineBrown.withValues(alpha: 0.28),
    );
    canvas.drawRRect(
      subPlate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF334155), CafePalette.darkNavy],
        ).createShader(subPlate.outerRect),
    );
    canvas.drawRRect(
      subPlate,
      CafeDrawHelpers.outlinePaint(width: 2.6, color: CafePalette.hudGold),
    );

    // 2) 左右の燕尾リボンテール
    void drawRibbonTail(bool isLeft) {
      final path = isLeft
          ? (Path()
            ..moveTo(46, 30)
            ..lineTo(8, 42)
            ..lineTo(24, 58)
            ..lineTo(14, 78)
            ..lineTo(54, 65)
            ..close())
          : (Path()
            ..moveTo(314, 30)
            ..lineTo(352, 42)
            ..lineTo(336, 58)
            ..lineTo(346, 78)
            ..lineTo(306, 65)
            ..close());
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFE11D48), Color(0xFFF43F5E)],
          ).createShader(const Rect.fromLTWH(0, 30, 360, 50)),
      );
      canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 2.0, color: CafePalette.hudGold));
    }

    drawRibbonTail(true);
    drawRibbonTail(false);

    // 3) メインカーブリボンバナー（苺ピンク × ゴールド縁）
    final bannerPath = Path()
      ..moveTo(28, 22)
      ..quadraticBezierTo(180, 4, 332, 22)
      ..quadraticBezierTo(336, 23, 334, 28)
      ..lineTo(324, 62)
      ..quadraticBezierTo(323, 66, 318, 65)
      ..quadraticBezierTo(180, 48, 42, 65)
      ..quadraticBezierTo(37, 66, 36, 62)
      ..lineTo(26, 28)
      ..quadraticBezierTo(24, 23, 28, 22)
      ..close();

    canvas.drawPath(
      bannerPath.shift(const Offset(0, 3.5)),
      Paint()..color = CafePalette.outlineBrown.withValues(alpha: 0.25),
    );
    canvas.drawPath(
      bannerPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[CafePalette.hudPinkLight, CafePalette.hudPink, Color(0xFFE11D48)],
        ).createShader(const Rect.fromLTWH(24, 8, 312, 60)),
    );
    // ゴールド縁取り（外側＋内側）
    canvas.drawPath(
      bannerPath,
      CafeDrawHelpers.outlinePaint(width: 3.4, color: CafePalette.hudGold),
    );
    canvas.drawPath(
      bannerPath,
      CafeDrawHelpers.outlinePaint(width: 1.1, color: CafePalette.outlineBrown),
    );

    // 両端の苺アイコン
    CafeDrawHelpers.drawStrawberry(canvas, const Offset(52, 41), 19, tilt: -0.2);
    CafeDrawHelpers.drawStrawberry(canvas, const Offset(308, 41), 19, tilt: 0.2);

    // 左: STAGE
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'STAGE',
      const Offset(90, 29),
      fontSize: 9.5,
      fillColor: const Color(0xFFFFFBEB),
      strokeWidth: 2.4,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      '${game.stage}',
      const Offset(90, 46),
      fontSize: 19,
      fillColor: Colors.white,
      strokeWidth: 3.2,
    );

    // 中央: SCORE
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'SCORE',
      const Offset(180, 24),
      fontSize: 10,
      fillColor: const Color(0xFFFFFBEB),
      strokeWidth: 2.4,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      _formatNumber(game.score),
      const Offset(180, 42),
      fontSize: 21,
      fillColor: Colors.white,
      strokeWidth: 3.6,
    );

    // 右: コインアイコン + 枚数
    _drawGoldCoinIcon(canvas, const Offset(244, 41), 10.5);
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'x${game.coins}',
      const Offset(274, 41),
      fontSize: 13.5,
      fillColor: const Color(0xFFFEF08A),
      strokeWidth: 2.8,
    );

    // 4) リボン直下左: ORDERS 目標バー
    final ordersRect = const Rect.fromLTWH(60, 64, 114, 17);
    final ordersRRect = RRect.fromRectAndRadius(ordersRect, const Radius.circular(9));
    canvas.drawRRect(ordersRRect, Paint()..color = CafePalette.darkNavyDeep);

    final orderRatio = (game.ordersCompleted / math.max(1, game.stageConfig.targetOrders))
        .clamp(0.0, 1.0);
    if (orderRatio > 0) {
      final fillW = math.max(12.0, ordersRect.width * orderRatio);
      final fillRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(ordersRect.left, ordersRect.top, fillW, ordersRect.height),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        fillRRect,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFFB7185), CafePalette.hudPink],
          ).createShader(ordersRect),
      );
    }
    canvas.drawRRect(
      ordersRRect,
      CafeDrawHelpers.outlinePaint(width: 1.5, color: CafePalette.hudGoldLight),
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      '${game.ordersCompleted} / ${game.stageConfig.targetOrders} ORDERS',
      ordersRect.center,
      fontSize: 9.2,
      fillColor: Colors.white,
      strokeWidth: 2.2,
      shadow: false,
    );

    // 5) リボン直下右: FEVER! 虹色プログレスバー
    final feverRect = const Rect.fromLTWH(186, 64, 114, 17);
    final feverRRect = RRect.fromRectAndRadius(feverRect, const Radius.circular(9));
    canvas.drawRRect(feverRRect, Paint()..color = CafePalette.darkNavyDeep);

    final feverRatio = game.feverGauge.clamp(0.0, 1.0);
    if (feverRatio > 0.01) {
      final fillW = math.max(12.0, feverRect.width * feverRatio);
      final fillRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(feverRect.left, feverRect.top, fillW, feverRect.height),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        fillRRect,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0xFFF472B6),
              Color(0xFFFACC15),
              Color(0xFF34D399),
              Color(0xFF38BDF8),
              Color(0xFFA855F7),
            ],
          ).createShader(feverRect),
      );
      // キラキラ星
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(feverRect.left + fillW - 7, feverRect.center.dy),
        5.5,
        color: Colors.white,
        rotation: game.elapsedTotal * 4.0,
      );
    }

    canvas.drawRRect(
      feverRRect,
      CafeDrawHelpers.outlinePaint(
        width: game.isFever ? 2.2 : 1.5,
        color: game.isFever ? Colors.white : CafePalette.hudGoldLight,
      ),
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      game.isFever ? 'FEVER! ${game.feverTimeLeft.ceil()}s' : 'FEVER!',
      feverRect.center,
      fontSize: 10.0,
      fillColor: game.isFever ? const Color(0xFFFEF08A) : Colors.white,
      strokeWidth: 2.4,
      shadow: false,
    );

    // 6) サブ情報（残り時間ピル・コンボピル・残りライフハート）y: 92..106
    if (game.phase == GamePhase.playing || game.phase == GamePhase.paused) {
      _drawCompactStatusRow(canvas, game);
    }
  }

  static void _drawCompactStatusRow(Canvas canvas, CafeGameController game) {
    // 左: 残り時間ピル（y: 90..106）
    final isLowTime = game.timeLeft <= 10.0;
    final timerRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 90, 64, 16),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      timerRect,
      Paint()
        ..color = isLowTime
            ? CafePalette.strawberryRed
            : CafePalette.darkNavy.withValues(alpha: 0.90),
    );
    canvas.drawRRect(
      timerRect,
      CafeDrawHelpers.outlinePaint(width: 1.3, color: CafePalette.hudGold),
    );
    CafeDrawHelpers.drawLabel(
      canvas,
      '⏱ ${game.timeLeft.ceil()}s',
      timerRect.center,
      fontSize: 9.2,
      color: Colors.white,
      fontWeight: FontWeight.w900,
    );

    // 中央: コンボ倍率ピル（2コンボ以上で表示）
    if (game.combo >= 2) {
      final pulse = 1.0 + math.sin(game.elapsedTotal * 10) * 0.04;
      canvas.save();
      canvas.translate(180, 98.0);
      canvas.scale(pulse);
      final comboRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -8, 104, 16),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        comboRect,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFF59E0B), CafePalette.hudPink],
          ).createShader(comboRect.outerRect),
      );
      canvas.drawRRect(comboRect, CafeDrawHelpers.outlinePaint(width: 1.3, color: Colors.white));
      CafeDrawHelpers.drawLabel(
        canvas,
        '✨ ${game.combo} COMBO ${game.comboMultiplier.toStringAsFixed(1)}x',
        Offset.zero,
        fontSize: 8.6,
        color: Colors.white,
        fontWeight: FontWeight.w900,
      );
      canvas.restore();
    }

    // 右: ライフ3つ（怒り退店3回でゲームオーバー）
    final lifePill = RRect.fromRectAndRadius(
      const Rect.fromLTWH(288, 90, 62, 16),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      lifePill,
      Paint()..color = CafePalette.darkNavy.withValues(alpha: 0.90),
    );
    canvas.drawRRect(
      lifePill,
      CafeDrawHelpers.outlinePaint(width: 1.3, color: CafePalette.hudGold),
    );
    for (int i = 0; i < CafeGameController.maxAngryAllowed; i++) {
      final alive = i < game.remainingLives;
      CafeDrawHelpers.drawHeart(
        canvas,
        Offset(302.0 + i * 16.5, 99.0),
        6.8,
        fill: alive ? CafePalette.hudPink : const Color(0xFF475569),
        stroke: alive ? Colors.white : const Color(0xFF334155),
        strokeWidth: 1.0,
      );
    }
  }

  /// 4つの食材ボタン（y: 445..525）
  static void _drawIngredientButtons(Canvas canvas, CafeGameController game) {
    final expected = game.expectedNextIngredient;

    for (int i = 0; i < IngredientType.values.length; i++) {
      final type = IngredientType.values[i];
      final baseRect = CafeLayout.ingredientButtonRect(i);
      final press = game.ingredientPressAnim[i];
      final dy = press * 4.0;
      final rect = baseRect.translate(0, dy);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(13));

      final bool isAutoChefGuided = game.isAutoChefActive && expected == type;
      final bool isFeverAllGlow = game.isFever;

      // 立体カード下部の影＆厚み
      final shadowRRect = RRect.fromRectAndRadius(
        baseRect.translate(0, 4.5),
        const Radius.circular(13),
      );
      canvas.drawRRect(shadowRRect, Paint()..color = type.borderColor);
      canvas.drawRRect(shadowRRect, CafeDrawHelpers.outlinePaint(width: 1.6));

      // Auto Chef または FEVER のキラキラ外光
      if (isAutoChefGuided || isFeverAllGlow) {
        final glow = 0.5 + 0.5 * math.sin(game.elapsedTotal * 12.0 + i);
        canvas.drawRRect(
          rrect.inflate(3.5),
          Paint()
            ..color = (isFeverAllGlow ? CafePalette.hudPink : CafePalette.hudGold)
                .withValues(alpha: 0.45 + glow * 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2,
        );
      }

      // カード本体グラデーション
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Colors.white.withValues(alpha: 0.92),
              type.cardColor,
            ],
            stops: const <double>[0.0, 0.48],
          ).createShader(rect),
      );

      // 内側白枠ハイライト
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2.5), const Radius.circular(10.5)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      // 外枠
      canvas.drawRRect(
        rrect,
        CafeDrawHelpers.outlinePaint(
          width: isAutoChefGuided ? 2.6 : 1.8,
          color: isAutoChefGuided ? CafePalette.boosterGreenDark : CafePalette.outlineBrown,
        ),
      );

      // 食材イラスト
      CafeDrawHelpers.drawIngredientIcon(
        canvas,
        type,
        Offset(rect.center.dx, rect.top + 27),
        38.0,
      );

      // ラベル（英語太字）
      CafeDrawHelpers.drawLabel(
        canvas,
        type.labelEn,
        Offset(rect.center.dx, rect.bottom - 16),
        fontSize: 10.2,
        color: CafePalette.textBrown,
        fontWeight: FontWeight.w900,
        maxWidth: rect.width - 4,
      );

      // Auto Chef ガイドバッジ
      if (isAutoChefGuided) {
        final badge = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(rect.center.dx, rect.top - 2), width: 46, height: 15),
          const Radius.circular(8),
        );
        canvas.drawRRect(badge, Paint()..color = CafePalette.boosterGreenDark);
        canvas.drawRRect(badge, CafeDrawHelpers.outlinePaint(width: 1.2, color: CafePalette.hudGoldLight));
        CafeDrawHelpers.drawLabel(
          canvas,
          'NEXT! ★',
          badge.center,
          fontSize: 8.5,
          color: Colors.white,
          fontWeight: FontWeight.w900,
        );
        CafeDrawHelpers.drawSparkle(
          canvas,
          Offset(rect.right - 8, rect.top + 10),
          6.0,
          rotation: game.elapsedTotal * 4,
        );
      }
    }
  }

  /// 下部濃紺×金縁操作パネル（y: 535..640）: 3色丸ブースター + PAUSE + SHOP
  static void _drawBottomControlPanel(Canvas canvas, CafeGameController game) {
    final panel = CafeLayout.bottomPanelRect;
    canvas.drawRect(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[CafePalette.darkNavy, CafePalette.darkNavyDeep],
        ).createShader(panel),
    );

    // 上部ゴールドの縁取り二重線
    canvas.drawLine(
      Offset(0, panel.top),
      Offset(CafeLayout.width, panel.top),
      Paint()
        ..color = CafePalette.hudGold
        ..strokeWidth = 3.2,
    );
    canvas.drawLine(
      Offset(0, panel.top + 4),
      Offset(CafeLayout.width, panel.top + 4),
      Paint()
        ..color = CafePalette.hudGoldLight.withValues(alpha: 0.45)
        ..strokeWidth = 1.0,
    );

    // 左右上隅の優雅なゴールド唐草オーナメント
    _drawCornerOrnament(canvas, Offset(14, panel.top + 16), flipX: false);
    _drawCornerOrnament(canvas, Offset(CafeLayout.width - 14, panel.top + 16), flipX: true);

    // 3つの大型丸ブースターボタン
    for (int i = 0; i < BoosterType.values.length; i++) {
      _drawBoosterCircleButton(canvas, game, BoosterType.values[i], i);
    }

    // 左下 PAUSE ボタン
    _drawSquarePanelButton(
      canvas,
      CafeLayout.pauseButtonRect,
      label: 'PAUSE',
      isPause: true,
    );

    // 右下 SHOP ボタン
    _drawSquarePanelButton(
      canvas,
      CafeLayout.shopButtonRect,
      label: 'SHOP',
      isPause: false,
    );
  }

  static void _drawCornerOrnament(
    Canvas canvas,
    Offset origin, {
    required bool flipX,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    if (flipX) canvas.scale(-1, 1);

    final gold = Paint()
      ..color = CafePalette.hudGold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final p1 = Path()
      ..moveTo(-6, -6)
      ..quadraticBezierTo(12, -10, 22, -2)
      ..quadraticBezierTo(18, 6, 11, 2);
    final p2 = Path()
      ..moveTo(-6, -4)
      ..quadraticBezierTo(-10, 12, -2, 20)
      ..quadraticBezierTo(6, 16, 2, 10);
    canvas.drawPath(p1, gold);
    canvas.drawPath(p2, gold);
    canvas.drawCircle(const Offset(-4, -4), 2.0, Paint()..color = CafePalette.hudGoldLight);
    canvas.restore();
  }

  static void _drawBoosterCircleButton(
    Canvas canvas,
    CafeGameController game,
    BoosterType booster,
    int index,
  ) {
    final press = game.boosterPressAnim[index];
    final center = CafeLayout.boosterCenters[index].translate(0, press * 3.0);
    final r = CafeLayout.boosterRadius;
    final affordable = game.coins >= booster.cost;
    final bool isAutoChefRunning =
        booster == BoosterType.autoChef && game.isAutoChefActive;

    // 影
    canvas.drawCircle(
      center.translate(0, 3.5),
      r + 2,
      Paint()..color = Colors.black.withValues(alpha: 0.4),
    );

    // 外側ゴールドリング
    canvas.drawCircle(
      center,
      r + 2.5,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[CafePalette.hudGoldLight, CafePalette.hudGold, CafePalette.hudGoldDark],
        ).createShader(Rect.fromCircle(center: center, radius: r + 2.5)),
    );

    // メイン色グラデーション円
    final mainRect = Rect.fromCircle(center: center, radius: r - 1.5);
    canvas.drawCircle(
      center,
      r - 1.5,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          colors: affordable
              ? <Color>[Colors.white.withValues(alpha: 0.9), booster.primaryColor, booster.darkColor]
              : <Color>[const Color(0xFF94A3B8), const Color(0xFF475569), const Color(0xFF334155)],
          stops: const <double>[0.0, 0.42, 1.0],
        ).createShader(mainRect),
    );

    // 上部のガラス玉光沢ハイライト
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, -r * 0.42), width: r * 1.15, height: r * 0.52),
      Paint()..color = Colors.white.withValues(alpha: affordable ? 0.35 : 0.14),
    );

    // 内側白リング
    canvas.drawCircle(
      center,
      r - 4.5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // ブースター専用アイコン描画
    switch (booster) {
      case BoosterType.smileTea:
        _drawTeaCupIcon(canvas, center);
      case BoosterType.autoChef:
        CafeDrawHelpers.drawChefHat(canvas, center.translate(0, 2), 34);
      case BoosterType.berryRush:
        _drawBerryCrownIcon(canvas, center);
    }

    // Auto Chef 発動中は残り秒数ゲージリング
    if (isAutoChefRunning) {
      final total = 5.0 + game.storage.levelOf(ShopUpgradeType.autoChefBoost);
      final ratio = (game.autoChefTimeLeft / total).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r + 4.5),
        -math.pi / 2,
        math.pi * 2 * ratio,
        false,
        Paint()
          ..color = CafePalette.hudGoldLight
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // 右上のコストバッジ（コイン価格）
    final badgeCenter = center.translate(r * 0.72, -r * 0.72);
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: badgeCenter, width: 28, height: 15),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()..color = affordable ? CafePalette.hudGold : const Color(0xFF475569),
    );
    canvas.drawRRect(badgeRect, CafeDrawHelpers.outlinePaint(width: 1.3));
    CafeDrawHelpers.drawLabel(
      canvas,
      '${booster.cost}',
      badgeCenter,
      fontSize: 9.0,
      color: affordable ? CafePalette.textBrown : Colors.white70,
      fontWeight: FontWeight.w900,
    );

    // 下の白ラベル
    CafeDrawHelpers.drawStrokedText(
      canvas,
      booster.title,
      Offset(center.dx, center.dy + r + 14),
      fontSize: 10.8,
      fillColor: affordable ? Colors.white : Colors.white60,
      strokeColor: CafePalette.darkNavyDeep,
      strokeWidth: 2.6,
      shadow: false,
    );
  }

  static void _drawTeaCupIcon(Canvas canvas, Offset center) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.6, color: const Color(0xFF0C4A6E));
    // ソーサー
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, 12), width: 32, height: 8),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, 12), width: 32, height: 8),
      stroke,
    );
    // カップ取っ手
    canvas.drawArc(
      Rect.fromCenter(center: center.translate(12, 3), width: 10, height: 10),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    // カップ本体
    final cup = Path()
      ..moveTo(center.dx - 12, center.dy - 3)
      ..lineTo(center.dx + 12, center.dy - 3)
      ..quadraticBezierTo(center.dx + 10, center.dy + 11, center.dx, center.dy + 11)
      ..quadraticBezierTo(center.dx - 10, center.dy + 11, center.dx - 12, center.dy - 3)
      ..close();
    canvas.drawPath(cup, Paint()..color = Colors.white);
    canvas.drawPath(cup, stroke);
    // 湯気3本
    final steam = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final dx in <double>[-5.0, 0.0, 5.0]) {
      final p = Path()
        ..moveTo(center.dx + dx, center.dy - 6)
        ..quadraticBezierTo(center.dx + dx - 2, center.dy - 10, center.dx + dx + 1, center.dy - 14);
      canvas.drawPath(p, steam);
    }
  }

  static void _drawBerryCrownIcon(Canvas canvas, Offset center) {
    // 白×ゴールドの王冠付きいちごシルエット
    final body = Path()
      ..moveTo(center.dx, center.dy - 4)
      ..cubicTo(center.dx + 14, center.dy - 4, center.dx + 13, center.dy + 12, center.dx, center.dy + 18)
      ..cubicTo(center.dx - 13, center.dy + 12, center.dx - 14, center.dy - 4, center.dx, center.dy - 4)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(body, CafeDrawHelpers.outlinePaint(width: 1.5, color: const Color(0xFF92400E)));

    // 種点々
    final dot = Paint()..color = const Color(0xFFD97706);
    for (final o in const <Offset>[
      Offset(-4, 3),
      Offset(0, 6),
      Offset(4, 3),
      Offset(-2, 11),
      Offset(2, 11),
    ]) {
      canvas.drawCircle(center + o, 1.3, dot);
    }

    // 上にミニ王冠
    CafeDrawHelpers.drawCrown(canvas, center.translate(0, -10), 20);
  }

  static void _drawSquarePanelButton(
    Canvas canvas,
    Rect rect, {
    required String label,
    required bool isPause,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFBEB), Color(0xFFFDE68A)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rrect,
      CafeDrawHelpers.outlinePaint(width: 2.2, color: CafePalette.hudGold),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(9)),
      CafeDrawHelpers.outlinePaint(width: 1.0, color: CafePalette.outlineBrown.withValues(alpha: 0.45)),
    );

    final iconCenter = Offset(rect.center.dx, rect.top + 20);
    if (isPause) {
      final barPaint = Paint()..color = CafePalette.darkNavy;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: iconCenter.translate(-4.5, 0), width: 4.5, height: 14),
          const Radius.circular(2),
        ),
        barPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: iconCenter.translate(4.5, 0), width: 4.5, height: 14),
          const Radius.circular(2),
        ),
        barPaint,
      );
    } else {
      // ショッピングカート
      final cartPaint = CafeDrawHelpers.outlinePaint(width: 2.0, color: CafePalette.darkNavy);
      final cart = Path()
        ..moveTo(iconCenter.dx - 10, iconCenter.dy - 6)
        ..lineTo(iconCenter.dx - 6, iconCenter.dy - 6)
        ..lineTo(iconCenter.dx - 3, iconCenter.dy + 4)
        ..lineTo(iconCenter.dx + 8, iconCenter.dy + 4)
        ..lineTo(iconCenter.dx + 10, iconCenter.dy - 3)
        ..lineTo(iconCenter.dx - 5, iconCenter.dy - 3);
      canvas.drawPath(cart, cartPaint);
      canvas.drawCircle(iconCenter.translate(-2, 7.5), 1.8, Paint()..color = CafePalette.darkNavy);
      canvas.drawCircle(iconCenter.translate(7, 7.5), 1.8, Paint()..color = CafePalette.darkNavy);
    }

    CafeDrawHelpers.drawLabel(
      canvas,
      label,
      Offset(rect.center.dx, rect.bottom - 10),
      fontSize: 8.8,
      color: CafePalette.darkNavy,
      fontWeight: FontWeight.w900,
    );
  }

  static void _drawGoldCoinIcon(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: <Color>[Color(0xFFFEF9C3), CafePalette.hudGold, CafePalette.hudGoldDark],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(center, r, CafeDrawHelpers.outlinePaint(width: 1.5));
    canvas.drawCircle(
      center,
      r * 0.72,
      CafeDrawHelpers.outlinePaint(width: 1.0, color: CafePalette.hudGoldLight),
    );
    // コイン内のミニ星刻印
    CafeDrawHelpers.drawSparkle(canvas, center, r * 0.45, color: const Color(0xFFFFFBEB));
  }

  /// 完成スイーツがお客さんへ飛んでいく放物線アニメーション
  static void _drawFlyingSweets(Canvas canvas, CafeGameController game) {
    for (final f in game.flyingSweets) {
      final t = f.progress.clamp(0.0, 1.0);
      final ease = 1.0 - math.pow(1.0 - t, 3).toDouble();
      final x = f.from.dx + (f.to.dx - f.from.dx) * ease;
      final arcLift = math.sin(t * math.pi) * 44.0;
      final y = f.from.dy + (f.to.dy - f.from.dy) * ease - arcLift;
      final scale = 1.0 - t * 0.25;

      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      CafeDrawHelpers.drawFinishedSweet(
        canvas,
        f.style,
        Offset.zero,
        52.0,
        isFeverSpecial: f.isFeverSpecial,
      );
      CafeDrawHelpers.drawSparkle(canvas, const Offset(-20, -14), 6.0, rotation: t * 6);
      CafeDrawHelpers.drawSparkle(canvas, const Offset(20, 8), 5.0, rotation: -t * 6);
      canvas.restore();
    }
  }

  /// キラキラパーティクル描画
  static void _drawParticles(Canvas canvas, CafeGameController game) {
    for (final p in game.particles) {
      final a = p.alpha;
      if (a <= 0.01) continue;
      final color = p.color.withValues(alpha: a);
      final pos = Offset(p.x, p.y);
      switch (p.shape) {
        case ParticleShape.star:
          CafeDrawHelpers.drawSparkle(canvas, pos, p.size, color: color, rotation: p.rotation);
        case ParticleShape.circle:
          canvas.drawCircle(pos, p.size * 0.5, Paint()..color = color);
        case ParticleShape.heart:
          CafeDrawHelpers.drawHeart(
            canvas,
            pos,
            p.size * 1.1,
            fill: color,
            stroke: CafePalette.outlineBrown.withValues(alpha: a * 0.6),
            strokeWidth: 0.8,
          );
        case ParticleShape.confetti:
          canvas.save();
          canvas.translate(p.x, p.y);
          canvas.rotate(p.rotation);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: p.size * 1.2, height: p.size * 0.65),
              const Radius.circular(1.5),
            ),
            Paint()..color = color,
          );
          canvas.restore();
        case ParticleShape.steam:
          canvas.drawCircle(pos, p.size, Paint()..color = Colors.white.withValues(alpha: a * 0.5));
      }
    }
  }

  /// 豪華 PERFECT ORDER! リボンやスコア・ミス・FEVERポップアップ
  static void _drawFloatingEffects(Canvas canvas, CafeGameController game) {
    for (final fx in game.floatingEffects) {
      final t = fx.t;
      final fade = t < 0.72 ? 1.0 : ((1.0 - t) / 0.28).clamp(0.0, 1.0);
      final popScale = t < 0.16 ? (0.65 + (t / 0.16) * 0.45) : (t < 0.28 ? 1.10 - ((t - 0.16) / 0.12) * 0.10 : 1.0);
      final floatY = fx.position.dy - t * 24.0;
      final cx = fx.position.dx.clamp(78.0, CafeLayout.width - 78.0);

      canvas.save();
      canvas.translate(cx, floatY);
      canvas.scale(popScale);

      if (fx.style == FloatingStyle.perfectRibbon) {
        _drawPerfectOrderRibbon(canvas, fx.text, fx.subText ?? '+300', fade, t);
      } else if (fx.style == FloatingStyle.feverBanner) {
        _drawBannerPopup(
          canvas,
          fx.text,
          fx.subText,
          fade,
          bgColors: const <Color>[Color(0xFFF472B6), Color(0xFFFACC15), Color(0xFF38BDF8)],
        );
      } else if (fx.style == FloatingStyle.boosterBanner) {
        _drawBannerPopup(
          canvas,
          fx.text,
          fx.subText,
          fade,
          bgColors: const <Color>[Color(0xFF38BDF8), Color(0xFF4ADE80)],
        );
      } else if (fx.style == FloatingStyle.mistakePop || fx.style == FloatingStyle.angryPop) {
        CafeDrawHelpers.drawStrokedText(
          canvas,
          fx.text,
          Offset.zero,
          fontSize: 15,
          fillColor: const Color(0xFFFEE2E2).withValues(alpha: fade),
          strokeColor: const Color(0xFF991B1B).withValues(alpha: fade),
          strokeWidth: 3.6,
        );
        if (fx.subText != null) {
          CafeDrawHelpers.drawStrokedText(
            canvas,
            fx.subText ?? '',
            const Offset(0, 17),
            fontSize: 10.5,
            fillColor: Colors.white.withValues(alpha: fade),
            strokeColor: CafePalette.outlineBrown.withValues(alpha: fade),
            strokeWidth: 2.6,
          );
        }
      } else {
        CafeDrawHelpers.drawStrokedText(
          canvas,
          fx.text,
          Offset.zero,
          fontSize: 14,
          fillColor: const Color(0xFFFEF08A).withValues(alpha: fade),
          strokeColor: CafePalette.outlineBrown.withValues(alpha: fade),
          strokeWidth: 3.2,
        );
      }

      canvas.restore();
    }
  }

  /// 画面イメージそっくりの豪華「PERFECT ORDER! +300」リボンポップアップ
  static void _drawPerfectOrderRibbon(
    Canvas canvas,
    String title,
    String sub,
    double alpha,
    double t,
  ) {
    // 背後キラキラ光輪
    canvas.drawCircle(
      Offset.zero,
      44,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            CafePalette.hudGoldLight.withValues(alpha: 0.55 * alpha),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 44)),
    );

    // ピンク＆クリームのリボン帯
    final ribbon = Path()
      ..moveTo(-58, -8)
      ..lineTo(-46, -15)
      ..lineTo(46, -15)
      ..lineTo(58, -8)
      ..lineTo(50, 2)
      ..lineTo(58, 12)
      ..lineTo(44, 15)
      ..lineTo(-44, 15)
      ..lineTo(-58, 12)
      ..lineTo(-50, 2)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.92 * alpha),
    );
    canvas.drawPath(
      ribbon,
      CafeDrawHelpers.outlinePaint(
        width: 2.0,
        color: CafePalette.hudGoldLight.withValues(alpha: alpha),
      ),
    );

    // 周囲の星5芒星
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(-46, -24),
      7.5,
      fill: CafePalette.hudGold.withValues(alpha: alpha),
      stroke: CafePalette.outlineBrown.withValues(alpha: alpha),
      rotation: t * 3,
    );
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(48, -22),
      8.5,
      fill: CafePalette.hudGold.withValues(alpha: alpha),
      stroke: CafePalette.outlineBrown.withValues(alpha: alpha),
      rotation: -t * 3,
    );
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(42, 22),
      6.5,
      fill: CafePalette.hudGoldLight.withValues(alpha: alpha),
      stroke: CafePalette.outlineBrown.withValues(alpha: alpha),
      rotation: t * 2,
    );

    // テキスト（2行構成）
    CafeDrawHelpers.drawStrokedText(
      canvas,
      title,
      const Offset(0, -5),
      fontSize: 13.5,
      fillColor: Colors.white.withValues(alpha: alpha),
      strokeColor: const Color(0xFF7C2D12).withValues(alpha: alpha),
      strokeWidth: 3.6,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      sub,
      const Offset(0, 14),
      fontSize: 13.0,
      fillColor: const Color(0xFFFEF08A).withValues(alpha: alpha),
      strokeColor: const Color(0xFF7C2D12).withValues(alpha: alpha),
      strokeWidth: 3.4,
    );
  }

  static void _drawBannerPopup(
    Canvas canvas,
    String title,
    String? sub,
    double alpha, {
    required List<Color> bgColors,
  }) {
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-112, -24, 224, 48),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: bgColors.map((c) => c.withValues(alpha: 0.94 * alpha)).toList(),
        ).createShader(rect.outerRect),
    );
    canvas.drawRRect(
      rect,
      CafeDrawHelpers.outlinePaint(
        width: 2.5,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      title,
      Offset(0, sub == null ? 0 : -7),
      fontSize: 15,
      fillColor: Colors.white.withValues(alpha: alpha),
      strokeColor: CafePalette.outlineBrown.withValues(alpha: alpha),
      strokeWidth: 3.4,
    );
    if (sub != null) {
      CafeDrawHelpers.drawStrokedText(
        canvas,
        sub,
        const Offset(0, 11),
        fontSize: 9.8,
        fillColor: const Color(0xFFFEF9C3).withValues(alpha: alpha),
        strokeColor: CafePalette.outlineBrown.withValues(alpha: alpha),
        strokeWidth: 2.4,
      );
    }
  }

  static String _formatNumber(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      buf.write(s[i]);
      if (revIdx > 1 && revIdx % 3 == 1) {
        buf.write(',');
      }
    }
    return buf.toString();
  }
}
