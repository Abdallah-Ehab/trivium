// The game must run at the same speed on every screen. Before the fixed
// step clock, the game took one step per screen frame, so on a 120 Hz phone
// everything moved and fell twice as fast as on a 60 Hz laptop.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/core/fixed_step_clock.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_node.dart';
import 'package:scratch_clone/physics_feature/data/rigid_body_component.dart';

/// A new, empty game for every test, so nothing leaks between tests.
late World world;
EntityManager get scene => world.entities;

/// Plays the scene for [seconds] on a screen running at [hz], the way the
/// full-screen game view does.
void play({required int hz, double seconds = 1}) {
  final clock = FixedStepClock();
  for (var frame = 1; frame <= seconds * hz; frame++) {
    clock.advance(
        Duration(microseconds: (frame * 1000000 / hz).round()), world.step);
  }
}

Entity addActor(String name) {
  final entity =
      ActorEntity(name: name, tag: 'test', position: Offset.zero, rotation: 0);
  scene.addEntity(EntityType.actors, name, entity);
  return entity;
}

/// Where an entity ends up after one second on a [hz] screen.
Offset positionAfterOneSecond(int hz, void Function(Entity) setUp) {
  world = World();
  final entity = addActor('player');
  setUp(entity);
  play(hz: hz);
  return entity.position;
}

void fallingBox(Entity entity) => entity.addComponent(RigidBodyComponent());

void movingPlayer(Entity entity) {
  final script = NodeComponent();
  script.startNode!.connectNode(MoveNode(x: 5));
  entity.addComponent(script);
}

void main() {
  test('a falling box falls the same distance at 60 and 120 Hz', () {
    final at60 = positionAfterOneSecond(60, fallingBox);
    final at120 = positionAfterOneSecond(120, fallingBox);

    expect(at60.dy, greaterThan(0)); // it did fall
    expect(at120, at60);
  });

  test('a falling box falls the same distance at 30 and 144 Hz', () {
    expect(positionAfterOneSecond(144, fallingBox),
        positionAfterOneSecond(30, fallingBox));
  });

  test('a Move x: 5 script moves 300 pixels a second on any screen', () {
    for (final hz in [30, 60, 120, 144]) {
      expect(positionAfterOneSecond(hz, movingPlayer).dx, 300,
          reason: 'at $hz Hz');
    }
  });
}
