import 'package:material_ui/material_ui.dart';

/// 仕様書＆画面イメージ準拠のカラーパレット定数
abstract final class CafePalette {
  // カフェ内装・カウンター
  static const Color pastelCream = Color(0xFFFFF1F2);
  static const Color warmCream = Color(0xFFFFF7ED);
  static const Color pinkShelf = Color(0xFFFBCFE8);
  static const Color strawberryRibbon = Color(0xFFF472B6);
  static const Color softPinkWall = Color(0xFFFDE2E8);
  static const Color counterWood = Color(0xFFF6D5B0);
  static const Color counterWoodDark = Color(0xFFD9A679);

  // 主役（いちごの王さま）
  static const Color strawberryRed = Color(0xFFEF4444);
  static const Color strawberryRedDark = Color(0xFFDC2626);
  static const Color crownGold = Color(0xFFFACC15);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color leafGreen = Color(0xFF4ADE80);
  static const Color leafGreenDark = Color(0xFF16A34A);

  // 4種の食材ボタン
  static const Color spongeYellow = Color(0xFFFDE68A);
  static const Color spongeBorder = Color(0xFFD99A3E);
  static const Color creamWhite = Color(0xFFF8FAFC);
  static const Color creamBorder = Color(0xFFCBB6A2);
  static const Color strawberryPink = Color(0xFFFECDD3);
  static const Color strawberryBorder = Color(0xFFE15E79);
  static const Color chocoMint = Color(0xFF99F6E4);
  static const Color chocoMintBorder = Color(0xFF349F93);

  // HUDリボン・下部パネル
  static const Color hudPink = Color(0xFFF43F5E);
  static const Color hudPinkLight = Color(0xFFFB7185);
  static const Color hudGold = Color(0xFFFBBF24);
  static const Color hudGoldLight = Color(0xFFFEF08A);
  static const Color hudGoldDark = Color(0xFFB45309);
  static const Color darkNavy = Color(0xFF1E293B);
  static const Color darkNavyDeep = Color(0xFF111C30);

  // 温かみのあるココアブラウン線画
  static const Color outlineBrown = Color(0xFF5D3A30);
  static const Color textBrown = Color(0xFF4A2C23);

  // 待ち時間バー
  static const Color patienceGreen = Color(0xFF4ADE80);
  static const Color patienceYellow = Color(0xFFFACC15);
  static const Color patienceRed = Color(0xFFEF4444);

  // 3色ブースター
  static const Color boosterBlue = Color(0xFF38BDF8);
  static const Color boosterBlueDark = Color(0xFF0284C7);
  static const Color boosterGreen = Color(0xFF4ADE80);
  static const Color boosterGreenDark = Color(0xFF16A34A);
  static const Color boosterYellow = Color(0xFFFDE047);
  static const Color boosterYellowDark = Color(0xFFD97706);
}

/// 論理キャンバスサイズ（9:16 = 360x640）および主要UI配置座標
abstract final class CafeLayout {
  static const double width = 360.0;
  static const double height = 640.0;

  // 上部HUD: y 0..95
  static const Rect hudArea = Rect.fromLTWH(0, 0, width, 95);

  // 動物お客さん＆吹き出し: y 105..270
  static const List<double> customerCenterX = <double>[68.0, 180.0, 292.0];
  static Rect customerHitRect(int index) {
    final cx = customerCenterX[index];
    return Rect.fromCenter(center: Offset(cx, 192), width: 106, height: 162);
  }

  // 銀トレイ領域（上スワイプ対応）: y 275..435 の下部
  static const Rect trayRect = Rect.fromLTWH(106, 368, 148, 62);
  static const Offset trayCenter = Offset(180, 396);
  static const Offset kingCenter = Offset(180, 342);

  // 4種の食材ボタン: y 445..525
  static Rect ingredientButtonRect(int index) {
    const double padX = 10.0;
    const double gap = 8.0;
    const double btnW = (width - padX * 2 - gap * 3) / 4.0; // 79.0
    const double btnH = 78.0;
    return Rect.fromLTWH(padX + index * (btnW + gap), 446.0, btnW, btnH);
  }

