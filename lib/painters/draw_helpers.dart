import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';

/// 画面イメージ準拠の柔らかいパステル＆絵本調ベクターイラスト描画ヘルパー
abstract final class CafeDrawHelpers {
  static const Color warmLine = Color(0xFF6B4236);
  static const Color softLine = Color(0xFF845749);

  static Paint outlinePaint({
    double width = 1.6,
    Color color = warmLine,
  }) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
  }

  /// ふんわりエアブラシ調チーク・光輪用のぼかしペイント
  static Paint softBlurPaint(Color color, double sigma) {
    return Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);
  }

  /// リッチなグラデーション＆縁取り文字（strokeText + fillText 相当）
  static void drawStrokedText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    Color fillColor = Colors.white,
    Color? fillBottomColor,
    Color strokeColor = const Color(0xFF5A3228),
    double strokeWidth = 3.2,
    FontWeight fontWeight = FontWeight.w900,
    TextAlign align = TextAlign.center,
    double? maxWidth,
    bool shadow = true,
  }) {
    final strokeStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.06,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = strokeColor,
    );

    final fillPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          height: 1.06,
          color: fillColor,
          shadows: shadow
              ? <Shadow>[
                  Shadow(
                    color: const Color(0xFF4A251B).withValues(alpha: 0.35),
                    offset: const Offset(0, 1.6),
                    blurRadius: 2.2,
                  ),
                ]
              : null,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final strokePainter = TextPainter(
      text: TextSpan(text: text, style: strokeStyle),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final offset = Offset(
      center.dx - fillPainter.width / 2,
      center.dy - fillPainter.height / 2,
    );

    strokePainter.paint(canvas, offset);

    if (fillBottomColor != null) {
      final gradPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[fillColor, fillBottomColor],
        ).createShader(
          Rect.fromLTWH(offset.dx, offset.dy, fillPainter.width, fillPainter.height),
        );
      final gradPainter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            height: 1.06,
            foreground: gradPaint,
          ),
        ),
        textAlign: align,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth ?? double.infinity);
      gradPainter.paint(canvas, offset);
    } else {
      fillPainter.paint(canvas, offset);
    }
  }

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
          height: 1.1,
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

  /// キラキラ4芒星（光の十字フレア付き）
  static void drawSparkle(
    Canvas canvas,
    Offset center,
    double radius, {
    Color color = const Color(0xFFFFF9C4),
    Color? outline,
    double rotation = 0.0,
    bool glow = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    if (glow) {
      canvas.drawCircle(
        Offset.zero,
        radius * 0.9,
        softBlurPaint(color.withValues(alpha: 0.65), radius * 0.45),
      );
    }
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final r = i.isEven ? radius : radius * 0.24;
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
      canvas.drawPath(path, outlinePaint(width: 0.9, color: outline));
    }
    canvas.restore();
  }

  /// 5芒星（PERFECT演出用・立体グラデーション）
  static void drawStar5(
    Canvas canvas,
    Offset center,
    double radius, {
    Color fill = CafePalette.hudGold,
    Color stroke = warmLine,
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
          colors: <Color>[const Color(0xFFFFFDE7), fill, const Color(0xFFD97706)],
          stops: const <double>[0.0, 0.55, 1.0],
          center: const Alignment(-0.3, -0.35),
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );
    canvas.drawPath(path, outlinePaint(width: 1.1, color: stroke));
    canvas.restore();
  }

  /// ハート描画
  static void drawHeart(
    Canvas canvas,
    Offset center,
    double size, {
    required Color fill,
    Color stroke = warmLine,
    double strokeWidth = 1.2,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final path = Path()
      ..moveTo(0, size * 0.42)
      ..cubicTo(-size * 0.95, -size * 0.12, -size * 0.58, -size * 0.85, 0, -size * 0.30)
      ..cubicTo(size * 0.58, -size * 0.85, size * 0.95, -size * 0.12, 0, size * 0.42)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawCircle(
      Offset(-size * 0.25, -size * 0.22),
      size * 0.12,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    if (strokeWidth > 0) {
      canvas.drawPath(path, outlinePaint(width: strokeWidth, color: stroke));
    }
    canvas.restore();
  }

  /// つやつや瑞々しい大粒苺イラスト（画面イメージ準拠）
  static void drawStrawberry(
    Canvas canvas,
    Offset center,
    double size, {
    double tilt = 0.0,
    bool detailed = true,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final bodyPath = Path()
      ..moveTo(0, -size * 0.45)
      ..cubicTo(size * 0.58, -size * 0.45, size * 0.56, size * 0.15, size * 0.10, size * 0.52)
      ..quadraticBezierTo(0, size * 0.58, -size * 0.10, size * 0.52)
      ..cubicTo(-size * 0.56, size * 0.15, -size * 0.58, -size * 0.45, 0, -size * 0.45)
      ..close();

    final bodyRect = Rect.fromCenter(center: Offset.zero, width: size, height: size * 1.1);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.32, -0.35),
          radius: 0.92,
          colors: <Color>[
            Color(0xFFFF7A85),
            Color(0xFFEF4444),
            Color(0xFFDC2626),
            Color(0xFF991B1B),
          ],
          stops: <double>[0.0, 0.42, 0.78, 1.0],
        ).createShader(bodyRect),
    );

    // 瑞々しい光沢ハイライト
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.19, -size * 0.16),
        width: size * 0.16,
        height: size * 0.25,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.40),
    );
    canvas.drawCircle(
      Offset(-size * 0.12, -size * 0.26),
      size * 0.045,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );

    // 黄色い種つぶつぶ（くぼみ影付き）
    final seeds = detailed
        ? <Offset>[
            Offset(-size * 0.24, -size * 0.14),
            Offset(-size * 0.06, -size * 0.10),
            Offset(size * 0.14, -size * 0.12),
            Offset(size * 0.28, -size * 0.04),
            Offset(-size * 0.26, size * 0.08),
            Offset(-size * 0.08, size * 0.10),
            Offset(size * 0.10, size * 0.10),
            Offset(size * 0.23, size * 0.15),
            Offset(-size * 0.14, size * 0.28),
            Offset(size * 0.04, size * 0.28),
            Offset(0, size * 0.41),
          ]
        : <Offset>[
            Offset(-size * 0.18, -size * 0.06),
            Offset(0, 0),
            Offset(size * 0.18, -size * 0.06),
            Offset(-size * 0.10, size * 0.20),
            Offset(size * 0.10, size * 0.20),
          ];
    final dimplePaint = Paint()..color = const Color(0xFF991B1B).withValues(alpha: 0.45);
    final seedPaint = Paint()..color = const Color(0xFFFEF08A);
    for (final s in seeds) {
      canvas.drawOval(
        Rect.fromCenter(center: s.translate(0, size * 0.015), width: size * 0.068, height: size * 0.095),
        dimplePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: s, width: size * 0.055, height: size * 0.08),
        seedPaint,
      );
    }

    canvas.drawPath(bodyPath, outlinePaint(width: math.max(1.0, size * 0.052)));

    // 立体的な緑のヘタ（5枚葉）
    final leafPath = Path()
      ..moveTo(0, -size * 0.48)
      ..quadraticBezierTo(-size * 0.22, -size * 0.56, -size * 0.36, -size * 0.34)
      ..quadraticBezierTo(-size * 0.22, -size * 0.30, -size * 0.14, -size * 0.24)
      ..quadraticBezierTo(-size * 0.05, -size * 0.32, 0, -size * 0.22)
      ..quadraticBezierTo(size * 0.05, -size * 0.32, size * 0.14, -size * 0.24)
      ..quadraticBezierTo(size * 0.22, -size * 0.30, size * 0.36, -size * 0.34)
      ..quadraticBezierTo(size * 0.22, -size * 0.56, 0, -size * 0.48)
      ..close();
    canvas.drawPath(
      leafPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF86EFAC), Color(0xFF4ADE80), Color(0xFF22C55E)],
        ).createShader(Rect.fromCenter(center: Offset(0, -size * 0.38), width: size * 0.72, height: size * 0.32)),
    );
    canvas.drawPath(leafPath, outlinePaint(width: math.max(0.9, size * 0.044)));

    // 茎
    canvas.drawLine(
      Offset(0, -size * 0.48),
      Offset(size * 0.05, -size * 0.62),
      outlinePaint(width: math.max(1.2, size * 0.06), color: const Color(0xFF15803D)),
    );

    canvas.restore();
  }

  /// 宝石付き立体黄金王冠
  static void drawCrown(
    Canvas canvas,
    Offset center,
    double width, {
    double tilt = 0.0,
  }) {
    final h = width * 0.68;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final path = Path()
      ..moveTo(-width * 0.40, h * 0.42)
      ..lineTo(-width * 0.50, -h * 0.28)
      ..quadraticBezierTo(-width * 0.24, h * 0.08, -width * 0.18, 0)
      ..lineTo(0, -h * 0.46)
      ..lineTo(width * 0.18, 0)
      ..quadraticBezierTo(width * 0.24, h * 0.08, width * 0.50, -h * 0.28)
      ..lineTo(width * 0.40, h * 0.42)
      ..quadraticBezierTo(0, h * 0.52, -width * 0.40, h * 0.42)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFEF9C3), Color(0xFFFACC15), Color(0xFFEAB308), Color(0xFFB45309)],
          stops: <double>[0.0, 0.4, 0.75, 1.0],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: width, height: h)),
    );
    canvas.drawPath(path, outlinePaint(width: math.max(1.2, width * 0.046)));

    // 帯ライン
    canvas.drawLine(
      Offset(-width * 0.36, h * 0.28),
      Offset(width * 0.36, h * 0.28),
      outlinePaint(width: 1.0, color: const Color(0xFFB45309)),
    );

    // 先端の金の玉
    for (final pt in <Offset>[
      Offset(-width * 0.50, -h * 0.32),
      Offset(0, -h * 0.50),
      Offset(width * 0.50, -h * 0.32),
    ]) {
      canvas.drawCircle(
        pt,
        width * 0.075,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: <Color>[Colors.white, Color(0xFFFACC15)],
          ).createShader(Rect.fromCircle(center: pt, radius: width * 0.075)),
      );
      canvas.drawCircle(pt, width * 0.075, outlinePaint(width: 1.0));
    }

    // 輝く宝石（中央ルビー＋左右サファイア）
    void drawGem(Offset pos, double r, Color main, Color light) {
      canvas.drawCircle(pos, r, Paint()..color = main);
      canvas.drawCircle(pos.translate(-r * 0.25, -r * 0.25), r * 0.35, Paint()..color = light);
      canvas.drawCircle(pos, r, outlinePaint(width: 0.9));
    }

    drawGem(Offset(0, h * 0.14), width * 0.088, const Color(0xFFEF4444), const Color(0xFFFCA5A5));
    drawGem(Offset(-width * 0.23, h * 0.18), width * 0.058, const Color(0xFF38BDF8), Colors.white);
    drawGem(Offset(width * 0.23, h * 0.18), width * 0.058, const Color(0xFF38BDF8), Colors.white);

    canvas.restore();
  }

  /// ふっくらボリュームのある白いコック帽（ひだの陰影付き）
  static void drawChefHat(
    Canvas canvas,
    Offset center,
    double size, {
    double tilt = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    final outline = outlinePaint(width: math.max(1.2, size * 0.048));

    // もこもこトップを1つの連続した輪郭パスで美しく描く
    final puff = Path()
      ..moveTo(-size * 0.27, size * 0.05)
      ..cubicTo(-size * 0.48, -size * 0.04, -size * 0.44, -size * 0.38, -size * 0.18, -size * 0.34)
      ..cubicTo(-size * 0.12, -size * 0.54, size * 0.12, -size * 0.54, size * 0.18, -size * 0.34)
      ..cubicTo(size * 0.44, -size * 0.38, size * 0.48, -size * 0.04, size * 0.27, size * 0.05)
      ..close();

    canvas.drawPath(
      puff,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.4),
          radius: 0.9,
          colors: <Color>[Colors.white, Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.55)),
    );
    canvas.drawPath(puff, outline);

    // ひだの柔らかいライン
    final foldPaint = outlinePaint(width: 1.0, color: const Color(0xFF94A3B8));
    canvas.drawArc(
      Rect.fromCenter(center: Offset(-size * 0.12, -size * 0.12), width: size * 0.14, height: size * 0.24),
      0.2,
      1.2,
      false,
      foldPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(size * 0.12, -size * 0.12), width: size * 0.14, height: size * 0.24),
      1.7,
      1.2,
      false,
      foldPaint,
    );

    // 下のバンド部分
    final bandRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, size * 0.16), width: size * 0.56, height: size * 0.26),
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
    canvas.drawLine(
      Offset(-size * 0.22, size * 0.18),
      Offset(size * 0.22, size * 0.18),
      outlinePaint(width: 0.9, color: const Color(0xFF94A3B8)),
    );

    canvas.restore();
  }

  /// 4種食材の高精細イラストアイコン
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
        drawStrawberry(canvas, center.translate(0, size * 0.04), size * 0.90, tilt: 0.10);
      case IngredientType.chocomint:
        _drawChocoMint(canvas, center, size);
    }
  }

  static void _drawSpongeSlice(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final w = size * 0.92;
    final h = size * 0.70;
    final stroke = outlinePaint(width: math.max(1.0, size * 0.045));

    // 底影
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, h * 0.48), width: w * 0.88, height: h * 0.20),
      Paint()..color = const Color(0xFFB4783A).withValues(alpha: 0.22),
    );

    // 上面（つやクリーム）
    final topPath = Path()
      ..moveTo(-w * 0.46, -h * 0.10)
      ..lineTo(w * 0.06, -h * 0.50)
      ..lineTo(w * 0.48, -h * 0.16)
      ..close();
    canvas.drawPath(
      topPath,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Colors.white, Color(0xFFFFF7DC)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
    );

    // 正面スポンジ（ふんわり2段＋クリームサンド）
    final frontPath = Path()
      ..moveTo(-w * 0.46, -h * 0.10)
      ..lineTo(w * 0.48, -h * 0.16)
      ..lineTo(w * 0.48, h * 0.40)
      ..lineTo(-w * 0.46, h * 0.46)
      ..close();
    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFEF3C7), Color(0xFFFDE68A), Color(0xFFF5C469)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: w, height: h)),
    );

    // 中間クリーム層
    final creamBand = Path()
      ..moveTo(-w * 0.46, h * 0.08)
      ..lineTo(w * 0.48, h * 0.02)
      ..lineTo(w * 0.48, h * 0.19)
      ..lineTo(-w * 0.46, h * 0.25)
      ..close();
    canvas.drawPath(creamBand, Paint()..color = const Color(0xFFFFFDF7));
    canvas.drawLine(
      Offset(-w * 0.46, h * 0.08),
      Offset(w * 0.48, h * 0.02),
      outlinePaint(width: 0.7, color: const Color(0xFFD4A373)),
    );
    canvas.drawLine(
      Offset(-w * 0.46, h * 0.25),
      Offset(w * 0.48, h * 0.19),
      outlinePaint(width: 0.7, color: const Color(0xFFD4A373)),
    );

    // 上縁のとろっとしたクリーム垂れ
    final frostingEdge = Path()
      ..moveTo(-w * 0.46, -h * 0.10)
      ..quadraticBezierTo(-w * 0.24, -h * 0.03, -w * 0.06, -h * 0.11)
      ..quadraticBezierTo(w * 0.18, -h * 0.06, w * 0.48, -h * 0.16)
      ..lineTo(w * 0.48, -h * 0.20)
      ..lineTo(-w * 0.46, -h * 0.14)
      ..close();
    canvas.drawPath(frostingEdge, Paint()..color = Colors.white);

    canvas.drawPath(frontPath, stroke);
    canvas.drawPath(topPath, stroke);
    canvas.restore();
  }

  static void _drawWhippedCreamSwirl(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stroke = outlinePaint(width: math.max(1.0, size * 0.046), color: softLine);
    final creamShader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[Colors.white, Color(0xFFFFFAF4), Color(0xFFEDE2D6)],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.5));
    final fill = Paint()..shader = creamShader;

    // 影
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, size * 0.34), width: size * 0.78, height: size * 0.16),
      Paint()..color = const Color(0xFF8C6D5B).withValues(alpha: 0.18),
    );

    // 3段のふんわりホイップ＋絞り筋
    for (final tier in <List<double>>[
      <double>[0, size * 0.22, size * 0.86, size * 0.32],
      <double>[0, size * 0.02, size * 0.66, size * 0.28],
      <double>[0, -size * 0.15, size * 0.42, size * 0.24],
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(tier[0], tier[1]),
        width: tier[2],
        height: tier[3],
      );
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, stroke);
      // 絞り筋の曲線
      final ridge = Path()
        ..moveTo(rect.left + rect.width * 0.25, rect.center.dy - rect.height * 0.3)
        ..quadraticBezierTo(rect.center.dx - rect.width * 0.05, rect.center.dy + rect.height * 0.1, rect.center.dx - rect.width * 0.12, rect.bottom - 1);
      canvas.drawPath(ridge, outlinePaint(width: 0.85, color: const Color(0xFFD5C4B4)));
    }

    // ツンとした美しい先端
    final tipPath = Path()
      ..moveTo(-size * 0.11, -size * 0.20)
      ..cubicTo(-size * 0.06, -size * 0.44, size * 0.10, -size * 0.48, size * 0.16, -size * 0.36)
      ..quadraticBezierTo(size * 0.08, -size * 0.26, size * 0.11, -size * 0.17)
      ..close();
    canvas.drawPath(tipPath, fill);
    canvas.drawPath(tipPath, stroke);

    // ハイライト
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-size * 0.18, size * 0.16), width: size * 0.14, height: size * 0.07),
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  static void _drawChocoMint(Canvas canvas, Offset center, double size) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stroke = outlinePaint(width: math.max(1.0, size * 0.044));

    // フレッシュなミントの葉3枚（葉脈付き）
    void drawLeaf(Offset pos, double angle, double rx, double ry) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(-rx, 0)
        ..cubicTo(-rx * 0.4, -ry * 1.45, rx * 0.4, -ry * 1.45, rx, 0)
        ..cubicTo(rx * 0.4, ry * 1.45, -rx * 0.4, ry * 1.45, -rx, 0)
        ..close();
      canvas.drawPath(
        leaf,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFA7F3D0), Color(0xFF34D399), Color(0xFF059669)],
          ).createShader(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2)),
      );
      canvas.drawPath(leaf, stroke);
      final vein = outlinePaint(width: 0.85, color: const Color(0xFF065F46));
      canvas.drawLine(Offset(-rx * 0.72, 0), Offset(rx * 0.72, 0), vein);
      canvas.drawLine(Offset(-rx * 0.2, 0), Offset(0, -ry * 0.55), vein);
      canvas.drawLine(Offset(rx * 0.15, 0), Offset(rx * 0.35, -ry * 0.45), vein);
      canvas.drawLine(Offset(-rx * 0.2, 0), Offset(0, ry * 0.55), vein);
      canvas.restore();
    }

    drawLeaf(Offset(-size * 0.12, -size * 0.26), 0.32, size * 0.21, size * 0.12);
    drawLeaf(Offset(-size * 0.22, -size * 0.06), -0.58, size * 0.26, size * 0.15);
    drawLeaf(Offset(-size * 0.04, -size * 0.04), -0.10, size * 0.22, size * 0.13);

    // つやつや濃厚チョコソースの優雅なジグザグ
    final chocoPath = Path()
      ..moveTo(-size * 0.06, size * 0.30)
      ..cubicTo(size * 0.10, -size * 0.22, size * 0.22, -size * 0.18, size * 0.08, size * 0.18)
      ..cubicTo(size * 0.24, -size * 0.08, size * 0.38, -size * 0.04, size * 0.24, size * 0.26)
      ..cubicTo(size * 0.34, size * 0.34, size * 0.44, size * 0.24, size * 0.42, size * 0.12);

    // チョコ影
    canvas.drawPath(
      chocoPath.shift(const Offset(0, 1.5)),
      Paint()
        ..color = const Color(0xFF3E1F14).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.2, size * 0.16)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // チョコ本体
    canvas.drawPath(
      chocoPath,
      Paint()
        ..color = const Color(0xFF5B311E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.0, size * 0.15)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // チョコツヤハイライト
    canvas.drawPath(
      chocoPath.shift(const Offset(-0.6, -0.7)),
      Paint()
        ..color = const Color(0xFFA47551).withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, size * 0.042)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  /// 画面イメージ準拠の超リッチ完成スイーツイラスト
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
    final stroke = outlinePaint(width: math.max(1.1, size * 0.036));

    // 底影
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, size * 0.49), width: size * 0.56, height: size * 0.12),
      Paint()..color = const Color(0xFF64748B).withValues(alpha: 0.25),
    );

    // エレガントなパフェグラス
    final glassPath = Path()
      ..moveTo(-size * 0.35, -size * 0.12)
      ..lineTo(size * 0.35, -size * 0.12)
      ..cubicTo(size * 0.32, size * 0.18, size * 0.16, size * 0.28, size * 0.07, size * 0.31)
      ..lineTo(size * 0.07, size * 0.40)
      ..quadraticBezierTo(size * 0.24, size * 0.43, size * 0.24, size * 0.48)
      ..lineTo(-size * 0.24, size * 0.48)
      ..quadraticBezierTo(-size * 0.24, size * 0.43, -size * 0.07, size * 0.40)
      ..lineTo(-size * 0.07, size * 0.31)
      ..cubicTo(-size * 0.16, size * 0.28, -size * 0.32, size * 0.18, -size * 0.35, -size * 0.12)
      ..close();

    // 層状パフェ中身
    canvas.save();
    canvas.clipPath(glassPath);
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, -size * 0.14, size * 0.8, size * 0.65),
      Paint()..color = const Color(0xFFE0F2FE),
    );
    // クリーム層
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, -size * 0.12, size * 0.8, size * 0.14),
      Paint()..color = const Color(0xFFFFFDF7),
    );
    // 苺ソース層
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, size * 0.02, size * 0.8, size * 0.12),
      Paint()..color = const Color(0xFFFB7185),
    );
    // カスタード＆スポンジ層
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, size * 0.14, size * 0.8, size * 0.10),
      Paint()..color = const Color(0xFFFEF08A),
    );
    // 底ベリーソース
    canvas.drawRect(
      Rect.fromLTWH(-size * 0.4, size * 0.24, size * 0.8, size * 0.10),
      Paint()..color = const Color(0xFFF43F5E),
    );
    // ガラスのリブ縦光沢
    canvas.drawLine(
      Offset(-size * 0.20, -size * 0.06),
      Offset(-size * 0.13, size * 0.22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = math.max(1.5, size * 0.045)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(size * 0.18, -size * 0.04),
      Offset(size * 0.12, size * 0.20),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = math.max(1.0, size * 0.028)
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // ガラス縁＆本体輪郭
    canvas.drawPath(glassPath, stroke);
    canvas.drawLine(
      Offset(-size * 0.35, -size * 0.12),
      Offset(size * 0.35, -size * 0.12),
      outlinePaint(width: math.max(1.3, size * 0.04), color: const Color(0xFF94A3B8)),
    );

    // こんもりホイップ＆たっぷり苺
    _drawWhippedCreamSwirl(canvas, Offset(0, -size * 0.22), size * 0.56);
    drawStrawberry(canvas, Offset(-size * 0.23, -size * 0.20), size * 0.27, tilt: -0.38, detailed: false);
    drawStrawberry(canvas, Offset(size * 0.23, -size * 0.20), size * 0.27, tilt: 0.38, detailed: false);
    drawStrawberry(canvas, Offset(-size * 0.09, -size * 0.26), size * 0.24, tilt: -0.15, detailed: false);
    drawStrawberry(canvas, Offset(size * 0.09, -size * 0.26), size * 0.24, tilt: 0.15, detailed: false);
    drawStrawberry(canvas, Offset(0, -size * 0.38), size * 0.30, detailed: false);

    if (royal) {
      drawCrown(canvas, Offset(0, -size * 0.58), size * 0.34);
      drawSparkle(canvas, Offset(-size * 0.42, -size * 0.34), size * 0.12, glow: true);
      drawSparkle(canvas, Offset(size * 0.42, -size * 0.28), size * 0.10, glow: true);
    }
  }

  static void _drawShortcake(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.1, size * 0.036));

    // 白い磁器皿（立体リム付き）
    final plate = Rect.fromCenter(center: Offset(0, size * 0.28), width: size * 0.96, height: size * 0.34);
    canvas.drawOval(plate.shift(const Offset(0, 2)), Paint()..color = const Color(0xFF8C6D5B).withValues(alpha: 0.18));
    canvas.drawOval(
      plate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Colors.white, Color(0xFFE2E8F0)],
        ).createShader(plate),
    );
    canvas.drawOval(plate, stroke);
    canvas.drawOval(plate.deflate(size * 0.08), outlinePaint(width: 0.8, color: const Color(0xFFCBD5E1)));

    // 立体V字カットのスポンジケーキ
    final leftSide = Path()
      ..moveTo(-size * 0.36, -size * 0.12)
      ..lineTo(0, 0)
      ..lineTo(0, size * 0.30)
      ..lineTo(-size * 0.36, size * 0.16)
      ..close();
    final rightSide = Path()
      ..moveTo(0, 0)
      ..lineTo(size * 0.36, -size * 0.12)
      ..lineTo(size * 0.36, size * 0.16)
      ..lineTo(0, size * 0.30)
      ..close();

    canvas.drawPath(leftSide, Paint()..color = const Color(0xFFFDE68A));
    canvas.drawPath(rightSide, Paint()..color = const Color(0xFFFCD34D));

    // 中のクリーム＆苺サンド層（左右側面）
    final leftCream = Path()
      ..moveTo(-size * 0.36, size * 0.01)
      ..lineTo(0, size * 0.13)
      ..lineTo(0, size * 0.21)
      ..lineTo(-size * 0.36, size * 0.09)
      ..close();
    final rightCream = Path()
      ..moveTo(0, size * 0.13)
      ..lineTo(size * 0.36, size * 0.01)
      ..lineTo(size * 0.36, size * 0.09)
      ..lineTo(0, size * 0.21)
      ..close();
    canvas.drawPath(leftCream, Paint()..color = Colors.white);
    canvas.drawPath(rightCream, Paint()..color = const Color(0xFFFFF7ED));
    canvas.drawCircle(Offset(-size * 0.18, size * 0.11), size * 0.045, Paint()..color = CafePalette.strawberryRed);
    canvas.drawCircle(Offset(size * 0.18, size * 0.11), size * 0.045, Paint()..color = CafePalette.strawberryRed);

    canvas.drawPath(leftSide, stroke);
    canvas.drawPath(rightSide, stroke);

    // 上面とろ〜り生クリーム
    final topCream = Path()
      ..moveTo(-size * 0.38, -size * 0.12)
      ..lineTo(0, -size * 0.28)
      ..lineTo(size * 0.38, -size * 0.12)
      ..quadraticBezierTo(size * 0.24, -size * 0.02, size * 0.14, -size * 0.07)
      ..quadraticBezierTo(0, size * 0.04, -size * 0.14, -size * 0.07)
      ..quadraticBezierTo(-size * 0.24, -size * 0.02, -size * 0.38, -size * 0.12)
      ..close();
    canvas.drawPath(topCream, Paint()..color = Colors.white);
    canvas.drawPath(topCream, stroke);

    // 頂上のホイップ＋真っ赤な苺＋小さなミント葉
    _drawWhippedCreamSwirl(canvas, Offset(0, -size * 0.22), size * 0.30);
    drawStrawberry(canvas, Offset(0, -size * 0.34), size * 0.32, tilt: 0.14, detailed: false);
  }

  static void _drawCrepe(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.1, size * 0.036));

    // クレープ生地（こんがりパステルイエロー）
    final dough = Path()
      ..moveTo(-size * 0.34, -size * 0.32)
      ..quadraticBezierTo(-size * 0.04, -size * 0.46, size * 0.38, -size * 0.14)
      ..lineTo(-size * 0.22, size * 0.44)
      ..close();
    canvas.drawPath(
      dough,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFEF3C7), Color(0xFFFDE68A), Color(0xFFF5C469)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.5)),
    );
    canvas.drawPath(dough, stroke);

    // 中から溢れるホイップ＆苺＆ミント
    _drawWhippedCreamSwirl(canvas, Offset(size * 0.04, -size * 0.14), size * 0.44);
    drawStrawberry(canvas, Offset(-size * 0.04, -size * 0.26), size * 0.26, tilt: -0.22, detailed: false);
    drawStrawberry(canvas, Offset(size * 0.20, -size * 0.14), size * 0.26, tilt: 0.28, detailed: false);

    // ピンク水玉包み紙
    final wrap = Path()
      ..moveTo(-size * 0.34, -size * 0.02)
      ..lineTo(size * 0.28, size * 0.10)
      ..lineTo(-size * 0.24, size * 0.46)
      ..close();
    canvas.drawPath(
      wrap,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFBCFE8), Color(0xFFF472B6)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.5)),
    );
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(-size * 0.17, size * 0.12), size * 0.04, dot);
    canvas.drawCircle(Offset(-size * 0.02, size * 0.18), size * 0.04, dot);
    canvas.drawCircle(Offset(-size * 0.18, size * 0.28), size * 0.036, dot);
    canvas.drawCircle(Offset(size * 0.10, size * 0.17), size * 0.034, dot);
    canvas.drawPath(wrap, stroke);
  }

  static void _drawMintSundae(Canvas canvas, double size) {
    final stroke = outlinePaint(width: math.max(1.1, size * 0.036));
    final bowl = Path()
      ..moveTo(-size * 0.38, size * 0.02)
      ..quadraticBezierTo(-size * 0.30, size * 0.40, 0, size * 0.42)
      ..quadraticBezierTo(size * 0.30, size * 0.40, size * 0.38, size * 0.02)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFE0F2FE), Color(0xFF99F6E4)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: size * 0.45)),
    );
    canvas.drawPath(bowl, stroke);

    // ミントアイス玉（立体グラデ＋チョコチップ）
    canvas.drawCircle(
      Offset(0, -size * 0.08),
      size * 0.30,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: <Color>[Color(0xFFCCFBF1), CafePalette.chocoMint, Color(0xFF2DD4BF)],
        ).createShader(Rect.fromCircle(center: Offset(0, -size * 0.08), radius: size * 0.30)),
    );
    canvas.drawCircle(Offset(0, -size * 0.08), size * 0.30, stroke);
    final chip = Paint()..color = const Color(0xFF5D3422);
    canvas.drawCircle(Offset(-size * 0.11, -size * 0.12), size * 0.04, chip);
    canvas.drawCircle(Offset(size * 0.11, -size * 0.05), size * 0.04, chip);
    canvas.drawCircle(Offset(-size * 0.02, 0.02), size * 0.035, chip);

    _drawWhippedCreamSwirl(canvas, Offset(0, -size * 0.28), size * 0.36);
    drawStrawberry(canvas, Offset(size * 0.16, -size * 0.30), size * 0.24, tilt: 0.25, detailed: false);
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
      final scale = 1.0 + math.sin(pulse * 10.0) * 0.05;
      canvas.save();
      canvas.translate(baseCenter.dx, baseCenter.dy - 14);
      canvas.scale(scale);
      canvas.drawCircle(
        Offset.zero,
        36,
        softBlurPaint(CafePalette.hudGoldLight.withValues(alpha: 0.65), 10),
      );
      drawFinishedSweet(canvas, targetStyle, Offset.zero, 60, isFeverSpecial: isFever);
      drawSparkle(canvas, const Offset(-28, -18), 7.5, rotation: pulse, glow: true);
      drawSparkle(canvas, const Offset(29, -10), 6.5, rotation: -pulse, glow: true);
      drawSparkle(canvas, const Offset(18, 14), 5.5, rotation: pulse * 1.4);
      canvas.restore();
      return;
    }

    final plateRect = Rect.fromCenter(center: baseCenter.translate(0, 6), width: 68, height: 18);
    canvas.drawOval(plateRect.shift(const Offset(0, 2)), Paint()..color = const Color(0xFF64748B).withValues(alpha: 0.22));
    canvas.drawOval(plateRect, Paint()..color = Colors.white);
    canvas.drawOval(plateRect, outlinePaint(width: 1.5));

    for (int i = 0; i < steps.length; i++) {
      final layerY = baseCenter.dy - i * 13.0 - 4.0;
      drawIngredientIcon(canvas, steps[i], Offset(baseCenter.dx, layerY), 33.0);
    }
  }
}
