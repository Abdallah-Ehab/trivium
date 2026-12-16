// Tests for "value wires": the orange sockets that pass numbers between nodes.
//
// A wire is stored on both ends:
//   input socket.sourcePoint       -> the output socket it reads from
//   output socket.destinationPoint -> the input socket it feeds
// Values are pulled, not pushed: when a node executes, it executes the node
// at the other end of each connected input (recursively).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/add_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/mul_node.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/object_property_nodes/get_property_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/teleport_node.dart';
import 'package:scratch_clone/node_feature/data/spawn_node/spawn_node_at_position.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/get_variable_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/set_variable_node.dart';

// Socket positions in each node's connectionPoints list.
/// A new, empty game for every test, so nothing leaks between tests.
late World world;

ValueConnectionPoint socket(NodeModel node, int index) =>
    node.connectionPoints[index] as ValueConnectionPoint;

const addA = 1, addB = 2, addResult = 3;
const mulA = 1, mulResult = 3;
const setVariableInput = 2;
const getPropertyX = 0, getPropertyY = 1;
const getVariableOutput = 0;
const teleportX = 1, teleportY = 2;
const spawnAtY = 3;

/// Adds an actor that Get Property nodes can find by name, at (7, 11).
ActorEntity addTargetActor(String name) {
  final target = newEntity(name: name)..position = const Offset(7, 11);
  world.entities.addEntity(EntityType.actors, target.name, target);
  return target;
}

/// Connects an output socket to an input socket, the way dropping a wire in
/// the editor does.
void wire(ValueConnectionPoint from, ValueConnectionPoint to) {
  (from.ownerNode as dynamic).connectValue(from, to);
  from.isConnected = true;
  to.isConnected = true;
}

ActorEntity newEntity({String name = 'player'}) => ActorEntity(
      name: name,
      tag: 'test',
      position: Offset.zero,
      rotation: 0,
    )..addVariable(name: 'score', value: 0);

/// Builds the script  (2 + 3) * 4 -> score  inside a NodeComponent.
/// Add has both operands typed in; Multiply gets `a` from Add and has b = 4 typed.
({NodeComponent component, AddNode add, MultiplyNode mul, SetVariableNode set})
    buildScoreScript() {
  final add = AddNode(a: 2, b: 3);
  final mul = MultiplyNode(b: 4);
  final set = SetVariableNode(variableName: 'score');
  wire(socket(add, addResult), socket(mul, mulA));
  wire(socket(mul, mulResult), socket(set, setVariableInput));

  final component = NodeComponent();
  component.workspaceNodes.addAll([add, mul, set]);
  return (component: component, add: add, mul: mul, set: set);
}

T nodeOfType<T extends NodeModel>(NodeComponent component) =>
    component.workspaceNodes.whereType<T>().single;

/// What the save file does: toJson, then through a real JSON string, then fromJson.
NodeComponent saveAndLoad(NodeComponent component) {
  final json = jsonDecode(jsonEncode(component.toJson()));
  return NodeComponent.fromJson(json as Map<String, dynamic>);
}

