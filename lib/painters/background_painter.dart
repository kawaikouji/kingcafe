import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';
import 'draw_helpers.dart';

/// パステルピンク＆クリームのスイーツカフェ内装＋厨房＋銀トレイ背景ペインター
abstract final class CafeBackgroundPainter {
  static void paint(
    Canvas canvas, {
    required double time,
    required bool isFever,
    required double smileTeaFlash,
    required double berryRushFlash,
  }) {
    _drawCafeBackWall(canvas);
    _drawArchedWindow(canvas);
    _drawGarlandAndLights(canvas, time);
    _drawCakeShowcase(canvas);
    _drawCustomerCounter(canvas);
    _drawKitchenBackCounter(canvas);
    _drawFrontWorkCounterAndTray(canvas, time, isFever);

    // FEVER 中の虹色シマーオーラ
    if (isFever) {
      final auraAlpha = 0.14 + 0.06 * math.sin(time * 8.0);
      canvas.drawRect(
        const Rect.fromLTWH(0, 92, CafeLayout.width, 355),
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
          ).createShader(const Rect.fromLTWH(0, 92, CafeLayout.width, 355)),
      );
    }

    // Smile Tea フラッシュ（やさしい水色光）
    if (smileTeaFlash > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 95, CafeLayout.width, 190),
        Paint()..color = CafePalette.boosterBlue.withValues(alpha: smileTeaFlash * 0.22),
      );
    }

    // Berry Rush フラッシュ（黄金スター輝き）
    if (berryRushFlash > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 95, CafeLayout.width, 345),
        Paint()..color = CafePalette.hudGoldLight.withValues(alpha: berryRushFlash * 0.28),
      );
    }
  }

  static void _drawCafeBackWall(Canvas canvas) {
    // クリーム壁紙
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, CafeLayout.width, 280),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF5EE), CafePalette.pastelCream],
        ).createShader(const Rect.fromLTWH(0, 0, CafeLayout.width, 280)),
    );

    // やさしい縦ストライプ模様
    final stripePaint = Paint()..color = const Color(0xFFFCE7F3).withValues(alpha: 0.65);
    for (double x = 0; x < CafeLayout.width; x += 24) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 12, 210), stripePaint);
    }

    // ピンクの腰壁（y: 192..268）
    canvas.drawRect(
      const Rect.fromLTWH(0, 192, CafeLayout.width, 78),
      Paint()..color = CafePalette.pinkShelf,
    );
    canvas.drawLine(
      const Offset(0, 192),
      const Offset(CafeLayout.width, 192),
      CafeDrawHelpers.outlinePaint(width: 1.5, color: CafePalette.strawberryRibbon.withValues(alpha: 0.6)),
    );
  }

  static void _drawArchedWindow(Canvas canvas) {
    final winRect = const Rect.fromLTWH(-18, 96, 78, 128);
    final winPath = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          winRect,
          topLeft: const Radius.circular(38),
          topRight: const Radius.circular(38),
        ),
      );

    // 外の青空と木々
    canvas.save();
    canvas.clipPath(winPath);
    canvas.drawRect(
      winRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFBBF7D0)],
        ).createShader(winRect),
    );
    canvas.drawCircle(const Offset(18, 204), 26, Paint()..color = const Color(0xFF86EFAC));
    canvas.drawCircle(const Offset(46, 208), 22, Paint()..color = const Color(0xFF4ADE80));
    canvas.restore();

    // ピンク窓枠＆格子
    final framePaint = CafeDrawHelpers.outlinePaint(width: 3.5, color: const Color(0xFFF4A8B8));
    canvas.drawPath(winPath, framePaint);
    canvas.drawLine(const Offset(22, 96), const Offset(22, 224), framePaint);
    canvas.drawLine(const Offset(-18, 146), const Offset(60, 146), framePaint);
    canvas.drawLine(const Offset(-18, 184), const Offset(60, 184), framePaint);

    // 観葉植物の鉢植え（左端）
    final pot = Path()
      ..moveTo(4, 240)
      ..lineTo(26, 240)
      ..lineTo(22, 258)
      ..lineTo(8, 258)
      ..close();
    canvas.drawPath(pot, Paint()..color = const Color(0xFFE7CFC0));
    canvas.drawPath(pot, CafeDrawHelpers.outlinePaint(width: 1.5));

    final leafPaint = Paint()..color = const Color(0xFF6BBF7A);
    for (final angle in <double>[-0.8, -0.35, 0.2, 0.75]) {
      canvas.save();
      canvas.translate(15, 238);
      canvas.rotate(angle);
      canvas.drawOval(const Rect.fromLTWH(-4, -22, 8, 22), leafPaint);
      canvas.drawOval(const Rect.fromLTWH(-4, -22, 8, 22), CafeDrawHelpers.outlinePaint(width: 1.2));
      canvas.restore();
    }
  }

  static void _drawGarlandAndLights(Canvas canvas, double time) {
    // 右奥の三角ガーランドフラッグ
    final stringPath = Path()
      ..moveTo(295, 86)
      ..quadraticBezierTo(328, 108, 362, 114);
    canvas.drawPath(stringPath, CafeDrawHelpers.outlinePaint(width: 1.2));

    const flagColors = <Color>[
      Color(0xFFFDA4AF),
      Color(0xFF99F6E4),
      Color(0xFFFDE68A),
      Color(0xFFF472B6),
    ];
    for (int i = 0; i < 4; i++) {
      final fx = 302.0 + i * 15.0;
      final fy = 91.0 + i * 6.0;
      final tri = Path()
        ..moveTo(fx, fy)
        ..lineTo(fx + 12, fy + 4)
        ..lineTo(fx + 3, fy + 16)
        ..close();
      canvas.drawPath(tri, Paint()..color = flagColors[i]);
      canvas.drawPath(tri, CafeDrawHelpers.outlinePaint(width: 1.0));
    }

    // 2つのピンクペンダントライト
    for (final lx in <double>[126.0, 234.0]) {
      final sway = math.sin(time * 1.4 + lx) * 1.2;
      canvas.drawLine(
        Offset(lx, 85),
        Offset(lx + sway, 107),
        CafeDrawHelpers.outlinePaint(width: 1.6),
      );
      // やさしい光輪
      canvas.drawCircle(
        Offset(lx + sway, 116),
        14,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFEF08A).withValues(alpha: 0.55),
              const Color(0xFFFEF08A).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(lx + sway, 116), radius: 14)),
      );
      final shade = Path()
        ..moveTo(lx + sway - 9, 115)
        ..quadraticBezierTo(lx + sway, 102, lx + sway + 9, 115)
        ..close();
      canvas.drawPath(shade, Paint()..color = const Color(0xFFF9A8D4));
      canvas.drawPath(shade, CafeDrawHelpers.outlinePaint(width: 1.4));
    }
  }

  static void _drawCakeShowcase(Canvas canvas) {
    // 右奥のスイーツショーケース＆食器棚
    final shelfRect = const Rect.fromLTWH(256, 174, 104, 72);
    canvas.drawRect(shelfRect, Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.72));
    canvas.drawRect(shelfRect, CafeDrawHelpers.outlinePaint(width: 1.6, color: const Color(0xFFB58972)));

    // ガラス棚板
    canvas.drawLine(
      const Offset(256, 206),
      const Offset(360, 206),
      CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFFB58972)),
    );

    // 並ぶミニケーキたち
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(266, 192, 18, 12), const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawCircle(const Offset(275, 190), 3, Paint()..color = CafePalette.strawberryRed);

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(328, 190, 22, 14), const Radius.circular(3)),
      Paint()..color = const Color(0xFFFDE68A),
    );
    canvas.drawCircle(const Offset(339, 188), 3.5, Paint()..color = CafePalette.strawberryRed);

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(332, 222, 22, 16), const Radius.circular(4)),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(const Offset(343, 220), 4, Paint()..color = CafePalette.strawberryRed);

    // ショーケース下のフリル台
    canvas.drawRect(
      const Rect.fromLTWH(256, 240, 104, 24),
      Paint()..color = const Color(0xFFFBCFE8),
    );
    canvas.drawRect(
      const Rect.fromLTWH(256, 240, 104, 24),
      CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFFB58972)),
    );
  }

  static void _drawCustomerCounter(Canvas canvas) {
    // 動物お客さんの手前のサービスカウンター（y: 266..288）
    final topSurface = const Rect.fromLTWH(0, 266, CafeLayout.width, 16);
    canvas.drawRect(
      topSurface,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFEE2E2), Color(0xFFFBCFE8)],
        ).createShader(topSurface),
    );
    canvas.drawLine(
      const Offset(0, 266),
      const Offset(CafeLayout.width, 266),
      CafeDrawHelpers.outlinePaint(width: 1.8),
    );
    canvas.drawLine(
      const Offset(0, 282),
      const Offset(CafeLayout.width, 282),
      CafeDrawHelpers.outlinePaint(width: 1.8),
    );

    // 各お客さん前の受け皿トレイ
    for (final cx in CafeLayout.customerCenterX) {
      final miniTray = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 274), width: 52, height: 9),
        const Radius.circular(3),
      );
      canvas.drawRRect(miniTray, Paint()..color = const Color(0xFFFFF7ED));
      canvas.drawRRect(miniTray, CafeDrawHelpers.outlinePaint(width: 1.2));
    }
  }

  static void _drawKitchenBackCounter(Canvas canvas) {
    // 厨房の背面エリア（y: 282..374）
    canvas.drawRect(
      const Rect.fromLTWH(0, 282, CafeLayout.width, 92),
      Paint()..color = const Color(0xFFFDF2F8),
    );

    // 背面キッチン天板
    canvas.drawRect(
      const Rect.fromLTWH(0, 298, CafeLayout.width, 32),
      Paint()..color = const Color(0xFFFFF7ED),
    );
    canvas.drawLine(
      const Offset(0, 298),
      const Offset(CafeLayout.width, 298),
      CafeDrawHelpers.outlinePaint(width: 1.4, color: const Color(0xFFB58972)),
    );

    // ピンクのキッチン引き出しキャビネット
    canvas.drawRect(
      const Rect.fromLTWH(0, 330, CafeLayout.width, 46),
      Paint()..color = const Color(0xFFF9B8C9),
    );
    canvas.drawLine(
      const Offset(0, 330),
      const Offset(CafeLayout.width, 330),
      CafeDrawHelpers.outlinePaint(width: 1.6),
    );

    // 引き出しディテール（左・右）
    for (final rect in <Rect>[
      const Rect.fromLTWH(56, 336, 68, 16),
      const Rect.fromLTWH(56, 355, 68, 16),
      const Rect.fromLTWH(296, 336, 56, 16),
      const Rect.fromLTWH(296, 355, 56, 16),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = const Color(0xFFFCA5BC),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        CafeDrawHelpers.outlinePaint(width: 1.2),
      );
      // 取っ手
      canvas.drawLine(
        Offset(rect.center.dx - 8, rect.center.dy),
        Offset(rect.center.dx + 8, rect.center.dy),
        CafeDrawHelpers.outlinePaint(width: 1.8),
      );
    }

    // 右奥のオーブン（シルバー）
    final ovenRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(224, 334, 66, 38),
      const Radius.circular(4),
    );
    canvas.drawRRect(ovenRect, Paint()..color = const Color(0xFFE2E8F0));
    canvas.drawRRect(ovenRect, CafeDrawHelpers.outlinePaint(width: 1.5));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(234, 344, 46, 22), const Radius.circular(3)),
      Paint()..color = const Color(0xFF475569),
    );

    // 左のキャニスター瓶2つ（黄・ピンク）
    void drawJar(double x, double y, double h, Color fill) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 18, h), const Radius.circular(5));
      canvas.drawRRect(r, Paint()..color = fill);
      canvas.drawRRect(r, CafeDrawHelpers.outlinePaint(width: 1.2));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, y - 4, 14, 5), const Radius.circular(2)),
        Paint()..color = const Color(0xFFCBD5E1),
      );
    }

    drawJar(6, 290, 26, const Color(0xFFFEF08A));
    drawJar(28, 298, 22, const Color(0xFFFDA4AF));

    // まな板
    final board = Path()
      ..moveTo(72, 304)
      ..lineTo(126, 304)
      ..lineTo(122, 322)
      ..lineTo(66, 322)
      ..close();
    canvas.drawPath(board, Paint()..color = const Color(0xFFE6C29F));
    canvas.drawPath(board, CafeDrawHelpers.outlinePaint(width: 1.3));

    // 右のボウル＆泡立て器
    final bowl = Path()
      ..moveTo(316, 304)
      ..quadraticBezierTo(318, 324, 335, 324)
      ..quadraticBezierTo(352, 324, 354, 304)
      ..close();
    canvas.drawPath(bowl, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawPath(bowl, CafeDrawHelpers.outlinePaint(width: 1.3));
    canvas.drawLine(
      const Offset(338, 308),
      const Offset(348, 290),
      CafeDrawHelpers.outlinePaint(width: 1.8),
    );
  }

  static void _drawFrontWorkCounterAndTray(
    Canvas canvas,
    double time,
    bool isFever,
  ) {
    // 手前盛り付け作業台（y: 374..446）
    canvas.drawRect(
      const Rect.fromLTWH(0, 374, CafeLayout.width, 72),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
        ).createShader(const Rect.fromLTWH(0, 374, CafeLayout.width, 72)),
    );

    // 左右のピンク水玉＆いちご柄テーブルクロス
    void drawTableCloth(Path path, Rect bounds) {
      canvas.save();
      canvas.clipPath(path);
      canvas.drawRect(bounds, Paint()..color = const Color(0xFFFBCFE8));
      // 白水玉
      final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
      for (double y = bounds.top + 8; y < bounds.bottom; y += 16) {
        for (double x = bounds.left + 8; x < bounds.right; x += 18) {
          canvas.drawCircle(Offset(x + ((y.toInt() % 32 == 0) ? 6 : 0), y), 2.5, dotPaint);
        }
      }
      // 縁の小いちご柄
      for (double x = bounds.left + 16; x < bounds.right - 8; x += 28) {
        CafeDrawHelpers.drawStrawberry(canvas, Offset(x, bounds.bottom - 10), 12);
      }
      canvas.restore();
      canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 1.5, color: CafePalette.strawberryRibbon));
    }

    final leftCloth = Path()
      ..moveTo(0, 374)
      ..lineTo(116, 374)
      ..lineTo(94, 434)
      ..lineTo(0, 434)
      ..close();
    drawTableCloth(leftCloth, const Rect.fromLTWH(0, 374, 118, 60));

    final rightCloth = Path()
      ..moveTo(244, 374)
      ..lineTo(CafeLayout.width, 374)
      ..lineTo(CafeLayout.width, 434)
      ..lineTo(266, 434)
      ..close();
    drawTableCloth(rightCloth, const Rect.fromLTWH(242, 374, 118, 60));

    // カウンター手前縁（木目＆ピンクライン）
    canvas.drawRect(
      const Rect.fromLTWH(0, 434, CafeLayout.width, 14),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF4A8B8), Color(0xFFD97B90)],
        ).createShader(const Rect.fromLTWH(0, 434, CafeLayout.width, 14)),
    );
    canvas.drawLine(
      const Offset(0, 374),
      const Offset(CafeLayout.width, 374),
      CafeDrawHelpers.outlinePaint(width: 1.8),
    );
    canvas.drawLine(
      const Offset(0, 434),
      const Offset(CafeLayout.width, 434),
      CafeDrawHelpers.outlinePaint(width: 1.8),
    );

    // 食材ボタン背後の温かみ木製ボード（y: 446..536）
    canvas.drawRect(
      const Rect.fromLTWH(0, 446, CafeLayout.width, 92),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF8D7B8), Color(0xFFE6B58B)],
        ).createShader(const Rect.fromLTWH(0, 446, CafeLayout.width, 92)),
    );

    // 中央の銀トレイ（立体台形＋光沢グラデ）
    _drawSilverTray(canvas, time, isFever);
  }

  static void _drawSilverTray(Canvas canvas, double time, bool isFever) {
    // 影
    final shadowPath = Path()
      ..moveTo(124, 384)
      ..lineTo(236, 384)
      ..lineTo(254, 428)
      ..lineTo(106, 428)
      ..close();
    canvas.drawPath(
      shadowPath.shift(const Offset(0, 4)),
      Paint()..color = CafePalette.outlineBrown.withValues(alpha: 0.22),
    );

    // トレイ外枠
    final outer = Path()
      ..moveTo(128, 380)
      ..lineTo(232, 380)
      ..quadraticBezierTo(238, 380, 240, 386)
      ..lineTo(250, 418)
      ..quadraticBezierTo(252, 424, 244, 424)
      ..lineTo(116, 424)
      ..quadraticBezierTo(108, 424, 110, 418)
      ..lineTo(120, 386)
      ..quadraticBezierTo(122, 380, 128, 380)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF94A3B8)],
        ).createShader(const Rect.fromLTWH(108, 380, 144, 46)),
    );
    canvas.drawPath(
      outer,
      CafeDrawHelpers.outlinePaint(
        width: isFever ? 2.4 : 1.8,
        color: isFever ? CafePalette.hudGold : const Color(0xFF475569),
      ),
    );

    // トレイ内側凹み
    final inner = Path()
      ..moveTo(132, 385)
      ..lineTo(228, 385)
      ..lineTo(240, 417)
      ..lineTo(120, 417)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFE2E8F0), Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
        ).createShader(const Rect.fromLTWH(120, 385, 120, 32)),
    );
    canvas.drawPath(
      inner,
      CafeDrawHelpers.outlinePaint(width: 1.0, color: const Color(0xFF94A3B8)),
    );

    // 光沢斜めライン
    canvas.drawLine(
      const Offset(138, 412),
      const Offset(154, 389),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // FEVER中はトレイ周りにキラキラ
    if (isFever) {
      CafeDrawHelpers.drawSparkle(canvas, const Offset(118, 404), 6.5, rotation: time * 2);
      CafeDrawHelpers.drawSparkle(canvas, const Offset(242, 404), 6.5, rotation: -time * 2);
    }
  }
}
