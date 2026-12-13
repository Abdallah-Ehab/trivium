import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/camera_feature/data/camera_entity.dart';
import 'package:scratch_clone/core/fixed_step_clock.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/entity/presentation/entity_renderer.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/ui_element/ui_elements_layer.dart';

class FullscreenGameView extends StatefulWidget {
  final VoidCallback onStop;

  const FullscreenGameView({
    super.key,
    required this.onStop,
  });

  @override
  State<FullscreenGameView> createState() => _FullscreenGameViewState();
}

class _FullscreenGameViewState extends State<FullscreenGameView>
    with TickerProviderStateMixin {
  late Ticker _ticker;
  // Runs the game at the same speed on 60 Hz and 120 Hz screens.
  final _clock = FixedStepClock();

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _ticker = createTicker((elapsed) {
      final entityManager = Provider.of<EntityManager>(context, listen: false);
      _clock.advance(elapsed, entityManager.update);
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  /// Stops the game loop first, so nothing moves while the editor puts the
  /// scene back (see TestGameLoop._startGame).
  void _stopGame() {
    _ticker.stop();
    widget.onStop();
  }

  @override
  Widget build(BuildContext context) {
    final entityManager = context.read<EntityManager>();
    final camera = entityManager.getActiveCamera();
    final gameState = context.read<GameState>();

    // The system back button (Android) stops the game like the Stop button,
    // instead of leaving with the game loop still running.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stopGame();
      },
      child: Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Fullscreen Game View
          SizedBox.expand(
            child: ChangeNotifierProvider.value(
              value: camera,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewportSize =
                      Size(constraints.maxWidth, constraints.maxHeight);
                  final gameScreenSize = Size(camera.width,camera.height);
                  // Update camera viewport size
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    camera.setViewportSize(gameScreenSize);
                  });

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: (details) {
                      // Handle touch input for gameplay
                    },
                    onScaleUpdate: (details) {
                      if (details.pointerCount == 1) {
                        // Single finger - can be used for camera pan in game mode
                        camera.pan(-details.focalPointDelta / camera.zoom);
                      } else if (details.pointerCount == 2) {
                        // Two fingers - zoom
                        camera.zoomAt(details.localFocalPoint, details.scale);
                      }
                    },
                    child: Consumer<CameraEntity>(
                      builder: (context, camera, child) {
                        return Container(
                          width: gameScreenSize.width,
                          height: gameScreenSize.height,
                          color: Colors.white, // Game background
                          child: ClipRect(
                            child: Stack(
                              children: [
                                CustomPaint(
                                  size: viewportSize,
                                  painter: CameraBackgroundPainter(
                                    camera: camera,
                                    viewportSize: gameScreenSize,
                                  ),
                                ),
                                ...entityManager
                                    .getAllEntitiesSortedByLayerNumber()
                                    .where((entity) =>
                                        _isEntityVisible(entity, camera))
                                    .map((entity) => GameEntityRenderer(
                                          entity: entity,
                                          camera: camera,
                                          viewportSize: gameScreenSize,
                                          lights:
                                              entityManager.getLights() ?? [],
                                          gameState: gameState,
                                          entityManager: entityManager,
                                        )),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),

         
          const UIElementsLayer(),

          // Stop button overlay
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(25),
              ),
              child: IconButton(
                icon: const Icon(Icons.stop, color: Colors.white, size: 30),
                onPressed: _stopGame,
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  bool _isEntityVisible(Entity entity, CameraEntity camera) {
    final entityRect = Rect.fromLTWH(
      entity.position.dx,
      entity.position.dy,
      entity.width + 200,
      entity.height + 200,
    );
    return camera.isRectVisible(entityRect);
  }
}
