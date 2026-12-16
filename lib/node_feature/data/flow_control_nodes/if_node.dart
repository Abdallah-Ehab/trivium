import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/interpreter/chain_runner.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/else_node.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/node_types.dart';
import 'package:scratch_clone/node_feature/presentation/flow_control_node_widgets/if_node_widget.dart';
import 'package:scratch_clone/save_load_project_feature.dart/json_helpers.dart';

//Todo the if node will have 4 connection points (input, output, connect,connect)
//the input will be red and it's for the conditions
// the output will be green and it's for statements that will be executed when condition is true
// the connect point is for what ever nodes come after the if stamtements may be an else statement too
class IfNode extends InputOutputNode {
  IfNode({super.position = Offset.zero})
      : super(
          image: 'assets/icons/ifNode.png',
          color: Colors.green,
          width: 200,
          height: 100,
          connectionPoints: []){
          connectionPoints= [
            InputConnectionPoint(position: Offset.zero, width: 30,ownerNode: this),
            OutputConnectionPoint(position: Offset.zero, width: 30,ownerNode: this),
            ConnectConnectionPoint(
                position: Offset.zero, isTop: true, width: 30,ownerNode: this),
            ConnectConnectionPoint(
                position: Offset.zero, isTop: false, width: 30,ownerNode: this),
          ];
          }
          

  /// Runs the If body or the Else body, across as many steps as it needs.
  final _body = ChainRunner();

  /// Which body this pass chose (true: the If body, false: the Else body),
  /// or null before the condition is checked.
  bool? _conditionWasTrue;

  /// The Else connected under this If, if there is one.
  ElseNode? get _else => child is ElseNode ? child as ElseNode : null;

  @override
  StepResult run(Entity entity, Duration gameTime, World world) {
    if (_conditionWasTrue == null) {
      if (input == null) {
        _conditionWasTrue = true; // no condition: always run the body
      } else {
        final condition = input!.execute(entity, gameTime, world);
        if (condition.errorMessage != null) {
          return Failed(condition.errorMessage!, input!);
        }
        if (condition.result is! bool) {
          return Failed('The If condition must give true or false.', this);
        }
        _conditionWasTrue = condition.result as bool;
      }
    }

    final chosenBody = _conditionWasTrue! ? output : _else?.output;
    return switch (_body.step(chosenBody, entity, gameTime, world)) {
      // Skip over the Else: it belongs to this If.
      Done() => Done(_else != null ? _else!.child : child),
      final other => other,
    };
  }

  @override
  void reset() {
    _conditionWasTrue = null;
    _body.reset();
  }

  @override
  Widget buildNode() {
    return ChangeNotifierProvider.value(
        value: this, child: IfNodeWidget(nodeModel: this));
  }

 @override
NodeModel copyWith({
  Offset? position,
  Color? color,
  double? width,
  double? height,
  bool? isConnected,
  NodeModel? child,
  NodeModel? parent,
  List<ConnectionPointModel>? connectionPoints,
}) {
  final newNode = IfNode(position: position ?? this.position);

  newNode.isConnected = isConnected ?? this.isConnected;
  newNode.child = null;
  newNode.parent = null;
  newNode.input = null;
  newNode.output = null;

  newNode.connectionPoints = connectionPoints != null
      ? connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList()
      : this.connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList();

  return newNode;
}


  @override
  IfNode copy() {
    return copyWith() as IfNode;
  }

  static IfNode fromJson(Map<String, dynamic> json) {
    final ifNode = IfNode(
      position: OffsetJson.fromJson(json['position']),
    )
      ..id = json['id']
      ..width = (json['width'] as num).toDouble()
      ..height = (json['height'] as num).toDouble()
      ..isConnected = json['isConnected'] as bool
      ..child = null
      ..parent = null;

    ifNode.connectionPoints = (json['connectionPoints'] as List)
        .map((e) {
          if (e['isTop'] == null) return ConnectionPointModel.fromJson(e, ifNode);
          return ConnectionPointModel.fromJson(e, ifNode);
        })
        .toList();

    return ifNode;
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map['type'] = 'IfNode';
    return map;
  }
}
