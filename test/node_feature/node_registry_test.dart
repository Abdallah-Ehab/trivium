// Every node you can add from the node menu must load back from a saved
// project. Before the registry, While and Simple Condition nodes could be
// added and saved, but the project then failed to open.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/node_registry.dart';
import 'package:scratch_clone/node_feature/presentation/node_menu.dart';

/// Every node in the menu, with its label ("WHILE NODE", ...).
final menu = {
  for (final category in nodeMenu().values) ...category,
};

/// The node as a saved file has it: through a real JSON string.
Map<String, dynamic> save(NodeModel node) =>
    jsonDecode(jsonEncode(node.baseToJson())) as Map<String, dynamic>;

/// Loading gives plugs new ids (only value plugs keep theirs), so compare
/// saved nodes without plug ids.
Map<String, dynamic> withoutPlugIds(Map<String, dynamic> json) => {
      ...json,
      'connectionPoints': [
        for (final plug in json['connectionPoints'] as List)
          {...plug as Map<String, dynamic>}..remove('id'),
      ],
    };

void main() {
  test('every node in the menu has a loader', () {
    for (final MapEntry(key: node, value: label) in menu.entries) {
      expect(nodeFromJsonByType.keys, contains(save(node)['type']),
          reason: '$label can be added but not loaded');
    }
  });

  group('each node loads back the same', () {
    for (final MapEntry(key: node, value: label) in menu.entries) {
      test(label, () {
        final saved = save(node);

        final loaded = NodeModel.fromJson(saved);

        expect(loaded.runtimeType, node.runtimeType);
        expect(withoutPlugIds(save(loaded)), withoutPlugIds(saved));
      });
    }
  });

  test('the start node loads back', () {
    final loaded = NodeModel.fromJson(save(StartNode()));
    expect(loaded, isA<StartNode>());
  });

  test('an unknown node type is refused, not skipped', () {
    // Loading a project is all-or-nothing: it must fail loudly, so the
    // project isn't opened with a missing node.
    expect(() => NodeModel.fromJson({'type': 'TimeMachineNode'}),
        throwsA(isA<UnimplementedError>()));
  });

  test('a script using While and Simple Condition survives save and load',
      () {
    final script = NodeComponent();
    final whileNode = menu.keys.firstWhere((n) => save(n)['type'] == 'WhileNode');
    final condition =
        menu.keys.firstWhere((n) => save(n)['type'] == 'SimpleConditionNode');
    script.addNodeToWorkspace(whileNode);
    script.addNodeToWorkspace(condition);
    script.startNode!.connectNode(whileNode);

    final file = jsonDecode(jsonEncode(script.toJson())) as Map<String, dynamic>;
    final loaded = NodeComponent.fromJson(file);

    expect(loaded.workspaceNodes.map((n) => n.runtimeType),
        script.workspaceNodes.map((n) => n.runtimeType));
    expect(loaded.startNode!.child.runtimeType, whileNode.runtimeType);
  });
}
