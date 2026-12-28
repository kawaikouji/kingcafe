import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import 'draw_helpers.dart';

/// 画面イメージ準拠の豪華HUDリボン・ツートン立体食材カード・濃紺ゴールド唐草パネル＆演出ペインター
abstract final class CafeHudAndControlsPainter {
  static void paintAll(Canvas canvas, CafeGameController game) {
    if (game.phase != GamePhase.title && game.phase != GamePhase.howToPlay) {
      _drawTopHud(canvas, game);
    }
    _drawIngredientButtons(canvas, game);
    _drawBottomControlPanel(canvas, game);
    _drawFlyingSweets(canvas, game);
    _drawParticles(canvas, game);
    _drawFloatingEffects(canvas, game);
  }

  /// 上部HUD（y: 0..95）: 豪華苺ピンクリボンバナー + ORDERSバー + 発光虹色FEVERバー
  static void _drawTopHud(Canvas canvas, CafeGameController game) {
    // 1) リボン直下の濃紺×立体ゴールドバー土台
    final subPlate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 57, 272, 32),
      const Radius.circular(15),
    );
    canvas.drawRRect(
      subPlate.shift(const Offset(0, 3)),
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.28), 3.0),
    );
    canvas.drawRRect(
      subPlate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF334155), CafePalette.darkNavy, CafePalette.darkNavyDeep],
        ).createShader(subPlate.outerRect),
    );
    canvas.drawRRect(
      subPlate,
      CafeDrawHelpers.outlinePaint(width: 2.8, color: CafePalette.hudGold),
    );
    canvas.drawRRect(
      subPlate.deflate(1.2),
      CafeDrawHelpers.outlinePaint(width: 0.9, color: CafePalette.hudGoldLight.withValues(alpha: 0.7)),
    );

    // 2) 左右の燕尾リボンテール（立体折り返し影付き！）
    void drawRibbonTail(bool isLeft) {
      final path = isLeft
          ? (Path()
            ..moveTo(46, 28)
            ..lineTo(6, 40)
            ..lineTo(22, 57)
            ..lineTo(13, 79)
            ..lineTo(56, 65)
            ..close())
          : (Path()
            ..moveTo(314, 28)
            ..lineTo(354, 40)
            ..lineTo(338, 57)
            ..lineTo(347, 79)
            ..lineTo(304, 65)
            ..close());
      canvas.drawPath(
        path.shift(const Offset(0, 2.5)),
        CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.22), 2.5),
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFF43F5E), Color(0xFFBE123C)],
          ).createShader(const Rect.fromLTWH(0, 28, 360, 52)),
      );
      canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 2.2, color: CafePalette.hudGold));
      canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 0.9, color: CafeDrawHelpers.warmLine));

      // リボン折り返し部分の濃いシャドウ三角
      final fold = isLeft
          ? (Path()
            ..moveTo(36, 62)
            ..lineTo(54, 65)
            ..lineTo(48, 56)
            ..close())
          : (Path()
            ..moveTo(324, 62)
            ..lineTo(306, 65)
            ..lineTo(312, 56)
            ..close());
      canvas.drawPath(fold, Paint()..color = const Color(0xFF881337));
    }

    drawRibbonTail(true);
    drawRibbonTail(false);

    // 3) ふっくら優雅なカーブリボンバナー（苺ピンク × 立体ゴールド縁）
    final bannerPath = Path()
      ..moveTo(26, 21)
      ..quadraticBezierTo(180, 3, 334, 21)
      ..quadraticBezierTo(338, 22, 336, 27)
      ..lineTo(325, 62)
      ..quadraticBezierTo(324, 66, 319, 65)
      ..quadraticBezierTo(180, 47, 41, 65)
      ..quadraticBezierTo(36, 66, 35, 62)
      ..lineTo(24, 27)
      ..quadraticBezierTo(22, 22, 26, 21)
      ..close();

    canvas.drawPath(
      bannerPath.shift(const Offset(0, 3.5)),
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.24), 3.0),
    );
    canvas.drawPath(
      bannerPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFF85A1), CafePalette.hudPinkLight, CafePalette.hudPink, Color(0xFFE11D48)],
          stops: <double>[0.0, 0.28, 0.72, 1.0],
        ).createShader(const Rect.fromLTWH(22, 6, 316, 62)),
    );

    // バナー内側の淡いキラキラ光沢点＆星
    canvas.save();
    canvas.clipPath(bannerPath);
    canvas.drawOval(
      const Rect.fromLTWH(60, 4, 240, 22),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    for (final pt in const <Offset>[
      Offset(68, 27),
      Offset(122, 20),
      Offset(238, 21),
      Offset(292, 27),
      Offset(118, 49),
      Offset(240, 50),
    ]) {
      CafeDrawHelpers.drawSparkle(canvas, pt, 3.2, color: const Color(0xFFFFF9C4).withValues(alpha: 0.85));
    }
    canvas.restore();

    // 立体ゴールド二重縁
    canvas.drawPath(
      bannerPath,
      CafeDrawHelpers.outlinePaint(width: 3.6, color: CafePalette.hudGold),
    );
    canvas.drawPath(
      bannerPath,
      CafeDrawHelpers.outlinePaint(width: 1.0, color: CafeDrawHelpers.warmLine),
    );

    // 両端のつやつや苺アイコン
    CafeDrawHelpers.drawStrawberry(canvas, const Offset(51, 41), 20, tilt: -0.22);
    CafeDrawHelpers.drawStrawberry(canvas, const Offset(309, 41), 20, tilt: 0.22);

    // 左: STAGE
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'STAGE',
      const Offset(91, 28),
      fontSize: 9.5,
      fillColor: const Color(0xFFFFFBEB),
      strokeWidth: 2.3,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      '${game.stage}',
      const Offset(91, 45),
      fontSize: 19.5,
      fillColor: Colors.white,
      fillBottomColor: const Color(0xFFFEF08A),
      strokeWidth: 3.4,
    );

    // 中央: SCORE
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'SCORE',
      const Offset(180, 22),
      fontSize: 10.0,
      fillColor: const Color(0xFFFFFBEB),
      strokeWidth: 2.3,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      _formatNumber(game.score),
      const Offset(180, 41),
      fontSize: 22,
      fillColor: Colors.white,
      fillBottomColor: const Color(0xFFFFF3C4),
      strokeWidth: 3.8,
    );

    // 右: 苺刻印入り黄金コイン + 枚数
    _drawStrawberryGoldCoin(canvas, const Offset(245, 41), 11.0);
    CafeDrawHelpers.drawStrokedText(
      canvas,
      'x${game.coins}',
      const Offset(276, 41),
      fontSize: 13.8,
      fillColor: Colors.white,
      fillBottomColor: const Color(0xFFFEF08A),
      strokeWidth: 2.8,
    );

    // 4) リボン直下左: ORDERS 目標バー
    const ordersRect = Rect.fromLTWH(58, 65, 116, 17);
    final ordersRRect = RRect.fromRectAndRadius(ordersRect, const Radius.circular(9));
    canvas.drawRRect(ordersRRect, Paint()..color = CafePalette.darkNavyDeep);

    final orderRatio = (game.ordersCompleted / math.max(1, game.stageConfig.targetOrders))
        .clamp(0.0, 1.0);
    if (orderRatio > 0) {
      final fillW = math.max(14.0, ordersRect.width * orderRatio);
      final fillRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(ordersRect.left, ordersRect.top, fillW, ordersRect.height),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        fillRRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFF85A1), CafePalette.hudPink, Color(0xFFBE123C)],
          ).createShader(ordersRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(ordersRect.left + 4, ordersRect.top + 2, math.max(0, fillW - 8), 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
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

    // 5) リボン直下右: FEVER! 超キラキラ虹色バー
    const feverRect = Rect.fromLTWH(186, 65, 116, 17);
    final feverRRect = RRect.fromRectAndRadius(feverRect, const Radius.circular(9));
    canvas.drawRRect(feverRRect, Paint()..color = CafePalette.darkNavyDeep);

    final feverRatio = game.feverGauge.clamp(0.0, 1.0);
    // 非満タン時でもうっすら虹色シマー土台を見せて華やかさを演出
    canvas.drawRRect(
      feverRRect,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFFF472B6).withValues(alpha: 0.25),
            const Color(0xFFFACC15).withValues(alpha: 0.22),
            const Color(0xFF38BDF8).withValues(alpha: 0.25),
            const Color(0xFFA855F7).withValues(alpha: 0.28),
          ],
        ).createShader(feverRect),
    );

    if (feverRatio > 0.01) {
      final fillW = math.max(14.0, feverRect.width * feverRatio);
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
              Color(0xFFFDE047),
              Color(0xFF34D399),
              Color(0xFF38BDF8),
              Color(0xFFC084FC),
            ],
          ).createShader(feverRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(feverRect.left + 4, feverRect.top + 2, math.max(0, fillW - 8), 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
      // 先端のレンズフレア十字星
      CafeDrawHelpers.drawSparkle(
        canvas,
        Offset(feverRect.left + fillW - 6, feverRect.center.dy),
        6.2,
        color: Colors.white,
        rotation: game.elapsedTotal * 3.5,
        glow: true,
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
      fontSize: 10.2,
      fillColor: game.isFever ? const Color(0xFFFEF08A) : Colors.white,
      strokeWidth: 2.5,
      shadow: false,
    );

    // 6) タイマー＆ライフは最上部左右隅へ上品に配置（吹き出し上を一切塞がない！）
    if (game.phase == GamePhase.playing || game.phase == GamePhase.paused) {
      _drawTopCornerStatusPills(canvas, game);
    }
  }

  /// リボン最上部の左右の空きスペースにタイマー＆ライフをスッキリ配置
  static void _drawTopCornerStatusPills(Canvas canvas, CafeGameController game) {
    final isLowTime = game.timeLeft <= 10.0;
    final timerRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6, 3, 56, 15),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      timerRect,
      Paint()
        ..color = isLowTime
            ? CafePalette.strawberryRed
            : CafePalette.darkNavy.withValues(alpha: 0.88),
    );
    canvas.drawRRect(
      timerRect,
      CafeDrawHelpers.outlinePaint(width: 1.2, color: CafePalette.hudGold),
    );
    CafeDrawHelpers.drawLabel(
      canvas,
      '⏱ ${game.timeLeft.ceil()}s',
      timerRect.center,
      fontSize: 8.8,
      color: Colors.white,
      fontWeight: FontWeight.w900,
    );

    final lifePill = RRect.fromRectAndRadius(
      const Rect.fromLTWH(298, 3, 56, 15),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      lifePill,
      Paint()..color = CafePalette.darkNavy.withValues(alpha: 0.88),
    );
    canvas.drawRRect(
      lifePill,
      CafeDrawHelpers.outlinePaint(width: 1.2, color: CafePalette.hudGold),
    );
    for (int i = 0; i < CafeGameController.maxAngryAllowed; i++) {
      final alive = i < game.remainingLives;
      CafeDrawHelpers.drawHeart(
        canvas,
        Offset(311.0 + i * 15.0, 11.2),
        6.0,
        fill: alive ? CafePalette.hudPink : const Color(0xFF475569),
        stroke: alive ? Colors.white : const Color(0xFF334155),
        strokeWidth: 0.9,
      );
    }

    // コンボ倍率バッジ（2コンボ以上でHUD下中央に華やかに出現）
    if (game.combo >= 2) {
      final pulse = 1.0 + math.sin(game.elapsedTotal * 10) * 0.04;
      canvas.save();
      canvas.translate(180, 97.5);
      canvas.scale(pulse);
      final comboRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -7.5, 104, 15),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        comboRect,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFFF59E0B), CafePalette.hudPink],
          ).createShader(comboRect.outerRect),
      );
      canvas.drawRRect(comboRect, CafeDrawHelpers.outlinePaint(width: 1.2, color: Colors.white));
      CafeDrawHelpers.drawLabel(
        canvas,
        '✨ ${game.combo} COMBO ${game.comboMultiplier.toStringAsFixed(1)}x',
        Offset.zero,
        fontSize: 8.4,
        color: Colors.white,
        fontWeight: FontWeight.w900,
      );
      canvas.restore();
    }
  }

  /// 4種の食材ボタン（画面イメージ準拠のツートン立体カード！）
  static void _drawIngredientButtons(Canvas canvas, CafeGameController game) {
    final expected = game.expectedNextIngredient;

    for (int i = 0; i < IngredientType.values.length; i++) {
      final type = IngredientType.values[i];
      final baseRect = CafeLayout.ingredientButtonRect(i);
      final press = game.ingredientPressAnim[i];
      final dy = press * 3.8;
      final rect = baseRect.translate(0, dy);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(13));

      final bool isAutoChefGuided = game.isAutoChefActive && expected == type;
      final bool isFeverAllGlow = game.isFever;

      // ぷっくり立体カード底部の厚み影
      final baseShadow = RRect.fromRectAndRadius(
        baseRect.translate(0, 5.0),
        const Radius.circular(13),
      );
      canvas.drawRRect(
        baseShadow.shift(const Offset(0, 2)),
        CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.25), 3.0),
      );
      canvas.drawRRect(baseShadow, Paint()..color = type.borderColor);
      canvas.drawRRect(baseShadow, CafeDrawHelpers.outlinePaint(width: 1.4));

      // Auto Chef / FEVER の光輪
      if (isAutoChefGuided || isFeverAllGlow) {
        final glow = 0.5 + 0.5 * math.sin(game.elapsedTotal * 12.0 + i);
        canvas.drawRRect(
          rrect.inflate(3.2),
          CafeDrawHelpers.softBlurPaint(
            (isFeverAllGlow ? CafePalette.hudPink : CafePalette.hudGold)
                .withValues(alpha: 0.5 + glow * 0.4),
            4.5,
          ),
        );
      }

      // カード本体（上半分：明るいイラスト窓 / 下半分：パステル色帯）
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[type.cardColor, Color.lerp(type.cardColor, type.borderColor, 0.25) ?? type.cardColor],
          ).createShader(rect),
      );
      // 上の白いイラスト背景窓（画面イメージの特徴！）
      final topWindow = RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left + 4, rect.top + 4, rect.width - 8, rect.height * 0.58),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        topWindow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.white, type.cardColor.withValues(alpha: 0.38)],
          ).createShader(topWindow.outerRect),
      );
      canvas.restore();

      // 内側白ツヤ枠
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(2.0), const Radius.circular(11)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // 外枠
      canvas.drawRRect(
        rrect,
        CafeDrawHelpers.outlinePaint(
          width: isAutoChefGuided ? 2.4 : 1.6,
          color: isAutoChefGuided ? CafePalette.boosterGreenDark : CafeDrawHelpers.warmLine,
        ),
      );

      // 食材イラスト
      CafeDrawHelpers.drawIngredientIcon(
        canvas,
        type,
        Offset(rect.center.dx, rect.top + 26.5),
        38.5,
      );

      // 英語ラベル
      CafeDrawHelpers.drawLabel(
        canvas,
        type.labelEn,
        Offset(rect.center.dx, rect.bottom - 14.5),
        fontSize: 9.9,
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
          glow: true,
        );
      }
    }
  }

  /// 下部濃紺×立体ゴールド唐草パネル（y: 534..640）
  static void _drawBottomControlPanel(Canvas canvas, CafeGameController game) {
    final panel = CafeLayout.bottomPanelRect;
    canvas.drawRect(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF1F3352), CafePalette.darkNavy, CafePalette.darkNavyDeep],
        ).createShader(panel),
    );

    // 上部の立体ゴールド二重モールディング
    canvas.drawRect(
      Rect.fromLTWH(0, panel.top, CafeLayout.width, 3.6),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[CafePalette.hudGoldLight, CafePalette.hudGold, CafePalette.hudGoldDark],
        ).createShader(Rect.fromLTWH(0, panel.top, CafeLayout.width, 3.6)),
    );
    canvas.drawLine(
      Offset(0, panel.top + 5.5),
      Offset(CafeLayout.width, panel.top + 5.5),
      Paint()
        ..color = CafePalette.hudGoldLight.withValues(alpha: 0.45)
        ..strokeWidth = 0.9,
    );

    // 左右上隅のヨーロピアン風ゴールド唐草フィリーグリー装飾
    _drawFiligreeOrnament(canvas, Offset(8, panel.top + 10), flipX: false);
    _drawFiligreeOrnament(canvas, Offset(CafeLayout.width - 8, panel.top + 10), flipX: true);

    // 3つの大型宝石風丸ブースターボタン
    for (int i = 0; i < BoosterType.values.length; i++) {
      _drawBoosterCircleButton(canvas, game, BoosterType.values[i], i);
    }

    // 左下 PAUSE / 右下 SHOP
    _drawSquarePanelButton(canvas, CafeLayout.pauseButtonRect, label: 'PAUSE', isPause: true);
    _drawSquarePanelButton(canvas, CafeLayout.shopButtonRect, label: 'SHOP', isPause: false);
  }

  static void _drawFiligreeOrnament(
    Canvas canvas,
    Offset origin, {
    required bool flipX,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    if (flipX) canvas.scale(-1, 1);

    final gold = Paint()
      ..color = CafePalette.hudGold.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // 優雅な水平スクロール
    final p1 = Path()
      ..moveTo(0, 2)
      ..cubicTo(12, -2, 24, 0, 30, 6)
      ..cubicTo(34, 11, 26, 15, 22, 11)
      ..cubicTo(19, 8, 22, 5, 25, 6);
    // 垂直スクロール
    final p2 = Path()
      ..moveTo(2, 2)
      ..cubicTo(-2, 14, 0, 26, 6, 32)
      ..cubicTo(11, 36, 15, 28, 11, 24)
      ..cubicTo(8, 21, 5, 24, 6, 27);
    // 中間カール
    final p3 = Path()
      ..moveTo(4, 4)
      ..quadraticBezierTo(14, 12, 18, 18);

    canvas.drawPath(p1, gold);
    canvas.drawPath(p2, gold);
    canvas.drawPath(p3, gold);

    final dot = Paint()..color = CafePalette.hudGoldLight;
    canvas.drawCircle(const Offset(3, 3), 2.1, dot);
    canvas.drawCircle(const Offset(18, 18), 1.5, dot);
    canvas.drawCircle(const Offset(35, 3), 1.3, dot);
    canvas.drawCircle(const Offset(3, 37), 1.3, dot);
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

    // 柔らかい落ち影
    canvas.drawCircle(
      center.translate(0, 4),
      r + 3,
      CafeDrawHelpers.softBlurPaint(Colors.black.withValues(alpha: 0.48), 4.0),
    );

    // 豪華立体ゴールド二重ベゼル
    canvas.drawCircle(
      center,
      r + 3.2,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFFFBEB),
            CafePalette.hudGold,
            CafePalette.hudGoldDark,
            CafePalette.hudGoldLight,
          ],
          stops: <double>[0.0, 0.35, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r + 3.2)),
    );
    canvas.drawCircle(center, r + 3.2, CafeDrawHelpers.outlinePaint(width: 1.1));

    // ガラス玉本体グラデーション
    final mainRect = Rect.fromCircle(center: center, radius: r - 1.2);
    canvas.drawCircle(
      center,
      r - 1.2,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.38),
          radius: 0.95,
          colors: affordable
              ? <Color>[
                  Colors.white.withValues(alpha: 0.95),
                  booster.primaryColor,
                  booster.darkColor,
                ]
              : <Color>[const Color(0xFF94A3B8), const Color(0xFF475569), const Color(0xFF1E293B)],
          stops: const <double>[0.0, 0.45, 1.0],
        ).createShader(mainRect),
    );

    // 上部ぷっくりガラス光沢ハイライト
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, -r * 0.44), width: r * 1.18, height: r * 0.48),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.white.withValues(alpha: affordable ? 0.58 : 0.2),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCenter(center: center.translate(0, -r * 0.44), width: r * 1.18, height: r * 0.48),
        ),
    );

    // 内側白リング＆下部反射光
    canvas.drawCircle(
      center,
      r - 4.2,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // ブースターアイコン
    switch (booster) {
      case BoosterType.smileTea:
        _drawTeaCupIcon(canvas, center);
      case BoosterType.autoChef:
        CafeDrawHelpers.drawChefHat(canvas, center.translate(0, 2), 36);
      case BoosterType.berryRush:
        _drawBerryCrownIcon(canvas, center);
    }

    // Auto Chef 発動中の残秒数プログレスリング
    if (isAutoChefRunning) {
      final total = 5.0 + game.storage.levelOf(ShopUpgradeType.autoChefBoost);
      final ratio = (game.autoChefTimeLeft / total).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r + 5.0),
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

    // 右上コストコインバッジ
    final badgeCenter = center.translate(r * 0.72, -r * 0.72);
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: badgeCenter, width: 28, height: 15),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: affordable
              ? const <Color>[CafePalette.hudGoldLight, CafePalette.hudGold]
              : const <Color>[Color(0xFF64748B), Color(0xFF475569)],
        ).createShader(badgeRect.outerRect),
    );
    canvas.drawRRect(badgeRect, CafeDrawHelpers.outlinePaint(width: 1.2));
    CafeDrawHelpers.drawLabel(
      canvas,
      '${booster.cost}',
      badgeCenter,
      fontSize: 9.0,
      color: affordable ? CafePalette.textBrown : Colors.white70,
      fontWeight: FontWeight.w900,
    );

    // 下の白太字ラベル
    CafeDrawHelpers.drawStrokedText(
      canvas,
      booster.title,
      Offset(center.dx, center.dy + r + 14.5),
      fontSize: 10.8,
      fillColor: affordable ? Colors.white : Colors.white60,
      strokeColor: CafePalette.darkNavyDeep,
      strokeWidth: 2.6,
      shadow: false,
    );
  }

  static void _drawTeaCupIcon(Canvas canvas, Offset center) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFF0C4A6E));
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, 12), width: 34, height: 8.5),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, 12), width: 34, height: 8.5),
      stroke,
    );
    canvas.drawArc(
      Rect.fromCenter(center: center.translate(12.5, 3), width: 10, height: 10),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    final cup = Path()
      ..moveTo(center.dx - 12.5, center.dy - 3)
      ..lineTo(center.dx + 12.5, center.dy - 3)
      ..quadraticBezierTo(center.dx + 10.5, center.dy + 11.5, center.dx, center.dy + 11.5)
      ..quadraticBezierTo(center.dx - 10.5, center.dy + 11.5, center.dx - 12.5, center.dy - 3)
      ..close();
    canvas.drawPath(
      cup,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, Color(0xFFE0F2FE)],
        ).createShader(Rect.fromCenter(center: center.translate(0, 4), width: 26, height: 15)),
    );
    canvas.drawPath(cup, stroke);
    final steam = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final dx in <double>[-5.0, 0.0, 5.0]) {
      final p = Path()
        ..moveTo(center.dx + dx, center.dy - 6)
        ..quadraticBezierTo(center.dx + dx - 2.2, center.dy - 10, center.dx + dx + 1.2, center.dy - 14.5);
      canvas.drawPath(p, steam);
    }
  }

  static void _drawBerryCrownIcon(Canvas canvas, Offset center) {
    final body = Path()
      ..moveTo(center.dx, center.dy - 4)
      ..cubicTo(center.dx + 14.5, center.dy - 4, center.dx + 13.5, center.dy + 12, center.dx, center.dy + 18.5)
      ..cubicTo(center.dx - 13.5, center.dy + 12, center.dx - 14.5, center.dy - 4, center.dx, center.dy - 4)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFFEF3C7)],
        ).createShader(Rect.fromCenter(center: center.translate(0, 7), width: 28, height: 24)),
    );
    canvas.drawPath(body, CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFF92400E)));

    final dot = Paint()..color = const Color(0xFFD97706);
    for (final o in const <Offset>[
      Offset(-4.5, 3),
      Offset(0, 6),
      Offset(4.5, 3),
      Offset(-2.5, 11.5),
      Offset(2.5, 11.5),
    ]) {
      canvas.drawCircle(center + o, 1.35, dot);
    }
    CafeDrawHelpers.drawCrown(canvas, center.translate(0, -10.5), 21);
  }

  static void _drawSquarePanelButton(
    Canvas canvas,
    Rect rect, {
    required String label,
    required bool isPause,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(13));
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      CafeDrawHelpers.softBlurPaint(Colors.black.withValues(alpha: 0.42), 3.0),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFFFF8E1), Color(0xFFFDE68A)],
        ).createShader(rect),
    );
    canvas.drawRRect(rrect, CafeDrawHelpers.outlinePaint(width: 2.6, color: CafePalette.hudGold));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(3.2), const Radius.circular(9.5)),
      CafeDrawHelpers.outlinePaint(width: 0.9, color: const Color(0xFFD99A3E).withValues(alpha: 0.65)),
    );

    final iconCenter = Offset(rect.center.dx, rect.top + 19.5);
    if (isPause) {
      final barPaint = Paint()..color = CafePalette.darkNavy;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: iconCenter.translate(-4.5, 0), width: 4.6, height: 14),
          const Radius.circular(2.2),
        ),
        barPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: iconCenter.translate(4.5, 0), width: 4.6, height: 14),
          const Radius.circular(2.2),
        ),
        barPaint,
      );
    } else {
      final cartPaint = CafeDrawHelpers.outlinePaint(width: 2.0, color: CafePalette.darkNavy);
      final cart = Path()
        ..moveTo(iconCenter.dx - 10, iconCenter.dy - 6)
        ..lineTo(iconCenter.dx - 6, iconCenter.dy - 6)
        ..lineTo(iconCenter.dx - 3, iconCenter.dy + 4)
        ..lineTo(iconCenter.dx + 8, iconCenter.dy + 4)
        ..lineTo(iconCenter.dx + 10, iconCenter.dy - 3)
        ..lineTo(iconCenter.dx - 5, iconCenter.dy - 3);
      canvas.drawPath(cart, cartPaint);
      canvas.drawCircle(iconCenter.translate(-2, 7.8), 1.9, Paint()..color = CafePalette.darkNavy);
      canvas.drawCircle(iconCenter.translate(7, 7.8), 1.9, Paint()..color = CafePalette.darkNavy);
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

  /// 元画像そっくりの「いちご浮き彫り刻印入り黄金コイン」
  static void _drawStrawberryGoldCoin(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.32, -0.35),
          colors: <Color>[Color(0xFFFFFDE7), Color(0xFFFACC15), Color(0xFFD97706)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(center, r, CafeDrawHelpers.outlinePaint(width: 1.4));
    canvas.drawCircle(
      center,
      r * 0.74,
      CafeDrawHelpers.outlinePaint(width: 0.9, color: const Color(0xFFFFFBEB)),
    );
    // コイン内のミニいちご浮き彫り
    final emboss = Path()
      ..moveTo(center.dx, center.dy - r * 0.34)
      ..cubicTo(center.dx + r * 0.42, center.dy - r * 0.34, center.dx + r * 0.40, center.dy + r * 0.22, center.dx, center.dy + r * 0.46)
      ..cubicTo(center.dx - r * 0.40, center.dy + r * 0.22, center.dx - r * 0.42, center.dy - r * 0.34, center.dx, center.dy - r * 0.34)
      ..close();
    canvas.drawPath(emboss, Paint()..color = const Color(0xFFEAB308));
    canvas.drawPath(emboss, CafeDrawHelpers.outlinePaint(width: 0.8, color: const Color(0xFFB45309)));
  }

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
        54.0,
        isFeverSpecial: f.isFeverSpecial,
      );
      CafeDrawHelpers.drawSparkle(canvas, const Offset(-20, -14), 6.0, rotation: t * 6, glow: true);
      CafeDrawHelpers.drawSparkle(canvas, const Offset(20, 8), 5.0, rotation: -t * 6, glow: true);
      canvas.restore();
    }
  }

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
            stroke: CafePalette.outlineBrown.withValues(alpha: a * 0.55),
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

  static void _drawFloatingEffects(Canvas canvas, CafeGameController game) {
    for (final fx in game.floatingEffects) {
      final t = fx.t;
      final fade = t < 0.72 ? 1.0 : ((1.0 - t) / 0.28).clamp(0.0, 1.0);
      final popScale = t < 0.16
          ? (0.65 + (t / 0.16) * 0.45)
          : (t < 0.28 ? 1.10 - ((t - 0.16) / 0.12) * 0.10 : 1.0);
      final floatY = fx.position.dy - t * 24.0;
      final minMarginX = fx.style == FloatingStyle.angryPop ? 102.0 : 78.0;
      final cx = fx.position.dx.clamp(minMarginX, CafeLayout.width - minMarginX);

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
            strokeColor: CafeDrawHelpers.warmLine.withValues(alpha: fade),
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
          strokeColor: CafeDrawHelpers.warmLine.withValues(alpha: fade),
          strokeWidth: 3.2,
        );
      }

      canvas.restore();
    }
  }

  /// 元画像そっくりの豪華「PERFECT ORDER! +300」光線＋ピンク＆ゴールドリボンポップアップ
  static void _drawPerfectOrderRibbon(
    Canvas canvas,
    String title,
    String sub,
    double alpha,
    double t,
  ) {
    // 背後キラキラ放射光輪
    canvas.drawCircle(
      Offset.zero,
      48,
      CafeDrawHelpers.softBlurPaint(CafePalette.hudGoldLight.withValues(alpha: 0.65 * alpha), 12),
    );

    // 華やかなピンク＆クリームの立体カーブリボン
    final ribbon = Path()
      ..moveTo(-62, -6)
      ..lineTo(-48, -16)
      ..quadraticBezierTo(0, -21, 48, -16)
      ..lineTo(62, -6)
      ..lineTo(52, 3)
      ..lineTo(60, 14)
      ..lineTo(44, 16)
      ..quadraticBezierTo(0, 11, -44, 16)
      ..lineTo(-60, 14)
      ..lineTo(-52, 3)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFFF9A8D4).withValues(alpha: 0.96 * alpha),
            const Color(0xFFF43F5E).withValues(alpha: 0.96 * alpha),
          ],
        ).createShader(const Rect.fromLTWH(-62, -20, 124, 38)),
    );
    canvas.drawPath(
      ribbon,
      CafeDrawHelpers.outlinePaint(
        width: 2.2,
        color: CafePalette.hudGoldLight.withValues(alpha: alpha),
      ),
    );

    // 周囲の大きな黄金5芒星
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(-46, -26),
      8.0,
      fill: CafePalette.hudGold.withValues(alpha: alpha),
      stroke: CafeDrawHelpers.warmLine.withValues(alpha: alpha),
      rotation: t * 3,
    );
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(48, -24),
      9.0,
      fill: CafePalette.hudGold.withValues(alpha: alpha),
      stroke: CafeDrawHelpers.warmLine.withValues(alpha: alpha),
      rotation: -t * 3,
    );
    CafeDrawHelpers.drawStar5(
      canvas,
      const Offset(44, 24),
      7.0,
      fill: CafePalette.hudGoldLight.withValues(alpha: alpha),
      stroke: CafeDrawHelpers.warmLine.withValues(alpha: alpha),
      rotation: t * 2,
    );

    CafeDrawHelpers.drawStrokedText(
      canvas,
      title,
      const Offset(0, -5),
      fontSize: 13.8,
      fillColor: Colors.white.withValues(alpha: alpha),
      strokeColor: const Color(0xFF7C2D12).withValues(alpha: alpha),
      strokeWidth: 3.6,
    );
    CafeDrawHelpers.drawStrokedText(
      canvas,
      sub,
      const Offset(0, 14.5),
      fontSize: 13.2,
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
      strokeColor: CafeDrawHelpers.warmLine.withValues(alpha: alpha),
      strokeWidth: 3.4,
    );
    if (sub != null) {
      CafeDrawHelpers.drawStrokedText(
        canvas,
        sub,
        const Offset(0, 11),
        fontSize: 9.8,
        fillColor: const Color(0xFFFEF9C3).withValues(alpha: alpha),
        strokeColor: CafeDrawHelpers.warmLine.withValues(alpha: alpha),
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
