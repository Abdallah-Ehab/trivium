import 'package:scratch_clone/node_feature/data/flow_control_nodes/condition_group_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/else_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/if_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/simple_condition_node.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/while_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/add_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/div_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/mul_node.dart';
import 'package:scratch_clone/node_feature/data/math_nodes/subtract_node.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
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

/// The nodes you can add from the node menu, by category, with their labels.
///
/// The menu shows these nodes and copies one when you drag it into a script.
/// Returns new nodes on every call, so two menus never share a node.
///
/// Every node here must also be in nodeFromJsonByType (node_registry.dart),
/// or projects that use it won't open; a test checks this.
Map<String, Map<NodeModel, String>> nodeMenu() => {
      'Flow Control': {
        IfNode(): "IF NODE",
        ElseNode(): "ELSE NODE",
        WhileNode(): "WHILE NODE",
        StatementGroupNode(statements: []): "STATEMENT GROUP",
        ConditionGroupNode(logicSequence: []): "CONDITION GROUP",
        SimpleConditionNode(): "SIMPLE CONDITION",
        DetectCollisionNode(): "DETECT COLLISION",
        BranchNode(): 'BRANCH NODE',
      },
      'Player Transform': {
        TeleportNode(): "TELEPORT NODE",
        MoveNode(): "MOVE NODE",
        MoveForSecondsNode(): 'MOVE FOR NODE',
        ApplyForceNode(): "APPLY FORCE NODE",
        SimpleFlipNode(): "FLIP NODE",
        WaitForNode(): "WAIT FOR NODE",
        MoveTowardsNode(): "MOVE TOWARDS",
      },
      'Variables': {
        DeclareVariableNode(): "DECLARE VARIABLE",
        SetVariableNode(): "SET VARIABLE",
        DeclareListNode(): "DECLARE LIST",
        GetVariableNode(): 'GET VARIABLE',
      },
      'Entities': {
        GetPropertyFromEntityNode(): "GET PROPERTY FROM ENTITY",
        SpawnEntityNode(): "SPAWN ENTITY",
        SpawnAtNode(): "SPAWN AT LOCATION",
        DestroyEntityNode(): "DESTROY ENTITY",
      },
      'Math': {
        AddNode(): "ADD NODE",
        SubtractNode(): "SUBTRACT NODE",
        MultiplyNode(): "MULTIPLY NODE",
        DivideNode(): "DIVIDE NODE",
        IncrementVariableNode(): 'INCREMENT NODE',
        DecrementVariableNode(): 'DECREMENT NODE',
      },
    };
