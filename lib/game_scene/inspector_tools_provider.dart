import 'package:flutter/cupertino.dart';

enum ToolType{
  draw,
  pan,
  drag
}


class InspectorToolsProvider extends ChangeNotifier{

  ToolType currentTool = ToolType.pan;

  void setTool(ToolType tool){
    currentTool = tool;
    notifyListeners();
  }

}