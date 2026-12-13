// Each kind of node, by the "type" name its toJson writes.
import 'package:scratch_clone/node_feature/data/flow_control_nodes/condition_group_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/else_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/if_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/simple_condition_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/while_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/add_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/div_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/mul_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/subtract_node.dart';
import 'package:scratch_clone/node_feature/data/object_property_nodes/get_property_node.dart';
import 'package:scratch_clone/node_feature/data/output_nodes/branch_node.dart';
import 'package:scratch_clone/node_feature/data/output_nodes/statement_group_node.dart';
import 'package:scratch_clone/node_feature/data/physics_related_nodes/collision_detection_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/apply_force_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/flip_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_for_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/move_towards_node.dart';
import 'package:scratch_clone/node_feature/data/player_transform_control_nodes/teleport_node.dart';
import 'package:scratch_clone/node_feature/data/spawn_node/destroy_entity_node.dart';
import 'package:scratch_clone/node_feature/data/spawn_node/spawn_node.dart';
import 'package:scratch_clone/node_feature/data/spawn_node/spawn_node_at_position.dart';
import 'package:scratch_clone/node_feature/data/time_related_nodes/wait_for_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/declare_list_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/declare_variable_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/decrement_variable_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/get_variable_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/incerement_variable_node.dart';
import 'package:scratch_clone/node_feature/data/variable_related_nodes/set_variable_node.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';

/// Rebuilds a node from its saved JSON.
typedef NodeFromJson = NodeModel Function(Map<String, dynamic> json);

/// How to load each kind of node, by the "type" its toJson writes.
///
/// When you add a node to the node menu, add it here too, or projects that
/// use it won't open. test/node_feature/node_registry_test.dart checks that
/// every node in the menu is here and loads back the same.
final Map<String, NodeFromJson> nodeFromJsonByType = {
  'StartNode': StartNode.fromJson,
  'MoveNode': MoveNode.fromJson,
  'IfNode': IfNode.fromJson,
  'ElseNode': ElseNode.fromJson,
  'DeclareVariableNode': DeclareVariableNode.fromJson,
  'ConditionGroupNode': ConditionGroupNode.fromJson,
  'StatementGroupNode': StatementGroupNode.fromJson,
  'SetVariableNode': SetVariableNode.fromJson,
  'TeleportNode': TeleportNode.fromJson,
  'GetPropertyFromEntityNode': GetPropertyFromEntityNode.fromJson,
  'WaitForNode': WaitForNode.fromJson,
  'ApplyForceNode': ApplyForceNode.fromJson,
  'BranchNode': BranchNode.fromJson,
  'SpawnAtNode': SpawnAtNode.fromJson,
  'GetVariableNode': GetVariableNode.fromJson,
  'AddNode': AddNode.fromJson,
  'SubtractNode': SubtractNode.fromJson,
  'DivideNode': DivideNode.fromJson,
  'MultiplyNode': MultiplyNode.fromJson,
  'DestroyEntityNode': DestroyEntityNode.fromJson,
  'DetectCollisionNode': DetectCollisionNode.fromJson,
  'IncrementVariableNode': IncrementVariableNode.fromJson,
  'DecrementVariableNode': DecrementVariableNode.fromJson,
  'MoveForSecondsNode': MoveForSecondsNode.fromJson,
  'SimpleFlipNode': SimpleFlipNode.fromJson,
  'MoveTowardsNode': MoveTowardsNode.fromJson,
  'SpawnEntityNode': SpawnEntityNode.fromJson,
  'DeclareListNode': DeclareListNode.fromJson,
  'SimpleConditionNode': SimpleConditionNode.fromJson,
  'WhileNode': WhileNode.fromJson,
};
