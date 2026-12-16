// On-screen buttons and the joystick change variables while the game plays.
// They used to write into the one shared EntityManager; now they write into
// the World the screen provides, so a test can give them their own.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/actor_entity.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/ui_element/joystick/data/joy_stick_element.dart';
import 'package:scratch_clone/ui_element/ui_button/data/hold_button.dart';

Entity addPlayer(World world, Map<String, dynamic> variables) {
  final player = ActorEntity(
      name: 'player', tag: 'test', position: Offset.zero, rotation: 0)
    ..variables.addAll(variables);
  world.entities.addEntity(EntityType.actors, 'player', player);
  return player;
}

void main() {
  testWidgets('holding a button sets the global variable of its own world',
      (tester) async {
    final world = World();
    final otherWorld = World();
    world.entities.addGlobalVariable('jump', false);
    otherWorld.entities.addGlobalVariable('jump', false);
    final button = UIButtonElement(
        entityName: 'player', variableName: 'jump', allowGlobals: true);

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: world),
        ChangeNotifierProvider(create: (_) => GameState()..isPlaying = true),
      ],
      child: MaterialApp(home: Center(child: button.buildWidget())),
    ));

    final finger = await tester
        .startGesture(tester.getCenter(find.byType(GestureDetector)));
    await tester.pump();
    expect(world.entities.globalVariables['jump'], isTrue);
    expect(otherWorld.entities.globalVariables['jump'], isFalse);

    await finger.up();
    await tester.pump(const Duration(seconds: 3)); // let the cooldown end
    expect(world.entities.globalVariables['jump'], isFalse);
  });

  test('the joystick sets the x and y variables of the player in its world',
      () {
    final world = World();
    final player = addPlayer(world, {'x': 0.0, 'y': 0.0});
    final joystick =
        JoyStickElement(alignment: Alignment.bottomLeft, entityName: 'player');

    final result = joystick.control(world, 0.5, -1);

    expect(result.errorMessage, isNull);
    expect(player.variables['x'], 0.5);
    expect(player.variables['y'], -1);
  });

  test('the joystick reports a player missing from its world', () {
    final joystick =
        JoyStickElement(alignment: Alignment.bottomLeft, entityName: 'player');

    final result = joystick.control(World(), 0.5, -1);

    expect(result.errorMessage, 'entity is null');
  });
}
