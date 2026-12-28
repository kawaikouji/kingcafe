import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// AdMob（バナー・インタースティシャル・リワード）を統括管理するマネージャ
///
/// 本番ユニットIDは `--dart-define` で差し替え可能。未指定時は Google 公式テストIDを使用する。
/// スクリーンショット撮影時は `--dart-define=HIDE_ADS=true` で広告を非表示にできる。
class CafeAdManager extends ChangeNotifier {
  CafeAdManager({this.enabledOverride});

  static const bool hideAdsForScreenshot =
      bool.fromEnvironment('HIDE_ADS', defaultValue: false);

  static const String _androidBannerProdId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER',
    defaultValue: 'ca-app-pub-7015028172777494/3102336597',
  );
  static const String _androidBannerTestId =
      'ca-app-pub-3940256099942544/6300978111';

  static const String _iosBannerId = String.fromEnvironment(
    'ADMOB_IOS_BANNER',
    defaultValue: 'ca-app-pub-3940256099942544/2934735716',
  );
  static const String _androidInterstitialProdId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL',
    defaultValue: 'ca-app-pub-7015028172777494/7196448090',
  );
  static const String _androidInterstitialTestId =
      'ca-app-pub-3940256099942544/1033173712';

  static const String _iosInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL',
    defaultValue: 'ca-app-pub-3940256099942544/4411468910',
  );
  static const String _androidRewardedProdId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED',
    defaultValue: 'ca-app-pub-7015028172777494/2794168651',
  );
  static const String _androidRewardedTestId =
      'ca-app-pub-3940256099942544/5224354917';

  static const String _iosRewardedId = String.fromEnvironment(
    'ADMOB_IOS_REWARDED',
    defaultValue: 'ca-app-pub-3940256099942544/1712485313',
  );

  final bool? enabledOverride;

  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool _initialized = false;
  bool _disposed = false;
  int _stageEndCounter = 0;
  DateTime? _lastInterstitialShownAt;

  /// 全画面広告の前後で BGM を一時停止／再開するためのコールバック
  VoidCallback? onBeforeFullScreenAd;
  VoidCallback? onAfterFullScreenAd;

  bool get isSupported {
    if (enabledOverride != null) return enabledOverride!;
    if (hideAdsForScreenshot || kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  BannerAd? get bannerAd => _bannerLoaded ? _bannerAd : null;
  bool get isBannerLoaded => _bannerLoaded && _bannerAd != null;
  bool get isRewardedReady => _rewardedAd != null;

  String get _bannerUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _iosBannerId
      : (kReleaseMode ? _androidBannerProdId : _androidBannerTestId);

  String get _interstitialUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _iosInterstitialId
      : (kReleaseMode ? _androidInterstitialProdId : _androidInterstitialTestId);

  String get _rewardedUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _iosRewardedId
      : (kReleaseMode ? _androidRewardedProdId : _androidRewardedTestId);

  Future<void> initialize() async {
    if (_initialized || !isSupported || _disposed) return;
    _initialized = true;
    try {
      await MobileAds.instance.initialize();
      if (_disposed) return;
      _loadBanner();
      _loadInterstitial();
      _loadRewarded();
    } catch (_) {
      // テスト環境やプラグイン未初期化時は安全に無視
    }
  }

  void _loadBanner() {
    if (!isSupported || _disposed) return;
    _bannerAd?.dispose();
    _bannerLoaded = false;

    final banner = BannerAd(
      adUnitId: _bannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          if (_disposed) {
            ad.dispose();
            return;
          }
          _bannerLoaded = true;
          notifyListeners();
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          if (_disposed) return;
          _bannerAd = null;
          _bannerLoaded = false;
          notifyListeners();
        },
      ),
    );
    _bannerAd = banner;
    unawaited(banner.load());
  }

  void _loadInterstitial() {
    if (!isSupported || _disposed) return;
    unawaited(
      InterstitialAd.load(
        adUnitId: _interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            if (_disposed) {
              ad.dispose();
              return;
            }
            _interstitialAd = ad;
          },
          onAdFailedToLoad: (LoadAdError error) {
            _interstitialAd = null;
          },
        ),
      ),
    );
  }

  void _loadRewarded() {
    if (!isSupported || _disposed) return;
    unawaited(
      RewardedAd.load(
        adUnitId: _rewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            if (_disposed) {
              ad.dispose();
              return;
            }
            _rewardedAd = ad;
            notifyListeners();
          },
          onAdFailedToLoad: (LoadAdError error) {
            _rewardedAd = null;
            notifyListeners();
          },
        ),
      ),
    );
  }

  /// ステージ終了後（次ステージ／リトライ時）に2回に1回・45秒間隔でインタースティシャルを表示
  void maybeShowInterstitialOnTransition({required VoidCallback onCompleted}) {
    if (!isSupported) {
      onCompleted();
      return;
    }

    _stageEndCounter++;
    final now = DateTime.now();
    final cooldownOk = _lastInterstitialShownAt == null ||
        now.difference(_lastInterstitialShownAt!).inSeconds >= 45;
    final ad = _interstitialAd;

    if (_stageEndCounter % 2 != 0 || !cooldownOk || ad == null) {
      if (ad == null) _loadInterstitial();
      onCompleted();
      return;
    }

    _interstitialAd = null;
    _lastInterstitialShownAt = now;
    onBeforeFullScreenAd?.call();

    bool finished = false;
    void finishOnce() {
      if (finished) return;
      finished = true;
      onAfterFullScreenAd?.call();
      _loadInterstitial();
      onCompleted();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        ad.dispose();
        finishOnce();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        ad.dispose();
        finishOnce();
      },
    );

    try {
      ad.show();
    } catch (_) {
      ad.dispose();
      finishOnce();
    }
  }

  /// リワード広告を表示し、報酬獲得条件を満たした場合のみ `onRewarded` を実行
  Future<bool> showRewardedAd({required VoidCallback onRewarded}) async {
    final ad = _rewardedAd;
    if (!isSupported || ad == null) {
      _loadRewarded();
      return false;
    }

    _rewardedAd = null;
    notifyListeners();
    onBeforeFullScreenAd?.call();

    final completer = Completer<bool>();
    bool rewarded = false;

    void completeOnce(bool result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
      onAfterFullScreenAd?.call();
      _loadRewarded();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        if (rewarded) {
          onRewarded();
        }
        completeOnce(rewarded);
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        completeOnce(false);
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          rewarded = true;
        },
      );
    } catch (_) {
      ad.dispose();
      completeOnce(false);
    }

    return completer.future;
  }

  @override
  void dispose() {
    _disposed = true;
    _bannerAd?.dispose();
    _bannerAd = null;
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _rewardedAd?.dispose();
    _rewardedAd = null;
    super.dispose();
  }
}

/// 画面下部に配置する AdMob バナーバー（ロード完了時のみ表示）
class CafeBannerAdBar extends StatelessWidget {
  const CafeBannerAdBar({
    super.key,
    required this.adManager,
  });

  final CafeAdManager adManager;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: adManager,
      builder: (BuildContext context, _) {
        final banner = adManager.bannerAd;
        if (banner == null) {
          return const SizedBox.shrink();
        }
        return Container(
          width: double.infinity,
          color: const Color(0xFF111C30),
          alignment: Alignment.center,
          padding: const EdgeInsets.only(top: 4, bottom: 2),
          child: SizedBox(
            width: banner.size.width.toDouble(),
            height: banner.size.height.toDouble(),
            child: AdWidget(ad: banner),
          ),
        );
      },
    );
  }
}
