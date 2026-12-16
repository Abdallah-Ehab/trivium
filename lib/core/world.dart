import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_error.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

/// Everything one running game can see: its entities, its on-screen UI
/// (buttons, joystick, text) and its errors.
///
/// The game loop hands it down to every entity, component and node, so a
/// node that needs another entity or a global variable gets it from here
/// instead of reaching for a global. A test can make its own [World] and
/// nothing leaks into the next test.
class World {
  final EntityManager entities;
  final UiElementManager ui;
  final GameErrorManager errors;

  /// Leave a part out to get a new, empty one.
  World(
      {EntityManager? entities, UiElementManager? ui, GameErrorManager? errors})
      : entities = entities ?? EntityManager.fresh(),
        ui = ui ?? UiElementManager.fresh(),
        errors = errors ?? GameErrorManager.fresh();

  /// Runs one game step for every entity.
  void step(Duration gameTime) => entities.update(gameTime, this);
}
