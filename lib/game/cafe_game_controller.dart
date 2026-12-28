import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../ads/cafe_ad_manager.dart';
import '../audio/sound_engine.dart';
import '../models/game_models.dart';
import '../models/shop_catalog.dart';
import '../painters/sprite_bank.dart';
import '../storage/cafe_storage.dart';

/// 『とれたて！いちごの王さまカフェ』メインゲームコントローラ
class CafeGameController extends ChangeNotifier {
  CafeGameController({
    CafeStorage? storage,
    SoundEngine? sound,
    CafeSpriteBank? sprites,
    CafeAdManager? ads,
  })  : storage = storage ?? CafeStorage(),
        sound = sound ?? SoundEngine.create(),
        sprites = sprites ?? CafeSpriteBank(),
        ads = ads ?? CafeAdManager() {
    _initCustomersForPreview();
  }

  final CafeStorage storage;
  final SoundEngine sound;
  final CafeSpriteBank sprites;
  final CafeAdManager ads;
  final math.Random _rng = math.Random();

  /// テーマ変更のみを MaterialApp へ通知する専用 Notifier（60fps ループと分離）
  final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
    ThemeMode.system,
  );

  /// 設定・統計値の変化のみを SettingsScreen へ通知する専用 Notifier
  final ValueNotifier<int> settingsRevision = ValueNotifier<int>(0);

  // ゲームフェーズ・遷移元
  GamePhase phase = GamePhase.title;
  GamePhase _phaseBeforeShop = GamePhase.title;
  GameOverReason gameOverReason = GameOverReason.none;

  // GAME OVER 遷移前の演出待機（怒り退店表示・揺れ収束を待つ）
  GameOverReason? _pendingGameOverReason;
  double _pendingGameOverPostDelay = 0.0;
  double _pendingGameOverMaxWait = 0.0;

  // ステージ＆進行状態
  int stage = 1;
  StageConfig stageConfig = StageConfig.forStage(1);
  int score = 0;
  int stageStartScore = 0;
  int coins = 25;
  int ordersCompleted = 0;
  double timeLeft = 60.0;
  int angryCount = 0;
  static const int maxAngryAllowed = 3;

  // コンボ＆実績
  int combo = 0;
  int maxCombo = 0;
  int stagePerfects = 0;
  int stageEarnedCoins = 0;
  bool isNewHighScore = false;
  bool canReviveWithAd = false;

  // FEVERモード
  double feverGauge = 0.0; // 0.0 .. 1.0
  bool isFever = false;
  double feverTimeLeft = 0.0;
  static const double feverDuration = 10.0;

  // ブースター状態
  double autoChefTimeLeft = 0.0;
  double smileTeaFlash = 0.0;
  double berryRushFlash = 0.0;

  // お客さん3スロット & 選択ターゲット
  final List<CustomerSlot> customers = <CustomerSlot>[];
  int targetSlotIndex = 0;

  // 銀トレイの組み立て状態
  final List<IngredientType> traySteps = <IngredientType>[];
  bool trayReadyToServe = false;
  double _autoServeCountdown = 0.0;
  int _trayReadyTargetIndex = 0;

  // 演出・アニメーション状態
  double elapsedTotal = 0.0;
  KingMood kingMood = KingMood.idle;
  double kingMoodTimer = 0.0;
  double kingBounce = 0.0;
  double screenShake = 0.0;
  final List<double> ingredientPressAnim = <double>[0.0, 0.0, 0.0, 0.0];
  final List<double> boosterPressAnim = <double>[0.0, 0.0, 0.0];

  final List<FlyingSweet> flyingSweets = <FlyingSweet>[];
  final List<FloatingEffect> floatingEffects = <FloatingEffect>[];
  final List<SparkleParticle> particles = <SparkleParticle>[];

  // スワイプ検知用（Listenerのpointer ID単位で競合ゼロ管理）
  int? _activeSwipePointer;
  Offset? _dragStartLogical;
  bool _dragStartedOnTray = false;

  // 現在のコンボ倍率（1.0x → 1.5x → 2.0x → 3.0x）
  double get comboMultiplier {
    if (combo >= 7) return 3.0;
    if (combo >= 4) return 2.0;
    if (combo >= 2) return 1.5;
    return 1.0;
  }

  bool get isAutoChefActive => autoChefTimeLeft > 0.0;

  bool get isPendingGameOver => _pendingGameOverReason != null;

  int get remainingLives => (maxAngryAllowed - angryCount).clamp(0, maxAngryAllowed);

  /// 100種コレクション所持数とスコアボーナス倍率（1種ごとに+1%、最大+100%）
  int get collectionCount => storage.ownedItemIds.length;
  double get collectionScoreMultiplier => 1.0 + collectionCount * 0.01;

  /// 次に押すべき正解食材（Auto Chef ガイドやヒント表示に利用）
  IngredientType? get expectedNextIngredient {
    if (phase != GamePhase.playing) return null;
    if (isFever) return null; // FEVER中は全ボタンOK
    if (trayReadyToServe) return null;
    final customer = activeTargetCustomer;
    if (customer == null) return null;
    final idx = traySteps.length;
    if (idx < 0 || idx >= customer.recipe.steps.length) return null;
    return customer.recipe.steps[idx];
  }

  CustomerSlot? get activeTargetCustomer {
    if (customers.isEmpty) return null;
    if (targetSlotIndex >= 0 &&
        targetSlotIndex < customers.length &&
        !customers[targetSlotIndex].isEmpty) {
      return customers[targetSlotIndex];
    }
    for (final c in customers) {
      if (!c.isEmpty) return c;
    }
    return null;
  }

  Future<void> initialize() async {
    await Future.wait(<Future<void>>[
      storage.init(),
      sprites.loadAll(),
    ]);
    coins = storage.coins;
    sound.enabled = storage.soundEnabled;
    themeModeNotifier.value = storage.themeMode;
    settingsRevision.value += 1;
    ads.onBeforeFullScreenAd = () => sound.setBgmPaused(true);
    ads.onAfterFullScreenAd = () {
      if (phase != GamePhase.paused) {
        sound.setBgmPaused(false);
      }
    };
    unawaited(ads.initialize());
    notifyListeners();
  }

  void _initCustomersForPreview() {
    customers
      ..clear()
      ..addAll(<CustomerSlot>[
        CustomerSlot(
          slotIndex: 0,
          animal: AnimalType.rabbit,
          recipe: _recipeCatalogStage1[0],
          maxPatienceSeconds: 20.0,
        ),
        CustomerSlot(
          slotIndex: 1,
          animal: AnimalType.panda,
          recipe: _recipeCatalogStage1[1],
          maxPatienceSeconds: 20.0,
        ),
        CustomerSlot(
          slotIndex: 2,
          animal: AnimalType.chick,
          recipe: _recipeCatalogStage1[2],
          maxPatienceSeconds: 20.0,
        ),
      ]);
    targetSlotIndex = 0;
  }

  /// タイトルから遊び方画面を開く
  void openHowToPlay() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    phase = GamePhase.howToPlay;
    notifyListeners();
  }

  /// 新規ゲーム開始（Stage 1から）
  void startNewGame() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    score = 0;
    combo = 0;
    maxCombo = 0;
    isNewHighScore = false;
    feverGauge = 0.0;
    isFever = false;
    feverTimeLeft = 0.0;
    startStage(1, resetScore: true);
  }

  /// 指定ステージを開始
  void startStage(int stageNumber, {bool resetScore = false}) {
    sound.unlock();
    stage = stageNumber;
    stageConfig = StageConfig.forStage(stageNumber);
    if (resetScore) {
      score = 0;
    }
    stageStartScore = score;
    ordersCompleted = 0;
    timeLeft = stageConfig.timeLimitSeconds;
    angryCount = 0;
    stagePerfects = 0;
    stageEarnedCoins = 0;
    canReviveWithAd = true;
    gameOverReason = GameOverReason.none;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;

    isFever = false;
    feverTimeLeft = 0.0;
    if (stageNumber == 1) {
      feverGauge = 0.0;
    } else {
      feverGauge = (feverGauge * 0.5).clamp(0.0, 0.75);
    }

    autoChefTimeLeft = 0.0;
    smileTeaFlash = 0.0;
    berryRushFlash = 0.0;

    traySteps.clear();
    trayReadyToServe = false;
    _autoServeCountdown = 0.0;

    flyingSweets.clear();
    floatingEffects.clear();
    particles.clear();

    kingMood = KingMood.idle;
    kingMoodTimer = 0.0;
    screenShake = 0.0;

    _spawnInitialCustomers();
    phase = GamePhase.playing;
    notifyListeners();
  }

  void nextStage() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    startStage(stage + 1);
  }

  void nextStageWithAd() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    ads.maybeShowInterstitialOnTransition(onCompleted: () {
      startStage(stage + 1);
    });
  }

  void retryCurrentStage() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    score = stageStartScore;
    combo = 0;
    startStage(stage);
  }

  void retryCurrentStageWithAd() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    ads.maybeShowInterstitialOnTransition(onCompleted: () {
      score = stageStartScore;
      combo = 0;
      startStage(stage);
    });
  }

  /// リワード広告視聴でゲームオーバーから復活する（1ステージ1回まで）
  Future<bool> reviveWithRewardedAd() async {
    if (!canReviveWithAd || phase != GamePhase.gameOver) return false;
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    return ads.showRewardedAd(onRewarded: _reviveFromGameOver);
  }

  void _reviveFromGameOver() {
    canReviveWithAd = false;
    gameOverReason = GameOverReason.none;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;
    angryCount = 0;
    timeLeft = math.max(timeLeft, 25.0);
    for (final slot in customers) {
      if (!slot.isEmpty) {
        slot.patience = 1.0;
        slot.angryTimer = 0.0;
      } else if (slot.angryTimer > 0) {
        slot.angryTimer = 0.0;
      }
    }
    _spawnInitialCustomersIfNeeded();
    phase = GamePhase.playing;
    sound.play(SoundEffect.boosterSmile);
    floatingEffects.add(
      FloatingEffect(
        text: 'REVIVE! +25s',
        position: CafeLayout.kingCenter.translate(0, -64),
        style: FloatingStyle.boosterBanner,
        duration: 1.2,
      ),
    );
    notifyListeners();
  }

  void _spawnInitialCustomersIfNeeded() {
    final activeCount = customers.where((CustomerSlot c) => !c.isEmpty).length;
    if (activeCount == 0) {
      _spawnInitialCustomers();
    }
  }

  /// ショップ画面でリワード広告を視聴してコイン +30 を獲得する
  Future<bool> earnCoinsWithRewardedAd() async {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    return ads.showRewardedAd(
      onRewarded: () {
        coins += 30;
        unawaited(storage.saveCoins(coins));
        sound.play(SoundEffect.coinPurchase);
        settingsRevision.value += 1;
        notifyListeners();
      },
    );
  }

  void returnToTitle() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    sound.setBgmPaused(false);
    phase = GamePhase.title;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;
    screenShake = 0.0;
    kingMood = KingMood.idle;
    kingMoodTimer = 0.0;
    kingBounce = 0.0;
    _initCustomersForPreview();
    traySteps.clear();
    trayReadyToServe = false;
    flyingSweets.clear();
    floatingEffects.clear();
    particles.clear();
    notifyListeners();
  }

  void pauseGame() {
    if (phase != GamePhase.playing || isPendingGameOver) return;
    sound.play(SoundEffect.uiTap);
    sound.setBgmPaused(true);
    phase = GamePhase.paused;
    notifyListeners();
  }

  void resumeGame() {
    if (phase != GamePhase.paused) return;
    sound.play(SoundEffect.uiTap);
    sound.setBgmPaused(false);
    phase = GamePhase.playing;
    notifyListeners();
  }

  void openShop() {
    sound.unlock();
    sound.play(SoundEffect.uiTap);
    if (phase == GamePhase.shop || isPendingGameOver) return;
    _phaseBeforeShop = phase;
    phase = GamePhase.shop;
    notifyListeners();
  }

  void closeShop() {
    sound.play(SoundEffect.uiTap);
    phase = _phaseBeforeShop;
    notifyListeners();
  }

  void toggleSound() => setSoundEnabled(!storage.soundEnabled);

  void setSoundEnabled(bool enabled) {
    sound.enabled = enabled;
    unawaited(storage.setSoundEnabled(enabled));
    if (enabled) {
      sound.unlock();
      sound.play(SoundEffect.uiTap);
    }
    settingsRevision.value += 1;
    notifyListeners();
  }

  void toggleHaptics() => setHapticsEnabled(!storage.hapticsEnabled);

  void setHapticsEnabled(bool enabled) {
    unawaited(storage.setHapticsEnabled(enabled));
    if (enabled) {
      HapticFeedback.selectionClick();
    }
    settingsRevision.value += 1;
    notifyListeners();
  }

  void toggleAutoServe() => setAutoServe(!storage.autoServe);

  void setAutoServe(bool enabled) {
    unawaited(storage.setAutoServe(enabled));
    sound.play(SoundEffect.uiTap);
    settingsRevision.value += 1;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    unawaited(storage.setThemeMode(mode));
    themeModeNotifier.value = mode;
    sound.play(SoundEffect.uiTap);
    settingsRevision.value += 1;
    notifyListeners();
  }

  /// 全セーブデータ（ハイスコア・コイン・強化・100種コレクション）を初期化する
  Future<void> resetAllProgress() async {
    await storage.resetAllProgress();
    coins = storage.coins;
    score = 0;
    stageStartScore = 0;
    stage = 1;
    stageConfig = StageConfig.forStage(1);
    ordersCompleted = 0;
    timeLeft = stageConfig.timeLimitSeconds;
    angryCount = 0;
    combo = 0;
    maxCombo = 0;
    stagePerfects = 0;
    stageEarnedCoins = 0;
    isNewHighScore = false;
    feverGauge = 0.0;
    isFever = false;
    feverTimeLeft = 0.0;
    autoChefTimeLeft = 0.0;
    smileTeaFlash = 0.0;
    berryRushFlash = 0.0;
    gameOverReason = GameOverReason.none;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;
    traySteps.clear();
    trayReadyToServe = false;
    _autoServeCountdown = 0.0;
    flyingSweets.clear();
    floatingEffects.clear();
    particles.clear();
    kingMood = KingMood.idle;
    kingMoodTimer = 0.0;
    kingBounce = 0.0;
    screenShake = 0.0;
    phase = GamePhase.title;
    _initCustomersForPreview();
    settingsRevision.value += 1;
    notifyListeners();
  }

  void _triggerLightHaptic() {
    if (storage.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _triggerMediumHaptic() {
    if (storage.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  void _triggerHeavyHaptic() {
    if (storage.hapticsEnabled) {
      HapticFeedback.heavyImpact();
    }
  }

  void _triggerSelectionHaptic() {
    if (storage.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  bool buyUpgrade(ShopUpgradeType type) {
    final level = storage.levelOf(type);
    if (level >= type.maxLevel) return false;
    final cost = type.costForLevel(level);
    if (coins < cost) return false;

    coins -= cost;
    final nextLevel = level + 1;
    unawaited(storage.setUpgradeLevel(type, nextLevel));
    unawaited(storage.saveCoins(coins));
    sound.play(SoundEffect.coinPurchase);
    _triggerMediumHaptic();
    notifyListeners();
    return true;
  }

  /// 100種ショップアイテムを購入して即時装備する
  bool buyShopItem(ShopItem item) {
    if (storage.ownsItem(item.id)) return false;
    if (coins < item.price) return false;

    coins -= item.price;
    unawaited(storage.addOwnedItem(item.id));
    unawaited(storage.setEquippedItem(item.category, item.id));
    unawaited(storage.saveCoins(coins));
    sound.play(SoundEffect.coinPurchase);
    _triggerMediumHaptic();
    notifyListeners();
    return true;
  }

  /// 所持済みショップアイテムの装備／解除を切り替える
  void toggleEquipShopItem(ShopItem item) {
    if (!storage.ownsItem(item.id)) return;
    final isCurrentlyEquipped = storage.equippedByCategory[item.category] == item.id;
    final nextId = isCurrentlyEquipped ? null : item.id;
    unawaited(storage.setEquippedItem(item.category, nextId));
    sound.play(SoundEffect.uiTap);
    _triggerSelectionHaptic();
    notifyListeners();
  }

  /// 毎フレーム更新（Ticker から呼び出す）
  void update(double rawDt) {
    final dt = rawDt.clamp(0.0, 0.05);
    elapsedTotal += dt;

    // タイトル画面などでも背景の軽い揺れ・パーティクルだけ滑らかに動かす
    _updateButtonAnims(dt);
    _updateParticles(dt);

    if (phase != GamePhase.playing) {
      if (screenShake > 0) {
        screenShake = math.max(0.0, screenShake - dt * 28.0);
      }
      notifyListeners();
      return;
    }

    // 画面シェイク・フラッシュ減衰
    if (screenShake > 0) {
      screenShake = math.max(0.0, screenShake - dt * 28.0);
    }
    if (kingBounce > 0) {
      kingBounce = math.max(0.0, kingBounce - dt * 5.0);
    }
    if (kingMoodTimer > 0) {
      kingMoodTimer -= dt;
      if (kingMoodTimer <= 0) {
        kingMood = isFever ? KingMood.fever : KingMood.idle;
      }
    }
    if (smileTeaFlash > 0) {
      smileTeaFlash = math.max(0.0, smileTeaFlash - dt * 1.4);
    }
    if (berryRushFlash > 0) {
      berryRushFlash = math.max(0.0, berryRushFlash - dt * 1.5);
    }

    // 3人目の怒り退店演出中: 怒って帰っちゃった表示＆画面揺れが完全に終わってから GAME OVER へ遷移
    if (isPendingGameOver) {
      for (final slot in customers) {
        if (slot.happyTimer > 0) {
          slot.happyTimer = math.max(0.0, slot.happyTimer - dt);
        }
        if (slot.angryTimer > 0) {
          slot.angryTimer = math.max(0.0, slot.angryTimer - dt);
        }
        if (slot.bounceTimer > 0) {
          slot.bounceTimer = math.max(0.0, slot.bounceTimer - dt);
        }
      }
      _updateFlyingSweets(dt);
      _updateFloatingEffects(dt);

      final hasAngryEffect = floatingEffects.any(
        (fx) => fx.style == FloatingStyle.angryPop,
      );
      final hasAngryAnim = customers.any((c) => c.angryTimer > 0.0);
      final effectsDone =
          screenShake <= 0.0 && !hasAngryEffect && !hasAngryAnim;
      if (effectsDone) {
        _pendingGameOverPostDelay -= dt;
      }
      _pendingGameOverMaxWait -= dt;

      if ((effectsDone && _pendingGameOverPostDelay <= 0.0) ||
          _pendingGameOverMaxWait <= 0.0) {
        final reason = _pendingGameOverReason;
        _pendingGameOverReason = null;
        _pendingGameOverPostDelay = 0.0;
        _pendingGameOverMaxWait = 0.0;
        if (reason != null) {
          _triggerGameOver(reason);
        }
        return;
      }

      notifyListeners();
      return;
    }

    // Auto Chef タイマー
    if (autoChefTimeLeft > 0) {
      autoChefTimeLeft = math.max(0.0, autoChefTimeLeft - dt);
    }

    // FEVER タイマー
    if (isFever) {
      feverTimeLeft -= dt;
      feverGauge = (feverTimeLeft / feverDuration).clamp(0.0, 1.0);
      // FEVER中はキラキラ紙吹雪を継続発生
      if (_rng.nextDouble() < dt * 18.0) {
        _spawnFeverConfetti();
      }
      if (feverTimeLeft <= 0) {
        isFever = false;
        feverTimeLeft = 0.0;
        feverGauge = 0.0;
        if (kingMood == KingMood.fever) {
          kingMood = KingMood.idle;
        }
      }
    }

    // 自動提供カウントダウン
    if (trayReadyToServe && storage.autoServe) {
      _autoServeCountdown -= dt;
      if (_autoServeCountdown <= 0) {
        _serveCompletedTray();
      }
    }

    // 制限時間カウントダウン（FEVER中は少しお得に停止しない通常仕様、残0で判定）
    timeLeft = math.max(0.0, timeLeft - dt);
    if (timeLeft <= 0) {
      _triggerGameOver(GameOverReason.timeUp);
      return;
    }

    // お客さんスロット更新
    final patienceLevel = storage.levelOf(ShopUpgradeType.patienceBoost);
    final patienceSlowFactor = math.pow(0.90, patienceLevel).toDouble();

    for (final slot in customers) {
      if (slot.happyTimer > 0) {
        slot.happyTimer = math.max(0.0, slot.happyTimer - dt);
      }
      if (slot.angryTimer > 0) {
        slot.angryTimer = math.max(0.0, slot.angryTimer - dt);
      }
      if (slot.bounceTimer > 0) {
        slot.bounceTimer = math.max(0.0, slot.bounceTimer - dt);
      }
      if (slot.enterProgress < 1.0) {
        slot.enterProgress = math.min(1.0, slot.enterProgress + dt * 3.8);
      }

      if (slot.isEmpty) {
        slot.respawnTimer -= dt;
        if (slot.respawnTimer <= 0) {
          _respawnCustomer(slot);
        }
        continue;
      }

      // FEVER中は全客の待ち時間減少ストップ！
      if (!isFever) {
        final drainRate = (1.0 / slot.maxPatienceSeconds) * patienceSlowFactor;
        slot.patience = math.max(0.0, slot.patience - drainRate * dt);
        if (slot.patience <= 0.0) {
          _handleCustomerAngryLeave(slot);
          if (phase != GamePhase.playing || isPendingGameOver) {
            notifyListeners();
            return;
          }
        }
      }
    }

    _ensureAtLeastOneCustomer();
    _ensureValidTargetSlot();
    _updateFlyingSweets(dt);
    _updateFloatingEffects(dt);

    notifyListeners();
  }

  /// Listener からの即時ポインタ押下（GestureArena 競合なし・0ms遅延）
  void handlePointerDown(int pointerId, Offset logicalPos) {
    if (isPendingGameOver) return;
    if (phase == GamePhase.playing &&
        CafeLayout.trayRect.inflate(30).contains(logicalPos)) {
      _activeSwipePointer = pointerId;
      _dragStartLogical = logicalPos;
      _dragStartedOnTray = true;
    }
    handleTapDown(logicalPos);
  }

  /// Listener からのドラッグ移動（銀トレイ上スワイプ提供）
  void handlePointerMove(int pointerId, Offset logicalPos) {
    if (phase != GamePhase.playing || isPendingGameOver) return;
    if (_activeSwipePointer != pointerId) return;
    final start = _dragStartLogical;
    if (!_dragStartedOnTray || start == null) return;
    final dy = logicalPos.dy - start.dy;
    if (dy < -28 && trayReadyToServe) {
      _dragStartedOnTray = false;
      _activeSwipePointer = null;
      _serveCompletedTray();
    }
  }

  void handlePointerUp(int pointerId) {
    if (_activeSwipePointer == pointerId) {
      _activeSwipePointer = null;
      _dragStartLogical = null;
      _dragStartedOnTray = false;
    }
  }

  /// 論理座標 (0..360, 0..640) でのタップ処理
  void handleTapDown(Offset logicalPos) {
    sound.unlock();
    if (phase != GamePhase.playing || isPendingGameOver) return;

    // 1. 左下 PAUSE
    if (CafeLayout.pauseButtonRect.inflate(6).contains(logicalPos)) {
      pauseGame();
      return;
    }

    // 2. 右下 SHOP
    if (CafeLayout.shopButtonRect.inflate(6).contains(logicalPos)) {
      openShop();
      return;
    }

    // 3. 下部3種ブースター丸ボタン
    for (int i = 0; i < BoosterType.values.length; i++) {
      final center = CafeLayout.boosterCenters[i];
      if ((logicalPos - center).distance <= CafeLayout.boosterRadius + 6) {
        _activateBooster(BoosterType.values[i], i);
        return;
      }
    }

    // 4. 4種食材ボタン（指が多少はみ出ても確実に反応するよう当たり判定を少し広めに確保）
    for (int i = 0; i < IngredientType.values.length; i++) {
      if (CafeLayout.ingredientButtonRect(i).inflate(4).contains(logicalPos)) {
        _handleIngredientTap(IngredientType.values[i], i);
        return;
      }
    }

    // 5. お客さん／吹き出しタップ（ターゲット切替、または完成済みなら即提供）
    for (int i = 0; i < customers.length; i++) {
      if (CafeLayout.customerHitRect(i).contains(logicalPos)) {
        _handleCustomerTap(i);
        return;
      }
    }

    // 6. 銀トレイタップ（完成済みなら即提供）
    if (trayReadyToServe && CafeLayout.trayRect.inflate(14).contains(logicalPos)) {
      _serveCompletedTray();
    }
  }

  void _handleCustomerTap(int index) {
    final slot = customers[index];
    if (slot.isEmpty) return;

    if (trayReadyToServe && _trayReadyTargetIndex == index) {
      _serveCompletedTray();
      return;
    }

    if (targetSlotIndex != index) {
      targetSlotIndex = index;
      slot.bounceTimer = 0.25;
      // 途中まで積んでいた材料が別のお客さんのレシピ先頭と合わない場合は安全にクリア
      if (!_trayMatchesPrefix(slot.recipe.steps)) {
        traySteps.clear();
        trayReadyToServe = false;
      }
      sound.play(SoundEffect.uiTap);
      _triggerSelectionHaptic();
      notifyListeners();
    }
  }

  bool _trayMatchesPrefix(List<IngredientType> steps) {
    if (traySteps.length > steps.length) return false;
    for (int i = 0; i < traySteps.length; i++) {
      if (traySteps[i] != steps[i]) return false;
    }
    return true;
  }

  void _handleIngredientTap(IngredientType ingredient, int buttonIndex) {
    ingredientPressAnim[buttonIndex] = 1.0;

    // 完成済みトレイがある状態で素早く次の食材が押されたら、先に即提供して次注文へシームレス継続
    if (trayReadyToServe) {
      _serveCompletedTray();
      if (phase != GamePhase.playing) return;
    }

    // 万が一全員が一時退席中なら即座に1人来店させる（無反応の空白時間を防止）
    _ensureAtLeastOneCustomer();

    var target = activeTargetCustomer;
    if (target == null) {
      notifyListeners();
      return;
    }
    targetSlotIndex = target.slotIndex;

    // FEVERモード: どの食材タップでも爆速1タップで王さまスペシャル苺パフェ完成＆即提供！
    if (isFever) {
      traySteps.clear();
      trayReadyToServe = false;
      _autoServeCountdown = 0.0;
      kingBounce = 1.0;
      kingMood = KingMood.fever;
      kingMoodTimer = 0.6;
      sound.play(SoundEffect.completeBell);
      _triggerLightHaptic();
      _serveOrder(target, isFeverSpecial: true, isRush: false);
      return;
    }

    // 防御的リセット: トレイ段数がターゲット客のレシピ長以上になっていたら安全にクリア（永久ロック防止）
    if (traySteps.length >= target.recipe.steps.length ||
        !_trayMatchesPrefix(target.recipe.steps)) {
      traySteps.clear();
      trayReadyToServe = false;
      _autoServeCountdown = 0.0;
    }

    // トレイが空の状態で別のお客さんの先頭食材が押された場合、自動でそのお客さんへターゲット切替
    if (traySteps.isEmpty && target.recipe.steps.first != ingredient) {
      CustomerSlot? matched;
      for (final c in customers) {
        if (c.isEmpty) continue;
        if (c.recipe.steps.isNotEmpty && c.recipe.steps.first == ingredient) {
          if (matched == null || c.patience < matched.patience) {
            matched = c;
          }
        }
      }
      if (matched != null) {
        target = matched;
        targetSlotIndex = matched.slotIndex;
        matched.bounceTimer = 0.2;
      }
    }

    final expectedIndex = traySteps.length;
    final expected = target.recipe.steps[expectedIndex];

    if (ingredient == expected) {
      // 正解食材！
      traySteps.add(ingredient);
      kingBounce = 1.0;
      kingMood = KingMood.cooking;
      kingMoodTimer = 0.35;
      sound.playStepPop(expectedIndex);
      _triggerLightHaptic();

      _spawnBurstParticles(
        CafeLayout.trayCenter.translate(0, -14 - expectedIndex * 10.0),
        count: 8,
        colors: <Color>[
          ingredient.cardColor,
          CafePalette.hudGold,
          Colors.white,
        ],
        shape: ParticleShape.star,
      );

      // レシピ完成チェック
      if (traySteps.length == target.recipe.steps.length) {
        trayReadyToServe = true;
        _trayReadyTargetIndex = target.slotIndex;
        _autoServeCountdown = storage.autoServe ? 0.16 : 999.0;
        sound.play(SoundEffect.completeBell);
        kingMood = KingMood.happy;
        kingMoodTimer = 0.55;
        _spawnBurstParticles(
          CafeLayout.trayCenter.translate(0, -24),
          count: 14,
          colors: const <Color>[
            CafePalette.hudGold,
            CafePalette.hudPinkLight,
            Colors.white,
          ],
          shape: ParticleShape.star,
        );
      }
      notifyListeners();
    } else {
      // 誤タップ！Auto Chef 発動中なら無効化！
      if (isAutoChefActive) {
        sound.play(SoundEffect.uiTap);
        floatingEffects.add(
          FloatingEffect(
            text: 'AUTO GUARD!',
            position: CafeLayout.trayCenter.translate(0, -34),
            style: FloatingStyle.boosterBanner,
            duration: 0.7,
          ),
        );
        notifyListeners();
        return;
      }

      // 通常ミス: トレイ完全リセット + 待ち時間減少 + コンボリセット
      traySteps.clear();
      trayReadyToServe = false;
      _autoServeCountdown = 0.0;
      combo = 0;
      target.hasMistake = true;
      target.patience = math.max(0.05, target.patience - 0.15);
      target.bounceTimer = 0.3;
      screenShake = 8.0;
      kingMood = KingMood.mistake;
      kingMoodTimer = 0.65;
      sound.play(SoundEffect.mistakeBuzzer);
      _triggerHeavyHaptic();

      floatingEffects.add(
        FloatingEffect(
          text: 'MISS!',
          subText: 'トレイリセット',
          position: CafeLayout.trayCenter.translate(0, -30),
          style: FloatingStyle.mistakePop,
          duration: 0.85,
        ),
      );
      notifyListeners();
    }
  }

  void _serveCompletedTray() {
    if (!trayReadyToServe) return;
    final slot = customers[_trayReadyTargetIndex];
    trayReadyToServe = false;
    final builtSteps = List<IngredientType>.from(traySteps);
    traySteps.clear();

    if (slot.isEmpty) {
      notifyListeners();
      return;
    }
    _serveOrder(
      slot,
      isFeverSpecial: false,
      isRush: false,
      overrideSteps: builtSteps,
    );
  }

  void _serveOrder(
    CustomerSlot slot, {
    required bool isFeverSpecial,
    required bool isRush,
    List<IngredientType>? overrideSteps,
  }) {
    final steps = overrideSteps ?? slot.recipe.steps;
    final dest = Offset(CafeLayout.customerCenterX[slot.slotIndex], 208);

    if (!isRush && !isFeverSpecial) {
      sound.play(SoundEffect.serveSwoosh);
    }

    flyingSweets.add(
      FlyingSweet(
        from: CafeLayout.trayCenter.translate(0, -18),
        to: dest,
        style: isFeverSpecial ? SweetStyle.royalParfait : slot.recipe.style,
        steps: List<IngredientType>.from(steps),
        isFeverSpecial: isFeverSpecial,
      ),
    );

    // PERFECT判定: ノーミスかつ待ち時間50%以上（またはFEVER/Berry Rush）
    final bool isPerfect =
        isFeverSpecial || isRush || (!slot.hasMistake && slot.patience >= 0.48);

    if (isPerfect) {
      combo += 1;
      if (combo > maxCombo) maxCombo = combo;
      stagePerfects += 1;
    } else {
      combo = 0;
    }

    final mult = comboMultiplier;
    final feverMult = isFeverSpecial ? 3.0 : 1.0;

    final basePoints = steps.length * 100 + (slot.patience * 120).round();
    final perfectBonus = isPerfect ? 300 : 0;
    final totalEarnedScore =
        ((basePoints + perfectBonus) * mult * feverMult * collectionScoreMultiplier)
            .round();
    score += totalEarnedScore;

    if (score > storage.highScore) {
      isNewHighScore = true;
    }

    // チップコイン計算（獲得コインを1/10バランスに調整・コンボ＆ショップ強化＆FEVER適用）
    final tipLevel = storage.levelOf(ShopUpgradeType.tipBoost);
    final tipMultiplier = 1.0 + tipLevel * 0.20;
    final rawCoins = (10 +
            steps.length * 2 +
            (isPerfect ? 6 + math.min(combo, 6) * 2 : 0)) *
        (isFeverSpecial ? 2 : 1);
    final earnedCoins = math.max(1, ((rawCoins * tipMultiplier) / 10.0).round());
    coins += earnedCoins;
    stageEarnedCoins += earnedCoins;

    ordersCompleted += 1;

    // 効果音 & 演出
    if (isPerfect && !isRush) {
      sound.play(SoundEffect.perfectFanfare);
    } else if (!isRush) {
      sound.play(SoundEffect.completeBell);
    }

    if (isPerfect) {
      final comboTag = combo >= 2 ? '$combo COMBO (${mult.toStringAsFixed(1)}x)' : null;
      floatingEffects.add(
        FloatingEffect(
          text: isFeverSpecial ? 'FEVER PERFECT!' : 'PERFECT ORDER!',
          subText: '+$totalEarnedScore${comboTag != null ? '  $comboTag' : ''}',
          position: const Offset(274, 326),
          style: FloatingStyle.perfectRibbon,
          duration: 1.25,
        ),
      );
    } else {
      floatingEffects.add(
        FloatingEffect(
          text: 'SERVED! +$totalEarnedScore',
          subText: '+$earnedCoins 🪙',
          position: Offset(CafeLayout.customerCenterX[slot.slotIndex], 165),
          style: FloatingStyle.scorePop,
          duration: 0.95,
        ),
      );
    }

    // パーティクル
    _spawnBurstParticles(
      dest.translate(0, -18),
      count: isPerfect ? 18 : 10,
      colors: isFeverSpecial
          ? const <Color>[
              Color(0xFFF472B6),
              Color(0xFFFACC15),
              Color(0xFF38BDF8),
              Color(0xFFA78BFA),
            ]
          : const <Color>[
              CafePalette.hudGold,
              CafePalette.hudPinkLight,
              CafePalette.pastelCream,
            ],
      shape: isPerfect ? ParticleShape.star : ParticleShape.heart,
    );

    // FEVERゲージ更新（非FEVER時）
    if (!isFever) {
      final feverLevel = storage.levelOf(ShopUpgradeType.feverBoost);
      final feverGain = (isPerfect ? 0.19 : 0.12) * (1.0 + feverLevel * 0.15);
      feverGauge = (feverGauge + feverGain).clamp(0.0, 1.0);
      if (feverGauge >= 1.0) {
        _enterFeverMode();
      }
    }

    // お客さんを笑顔にして一時退席→次の注文へ
    slot.isEmpty = true;
    slot.happyTimer = 0.65;
    slot.respawnTimer = isFever ? 0.45 : 0.95;
    slot.hasMistake = false;

    kingBounce = 1.0;
    kingMood = isFever ? KingMood.fever : KingMood.happy;
    kingMoodTimer = 0.65;

    // 次のアクティブ客を自動選択
    _selectMostUrgentCustomer();

    // ステージクリア判定
    if (ordersCompleted >= stageConfig.targetOrders) {
      _triggerStageClear();
    } else {
      unawaited(storage.saveProgress(
        score: score,
        currentCoins: coins,
        stage: stage,
      ));
    }

    notifyListeners();
  }

  void _enterFeverMode() {
    isFever = true;
    feverTimeLeft = feverDuration;
    feverGauge = 1.0;
    kingMood = KingMood.fever;
    kingMoodTimer = feverDuration;
    traySteps.clear();
    trayReadyToServe = false;
    sound.play(SoundEffect.feverFanfare);
    _triggerMediumHaptic();

    floatingEffects.add(
      FloatingEffect(
        text: '🍓 FEVER TIME! 🍓',
        subText: '1タップ超速パフェ＆スコア3倍！',
        position: const Offset(180, 265),
        style: FloatingStyle.feverBanner,
        duration: 1.5,
      ),
    );
    for (int i = 0; i < 28; i++) {
      _spawnFeverConfetti();
    }
  }

  void _activateBooster(BoosterType booster, int index) {
    boosterPressAnim[index] = 1.0;

    if (coins < booster.cost) {
      sound.play(SoundEffect.mistakeBuzzer);
      _triggerSelectionHaptic();
      floatingEffects.add(
        FloatingEffect(
          text: 'コイン不足 (${booster.cost}🪙)',
          position: CafeLayout.boosterCenters[index].translate(0, -48),
          style: FloatingStyle.mistakePop,
          duration: 0.8,
        ),
      );
      notifyListeners();
      return;
    }

    switch (booster) {
      case BoosterType.smileTea:
        final activeList = customers.where((c) => !c.isEmpty).toList();
        if (activeList.isEmpty) return;
        coins -= booster.cost;
        smileTeaFlash = 1.0;
        for (final c in activeList) {
          c.patience = math.min(1.0, c.patience + 0.50);
          c.happyTimer = 0.85;
          c.bounceTimer = 0.4;
          _spawnBurstParticles(
            Offset(CafeLayout.customerCenterX[c.slotIndex], 205),
            count: 10,
            colors: const <Color>[
              CafePalette.boosterBlue,
              CafePalette.hudPinkLight,
              Colors.white,
            ],
            shape: ParticleShape.heart,
          );
        }
        sound.play(SoundEffect.boosterSmile);
        _triggerMediumHaptic();
        floatingEffects.add(
          FloatingEffect(
            text: 'SMILE TEA!',
            subText: '全お客さんの待ち時間 +50%回復☕',
            position: const Offset(180, 255),
            style: FloatingStyle.boosterBanner,
            duration: 1.2,
          ),
        );

      case BoosterType.autoChef:
        coins -= booster.cost;
        final bonusSec = storage.levelOf(ShopUpgradeType.autoChefBoost).toDouble();
        autoChefTimeLeft = math.max(autoChefTimeLeft, 5.0 + bonusSec);
        sound.play(SoundEffect.boosterAutoChef);
        _triggerMediumHaptic();
        _spawnBurstParticles(
          CafeLayout.kingCenter.translate(0, -18),
          count: 16,
          colors: const <Color>[
            CafePalette.boosterGreen,
            CafePalette.hudGold,
            Colors.white,
          ],
          shape: ParticleShape.star,
        );
        floatingEffects.add(
          FloatingEffect(
            text: 'AUTO CHEF!',
            subText: '${(5 + bonusSec.round())}秒間 正解ガイド＆ミス無効👨‍🍳',
            position: const Offset(180, 255),
            style: FloatingStyle.boosterBanner,
            duration: 1.2,
          ),
        );

      case BoosterType.berryRush:
        final activeList = customers.where((c) => !c.isEmpty).toList();
        if (activeList.isEmpty) return;
        coins -= booster.cost;
        berryRushFlash = 1.0;
        traySteps.clear();
        trayReadyToServe = false;
        sound.play(SoundEffect.boosterBerryRush);
        _triggerHeavyHaptic();

        floatingEffects.add(
          FloatingEffect(
            text: '👑 BERRY RUSH! 👑',
            subText: '全員の注文を一括大提供！',
            position: const Offset(180, 250),
            style: FloatingStyle.feverBanner,
            duration: 1.35,
          ),
        );

        for (final c in activeList) {
          if (phase != GamePhase.playing) break;
          _serveOrder(c, isFeverSpecial: isFever, isRush: true);
        }
    }

    unawaited(storage.saveCoins(coins));
    notifyListeners();
  }

  void _handleCustomerAngryLeave(CustomerSlot slot) {
    slot.isEmpty = true;
    slot.angryTimer = 0.85;
    slot.respawnTimer = 1.25;
    slot.hasMistake = false;
    angryCount += 1;
    combo = 0;
    screenShake = 11.0;
    kingMood = KingMood.mistake;
    kingMoodTimer = 0.8;

    if (targetSlotIndex == slot.slotIndex) {
      traySteps.clear();
      trayReadyToServe = false;
    }

    sound.play(SoundEffect.angryLeave);
    _triggerHeavyHaptic();

    floatingEffects.add(
      FloatingEffect(
        text: 'おこって帰っちゃった…',
        subText: '残りライフ $remainingLives',
        position: Offset(CafeLayout.customerCenterX[slot.slotIndex], 175),
        style: FloatingStyle.angryPop,
        duration: 1.1,
      ),
    );

    if (angryCount >= maxAngryAllowed) {
      // 表示と画面揺れが終わってから GAME OVER を出すため待機モードへ
      traySteps.clear();
      trayReadyToServe = false;
      _autoServeCountdown = 0.0;
      isFever = false;
      feverTimeLeft = 0.0;
      kingMood = KingMood.mistake;
      kingMoodTimer = 2.0;
      _pendingGameOverReason = GameOverReason.tooManyAngry;
      _pendingGameOverPostDelay = 0.15;
      _pendingGameOverMaxWait = 1.8;
    } else {
      _selectMostUrgentCustomer();
    }
  }

  void _triggerStageClear() {
    phase = GamePhase.stageClear;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;
    screenShake = 0.0;
    final timeBonus = (timeLeft * 25).round();
    final clearBonusCoins = math.max(2, ((20 + stage * 5) / 10.0).round());
    score += timeBonus;
    coins += clearBonusCoins;
    stageEarnedCoins += clearBonusCoins;
    if (score > storage.highScore) {
      isNewHighScore = true;
    }
    sound.play(SoundEffect.stageClear);
    _triggerMediumHaptic();

    for (int i = 0; i < 32; i++) {
      _spawnFeverConfetti();
    }
    unawaited(storage.saveProgress(
      score: score,
      currentCoins: coins,
      stage: stage + 1,
    ));
    notifyListeners();
  }

  void _triggerGameOver(GameOverReason reason) {
    phase = GamePhase.gameOver;
    gameOverReason = reason;
    _pendingGameOverReason = null;
    _pendingGameOverPostDelay = 0.0;
    _pendingGameOverMaxWait = 0.0;
    screenShake = 0.0;
    isFever = false;
    trayReadyToServe = false;
    sound.play(SoundEffect.gameOver);
    _triggerHeavyHaptic();
    unawaited(storage.saveProgress(
      score: score,
      currentCoins: coins,
      stage: stage,
    ));
    notifyListeners();
  }

  void _spawnInitialCustomers() {
    customers.clear();
    final pool = List<AnimalType>.from(AnimalType.values)..shuffle(_rng);
    final usedNames = <String>{};
    for (int i = 0; i < 3; i++) {
      final recipe = _pickRecipe(avoidNames: usedNames);
      usedNames.add(recipe.name);
      final slot = CustomerSlot(
        slotIndex: i,
        animal: pool[i],
        recipe: recipe,
        maxPatienceSeconds: stageConfig.basePatienceSeconds + i * 1.2,
      )..enterProgress = 0.0;
      customers.add(slot);
    }
    targetSlotIndex = 0;
  }

  void _respawnCustomer(CustomerSlot slot) {
    final activeNames = customers
        .where((c) => !c.isEmpty && c.slotIndex != slot.slotIndex)
        .map((c) => c.recipe.name)
        .toSet();
    final usedAnimals = customers
        .where((c) => !c.isEmpty && c.slotIndex != slot.slotIndex)
        .map((c) => c.animal)
        .toSet();
    final prevAnimal = slot.animal;
    final animalCandidates = AnimalType.values
        .where((a) => !usedAnimals.contains(a) && a != prevAnimal)
        .toList();
    final fallbackCandidates =
        AnimalType.values.where((a) => !usedAnimals.contains(a)).toList();
    final animalPool = animalCandidates.isNotEmpty
        ? animalCandidates
        : (fallbackCandidates.isNotEmpty ? fallbackCandidates : AnimalType.values);

    slot.animal = animalPool[_rng.nextInt(animalPool.length)];
    slot.recipe = _pickRecipe(avoidNames: activeNames);
    slot.maxPatienceSeconds =
        stageConfig.basePatienceSeconds + (_rng.nextDouble() * 2.5 - 0.8);
    slot.patience = 1.0;
    slot.isEmpty = false;
    slot.hasMistake = false;
    slot.enterProgress = 0.0;
    slot.bounceTimer = 0.35;
  }

  void _ensureAtLeastOneCustomer() {
    if (customers.isEmpty) return;
    final hasActive = customers.any((c) => !c.isEmpty);
    if (hasActive) return;
    // 全員が一時退席中になった場合は最速スロットを即座に再来店させる
    CustomerSlot soonest = customers.first;
    for (final c in customers) {
      if (c.respawnTimer < soonest.respawnTimer) {
        soonest = c;
      }
    }
    _respawnCustomer(soonest);
    targetSlotIndex = soonest.slotIndex;
  }

  void _ensureValidTargetSlot() {
    if (customers.isEmpty) return;
    if (targetSlotIndex >= 0 &&
        targetSlotIndex < customers.length &&
        !customers[targetSlotIndex].isEmpty) {
      return;
    }
    _selectMostUrgentCustomer();
  }

  void _selectMostUrgentCustomer() {
    CustomerSlot? urgent;
    for (final c in customers) {
      if (c.isEmpty) continue;
      if (urgent == null || c.patience < urgent.patience) {
        urgent = c;
      }
    }
    if (urgent != null) {
      targetSlotIndex = urgent.slotIndex;
    }
  }

  OrderRecipe _pickRecipe({Set<String>? avoidNames}) {
    final pool = <OrderRecipe>[
      for (final r in _allRecipes)
        if (r.steps.length >= stageConfig.minSteps &&
            r.steps.length <= stageConfig.maxSteps)
          r,
    ];
    final filtered = avoidNames == null
        ? pool
        : pool.where((r) => !avoidNames.contains(r.name)).toList();
    final source = filtered.isNotEmpty ? filtered : pool;
    return source[_rng.nextInt(source.length)];
  }

  void _updateButtonAnims(double dt) {
    for (int i = 0; i < ingredientPressAnim.length; i++) {
      if (ingredientPressAnim[i] > 0) {
        ingredientPressAnim[i] = math.max(0.0, ingredientPressAnim[i] - dt * 6.5);
      }
    }
    for (int i = 0; i < boosterPressAnim.length; i++) {
      if (boosterPressAnim[i] > 0) {
        boosterPressAnim[i] = math.max(0.0, boosterPressAnim[i] - dt * 5.5);
      }
    }
  }

  void _updateFlyingSweets(double dt) {
    for (int i = flyingSweets.length - 1; i >= 0; i--) {
      flyingSweets[i].progress += dt * 3.8;
      if (flyingSweets[i].progress >= 1.0) {
        flyingSweets.removeAt(i);
      }
    }
  }

  void _updateFloatingEffects(double dt) {
    for (int i = floatingEffects.length - 1; i >= 0; i--) {
      floatingEffects[i].elapsed += dt;
      if (floatingEffects[i].isFinished) {
        floatingEffects.removeAt(i);
      }
    }
  }

  void _updateParticles(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.elapsed += dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += p.gravity * dt;
      p.rotation += p.vRot * dt;
      if (p.isFinished) {
        particles.removeAt(i);
      }
    }
  }

  void _spawnBurstParticles(
    Offset origin, {
    required int count,
    required List<Color> colors,
    required ParticleShape shape,
  }) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final speed = 40.0 + _rng.nextDouble() * 115.0;
      particles.add(
        SparkleParticle(
          x: origin.dx,
          y: origin.dy,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 45.0,
          size: 4.0 + _rng.nextDouble() * 5.0,
          color: colors[_rng.nextInt(colors.length)],
          shape: shape,
          life: 0.45 + _rng.nextDouble() * 0.45,
          gravity: shape == ParticleShape.heart ? -30.0 : 180.0,
          rotation: _rng.nextDouble() * math.pi * 2,
          vRot: (_rng.nextDouble() - 0.5) * 6.0,
        ),
      );
    }
  }

  void _spawnFeverConfetti() {
    const colors = <Color>[
      Color(0xFFF43F5E),
      Color(0xFFFACC15),
      Color(0xFF4ADE80),
      Color(0xFF38BDF8),
      Color(0xFFC084FC),
      Color(0xFFFFF1F2),
    ];
    particles.add(
      SparkleParticle(
        x: 16.0 + _rng.nextDouble() * (CafeLayout.width - 32.0),
        y: 88.0 + _rng.nextDouble() * 40.0,
        vx: (_rng.nextDouble() - 0.5) * 60.0,
        vy: -20.0 + _rng.nextDouble() * 50.0,
        size: 4.5 + _rng.nextDouble() * 4.5,
        color: colors[_rng.nextInt(colors.length)],
        shape: _rng.nextBool() ? ParticleShape.star : ParticleShape.confetti,
        life: 0.9 + _rng.nextDouble() * 0.8,
        gravity: 110.0,
        rotation: _rng.nextDouble() * math.pi * 2,
        vRot: (_rng.nextDouble() - 0.5) * 8.0,
      ),
    );
  }

  @override
  void dispose() {
    themeModeNotifier.dispose();
    settingsRevision.dispose();
    ads.dispose();
    sprites.dispose();
    sound.dispose();
    super.dispose();
  }

  static const List<OrderRecipe> _recipeCatalogStage1 = <OrderRecipe>[
    OrderRecipe(
      name: 'いちごパフェ',
      style: SweetStyle.parfait,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.strawberry,
        IngredientType.chocomint,
      ],
    ),
    OrderRecipe(
      name: 'ショートケーキ',
      style: SweetStyle.shortcake,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'いちごクレープ',
      style: SweetStyle.crepe,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.strawberry,
        IngredientType.cream,
      ],
    ),
  ];

  static const List<OrderRecipe> _allRecipes = <OrderRecipe>[
    // 2段レシピ（Stage 1 のテンポ導入用）
    OrderRecipe(
      name: 'ミニ苺ケーキ',
      style: SweetStyle.shortcake,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'ベリーホイップ',
      style: SweetStyle.parfait,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'ミントホイップ',
      style: SweetStyle.mintSundae,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.chocomint,
      ],
    ),
    // 3段レシピ（メイン定番）
    OrderRecipe(
      name: 'いちごパフェ',
      style: SweetStyle.parfait,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.strawberry,
        IngredientType.chocomint,
      ],
    ),
    OrderRecipe(
      name: 'ショートケーキ',
      style: SweetStyle.shortcake,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'いちごクレープ',
      style: SweetStyle.crepe,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.strawberry,
        IngredientType.cream,
      ],
    ),
    OrderRecipe(
      name: 'チョコミントパフェ',
      style: SweetStyle.mintSundae,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.chocomint,
      ],
    ),
    OrderRecipe(
      name: 'ダブル苺クレープ',
      style: SweetStyle.crepe,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.strawberry,
        IngredientType.strawberry,
      ],
    ),
    // 4段レシピ（Stage 2〜 のやり応えメニュー）
    OrderRecipe(
      name: 'デラックス苺パフェ',
      style: SweetStyle.royalParfait,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.strawberry,
        IngredientType.chocomint,
      ],
    ),
    OrderRecipe(
      name: '王さまショートケーキ',
      style: SweetStyle.shortcake,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.cream,
        IngredientType.strawberry,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'ミントベリークレープ',
      style: SweetStyle.crepe,
      steps: <IngredientType>[
        IngredientType.sponge,
        IngredientType.chocomint,
        IngredientType.cream,
        IngredientType.strawberry,
      ],
    ),
    OrderRecipe(
      name: 'ロイヤルパフェ',
      style: SweetStyle.royalParfait,
      steps: <IngredientType>[
        IngredientType.cream,
        IngredientType.sponge,
        IngredientType.strawberry,
        IngredientType.chocomint,
      ],
    ),
  ];
}
