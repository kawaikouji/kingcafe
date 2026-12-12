import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';

/// 共通の高精細イラスト・テキスト・エフェクト描画ヘルパー
abstract final class CafeDrawHelpers {
  static Paint outlinePaint({
    double width = 2.0,
    Color color = CafePalette.outlineBrown,
  }) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
  }

  /// HTML5 Canvas の strokeText + fillText 相当のリッチな縁取りテキスト
  static void drawStrokedText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    Color fillColor = Colors.white,
    Color strokeColor = CafePalette.outlineBrown,
    double strokeWidth = 3.2,
    FontWeight fontWeight = FontWeight.w900,
    TextAlign align = TextAlign.center,
    double? maxWidth,
    bool shadow = true,
  }) {
    final strokeStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.08,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = strokeColor,
    );
    final fillStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.08,
      color: fillColor,
      shadows: shadow
          ? <Shadow>[
              Shadow(
                color: CafePalette.outlineBrown.withValues(alpha: 0.35),
                offset: const Offset(0, 1.8),
                blurRadius: 2.0,
              ),
            ]
          : null,
    );

    final strokePainter = TextPainter(
      text: TextSpan(text: text, style: strokeStyle),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final fillPainter = TextPainter(
      text: TextSpan(text: text, style: fillStyle),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final offset = Offset(
      center.dx - fillPainter.width / 2,
      center.dy - fillPainter.height / 2,
    );

    strokePainter.paint(canvas, offset);
    fillPainter.paint(canvas, offset);
  }

  /// 通常のテキスト描画（ラベル等）
  static void drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    Color color = CafePalette.textBrown,
    FontWeight fontWeight = FontWeight.w800,
    double? maxWidth,
    TextAlign align = TextAlign.center,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: 1.08,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  /// キラキラ4芒星
  static void drawSparkle(
    Canvas canvas,
    Offset center,
    double radius, {
    Color color = const Color(0xFFFFF7B2),
    Color? outline,
    double rotation = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final r = i.isEven ? radius : radius * 0.28;
      final a = i * math.pi / 4.0;
      final pt = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    if (outline != null) {
      canvas.drawPath(path, outlinePaint(width: 1.0, color: outline));
    }
    canvas.restore();
  }

  /// 5芒星（PERFECT演出用）
  static void drawStar5(
    Canvas canvas,
    Offset center,
    double radius, {
    Color fill = CafePalette.hudGold,
    Color stroke = CafePalette.outlineBrown,
    double rotation = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation - math.pi / 2);
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.48;
      final a = i * math.pi / 5.0;
      final pt = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[Colors.white, fill],
          center: const Alignment(-0.3, -0.3),
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );
    canvas.drawPath(path, outlinePaint(width: 1.2, color: stroke));
    canvas.restore();
  }

  /// ハート描画
  static void drawHeart(
    Canvas canvas,
    Offset center,
    double size, {
    required Color fill,
    Color stroke = CafePalette.outlineBrown,
    double strokeWidth = 1.4,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final path = Path()
      ..moveTo(0, size * 0.42)
      ..cubicTo(-size * 0.95, -size * 0.12, -size * 0.58, -size * 0.85, 0, -size * 0.30)
      ..cubicTo(size * 0.58, -size * 0.85, size * 0.95, -size * 0.12, 0, size * 0.42)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    if (strokeWidth > 0) {
      canvas.drawPath(path, outlinePaint(width: strokeWidth, color: stroke));
    }
    canvas.restore();
  }

  /// つやつや苺イラスト
  static void drawStrawberry(
    Canvas canvas,
    Offset center,
    double size, {
    double tilt = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final bodyPath = Path()
      ..moveTo(0, -size * 0.46)
      ..cubicTo(size * 0.56, -size * 0.46, size * 0.58, size * 0.18, 0, size * 0.56)
      ..cubicTo(-size * 0.58, size * 0.18, -size * 0.56, -size * 0.46, 0, -size * 0.46)
      ..close();

    final bodyRect = Rect.fromCenter(center: Offset.zero, width: size, height: size);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: <Color>[Color(0xFFFF6B7A), CafePalette.strawberryRed, Color(0xFFB91C1C)],
        ).createShader(bodyRect),
    );
    canvas.drawPath(bodyPath, outlinePaint(width: math.max(1.2, size * 0.07)));

    // 種つぶつぶ
    final seedPaint = Paint()..color = const Color(0xFFFEF08A);
    final seeds = <Offset>[
      Offset(-size * 0.20, -size * 0.08),
      Offset(0, -size * 0.02),
      Offset(size * 0.20, -size * 0.08),
      Offset(-size * 0.14, size * 0.16),
      Offset(size * 0.14, size * 0.16),
      Offset(0, size * 0.30),
    ];
    for (final s in seeds) {
      canvas.drawOval(
        Rect.fromCenter(center: s, width: size * 0.075, height: size * 0.11),
        seedPaint,
      );
    }

    // 光沢ハイライト
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.18, -size * 0.18),
        width: size * 0.14,
        height: size * 0.22,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );

    // 緑のヘタ
    final leafPath = Path()
      ..moveTo(0, -size * 0.50)
      ..lineTo(-size * 0.32, -size * 0.38)
      ..lineTo(-size * 0.14, -size * 0.24)
      ..lineTo(0, -size * 0.34)
      ..lineTo(size * 0.14, -size * 0.24)
      ..lineTo(size * 0.32, -size * 0.38)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = CafePalette.leafGreen);
    canvas.drawPath(leafPath, outlinePaint(width: math.max(1.0, size * 0.055)));

    // 茎
    canvas.drawLine(
      Offset(0, -size * 0.48),
      Offset(size * 0.05, -size * 0.62),
      outlinePaint(width: math.max(1.3, size * 0.07), color: CafePalette.leafGreenDark),
    );

    canvas.restore();
  }

  /// 黄金の王冠
  static void drawCrown(
    Canvas canvas,
    Offset center,
    double width, {
    double tilt = 0.0,
  }) {
    final h = width * 0.65;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final path = Path()
      ..moveTo(-width * 0.42, h * 0.42)
      ..lineTo(-width * 0.50, -h * 0.30)
      ..lineTo(-width * 0.20, h * 0.04)
      ..lineTo(0, -h * 0.48)
      ..lineTo(width * 0.20, h * 0.04)
      ..lineTo(width * 0.50, -h * 0.30)
      ..lineTo(width * 0.42, h * 0.42)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFEF08A), CafePalette.crownGold, Color(0xFFD97706)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: width, height: h)),
    );
    canvas.drawPath(path, outlinePaint(width: math.max(1.3, width * 0.05)));

    // 先端の金の玉
    for (final pt in <Offset>[
      Offset(-width * 0.50, -h * 0.34),
      Offset(0, -h * 0.52),
      Offset(width * 0.50, -h * 0.34),
    ]) {
      canvas.drawCircle(pt, width * 0.075, Paint()..color = const Color(0xFFFEF08A));
      canvas.drawCircle(pt, width * 0.075, outlinePaint(width: 1.1));
    }

    // 宝石
    canvas.drawCircle(
      Offset(0, h * 0.16),
      width * 0.08,
      Paint()..color = CafePalette.strawberryRed,
    );
    canvas.drawCircle(
      Offset(-width * 0.24, h * 0.18),
      width * 0.055,
      Paint()..color = CafePalette.boosterBlue,
    );
    canvas.drawCircle(
      Offset(width * 0.24, h * 0.18),
      width * 0.055,
      Paint()..color = CafePalette.boosterBlue,
    );

    canvas.restore();
  }

  /// ふわっとした白いコック帽
  static void drawChefHat(
    Canvas canvas,
    Offset center,
    double size, {
    double tilt = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final outline = outlinePaint(width: math.max(1.3, size * 0.055));

    // もこもこトップ
    final puffPath = Path()
      ..addOval(Rect.fromCircle(center: Offset(-size * 0.22, -size * 0.16), radius: size * 0.22))
      ..addOval(Rect.fromCircle(center: Offset(size * 0.22, -size * 0.16), radius: size * 0.22))
      ..addOval(Rect.fromCircle(center: Offset(0, -size * 0.25), radius: size * 0.26));

    canvas.drawPath(
      puffPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, Color(0xFFF1F5F9)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.5)),
    );
    canvas.drawPath(puffPath, outline);

    // バンド部分
    final bandRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, size * 0.16), width: size * 0.56, height: size * 0.28),
      Radius.circular(size * 0.06),
    );
    canvas.drawRRect(
      bandRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFE2E8F0)],
        ).createShader(bandRect.outerRect),
    );
    canvas.drawRRect(bandRect, outline);

    // バンドの横線
    canvas.drawLine(
      Offset(-size * 0.22, size * 0.20),
      Offset(size * 0.22, size * 0.20),
      outlinePaint(width: 1.0, color: const Color(0xFF94A3B8)),
    );

    canvas.restore();
  }

  /// 4種食材のイラストアイコン（食材ボタン＆吹き出しレシピ共通）
  static void drawIngredientIcon(
    Canvas canvas,
    IngredientType type,
    Offset center,
    double size,
  ) {
    switch (type) {
      case IngredientType.sponge:
        _drawSpongeSlice(canvas, center, size);
      case IngredientType.cream:
        _drawWhippedCreamSwirl(canvas, center, size);
      case IngredientType.strawberry:
        drawStrawberry(canvas, center.translate(0, size * 0.04), size * 0.88, tilt: 0.12);
      case IngredientType.chocomint:
        _drawChocoMint(canvas, center, size);
    }
  }

  static void _drawSpongeSlice(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final w = size * 0.92;
    final h = size * 0.68;
    final stroke = outlinePaint(width: math.max(1.2, size * 0.055));

    // 上面（三角）
    final topPath = Path()
      ..moveTo(-w * 0.46, -h * 0.12)
      ..lineTo(w * 0.10, -h * 0.52)
      ..lineTo(w * 0.48, -h * 0.18)
      ..close();
    canvas.drawPath(topPath, Paint()..color = const Color(0xFFFFFBEB));

    // 正面（層のあるスポンジ）
    final frontPath = Path()
      ..moveTo(-w * 0.46, -h * 0.12)
      ..lineTo(w * 0.48, -h * 0.18)
      ..lineTo(w * 0.48, h * 0.42)
      ..lineTo(-w * 0.46, h * 0.48)
      ..close();
    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFEF08A), Color(0xFFFDE047), Color(0xFFF59E0B)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
    );

    // 真ん中のクリーム層
    final creamBand = Path()
      ..moveTo(-w * 0.46, h * 0.10)
      ..lineTo(w * 0.48, h * 0.04)
      ..lineTo(w * 0.48, h * 0.20)
      ..lineTo(-w * 0.46, h * 0.26)
      ..close();
    canvas.drawPath(creamBand, Paint()..color = const Color(0xFFFFFBEB));

    canvas.drawPath(frontPath, stroke);
    canvas.drawPath(topPath, stroke);
    canvas.restore();
  }

  static void _drawWhippedCreamSwirl(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stroke = outlinePaint(width: math.max(1.2, size * 0.055));
    final creamGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[Colors.white, Color(0xFFF5EFEA), Color(0xFFE7DDD3)],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.5));

    // 下段・中段・上段のふわふわホイップ
    final r1 = Rect.fromCenter(center: Offset(0, size * 0.22), width: size * 0.86, height: size * 0.34);
    final r2 = Rect.fromCenter(center: Offset(0, size * 0.02), width: size * 0.66, height: size * 0.30);
    final r3 = Rect.fromCenter(center: Offset(0, -size * 0.16), width: size * 0.42, height: size * 0.26);

    final fill = Paint()..shader = creamGrad;
    canvas.drawOval(r1, fill);
    canvas.drawOval(r1, stroke);
    canvas.drawOval(r2, fill);
    canvas.drawOval(r2, stroke);
    canvas.drawOval(r3, fill);
    canvas.drawOval(r3, stroke);

    // ツンとした先端
    final tipPath = Path()
      ..moveTo(-size * 0.12, -size * 0.22)
      ..quadraticBezierTo(size * 0.02, -size * 0.50, size * 0.16, -size * 0.36)
      ..quadraticBezierTo(size * 0.08, -size * 0.25, size * 0.12, -size * 0.18)
      ..close();
    canvas.drawPath(tipPath, fill);
    canvas.drawPath(tipPath, stroke);

    // ハイライト
    canvas.drawCircle(
      Offset(-size * 0.16, size * 0.16),
      size * 0.06,
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  static void _drawChocoMint(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stroke = outlinePaint(width: math.max(1.2, size * 0.055));

    // ミントの葉2枚
    void drawLeaf(Offset pos, double angle, double rx, double ry) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(-rx, 0)
        ..quadraticBezierTo(0, -ry * 1.4, rx, 0)
        ..quadraticBezierTo(0, ry * 1.4, -rx, 0)
        ..close();
      canvas.drawPath(
        leaf,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[Color(0xFF6EE7B7), Color(0xFF10B981)],
          ).createShader(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2)),
      );
      canvas.drawPath(leaf, stroke);
      canvas.drawLine(
        Offset(-rx * 0.7, 0),
        Offset(rx * 0.7, 0),
        outlinePaint(width: 1.0, color: const Color(0xFF065F46)),
      );
      canvas.restore();
    }

    drawLeaf(Offset(-size * 0.18, -size * 0.12), -0.55, size * 0.28, size * 0.15);
    drawLeaf(Offset(-size * 0.06, -size * 0.24), 0.35, size * 0.22, size * 0.13);

    // チョコソースのジグザグ波線
    final chocoPath = Path()
      ..moveTo(-size * 0.08, size * 0.28)
      ..cubicTo(size * 0.08, -size * 0.16, size * 0.20, -size * 0.14, size * 0.08, size * 0.16)
      ..cubicTo(size * 0.24, -size * 0.05, size * 0.38, -size * 0.02, size * 0.26, size * 0.26)
      ..cubicTo(size * 0.34, size * 0.32, size * 0.44, size * 0.24, size * 0.42, size * 0.14);
    canvas.drawPath(
      chocoPath,
      Paint()
        ..color = const Color(0xFF5D3422)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.6, size * 0.14)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      chocoPath,
      Paint()
        ..color = const Color(0xFF8B5A3C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, size * 0.045)
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  /// 完成スイーツのイラスト（吹き出し内・飛ぶスイーツ・銀トレイ完成時）
  static void drawFinishedSweet(
    Canvas canvas,
    SweetStyle style,
    Offset center,
    double size, {
    bool isFeverSpecial = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (style) {
      case SweetStyle.parfait:
      case SweetStyle.royalParfait:
        _drawParfait(canvas, size, royal: style == SweetStyle.royalParfait || isFeverSpecial);
      case SweetStyle.shortcake:
        _drawShortcake(canvas, size);
      case SweetStyle.crepe:
        _drawCrepe(canvas, size);
      case SweetStyle.mintSundae:
        _drawMintSundae(canvas, size);
    }
    canvas.restore();
  }

  static void _drawParfait(Canvas canvas, double size, {required bool royal}) {
    final stroke = outlinePaint(width: math.max(1.2, size * 0.042));

    // パフェグラス
    final glassPath = Path()
      ..moveTo(-size * 0.34, -size * 0.12)
      ..lineTo(size * 0.34, -size * 0.12)
      ..quadraticBezierTo(size * 0.26, size * 0.24, size * 0.08, size * 0.30)
      ..lineTo(size * 0.08, size * 0.40)
      ..lineTo(size * 0.24, size * 0.48)
      ..lineTo(-size * 0.24, size * 0.48)
      ..lineTo(-size * 0.08, size * 0.40)
      ..lineTo(-size * 0.08, size * 0.30)
      ..quadraticBezierTo(-size * 0.26, size * 0.24, -size * 0.34, -size * 0.12)
      ..close();

    // グラス中身（ピンク苺ソース＆クリーム層）
    canvas.save();
    canvas.clipPath(glassPath);
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, -size * 0.14, size * 0.8, size * 0.65),
      Paint()..color = const Color(0xFFE0F2FE),
    );
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, -size * 0.12, size * 0.8, size * 0.16),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, size * 0.04, size * 0.8, size * 0.12),
      Paint()..color = const Color(0xFFFDA4AF),
    );
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, size * 0.16, size * 0.8, size * 0.14),
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.restore();

    // グラス光沢＆輪郭
    canvas.drawPath(glassPath, stroke);
    canvas.drawLine(
      Offset(-size * 0.20, -size * 0.04),
      Offset(-size * 0.14, size * 0.18),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // 盛り盛りホイップ
    _drawWhippedCreamSwirl(canvas, Offset(0, -size * 0.22), size * 0.56);

    // 苺トッピング3粒
    drawStrawberry(canvas, Offset(-size * 0.22, -size * 0.22), size * 0.28, tilt: -0.35);
    drawStrawberry(canvas, Offset(size * 0.22, -size * 0.22), size * 0.28, tilt: 0.35);
    drawStrawberry(canvas, Offset(0, -size * 0.36), size * 0.32);

    if (royal) {
      drawCrown(canvas, Offset(0, -size * 0.58), size * 0.34);
      drawSparkle(canvas, Offset(-size * 0.42, -size * 0.34), size * 0.12);
      drawSparkle(canvas, Offset(size * 0.42, -size * 0.28), size * 0.10);
    }
  }

  static void _drawShortcake(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.2, size * 0.042));

    // 白い丸皿
    final plate = Rect.fromCenter(center: Offset(0, size * 0.30), width: size * 0.96, height: size * 0.32);
    canvas.drawOval(plate, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawOval(plate, stroke);

    // スポンジ本体
    final w = size * 0.68;
    final h = size * 0.48;
    final body = Rect.fromCenter(center: Offset(0, size * 0.08), width: w, height: h);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(4)),
      Paint()..color = const Color(0xFFFEF08A),
    );
    // イチゴ＆クリームサンド層
    canvas.drawRect(
      Rect.fromCenter(center: Offset(0, size * 0.09), width: w, height: h * 0.28),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawCircle(Offset(-w * 0.24, size * 0.09), h * 0.11, Paint()..color = CafePalette.strawberryRed);
    canvas.drawCircle(Offset(w * 0.24, size * 0.09), h * 0.11, Paint()..color = CafePalette.strawberryRed);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(4)), stroke);

    // 上部たっぷりクリーム波
    final topCream = Path()
      ..moveTo(-w * 0.52, -size * 0.12)
      ..quadraticBezierTo(-w * 0.30, -size * 0.26, 0, -size * 0.22)
      ..quadraticBezierTo(w * 0.30, -size * 0.26, w * 0.52, -size * 0.12)
      ..quadraticBezierTo(w * 0.35, -size * 0.02, w * 0.18, -size * 0.10)
      ..quadraticBezierTo(0, 0, -w * 0.18, -size * 0.10)
      ..quadraticBezierTo(-w * 0.35, -size * 0.02, -w * 0.52, -size * 0.12)
      ..close();
    canvas.drawPath(topCream, Paint()..color = Colors.white);
    canvas.drawPath(topCream, stroke);

    // 頂上の苺
    drawStrawberry(canvas, Offset(0, -size * 0.32), size * 0.34, tilt: 0.12);
  }

  static void _drawCrepe(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.2, size * 0.042));

    // クレープ生地（クリームイエロー）
    final dough = Path()
      ..moveTo(-size * 0.34, -size * 0.32)
      ..quadraticBezierTo(0, -size * 0.44, size * 0.38, -size * 0.12)
      ..lineTo(-size * 0.22, size * 0.44)
      ..close();
    canvas.drawPath(dough, Paint()..color = const Color(0xFFFDE68A));
    canvas.drawPath(dough, stroke);

    // 中のホイップ＆苺
    _drawWhippedCreamSwirl(canvas, Offset(size * 0.04, -size * 0.16), size * 0.42);
    drawStrawberry(canvas, Offset(-size * 0.04, -size * 0.26), size * 0.26, tilt: -0.2);
    drawStrawberry(canvas, Offset(size * 0.20, -size * 0.14), size * 0.26, tilt: 0.3);

    // ピンク水玉の包み紙
    final wrap = Path()
      ..moveTo(-size * 0.34, -size * 0.02)
      ..lineTo(size * 0.28, size * 0.10)
      ..lineTo(-size * 0.24, size * 0.46)
      ..close();
    canvas.drawPath(wrap, Paint()..color = const Color(0xFFF9A8D4));
    canvas.drawCircle(Offset(-size * 0.16, size * 0.14), size * 0.04, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(0, size * 0.20), size * 0.04, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(-size * 0.18, size * 0.30), size * 0.035, Paint()..color = Colors.white);
    canvas.drawPath(wrap, stroke);
  }

  static void _drawMintSundae(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.2, size * 0.042));
    // 器
    final bowl = Path()
      ..moveTo(-size * 0.38, size * 0.02)
      ..quadraticBezierTo(-size * 0.30, size * 0.40, 0, size * 0.42)
      ..quadraticBezierTo(size * 0.30, size * 0.40, size * 0.38, size * 0.02)
      ..close();
    canvas.drawPath(bowl, Paint()..color = const Color(0xFFCCFBF1));
    canvas.drawPath(bowl, stroke);

    // ミントアイス玉
    canvas.drawCircle(Offset(0, -size * 0.08), size * 0.30, Paint()..color = CafePalette.chocoMint);
    canvas.drawCircle(Offset(0, -size * 0.08), size * 0.30, stroke);
    // チョコチップ
    final chip = Paint()..color = const Color(0xFF5D3422);
    canvas.drawCircle(Offset(-size * 0.10, -size * 0.12), size * 0.04, chip);
    canvas.drawCircle(Offset(size * 0.12, -size * 0.06), size * 0.04, chip);
    canvas.drawCircle(Offset(-size * 0.02, 0.02), size * 0.035, chip);

    // 上にミント＆苺
    _drawWhippedCreamSwirl(canvas, Offset(0, -size * 0.28), size * 0.36);
    drawStrawberry(canvas, Offset(size * 0.16, -size * 0.30), size * 0.24, tilt: 0.25);
  }

  /// 銀トレイ上で組み立て途中のスイーツをレイヤー積み上げ描画
  static void drawTrayAssembly(
    Canvas canvas,
    Offset baseCenter,
    List<IngredientType> steps, {
    required bool isCompleted,
    required SweetStyle targetStyle,
    required bool isFever,
    required double pulse,
  }) {
    if (steps.isEmpty) return;

    if (isCompleted) {
      // 完成時は豪華完成スイーツ＋黄金キラキラ！
      final scale = 1.0 + math.sin(pulse * 10.0) * 0.05;
      canvas.save();
      canvas.translate(baseCenter.dx, baseCenter.dy - 14);
      canvas.scale(scale);
      // 背後グロー
      canvas.drawCircle(
        Offset.zero,
        34,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              CafePalette.hudGoldLight.withValues(alpha: 0.7),
              CafePalette.hudGold.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 34)),
      );
      drawFinishedSweet(canvas, targetStyle, Offset.zero, 56, isFeverSpecial: isFever);
      drawSparkle(canvas, const Offset(-26, -16), 7, rotation: pulse);
      drawSparkle(canvas, const Offset(28, -10), 6, rotation: -pulse);
      drawSparkle(canvas, const Offset(18, 12), 5, rotation: pulse * 1.4);
      canvas.restore();
      return;
    }

    // 組み立て途中: 小さめ皿の上に下から順番に積み上げ！
    final plateRect = Rect.fromCenter(center: baseCenter.translate(0, 6), width: 66, height: 18);
    canvas.drawOval(plateRect, Paint()..color = Colors.white);
    canvas.drawOval(plateRect, outlinePaint(width: 1.8));

    for (int i = 0; i < steps.length; i++) {
      final layerY = baseCenter.dy - i * 13.0 - 4.0;
      drawIngredientIcon(canvas, steps[i], Offset(baseCenter.dx, layerY), 32.0);
    }
  }
}
