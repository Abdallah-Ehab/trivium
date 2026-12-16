// A broken node fails on every game step. Before, each failure was a new
// error and a new red message, 60 a second, so the messages never stopped.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/game_error.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/apply_force_node.dart';

/// A new, empty game for every test, so nothing leaks between tests.
late World world;
GameErrorManager get errors => world.errors;

/// An entity whose script is Start → Apply Force, with no rigid body, so
/// the Apply Force node fails ("RigidBodyComponent not found").
Entity brokenPlayer(String name) {
  final script = NodeComponent();
  script.startNode!.connectNode(ApplyForceNode());
  return ActorEntity(
      name: name, tag: 'test', position: Offset.zero, rotation: 0)
    ..addComponent(script);
}

/// Runs [entities] for one second of game steps.
void playOneSecond(List<Entity> entities) {
  for (var step = 1; step <= 60; step++) {
    for (final entity in entities) {
      entity.update(Duration(microseconds: step * 1000000 ~/ 60), world);
    }
  }
}

void main() {
  setUp(() => world = World());

  test('a broken node running for a second is one error', () {
    playOneSecond([brokenPlayer('player')]);

    expect(errors.errors, hasLength(1));
    expect(errors.errors.single.message, 'RigidBodyComponent not found');
  });

  test('the editor is told once, not 60 times', () {
    // Every notification made the editor queue another red message.
    var notifications = 0;
    void count() => notifications++;
    errors.addListener(count);
    addTearDown(() => errors.removeListener(count));

    playOneSecond([brokenPlayer('player')]);

    expect(notifications, 1);
  });

  test('two different broken nodes are two errors', () {
    playOneSecond([brokenPlayer('player'), brokenPlayer('enemy')]);

    expect(errors.errors, hasLength(2));
  });

  test('a new run reports the problem again', () {
    final player = brokenPlayer('player');
    playOneSecond([player]);

    errors.clearErrors(); // what Play does
    playOneSecond([player]);

    expect(errors.errors, hasLength(1));
  });
}
