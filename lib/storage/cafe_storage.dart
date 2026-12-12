import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';

/// ハイスコア・コイン・ショップ強化・設定を永続化するストレージ
/// Web では localStorage、Android は SharedPreferences、iOS は UserDefaults を使用
class CafeStorage {
  static const String _keyHighScore = 'kingcafe_high_score_v1';
  static const String _keyCoins = 'kingcafe_coins_v1';
  static const String _keyBestStage = 'kingcafe_best_stage_v1';
  static const String _keySoundEnabled = 'kingcafe_sound_enabled_v1';
  static const String _keyAutoServe = 'kingcafe_auto_serve_v1';
  static const String _keyUpgradePrefix = 'kingcafe_upgrade_v1_';

  SharedPreferences? _prefs;

  int highScore = 0;
  int coins = 60; // 初回からブースターを体験できるウェルカムコイン
  int bestStage = 1;
  bool soundEnabled = true;
  bool autoServe = true;
  final Map<ShopUpgradeType, int> upgradeLevels = <ShopUpgradeType, int>{
    for (final type in ShopUpgradeType.values) type: 0,
  };

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      highScore = prefs.getInt(_keyHighScore) ?? 0;
      coins = prefs.getInt(_keyCoins) ?? 60;
      bestStage = prefs.getInt(_keyBestStage) ?? 1;
      soundEnabled = prefs.getBool(_keySoundEnabled) ?? true;
      autoServe = prefs.getBool(_keyAutoServe) ?? true;
      for (final type in ShopUpgradeType.values) {
        upgradeLevels[type] = prefs.getInt('$_keyUpgradePrefix${type.name}') ?? 0;
      }
    } catch (_) {
      // テスト環境や権限制限時でもクラッシュせずメモリ上で動作継続
    }
  }

  int levelOf(ShopUpgradeType type) => upgradeLevels[type] ?? 0;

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

  Future<void> setAutoServe(bool value) async {
    autoServe = value;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool(_keyAutoServe, value);
  }

  Future<void> setUpgradeLevel(ShopUpgradeType type, int level) async {
    upgradeLevels[type] = level;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setInt('$_keyUpgradePrefix${type.name}', level);
  }
}
