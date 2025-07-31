import 'package:flutter/material.dart';
import 'package:scratch_clone/ui_element/ui_button/data/hold_button.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';


//playstation buttons
// I really want to make the buttons more customizable but I'm already suffering
// may be in the next update though
class FourButtonConfiguration extends UIElement {
  UIButtonElement button1;
  UIButtonElement button2;
  UIButtonElement button3;
  UIButtonElement button4;
  FourButtonConfiguration({
    super.alignment = Alignment.centerRight,
    UIButtonElement? button1,
    UIButtonElement? button2,
    UIButtonElement? button3,
    UIButtonElement? button4,
  }) : button1 = button1 ?? UIButtonElement(label: 'Top'),
       button2 = button2 ?? UIButtonElement(label: 'Left'),
       button3 = button3 ?? UIButtonElement(label: 'Right'),
       button4 = button4 ?? UIButtonElement(label: 'Bottom'),
       super(type: UIElementType.fourButtons);

  @override
  Widget buildUIElementController() {
    throw UnimplementedError();
  }

  @override
  Widget buildWidget() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(

        mainAxisSize: MainAxisSize.min,
        children: [
          // Top
          button1.buildWidget(),
          const SizedBox(height: 8),
          // Left, Center space, Right
          Row(
            
            mainAxisSize: MainAxisSize.min,
            children: [
              button2.buildWidget(),
              const SizedBox(width: 40),
              button3.buildWidget(),
            ],
          ),
          const SizedBox(height: 8),
          // Bottom
          button4.buildWidget(),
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
      'button4': button4.toJson(),
    };
  }

   static FourButtonConfiguration fromJson(Map<String, dynamic> json) {
    return FourButtonConfiguration(
      alignment: alignmentFromJson(json['alignment']),
      button1: UIButtonElement.fromJson(json['button1']),
      button2: UIButtonElement.fromJson(json['button2']),
      button3: UIButtonElement.fromJson(json['button3']),
      button4: UIButtonElement.fromJson(json['button4']),
    );
  }
  
}
