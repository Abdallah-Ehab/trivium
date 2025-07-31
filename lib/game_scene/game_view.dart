import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/camera_feature/data/camera_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/entity/presentation/entity_renderer.dart';
import 'package:scratch_clone/game_scene/inspector_tools_provider.dart';
import 'package:scratch_clone/game_state/game_state.dart';

class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  bool _isPanning = false;
  final Set<String> _placedTilesThisDrag = <String>{};
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _gridPositionKey(Offset worldPosition) {
    final snapped = GridHelper.snapToGrid(worldPosition);
    return '${snapped.dx.toInt()}_${snapped.dy.toInt()}';
  }
  @override
  Widget build(BuildContext context) {
    final entityManager = context.watch<EntityManager>();
    final camera = entityManager.getActiveCamera();
    final gameState = context.watch<GameState>();
    final currentTool = context.read<InspectorToolsProvider>();
    return ChangeNotifierProvider.value(
      value: camera,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportSize =
              Size(constraints.maxWidth, constraints.maxHeight);
          final gameScreenSize = Size(camera.width, camera.height);

          WidgetsBinding.instance.addPostFrameCallback((_) {
            camera.setViewportSize(gameScreenSize);
          });

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (details) {
              _isPanning = false;
            },
            onScaleUpdate:(details) {
              if (currentTool.currentTool == ToolType.pan) {
                // Panning tool
                if (details.pointerCount == 1) {
                  if (!_isPanning) {
                    _isPanning = true;
                  }
                  camera.pan(-details.focalPointDelta / camera.zoom);
                } else if (details.pointerCount == 2) {
                  camera.setZoom(details.scale);
                }
              } else if (currentTool.currentTool == ToolType.draw) {
                // Drawing tool for drawing tiles
                if (details.pointerCount == 1) {
                  final worldPosition = camera.screenToWorld(details.localFocalPoint);
                  final snappedPosition = GridHelper.snapToGrid(worldPosition);
                  final positionKey = _gridPositionKey(worldPosition);
                  if (!_placedTilesThisDrag.contains(positionKey)) {
                    entityManager.copyActiveEntity(
                      snappedPosition,
                    );
                  }
                }
              }
              // For dragging tool, let individual entities handle their own dragging
            },
            child: Consumer<CameraEntity>(
              builder: (context, camera, child) {
                return Container(
                  width: gameScreenSize.width,
                  height: gameScreenSize.height,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 2),
                    color: Colors.transparent,
                  ),
                  child: ClipRect(
                    child: DragTarget<Entity>(
                      onAcceptWithDetails: (details) {
                        entityManager.addPrefabFromDrawerAtPosition(
                            details.data.name,
                            camera.screenToWorld(details.offset));
                      },
                      builder: (context, candidateData, rejectedData) => Stack(
                        children: [
                          CustomPaint(
                            size: gameScreenSize,
                            painter: GameGridPainter(
                              camera: camera,
                              viewportSize: gameScreenSize,
                            ),
                          ),
                          CustomPaint(
                            size: gameScreenSize,
                            painter: CameraBackgroundPainter(
                              camera: camera,
                              viewportSize: gameScreenSize,
                            ),
                          ),
                          //render entities here
                          ...entityManager
                              .getAllEntitiesSortedByLayerNumber()
                              .where(
                                  (entity) => _isEntityVisible(entity, camera))
                              .map((entity) => GameEntityRenderer(
                                    entity: entity,
                                    camera: camera,
                                    viewportSize: gameScreenSize,
                                    lights: entityManager.getLights() ?? [],
                                    gameState: gameState,
                                    entityManager: entityManager,
                                    onPanStart: () => _isPanning = false,
                                  )),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  bool _isEntityVisible(Entity entity, CameraEntity camera) {
    final entityRect = Rect.fromLTWH(
      entity.position.dx,
      entity.position.dy,
      entity.width + 200, // Add some padding for optimization
      entity.height + 200,
    );
    return camera.isRectVisible(entityRect);
  }
}

class GameGridPainter extends CustomPainter {
  final double gridSize;
  final CameraEntity camera;
  final Size viewportSize;

  GameGridPainter({
    this.gridSize = 100,
    required this.camera,
    required this.viewportSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Fill background with white
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );

    final paint = Paint()
      ..color = Colors.grey.withAlpha(100)
      ..strokeWidth = 1.0;

    final worldBounds = camera.getVisibleWorldBounds();

    // Calculate grid start positions
    final startX = (worldBounds.left / gridSize).floor() * gridSize;
    final startY = (worldBounds.top / gridSize).floor() * gridSize;
    final endX = (worldBounds.right / gridSize).ceil() * gridSize;
    final endY = (worldBounds.bottom / gridSize).ceil() * gridSize;

    // Draw vertical lines
    for (double x = startX; x <= endX; x += gridSize) {
      final screenX = (x - camera.position.dx) * camera.zoom;
      if (screenX >= 0 && screenX <= size.width) {
        canvas.drawLine(
          Offset(screenX, 0),
          Offset(screenX, size.height),
          paint,
        );
      }
    }

    // Draw horizontal lines
    for (double y = startY; y <= endY; y += gridSize) {
      final screenY = (y - camera.position.dy) * camera.zoom;
      if (screenY >= 0 && screenY <= size.height) {
        canvas.drawLine(
          Offset(0, screenY),
          Offset(size.width, screenY),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant GameGridPainter oldDelegate) {
    return camera != oldDelegate.camera ||
        viewportSize != oldDelegate.viewportSize;
  }
}


class GridHelper {
  static const double gridSize = 100.0;
  
  static Offset snapToGrid(Offset position) {
    return Offset(
      (position.dx / gridSize).round() * gridSize,
      (position.dy / gridSize).round() * gridSize,
    );
  }
}