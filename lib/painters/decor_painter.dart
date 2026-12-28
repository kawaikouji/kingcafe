import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../models/game_models.dart';
import '../models/shop_catalog.dart';
import 'draw_helpers.dart';

/// 壁紙テーマの配色セット
class CafeThemeColors {
  const CafeThemeColors({
    required this.wallTop,
    required this.wallMid,
    required this.wallBottom,
    required this.stripe,
    required this.wainscotTop,
    required this.wainscotBottom,
    required this.cabinetTop,
    required this.cabinetBottom,
    required this.drawerFill,
    required this.counterEdgeTop,
    required this.counterEdgeBottom,
    required this.isNightStarry,
    required this.isRoyalGold,
  });

  final Color wallTop;
  final Color wallMid;
  final Color wallBottom;
  final Color stripe;
  final Color wainscotTop;
  final Color wainscotBottom;
  final Color cabinetTop;
  final Color cabinetBottom;
  final Color drawerFill;
  final Color counterEdgeTop;
  final Color counterEdgeBottom;
  final bool isNightStarry;
  final bool isRoyalGold;
}

/// 100種ショップアイテム（カフェ内装30・キッチン小物40・アバター30）のリアルタイム描画ロジック
abstract final class CafeDecorPainter {
  static const CafeThemeColors defaultTheme = CafeThemeColors(
    wallTop: Color(0xFFFFF6EB),
    wallMid: Color(0xFFFFF0EC),
    wallBottom: Color(0xFFFCE8EC),
    stripe: Color(0xFFFADCE4),
    wainscotTop: Color(0xFFFBD1DC),
    wainscotBottom: Color(0xFFF7B9CA),
    cabinetTop: Color(0xFFF9B8C9),
    cabinetBottom: Color(0xFFF29AB3),
    drawerFill: Color(0xFFFAC2D1),
    counterEdgeTop: Color(0xFFF6B2C3),
    counterEdgeBottom: Color(0xFFE58AA4),
    isNightStarry: false,
    isRoyalGold: false,
  );

