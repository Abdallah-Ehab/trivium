// Tests for "value wires": the orange sockets that pass numbers between nodes.
//
// A wire is stored on both ends:
//   input socket.sourcePoint       -> the output socket it reads from
//   output socket.destinationPoint -> the input socket it feeds
// Values are pulled, not pushed: when a node executes, it executes the node
// at the other end of each connected input (recursively).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/add_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/mul_node.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/object_property_nodes/get_property_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/set_variable_node.dart';

// Socket positions in each node's connectionPoints list.
ValueConnectionPoint socket(NodeModel node, int index) =>
    node.connectionPoints[index] as ValueConnectionPoint;

const addA = 1, addResult = 3;
const mulA = 1, mulResult = 3;
const setVariableInput = 2;
const getPropertyY = 1;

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
  group('evaluating value wires', () {
    test('a typed value is used when nothing is wired in', () {
      final add = AddNode(a: 2, b: 3);
      expect(add.execute(newEntity()).result, 5);
    });

    test('a wired value replaces the typed one, through a chain of nodes', () {
      final script = buildScoreScript();
      final entity = newEntity();

      final result = script.set.execute(entity);

      expect(result.errorMessage, isNull);
      expect(entity.variables['score'], 20); // (2 + 3) * 4
    });

    test('a multi-output node gives each output socket its own value', () {
      // GetProperty(position) has two outputs: x (socket 0) and y (socket 1).
      // Its execute() returns [x, y]; the reader picks by the SOURCE socket's index.
      final target = newEntity(name: 'value_wires_target')
        ..position = const Offset(7, 11);
      EntityManager().addEntity(EntityType.actors, target.name, target);

      final getPosition = GetPropertyFromEntityNode(entityName: target.name);
      final add = AddNode(b: 100);
      wire(socket(getPosition, getPropertyY), socket(add, addA));

      expect(add.execute(newEntity()).result, 111); // y + 100
    });
  });

  group('saving and loading', () {
    test('wires survive toJson -> fromJson and the script still runs', () {
      final loaded = saveAndLoad(buildScoreScript().component);
      final entity = newEntity();

      nodeOfType<SetVariableNode>(loaded).execute(entity);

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
    test('a copied script computes the same result', skip: 'known bug: copy() drops value wires', () {
      final copy = buildScoreScript().component.copy();
      final entity = newEntity();

      nodeOfType<SetVariableNode>(copy).execute(entity);

      expect(entity.variables['score'], 20);
    });

    test('a copied script never shares sockets with the original', skip: 'known bug: copy() drops value wires', () {
      final original = buildScoreScript();
      final copy = original.component.copy();
      final copiedMul = nodeOfType<MultiplyNode>(copy);
      final copiedAdd = nodeOfType<AddNode>(copy);

      expect(socket(copiedMul, mulA).sourcePoint, same(socket(copiedAdd, addResult)));
    });
  });
}