void main() {
  setUp(() => world = World());

  group('evaluating value wires', () {
    test('a typed value is used when nothing is wired in', () {
      final add = AddNode(a: 2, b: 3);
      expect(add.execute(newEntity(), null, world).result, 5);
    });

    test('a wired value replaces the typed one, through a chain of nodes', () {
      final script = buildScoreScript();
      final entity = newEntity();

      final result = script.set.execute(entity, null, world);

      expect(result.errorMessage, isNull);
      expect(entity.variables['score'], 20); // (2 + 3) * 4
    });

    test('a multi-output node gives each output socket its own value', () {
      // GetProperty(position) has two outputs: x (socket 0) and y (socket 1).
      // Its execute() returns [x, y]; the reader picks by the SOURCE socket's index.
      final target = newEntity(name: 'value_wires_target')
        ..position = const Offset(7, 11);
      world.entities.addEntity(EntityType.actors, target.name, target);

      final getPosition = GetPropertyFromEntityNode(entityName: target.name);
      final add = AddNode(b: 100);
      wire(socket(getPosition, getPropertyY), socket(add, addA));

      expect(add.execute(newEntity(), null, world).result, 111); // y + 100
    });
  });

  group('saving and loading', () {
    test('wires survive toJson -> fromJson and the script still runs', () {
      final loaded = saveAndLoad(buildScoreScript().component);
      final entity = newEntity();

      nodeOfType<SetVariableNode>(loaded).execute(entity, null, world);

      expect(entity.variables['score'], 20);
    });

    test('loaded wires connect the loaded sockets to each other', () {
      final loaded = saveAndLoad(buildScoreScript().component);
      final add = nodeOfType<AddNode>(loaded);
      final mul = nodeOfType<MultiplyNode>(loaded);

      expect(socket(mul, mulA).sourcePoint, same(socket(add, addResult)));
      expect(socket(add, addResult).destinationPoint, same(socket(mul, mulA)));
      expect(socket(mul, mulA).isConnected, isTrue);
    });

    test('an unwired socket has no source or destination after loading', () {
      final loaded = saveAndLoad(buildScoreScript().component);
      final add = nodeOfType<AddNode>(loaded);

      expect(socket(add, addA).sourcePoint, isNull);
      expect(socket(add, addA).destinationPoint, isNull);
    });

    test('an old file where an unwired socket names itself still loads clean', () {
      // Before the fix, loading pointed every unwired socket at itself and
      // saving wrote that out as destinationPointid == its own id.
      final json = jsonDecode(jsonEncode(buildScoreScript().component.toJson()))
          as Map<String, dynamic>;
      final addJson = (json['workspaceNodes'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((node) => node['type'] == 'AddNode');
      final aSocketJson = (addJson['connectionPoints'] as List)[addA] as Map;
      aSocketJson['destinationPointid'] = aSocketJson['id'];

      final add = nodeOfType<AddNode>(NodeComponent.fromJson(json));

      expect(socket(add, addA).destinationPoint, isNull);
    });
  });

  group('copying (prefabs)', () {
    test('a copied script computes the same result', () {
      final copy = buildScoreScript().component.copy();
      final entity = newEntity();

      nodeOfType<SetVariableNode>(copy).execute(entity, null, world);

      expect(entity.variables['score'], 20);
    });

    test('a copied script never shares sockets with the original', () {
      final original = buildScoreScript();
      final copy = original.component.copy();
      final copiedMul = nodeOfType<MultiplyNode>(copy);
      final copiedAdd = nodeOfType<AddNode>(copy);

      expect(socket(copiedMul, mulA).sourcePoint, same(socket(copiedAdd, addResult)));
    });

    test('a copied output plug feeds the copy, not the original', () {
      final original = buildScoreScript();
      final copy = original.component.copy();
      final copiedAdd = nodeOfType<AddNode>(copy);
      final copiedMul = nodeOfType<MultiplyNode>(copy);

      expect(socket(copiedAdd, addResult).destinationPoint,
          same(socket(copiedMul, mulA)));
    });

    test('disconnecting a wire in a copy leaves the original wired', () {
      // Before: the copy's output plug still pointed into the original
      // script, so disconnecting it cut the original's wire.
      final original = buildScoreScript();
      final copy = original.component.copy();

      socket(nodeOfType<AddNode>(copy), addResult).disconnect();

      expect(socket(original.mul, mulA).sourcePoint,
          same(socket(original.add, addResult)));
      final entity = newEntity();
      original.set.execute(entity, null, world);
      expect(entity.variables['score'], 20);
    });

    test('a copy of a copy still works (prefab spawned from a copied entity)', () {
      final copyOfCopy = buildScoreScript().component.copy().copy();
      final entity = newEntity();

      nodeOfType<SetVariableNode>(copyOfCopy).execute(entity, null, world);

      expect(entity.variables['score'], 20);
    });
  });

  group('reading a plug (read / readNumber)', () {
    test('an unwired plug gives nothing', () {
      expect(AddNode().valuePlug(addA).read(newEntity(), world), isNull);
      expect(AddNode().valuePlug(addA).readNumber(newEntity(), world), isNull);
    });

    test('the plug the wire comes FROM decides which value is unpacked', () {
      // Wire Get Property's top plug (x = 7) into Add's bottom input (b).
      // The old Spawn At logic would have unpacked item 2 (y = 11) here.
      final target = addTargetActor('read_target_x_into_b');
      final getPosition = GetPropertyFromEntityNode(entityName: target.name);
      final add = AddNode(a: 100);
      wire(socket(getPosition, getPropertyX), socket(add, addB));

      expect(add.execute(newEntity(), null, world).result, 107); // 100 + x
    });

    test('a wire that carries no number falls back to the typed value', () {
      final entity = newEntity()..addVariable(name: 'label', value: 'hello');
      final getLabel = GetVariableNode(variableName: 'label');
      final add = AddNode(a: 2, b: 3);
      wire(socket(getLabel, getVariableOutput), socket(add, addA));

      expect(add.execute(entity, null, world).result, 5); // 'hello' is not a number
    });
  });

  group('nodes that read plugs', () {
    test('Spawn At unpacks by the plug the wire comes from', () {
      // Before: wiring x into Spawn At's y plug spawned at the player's y.
      final target = addTargetActor('spawn_target');
      world.entities.addPrefab(
          'value_wires_bullet', newEntity(name: 'value_wires_bullet'));
      final getPosition = GetPropertyFromEntityNode(entityName: target.name);
      final spawn = SpawnAtNode(prefabName: 'value_wires_bullet', x: 50);
      wire(socket(getPosition, getPropertyX), socket(spawn, spawnAtY));

      spawn.execute(newEntity(), null, world);
      world.step(Duration.zero); // spawns happen at end of frame

      final bullets = world.entities
          .getEntitiesByType(EntityType.actors)
          .values
          .where((e) => e.name.startsWith('value_wires_bullet'));
      expect(bullets.single.position, const Offset(50, 7)); // y = player's x
    });

    test('Set Variable stores the unpacked number, not a list', () {
      // Before: the variable became [100] instead of 100.
      final target = addTargetActor('set_variable_target')..width = 100;
      final getWidth = GetPropertyFromEntityNode(
          entityName: target.name, selectedProperty: Property.width);
      final set = SetVariableNode(variableName: 'score');
      wire(socket(getWidth, getPropertyX), socket(set, setVariableInput));
      final entity = newEntity();

      set.execute(entity, null, world);

      expect(entity.variables['score'], 100);
    });

    test('Set Variable still reports a failure from the wired node', () {
      final getMissing = GetVariableNode(variableName: 'not_declared');
      final set = SetVariableNode(variableName: 'score');
      wire(socket(getMissing, getVariableOutput), socket(set, setVariableInput));

      final result = set.execute(newEntity(), null, world);

      expect(result.errorMessage, contains('not_declared'));
    });

    test('Set Variable uses the typed value when nothing is wired in', () {
      final set = SetVariableNode(variableName: 'score', value: 42);
      final entity = newEntity();

      set.execute(entity, null, world);

      expect(entity.variables['score'], 42);
    });

    test('Teleport moves to the wired x and y', () {
      final target = addTargetActor('teleport_target');
      final getPosition = GetPropertyFromEntityNode(entityName: target.name);
      final teleport = TeleportNode();
      wire(socket(getPosition, getPropertyX), socket(teleport, teleportX));
      wire(socket(getPosition, getPropertyY), socket(teleport, teleportY));
      final entity = newEntity();

      teleport.execute(entity, null, world);

      expect(entity.position, const Offset(7, 11));
    });
  });
}
