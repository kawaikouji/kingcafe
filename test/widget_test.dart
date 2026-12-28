import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kingcafe/ads/cafe_ad_manager.dart';
import 'package:kingcafe/audio/sound_engine.dart';
import 'package:kingcafe/game/cafe_game_controller.dart';
import 'package:kingcafe/main.dart';
import 'package:kingcafe/models/game_models.dart';
import 'package:kingcafe/models/shop_catalog.dart';
import 'package:kingcafe/screens/settings_screen.dart';
import 'package:kingcafe/storage/cafe_storage.dart';

class _SilentSoundEngine extends SoundEngine {
  @override
  bool enabled = false;

  @override
  void unlock() {}

  @override
  void startBgm() {}

  @override
  void stopBgm() {}

  @override
  void setBgmPaused(bool paused) {}

  @override
  void play(SoundEffect effect) {}

  @override
  void dispose() {}
}

class _FakeAdManager extends CafeAdManager {
  _FakeAdManager() : super(enabledOverride: false);

  bool rewardAvailable = true;
  int interstitialCalls = 0;
  int rewardCalls = 0;

  @override
  bool get isRewardedReady => rewardAvailable;

  @override
  void maybeShowInterstitialOnTransition({required VoidCallback onCompleted}) {
    interstitialCalls++;
    onCompleted();
  }

  @override
  Future<bool> showRewardedAd({required VoidCallback onRewarded}) async {
    rewardCalls++;
    onRewarded();
    return true;
  }
}

