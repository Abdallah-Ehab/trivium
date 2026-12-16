// A World is one running game. Before, every game used the same shared
// EntityManager, so what one game did (spawned enemies, changed scores)
// was still there for the next one unless someone remembered to clear it.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/apply_force_node.dart';
import 'package:scratch_clone/node_feature/data/spawn_node/spawn_node_at_position.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/set_variable_node.dart';

ActorEntity actor(String name) =>
    ActorEntity(name: name, tag: 'test', position: Offset.zero, rotation: 0);

/// Adds a player whose script is Start → [node] to [world].
Entity addPlayer(World world, NodeModel node) {
  final script = NodeComponent();
  script.startNode!.connectNode(node);
  final player = actor('player')..addComponent(script);
  world.entities.addEntity(EntityType.actors, 'player', player);
  return player;
}

List<Entity> actorsIn(World world) =>
    world.entities.getEntitiesByType(EntityType.actors).values.toList();

void main() {
  test('a new world is empty: only the editor camera', () {
    final world = World();

    expect(world.entities.getEntitiesByType(EntityType.cameras).keys,
        ['mainCamera']);
    expect(actorsIn(world), isEmpty);
    expect(world.entities.prefabs, isEmpty);
    expect(world.entities.globalVariables, isEmpty);
    expect(world.errors.errors, isEmpty);
    expect(world.ui.uiElements, isEmpty);
  });

  test('what spawns in one world does not appear in another', () {
    final game = World();
    final otherGame = World();
    game.entities.addPrefab('enemy', actor('enemy'));
    addPlayer(game, SpawnAtNode(prefabName: 'enemy', x: 10, y: 20));

    game.step(Duration.zero); // the script asks for the spawn
    game.step(Duration.zero); // spawns happen at the end of a step

    expect(actorsIn(game).where((e) => e.name.startsWith('enemy')), isNotEmpty);
    expect(actorsIn(otherGame), isEmpty);
  });

  test('a global variable changes only in its own world', () {
    final game = World();
    final otherGame = World();
    game.entities.addGlobalVariable('score', 0.0);
    otherGame.entities.addGlobalVariable('score', 0.0);
    addPlayer(game, SetVariableNode(variableName: 'score', value: 10.0));

    game.step(Duration.zero);

    expect(game.entities.globalVariables['score'], 10.0);
    expect(otherGame.entities.globalVariables['score'], 0.0);
  });

  test('a broken node is reported to its own world only', () {
    final game = World();
    final otherGame = World();
    addPlayer(game, ApplyForceNode()); // no rigid body: it fails

    game.step(Duration.zero);

    expect(game.errors.errors, hasLength(1));
    expect(otherGame.errors.errors, isEmpty);
  });
}
