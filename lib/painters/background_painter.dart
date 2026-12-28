import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/game_models.dart';
import '../models/shop_catalog.dart';
import '../storage/cafe_storage.dart';
import 'decor_painter.dart';
import 'draw_helpers.dart';

/// パステル絵本調カフェ内装・一点透視厨房・立体銀トレイペインター
/// 装備中の100種ショップアイテム（テーマ・窓辺・左右小物・クロス・トレイ・照明）をリアルタイム反映し
/// 静的レイヤーは装備キー単位で ui.Picture キャッシュして 60fps 描画を維持する
abstract final class CafeBackgroundPainter {
  static ui.Picture? _staticBgCache;
  static String? _cachedDecorKey;

  static ui.Picture _getStaticBackground(CafeStorage storage) {
    final key = storage.decorCacheKey;
    final existing = _staticBgCache;
    if (existing != null && _cachedDecorKey == key) {
      return existing;
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final themeItem = storage.equippedItem(ShopCategory.cafeTheme);
    final theme = CafeDecorPainter.themeColorsFor(themeItem);

    _drawCafeBackWall(canvas, theme);
    _drawArchedWindowAndPlant(
      canvas,
      theme,
      storage.equippedItem(ShopCategory.cafeWindow),
    );
    _drawCakeShowcaseAndShelf(canvas);
    _drawCustomerCounter(canvas, theme);
    _drawKitchenPerspectiveArea(
      canvas,
      theme,
      leftProp: storage.equippedItem(ShopCategory.kitchenLeft),
      rightProp: storage.equippedItem(ShopCategory.kitchenRight),
    );
    _drawFrontCounterAndTablecloth(
      canvas,
      theme,
      clothItem: storage.equippedItem(ShopCategory.kitchenCloth),
    );

    final trayItem = storage.equippedItem(ShopCategory.kitchenTray);
    if (trayItem != null) {
      CafeDecorPainter.paintCustomTray(canvas, trayItem);
    } else {
      _drawDefaultSilverTrayBase(canvas);
    }

    final picture = recorder.endRecording();
    _staticBgCache?.dispose();
    _staticBgCache = picture;
    _cachedDecorKey = key;
    return picture;
  }

  static void paint(
    Canvas canvas, {
    required CafeStorage storage,
    required double time,
    required bool isFever,
    required double smileTeaFlash,
    required double berryRushFlash,
  }) {
    canvas.drawPicture(_getStaticBackground(storage));

    final lightItem = storage.equippedItem(ShopCategory.cafeLighting);
    if (lightItem != null) {
      CafeDecorPainter.paintCustomLightsAndGarland(canvas, time, lightItem);
    } else {
      _drawDefaultLightsAndGarland(canvas, time);
    }

    if (isFever) {
      final auraAlpha = 0.13 + 0.06 * math.sin(time * 8.0);
      canvas.drawRect(
        const Rect.fromLTWH(0, 88, CafeLayout.width, 358),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFFF472B6).withValues(alpha: auraAlpha),
              const Color(0xFFFACC15).withValues(alpha: auraAlpha),
              const Color(0xFF38BDF8).withValues(alpha: auraAlpha),
              const Color(0xFFC084FC).withValues(alpha: auraAlpha),
            ],
          ).createShader(const Rect.fromLTWH(0, 88, CafeLayout.width, 358)),
      );
      CafeDrawHelpers.drawSparkle(canvas, const Offset(115, 405), 7.0, rotation: time * 2.2, glow: true);
      CafeDrawHelpers.drawSparkle(canvas, const Offset(245, 405), 7.0, rotation: -time * 2.2, glow: true);
    }

    if (smileTeaFlash > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 92, CafeLayout.width, 190),
        Paint()..color = CafePalette.boosterBlue.withValues(alpha: smileTeaFlash * 0.22),
      );
    }
    if (berryRushFlash > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 92, CafeLayout.width, 350),
        Paint()..color = CafePalette.hudGoldLight.withValues(alpha: berryRushFlash * 0.26),
      );
    }
  }

  static void _drawCafeBackWall(Canvas canvas, CafeThemeColors theme) {
    const wallRect = Rect.fromLTWH(0, 0, CafeLayout.width, 272);
    canvas.drawRect(
      wallRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[theme.wallTop, theme.wallMid, theme.wallBottom],
        ).createShader(wallRect),
    );

    final stripePaint = Paint()..color = theme.stripe.withValues(alpha: 0.42);
    for (double x = 0; x < CafeLayout.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 10, 200), stripePaint);
    }

    if (theme.isNightStarry) {
      for (final pt in const <Offset>[
        Offset(88, 108),
        Offset(156, 102),
        Offset(214, 110),
        Offset(274, 104),
        Offset(180, 128),
      ]) {
        CafeDrawHelpers.drawSparkle(canvas, pt, 4.0, color: const Color(0xFFFEF08A));
      }
    }

    const wainscot = Rect.fromLTWH(0, 196, CafeLayout.width, 72);
    canvas.drawRect(
      wainscot,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[theme.wainscotTop, theme.wainscotBottom],
        ).createShader(wainscot),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 194, CafeLayout.width, 6),
      Paint()..color = theme.isRoyalGold ? CafePalette.hudGoldLight : const Color(0xFFFFF5F7),
    );
    canvas.drawLine(
      const Offset(0, 194),
      const Offset(CafeLayout.width, 194),
      CafeDrawHelpers.outlinePaint(
        width: 1.2,
        color: theme.isRoyalGold ? CafePalette.hudGold : const Color(0xFFD995A8),
      ),
    );
    canvas.drawLine(
      const Offset(0, 200),
      const Offset(CafeLayout.width, 200),
      CafeDrawHelpers.outlinePaint(width: 1.1, color: const Color(0xFFD995A8)),
    );

    for (double px = 48; px < 260; px += 52) {
      final pRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(px, 208, 42, 46),
        const Radius.circular(4),
      );
      canvas.drawRRect(pRect, Paint()..color = theme.wainscotBottom.withValues(alpha: 0.45));
      canvas.drawRRect(
        pRect,
        CafeDrawHelpers.outlinePaint(
          width: theme.isRoyalGold ? 1.5 : 1.0,
          color: theme.isRoyalGold ? CafePalette.hudGoldLight : Colors.white.withValues(alpha: 0.55),
        ),
      );
    }
  }

  static void _drawArchedWindowAndPlant(
    Canvas canvas,
    CafeThemeColors theme,
    ShopItem? windowItem,
  ) {
    const winRect = Rect.fromLTWH(-20, 94, 72, 134);
    final winPath = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          winRect,
          topLeft: const Radius.circular(36),
          topRight: const Radius.circular(36),
        ),
      );

    canvas.save();
    canvas.clipPath(winPath);
    canvas.drawRect(
      winRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: theme.isNightStarry
              ? const <Color>[Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF1E293B)]
              : const <Color>[Color(0xFFDBEAFE), Color(0xFFEFF6FF), Color(0xFFDCFCE7)],
        ).createShader(winRect),
    );
    if (theme.isNightStarry) {
      canvas.drawCircle(const Offset(32, 124), 9, Paint()..color = const Color(0xFFFEF08A));
      CafeDrawHelpers.drawSparkle(canvas, const Offset(10, 114), 3.5, color: Colors.white);
    } else {
      canvas.drawCircle(
        const Offset(30, 128),
        26,
        CafeDrawHelpers.softBlurPaint(const Color(0xFFFFFBEB).withValues(alpha: 0.8), 10),
      );
      canvas.drawCircle(const Offset(10, 208), 24, Paint()..color = const Color(0xFF9AE6B4));
      canvas.drawCircle(const Offset(42, 212), 20, Paint()..color = const Color(0xFF68D391));
      canvas.drawCircle(const Offset(28, 224), 18, Paint()..color = const Color(0xFFA7F3D0));
    }
    canvas.restore();

    final outerFrame = CafeDrawHelpers.outlinePaint(width: 4.4, color: theme.wainscotTop);
    final innerFrame = CafeDrawHelpers.outlinePaint(width: 1.3, color: CafeDrawHelpers.softLine);
    canvas.drawPath(winPath, outerFrame);
    canvas.drawPath(winPath, innerFrame);
    canvas.drawLine(const Offset(18, 95), const Offset(18, 228), outerFrame);
    canvas.drawLine(const Offset(18, 95), const Offset(18, 228), innerFrame);
    canvas.drawLine(const Offset(-20, 144), const Offset(52, 144), outerFrame);
    canvas.drawLine(const Offset(-20, 184), const Offset(52, 184), outerFrame);

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-6, 226, 62, 7), const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFF7ED),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-6, 226, 62, 7), const Radius.circular(3)),
      CafeDrawHelpers.outlinePaint(width: 1.2, color: CafeDrawHelpers.softLine),
    );

    if (windowItem != null) {
      CafeDecorPainter.paintWindowDecor(canvas, windowItem);
    } else {
      _drawDefaultPlant(canvas);
    }
  }

  static void _drawDefaultPlant(Canvas canvas) {
    final pot = Path()
      ..moveTo(2, 240)
      ..lineTo(28, 240)
      ..lineTo(24, 260)
      ..lineTo(6, 260)
      ..close();
    canvas.drawPath(
      pot,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFFF3E5D8), Color(0xFFD6B9A3)],
        ).createShader(const Rect.fromLTWH(2, 240, 26, 20)),
    );
    canvas.drawPath(pot, CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 236, 30, 5), const Radius.circular(2)),
      Paint()..color = const Color(0xFFF8EFE6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 236, 30, 5), const Radius.circular(2)),
      CafeDrawHelpers.outlinePaint(width: 1.2),
    );

    void drawPlantLeaf(Offset base, double angle, double len) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final lp = Path()
        ..moveTo(0, 0)
        ..cubicTo(-7, -len * 0.45, -5, -len * 0.9, 0, -len)
        ..cubicTo(5, -len * 0.9, 7, -len * 0.45, 0, 0)
        ..close();
      canvas.drawPath(
        lp,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[Color(0xFF4F9D69), Color(0xFF81C784)],
          ).createShader(Rect.fromLTWH(-7, -len, 14, len)),
      );
      canvas.drawPath(lp, CafeDrawHelpers.outlinePaint(width: 1.1));
      canvas.drawLine(
        Offset.zero,
        Offset(0, -len * 0.85),
        CafeDrawHelpers.outlinePaint(width: 0.8, color: const Color(0xFF2E6B42)),
      );
      canvas.restore();
    }

    drawPlantLeaf(const Offset(15, 237), -0.95, 22);
    drawPlantLeaf(const Offset(15, 237), -0.45, 28);
    drawPlantLeaf(const Offset(15, 237), 0.08, 30);
    drawPlantLeaf(const Offset(15, 237), 0.58, 25);
    drawPlantLeaf(const Offset(15, 237), 1.02, 19);
  }

  static void _drawCakeShowcaseAndShelf(Canvas canvas) {
    final woodStroke = CafeDrawHelpers.outlinePaint(width: 1.2, color: const Color(0xFFA67C68));

    canvas.drawRect(const Rect.fromLTWH(316, 168, 44, 6), Paint()..color = const Color(0xFFEAD1B8));
    canvas.drawRect(const Rect.fromLTWH(316, 168, 44, 6), woodStroke);
    canvas.drawCircle(const Offset(334, 156), 11, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(334, 156), 11, woodStroke);
    canvas.drawCircle(const Offset(334, 156), 7.5, CafeDrawHelpers.outlinePaint(width: 0.7, color: const Color(0xFFCBD5E1)));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(348, 152, 12, 16), const Radius.circular(3)), Paint()..color = const Color(0xFFBAE6FD));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(348, 152, 12, 16), const Radius.circular(3)), woodStroke);

    final glassPath = Path()
      ..moveTo(256, 182)
      ..lineTo(266, 174)
      ..lineTo(360, 174)
      ..lineTo(360, 240)
      ..lineTo(256, 240)
      ..close();
    canvas.drawPath(
      glassPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xD8E0F2FE), Color(0xB8F8FAFC), Color(0xCCE0F2FE)],
        ).createShader(const Rect.fromLTWH(256, 174, 104, 66)),
    );

    canvas.drawLine(
      const Offset(258, 206),
      const Offset(360, 206),
      CafeDrawHelpers.outlinePaint(width: 1.5, color: const Color(0xFF94A3B8)),
    );

    void drawMiniCake(Offset p, Color body, Color top) {
      canvas.drawOval(Rect.fromCenter(center: p.translate(0, 6), width: 22, height: 6), Paint()..color = Colors.white);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 17, height: 11), const Radius.circular(3)), Paint()..color = body);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 17, height: 11), const Radius.circular(3)), CafeDrawHelpers.outlinePaint(width: 0.9));
      canvas.drawCircle(p.translate(0, -6.5), 3.0, Paint()..color = top);
    }

    drawMiniCake(const Offset(338, 196), const Color(0xFF8D6E63), const Color(0xFFFEF08A));
    drawMiniCake(const Offset(312, 197), const Color(0xFFFFFBEB), CafePalette.strawberryRed);
    drawMiniCake(const Offset(342, 228), Colors.white, CafePalette.strawberryRed);
    drawMiniCake(const Offset(314, 229), const Color(0xFFFDE68A), const Color(0xFFF472B6));

    canvas.drawLine(
      const Offset(268, 232),
      const Offset(292, 180),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.52)
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(glassPath, woodStroke);

    canvas.drawRect(const Rect.fromLTWH(256, 240, 104, 26), Paint()..color = const Color(0xFFFBCFE8));
    final stripe = Paint()..color = Colors.white.withValues(alpha: 0.45);
    for (double sx = 262; sx < 360; sx += 12) {
      canvas.drawRect(Rect.fromLTWH(sx, 246, 5, 20), stripe);
    }
    final frillPath = Path()..moveTo(256, 240);
    for (double fx = 256; fx < 360; fx += 13) {
      frillPath.quadraticBezierTo(fx + 6.5, 250, fx + 13, 240);
    }
    canvas.drawPath(frillPath, Paint()..color = const Color(0xFFFDF2F8));
    canvas.drawPath(frillPath, CafeDrawHelpers.outlinePaint(width: 1.0, color: const Color(0xFFD995A8)));
    canvas.drawRect(const Rect.fromLTWH(256, 240, 104, 26), woodStroke);
  }

  static void _drawCustomerCounter(Canvas canvas, CafeThemeColors theme) {
    const topRect = Rect.fromLTWH(0, 264, CafeLayout.width, 17);
    canvas.drawRect(
      topRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[const Color(0xFFFFF5F7), theme.wainscotTop],
        ).createShader(topRect),
    );
    canvas.drawRect(const Rect.fromLTWH(0, 281, CafeLayout.width, 6), Paint()..color = theme.counterEdgeBottom);
    canvas.drawLine(const Offset(0, 264), const Offset(CafeLayout.width, 264), CafeDrawHelpers.outlinePaint(width: 1.6));
    canvas.drawLine(const Offset(0, 281), const Offset(CafeLayout.width, 281), CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.drawLine(const Offset(0, 287), const Offset(CafeLayout.width, 287), CafeDrawHelpers.outlinePaint(width: 1.5));

    for (final cx in CafeLayout.customerCenterX) {
      final tray = Path()
        ..moveTo(cx - 24, 268)
        ..lineTo(cx + 24, 268)
        ..lineTo(cx + 28, 277)
        ..lineTo(cx - 28, 277)
        ..close();
      canvas.drawPath(tray, Paint()..color = const Color(0xFFFFFBF2));
      canvas.drawPath(tray, CafeDrawHelpers.outlinePaint(width: 1.1, color: CafeDrawHelpers.softLine));
    }
  }

  static void _drawKitchenPerspectiveArea(
    Canvas canvas,
    CafeThemeColors theme, {
    required ShopItem? leftProp,
    required ShopItem? rightProp,
  }) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 287, CafeLayout.width, 88),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[const Color(0xFFFFF8F2), theme.wallBottom],
        ).createShader(const Rect.fromLTWH(0, 287, CafeLayout.width, 88)),
    );

    canvas.drawRect(
      const Rect.fromLTWH(0, 302, CafeLayout.width, 30),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFBF4), Color(0xFFF6E7D8)],
        ).createShader(const Rect.fromLTWH(0, 302, CafeLayout.width, 30)),
    );
    canvas.drawLine(const Offset(0, 302), const Offset(CafeLayout.width, 302), CafeDrawHelpers.outlinePaint(width: 1.2, color: const Color(0xFFB58972)));

    // 左端シンク
    final sinkCounter = Path()
      ..moveTo(0, 302)
      ..lineTo(54, 302)
      ..lineTo(24, 375)
      ..lineTo(0, 375)
      ..close();
    canvas.drawPath(sinkCounter, Paint()..color = const Color(0xFFFFF5EB));
    canvas.drawPath(sinkCounter, CafeDrawHelpers.outlinePaint(width: 1.3));

    final sinkBasin = Path()
      ..moveTo(0, 326)
      ..lineTo(34, 326)
      ..lineTo(14, 366)
      ..lineTo(0, 366)
      ..close();
    canvas.drawPath(
      sinkBasin,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF94A3B8), Color(0xFFCBD5E1), Color(0xFF64748B)],
        ).createShader(const Rect.fromLTWH(0, 326, 34, 40)),
    );
    canvas.drawPath(sinkBasin, CafeDrawHelpers.outlinePaint(width: 1.2));

    // キッチンキャビネット（テーマ連動！）
    canvas.drawRect(
      const Rect.fromLTWH(46, 332, CafeLayout.width - 46, 43),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[theme.cabinetTop, theme.cabinetBottom],
        ).createShader(const Rect.fromLTWH(46, 332, CafeLayout.width - 46, 43)),
    );
    canvas.drawLine(const Offset(46, 332), const Offset(CafeLayout.width, 332), CafeDrawHelpers.outlinePaint(width: 1.5));

    void drawDrawer(Rect r) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
      canvas.drawRRect(rr, Paint()..color = theme.drawerFill);
      canvas.drawRRect(rr, CafeDrawHelpers.outlinePaint(width: 1.1));
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(2)),
        CafeDrawHelpers.outlinePaint(width: 0.7, color: Colors.white.withValues(alpha: 0.55)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: r.center, width: 18, height: 3.5), const Radius.circular(2)),
        Paint()..color = theme.isRoyalGold ? CafePalette.hudGoldLight : const Color(0xFFE2E8F0),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: r.center, width: 18, height: 3.5), const Radius.circular(2)),
        CafeDrawHelpers.outlinePaint(width: 0.9),
      );
    }

    drawDrawer(const Rect.fromLTWH(56, 336, 68, 16));
    drawDrawer(const Rect.fromLTWH(56, 355, 68, 16));
    drawDrawer(const Rect.fromLTWH(300, 336, 54, 16));
    drawDrawer(const Rect.fromLTWH(300, 355, 54, 16));

    // オーブン＆コンロ
    final stoveTop = Path()
      ..moveTo(222, 312)
      ..lineTo(294, 312)
      ..lineTo(298, 332)
      ..lineTo(218, 332)
      ..close();
    canvas.drawPath(stoveTop, Paint()..color = const Color(0xFF334155));
    canvas.drawPath(stoveTop, CafeDrawHelpers.outlinePaint(width: 1.2));
    canvas.drawOval(const Rect.fromLTWH(232, 316, 22, 10), CafeDrawHelpers.outlinePaint(width: 1.2, color: const Color(0xFF94A3B8)));
    canvas.drawOval(const Rect.fromLTWH(262, 316, 22, 10), CafeDrawHelpers.outlinePaint(width: 1.2, color: const Color(0xFF94A3B8)));

    final ovenBody = RRect.fromRectAndRadius(const Rect.fromLTWH(218, 332, 80, 42), const Radius.circular(3));
    canvas.drawRRect(
      ovenBody,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF1F5F9), Color(0xFFCBD5E1), Color(0xFF94A3B8)],
        ).createShader(ovenBody.outerRect),
    );
    canvas.drawRRect(ovenBody, CafeDrawHelpers.outlinePaint(width: 1.3));
    for (int k = 0; k < 4; k++) {
      canvas.drawCircle(Offset(230.0 + k * 18.0, 338), 2.5, Paint()..color = const Color(0xFF475569));
    }
    final doorGlass = RRect.fromRectAndRadius(const Rect.fromLTWH(228, 345, 60, 24), const Radius.circular(3));
    canvas.drawRRect(doorGlass, Paint()..color = const Color(0xFF334155));
    canvas.drawLine(const Offset(234, 364), const Offset(250, 349), Paint()..color = Colors.white.withValues(alpha: 0.25)..strokeWidth = 3.0);
    canvas.drawRRect(doorGlass, CafeDrawHelpers.outlinePaint(width: 1.1));
    canvas.drawLine(const Offset(232, 343), const Offset(284, 343), Paint()..color = Colors.white..strokeWidth = 2.4..strokeCap = StrokeCap.round);

    // 左キッチン小物（装備中 or デフォルト瓶）
    if (leftProp != null) {
      CafeDecorPainter.paintLeftKitchenProp(canvas, leftProp);
    } else {
      _drawDefaultLeftJars(canvas);
    }

    // まな板
    final board = Path()
      ..moveTo(72, 306)
      ..lineTo(128, 306)
      ..lineTo(123, 323)
      ..lineTo(66, 323)
      ..close();
    canvas.drawPath(
      board,
      Paint()
        ..shader = const LinearGradient(colors: <Color>[Color(0xFFF3D5B5), Color(0xFFD9A97E)])
            .createShader(const Rect.fromLTWH(66, 306, 62, 18)),
    );
    canvas.drawPath(board, CafeDrawHelpers.outlinePaint(width: 1.2));

    // 右キッチン小物（装備中 or デフォルトボウル）
    if (rightProp != null) {
      CafeDecorPainter.paintRightKitchenProp(canvas, rightProp);
    } else {
      _drawDefaultRightBowl(canvas);
    }
  }

  static void _drawDefaultLeftJars(Canvas canvas) {
    void drawJar(double x, double y, double w, double h, Color content) {
      final rr = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(5));
      canvas.drawRRect(rr, Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.75));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, y + h * 0.35, w - 4, h * 0.60), const Radius.circular(3)), Paint()..color = content);
      canvas.drawRRect(rr, CafeDrawHelpers.outlinePaint(width: 1.1));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, y - 4, w - 4, 5), const Radius.circular(2)), Paint()..color = const Color(0xFFE2E8F0));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, y - 4, w - 4, 5), const Radius.circular(2)), CafeDrawHelpers.outlinePaint(width: 1.0));
    }

    drawJar(4, 290, 19, 28, const Color(0xFFFEF08A));
    drawJar(26, 298, 18, 23, const Color(0xFFFDA4AF));
  }

  static void _drawDefaultRightBowl(Canvas canvas) {
    final bowl = Path()
      ..moveTo(316, 305)
      ..quadraticBezierTo(318, 326, 336, 326)
      ..quadraticBezierTo(354, 326, 356, 305)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, Color(0xFFCBD5E1), Color(0xFF94A3B8)],
        ).createShader(const Rect.fromLTWH(316, 305, 40, 22)),
    );
    canvas.drawPath(bowl, CafeDrawHelpers.outlinePaint(width: 1.2));
    canvas.drawLine(const Offset(338, 309), const Offset(350, 290), CafeDrawHelpers.outlinePaint(width: 2.0));
  }

  static void _drawFrontCounterAndTablecloth(
    Canvas canvas,
    CafeThemeColors theme, {
    required ShopItem? clothItem,
  }) {
    const counterRect = Rect.fromLTWH(0, 374, CafeLayout.width, 62);
    canvas.drawRect(
      counterRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFDF7), Color(0xFFFEF3DC), Color(0xFFFCE7C3)],
        ).createShader(counterRect),
    );

    final leftCloth = Path()
      ..moveTo(0, 374)
      ..lineTo(116, 374)
      ..lineTo(92, 434)
      ..lineTo(0, 434)
      ..close();
    final rightCloth = Path()
      ..moveTo(244, 374)
      ..lineTo(CafeLayout.width, 374)
      ..lineTo(CafeLayout.width, 434)
      ..lineTo(268, 434)
      ..close();

    if (clothItem != null) {
      CafeDecorPainter.paintCustomTablecloth(canvas, leftCloth, const Rect.fromLTWH(0, 374, 118, 60), clothItem, true);
      CafeDecorPainter.paintCustomTablecloth(canvas, rightCloth, const Rect.fromLTWH(242, 374, 118, 60), clothItem, false);
    } else {
      _drawDefaultTableCloth(canvas, leftCloth, const Rect.fromLTWH(0, 374, 118, 60), true);
      _drawDefaultTableCloth(canvas, rightCloth, const Rect.fromLTWH(242, 374, 118, 60), false);
    }

    canvas.drawRect(
      const Rect.fromLTWH(0, 434, CafeLayout.width, 12),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[theme.counterEdgeTop, theme.counterEdgeBottom],
        ).createShader(const Rect.fromLTWH(0, 434, CafeLayout.width, 12)),
    );
    canvas.drawLine(const Offset(0, 374), const Offset(CafeLayout.width, 374), CafeDrawHelpers.outlinePaint(width: 1.6));
    canvas.drawLine(const Offset(0, 434), const Offset(CafeLayout.width, 434), CafeDrawHelpers.outlinePaint(width: 1.6));

    const woodRect = Rect.fromLTWH(0, 446, CafeLayout.width, 90);
    canvas.drawRect(
      woodRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF9DEC3), Color(0xFFEDC29B), Color(0xFFDFA97E)],
        ).createShader(woodRect),
    );
    final grain = Paint()..color = const Color(0xFFB57C52).withValues(alpha: 0.16);
    for (double y = 456; y < 534; y += 14) {
      canvas.drawRect(Rect.fromLTWH(0, y, CafeLayout.width, 1.5), grain);
    }
  }

  static void _drawDefaultTableCloth(Canvas canvas, Path path, Rect bounds, bool isLeft) {
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFDCFE0), Color(0xFFFAB9CE)],
        ).createShader(bounds),
    );
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    for (int row = 0; row < 4; row++) {
      final y = bounds.top + 8 + row * 13.5;
      final radius = 2.0 + row * 0.45;
      for (double x = bounds.left + 8; x < bounds.right; x += 18) {
        final shift = row.isOdd ? 8.0 : 0.0;
        canvas.drawCircle(Offset(x + shift, y), radius, dotPaint);
      }
    }
    canvas.drawRect(Rect.fromLTWH(bounds.left, bounds.bottom - 14, bounds.width, 14), Paint()..color = Colors.white.withValues(alpha: 0.25));
    for (double x = bounds.left + 15; x < bounds.right - 6; x += 26) {
      CafeDrawHelpers.drawStrawberry(
        canvas,
        Offset(x, bounds.bottom - 9),
        13.5,
        tilt: isLeft ? -0.15 : 0.15,
        detailed: false,
      );
    }
    canvas.restore();
    canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFFD9849E)));
  }

  static void _drawDefaultSilverTrayBase(Canvas canvas) {
    final shadowPath = Path()
      ..moveTo(123, 386)
      ..lineTo(237, 386)
      ..lineTo(255, 429)
      ..lineTo(105, 429)
      ..close();
    canvas.drawPath(shadowPath, CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.24), 4.0));

    final outer = Path()
      ..moveTo(128, 379)
      ..lineTo(232, 379)
      ..quadraticBezierTo(239, 379, 241, 386)
      ..lineTo(252, 419)
      ..quadraticBezierTo(254, 426, 245, 426)
      ..lineTo(115, 426)
      ..quadraticBezierTo(106, 426, 108, 419)
      ..lineTo(119, 386)
      ..quadraticBezierTo(121, 379, 128, 379)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, Color(0xFFE2E8F0), Color(0xFF94A3B8), Color(0xFFCBD5E1)],
          stops: <double>[0.0, 0.35, 0.78, 1.0],
        ).createShader(const Rect.fromLTWH(106, 379, 148, 48)),
    );
    canvas.drawPath(outer, CafeDrawHelpers.outlinePaint(width: 1.7, color: const Color(0xFF475569)));

    final inner = Path()
      ..moveTo(132, 384)
      ..lineTo(228, 384)
      ..lineTo(241, 418)
      ..lineTo(119, 418)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFCBD5E1), Color(0xFFF8FAFC), Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
        ).createShader(const Rect.fromLTWH(119, 384, 122, 35)),
    );
    canvas.drawPath(inner, CafeDrawHelpers.outlinePaint(width: 1.0, color: const Color(0xFF94A3B8)));

    canvas.drawLine(const Offset(136, 413), const Offset(154, 388), Paint()..color = Colors.white.withValues(alpha: 0.78)..strokeWidth = 4.2..strokeCap = StrokeCap.round);
    canvas.drawLine(const Offset(148, 413), const Offset(162, 392), Paint()..color = Colors.white.withValues(alpha: 0.45)..strokeWidth = 2.0..strokeCap = StrokeCap.round);
  }

  static void _drawDefaultLightsAndGarland(Canvas canvas, double time) {
    final stringPath = Path()
      ..moveTo(286, 82)
      ..quadraticBezierTo(324, 108, 362, 114);
    canvas.drawPath(stringPath, CafeDrawHelpers.outlinePaint(width: 1.1, color: CafeDrawHelpers.softLine));

    const flagColors = <Color>[Color(0xFF99F6E4), Color(0xFFFDE68A), Color(0xFFFDA4AF), Color(0xFFBAE6FD)];
    for (int i = 0; i < 4; i++) {
      final fx = 294.0 + i * 16.0;
      final fy = 87.0 + i * 6.5;
      final tri = Path()
        ..moveTo(fx, fy)
        ..lineTo(fx + 13, fy + 4.5)
        ..lineTo(fx + 3, fy + 16.5)
        ..close();
      canvas.drawPath(tri, Paint()..color = flagColors[i]);
      canvas.drawPath(tri, CafeDrawHelpers.outlinePaint(width: 0.9, color: CafeDrawHelpers.softLine));
    }

    for (final lx in <double>[126.0, 234.0]) {
      final sway = math.sin(time * 1.3 + lx) * 1.0;
      canvas.drawLine(Offset(lx, 84), Offset(lx + sway, 106), CafeDrawHelpers.outlinePaint(width: 1.4, color: CafeDrawHelpers.softLine));
      canvas.drawCircle(Offset(lx + sway, 117), 15, CafeDrawHelpers.softBlurPaint(const Color(0xFFFEF08A).withValues(alpha: 0.52), 7.0));
      canvas.drawCircle(Offset(lx + sway, 116), 3.6, Paint()..color = const Color(0xFFFFFDE7));
      final shade = Path()
        ..moveTo(lx + sway - 9.5, 115)
        ..quadraticBezierTo(lx + sway, 101, lx + sway + 9.5, 115)
        ..close();
      canvas.drawPath(
        shade,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFBCFE8), Color(0xFFF48FB1)],
          ).createShader(Rect.fromCenter(center: Offset(lx + sway, 109), width: 20, height: 14)),
      );
      canvas.drawPath(shade, CafeDrawHelpers.outlinePaint(width: 1.2));
    }
  }
}
