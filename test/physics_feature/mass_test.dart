// Gravity used to be multiplied by mass, so a box with mass 5 fell five
// times as hard as a box with mass 1. Real gravity pulls everything the
// same way; mass only decides how much a push moves something.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/physics_feature/data/rigid_body_component.dart';

EntityManager get scene => EntityManager();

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
    scene.update(Duration(microseconds: step * 1000000 ~/ 60));
  }
}

void main() {
  setUp(() => scene.clearProject());

  test('a heavy box and a light box fall the same distance', () {
    final light = addBox('light', mass: 1);
    final heavy = addBox('heavy', mass: 5);

    fallForHalfASecond();

    expect(light.position.dy, greaterThan(0)); // they did fall
    expect(heavy.position.dy, light.position.dy);
  });

  test('the same push moves a heavy box less', () {
    final light = addBox('light', mass: 1).getComponent<RigidBodyComponent>()!;
    final heavy = addBox('heavy', mass: 5).getComponent<RigidBodyComponent>()!;

    light.applyForce(fx: 10);
    heavy.applyForce(fx: 10);

    expect(light.velocity.dx, 10);
    expect(heavy.velocity.dx, 2);
  });
}
