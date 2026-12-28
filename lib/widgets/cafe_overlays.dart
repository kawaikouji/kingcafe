import 'package:material_ui/material_ui.dart';

import '../audio/sound_engine.dart';
import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import '../screens/settings_screen.dart';
import 'cafe_shop_modal.dart';

void _openSettingsScreen(BuildContext context, CafeGameController controller) {
  controller.sound.unlock();
  controller.sound.play(SoundEffect.uiTap);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SettingsScreen(controller: controller),
    ),
  );
}

/// 現在のゲームフェーズに応じたオーバーレイ画面を表示する統合ウィジェット
class CafeOverlayLayer extends StatelessWidget {
  const CafeOverlayLayer({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    switch (controller.phase) {
      case GamePhase.playing:
        return const SizedBox.shrink();
      case GamePhase.title:
        return CafeTitleOverlay(controller: controller);
      case GamePhase.howToPlay:
        return CafeHowToPlayOverlay(controller: controller);
      case GamePhase.paused:
        return CafePauseOverlay(controller: controller);
      case GamePhase.shop:
        return CafeShopModal(controller: controller);
      case GamePhase.stageClear:
        return CafeStageClearOverlay(controller: controller);
      case GamePhase.gameOver:
        return CafeGameOverOverlay(controller: controller);
    }
  }
}

/// タイトル画面オーバーレイ（TAP TO START）
class CafeTitleOverlay extends StatelessWidget {
  const CafeTitleOverlay({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            CafePalette.darkNavyDeep.withValues(alpha: 0.45),
            CafePalette.darkNavyDeep.withValues(alpha: 0.20),
            CafePalette.darkNavyDeep.withValues(alpha: 0.78),
          ],
          stops: const <double>[0.0, 0.48, 1.0],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Column(
          children: <Widget>[
            const SizedBox(height: 18),
            // タイトルエンブレム
            const _TitleLogoBanner(),
            const Spacer(),
            // メイン TAP TO START ボタン
            _CafePrimaryButton(
              label: '🍓 TAP TO START 🍓',
              onPressed: controller.openHowToPlay,
              gradientColors: const <Color>[
                CafePalette.hudPinkLight,
                CafePalette.hudPink,
                Color(0xFFE11D48),
              ],
            ),
            const SizedBox(height: 10),
            // サブボタン行（SHOP / 設定 / サウンド切替）
            Row(
              children: <Widget>[
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.shopping_cart_rounded,
                    label: 'SHOP',
                    onPressed: controller.openShop,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.settings_rounded,
                    label: '設定',
                    onPressed: () => _openSettingsScreen(context, controller),
                  ),
                ),
                const SizedBox(width: 8),
                _CafeIconToggleButton(
                  icon: controller.storage.soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  tooltip: controller.storage.soundEnabled ? 'SOUND ON' : 'SOUND OFF',
                  onPressed: controller.toggleSound,
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// ポーズモーダル
class CafePauseOverlay extends StatelessWidget {
  const CafePauseOverlay({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    return _CafeModalBackdrop(
      child: _CafeModalCard(
        title: 'PAUSE',
        subtitle: 'STAGE ${controller.stage} ・ ひとやすみ中☕',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _SettingToggleRow(
              icon: controller.storage.soundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              label: '効果音（サウンド）',
              value: controller.storage.soundEnabled,
              onToggle: controller.toggleSound,
            ),
            const SizedBox(height: 8),
            _SettingToggleRow(
              icon: Icons.flash_on_rounded,
              label: '完成時の自動提供',
              value: controller.storage.autoServe,
              onToggle: controller.toggleAutoServe,
            ),
            const SizedBox(height: 16),
            _CafePrimaryButton(
              label: '▶ RESUME（つづける）',
              onPressed: controller.resumeGame,
              gradientColors: const <Color>[
                CafePalette.boosterGreen,
                CafePalette.boosterGreenDark,
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.refresh_rounded,
                    label: 'RETRY',
                    onPressed: controller.retryCurrentStage,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.settings_rounded,
                    label: '設定',
                    onPressed: () => _openSettingsScreen(context, controller),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.home_rounded,
                    label: 'TITLE',
                    onPressed: controller.returnToTitle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ステージクリアモーダル
class CafeStageClearOverlay extends StatelessWidget {
  const CafeStageClearOverlay({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    return _CafeModalBackdrop(
      child: _CafeModalCard(
        title: '🎉 STAGE ${controller.stage} CLEAR!',
        subtitle: '大繁盛♪ お客さんみんな大喜び！',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _ResultMetricRow(label: 'SCORE', value: _fmtNum(controller.score)),
            _ResultMetricRow(
              label: 'PERFECT ORDER',
              value: '${controller.stagePerfects} 回',
            ),
            _ResultMetricRow(label: 'MAX COMBO', value: '${controller.maxCombo} 連続'),
            _ResultMetricRow(
              label: '獲得コイン（ボーナス込）',
              value: '+${_fmtNum(controller.stageEarnedCoins)} 🪙',
              highlight: true,
            ),
            const SizedBox(height: 14),
            _CafePrimaryButton(
              label: 'NEXT STAGE ${controller.stage + 1} ▶',
              onPressed: controller.nextStageWithAd,
              gradientColors: const <Color>[
                CafePalette.hudPinkLight,
                CafePalette.hudPink,
                Color(0xFFE11D48),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.shopping_cart_rounded,
                    label: 'SHOP',
                    onPressed: controller.openShop,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.home_rounded,
                    label: 'TITLE',
                    onPressed: controller.returnToTitle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ゲームオーバー／リザルトモーダル
class CafeGameOverOverlay extends StatelessWidget {
  const CafeGameOverOverlay({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    final reasonText = controller.gameOverReason == GameOverReason.tooManyAngry
        ? 'お客さんが3人おこって帰ってしまいました…'
        : 'タイムアップ！あと ${controller.stageConfig.targetOrders - controller.ordersCompleted} 組でした';

    return _CafeModalBackdrop(
      child: _CafeModalCard(
        title: 'GAME OVER',
        subtitle: reasonText,
        headerColors: const <Color>[Color(0xFF475569), CafePalette.darkNavy],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (controller.isNewHighScore) ...<Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: CafePalette.hudGold,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CafePalette.outlineBrown, width: 1.5),
                ),
                child: const Text(
                  '✨ NEW HIGH SCORE! ✨',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: CafePalette.textBrown,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            _ResultMetricRow(
              label: 'SCORE',
              value: _fmtNum(controller.score),
              highlight: true,
            ),
            _ResultMetricRow(
              label: 'HIGH SCORE',
              value: _fmtNum(controller.storage.highScore),
            ),
            _ResultMetricRow(
              label: '達成オーダー',
              value: '${controller.ordersCompleted} / ${controller.stageConfig.targetOrders}',
            ),
            _ResultMetricRow(label: 'MAX COMBO', value: '${controller.maxCombo} 連続'),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: controller.ads,
              builder: (BuildContext context, _) {
                if (!controller.canReviveWithAd ||
                    !controller.ads.isRewardedReady) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CafePrimaryButton(
                    label: '🎬 広告を見て復活！（+25秒）',
                    onPressed: () {
                      controller.reviveWithRewardedAd();
                    },
                    gradientColors: const <Color>[
                      Color(0xFF4ADE80),
                      Color(0xFF16A34A),
                    ],
                  ),
                );
              },
            ),
            _CafePrimaryButton(
              label: '🔁 RETRY（もういちど）',
              onPressed: controller.retryCurrentStageWithAd,
              gradientColors: const <Color>[
                CafePalette.hudPinkLight,
                CafePalette.hudPink,
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.shopping_cart_rounded,
                    label: 'SHOP',
                    onPressed: controller.openShop,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CafeSecondaryButton(
                    icon: Icons.home_rounded,
                    label: 'TITLE',
                    onPressed: controller.returnToTitle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleLogoBanner extends StatelessWidget {
  const _TitleLogoBanner();

  static const String _mainTitle = 'とれたて！\nいちごの王さまカフェ';
  static const TextStyle _mainTitleStyle = TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.6,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: CafePalette.hudGoldLight,
              ),
              const SizedBox(width: 5),
              Text(
                '👑 9:16 スピードスイーツカフェ 🍓',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: CafePalette.hudGoldLight,
                  letterSpacing: 0.6,
                  shadows: <Shadow>[
                    const Shadow(
                      color: CafePalette.outlineBrown,
                      offset: Offset(1, 1),
                      blurRadius: 1,
                    ),
                    const Shadow(
                      color: CafePalette.outlineBrown,
                      offset: Offset(-1, -1),
                      blurRadius: 1,
                    ),
                    Shadow(
                      color: CafePalette.darkNavyDeep.withValues(alpha: 0.9),
                      offset: const Offset(0, 2),
                      blurRadius: 5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: CafePalette.hudGoldLight,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              const Positioned(
                left: 2,
                top: 2,
                child: Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: CafePalette.hudGoldLight,
                ),
              ),
              const Positioned(
                right: 2,
                bottom: 4,
                child: Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: CafePalette.hudPinkLight,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: CustomPaint(
                  painter: const _TitleStrokePainter(
                    text: _mainTitle,
                    style: _mainTitleStyle,
                  ),
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.white,
                          Color(0xFFFFF1F2),
                          Color(0xFFFDA4AF),
                        ],
                        stops: <double>[0.0, 0.55, 1.0],
                      ).createShader(bounds);
                    },
                    child: const Text(
                      _mainTitle,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: _mainTitleStyle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TitleStrokePainter extends CustomPainter {
  const _TitleStrokePainter({
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    void paintLayer(Paint foreground, {Offset offset = Offset.zero}) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(color: null, foreground: foreground),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout(minWidth: size.width, maxWidth: size.width);
      painter.paint(canvas, offset);
    }

    // 1. ふんわりピンクの光彩
    paintLayer(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13.0
        ..strokeJoin = StrokeJoin.round
        ..color = CafePalette.hudPink.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0),
    );

    // 2. 立体ドロップシャドウ
    paintLayer(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeJoin = StrokeJoin.round
        ..color = CafePalette.darkNavyDeep.withValues(alpha: 0.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      offset: const Offset(0, 3.5),
    );

    // 3. 外側のゴールド縁取り
    paintLayer(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeJoin = StrokeJoin.round
        ..color = CafePalette.hudGold,
    );

    // 4. 内側のココアブラウン縁取り
    paintLayer(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2
        ..strokeJoin = StrokeJoin.round
        ..color = CafePalette.outlineBrown,
    );
  }

  @override
  bool shouldRepaint(covariant _TitleStrokePainter oldDelegate) {
    return oldDelegate.text != text || oldDelegate.style != style;
  }
}

/// TAP TO START 後に表示する遊び方モーダル
class CafeHowToPlayOverlay extends StatelessWidget {
  const CafeHowToPlayOverlay({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 580),
      curve: Curves.bounceOut,
      builder: (BuildContext context, double t, Widget? child) {
        final fade = (t * 2.5).clamp(0.0, 1.0);
        return ColoredBox(
          color: CafePalette.darkNavyDeep.withValues(alpha: 0.65 * fade),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Transform.translate(
                offset: Offset(0, (1.0 - t) * -380),
                child: Opacity(
                  opacity: fade,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: _CafeModalCard(
        title: '🍰 あそびかた',
        subtitle: 'レシピどおりにスイーツをつくろう！',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: CafePalette.hudGold.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              child: const Text(
                '1. お客さんの吹き出しレシピ順に下の4食材をタップ！\n'
                '2. ノーミス＆素早い提供で PERFECT コンボ倍率UP！\n'
                '3. 虹色FEVER満タンで10秒間 1タップ爆速パフェ＆3倍！\n'
                '4. コインで下部の3色ブースターを発動しよう！',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: CafePalette.textBrown,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _CafePrimaryButton(
              label: '🍓 ゲームスタート！ 🍓',
              onPressed: controller.startNewGame,
              gradientColors: const <Color>[
                CafePalette.hudPinkLight,
                CafePalette.hudPink,
                Color(0xFFE11D48),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: _CafeSecondaryButton(
                icon: Icons.home_rounded,
                label: 'タイトルへもどる',
                onPressed: controller.returnToTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CafeModalBackdrop extends StatelessWidget {
  const _CafeModalBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CafePalette.darkNavyDeep.withValues(alpha: 0.65),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: child,
        ),
      ),
    );
  }
}

class _CafeModalCard extends StatelessWidget {
  const _CafeModalCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.headerColors = const <Color>[CafePalette.hudPinkLight, CafePalette.hudPink],
  });

  final String title;
  final String subtitle;
  final Widget child;
  final List<Color> headerColors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: CafePalette.pastelCream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: CafePalette.hudGold, width: 3.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: headerColors,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFEF9C3),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _CafePrimaryButton extends StatelessWidget {
  const _CafePrimaryButton({
    required this.label,
    required this.onPressed,
    required this.gradientColors,
  });

  final String label;
  final VoidCallback onPressed;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: CafePalette.hudGold, width: 2.6),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: CafePalette.outlineBrown.withValues(alpha: 0.35),
              offset: const Offset(0, 3),
              blurRadius: 6,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onPressed,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CafeSecondaryButton extends StatelessWidget {
  const _CafeSecondaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFFBEB), CafePalette.spongeYellow],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CafePalette.hudGold, width: 2.0),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 17, color: CafePalette.darkNavy),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: CafePalette.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CafeIconToggleButton extends StatelessWidget {
  const _CafeIconToggleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFFFFFBEB), CafePalette.spongeYellow],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CafePalette.hudGold, width: 2.0),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onPressed,
              child: Center(
                child: Icon(icon, size: 19, color: CafePalette.darkNavy),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  const _SettingToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onToggle,
  });

  final IconData icon;
  final String label;
  final bool value;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CafePalette.pinkShelf, width: 1.5),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: CafePalette.hudPink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: CafePalette.textBrown,
              ),
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: value ? CafePalette.boosterGreenDark : const Color(0xFF94A3B8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value ? 'ON' : 'OFF',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtNum(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final revIdx = s.length - i;
    buf.write(s[i]);
    if (revIdx > 1 && revIdx % 3 == 1) {
      buf.write(',');
    }
  }
  return buf.toString();
}

class _ResultMetricRow extends StatelessWidget {
  const _ResultMetricRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF6B4236),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: highlight ? 16 : 13.5,
              fontWeight: FontWeight.w900,
              color: highlight ? CafePalette.hudPink : CafePalette.textBrown,
            ),
          ),
        ],
      ),
    );
  }
}
