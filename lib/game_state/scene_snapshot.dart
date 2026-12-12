import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:scratch_clone/animation_feature/data/frame_images.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

/// The scene as it was when Play was pressed, so Stop can put it back.
///
/// Playing changes the scene: things move and fall, get spawned and
/// destroyed, and variables and physics settings change. Instead of undoing
/// each of those one by one, the editor remembers the whole scene before
/// Play and loads it back after. It is the same JSON as a saved file, so
/// whatever saving keeps, Stop keeps too.
class SceneSnapshot {
  SceneSnapshot._(this._json, this._selectedEntityName);

  /// Kept as text, not as a map: a map could still share lists and maps
  /// with the live scene, and playing would change them.
  final String _json;

  /// The entity selected in the editor, to select it again after Stop.
  final String? _selectedEntityName;

  factory SceneSnapshot.take(EntityManager entities, UiElementManager ui) {
    final json = entities.toJson()..addAll(ui.toJson());
    return SceneSnapshot._(jsonEncode(json), entities.activeEntity?.name);
  }

  /// Replaces the scene with the remembered one.
  Future<void> restore(EntityManager entities, UiElementManager ui) async {
    // Frame images didn't change while playing; reuse them so Stop doesn't
    // decode every image again.
    final images = decodedFrameImages(entities);

    final json = jsonDecode(_json) as Map<String, dynamic>;
    entities.fromJson(json);
    ui.fromJson(json);

    if (_selectedEntityName != null) {
      entities.activeEntity = entities.allEntities
          .firstWhereOrNull((e) => e.name == _selectedEntityName);
    }
    await restoreFrameImages(entities, alreadyDecoded: images);
  }
}
