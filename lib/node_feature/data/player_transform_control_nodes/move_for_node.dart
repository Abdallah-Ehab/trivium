
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/connection_point_model.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';
import 'package:scratch_clone/node_feature/presentation/player_transform_node_widgets/move_for_node_widget.dart';
import 'package:scratch_clone/save_load_project_feature.dart/json_helpers.dart';

class MoveForSecondsNode extends NodeModel {
  double dx;
  double dy;
  double duration;
  
  // Track time between updates like WaitForNode does
  Duration? _lastUpdate;
  double _accumulatedTime = 0.0;
  
  MoveForSecondsNode({
    this.dx = 0.0,
    this.dy = 0.0,
    this.duration = 1.0,
    super.position = Offset.zero,
  }) : super(
          image: 'assets/icons/moveNode.png',
          connectionPoints: [],
          color: Colors.purple,
          width: 200,
          height: 120,
        ) {
    connectionPoints = [
      ConnectConnectionPoint(position: Offset.zero, isTop: true, width: 20, ownerNode: this),
      ConnectConnectionPoint(position: Offset.zero, isTop: false, width: 20, ownerNode: this),
    ];
  }

  @override
  StepResult run(Entity entity, Duration gameTime, World world) {
    // The first step only notes the time; moving starts on the next one.
    if (_lastUpdate == null) {
      _lastUpdate = gameTime;
      _accumulatedTime = 0.0;
      return const Running();
    }

    final deltaSeconds = (gameTime - _lastUpdate!).inMicroseconds / 1e6;
    _lastUpdate = gameTime;

    entity.move(x: dx * deltaSeconds, y: dy * deltaSeconds);
    _accumulatedTime += deltaSeconds;

    if (_accumulatedTime >= duration) return Done(child);
    return const Running();
  }

  void setDx(double value) {
    dx = value;
    notifyListeners();
  }

  void setDy(double value) {
    dy = value;
    notifyListeners();
  }

  void setDuration(double value) {
    duration = value;
    notifyListeners();
  }

  @override
  void reset() {
    _accumulatedTime = 0.0;
    _lastUpdate = null;
  }

  @override
  Widget buildNode() {
    return ChangeNotifierProvider.value(
      value: this,
      child: MoveForSecondsNodeWidget(node: this),
    );
  }

  @override
  MoveForSecondsNode copyWith({
    Offset? position,
    Color? color,
    double? width,
    double? height,
    bool? isConnected,
    NodeModel? child,
    NodeModel? parent,
    List<ConnectionPointModel>? connectionPoints,
    double? dx,
    double? dy,
    double? duration,
  }) {
    final newNode = MoveForSecondsNode(
      dx: dx ?? this.dx,
      dy: dy ?? this.dy,
      duration: duration ?? this.duration,
    )
      ..position = position ?? this.position
      ..isConnected = isConnected ?? this.isConnected
      ..child = null
      ..parent = null;

    newNode.connectionPoints = connectionPoints != null
        ? connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList()
        : this.connectionPoints.map((cp) => cp.copyWith(ownerNode: newNode)).toList();

    return newNode;
  }

  @override
  MoveForSecondsNode copy() => copyWith();

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map['type'] = 'MoveForSecondsNode';
    map['dx'] = dx;
    map['dy'] = dy;
    map['duration'] = duration;
    return map;
  }

  static MoveForSecondsNode fromJson(Map<String, dynamic> json) {
    final moveNode = MoveForSecondsNode(
      dx: (json['dx'] as num).toDouble(),
      dy: (json['dy'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
      position: OffsetJson.fromJson(json['position']),
    )
      ..id = json['id']
      ..isConnected = json['isConnected'] ?? false;

    moveNode.connectionPoints = (json['connectionPoints'] as List)
        .map((e) => ConnectionPointModel.fromJson(e, moveNode))
        .toList();

    return moveNode;
  }
}