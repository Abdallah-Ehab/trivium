import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/interpreter/chain_runner.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/node_types.dart';
import 'package:scratch_clone/node_feature/presentation/flow_control_node_widgets/while_node_widget.dart';
import 'package:scratch_clone/save_load_project_feature.dart/json_helpers.dart';

class WhileNode extends InputOutputNode {
  WhileNode({
    super.position,
   
  }) : super(
          image: 'assets/icons/while_node.png',
          color: Colors.cyan,
          width: 200,
          height: 200,
          connectionPoints: [],
        ) {
    connectionPoints = [
      InputConnectionPoint(position: Offset.zero, width: 50, ownerNode: this),
      OutputConnectionPoint(position: Offset.zero, width: 50, ownerNode: this),
      ConnectConnectionPoint(position: Offset.zero, isTop: true, width: 50, ownerNode: this),
      ConnectConnectionPoint(position: Offset.zero, isTop: false, width: 50, ownerNode: this),
    ];
  }

  final _body = ChainRunner();

  /// True while a pass through the body is still running (it has a Wait).
  bool _inPass = false;

  /// One pass through the body per game step, like Scratch's loops: the
  /// game keeps drawing while a loop runs, and a loop that never ends can't
  /// freeze it.
  @override
  StepResult run(Entity entity, Duration gameTime, World world) {
    if (input == null) {
      return Failed('WhileNode is missing a condition input.', this);
    }
    if (output == null) {
      return Failed('WhileNode is missing a statement output.', this);
    }

    if (!_inPass) {
      final condition = input!.execute(entity, gameTime, world);
      if (condition.errorMessage != null) {
        return Failed(condition.errorMessage!, input!);
      }
      if (condition.result is! bool) {
        return Failed('The While condition must give true or false.', this);
      }
      if (condition.result == false) return Done(child); // loop is over
      _inPass = true;
    }

    final pass = _body.step(output, entity, gameTime, world);
    if (pass is Done) {
      _inPass = false;
      return const Running(); // check the condition again next step
    }
    return pass;
  }

  @override
  void reset() {
    _inPass = false;
    _body.reset();
  }

  @override
  Widget buildNode() {
    return ChangeNotifierProvider.value(
      value: this,
      child: WhileNodeWidget(nodeModel: this),
    );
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
  NodeModel? input,
  NodeModel? output,
  List<ConnectionPointModel>? connectionPoints,
}) {
  final newNode = WhileNode(
    position: position ?? this.position,
  );

  newNode.isConnected = isConnected ?? this.isConnected;
  newNode.child = child ?? this.child?.copy();
  newNode.parent = null;
  newNode.input = null;
  newNode.output = null;

  newNode.connectionPoints = connectionPoints != null
      ? connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList()
      : this.connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList();

  return newNode;
}


  @override
  WhileNode copy() {
    return copyWith() as WhileNode;
  }

  @override
Map<String, dynamic> baseToJson() {
  final map = super.baseToJson();
  map['type'] = 'WhileNode';
  return map;
}

static WhileNode fromJson(Map<String, dynamic> json) {
  final node = WhileNode(
    position: OffsetJson.fromJson(json['position']),
  )
    ..id = json['id']
    ..isConnected = json['isConnected'] ?? false;

  node.connectionPoints = (json['connectionPoints'] as List)
      .map((e) => ConnectionPointModel.fromJson(e, node))
      .toList();

  return node;
}


}