  // 下部濃紺パネル: y 535..640
  static const Rect bottomPanelRect = Rect.fromLTWH(0, 534, width, 106);

  // 3つの丸ブースターボタン中心・半径
  static const double boosterRadius = 29.0;
  static const List<Offset> boosterCenters = <Offset>[
    Offset(105.0, 578.0),
    Offset(180.0, 578.0),
    Offset(255.0, 578.0),
  ];

  // 左下 PAUSE / 右下 SHOP ボタン
  static const Rect pauseButtonRect = Rect.fromLTWH(10, 578, 50, 50);
  static const Rect shopButtonRect = Rect.fromLTWH(300, 578, 50, 50);
}

enum IngredientType {
  sponge(
    labelEn: 'Sponge\nCake',
    labelJa: 'スポンジ',
    cardColor: CafePalette.spongeYellow,
    borderColor: CafePalette.spongeBorder,
  ),
  cream(
    labelEn: 'Whipped\nCream',
    labelJa: '生クリーム',
    cardColor: CafePalette.creamWhite,
    borderColor: CafePalette.creamBorder,
  ),
  strawberry(
    labelEn: 'Fresh\nStrawberry',
    labelJa: 'とれたて苺',
    cardColor: CafePalette.strawberryPink,
    borderColor: CafePalette.strawberryBorder,
  ),
  chocomint(
    labelEn: 'Choco\nMint',
    labelJa: 'チョコミント',
    cardColor: CafePalette.chocoMint,
    borderColor: CafePalette.chocoMintBorder,
  );

  const IngredientType({
    required this.labelEn,
    required this.labelJa,
    required this.cardColor,
    required this.borderColor,
  });

  final String labelEn;
  final String labelJa;
  final Color cardColor;
  final Color borderColor;
}

enum AnimalType { rabbit, bear, chick, cat, dog, panda }

enum CustomerExpression { normal, happy, hurry, angry }

enum ChefExpression { normal, happy, mistake, fever }

enum SweetStyle {
  parfait,
  shortcake,
  crepe,
  mintSundae,
  royalParfait,
}

enum BoosterType {
  smileTea(
    title: 'Smile Tea',
    titleJa: 'おもてなし紅茶',
    description: '待機中の全お客さんの待ち時間を50%回復！',
    cost: 25,
    primaryColor: CafePalette.boosterBlue,
    darkColor: CafePalette.boosterBlueDark,
  ),
  autoChef(
    title: 'Auto Chef',
    titleJa: 'コック帽ガイド',
    description: '5秒間、正解食材が光って誤タップ無効化！',
    cost: 35,
    primaryColor: CafePalette.boosterGreen,
    darkColor: CafePalette.boosterGreenDark,
  ),
  berryRush(
    title: 'Berry Rush',
    titleJa: '王さまの魔法',
    description: '並んでいる全お客さんの注文を一括完成＆提供！',
    cost: 50,
    primaryColor: CafePalette.boosterYellow,
    darkColor: CafePalette.boosterYellowDark,
  );

  const BoosterType({
    required this.title,
    required this.titleJa,
    required this.description,
    required this.cost,
    required this.primaryColor,
    required this.darkColor,
  });

  final String title;
  final String titleJa;
  final String description;
  final int cost;
  final Color primaryColor;
  final Color darkColor;
}

enum ShopUpgradeType {
  tipBoost(
    title: 'ゴールデンエプロン',
    subtitle: '提供時のコイン収入 +20% / Lv',
    baseCost: 60,
    maxLevel: 5,
    icon: Icons.monetization_on_rounded,
  ),
  patienceBoost(
    title: 'あま〜いカフェの香り',
    subtitle: 'お客さんの待ち時間減少 -10% / Lv',
    baseCost: 70,
    maxLevel: 5,
    icon: Icons.favorite_rounded,
  ),
  feverBoost(
    title: 'レインボーミキサー',
    subtitle: 'FEVERゲージ上昇量 +15% / Lv',
    baseCost: 80,
    maxLevel: 5,
    icon: Icons.auto_awesome_rounded,
  ),
  autoChefBoost(
    title: '王さまの秘伝レシピ',
    subtitle: 'Auto Chef効果時間 +1秒 / Lv',
    baseCost: 75,
    maxLevel: 4,
    icon: Icons.restaurant_rounded,
  );

