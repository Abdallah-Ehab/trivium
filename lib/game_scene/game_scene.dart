import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/presentation/control_panel.dart';
import 'package:scratch_clone/entity/presentation/entity_drop_down_button.dart';
import 'package:scratch_clone/game_error.dart';
import 'package:scratch_clone/game_scene/game_view.dart';
import 'package:scratch_clone/game_scene/inspector_tools_provider.dart';
import 'package:scratch_clone/ui_element/ui_elements_layer.dart';

class GameScene extends StatefulWidget {
  const GameScene({super.key});

  @override
  State<GameScene> createState() => _GameSceneState();
}

class _GameSceneState extends State<GameScene> {
  bool isPrefabExpanded = false;
  int _lastErrorCount = 0;
  bool isGlobalVariablesExpanded = false;
  @override
  Widget build(BuildContext context) {
    final gameError = context.read<GameErrorManager>();
    final toolManager = context.read<InspectorToolsProvider>();
    return ChangeNotifierProvider.value(
      value: gameError,
      child:
          Consumer<GameErrorManager>(builder: (context, errorManager, child) {
        final errors = errorManager.errors;
        // Play empties the list; count from zero again.
        if (errors.length < _lastErrorCount) _lastErrorCount = 0;
        if (errors.length > _lastErrorCount) {
          final newErrors = errors.sublist(_lastErrorCount);
          _lastErrorCount = errors.length;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            for (final error in newErrors) {
              _showErrorToast(context, error);
            }
          });
        }
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.black,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              EntitySelectorArrows(),
              Expanded(
                child: IconButton(
                    onPressed: () {
                      toolManager.setTool(ToolType.draw);
                    },
                    icon: Icon(
                      Icons.draw,
                      color: Colors.white,
                    )),
              ),
              Expanded(
                child: IconButton(
                  onPressed: () {
                    toolManager.setTool(ToolType.pan);
                  },
                  icon: Icon(Icons.pan_tool),
                ),
              ),
              Expanded(
                child: IconButton(
                    onPressed: () {
                      toolManager.setTool(ToolType.drag);
                    },
                    icon: Icon(
                      Icons.pan_tool_alt,
                      color: Colors.white,
                    )),
              )
            ],
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.transparent,
          ),
          body: Column(children: [
            Expanded(
              flex: 4,
              child: SizedBox(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // GameView as the background, expanded to fill available space
                        const GameView(),
                        // UIElementsLayer on top of GameView
                        const UIElementsLayer()
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: ControlPanel(), // Control panel at the bottom
            ),
          ]),
        );
      }),
    );
  }
}

Widget buildPrefabs({
  required String title,
  required Map<String, Entity> prefabs,
  required bool isExpanded,
  required VoidCallback onToggle,
}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Color(0xff555555),
      borderRadius: BorderRadius.circular(16),
    ),
    padding: EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PressStart2P',
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.white,
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Visibility(
            visible: isExpanded,
            maintainState: true,
            maintainAnimation: true,
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: prefabs.values.length,
              itemBuilder: (context, index) {
                final entry = (prefabs.values).toList()[index];
                return Draggable<Entity>(
                  data: entry,
                  feedback: Container(
                    color: Colors.blue,
                    child: Text(
                      entry.name,
                      style: const TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  onDragStarted: () {
                    if (Scaffold.of(context).isDrawerOpen) {
                      Scaffold.of(context).closeDrawer();
                    }
                  },
                  child: ListTile(
                    title: Text(
                      entry.name,
                      style: const TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildGlobalVariables({
  required String title,
  required Map<String, dynamic> variables,
  required bool isExpanded,
  required VoidCallback onToggle,
  required Function(String variableName, dynamic newValue) onVariableChanged,
}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Color(0xff555555),
      borderRadius: BorderRadius.circular(16),
    ),
    padding: EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PressStart2P',
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.white,
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Visibility(
            visible: isExpanded,
            maintainState: true,
            maintainAnimation: true,
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: variables.keys.length,
              itemBuilder: (context, index) {
                final variableName = (variables.keys).toList()[index];
                final variableValue = variables[variableName];

                return Container(
                  margin: EdgeInsets.symmetric(vertical: 4),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xff444444),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          variableName,
                          style: const TextStyle(
                            fontFamily: 'PressStart2P',
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: _buildVariableControl(
                          variableName,
                          variableValue,
                          onVariableChanged,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildVariableControl(
  String variableName,
  dynamic variableValue,
  Function(String variableName, dynamic newValue) onVariableChanged,
) {
  // Check if it's a boolean (string literals 'true' or 'false')
  if (variableValue is String &&
      (variableValue.toLowerCase() == 'true' ||
          variableValue.toLowerCase() == 'false')) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: variableValue.toLowerCase() == 'true',
          onChanged: (bool? value) {
            onVariableChanged(variableName, value == true ? 'true' : 'false');
          },
          activeColor: Colors.green,
          checkColor: Colors.white,
        ),
        Text(
          variableValue,
          style: const TextStyle(
            fontFamily: 'PressStart2P',
            fontSize: 8,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // Check if it's a number
  if (variableValue is num ||
      (variableValue is String && num.tryParse(variableValue) != null)) {
    final TextEditingController controller = TextEditingController(
      text: variableValue.toString(),
    );

    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        fontFamily: 'PressStart2P',
        fontSize: 8,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.white54),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.white),
        ),
      ),
      onSubmitted: (String value) {
        final numValue = num.tryParse(value);
        if (numValue != null) {
          onVariableChanged(variableName, numValue);
        } else {
          // Reset to original value if invalid
          controller.text = variableValue.toString();
        }
      },
      onEditingComplete: () {
        final numValue = num.tryParse(controller.text);
        if (numValue != null) {
          onVariableChanged(variableName, numValue);
        } else {
          // Reset to original value if invalid
          controller.text = variableValue.toString();
        }
      },
    );
  }

  // Default case: treat as string
  final TextEditingController controller = TextEditingController(
    text: variableValue.toString(),
  );

  return TextField(
    controller: controller,
    style: const TextStyle(
      fontFamily: 'PressStart2P',
      fontSize: 8,
      color: Colors.white,
    ),
    decoration: InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: Colors.white54),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: Colors.white),
      ),
    ),
    onSubmitted: (String value) {
      onVariableChanged(variableName, value);
    },
    onEditingComplete: () {
      onVariableChanged(variableName, controller.text);
    },
  );
}

void _showErrorToast(BuildContext context, GameError error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(Icons.error, color: Colors.white),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Node Execution Error',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(error.message),
                if (error.node != null)
                  Text(
                    'Node: ${error.node!.id}',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.red,
      duration: Duration(seconds: 4),
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
      ),
    ),
  );
}
