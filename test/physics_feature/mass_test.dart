// Gravity used to be multiplied by mass, so a box with mass 5 fell five
// times as hard as a box with mass 1. Real gravity pulls everything the
// same way; mass only decides how much a push moves something.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/physics_feature/data/collider_component.dart';
import 'package:scratch_clone/physics_feature/data/rigid_body_component.dart';

/// A new, empty game for every test, so nothing leaks between tests.
late World world;
EntityManager get scene => world.entities;

Entity addBox(String name, {required double mass}) {
  final box = ActorEntity(
      name: name, tag: 'test', position: Offset.zero, rotation: 0)
    ..addComponent(RigidBodyComponent(mass: mass));
  scene.addEntity(EntityType.actors, name, box);
  return box;
}

/// Half a second of game steps.
void fallForHalfASecond() {
  for (var step = 1; step <= 30; step++) {
    world.step(Duration(microseconds: step * 1000000 ~/ 60));
  }
}

void main() {
  setUp(() => world = World());

  test('a heavy box and a light box fall the same distance', () {
    final light = addBox('light', mass: 1);
    final heavy = addBox('heavy', mass: 5);

    fallForHalfASecond();

    expect(light.position.dy, greaterThan(0)); // they did fall
    expect(heavy.position.dy, light.position.dy);
  });

  test('the same push moves a heavy box less', () {
    final lightBox = addBox('light', mass: 1);
    final heavyBox = addBox('heavy', mass: 5);
    final light = lightBox.getComponent<RigidBodyComponent>()!;
    final heavy = heavyBox.getComponent<RigidBodyComponent>()!;

    light.applyForce(lightBox, world, fx: 10);
    heavy.applyForce(heavyBox, world, fx: 10);

    // Both are in the air, so both get the same air drag; the heavy one
    // still moves a fifth as fast.
    expect(light.velocity.dx, greaterThan(0));
    expect(heavy.velocity.dx, closeTo(light.velocity.dx / 5, 1e-9));
  });

  test('a push checks the ground under the pushed box, not the selected one',
      () {
    // Before: Apply Force asked "is it on the ground?" about the entity
    // selected in the editor, so a box standing on the floor was pushed
    // like it was flying whenever a flying bird was selected.
    final box = addBox('box', mass: 1)..addComponent(ColliderComponent());
    final floor = ActorEntity(
        name: 'floor', tag: 'test', position: const Offset(0, 50), rotation: 0)
      ..addComponent(ColliderComponent(width: 500));
    scene.addEntity(EntityType.actors, 'floor', floor);
    final bird = addBox('bird', mass: 1)
      ..addComponent(ColliderComponent())
      ..position = const Offset(300, -300);
    scene.activeEntity = bird;

    final body = box.getComponent<RigidBodyComponent>()!;
    body.applyForce(box, world, fx: 10);

    expect(body.isGrounded, isTrue);
    expect(body.velocity.dx, closeTo(10 * body.friction, 1e-9)); // ground, not air
  });
}
