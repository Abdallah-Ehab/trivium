import 'package:flutter/material.dart';
import 'package:scratch_clone/ui_element/ui_button/data/hold_button.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

class ThreeButtonConfiguration extends UIElement {
   UIButtonElement button1;
    UIButtonElement button2;
    UIButtonElement button3;

  ThreeButtonConfiguration({
    super.alignment = Alignment.bottomRight,
    UIButtonElement? button1,
    UIButtonElement? button2,
    UIButtonElement? button3,
  }) : button1 = button1 ?? UIButtonElement(label: 'Top'),
       button2 = button2 ?? UIButtonElement(label: 'Left'),
       button3 = button3 ?? UIButtonElement(label: 'Right'),
       super(type: UIElementType.threeButtons);

  @override
  Widget buildWidget() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button1.buildWidget(), // Top button
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              button2.buildWidget(), // Left
              const SizedBox(width: 40),
              button3.buildWidget(), // Right
            ],
          ),
        ],
      ),
    );
  }
  
  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'alignment': alignmentToJson(alignment),
      'button1': button1.toJson(),
      'button2': button2.toJson(),
      'button3': button3.toJson(),
    };
  }

   static ThreeButtonConfiguration fromJson(Map<String, dynamic> json) {
    return ThreeButtonConfiguration(
      alignment: alignmentFromJson(json['alignment']),
      button1: UIButtonElement.fromJson(json['button1']),
      button2: UIButtonElement.fromJson(json['button2']),
      button3: UIButtonElement.fromJson(json['button3']),
    );
  }
  
  @override
  Widget buildUIElementController() {
   
    throw UnimplementedError();
  }
}

