import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'ads/cafe_ad_manager.dart';
import 'game/cafe_game_controller.dart';
import 'models/game_models.dart';
import 'painters/cafe_game_painter.dart';
import 'widgets/cafe_overlays.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // スマホ縦画面（9:16）固定
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: CafePalette.darkNavyDeep,
    ),
  );
  runApp(const StrawberryKingCafeApp());
}

class StrawberryKingCafeApp extends StatefulWidget {
  const StrawberryKingCafeApp({
    super.key,
    this.controller,
  });

  final CafeGameController? controller;

  @override
  State<StrawberryKingCafeApp> createState() => _StrawberryKingCafeAppState();
}

class _StrawberryKingCafeAppState extends State<StrawberryKingCafeApp> {
  late final CafeGameController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    final external = widget.controller;
    if (external != null) {
      _controller = external;
      _ownsController = false;
    } else {
      _controller = CafeGameController();
      _ownsController = true;
      unawaited(_controller.initialize());
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _controller.themeModeNotifier,
      builder: (BuildContext context, ThemeMode themeMode, _) {
        return MaterialApp(
          title: 'とれたて！いちごの王さまカフェ',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: CafePalette.hudPink,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: CafePalette.hudPink,
              brightness: Brightness.dark,
            ),
          ),
          home: CafeGameScreen(controller: _controller),
        );
      },
    );
  }
}

class CafeGameScreen extends StatefulWidget {
  const CafeGameScreen({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  State<CafeGameScreen> createState() => _CafeGameScreenState();
}

class _CafeGameScreenState extends State<CafeGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  CafeGameController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dtMicros = (elapsed - _lastElapsed).inMicroseconds;
    _lastElapsed = elapsed;
    if (dtMicros <= 0) return;
    _controller.update(dtMicros / 1000000.0);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _controller.sound.setBgmPaused(true);
      if (_controller.phase == GamePhase.playing) {
        _controller.pauseGame();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_controller.phase != GamePhase.paused) {
        _controller.sound.setBgmPaused(false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        return PopScope(
          canPop: _controller.phase == GamePhase.title,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;
            if (_controller.phase == GamePhase.shop) {
              _controller.closeShop();
            } else if (_controller.phase != GamePhase.title) {
              _controller.returnToTitle();
            }
          },
          child: child!,
        );
      },
      child: Scaffold(
        backgroundColor: CafePalette.darkNavyDeep,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: <Color>[
                Color(0xFF312E4F),
                CafePalette.darkNavy,
                CafePalette.darkNavyDeep,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: CafeLayout.width / CafeLayout.height,
                      child: _CafeViewport(controller: _controller),
                    ),
                  ),
                ),
                CafeBannerAdBar(adManager: _controller.ads),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 論理サイズ 360x640 にフィットし、タップ／上スワイプとオーバーレイを重ねるビューポート
class _CafeViewport extends StatelessWidget {
  const _CafeViewport({required this.controller});

  final CafeGameController controller;

  Offset _toLogical(Offset localPos, Size boxSize) {
    if (boxSize.width <= 0 || boxSize.height <= 0) return Offset.zero;
    return Offset(
      localPos.dx * CafeLayout.width / boxSize.width,
      localPos.dy * CafeLayout.height / boxSize.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxSize = Size(constraints.maxWidth, constraints.maxHeight);
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (PointerDownEvent e) {
                  final pos = _toLogical(e.localPosition, boxSize);
                  controller.handlePointerDown(e.pointer, pos);
                },
                onPointerMove: (PointerMoveEvent e) {
                  final pos = _toLogical(e.localPosition, boxSize);
                  controller.handlePointerMove(e.pointer, pos);
                },
                onPointerUp: (PointerUpEvent e) {
                  controller.handlePointerUp(e.pointer);
                },
                onPointerCancel: (PointerCancelEvent e) {
                  controller.handlePointerUp(e.pointer);
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: CafeGamePainter(controller: controller),
                    size: Size.infinite,
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: controller,
                builder: (BuildContext context, _) {
                  return IgnorePointer(
                    ignoring: controller.phase == GamePhase.playing,
                    child: CafeOverlayLayer(controller: controller),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
