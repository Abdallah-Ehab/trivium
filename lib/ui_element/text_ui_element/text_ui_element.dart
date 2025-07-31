import 'package:flutter/material.dart';

import 'package:scratch_clone/ui_element/ui_button/presentation/text_config_dialog.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/ui_text_element_widget.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

class TextElement extends UIElement with ChangeNotifier {
  String? boundVariable;
  String? entityName;
  String? fontFamily;
  String? value;
  Color? color;

  TextElement({
    required super.alignment,
    this.boundVariable,
    this.color = Colors.black,
    this.entityName,
    this.fontFamily = 'PressStart2P',
    this.value,
  }) : super(type: UIElementType.text);

  @override
  Widget buildWidget() {
    return UiTextElementWidget(text: this);
  }

  @override
  Widget buildUIElementController() {
    return TextElementConfigDialog(
      textElement: this,
    );
  }

  void setEntityName(String name) {
    entityName = name;
    notifyListeners();
  }

  void setVariable(String name) {
    boundVariable = name;
    notifyListeners();
  }

  void setFont(String name) {
    fontFamily = name;
    notifyListeners();
  }

  void setColor(Color color) {
    this.color = color;
    notifyListeners();
  }

  void setValue(String value) {
    this.value = value;
    notifyListeners();
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'alignment': alignmentToJson(alignment),
      'boundVariable': boundVariable,
      'entityName': entityName,
      'fontFamily': fontFamily,
      'value': value,
      'color': color?.toARGB32(),
    };
  }

  static TextElement fromJson(Map<String, dynamic> json) {
    return TextElement(
      alignment: alignmentFromJson(json['alignment'] ?? {'x': 0.0, 'y': 0.0}),
      boundVariable: json['boundVariable'],
      entityName: json['entityName'],
      fontFamily: json['fontFamily'] ?? 'PressStart2P',
      value: json['value'],
      color: json['color'] != null ? Color(json['color']) : Colors.black,
    );
  }
}