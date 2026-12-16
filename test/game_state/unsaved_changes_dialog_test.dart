// Widget tests for leaving a project: the "unsaved changes" question and
// what each answer does.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_state/unsaved_changes_dialog.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/storage_cubit.dart';

late Directory documents;
late StorageCubit storage;
/// A new, empty project for every test.
late World world;

/// What confirmLeaveProject answered; null until it has.
bool? mayLeave;

/// A screen with a "projects" button that asks before leaving.
Future<void> showEditor(WidgetTester tester) {
  return tester.pumpWidget(Provider.value(
    value: world,
    child: BlocProvider.value(
      value: storage,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => mayLeave = await confirmLeaveProject(context),
            child: const Text('projects'),
          ),
        ),
      ),
    ),
  ));
}

/// Saving writes a real file. Widget tests run on a fake clock, so let real
/// time pass, a little at a time, until confirmLeaveProject has answered.
Future<void> waitForAnswer(WidgetTester tester) async {
  for (var i = 0; i < 50 && mayLeave == null; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void makeAChange() => world.entities.addEntity(EntityType.actors, 'player',
    ActorEntity(name: 'player', tag: 'test', position: Offset.zero, rotation: 0));

void main() {
  setUp(() {
    documents = Directory.systemTemp.createTempSync('trivium_test_');
    storage = StorageCubit(documentsDirectory: () async => documents);
    world = World();
    mayLeave = null;
    storage.markSaved(world); // a project was just opened
  });

  tearDown(() => documents.deleteSync(recursive: true));

  testWidgets('nothing changed: leaves without asking', (tester) async {
    await showEditor(tester);

    await tap(tester, 'projects');

    expect(find.byType(UnsavedChangesDialog), findsNothing);
    expect(mayLeave, isTrue);
  });

  testWidgets('unsaved work: asks, and Cancel stays', (tester) async {
    await showEditor(tester);
    makeAChange();

    await tap(tester, 'projects');
    expect(find.byType(UnsavedChangesDialog), findsOneWidget);
    await tap(tester, 'Cancel');

    expect(mayLeave, isFalse);
    expect(storage.hasUnsavedChanges(world), isTrue);
  });

  testWidgets("Don't save leaves without saving", (tester) async {
    await showEditor(tester);
    makeAChange();

    await tap(tester, 'projects');
    await tap(tester, "Don't save");

    expect(mayLeave, isTrue);
    expect(storage.hasUnsavedChanges(world), isTrue); // nothing was saved
  });

  testWidgets('Save saves, then leaves', (tester) async {
    await tester.runAsync(() async {
      File('${documents.path}/current.json')
          .writeAsStringSync(jsonEncode({'project': 'game'}));
    });
    await showEditor(tester);
    makeAChange();

    await tap(tester, 'projects');
    await tester.tap(find.text('Save'));
    // Saving writes a real file, which needs real time to pass.
    await waitForAnswer(tester);

    expect(mayLeave, isTrue);
    expect(storage.hasUnsavedChanges(world), isFalse);
  });

  testWidgets('a failed Save stays, so the work is not lost', (tester) async {
    await showEditor(tester);
    makeAChange();
    // No current.json: the save fails.

    await tap(tester, 'projects');
    await tester.tap(find.text('Save'));
    await waitForAnswer(tester);

    expect(mayLeave, isFalse);
    expect(storage.hasUnsavedChanges(world), isTrue);
  });
}
