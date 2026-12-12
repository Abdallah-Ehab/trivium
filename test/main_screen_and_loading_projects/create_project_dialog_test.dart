// Widget tests: these build the real dialog in a fake screen, type into it
// and tap its buttons, like a user would.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/main_screen_and_loading_projects/presentation/create_project_dialog.dart';

/// What the dialog closed with. Starts as a marker so "closed with null"
/// and "not closed yet" look different.
const notClosed = '<not closed>';
String? closedWith = notClosed;

/// A screen with one button that opens the dialog, like the projects screen.
Future<void> showScreen(WidgetTester tester, {List<String> existing = const []}) {
  return tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          closedWith = notClosed;
          closedWith = await showDialog<String>(
            context: context,
            builder: (_) => CreateProjectDialog(existingNames: existing),
          );
        },
        child: const Text('New project'),
      ),
    ),
  ));
}

Future<void> openDialog(WidgetTester tester) async {
  await tester.tap(find.text('New project'));
  await tester.pumpAndSettle(); // wait for the open animation
}

Future<void> tapButton(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

String typedText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('a valid name closes the dialog with that name', (tester) async {
    await showScreen(tester);
    await openDialog(tester);

    await tester.enterText(find.byType(TextField), '  my game  ');
    await tapButton(tester, 'Create');

    expect(find.byType(CreateProjectDialog), findsNothing);
    expect(closedWith, 'my game'); // spaces at the ends are removed
  });

  testWidgets('Cancel closes the dialog with no name', (tester) async {
    await showScreen(tester);
    await openDialog(tester);

    await tester.enterText(find.byType(TextField), 'my game');
    await tapButton(tester, 'Cancel');

    expect(find.byType(CreateProjectDialog), findsNothing);
    expect(closedWith, isNull);
  });

  testWidgets('a taken name shows an error and keeps the dialog open',
      (tester) async {
    await showScreen(tester, existing: ['test a']);
    await openDialog(tester);

    await tester.enterText(find.byType(TextField), 'test a');
    await tapButton(tester, 'Create');

    expect(find.byType(CreateProjectDialog), findsOneWidget);
    expect(find.textContaining('already exists'), findsOneWidget);
    expect(closedWith, notClosed);
  });

  testWidgets('the dialog starts empty after a cancelled one', (tester) async {
    // The bug: type "test a", get the error, press Cancel, open the dialog
    // again, and "test a" was still in the box.
    await showScreen(tester, existing: ['test a']);
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'test a');
    await tapButton(tester, 'Create'); // refused: already exists
    await tapButton(tester, 'Cancel');

    await openDialog(tester);

    expect(typedText(tester), isEmpty);
    expect(find.textContaining('already exists'), findsNothing);
  });
}
