// Tests for saving and for knowing whether there is unsaved work. Projects
// go to a temporary folder instead of the real Documents folder.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/storage_cubit.dart';

late Directory documents;
late StorageCubit storage;
/// A new, empty project for every test.
late World world;

/// The project file, as tests run offline (folder "local").
File projectFile(String name) => File('${documents.path}/local/$name.json');

/// What the projects screen writes when you create and open "game".
void createAndOpenProject({String? createdAt}) {
  final file = projectFile('game')..createSync(recursive: true);
  file.writeAsStringSync(jsonEncode({
    if (createdAt != null) 'createdAt': createdAt,
    'data': {'entities': {}},
  }));
  File('${documents.path}/current.json')
      .writeAsStringSync(jsonEncode({'project': 'game'}));
}

void addPlayer() => world.entities.addEntity(EntityType.actors, 'player',
    ActorEntity(name: 'player', tag: 'test', position: Offset.zero, rotation: 0));

Map<String, dynamic> readProjectFile() =>
    jsonDecode(projectFile('game').readAsStringSync()) as Map<String, dynamic>;

void main() {
  setUp(() {
    documents = Directory.systemTemp.createTempSync('trivium_test_');
    storage = StorageCubit(documentsDirectory: () async => documents);
    world = World();
  });

  tearDown(() async {
    await storage.close();
    documents.deleteSync(recursive: true);
  });

  group('hasUnsavedChanges', () {
    test('is false before any project is opened', () {
      addPlayer();
      expect(storage.hasUnsavedChanges(world), isFalse);
    });

    test('is false right after opening, true after a change', () {
      storage.markSaved(world); // what the editor does when it opens
      expect(storage.hasUnsavedChanges(world), isFalse);

      addPlayer();

      expect(storage.hasUnsavedChanges(world), isTrue);
    });

    test('changing something back counts as no change', () {
      world.entities.globalVariables['lives'] = 3;
      storage.markSaved(world);

      world.entities.globalVariables['lives'] = 2;
      expect(storage.hasUnsavedChanges(world), isTrue);
      world.entities.globalVariables['lives'] = 3;

      expect(storage.hasUnsavedChanges(world), isFalse);
    });
  });

  group('uploadCurrentJson', () {
    test('writes the project and clears the unsaved state', () async {
      createAndOpenProject(createdAt: '2025-03-01T10:00:00.000');
      storage.markSaved(world);
      addPlayer();

      final saved = await storage.uploadCurrentJson(world);

      expect(saved, isTrue);
      expect(storage.hasUnsavedChanges(world), isFalse);
      expect((readProjectFile()['entities'] as Map)['actors'], contains('player'));
    });

    test('keeps the date the project was created', () async {
      // Before: every save dropped "createdAt", so the list showed today.
      createAndOpenProject(createdAt: '2025-03-01T10:00:00.000');

      await storage.uploadCurrentJson(world);

      expect(readProjectFile()['createdAt'], '2025-03-01T10:00:00.000');
    });

    test('gives a date to a project file that had none', () async {
      createAndOpenProject(); // no createdAt

      await storage.uploadCurrentJson(world);

      expect(DateTime.tryParse(readProjectFile()['createdAt'] as String),
          isNotNull);
    });

    test('tells "saving", then "saved"', () async {
      createAndOpenProject();

      final states = expectLater(storage.stream,
          emitsInOrder([isA<StorageLoading>(), isA<StorageSuccess>()]));
      await storage.uploadCurrentJson(world);
      await states;
    });

    test('a failed save says so and keeps the work marked unsaved', () async {
      // Before: the error was thrown away and nothing told the user.
      storage.markSaved(world);
      addPlayer();
      // No current.json: the save can't know which file to write.

      final states = expectLater(storage.stream,
          emitsInOrder([isA<StorageLoading>(), isA<StorageError>()]));
      final saved = await storage.uploadCurrentJson(world);
      await states;

      expect(saved, isFalse);
      expect(storage.hasUnsavedChanges(world), isTrue);
    });
  });
}
