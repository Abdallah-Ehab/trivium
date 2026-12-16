// Tests for Play → Stop: after Stop, the scene must be exactly as it was
// before Play, whatever the game did to it.

import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/animation_feature/data/animation_controller_component.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_state/scene_snapshot.dart';
import 'package:scratch_clone/physics_feature/data/rigid_body_component.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

/// A new, empty game for every test, so nothing leaks between tests.
late World world;
EntityManager get scene => world.entities;
UiElementManager get ui => world.ui;

ActorEntity actor(String name, {Offset position = Offset.zero}) =>
    ActorEntity(name: name, tag: 'test', position: position, rotation: 0);

Entity? find(String name) =>
    scene.getEntitiesByType(EntityType.actors)[name];

/// Runs the game loop for [frames] frames, like the full-screen view does.
void play({int frames = 30}) {
  for (var i = 1; i <= frames; i++) {
    world.step(Duration(milliseconds: 16 * i));
  }
}

/// What the editor does after the full-screen game closes.
Future<void> stop(SceneSnapshot beforePlay) async {
  scene.reset();
  await beforePlay.restore(scene, ui);
}

void main() {
  setUp(() => world = World());

  test('a falling entity goes back to where it was placed', () async {
    // Before: Stop left it where it fell.
    final player = actor('player', position: const Offset(10, 20))
      ..addComponent(RigidBodyComponent());
    scene.addEntity(EntityType.actors, 'player', player);

    final beforePlay = SceneSnapshot.take(scene, ui);
    play();
    expect(find('player')!.position.dy, greaterThan(20)); // it did fall

    await stop(beforePlay);

    expect(find('player')!.position, const Offset(10, 20));
  });

  test('physics settings stay as the user set them', () async {
    // Before: RigidBodyComponent.reset() turned gravity back on.
    final box = actor('box')
      ..addComponent(RigidBodyComponent(useGravity: false));
    scene.addEntity(EntityType.actors, 'box', box);

    final beforePlay = SceneSnapshot.take(scene, ui);
    play();
    await stop(beforePlay);

    expect(find('box')!.getComponent<RigidBodyComponent>()!.useGravity, isFalse);
  });

  test('entities spawned during play are gone, destroyed ones are back',
      () async {
    scene.addEntity(EntityType.actors, 'enemy', actor('enemy'));
    scene.prefabs['bullet'] = actor('bullet');

    final beforePlay = SceneSnapshot.take(scene, ui);
    scene.spawnPrefabAtPosition('bullet', const Offset(50, 50));
    scene.removeEntityLater(find('enemy')!);
    play(frames: 1);
    expect(scene.getEntitiesByType(EntityType.actors), hasLength(2)); // + bullet
    expect(find('enemy')!.variables['destroy'], isTrue); // destroy started

    await stop(beforePlay);

    expect(scene.getEntitiesByType(EntityType.actors).keys, ['enemy']);
    expect(find('enemy')!.variables['destroy'], isNot(true));
  });

  test('global variables go back to their values', () async {
    scene.globalVariables['score'] = 0;

    final beforePlay = SceneSnapshot.take(scene, ui);
    scene.modifyGlobalVariable('score', 42); // how nodes change it
    await stop(beforePlay);

    expect(scene.globalVariables['score'], 0);
  });

  test('the selected entity is still selected', () async {
    scene.addEntity(EntityType.actors, 'player', actor('player'));
    scene.activeEntity = find('player');

    final beforePlay = SceneSnapshot.take(scene, ui);
    await stop(beforePlay);

    // A new object (the scene was rebuilt), but the same entity.
    expect(scene.activeEntity, isNotNull);
    expect(scene.activeEntity, same(find('player')));
  });

  testWidgets('frame images are reused, not decoded again', (tester) async {
    final image = await tester.runAsync(() => createTestImage());
    final animation = AnimationControllerComponent();
    animation.animationTracks.values.first.frames.first
      ..image = image
      ..imageBase64 = 'not real base64'; // decoding this would fail
    scene.addEntity(EntityType.actors, 'player', actor('player')
      ..addComponent(animation));

    final beforePlay = SceneSnapshot.take(scene, ui);
    await tester.runAsync(() => stop(beforePlay));

    final restored = find('player')!
        .getComponent<AnimationControllerComponent>()!
        .animationTracks.values.first.frames.first;
    expect(restored.image, same(image));
  });
}
