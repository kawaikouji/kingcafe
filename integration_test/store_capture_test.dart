import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kingcafe/game/cafe_game_controller.dart';
import 'package:kingcafe/main.dart';
import 'package:kingcafe/models/game_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('起動からStage 1クリアまで実機プレイ', (WidgetTester tester) async {
    await tester.pumpWidget(const StrawberryKingCafeApp());

    Future<void> pumpReal(int durationMs) async {
      final sw = Stopwatch()..start();
      while (sw.elapsedMilliseconds < durationMs) {
        await tester.pump(const Duration(milliseconds: 16));
        await Future<void>.delayed(const Duration(milliseconds: 14));
      }
    }

    Offset logicalToGlobal(Offset logical) {
      final box = tester.renderObject<RenderBox>(find.byType(CustomPaint).first);
      final local = Offset(
        logical.dx * box.size.width / CafeLayout.width,
        logical.dy * box.size.height / CafeLayout.height,
      );
      return box.localToGlobal(local);
    }

    // 1. タイトル画面を2秒表示
    await pumpReal(2000);

    // 2. TAP TO START をタップ → 遊び方モーダル落下
    await tester.tap(find.textContaining('TAP TO START'));
    await pumpReal(1800);

    // 3. ゲームスタートをタップ
    await tester.tap(find.textContaining('ゲームスタート'));
    await pumpReal(700);

    final screen = tester.widget<CafeGameScreen>(find.byType(CafeGameScreen));
    final CafeGameController controller = screen.controller;

    // 4. Stage 1 クリアまで自動でレシピ通りタップ
    int safety = 0;
    while (controller.phase == GamePhase.playing && safety < 200) {
      safety++;
      if (controller.isFever) {
        // FEVER中は任意食材1タップで即提供
        final pos = logicalToGlobal(CafeLayout.ingredientButtonRect(2).center);
        await tester.tapAt(pos);
        await pumpReal(320);
        continue;
      }

      if (controller.trayReadyToServe) {
        // トレイから上スワイプで提供
        final start = logicalToGlobal(CafeLayout.trayCenter);
        final end = logicalToGlobal(CafeLayout.trayCenter.translate(0, -110));
        await tester.flingFrom(start, end - start, 900);
        await pumpReal(380);
        continue;
      }

      final target = controller.activeTargetCustomer;
      if (target == null) {
        await pumpReal(150);
        continue;
      }

      final stepIndex = controller.traySteps.length;
      if (stepIndex < target.recipe.steps.length) {
        final ing = target.recipe.steps[stepIndex];
        final btnPos = logicalToGlobal(
          CafeLayout.ingredientButtonRect(ing.index).center,
        );
        await tester.tapAt(btnPos);
        await pumpReal(190);
      } else {
        await pumpReal(120);
      }
    }

    // 5. STAGE 1 CLEAR! 画面を3秒表示
    await pumpReal(3000);
    expect(controller.phase, GamePhase.stageClear);
  });
}
