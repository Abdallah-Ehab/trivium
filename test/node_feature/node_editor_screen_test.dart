// The node editor must be closable without a system back button (desktop).
// When the node menu was a left `drawer`, Flutter put the menu button where
// the back arrow goes, so on Linux there was no way back.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/node_feature/data/flow_control_nodes/while_node.dart';
import 'package:scratch_clone/node_feature/data/node_component.dart';
import 'package:scratch_clone/node_feature/domain/connection_provider.dart';
import 'package:scratch_clone/node_feature/presentation/node_icon_widget.dart';
import 'package:scratch_clone/node_feature/presentation/node_workspace_test.dart';

/// A home screen with one button that opens the node editor, the way the
/// entity panel opens it in the app.
Widget appWithNodeEditorButton(NodeComponent script) => MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => ConnectionProvider(),
                  child: NodeWorkspaceTest(nodeComponent: script),
                ),
              ),
            ),
            child: const Text('open node editor'),
          ),
        ),
      ),
    );

Future<void> openNodeEditor(WidgetTester tester, [NodeComponent? script]) async {
  await tester.pumpWidget(appWithNodeEditorButton(script ?? NodeComponent()));
  await tester.tap(find.text('open node editor'));
  await tester.pumpAndSettle();
  expect(find.byType(NodeWorkspaceTest), findsOneWidget);
}

void main() {
  testWidgets('the back arrow closes the node editor', (tester) async {
    await openNodeEditor(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(NodeWorkspaceTest), findsNothing);
    expect(find.text('open node editor'), findsOneWidget);
  });

  testWidgets('the menu button still opens the node menu', (tester) async {
    await openNodeEditor(tester);
    expect(find.text('Flow Control'), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Flow Control'), findsOneWidget);
  });

  testWidgets('dragging a node out of the menu closes it and drops the node',
      (tester) async {
    final script = NodeComponent();
    await openNodeEditor(tester, script);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    // Open "Flow Control" (the first category); While is in it.
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
    await tester.pumpAndSettle();
    final whileIcon = find.byWidgetPredicate(
        (w) => w is NodeIconWidget && w.nodeModel is WhileNode);

    // Pick the While node up...
    final drag = await tester.startGesture(tester.getCenter(whileIcon));
    await drag.moveBy(const Offset(-30, 0));
    await tester.pumpAndSettle();

    // ...the menu has closed...
    expect(find.text('Flow Control'), findsNothing);

    // ...so it can be dropped on the board.
    await drag.moveTo(const Offset(200, 300));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    expect(script.workspaceNodes.whereType<WhileNode>(), hasLength(1));
  });
}
