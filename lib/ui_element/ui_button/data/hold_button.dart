import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/ui_element/ui_button/data/button_types.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/button_config_dialog.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

class UIButtonElement extends UIElement with ChangeNotifier {
  String? entityName;
  String variableName;
  dynamic valueToSet;
  String? label;
  Color? color;
  bool allowGlobals;
  bool _onCooldown = false;
  ButtonType buttonType;
  
  UIButtonElement({
    this.entityName,
    this.variableName = '',
    this.valueToSet = true,
    this.label,
    this.color,
    this.allowGlobals = false,
    super.alignment = Alignment.centerLeft,
    super.type = UIElementType.button,
    this.buttonType = ButtonType.normal
  });

  Duration get activeDuration {
    switch (buttonType) {
      case ButtonType.fast:
        return Duration(milliseconds: 100);
      case ButtonType.long:
        return Duration(seconds: 1);
      case ButtonType.instant:
        return Duration.zero;
      case ButtonType.normal:
        return Duration(milliseconds: 200);
    }
  }

  Duration get cooldown {
    switch (buttonType) {
      case ButtonType.fast:
        return Duration(milliseconds: 150);
      case ButtonType.long:
        return Duration(seconds: 2);
      case ButtonType.instant:
        return Duration(milliseconds: 50);
      case ButtonType.normal:
        return Duration(milliseconds: 300);
    }
  }

  void trigger(World world, {required bool down}) {
    setVariable(world, down ? true : false);
  }

  void triggerOnce(World world) {
    if (_onCooldown || entityName == null) return;

    final Duration activeTime = activeDuration;
    final Duration cooldownTime = cooldown;

    _onCooldown = true;

    // Global variable handling
    if (allowGlobals && world.entities.globalVariables.containsKey(variableName)) {
      world.entities.setGlobalVariable(variableName, true);

      Future.delayed(activeTime, () {
        world.entities.setGlobalVariable(variableName, false);
      });

      Future.delayed(cooldownTime, () {
        _onCooldown = false;
      });

      return;
    }

    // Entity variable handling
    final entity = world.entities.getActorByName(entityName!);
    if (entity == null) return;
    if (!entity.variables.containsKey(variableName)) return;

    entity.modifyVariableXToValueY(variableName, true);

    Future.delayed(activeTime, () {
      entity.modifyVariableXToValueY(variableName, false);
    });

    Future.delayed(cooldownTime, () {
      _onCooldown = false;
    });
  }

  void setVariable(World world, bool value) {
    if (entityName == null) return;

    if (allowGlobals && world.entities.globalVariables.containsKey(variableName)) {
      world.entities.setGlobalVariable(variableName, value);
      return;
    }

    final entity = world.entities.getActorByName(entityName!);
    if (entity == null || !entity.variables.containsKey(variableName)) return;

    entity.modifyVariableXToValueY(variableName, value);
  }

  void setAllowGlobals(bool value) {
    allowGlobals = value;
    notifyListeners();
  }

  void setEntityName(String name) {
    entityName = name;
    notifyListeners();
  }

  void setColor(Color color) {
    this.color = color;
    notifyListeners();
  }

  void setVariableName(String name) {
    variableName = name;
    notifyListeners();
  }

  void setLabel(String label) {
    this.label = label;
    notifyListeners();
  }

  void setButtonType(ButtonType type) {
    buttonType = type;
    notifyListeners();
  }

  @override
  Widget buildWidget() {
    return Consumer<GameState>(
      builder: (context, gameState, _) {
        return gameState.isPlaying
            ? GestureDetector(
                onTapDown: (_) => triggerOnce(context.read<World>()),
                onTapUp: (_) => trigger(context.read<World>(), down: false),
                onTapCancel: () =>
                    trigger(context.read<World>(), down: false),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: color,
                  ),
                  child: Center(child: Text(label ?? '')),
                ),
              )
            : GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => buildUIElementController(),
                  );
                },
                child: const Icon(Icons.radio_button_checked),
              );
      },
    );
  }

  @override
  Widget buildUIElementController() {
    return ButtonConfigDialog(buttonElement: this);
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'alignment': alignmentToJson(alignment),
      'entityName': entityName,
      'variableName': variableName,
      'valueToSet': valueToSet,
      'label': label,
      'color': color?.toARGB32(),
      'allowGlobals': allowGlobals,
      'buttonType': buttonType.name,
    };
  }

  static UIButtonElement fromJson(Map<String, dynamic> json) {
    ButtonType parseButtonType(String? typeString) {
      if (typeString == null) return ButtonType.normal;
      
      switch (typeString) {
        case 'fast':
          return ButtonType.fast;
        case 'long':
          return ButtonType.long;
        case 'instant':
          return ButtonType.instant;
        case 'normal':
        default:
          return ButtonType.normal;
      }
    }

    return UIButtonElement(
      alignment: alignmentFromJson(json['alignment']),
      entityName: json['entityName'],
      variableName: json['variableName'] ?? '',
      valueToSet: json['valueToSet'] ?? true,
      label: json['label'],
      color: json['color'] != null ? Color(json['color']) : null,
      allowGlobals: json['allowGlobals'] ?? false,
      buttonType: parseButtonType(json['buttonType']),
    );
  }
}