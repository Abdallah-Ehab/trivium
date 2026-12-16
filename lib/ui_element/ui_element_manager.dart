import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:scratch_clone/core/result.dart';
import 'package:scratch_clone/ui_element/joystick/data/joy_stick_element.dart';
import 'package:scratch_clone/ui_element/joystick/presentation/my_joy_stick_widget.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';

enum UIElementType {
  joystick,
  button,
  twoButtons,
  threeButtons,
  fourButtons,
  text,
}


class UiElementManager extends ChangeNotifier {
  Map<String,UIElement> uiElements = {};
  UIElement? _activeUIElement;
  static final UiElementManager _instance = UiElementManager.fresh();
  factory UiElementManager() => _instance;

  /// A new, separate set of UI elements (see World).
  UiElementManager.fresh() {
    _activeUIElement = null;
  }
  void addUiElement(String name,UIElement uiElement) {
    uiElements[name] = uiElement;
    notifyListeners();
  }
  void removeUiElement(String name) {
    uiElements.remove(name);
    notifyListeners();
  }

  UIElement? get activeUIElement => _activeUIElement;

  set activeUIElement(UIElement? value) {
    _activeUIElement = value;
    notifyListeners();
  }

  /// Removes every UI element and the selection. Call it before opening a
  /// project.
  void clearProject() {
    uiElements = {};
    _activeUIElement = null;
    notifyListeners();
  }

  void fromJson(json){
    uiElements = {};

    if (json['uiElements'] != null) {
      final List<dynamic> elementsJson = json['uiElements'];
      for (int i = 0; i < elementsJson.length; i++) {
        try {
          final element = UIElement.fromJson(elementsJson[i]);
          uiElements[element.type.name] = element;
        } catch (e) {
          log('Unknown uiElementType type');
        }
      }
    }


    notifyListeners();

  }

  Map<String,dynamic> toJson(){
    
    return {
      'uiElements' : uiElements.values.map((element)=> element.toJson()).toList()
    };


  }

}