  const ShopUpgradeType({
    required this.title,
    required this.subtitle,
    required this.baseCost,
    required this.maxLevel,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final int baseCost;
  final int maxLevel;
  final IconData icon;

  int costForLevel(int currentLevel) => baseCost + currentLevel * 45;
}

enum GamePhase {
  title,
  howToPlay,
  playing,
  paused,
  shop,
  stageClear,
  gameOver,
}

enum GameOverReason {
  none,
  timeUp,
  tooManyAngry,
}

enum KingMood {
  idle,
  cooking,
  happy,
  mistake,
  fever,
}

class OrderRecipe {
  const OrderRecipe({
    required this.name,
    required this.style,
    required this.steps,
  });

  final String name;
  final SweetStyle style;
  final List<IngredientType> steps;
}

class StageConfig {
  const StageConfig({
    required this.stageNumber,
    required this.targetOrders,
    required this.timeLimitSeconds,
    required this.minSteps,
    required this.maxSteps,
    required this.basePatienceSeconds,
  });

  final int stageNumber;
  final int targetOrders;
  final double timeLimitSeconds;
  final int minSteps;
  final int maxSteps;
  final double basePatienceSeconds;

  factory StageConfig.forStage(int stage) {
    final safeStage = stage < 1 ? 1 : stage;
    final targetOrders = 12 + (safeStage - 1) * 3;
    final minSteps = safeStage == 1 ? 2 : 3;
    final maxSteps = safeStage == 1 ? 3 : 4;
    final patience = (20.0 - (safeStage - 1) * 1.4).clamp(11.5, 20.0);
    return StageConfig(
      stageNumber: safeStage,
      targetOrders: targetOrders,
      timeLimitSeconds: 60.0,
      minSteps: minSteps,
      maxSteps: maxSteps,
      basePatienceSeconds: patience,
    );
  }
}

class CustomerSlot {
  CustomerSlot({
    required this.slotIndex,
    required this.animal,
    required this.recipe,
    required this.maxPatienceSeconds,
  }) : patience = 1.0;

  final int slotIndex;
  AnimalType animal;
  OrderRecipe recipe;
  double maxPatienceSeconds;
  double patience; // 1.0 -> 0.0
  bool isEmpty = false;
  double respawnTimer = 0.0;
  double happyTimer = 0.0;
  double angryTimer = 0.0;
  double bounceTimer = 0.0;
  double enterProgress = 1.0; // 0..1
  bool hasMistake = false;
}

class FlyingSweet {
  FlyingSweet({
    required this.from,
    required this.to,
    required this.style,
    required this.steps,
    required this.isFeverSpecial,
  });

  final Offset from;
  final Offset to;
  final SweetStyle style;
  final List<IngredientType> steps;
  final bool isFeverSpecial;
  double progress = 0.0; // 0..1
}

enum FloatingStyle {
  perfectRibbon,
  scorePop,
  mistakePop,
  feverBanner,
  boosterBanner,
  angryPop,
}

class FloatingEffect {
  FloatingEffect({
    required this.text,
    this.subText,
    required this.position,
    required this.style,
    this.duration = 1.15,
  });

  final String text;
  final String? subText;
  final Offset position;
  final FloatingStyle style;
  final double duration;
  double elapsed = 0.0;

  double get t => (elapsed / duration).clamp(0.0, 1.0);
  bool get isFinished => elapsed >= duration;
}

enum ParticleShape { star, circle, heart, confetti, steam }

class SparkleParticle {
  SparkleParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.shape,
    required this.life,
    this.gravity = 160.0,
    this.rotation = 0.0,
    this.vRot = 0.0,
  });

  double x;
  double y;
  double vx;
  double vy;
  double size;
  final Color color;
  final ParticleShape shape;
  final double life;
  final double gravity;
  double rotation;
  final double vRot;
  double elapsed = 0.0;

  double get alpha => (1.0 - elapsed / life).clamp(0.0, 1.0);
  bool get isFinished => elapsed >= life;
}
