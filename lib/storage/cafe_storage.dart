import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_models.dart';
import '../models/shop_catalog.dart';

/// ハイスコア・コイン・ショップ強化・100種コレクション購入/装備を永続化するストレージ
/// Web では localStorage、Android は SharedPreferences、iOS は UserDefaults を使用
class CafeStorage {
  static const int initialCoins = 25;

  static const String _keyHighScore = 'kingcafe_high_score_v1';
  static const String _keyCoins = 'kingcafe_coins_v1';
  static const String _keyBestStage = 'kingcafe_best_stage_v1';
  static const String _keySoundEnabled = 'kingcafe_sound_enabled_v1';
  static const String _keyHapticsEnabled = 'kingcafe_haptics_enabled_v1';
  static const String _keyAutoServe = 'kingcafe_auto_serve_v1';
  static const String _keyThemeMode = 'kingcafe_theme_mode_v1';
  static const String _keyUpgradePrefix = 'kingcafe_upgrade_v1_';
  static const String _keyOwnedItems = 'kingcafe_owned_shop_items_v1';
  static const String _keyEquippedPrefix = 'kingcafe_equipped_v1_';

  SharedPreferences? _prefs;

  int highScore = 0;
  int coins = initialCoins; // コイン1/10経済に合わせた初期コイン（最初の小物1つまたはSmile Tea1回分）
  int bestStage = 1;
  bool soundEnabled = true;
  bool hapticsEnabled = true;
  bool autoServe = true;
  ThemeMode themeMode = ThemeMode.system;

  final Map<ShopUpgradeType, int> upgradeLevels = <ShopUpgradeType, int>{
    for (final type in ShopUpgradeType.values) type: 0,
  };

  final Set<String> ownedItemIds = <String>{};
  final Map<ShopCategory, String?> equippedByCategory = <ShopCategory, String?>{
    for (final cat in ShopCategory.values) cat: null,
  };

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      highScore = prefs.getInt(_keyHighScore) ?? 0;
      coins = prefs.getInt(_keyCoins) ?? initialCoins;
      bestStage = prefs.getInt(_keyBestStage) ?? 1;
      soundEnabled = prefs.getBool(_keySoundEnabled) ?? true;
      hapticsEnabled = prefs.getBool(_keyHapticsEnabled) ?? true;
      autoServe = prefs.getBool(_keyAutoServe) ?? true;
      themeMode = _parseThemeMode(prefs.getString(_keyThemeMode));
      for (final type in ShopUpgradeType.values) {
        upgradeLevels[type] = prefs.getInt('$_keyUpgradePrefix${type.name}') ?? 0;
      }
      final savedOwned = prefs.getStringList(_keyOwnedItems);
      if (savedOwned != null) {
        ownedItemIds
          ..clear()
          ..addAll(savedOwned.where(ShopCatalog.byId.containsKey));
      }
      for (final cat in ShopCategory.values) {
        final eq = prefs.getString('$_keyEquippedPrefix${cat.name}');
        if (eq != null && ownedItemIds.contains(eq)) {
          equippedByCategory[cat] = eq;
        } else {
          equippedByCategory[cat] = null;
        }
      }
    } catch (_) {
      // テスト環境や権限制限時でもクラッシュせずメモリ上で動作継続
    }
  }

  int levelOf(ShopUpgradeType type) => upgradeLevels[type] ?? 0;

  bool ownsItem(String itemId) => ownedItemIds.contains(itemId);

  ShopItem? equippedItem(ShopCategory category) {
    final id = equippedByCategory[category];
    if (id == null) return null;
    return ShopCatalog.byId[id];
  }

  /// 装備状態の変更を検知するためのキャッシュキー（背景Pictureキャッシュ再生成用）
  String get decorCacheKey => <String>[
        equippedByCategory[ShopCategory.cafeTheme] ?? '-',
        equippedByCategory[ShopCategory.cafeWindow] ?? '-',
        equippedByCategory[ShopCategory.cafeLighting] ?? '-',
        equippedByCategory[ShopCategory.kitchenLeft] ?? '-',
        equippedByCategory[ShopCategory.kitchenRight] ?? '-',
        equippedByCategory[ShopCategory.kitchenCloth] ?? '-',
        equippedByCategory[ShopCategory.kitchenTray] ?? '-',
      ].join('|');

  Future<void> saveProgress({
    required int score,
    required int currentCoins,
    required int stage,
  }) async {
    if (score > highScore) {
      highScore = score;
    }
    if (stage > bestStage) {
      bestStage = stage;
    }
    coins = currentCoins < 0 ? 0 : currentCoins;
    final prefs = _prefs;
    if (prefs == null) return;
    await Future.wait(<Future<bool>>[
      prefs.setInt(_keyHighScore, highScore),
      prefs.setInt(_keyCoins, coins),
      prefs.setInt(_keyBestStage, bestStage),
    ]);
  }

  Future<void> saveCoins(int currentCoins) async {
    coins = currentCoins < 0 ? 0 : currentCoins;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setInt(_keyCoins, coins);
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool(_keySoundEnabled, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool(_keyHapticsEnabled, value);
  }

  Future<void> setAutoServe(bool value) async {
    autoServe = value;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool(_keyAutoServe, value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_keyThemeMode, mode.name);
  }

  /// ハイスコア・コイン・ステージ進行・強化・100種コレクション所持/装備をすべて初期化する
  /// （サウンド・触覚・自動提供・テーマのアプリ設定は保持する）
  Future<void> resetAllProgress() async {
    highScore = 0;
    coins = initialCoins;
    bestStage = 1;
    for (final type in ShopUpgradeType.values) {
      upgradeLevels[type] = 0;
    }
    ownedItemIds.clear();
    for (final cat in ShopCategory.values) {
      equippedByCategory[cat] = null;
    }

    final prefs = _prefs;
    if (prefs == null) return;
    await Future.wait(<Future<bool>>[
      prefs.remove(_keyHighScore),
      prefs.remove(_keyCoins),
      prefs.remove(_keyBestStage),
      prefs.remove(_keyOwnedItems),
      for (final type in ShopUpgradeType.values)
        prefs.remove('$_keyUpgradePrefix${type.name}'),
      for (final cat in ShopCategory.values)
        prefs.remove('$_keyEquippedPrefix${cat.name}'),
    ]);
  }

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setUpgradeLevel(ShopUpgradeType type, int level) async {
    upgradeLevels[type] = level;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setInt('$_keyUpgradePrefix${type.name}', level);
  }

  Future<void> addOwnedItem(String itemId) async {
    ownedItemIds.add(itemId);
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setStringList(_keyOwnedItems, ownedItemIds.toList(growable: false));
  }

  Future<void> setEquippedItem(ShopCategory category, String? itemId) async {
    equippedByCategory[category] = itemId;
    final prefs = _prefs;
    if (prefs == null) return;
    final key = '$_keyEquippedPrefix${category.name}';
    if (itemId == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, itemId);
    }
  }
}
