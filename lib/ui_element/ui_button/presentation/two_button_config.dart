import 'package:flutter/cupertino.dart';
import 'package:scratch_clone/ui_element/ui_button/data/hold_button.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

class TwoButtonConfigWidget extends StatelessWidget {
  final TwoButtonConfiguration twoButtons;
  const TwoButtonConfigWidget({super.key, required this.twoButtons});

  @override
  Widget build(BuildContext context) {
    return twoButtons.buildWidget();
  }
}

class TwoButtonConfiguration extends UIElement {
  UIButtonElement button1;
  UIButtonElement button2;
  TwoButtonConfiguration({super.alignment = Alignment.centerRight,super.type = UIElementType.twoButtons,UIButtonElement? button1, UIButtonElement? button2}):
  button1 = button1 ?? UIButtonElement(),button2 = button2 ?? UIButtonElement();

  @override
  Widget buildUIElementController() {
    throw UnimplementedError();
  }

  @override
  Widget buildWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button1.buildWidget(),
          SizedBox(
            width: 50,
          ),
          button2.buildWidget(),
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
    };
  }
  static TwoButtonConfiguration fromJson(json){
    return TwoButtonConfiguration(
      alignment: alignmentFromJson(json['alignment']),
      button1: UIButtonElement.fromJson(json['button1']),
      button2: UIButtonElement.fromJson(json['button2']),
    );
  }
}