  /// 10. 壁紙＆内装テーマ（10種＋デフォルト）
  static CafeThemeColors themeColorsFor(ShopItem? item) {
    if (item == null) return defaultTheme;
    switch (item.variantIndex) {
      case 0: // バニラミルクベーカリー
        return const CafeThemeColors(
          wallTop: Color(0xFFFFFBEB),
          wallMid: Color(0xFFFEF3C7),
          wallBottom: Color(0xFFFDE68A),
          stripe: Color(0xFFFCE2A6),
          wainscotTop: Color(0xFFF3D5B5),
          wainscotBottom: Color(0xFFE2B88C),
          cabinetTop: Color(0xFFE8C39E),
          cabinetBottom: Color(0xFFD5A576),
          drawerFill: Color(0xFFF0D0B0),
          counterEdgeTop: Color(0xFFE2B486),
          counterEdgeBottom: Color(0xFFC58D5B),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 1: // チョコミントパーラー
        return const CafeThemeColors(
          wallTop: Color(0xFFECFDF5),
          wallMid: Color(0xFFCCFBF1),
          wallBottom: Color(0xFF99F6E4),
          stripe: Color(0xFF99F6E4),
          wainscotTop: Color(0xFF7DD3C0),
          wainscotBottom: Color(0xFF56B8A5),
          cabinetTop: Color(0xFF99F6E4),
          cabinetBottom: Color(0xFF5EEAD4),
          drawerFill: Color(0xFFB8FAF0),
          counterEdgeTop: Color(0xFF8D5B4C),
          counterEdgeBottom: Color(0xFF6B3E31),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 2: // ハニーレモンテラス
        return const CafeThemeColors(
          wallTop: Color(0xFFFFFDE7),
          wallMid: Color(0xFFFEF9C3),
          wallBottom: Color(0xFFFEF08A),
          stripe: Color(0xFFFDE68A),
          wainscotTop: Color(0xFFFDE047),
          wainscotBottom: Color(0xFFFACC15),
          cabinetTop: Color(0xFFFDE68A),
          cabinetBottom: Color(0xFFFBBF24),
          drawerFill: Color(0xFFFEF08A),
          counterEdgeTop: Color(0xFFFBBF24),
          counterEdgeBottom: Color(0xFFD97706),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 3: // ラベンダーティーサロン
        return const CafeThemeColors(
          wallTop: Color(0xFFFAF5FF),
          wallMid: Color(0xFFF3E8FF),
          wallBottom: Color(0xFFE9D5FF),
          stripe: Color(0xFFE2C8FE),
          wainscotTop: Color(0xFFD8B4FE),
          wainscotBottom: Color(0xFFC084FC),
          cabinetTop: Color(0xFFD8B4FE),
          cabinetBottom: Color(0xFFC084FC),
          drawerFill: Color(0xFFE9D5FF),
          counterEdgeTop: Color(0xFFC084FC),
          counterEdgeBottom: Color(0xFF9333EA),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 4: // あおぞらクラウドカフェ
        return const CafeThemeColors(
          wallTop: Color(0xFFF0F9FF),
          wallMid: Color(0xFFE0F2FE),
          wallBottom: Color(0xFFBAE6FD),
          stripe: Color(0xFFBAE6FD),
          wainscotTop: Color(0xFF93C5FD),
          wainscotBottom: Color(0xFF60A5FA),
          cabinetTop: Color(0xFFBAE6FD),
          cabinetBottom: Color(0xFF7DD3FC),
          drawerFill: Color(0xFFD6EEFF),
          counterEdgeTop: Color(0xFF7DD3FC),
          counterEdgeBottom: Color(0xFF38BDF8),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 5: // クラシックショコラトリー
        return const CafeThemeColors(
          wallTop: Color(0xFFFDF6F0),
          wallMid: Color(0xFFF5E6DA),
          wallBottom: Color(0xFFE8D0BE),
          stripe: Color(0xFFE5C8B3),
          wainscotTop: Color(0xFFC39268),
          wainscotBottom: Color(0xFF9E6E47),
          cabinetTop: Color(0xFFB07D56),
          cabinetBottom: Color(0xFF8B5A3C),
          drawerFill: Color(0xFFC89872),
          counterEdgeTop: Color(0xFF8D5B4C),
          counterEdgeBottom: Color(0xFF5D3422),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 6: // 京都まっちゃ甘味処
        return const CafeThemeColors(
          wallTop: Color(0xFFF7FEE7),
          wallMid: Color(0xFFECFCCB),
          wallBottom: Color(0xFFD9F99D),
          stripe: Color(0xFFD9F99D),
          wainscotTop: Color(0xFF86EFAC),
          wainscotBottom: Color(0xFF4ADE80),
          cabinetTop: Color(0xFFA7F3D0),
          cabinetBottom: Color(0xFF6EE7B7),
          drawerFill: Color(0xFFC7F9DF),
          counterEdgeTop: Color(0xFF4ADE80),
          counterEdgeBottom: Color(0xFF15803D),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 7: // 夕焼けピーチパティスリー
        return const CafeThemeColors(
          wallTop: Color(0xFFFFF7ED),
          wallMid: Color(0xFFFFEDD5),
          wallBottom: Color(0xFFFED7AA),
          stripe: Color(0xFFFECACA),
          wainscotTop: Color(0xFFFDBA74),
          wainscotBottom: Color(0xFFFB923C),
          cabinetTop: Color(0xFFFDBA74),
          cabinetBottom: Color(0xFFF97316),
          drawerFill: Color(0xFFFED7AA),
          counterEdgeTop: Color(0xFFFB923C),
          counterEdgeBottom: Color(0xFFEA580C),
          isNightStarry: false,
          isRoyalGold: false,
        );
      case 8: // 星空ミッドナイトカフェ
        return const CafeThemeColors(
          wallTop: Color(0xFF1E293B),
          wallMid: Color(0xFF312E81),
          wallBottom: Color(0xFF3730A3),
          stripe: Color(0xFF4338CA),
          wainscotTop: Color(0xFF334155),
          wainscotBottom: Color(0xFF1E293B),
          cabinetTop: Color(0xFF3B4D70),
          cabinetBottom: Color(0xFF1E293B),
          drawerFill: Color(0xFF475569),
          counterEdgeTop: Color(0xFFFBBF24),
          counterEdgeBottom: Color(0xFFB45309),
          isNightStarry: true,
          isRoyalGold: false,
        );
      default: // 9: いちご王さまロイヤル宮殿
        return const CafeThemeColors(
          wallTop: Color(0xFFFFF5F7),
          wallMid: Color(0xFFFFE4EC),
          wallBottom: Color(0xFFFBCFE8),
          stripe: Color(0xFFFDE68A),
          wainscotTop: Color(0xFFF472B6),
          wainscotBottom: Color(0xFFE11D48),
          cabinetTop: Color(0xFFFB7185),
          cabinetBottom: Color(0xFFE11D48),
          drawerFill: Color(0xFFFDA4AF),
          counterEdgeTop: Color(0xFFFDE047),
          counterEdgeBottom: Color(0xFFD97706),
          isNightStarry: false,
          isRoyalGold: true,
        );
    }
  }

  /// 8. 窓辺のインテリア（左端 x: 15, y: 240）10種
  static void paintWindowDecor(Canvas canvas, ShopItem item) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.2);
    // 共通の小さな鉢／台座
    final pot = Path()
      ..moveTo(3, 242)
      ..lineTo(27, 242)
      ..lineTo(24, 260)
      ..lineTo(6, 260)
      ..close();

    switch (item.variantIndex) {
      case 0: // とれたて苺の鉢植え
        canvas.drawPath(pot, Paint()..color = const Color(0xFFFEE2E2));
        canvas.drawPath(pot, stroke);
        for (final dx in <double>[-7, 0, 7]) {
          canvas.drawOval(Rect.fromCenter(center: Offset(15 + dx, 232), width: 11, height: 14), Paint()..color = CafePalette.leafGreen);
          canvas.drawOval(Rect.fromCenter(center: Offset(15 + dx, 232), width: 11, height: 14), stroke);
        }
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(9, 238), 11, detailed: false);
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(21, 236), 11, detailed: false);

      case 1: // ピンクのバラ花瓶
        canvas.drawOval(const Rect.fromLTWH(7, 238, 16, 22), Paint()..color = const Color(0xFFE0F2FE));
        canvas.drawOval(const Rect.fromLTWH(7, 238, 16, 22), stroke);
        canvas.drawLine(const Offset(15, 238), const Offset(15, 222), CafeDrawHelpers.outlinePaint(width: 2.0, color: CafePalette.leafGreenDark));
        canvas.drawCircle(const Offset(15, 220), 8, Paint()..color = item.primaryColor);
        canvas.drawCircle(const Offset(15, 220), 8, stroke);
        canvas.drawCircle(const Offset(15, 220), 4, CafeDrawHelpers.outlinePaint(width: 1.0, color: Colors.white));

      case 2: // 花咲きミニサボテン
        canvas.drawPath(pot, Paint()..color = const Color(0xFFD9A679));
        canvas.drawPath(pot, stroke);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 218, 14, 26), const Radius.circular(7)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 218, 14, 26), const Radius.circular(7)), stroke);
        canvas.drawCircle(const Offset(15, 216), 4.5, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(15, 216), 4.5, stroke);

      case 3: // ラベンダーアロマ鉢
        canvas.drawPath(pot, Paint()..color = const Color(0xFFF3E8FF));
        canvas.drawPath(pot, stroke);
        for (final dx in <double>[-6, 0, 6]) {
          canvas.drawLine(Offset(15 + dx * 0.5, 242), Offset(15 + dx, 218), CafeDrawHelpers.outlinePaint(width: 1.6, color: CafePalette.leafGreenDark));
          for (double sy = 218; sy <= 230; sy += 4) {
            canvas.drawCircle(Offset(15 + dx, sy), 2.8, Paint()..color = item.primaryColor);
          }
        }

      case 4: // ひまわり元気ポット
        canvas.drawPath(pot, Paint()..color = const Color(0xFFFEF3C7));
        canvas.drawPath(pot, stroke);
        canvas.drawLine(const Offset(15, 242), const Offset(15, 222), CafeDrawHelpers.outlinePaint(width: 2.2, color: CafePalette.leafGreenDark));
        for (int k = 0; k < 8; k++) {
          final a = k * math.pi / 4;
          canvas.drawCircle(Offset(15 + math.cos(a) * 7, 220 + math.sin(a) * 7), 3.6, Paint()..color = item.primaryColor);
        }
        canvas.drawCircle(const Offset(15, 220), 5.2, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(15, 220), 5.2, stroke);

      case 5: // ミニテディベア置物
        canvas.drawCircle(const Offset(9, 224), 4.5, Paint()..color = item.primaryColor);
        canvas.drawCircle(const Offset(21, 224), 4.5, Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(7, 238, 16, 22), Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(7, 238, 16, 22), stroke);
        canvas.drawCircle(const Offset(15, 231), 9.5, Paint()..color = item.primaryColor);
        canvas.drawCircle(const Offset(15, 231), 9.5, stroke);
        canvas.drawCircle(const Offset(12, 230), 1.4, Paint()..color = CafeDrawHelpers.warmLine);
        canvas.drawCircle(const Offset(18, 230), 1.4, Paint()..color = CafeDrawHelpers.warmLine);
        canvas.drawOval(const Rect.fromLTWH(11, 239, 8, 4), Paint()..color = item.accentColor);

      case 6: // しあわせ青い鳥かご
        final cage = RRect.fromRectAndCorners(
          const Rect.fromLTWH(4, 218, 22, 42),
          topLeft: const Radius.circular(11),
          topRight: const Radius.circular(11),
        );
        canvas.drawRRect(cage, Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.7));
        canvas.drawCircle(const Offset(15, 244), 6.0, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(15, 244), 6.0, stroke);
        canvas.drawRRect(cage, CafeDrawHelpers.outlinePaint(width: 1.6, color: item.primaryColor));
        canvas.drawLine(const Offset(11, 219), const Offset(11, 260), CafeDrawHelpers.outlinePaint(width: 1.0, color: item.primaryColor));
        canvas.drawLine(const Offset(19, 219), const Offset(19, 260), CafeDrawHelpers.outlinePaint(width: 1.0, color: item.primaryColor));

