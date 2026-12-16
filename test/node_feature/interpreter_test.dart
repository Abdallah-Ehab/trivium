// How a node script runs, step by step. Each test builds a small script the
// way a user would in the node editor, runs it for some game steps (60 a
// second), and checks what the entity did.
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/else_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/if_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/simple_condition_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/while_node.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/output_nodes/branch_node.dart';
import 'package:scratch_clone/node_feature/data/output_nodes/statement_group_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/apply_force_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_for_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_node.dart';
import 'package:scratch_clone/node_feature/data/time_related_nodes/wait_for_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/incerement_variable_node.dart';

/// A new, empty game for every test, so nothing leaks between tests.
late World world;

/// Connects [nodes] one under the other, like snapping blocks together, and
/// returns the first one.
NodeModel chain(List<NodeModel> nodes) {
  for (var i = 0; i + 1 < nodes.length; i++) {
    nodes[i].connectNode(nodes[i + 1]);
  }
  return nodes.first;
}

/// A body for an If, Else or While: a Branch with [nodes] under it.
BranchNode body(List<NodeModel> nodes) => BranchNode()..connectNode(chain(nodes));

IfNode ifNode({SimpleConditionNode? condition, required BranchNode then}) {
  final node = IfNode()..connectOutput(then);
  if (condition != null) node.connectInput(condition);
  return node;
}

ElseNode elseNode(BranchNode then) => ElseNode()..connectOutput(then);

SimpleConditionNode isTrue(String a, String op, String b) => SimpleConditionNode(
    firstOperand: a, comparisonOperator: op, secondOperand: b);

/// A player whose script is Start → [nodes].
Entity player(List<NodeModel> nodes, {Map<String, dynamic>? variables}) {
  final script = NodeComponent();
  script.startNode!.connectNode(chain(nodes));
  final entity = ActorEntity(
      name: 'player', tag: 'test', position: Offset.zero, rotation: 0)
    ..addComponent(script);
  entity.variables.addAll(variables ?? {});
  return entity;
}

/// Runs [entity] for [steps] game steps, continuing from [from] steps.
void play(Entity entity, int steps, {int from = 0}) {
  for (var step = from + 1; step <= from + steps; step++) {
    entity.update(Duration(microseconds: step * 1000000 ~/ 60), world);
  }
}

void main() {
  setUp(() => world = World());

  group('If and Else', () {
    test('a true If runs only its own body, never the Else', () {
      // Before: the Else ran on every other step.
      final entity = player([
        ifNode(then: body([MoveNode(x: 1)])),
        elseNode(body([MoveNode(y: 100)])),
      ]);

      play(entity, 4);

      expect(entity.position, const Offset(4, 0));
    });

    test('a false If runs only the Else body', () {
      final entity = player([
        ifNode(condition: isTrue('1', '>', '2'), then: body([MoveNode(x: 1)])),
        elseNode(body([MoveNode(y: 100)])),
      ]);

      play(entity, 2);

      expect(entity.position, const Offset(0, 200));
    });

    test('the node after the If waits until the If body has finished', () {
      // Before: the If didn't wait for a Wait inside it.
      final entity = player([
        ifNode(then: body([WaitForNode(waitSeconds: 1)])),
        MoveNode(x: 1),
      ]);

      play(entity, 30); // half a second
      expect(entity.position.dx, 0);

      play(entity, 40, from: 30);
      expect(entity.position.dx, 1);
    });

    test('nodes after an If run in the same step', () {
      // Before: every finished If cost a whole step.
      final entity = player([
        ifNode(then: body([MoveNode(x: 1)])),
        ifNode(then: body([MoveNode(x: 10)])),
        MoveNode(x: 100),
      ]);

      play(entity, 1);

      expect(entity.position.dx, 111);
    });
  });

  group('waiting', () {
    test('Wait 1 second, then Move', () {
      final entity = player([WaitForNode(waitSeconds: 1), MoveNode(x: 1)]);

      play(entity, 55);
      expect(entity.position.dx, 0);

      play(entity, 10, from: 55);
      expect(entity.position.dx, 1);
    });

    test('a statement group waits for a Move For Seconds inside it', () {
      // Before: statement groups only knew how to wait for a Wait node.
      final group = StatementGroupNode(
          statements: [MoveForSecondsNode(dx: 60, duration: 1)]);
      final entity = player([
        IfNode()..connectOutput(group),
        MoveNode(y: 1),
      ]);

      play(entity, 30);

      expect(entity.position.dx, closeTo(29, 2)); // still moving...
      expect(entity.position.dy, 0); // ...so the node after it hasn't run
    });
  });

  group('While', () {
    test('loops once per step while the condition is true, then moves on', () {
      final entity = player([
        WhileNode()
          ..connectInput(isTrue('n', '<', '3'))
          ..connectOutput(body([IncrementVariableNode(variableName: 'n')])),
        MoveNode(x: 1),
      ], variables: {'n': 0.0});

      play(entity, 2);
      expect(entity.variables['n'], 2);
      expect(entity.position.dx, 0);

      play(entity, 2, from: 2);
      expect(entity.variables['n'], 3);
      expect(entity.position.dx, 1);
    });

    test('a loop that never ends does not freeze the game', () {
      // Before: While looped inside one step, so this never returned.
      final entity = player([
        WhileNode()
          ..connectInput(isTrue('1', '==', '1'))
          ..connectOutput(body([IncrementVariableNode(variableName: 'n')])),
      ], variables: {'n': 0.0});

      play(entity, 10);

      expect(entity.variables['n'], 10);
    }, timeout: const Timeout(Duration(seconds: 5)));
  });

  test('a broken node is reported with the node that broke', () {
    final broken = ApplyForceNode(); // no rigid body on the player
    final entity = player([
      ifNode(then: body([broken])),
    ]);

    play(entity, 3);

    expect(world.errors.errors, hasLength(1));
    expect(world.errors.errors.single.node, same(broken));
  });
}
