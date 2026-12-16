
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/interpreter/chain_runner.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/data/node_types.dart';
import 'package:scratch_clone/node_feature/presentation/output_node_widgets/branch_node_widget.dart';
import 'package:scratch_clone/save_load_project_feature.dart/json_helpers.dart';

class BranchNode extends OutputNode {
  BranchNode({
    super.position = Offset.zero,
  }) : super(
          image: 'assets/icons/branchNode.jpeg',
          connectionPoints: [],
          color: Colors.purple,
          width: 200,
          height: 100,
        ) {
    connectionPoints = [
      InputConnectionPoint(position: Offset.zero, width: 20, ownerNode: this),
      ConnectConnectionPoint(position: Offset.zero, isTop: false, width: 20, ownerNode: this),
    ];
  }

  /// A Branch is the start of a body: the nodes connected under it.
  final _chain = ChainRunner();

  @override
  StepResult run(Entity entity, Duration gameTime, World world) =>
      _chain.step(child, entity, gameTime, world);

  @override
  void reset() => _chain.reset();

  @override
  Widget buildNode() {
    return ChangeNotifierProvider.value(value: this,child: BranchNodeWidget(node: this),);
  }

  @override
  BranchNode copyWith({
    Offset? position,
    Color? color,
    double? width,
    double? height,
    NodeModel? parent,
    NodeModel? child,
    bool? isConnected,
    List<ConnectionPointModel>? connectionPoints,
  }) {
    final newNode = BranchNode(
      position: position ?? this.position,
    )
      ..parent = null
      ..child = null
      ..isConnected = isConnected ?? this.isConnected;

    newNode.connectionPoints = connectionPoints != null
        ? connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList()
        : this.connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList();

    return newNode;
  }


  @override
  BranchNode copy() => copyWith();

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map['type'] = 'BranchNode';
    return map;
  }

  static BranchNode fromJson(Map<String, dynamic> json) {
    final node = BranchNode(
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