      case 7: // キラキラ金魚鉢
        canvas.drawCircle(const Offset(15, 245), 14, Paint()..color = item.primaryColor.withValues(alpha: 0.78));
        canvas.drawOval(const Rect.fromLTWH(10, 243, 9, 5), Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(15, 245), 14, stroke);
        canvas.drawOval(const Rect.fromLTWH(8, 235, 6, 3), Paint()..color = Colors.white.withValues(alpha: 0.75));

      case 8: // 桜の盆栽ポット
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 248, 24, 12), const Radius.circular(3)), Paint()..color = const Color(0xFF475569));
        canvas.drawLine(const Offset(15, 248), const Offset(12, 230), CafeDrawHelpers.outlinePaint(width: 3.5, color: item.accentColor));
        for (final pt in const <Offset>[Offset(10, 226), Offset(18, 224), Offset(15, 218), Offset(22, 232)]) {
          canvas.drawCircle(pt, 7.5, Paint()..color = item.primaryColor);
          canvas.drawCircle(pt, 7.5, CafeDrawHelpers.outlinePaint(width: 1.0, color: const Color(0xFFF472B6)));
        }

      default: // 9: 宝石ツリー＆スノードーム
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5, 250, 20, 10), const Radius.circular(3)), Paint()..color = CafePalette.hudGold);
        canvas.drawCircle(const Offset(15, 237), 14, Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.85));
        canvas.drawCircle(const Offset(15, 237), 14, CafeDrawHelpers.outlinePaint(width: 1.5, color: CafePalette.hudGold));
        CafeDrawHelpers.drawStar5(canvas, const Offset(15, 236), 7.5, fill: item.primaryColor);
        CafeDrawHelpers.drawSparkle(canvas, const Offset(9, 230), 3.0, color: Colors.white);
    }
  }

  /// 6. 左キッチン小物（x: 4..48, y: 288..322）10種
  static void paintLeftKitchenProp(Canvas canvas, ShopItem item) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.2);
    switch (item.variantIndex) {
      case 0: // 苺ジャム瓶
        final jar = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 293, 28, 26), const Radius.circular(6));
        canvas.drawRRect(jar, Paint()..color = item.primaryColor);
        canvas.drawRRect(jar, stroke);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(6, 288, 32, 7), const Radius.circular(3)), Paint()..color = item.accentColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(6, 288, 32, 7), const Radius.circular(3)), stroke);
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(22, 306), 12, detailed: false);

      case 1: // はちみつポット
        canvas.drawOval(const Rect.fromLTWH(6, 294, 30, 25), Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(6, 294, 30, 25), stroke);
        canvas.drawOval(const Rect.fromLTWH(10, 291, 22, 7), Paint()..color = item.accentColor);
        canvas.drawLine(const Offset(24, 294), const Offset(36, 284), CafeDrawHelpers.outlinePaint(width: 2.2, color: const Color(0xFF92400E)));

      case 2: // マカロンガラスジャー
        final jar = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 290, 28, 30), const Radius.circular(7));
        canvas.drawRRect(jar, Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.72));
        canvas.drawOval(const Rect.fromLTWH(12, 310, 20, 7), Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(12, 303, 20, 7), Paint()..color = item.accentColor);
        canvas.drawOval(const Rect.fromLTWH(12, 296, 20, 7), Paint()..color = const Color(0xFFFEF08A));
        canvas.drawRRect(jar, stroke);

      case 3: // パステルケトル
        canvas.drawOval(const Rect.fromLTWH(6, 296, 30, 23), Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(6, 296, 30, 23), stroke);
        canvas.drawArc(const Rect.fromLTWH(10, 284, 22, 18), math.pi, math.pi, false, CafeDrawHelpers.outlinePaint(width: 2.2));
        canvas.drawLine(const Offset(34, 304), const Offset(44, 295), CafeDrawHelpers.outlinePaint(width: 3.0, color: item.primaryColor));

      case 4: // 陶器ティーポットセット
        canvas.drawCircle(const Offset(20, 307), 12, Paint()..color = item.primaryColor);
        canvas.drawCircle(const Offset(20, 307), 12, stroke);
        canvas.drawCircle(const Offset(20, 307), 4, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(20, 293), 3.5, Paint()..color = item.accentColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 309, 10, 9), const Radius.circular(3)), Paint()..color = Colors.white);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 309, 10, 9), const Radius.circular(3)), stroke);

      case 5: // フルーツバスケット苺盛り
        final basket = Path()
          ..moveTo(4, 306)
          ..lineTo(42, 306)
          ..lineTo(36, 320)
          ..lineTo(10, 320)
          ..close();
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(15, 300), 12, detailed: false);
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(23, 297), 13, detailed: false);
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(31, 300), 12, detailed: false);
        canvas.drawPath(basket, Paint()..color = item.primaryColor);
        canvas.drawPath(basket, stroke);

      case 6: // 2段カップケーキスタンド
        canvas.drawLine(const Offset(22, 292), const Offset(22, 319), CafeDrawHelpers.outlinePaint(width: 2.2, color: item.accentColor));
        canvas.drawLine(const Offset(8, 314), const Offset(36, 314), CafeDrawHelpers.outlinePaint(width: 2.4, color: item.accentColor));
        canvas.drawLine(const Offset(12, 302), const Offset(32, 302), CafeDrawHelpers.outlinePaint(width: 2.2, color: item.accentColor));
        for (final pt in const <Offset>[Offset(15, 310), Offset(29, 310), Offset(22, 298)]) {
          canvas.drawCircle(pt, 4.2, Paint()..color = item.primaryColor);
          canvas.drawCircle(pt.translate(0, -3), 1.8, Paint()..color = CafePalette.strawberryRed);
        }

      case 7: // エスプレッソマシン
        final body = RRect.fromRectAndRadius(const Rect.fromLTWH(6, 288, 32, 31), const Radius.circular(5));
        canvas.drawRRect(body, Paint()..color = item.primaryColor);
        canvas.drawRRect(body, stroke);
        canvas.drawRect(const Rect.fromLTWH(12, 302, 20, 14), Paint()..color = const Color(0xFF334155));
        canvas.drawCircle(const Offset(22, 295), 4, Paint()..color = Colors.white);
        canvas.drawRect(const Rect.fromLTWH(18, 309, 8, 7), Paint()..color = Colors.white);

      case 8: // 木製スパイスラック
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 290, 38, 29), const Radius.circular(3)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 290, 38, 29), const Radius.circular(3)), stroke);
        const cols = <Color>[Color(0xFFFEF08A), Color(0xFFFDA4AF), Color(0xFF4ADE80)];
        for (int i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromLTWH(8.0 + i * 11.0, 295, 8, 10), Paint()..color = cols[i]);
          canvas.drawRect(Rect.fromLTWH(8.0 + i * 11.0, 307, 8, 10), Paint()..color = cols[(i + 1) % 3]);
        }

      default: // 9: 苺チョコファウンテン
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 312, 28, 8), const Radius.circular(4)), Paint()..color = item.accentColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(11, 304, 22, 9), const Radius.circular(4)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 296, 16, 9), const Radius.circular(4)), Paint()..color = const Color(0xFFFB7185));
        canvas.drawCircle(const Offset(22, 292), 5, Paint()..color = item.primaryColor);
        CafeDrawHelpers.drawSparkle(canvas, const Offset(36, 294), 4.5, color: CafePalette.hudGoldLight);
    }
  }

  /// 7. 右キッチン小物（x: 312..356, y: 290..326）10種
  static void paintRightKitchenProp(Canvas canvas, ShopItem item) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.2);
    switch (item.variantIndex) {
      case 0: // いちごキッチンタイマー
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(336, 310), 26, detailed: false);
        canvas.drawCircle(const Offset(336, 312), 7, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(336, 312), 7, stroke);
        canvas.drawLine(const Offset(336, 312), const Offset(336, 307), stroke);
        canvas.drawLine(const Offset(336, 312), const Offset(340, 312), stroke);

      case 1: // 木製めん棒＆粉ふるい
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(316, 313, 36, 9), const Radius.circular(4)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(316, 313, 36, 9), const Radius.circular(4)), stroke);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(324, 297, 18, 14), const Radius.circular(3)), Paint()..color = const Color(0xFFE2E8F0));
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(324, 297, 18, 14), const Radius.circular(3)), stroke);

      case 2: // にくきゅう鍋つかみミトン
        final glove = RRect.fromRectAndRadius(const Rect.fromLTWH(322, 296, 24, 28), const Radius.circular(11));
        canvas.drawRRect(glove, Paint()..color = item.primaryColor);
        canvas.drawRRect(glove, stroke);
        canvas.drawOval(const Rect.fromLTWH(316, 307, 10, 8), Paint()..color = item.primaryColor);
        canvas.drawOval(const Rect.fromLTWH(316, 307, 10, 8), stroke);
        canvas.drawCircle(const Offset(334, 312), 4.5, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(329, 305), 2.0, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(334, 303), 2.0, Paint()..color = item.accentColor);
        canvas.drawCircle(const Offset(339, 305), 2.0, Paint()..color = item.accentColor);

      case 3: // レトロキッチンスケール
        canvas.drawLine(const Offset(322, 298), const Offset(350, 298), CafeDrawHelpers.outlinePaint(width: 2.5, color: const Color(0xFF94A3B8)));
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(322, 302, 28, 22), const Radius.circular(6)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(322, 302, 28, 22), const Radius.circular(6)), stroke);
        canvas.drawCircle(const Offset(336, 313), 7.5, Paint()..color = Colors.white);
        canvas.drawLine(const Offset(336, 313), const Offset(341, 309), CafeDrawHelpers.outlinePaint(width: 1.5, color: CafePalette.strawberryRed));

      case 4: // ミルクピッチャー
        final body = RRect.fromRectAndRadius(const Rect.fromLTWH(324, 296, 22, 27), const Radius.circular(6));
        canvas.drawRRect(body, Paint()..color = item.primaryColor);
        canvas.drawCircle(const Offset(330, 308), 3.5, Paint()..color = const Color(0xFF334155));
        canvas.drawCircle(const Offset(340, 315), 4.0, Paint()..color = const Color(0xFF334155));
        canvas.drawRRect(body, stroke);
        canvas.drawArc(const Rect.fromLTWH(343, 302, 10, 14), -math.pi / 2, math.pi, false, CafeDrawHelpers.outlinePaint(width: 2.0));

      case 5: // パステルスタンドミキサー
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(318, 319, 34, 6), const Radius.circular(3)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(338, 294, 12, 26), const Radius.circular(4)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(320, 294, 28, 11), const Radius.circular(5)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(320, 294, 28, 11), const Radius.circular(5)), stroke);
        canvas.drawOval(const Rect.fromLTWH(320, 308, 18, 12), Paint()..color = item.accentColor);
        canvas.drawOval(const Rect.fromLTWH(320, 308, 18, 12), stroke);

      case 6: // 焼きたてワッフルメーカー
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(318, 306, 34, 17), const Radius.circular(6)), Paint()..color = item.primaryColor);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(318, 306, 34, 17), const Radius.circular(6)), stroke);
        CafeDrawHelpers.drawHeart(canvas, const Offset(335, 314), 7, fill: item.accentColor);

      case 7: // 銅製ボウル＆黄金泡立て器
        final bowl = Path()
          ..moveTo(316, 304)
          ..quadraticBezierTo(318, 326, 336, 326)
          ..quadraticBezierTo(354, 326, 356, 304)
          ..close();
        canvas.drawPath(bowl, Paint()..color = item.primaryColor);
        canvas.drawPath(bowl, stroke);
        canvas.drawLine(const Offset(338, 308), const Offset(350, 288), CafeDrawHelpers.outlinePaint(width: 2.4, color: item.accentColor));

      case 8: // 王さまレシピ本スタンド
        final book = Path()
          ..moveTo(318, 297)
          ..lineTo(335, 300)
          ..lineTo(352, 297)
          ..lineTo(352, 322)
          ..lineTo(335, 325)
          ..lineTo(318, 322)
          ..close();
        canvas.drawPath(book, Paint()..color = const Color(0xFFFFFBEB));
        canvas.drawPath(book, CafeDrawHelpers.outlinePaint(width: 1.6, color: item.primaryColor));
        canvas.drawLine(const Offset(335, 300), const Offset(335, 325), stroke);
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(327, 310), 10, detailed: false);

      default: // 9: 黄金ジェラートマシン
        final body = RRect.fromRectAndRadius(const Rect.fromLTWH(320, 290, 32, 34), const Radius.circular(6));
        canvas.drawRRect(body, Paint()..color = item.primaryColor);
        canvas.drawRRect(body, stroke);
        canvas.drawRect(const Rect.fromLTWH(325, 305, 22, 14), Paint()..color = const Color(0xFFFFFBEB));
        CafeDrawHelpers.drawStrawberry(canvas, const Offset(336, 313), 12, detailed: false);
        CafeDrawHelpers.drawCrown(canvas, const Offset(336, 286), 16);
    }
  }

  /// 5. テーブルクロス（10種）
  static void paintCustomTablecloth(
    Canvas canvas,
    Path path,
    Rect bounds,
    ShopItem item,
    bool isLeft,
  ) {
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            item.primaryColor,
            Color.lerp(item.primaryColor, item.accentColor, 0.22) ?? item.primaryColor,
          ],
        ).createShader(bounds),
    );

    switch (item.variantIndex) {
      case 1: // 赤白ギンガムチェック
        final check = Paint()..color = item.accentColor.withValues(alpha: 0.35);
        for (double x = bounds.left; x < bounds.right; x += 16) {
          canvas.drawRect(Rect.fromLTWH(x, bounds.top, 8, bounds.height), check);
        }
        for (double y = bounds.top; y < bounds.bottom; y += 16) {
          canvas.drawRect(Rect.fromLTWH(bounds.left, y, bounds.width, 8), check);
        }
      case 2: // ミントストライプ
        final stripe = Paint()..color = Colors.white.withValues(alpha: 0.52);
        for (double x = bounds.left; x < bounds.right; x += 14) {
          canvas.drawRect(Rect.fromLTWH(x, bounds.top, 6, bounds.height), stripe);
        }
      case 8: // ミッドナイト星空クロス
      case 9: // ロイヤルベルベット金刺繍
        for (double y = bounds.top + 10; y < bounds.bottom - 14; y += 16) {
          for (double x = bounds.left + 12; x < bounds.right; x += 22) {
            CafeDrawHelpers.drawSparkle(canvas, Offset(x, y), 3.6, color: item.accentColor);
          }
        }
        canvas.drawRect(
          Rect.fromLTWH(bounds.left, bounds.bottom - 6, bounds.width, 4),
          Paint()..color = item.accentColor,
        );
      default: // 水玉・小花・レースドット
        final dot = Paint()..color = Colors.white.withValues(alpha: 0.72);
        for (int row = 0; row < 4; row++) {
          final y = bounds.top + 8 + row * 13.5;
          for (double x = bounds.left + 8; x < bounds.right; x += 18) {
            final shift = row.isOdd ? 8.0 : 0.0;
            canvas.drawCircle(Offset(x + shift, y), 2.2 + row * 0.4, dot);
          }
        }
    }

    // 縁の可愛いアクセント（苺 or 星 or 花）
    for (double x = bounds.left + 15; x < bounds.right - 6; x += 26) {
      if (item.variantIndex == 8) {
        CafeDrawHelpers.drawStar5(canvas, Offset(x, bounds.bottom - 9), 5.5, fill: item.accentColor);
      } else {
        CafeDrawHelpers.drawStrawberry(
          canvas,
          Offset(x, bounds.bottom - 9),
          12.5,
          tilt: isLeft ? -0.15 : 0.15,
          detailed: false,
        );
      }
    }
    canvas.restore();
    canvas.drawPath(path, CafeDrawHelpers.outlinePaint(width: 1.5, color: item.accentColor));
  }

  /// 4. カスタム盛り付けトレイ（10種）
  static void paintCustomTray(Canvas canvas, ShopItem item) {
    final shadowPath = Path()
      ..moveTo(123, 386)
      ..lineTo(237, 386)
      ..lineTo(255, 429)
      ..lineTo(105, 429)
      ..close();
    canvas.drawPath(
      shadowPath,
      CafeDrawHelpers.softBlurPaint(CafePalette.outlineBrown.withValues(alpha: 0.25), 4.0),
    );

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
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.white.withValues(alpha: 0.9),
            item.primaryColor,
            item.accentColor,
          ],
          stops: const <double>[0.0, 0.45, 1.0],
        ).createShader(const Rect.fromLTWH(106, 379, 148, 48)),
    );
    canvas.drawPath(outer, CafeDrawHelpers.outlinePaint(width: 1.9, color: item.accentColor));

    final inner = Path()
      ..moveTo(132, 384)
      ..lineTo(228, 384)
      ..lineTo(241, 418)
      ..lineTo(119, 418)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            item.primaryColor,
            Color.lerp(item.primaryColor, Colors.white, 0.45) ?? item.primaryColor,
            item.primaryColor,
          ],
        ).createShader(const Rect.fromLTWH(119, 384, 122, 35)),
    );
    canvas.drawPath(inner, CafeDrawHelpers.outlinePaint(width: 1.0, color: item.accentColor.withValues(alpha: 0.7)));

    // マーブル模様や星空模様、純金ルビーの特別ディテール
    if (item.variantIndex == 4) {
      canvas.drawLine(const Offset(135, 392), const Offset(190, 412), CafeDrawHelpers.outlinePaint(width: 1.2, color: const Color(0xFFCBD5E1)));
      canvas.drawLine(const Offset(175, 388), const Offset(228, 408), CafeDrawHelpers.outlinePaint(width: 1.0, color: const Color(0xFFCBD5E1)));
    } else if (item.variantIndex == 7 || item.variantIndex == 9) {
      CafeDrawHelpers.drawSparkle(canvas, const Offset(138, 408), 4.0, color: CafePalette.hudGoldLight);
      CafeDrawHelpers.drawSparkle(canvas, const Offset(224, 406), 4.0, color: CafePalette.hudGoldLight);
    }

    canvas.drawLine(
      const Offset(136, 413),
      const Offset(154, 388),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 9. カスタム照明＆ガーランド（10種・動的揺れ対応）
  static void paintCustomLightsAndGarland(
    Canvas canvas,
    double time,
    ShopItem item,
  ) {
    // ガーランド
    final stringPath = Path()
      ..moveTo(286, 82)
      ..quadraticBezierTo(324, 108, 362, 114);
    canvas.drawPath(stringPath, CafeDrawHelpers.outlinePaint(width: 1.1, color: CafeDrawHelpers.softLine));

    for (int i = 0; i < 4; i++) {
      final fx = 294.0 + i * 16.0;
      final fy = 87.0 + i * 6.5;
      final col = i.isEven ? item.primaryColor : item.accentColor;
      if (item.variantIndex == 3) {
        CafeDrawHelpers.drawHeart(canvas, Offset(fx + 5, fy + 8), 6.5, fill: col);
      } else if (item.variantIndex == 4 || item.variantIndex == 9) {
        CafeDrawHelpers.drawStar5(canvas, Offset(fx + 5, fy + 8), 6.0, fill: col);
      } else if (item.variantIndex == 7) {
        canvas.drawCircle(Offset(fx + 5, fy + 7), 4.2, CafeDrawHelpers.softBlurPaint(col, 3.0));
        canvas.drawCircle(Offset(fx + 5, fy + 7), 3.0, Paint()..color = Colors.white);
      } else {
        final tri = Path()
          ..moveTo(fx, fy)
          ..lineTo(fx + 13, fy + 4.5)
          ..lineTo(fx + 3, fy + 16.5)
          ..close();
        canvas.drawPath(tri, Paint()..color = col);
        canvas.drawPath(tri, CafeDrawHelpers.outlinePaint(width: 0.9));
      }
    }

    // 2つのカスタム天井照明
    for (final lx in <double>[126.0, 234.0]) {
      final sway = math.sin(time * 1.3 + lx) * 1.0;
      final cx = lx + sway;
      canvas.drawLine(Offset(lx, 84), Offset(cx, 105), CafeDrawHelpers.outlinePaint(width: 1.4));
      canvas.drawCircle(
        Offset(cx, 117),
        16,
        CafeDrawHelpers.softBlurPaint(item.accentColor.withValues(alpha: 0.55), 7.5),
      );
      switch (item.variantIndex) {
        case 0: // 苺ランプ
          CafeDrawHelpers.drawStrawberry(canvas, Offset(cx, 111), 16, detailed: false);
        case 3: // ハート照明
          CafeDrawHelpers.drawHeart(canvas, Offset(cx, 112), 10, fill: item.primaryColor);
        case 4: // 星形ライト
          CafeDrawHelpers.drawStar5(canvas, Offset(cx, 111), 10, fill: item.primaryColor);
        case 5: // さくらぼんぼり
          canvas.drawCircle(Offset(cx, 112), 9, Paint()..color = item.primaryColor);
          canvas.drawCircle(Offset(cx, 112), 9, CafeDrawHelpers.outlinePaint(width: 1.2));
        case 8: // シャンデリア
        case 9: // 虹色イルミ
          canvas.drawArc(Rect.fromCenter(center: Offset(cx, 112), width: 22, height: 10), 0, math.pi, false, CafeDrawHelpers.outlinePaint(width: 1.8, color: CafePalette.hudGold));
          for (final dx in <double>[-8, 0, 8]) {
            CafeDrawHelpers.drawSparkle(canvas, Offset(cx + dx, 114), 4.5, color: dx == 0 ? item.primaryColor : item.accentColor);
          }
        default: // カラーシェードランプ
          final shade = Path()
            ..moveTo(cx - 10, 115)
            ..quadraticBezierTo(cx, 100, cx + 10, 115)
            ..close();
          canvas.drawPath(shade, Paint()..color = item.primaryColor);
          canvas.drawPath(shade, CafeDrawHelpers.outlinePaint(width: 1.2));
          canvas.drawCircle(Offset(cx, 116), 3.6, Paint()..color = const Color(0xFFFFFDE7));
      }
    }
  }

  /// 3. シェフ背後のアバターオーラ（10種）
  static void paintChefAura(
    Canvas canvas,
    Offset center,
    double time,
    ShopItem item,
  ) {
    final pulse = 0.85 + 0.15 * math.sin(time * 4.0);
    // 共通の柔らかい光輪
    canvas.drawCircle(
      center,
      54 * pulse,
      CafeDrawHelpers.softBlurPaint(item.primaryColor.withValues(alpha: 0.38), 14),
    );

    switch (item.variantIndex) {
      case 0: // ひだまり光輪
        canvas.drawCircle(center, 46 * pulse, CafeDrawHelpers.softBlurPaint(item.accentColor.withValues(alpha: 0.55), 8));
      case 1: // ふんわりハートオーラ
        for (int i = 0; i < 6; i++) {
          final a = time * 1.1 + i * math.pi / 3;
          final pt = center + Offset(math.cos(a) * 48, math.sin(a) * 34);
          CafeDrawHelpers.drawHeart(canvas, pt, 6.2, fill: i.isEven ? item.primaryColor : item.accentColor, strokeWidth: 0.8);
        }
      case 2: // 星くずリング
        for (int i = 0; i < 6; i++) {
          final a = -time * 1.3 + i * math.pi / 3;
          final pt = center + Offset(math.cos(a) * 50, math.sin(a) * 36);
          CafeDrawHelpers.drawStar5(canvas, pt, 5.5, fill: item.primaryColor, rotation: time * 2);
        }
      case 3: // ミントしゃぼん玉
        for (int i = 0; i < 7; i++) {
          final a = time * 0.9 + i * 0.9;
          final pt = center + Offset(math.cos(a) * 48, math.sin(a) * 34);
          canvas.drawCircle(pt, 5.0, Paint()..color = item.primaryColor.withValues(alpha: 0.45));
          canvas.drawCircle(pt, 5.0, CafeDrawHelpers.outlinePaint(width: 0.9, color: Colors.white));
        }
      case 4: // 桜の花びら
        for (int i = 0; i < 7; i++) {
          final a = time * 1.2 + i * 0.9;
          final pt = center + Offset(math.cos(a) * 50, math.sin(a) * 36);
          canvas.save();
          canvas.translate(pt.dx, pt.dy);
          canvas.rotate(a + time);
          canvas.drawOval(const Rect.fromLTWH(-4.5, -2.5, 9, 5), Paint()..color = item.primaryColor);
          canvas.restore();
        }
      case 5: // とれたて苺シャワー
        for (int i = 0; i < 5; i++) {
          final a = time * 1.0 + i * (math.pi * 2 / 5);
          final pt = center + Offset(math.cos(a) * 50, math.sin(a) * 35);
          CafeDrawHelpers.drawStrawberry(canvas, pt, 12, tilt: math.sin(a) * 0.3, detailed: false);
        }
      case 6: // 天使の羽ばたきオーラ
        final flap = math.sin(time * 5.0) * 0.12;
        for (final dir in <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(center.dx + dir * 24, center.dy + 4);
          canvas.rotate(dir * (-0.2 + flap));
          final wing = Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(dir * 32, -26, dir * 42, -6)
            ..quadraticBezierTo(dir * 28, 12, 0, 14)
            ..close();
          canvas.drawPath(wing, Paint()..color = Colors.white.withValues(alpha: 0.92));
          canvas.drawPath(wing, CafeDrawHelpers.outlinePaint(width: 1.3, color: const Color(0xFF93C5FD)));
          canvas.restore();
        }
      case 7: // ユニコーンオーロラ
        canvas.drawCircle(
          center,
          48,
          Paint()
            ..shader = const SweepGradient(
              colors: <Color>[Color(0xFFF472B6), Color(0xFFC084FC), Color(0xFF38BDF8), Color(0xFFF472B6)],
            ).createShader(Rect.fromCircle(center: center, radius: 48))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5,
        );
      case 8: // 王さまゴールデン後光
        for (int i = 0; i < 12; i++) {
          final a = time * 0.5 + i * math.pi / 6;
          canvas.drawLine(
            center + Offset(math.cos(a) * 28, math.sin(a) * 28),
            center + Offset(math.cos(a) * 56, math.sin(a) * 56),
            Paint()
              ..color = CafePalette.hudGoldLight.withValues(alpha: 0.7)
              ..strokeWidth = 2.6
              ..strokeCap = StrokeCap.round,
          );
        }
      default: // 9: 伝説レインボー銀河
        const cols = <Color>[Color(0xFFF43F5E), Color(0xFFFACC15), Color(0xFF4ADE80), Color(0xFF38BDF8), Color(0xFFC084FC)];
        for (int i = 0; i < 10; i++) {
          final a = time * 1.4 + i * (math.pi / 5);
          final pt = center + Offset(math.cos(a) * 52, math.sin(a) * 38);
          CafeDrawHelpers.drawSparkle(canvas, pt, 6.0, color: cols[i % cols.length], rotation: time * 3, glow: true);
        }
    }
  }

  /// 1. シェフ頭上の追加アバター飾り（10種）
  static void paintChefHeadAccessory(
    Canvas canvas,
    Offset headTop,
    double time,
    ShopItem item,
  ) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.3);
    switch (item.variantIndex) {
      case 0: // 苺ピン
        CafeDrawHelpers.drawStrawberry(canvas, headTop.translate(0, 6), 16, tilt: -0.15, detailed: false);
      case 1: // いちごピンクリボン
        canvas.drawOval(Rect.fromCenter(center: headTop.translate(-8, 5), width: 14, height: 10), Paint()..color = item.primaryColor);
        canvas.drawOval(Rect.fromCenter(center: headTop.translate(-8, 5), width: 14, height: 10), stroke);
        canvas.drawOval(Rect.fromCenter(center: headTop.translate(8, 5), width: 14, height: 10), Paint()..color = item.primaryColor);
        canvas.drawOval(Rect.fromCenter(center: headTop.translate(8, 5), width: 14, height: 10), stroke);
        canvas.drawCircle(headTop.translate(0, 5), 4.2, Paint()..color = item.accentColor);
        canvas.drawCircle(headTop.translate(0, 5), 4.2, stroke);
      case 2: // マーガレット花冠
        for (final dx in <double>[-14, 0, 14]) {
          final p = headTop.translate(dx, dx == 0 ? 4 : 8);
          canvas.drawCircle(p, 5.5, Paint()..color = Colors.white);
          canvas.drawCircle(p, 5.5, stroke);
          canvas.drawCircle(p, 2.5, Paint()..color = item.accentColor);
        }
      case 3: // ホイップ＆チェリー
        CafeDrawHelpers.drawIngredientIcon(canvas, IngredientType.cream, headTop.translate(0, 5), 20);
        canvas.drawCircle(headTop.translate(0, -3), 4.0, Paint()..color = item.accentColor);
        canvas.drawCircle(headTop.translate(0, -3), 4.0, stroke);
      case 4: // 3色マカロン
        const cols = <Color>[Color(0xFFF9A8D4), Color(0xFFFEF08A), Color(0xFF99F6E4)];
        for (int i = 0; i < 3; i++) {
          final p = headTop.translate((i - 1) * 12.0, i == 1 ? 3 : 6);
          canvas.drawOval(Rect.fromCenter(center: p, width: 11, height: 7), Paint()..color = cols[i]);
          canvas.drawOval(Rect.fromCenter(center: p, width: 11, height: 7), stroke);
        }
      case 5: // ふたごスター
        CafeDrawHelpers.drawStar5(canvas, headTop.translate(-7, 4), 7.5, fill: item.primaryColor, rotation: math.sin(time * 2) * 0.2);
        CafeDrawHelpers.drawStar5(canvas, headTop.translate(8, 6), 6.0, fill: item.accentColor, rotation: -math.sin(time * 2) * 0.2);
      case 6: // ねこみみカチューシャ
        for (final dir in <double>[-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(headTop.dx + dir * 8, headTop.dy + 9)
            ..lineTo(headTop.dx + dir * 18, headTop.dy - 7)
            ..lineTo(headTop.dx + dir * 24, headTop.dy + 10)
            ..close();
          canvas.drawPath(ear, Paint()..color = item.primaryColor);
          canvas.drawPath(ear, stroke);
        }
      case 7: // 天使の輪っか
        final hover = math.sin(time * 4) * 2.0;
        canvas.drawOval(
          Rect.fromCenter(center: headTop.translate(0, -6 + hover), width: 34, height: 9),
          CafeDrawHelpers.outlinePaint(width: 3.2, color: item.primaryColor),
        );
        canvas.drawOval(
          Rect.fromCenter(center: headTop.translate(0, -6 + hover), width: 34, height: 9),
          CafeDrawHelpers.outlinePaint(width: 1.2, color: Colors.white),
        );
      case 8: // クリスタルティアラ
        CafeDrawHelpers.drawCrown(canvas, headTop.translate(0, 1), 28);
        CafeDrawHelpers.drawSparkle(canvas, headTop.translate(0, -6), 6.0, color: item.primaryColor, glow: true);
      default: // 9: 伝説の虹色ジュエル冠
        CafeDrawHelpers.drawCrown(canvas, headTop.translate(0, -1), 32);
        CafeDrawHelpers.drawSparkle(canvas, headTop.translate(-14, -7), 5.5, color: const Color(0xFFF472B6), rotation: time * 3, glow: true);
        CafeDrawHelpers.drawSparkle(canvas, headTop.translate(14, -7), 5.5, color: const Color(0xFF38BDF8), rotation: -time * 3, glow: true);
    }
  }

  /// 2. シェフ胸元のアクセ・バッジ（10種）
  static void paintChefNeckAccessory(
    Canvas canvas,
    Offset chestCenter,
    double time,
    ShopItem item,
  ) {
    final stroke = CafeDrawHelpers.outlinePaint(width: 1.2);
    switch (item.variantIndex) {
      case 0: // 金の苺バッジ
        canvas.drawCircle(chestCenter.translate(14, 4), 6.5, Paint()..color = item.primaryColor);
        canvas.drawCircle(chestCenter.translate(14, 4), 6.5, stroke);
        CafeDrawHelpers.drawStrawberry(canvas, chestCenter.translate(14, 4), 9, detailed: false);
      case 1: // ミント蝶ネクタイ
      case 5: // ラベンダーフリルタイ
        canvas.drawOval(Rect.fromCenter(center: chestCenter.translate(-6, 0), width: 11, height: 8), Paint()..color = item.primaryColor);
        canvas.drawOval(Rect.fromCenter(center: chestCenter.translate(-6, 0), width: 11, height: 8), stroke);
        canvas.drawOval(Rect.fromCenter(center: chestCenter.translate(6, 0), width: 11, height: 8), Paint()..color = item.primaryColor);
        canvas.drawOval(Rect.fromCenter(center: chestCenter.translate(6, 0), width: 11, height: 8), stroke);
        canvas.drawCircle(chestCenter, 3.2, Paint()..color = item.accentColor);
      case 2: // ハートパールブローチ
        CafeDrawHelpers.drawHeart(canvas, chestCenter.translate(0, 1), 7.5, fill: item.primaryColor);
        canvas.drawCircle(chestCenter.translate(-7, 2), 2.2, Paint()..color = Colors.white);
        canvas.drawCircle(chestCenter.translate(7, 2), 2.2, Paint()..color = Colors.white);
      case 3: // ちいさな金の鈴
        canvas.drawCircle(chestCenter.translate(0, 2), 6.2, Paint()..color = item.primaryColor);
        canvas.drawCircle(chestCenter.translate(0, 2), 6.2, stroke);
        canvas.drawLine(chestCenter.translate(-4, 4), chestCenter.translate(4, 4), stroke);
      case 4: // 三つ星メダル
      case 9: // グランドマスター星章
        CafeDrawHelpers.drawStar5(canvas, chestCenter.translate(13, 3), 7.5, fill: item.primaryColor, rotation: math.sin(time * 2) * 0.15);
        CafeDrawHelpers.drawSparkle(canvas, chestCenter.translate(13, 3), 4.0, color: item.accentColor);
      default: // 宝石ペンダント・ブローチ系
        final diamond = Path()
          ..moveTo(chestCenter.dx, chestCenter.dy - 6)
          ..lineTo(chestCenter.dx + 6, chestCenter.dy + 1)
          ..lineTo(chestCenter.dx, chestCenter.dy + 8)
          ..lineTo(chestCenter.dx - 6, chestCenter.dy + 1)
          ..close();
        canvas.drawPath(diamond, Paint()..color = item.primaryColor);
        canvas.drawPath(diamond, CafeDrawHelpers.outlinePaint(width: 1.4, color: item.accentColor));
    }
  }
}

