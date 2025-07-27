import 'dart:developer';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/animation_editor/data/sketch_model.dart';
import 'package:scratch_clone/animation_feature/data/animation_controller_component.dart';
import 'package:scratch_clone/animation_feature/data/animation_track.dart';
import 'package:scratch_clone/camera_feature/data/camera_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/entity/data/light_entity.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/physics_feature/data/collider_component.dart';
import 'package:scratch_clone/physics_feature/presentation/collider_widget.dart';

class GameEntityRenderer extends StatefulWidget {
  final Entity entity;
  final CameraEntity camera;
  final Size viewportSize;
  final List<Entity> lights;
  final GameState gameState;
  final EntityManager entityManager;
  final VoidCallback? onPanStart;

  const GameEntityRenderer({
    super.key,
    required this.entity,
    required this.camera,
    required this.viewportSize,
    required this.lights,
    required this.gameState,
    required this.entityManager,
    this.onPanStart,
  });

  @override
  State<GameEntityRenderer> createState() => _GameEntityRendererState();
}

class _GameEntityRendererState extends State<GameEntityRenderer> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.entity,
      child: Consumer2<Entity, CameraEntity>(
        builder: (context, entity, camera, child) {
          final screenPosition = camera.worldToScreen(entity.position);
          final collider = entity.getComponent<ColliderComponent>();
          final Offset colliderScreenPosition;
          if (collider != null) {
            colliderScreenPosition = camera.worldToScreen(collider.offset);
          }
          return Positioned(
            left: screenPosition.dx,
            top: screenPosition.dy,
            child: Transform.scale(
              scale: camera.zoom,
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: () {
                  if (widget.gameState.isPlaying) {
                    entity.setVariableXToValueY('ontap', true);
                    Future.delayed(const Duration(milliseconds: 50), () {
                      entity.setVariableXToValueY('ontap', false);
                    });
                  } else {
                    widget.entityManager.activeEntity = entity;
                  }
                },
                onPanStart: (details) {
                  if (!widget.gameState.isPlaying) {
                    _isDragging = true;
                    widget.onPanStart?.call();
                  }
                },
                onPanUpdate: (details) {
                  if (!widget.gameState.isPlaying && _isDragging) {
                    // Convert screen delta to world delta
                    final worldDelta = details.delta / camera.zoom;
                    final newPosition = entity.position + worldDelta;

                    entity.teleport(dx: newPosition.dx, dy: newPosition.dy);
                  }
                },
                onPanEnd: (details) {
                  _isDragging = false;
                },
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..rotateZ(entity.rotation * math.pi/180)
                    ..scale(
                      entity.isFlippedX ? -1.0 : 1.0, // Horizontal flip
                      entity.isFlippedY ? -1.0 : 1.0, // Vertical flip
                    ),
                  child: EntityContentRenderer(
                    entity: entity,
                    lights: widget.lights,
                    gameState : widget.gameState,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class EntityContentRenderer extends StatelessWidget {
  final Entity entity;
  final List<Entity> lights;
  final GameState gameState;
  const EntityContentRenderer({
    super.key,
    required this.entity,
    required this.lights,
    required this.gameState
  });

  @override
  Widget build(BuildContext context) {
    final animationController =
        entity.getComponent<AnimationControllerComponent>();
    final colliderComponent = entity.getComponent<ColliderComponent>();

    Widget animationWidget;
    if (animationController != null) {
      animationWidget = ChangeNotifierProvider.value(
        value: animationController,
        child: Consumer<AnimationControllerComponent>(
          builder: (context, value, child) {
            final frames = animationController
                .animationTracks[animationController.currentAnimationTrack.name]
                ?.frames;

            final keyFrame = (frames != null && frames.isNotEmpty)
                ? frames[animationController.currentFrame]
                : KeyFrame(
                  sketches: [],);

            return CustomPaint(
              painter: EntityPainter(keyFrame: keyFrame,trackPosition :animationController.currentAnimationTrack.position,),
              size: Size(entity.width, entity.height),
            );
          },
        ),
      );
    } else {
      if (entity is LightEntity) {
        animationWidget = Container(
          width: entity.width,
          height: entity.height,
          decoration: BoxDecoration(
              gradient: RadialGradient(
                  colors: [(entity as LightEntity).color, Colors.transparent]),
              shape: BoxShape.circle),
          child: Center(child: Icon(Icons.lightbulb)),
        );
      } else {
        animationWidget = Container(
          width: entity.width,
          height: entity.height,
          color: Colors.blue,
        );
      }
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main entity content with lights
        LightingConsumer(
          entity: entity,
          lights: lights,
          child: animationWidget,
        ),
        // collider widget here
        if (colliderComponent != null && !gameState.isPlaying)
          ChangeNotifierProvider.value(
            value: colliderComponent,
            child: Consumer<ColliderComponent>(
              builder: (context, value, child) {
                return Positioned(
                  top: value.offset.dy,
                  left: value.offset.dx,
                  child: ColliderWidget(
                    width: value.width,
                    height: value.height,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}


class EntityPainter extends CustomPainter {
  final KeyFrame keyFrame;
  final Offset trackPosition;

  EntityPainter({
    required this.keyFrame,
    required this.trackPosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (keyFrame.sketches.isEmpty && keyFrame.image == null) return;

    // Define editor canvas size
    const double editorWidth = 600.0;
    const double editorHeight = 600.0;

    // Compute scale from editor size to entity size
    double scaleX = size.width / editorWidth;
    double scaleY = size.height / editorHeight;

    // Scale the animation track position to entity space
    final Offset scaledTrackOffset = Offset(
      trackPosition.dx * scaleX,
      trackPosition.dy * scaleY,
    );

    // Draw sketches
    for (var sketch in keyFrame.sketches) {
      for (int i = 0; i < sketch.points.length - 1; i++) {
        final p1 = Offset(
              sketch.points[i].dx * scaleX,
              sketch.points[i].dy * scaleY,
            ) +
            scaledTrackOffset;

        final p2 = Offset(
              sketch.points[i + 1].dx * scaleX,
              sketch.points[i + 1].dy * scaleY,
            ) +
            scaledTrackOffset;

        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = sketch.color
            ..strokeWidth = sketch.strokeWidth * scaleX
            ..style = PaintingStyle.stroke,
        );
      }
    }

    // Draw image if present
    if (keyFrame.image != null) {
      final image = keyFrame.image!;
      final imageRect = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );

      final dstRect = Rect.fromLTWH(
        scaledTrackOffset.dx,
        scaledTrackOffset.dy,
        size.width,
        size.height,
      );

      canvas.drawImageRect(
        image,
        imageRect,
        dstRect,
        Paint()..filterQuality = FilterQuality.none,
      );
    }else if (keyFrame.sketches.isEmpty) {
      // Draw the PlaceHolder
      final paint = Paint()
        ..color = Colors.grey
        ..style = PaintingStyle.fill;
      
      final rect = Rect.fromLTWH(
        scaledTrackOffset.dx,
        scaledTrackOffset.dy,
        size.width,
        size.height,
      );
      
      canvas.drawRect(rect, paint);
      
     // draw X shape thingy for the placeHolder
      final strokePaint = Paint()
        ..color = Colors.grey
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(
        Offset(scaledTrackOffset.dx, scaledTrackOffset.dy),
        Offset(scaledTrackOffset.dx + size.width, scaledTrackOffset.dy + size.height),
        strokePaint,
      );
      canvas.drawLine(
        Offset(scaledTrackOffset.dx + size.width, scaledTrackOffset.dy),
        Offset(scaledTrackOffset.dx, scaledTrackOffset.dy + size.height),
        strokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper class to to calculate light stuff
class LightingCalculator {
  static Offset getEntityCenter(Entity entity) {
    return Offset(
      entity.position.dx + entity.width / 2,
      entity.position.dy + entity.height / 2,
    );
  }

  static double getDistance(Entity entity1, Entity entity2) {
    final center1 = getEntityCenter(entity1);
    final center2 = getEntityCenter(entity2);
    return (center1 - center2).distance;
  }

  static List<LightEntity> getRelevantLights(Entity entity, List<Entity> lights) {
    final entityCenter = getEntityCenter(entity);
    
    return lights
        .whereType<LightEntity>()
        .where((light) {
          final lightCenter = getEntityCenter(light);
          final distance = (entityCenter - lightCenter).distance;
          // Use the light's radius as the threshold (no extra buffer needed)
          return distance <= light.radius;
        })
        .toList();
  }

  static Color calculateLightingColor(Entity entity, List<LightEntity> lights) {
    if (lights.isEmpty) return Colors.transparent;

    final entityCenter = getEntityCenter(entity);
    Color finalLightColor = Colors.transparent;

    for (var lightEntity in lights) {
      final lightCenter = getEntityCenter(lightEntity);
      final distance = (entityCenter - lightCenter).distance;

      if (distance > lightEntity.radius) continue;

      double intensityFactor = (1 - (distance / lightEntity.radius)) * lightEntity.intensity;
      finalLightColor = Color.alphaBlend(
        lightEntity.color.withAlpha((intensityFactor * 255).toInt()),
        finalLightColor,
      );
    }

    return finalLightColor;
  }
}

Widget applyLightingToEntity({
  required Widget child,
  required Entity entity,
  required List<Entity> lights,
}) {
  if (entity is LightEntity) return child;

  final relevantLights = LightingCalculator.getRelevantLights(entity, lights);
  final lightingColor = LightingCalculator.calculateLightingColor(entity, relevantLights);

  if (lightingColor.toARGB32() == 0.0) return child;

  return ClipRRect(
    child: ColorFiltered(
      colorFilter: ColorFilter.mode(lightingColor, BlendMode.modulate),
      child: child,
    ),
  );
}

class LightingConsumer extends StatelessWidget {
  final Entity entity;
  final List<Entity> lights;
  final Widget child;

  const LightingConsumer({
    super.key,
    required this.entity,
    required this.lights,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (lights.isEmpty) {
      return child;
    }

    // Get lights that could potentially affect this entity
    final relevantLights = lights
        .whereType<LightEntity>()
        .where((light) {
          final distance = LightingCalculator.getDistance(entity, light);
          return distance <= light.radius + 200;
        })
        .toList();

    if (relevantLights.isEmpty) {
      return child;
    }

    return MultiProvider(
      providers: relevantLights
          .map((light) => ChangeNotifierProvider.value(value: light))
          .toList(),
      child: Consumer<Entity>(
        builder: (context, _, __) {
          return applyLightingToEntity(
            child: child,
            entity: entity,
            lights: lights,
          );
        },
      ),
    );
  }
}
