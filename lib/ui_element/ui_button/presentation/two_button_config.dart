import 'package:flutter/cupertino.dart';
import 'package:scratch_clone/ui_element/ui_button/data/hold_button.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_element.dart';

class TwoButtonConfigWidget extends StatelessWidget {
  final TwoButtonConfiguration twoButtons;
  const TwoButtonConfigWidget({super.key, required this.twoButtons});

  @override
  Widget build(BuildContext context) {
    return twoButtons.buildWidget();
  }
}

class TwoButtonConfiguration extends UIElement {
  HoldButton holdButton1 = HoldButton();
  HoldButton holdButton2 = HoldButton();
  TwoButtonConfiguration({super.alignment = Alignment.centerRight,})
      : super(

          type: UIElementType.twoButtons,
        );
  @override
  Widget buildUIElementController() {
    // TODO: implement buildUIElementController
    throw UnimplementedError();
  }

  @override
  Widget buildWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          holdButton1.buildWidget(),
          SizedBox(
            width: 50,
          ),
          holdButton2.buildWidget(),
        ],
      ),
    );
  }
  
  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }
}
