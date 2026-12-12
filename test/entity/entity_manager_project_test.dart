// Tests for opening projects: the scene must start empty, and loading a
// project must replace the whole scene, or nothing if the file is broken.
import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/camera_feature/data/camera_entity.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

ActorEntity actor(String name) =>
    ActorEntity(name: name, tag: 'test', position: Offset.zero, rotation: 0);

/// A scene with one player, one "bullet" prefab and one global variable.
void buildProjectA() {
  final manager = EntityManager();
  manager.addEntity(EntityType.actors, 'player', actor('player'));
  manager.prefabs['bullet'] = actor('bullet');
  manager.globalVariables['lives'] = 3;
}

/// The saved file of the current scene, through a real JSON string.
Map<String, dynamic> saveScene() =>
    jsonDecode(jsonEncode(EntityManager().toJson())) as Map<String, dynamic>;

List<String> actorNames() =>
    EntityManager().getEntitiesByType(EntityType.actors).keys.toList();

void main() {
  setUp(() => EntityManager().clearProject());

  group('clearProject', () {
    test('leaves only the main camera, with nothing else from the last project', () {
      buildProjectA();
      EntityManager().activeEntity = EntityManager()
          .getEntitiesByType(EntityType.actors)['player'];

      EntityManager().clearProject();

      final manager = EntityManager();
      expect(manager.entities.keys, [EntityType.cameras]);
      expect(manager.getEntitiesByType(EntityType.cameras).keys, ['mainCamera']);
      expect(manager.activeCamera.name, 'mainCamera');
      expect(manager.activeEntity, isNull);
      expect(manager.prefabs, isEmpty);
      expect(manager.globalVariables, isEmpty);
    });

    test('removes every UI element', () {
      final ui = UiElementManager();
      ui.fromJson({'uiElements': <dynamic>[]});
      ui.clearProject();
      expect(ui.uiElements, isEmpty);
      expect(ui.activeUIElement, isNull);
    });
  });

  group('fromJson', () {
    test('a saved project comes back the same', () {
      buildProjectA();
      final file = saveScene();
      EntityManager().clearProject();

      EntityManager().fromJson(file);

      expect(actorNames(), ['player']);
      expect(EntityManager().prefabs.keys, ['bullet']);
      expect(EntityManager().globalVariables, {'lives': 3});
    });

    test('opening a project without prefabs removes the last project\'s prefabs', () {
      // Before: prefabs were only replaced when the file had a "prefabs" key.
      buildProjectA();
      final file = saveScene()..remove('prefabs');

      EntityManager().fromJson(file);

      expect(EntityManager().prefabs, isEmpty);
    });

    test('a file without "release" still loads', () {
      // Before: assigning a missing key to a bool threw a TypeError.
      final file = saveScene()..remove('release');

      EntityManager().fromJson(file);

      expect(EntityManager().isRelease, isFalse);
    });

    test('a file that fails halfway leaves the current scene untouched', () {
      // Before: entities were emptied first and rebuilt one by one, so a
      // failure in the middle left a mix of the old and new project.
      buildProjectA();
      final broken = saveScene();
      broken['entities'] = {
        'actors': {'enemy': actor('enemy').toJson()}, // reads fine...
        'aliens': <String, dynamic>{}, // ...then this type doesn't exist
      };
      broken['globalVariables'] = {'score': 99};

      expect(() => EntityManager().fromJson(broken), throwsA(anything));

      expect(actorNames(), ['player']);
      expect(EntityManager().prefabs.keys, ['bullet']);
      expect(EntityManager().globalVariables, {'lives': 3});
    });

    test('a file with no camera gets the main camera', () {
      final file = saveScene();
      (file['entities'] as Map).remove('cameras');

      EntityManager().fromJson(file);

      expect(EntityManager().activeCamera, isA<CameraEntity>());
      expect(EntityManager().getEntitiesByType(EntityType.cameras).keys,
          ['mainCamera']);
    });
  });
}
