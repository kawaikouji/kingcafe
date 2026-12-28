import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kingcafe/game/cafe_game_controller.dart';
import 'package:kingcafe/main.dart';
import 'package:kingcafe/models/game_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ストア用スクリーンショット撮影', (WidgetTester tester) async {
    await tester.pumpWidget(const StrawberryKingCafeApp());

    Future<void> pumpMs(int ms) async {
      final steps = (ms / 16).ceil();
      for (int i = 0; i < steps; i++) {
        await tester.pump(const Duration(milliseconds: 16));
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

    await pumpMs(600);
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot('01_title');

    // 遊び方モーダル
    await tester.tap(find.textContaining('TAP TO START'));
    await pumpMs(750);
    await binding.takeScreenshot('02_howtoplay');

    // ゲーム開始
    await tester.tap(find.textContaining('ゲームスタート'));
    await pumpMs(500);

    final screen = tester.widget<CafeGameScreen>(find.byType(CafeGameScreen));
    final CafeGameController controller = screen.controller;

    bool capturedPlaying = false;
    bool capturedFever = false;
    int safety = 0;

    while (controller.phase == GamePhase.playing && safety < 220) {
      safety++;
      if (controller.isFever) {
        final pos = logicalToGlobal(CafeLayout.ingredientButtonRect(2).center);
        await tester.tapAt(pos);
        await pumpMs(220);
        if (!capturedFever) {
          capturedFever = true;
          await binding.takeScreenshot('04_fever');
        }
        continue;
      }

      if (controller.trayReadyToServe) {
        final start = logicalToGlobal(CafeLayout.trayCenter);
        final end = logicalToGlobal(CafeLayout.trayCenter.translate(0, -110));
        await tester.flingFrom(start, end - start, 900);
        await pumpMs(320);
        if (!capturedPlaying && controller.ordersCompleted >= 3) {
          capturedPlaying = true;
          await binding.takeScreenshot('03_playing_combo');
        }
        continue;
      }

      final target = controller.activeTargetCustomer;
      if (target == null) {
        await pumpMs(120);
        continue;
      }

      final stepIndex = controller.traySteps.length;
      if (stepIndex < target.recipe.steps.length) {
        final ing = target.recipe.steps[stepIndex];
        final btnPos = logicalToGlobal(
          CafeLayout.ingredientButtonRect(ing.index).center,
        );
        await tester.tapAt(btnPos);
        await pumpMs(120);
      } else {
        await pumpMs(100);
      }
    }

    // ステージクリア
    await pumpMs(500);
    await binding.takeScreenshot('05_stage_clear');

    // ショップ画面
    controller.openShop();
    await pumpMs(400);
    await binding.takeScreenshot('06_shop');

    // クリーンアップ
    controller.sound.stopBgm();
    controller.sound.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