void main() {
  testWidgets('タイトル画面が表示され TAP TO START でプレイ開始できる', (WidgetTester tester) async {
    await tester.pumpWidget(const StrawberryKingCafeApp());
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('いちごの王さまカフェ'), findsOneWidget);
    expect(find.textContaining('TAP TO START'), findsOneWidget);
    expect(find.textContaining('あそびかた'), findsNothing);

    await tester.tap(find.textContaining('TAP TO START'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));

    expect(find.textContaining('TAP TO START'), findsNothing);
    expect(find.textContaining('あそびかた'), findsOneWidget);

    await tester.tap(find.textContaining('ゲームスタート'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('あそびかた'), findsNothing);
  });

  test('注文をレシピ順に完成させるとスコア・注文数・FEVERゲージが増加する', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.startNewGame();
    final target = controller.activeTargetCustomer;
    if (target == null) {
      fail('target customer must not be null');
    }

    final steps = target.recipe.steps;
    for (final step in steps) {
      final btnIndex = IngredientType.values.indexOf(step);
      final btnCenter = CafeLayout.ingredientButtonRect(btnIndex).center;
      controller.handleTapDown(btnCenter);
    }

    // 自動提供カウントダウン（0.16秒）を60fps相当で進める
    for (int i = 0; i < 6; i++) {
      controller.update(0.04);
    }

    expect(controller.ordersCompleted, 1);
    expect(controller.score, greaterThan(0));
    expect(controller.feverGauge, greaterThan(0));
    controller.dispose();
  });

  test('Smile Tea 発動で全お客さんの待ち時間ゲージが50%回復する', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 100;
    controller.startNewGame();
    for (final c in controller.customers) {
      c.patience = 0.3;
    }

    controller.handleTapDown(CafeLayout.boosterCenters[0]);

    for (final c in controller.customers) {
      expect(c.patience, closeTo(0.8, 0.001));
    }
    expect(controller.coins, 75);
    controller.dispose();
  });

  test('FEVER中は任意食材1タップで即座にスコア3倍提供され待ち時間も減らない', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.startNewGame();
    controller.isFever = true;
    controller.feverTimeLeft = 10.0;
    controller.feverGauge = 1.0;
    final patienceBefore = controller.customers[0].patience;

    controller.update(0.05);
    expect(controller.customers[0].patience, closeTo(patienceBefore, 0.001));

    controller.handleTapDown(CafeLayout.ingredientButtonRect(0).center);
    expect(controller.ordersCompleted, 1);
    expect(controller.score, greaterThan(1000));
    controller.dispose();
  });

  test('Auto Chef 発動中は誤タップしてもペナルティなしで保護される', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 100;
    controller.startNewGame();

    // Auto Chef ブースター（index 1）を発動
    controller.handleTapDown(CafeLayout.boosterCenters[1]);
    expect(controller.isAutoChefActive, isTrue);

    final target = controller.activeTargetCustomer;
    if (target == null) {
      fail('target customer must not be null');
    }
    final expected = target.recipe.steps.first;
    final wrong = IngredientType.values.firstWhere((e) => e != expected);
    final patienceBefore = target.patience;

    controller.handleTapDown(
      CafeLayout.ingredientButtonRect(IngredientType.values.indexOf(wrong)).center,
    );

    expect(target.patience, closeTo(patienceBefore, 0.001));
    expect(target.hasMistake, isFalse);
    controller.dispose();
  });

  test('Berry Rush 発動で待機中の全お客さんの注文が一括提供される', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 100;
    controller.startNewGame();

    // Berry Rush ブースター（index 2）を発動
    controller.handleTapDown(CafeLayout.boosterCenters[2]);

    expect(controller.ordersCompleted, 3);
    expect(controller.score, greaterThan(900));
    controller.dispose();
  });

  test('ミスした直後でもトレイリセット後に即座に次の入力を受け付けて完成できる', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.startNewGame();
    // テスト用に全客の1番目と被らない食材で確実にミスを発生させる
    controller.customers[0].recipe = const OrderRecipe(
      name: 'ショートケーキ',
      style: SweetStyle.shortcake,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.strawberry,
      ],
    );
    controller.customers[1].recipe = controller.customers[0].recipe;
    controller.customers[2].recipe = controller.customers[0].recipe;
    controller.targetSlotIndex = 0;

    // 1個目を積んでから2個目でワザとミスする
    controller.handleTapDown(
      CafeLayout.ingredientButtonRect(IngredientType.sponge.index).center,
    );
    expect(controller.traySteps.length, 1);

    controller.handleTapDown(
      CafeLayout.ingredientButtonRect(IngredientType.chocomint.index).center,
    );
    expect(controller.traySteps, isEmpty);
    expect(controller.trayReadyToServe, isFalse);

    // ミス直後に正しい順番で連続タップ → 確実に完成＆提供される
    for (final step in controller.customers[0].recipe.steps) {
      controller.handleTapDown(
        CafeLayout.ingredientButtonRect(step.index).center,
      );
    }
    expect(controller.trayReadyToServe, isTrue);

    for (int i = 0; i < 6; i++) {
      controller.update(0.04);
    }
    expect(controller.ordersCompleted, 1);
    controller.dispose();
  });

  test('Berry Rush で全員退席した直後に押しても即リスポーンして反応する', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 100;
    controller.startNewGame();

    controller.handleTapDown(CafeLayout.boosterCenters[2]);
    expect(controller.ordersCompleted, 3);
    expect(controller.customers.every((c) => c.isEmpty), isTrue);

    // 直後に食材をタップしても即座に新客が来て反応する
    controller.handleTapDown(CafeLayout.ingredientButtonRect(0).center);
    expect(controller.customers.any((c) => !c.isEmpty), isTrue);
    controller.dispose();
  });

  test('動物お客さんは6種類あり、初期来店3匹は重複せずリスポーンで入れ替わる', () {
    expect(AnimalType.values.length, 6);
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.startNewGame();

    final initialSet = controller.customers.map((c) => c.animal).toSet();
    expect(initialSet.length, 3);

    // 3人全員を退店させてリスポーンさせた際も重複なく別キャラへ入れ替わる
    final prevSlot0 = controller.customers[0].animal;
    controller.customers[0].isEmpty = true;
    controller.customers[0].respawnTimer = 0.01;
    controller.update(0.05);

    expect(controller.customers[0].isEmpty, isFalse);
    expect(controller.customers[0].animal, isNot(prevSlot0));
    expect(controller.customers.map((c) => c.animal).toSet().length, 3);
    controller.dispose();
  });

  test('ショップカタログは10カテゴリ×10種のちょうど100種類ありID重複がない', () {
    expect(ShopCategory.values.length, 10);
    expect(ShopCatalog.allItems.length, 100);
    expect(ShopCatalog.byId.length, 100);
    for (final cat in ShopCategory.values) {
      expect(ShopCatalog.itemsIn(cat).length, 10);
    }
  });

  test('獲得コインは1/10バランスになり、100種ショップアイテムを購入・装備・解除できる', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 50;
    controller.startNewGame();

    final target = controller.activeTargetCustomer;
    if (target == null) {
      fail('target customer must not be null');
    }
    final coinsBefore = controller.coins;
    for (final step in target.recipe.steps) {
      controller.handleTapDown(CafeLayout.ingredientButtonRect(step.index).center);
    }
    for (int i = 0; i < 6; i++) {
      controller.update(0.04);
    }

    // 1注文あたり獲得コインが1/10（1〜5コイン程度）に抑えられていること
    final delta = controller.coins - coinsBefore;
    expect(delta, inInclusiveRange(1, 5));

    // アイテム購入＆即装備＆解除
    final firstItem = ShopCatalog.allItems.first;
    final bought = controller.buyShopItem(firstItem);
    expect(bought, isTrue);
    expect(controller.storage.ownsItem(firstItem.id), isTrue);
    expect(controller.storage.equippedItem(firstItem.category)?.id, firstItem.id);
    expect(controller.collectionCount, 1);

    controller.toggleEquipShopItem(firstItem);
    expect(controller.storage.equippedItem(firstItem.category), isNull);
    controller.dispose();
  });

  test('3人目の怒り退店時は表示と画面揺れが完全に終わってからGAME OVER画面へ遷移する', () {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.startNewGame();

    // すでに2人怒り退店済み・残り1人目の待ち時間が切れる直前を作る
    controller.angryCount = 2;
    controller.customers[0].patience = 0.001;
    controller.customers[1].patience = 0.8;
    controller.customers[2].patience = 0.8;

    // 1フレーム進めて3人目を怒り退店させる
    controller.update(0.05);

    // 直後はまだ GAME OVER にならず、表示と画面揺れを再生中
    expect(controller.phase, GamePhase.playing);
    expect(controller.isPendingGameOver, isTrue);
    expect(controller.screenShake, greaterThan(0.0));
    expect(
      controller.floatingEffects.any((fx) => fx.text == 'おこって帰っちゃった…'),
      isTrue,
    );

    // 演出待機中はポーズや食材タップが無効化されている
    controller.pauseGame();
    expect(controller.phase, GamePhase.playing);
    controller.handleTapDown(CafeLayout.ingredientButtonRect(0).center);
    expect(controller.traySteps, isEmpty);

    // 0.5秒経過: 揺れは収束済みだがテキスト表示（1.1秒）がまだ終わっていないため playing のまま
    for (int i = 0; i < 10; i++) {
      controller.update(0.05);
    }
    expect(controller.screenShake, 0.0);
    expect(controller.phase, GamePhase.playing);
    expect(controller.isPendingGameOver, isTrue);

    // さらに 1.0秒（計 1.5秒）経過: 表示と余韻が終わって GAME OVER へ遷移し、揺れは0のまま
    for (int i = 0; i < 20; i++) {
      controller.update(0.05);
    }
    expect(controller.phase, GamePhase.gameOver);
    expect(controller.gameOverReason, GameOverReason.tooManyAngry);
    expect(controller.isPendingGameOver, isFalse);
    expect(controller.screenShake, 0.0);
    expect(
      controller.floatingEffects.any((fx) => fx.style == FloatingStyle.angryPop),
      isFalse,
    );
    expect(controller.customers.every((c) => c.angryTimer == 0.0), isTrue);

    // GAME OVER 画面でフレームを進めても画面揺れはゼロを維持
    controller.update(0.05);
    expect(controller.screenShake, 0.0);
    controller.dispose();
  });

  testWidgets('タイトル画面から設定画面を開いて設定変更・テーマ切替・記録初期化ができる',
      (WidgetTester tester) async {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    controller.coins = 500;
    controller.storage.highScore = 12345;
    controller.storage.bestStage = 4;
    controller.buyShopItem(ShopCatalog.allItems.first);

    await tester.pumpWidget(StrawberryKingCafeApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 50));

    // タイトル画面の「設定」ボタンをタップ
    expect(find.text('設定'), findsOneWidget);
    await tester.tap(find.text('設定'));
    await tester.pumpAndSettle();

    // 設定画面の主要項目が表示されること
    expect(find.text('プレイ記録'), findsOneWidget);
    expect(find.text('12,345'), findsOneWidget);
    expect(find.text('STAGE 4'), findsOneWidget);
    expect(find.text('1 / 100'), findsOneWidget);
    expect(find.text('テーマ設定'), findsOneWidget);
    expect(find.text('効果音（サウンド）'), findsOneWidget);
    expect(find.text('触覚フィードバック'), findsOneWidget);
    expect(find.text('完成時の自動提供'), findsOneWidget);

    // テーマ設定をダークに変更
    await tester.tap(find.text('テーマ設定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ダーク'));
    await tester.pumpAndSettle();
    expect(controller.storage.themeMode, ThemeMode.dark);
    expect(controller.themeModeNotifier.value, ThemeMode.dark);

    // 触覚フィードバックをOFFに切替
    await tester.tap(find.text('触覚フィードバック'));
    await tester.pumpAndSettle();
    expect(controller.storage.hapticsEnabled, isFalse);

    // 下部へスクロールしてデータ管理・アプリ情報項目を確認
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('バージョン'),
      250,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('記録を初期化'), findsOneWidget);
    expect(find.text('他のアプリを見る'), findsOneWidget);
    expect(find.text('ライセンス'), findsOneWidget);
    expect(find.text('バージョン'), findsOneWidget);

    // 記録を初期化を実行 → 記録系は初期値に戻り、テーマ・触覚設定は保持される
    await tester.tap(find.text('記録を初期化'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('初期化する'));
    await tester.pumpAndSettle();

    expect(controller.storage.highScore, 0);
    expect(controller.storage.bestStage, 1);
    expect(controller.coins, CafeStorage.initialCoins);
    expect(controller.collectionCount, 0);
    expect(controller.storage.themeMode, ThemeMode.dark);
    expect(controller.storage.hapticsEnabled, isFalse);

    controller.dispose();
  });

  test('開発者ストアURLがAndroidとiOSで正しく切り替わる', () {
    expect(
      SettingsScreen.resolveDeveloperStoreUrl(isIOS: false),
      'https://play.google.com/store/apps/dev?id=6874100708327409187',
    );
    expect(
      SettingsScreen.resolveDeveloperStoreUrl(isIOS: true),
      'https://apps.apple.com/jp/developer/kouji-kawai/id170448691',
    );
  });

  testWidgets('ゲーム開始状態でバックキーを押すとタイトルに戻る', (WidgetTester tester) async {
    final controller = CafeGameController(sound: _SilentSoundEngine());
    await tester.pumpWidget(StrawberryKingCafeApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 50));

    expect(controller.phase, GamePhase.title);

    // プレイ開始（TAP TO START → 遊び方モーダル → ゲームスタート）
    await tester.tap(find.text('🍓 TAP TO START 🍓'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(controller.phase, GamePhase.howToPlay);

    await tester.tap(find.text('🍓 ゲームスタート！ 🍓'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.phase, GamePhase.playing);

    // システムバックキー押下をシミュレート → タイトルに戻る
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.phase, GamePhase.title);

    controller.dispose();
  });

  test('リワード広告で復活コンティニュー・コイン獲得、次ステージ時にインタースティシャル制御が動作する', () async {
    final ads = _FakeAdManager();
    final controller = CafeGameController(
      sound: _SilentSoundEngine(),
      ads: ads,
    );

    // 1. ショップでのリワードコイン獲得 (+30)
    final initialCoins = controller.coins;
    final earned = await controller.earnCoinsWithRewardedAd();
    expect(earned, isTrue);
    expect(ads.rewardCalls, 1);
    expect(controller.coins, initialCoins + 30);

    // 2. ゲームオーバーからのリワード復活（1ステージ1回）
    controller.startNewGame();
    controller.timeLeft = 0.0;
    controller.update(0.05);
    expect(controller.phase, GamePhase.gameOver);
    expect(controller.canReviveWithAd, isTrue);

    final revived = await controller.reviveWithRewardedAd();
    expect(revived, isTrue);
    expect(controller.phase, GamePhase.playing);
    expect(controller.timeLeft, greaterThanOrEqualTo(25.0));
    expect(controller.canReviveWithAd, isFalse);

    // 3. 次ステージ遷移時のインタースティシャル経由遷移
    controller.nextStageWithAd();
    expect(ads.interstitialCalls, 1);
    expect(controller.stage, 2);

    controller.dispose();
  });
}
