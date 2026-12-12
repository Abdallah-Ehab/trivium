import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:ui' as ui;

import 'package:scratch_clone/animation_feature/data/animation_controller_component.dart';
import 'package:scratch_clone/animation_feature/data/animation_track.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';

/// Every animation frame in the scene and in the prefabs.
Iterable<KeyFrame> allKeyFrames(EntityManager entityManager) sync* {
  final entities = [...entityManager.allEntities, ...entityManager.prefabs.values];
  for (final entity in entities) {
    final animation = entity.getComponent<AnimationControllerComponent>();
    if (animation == null) continue;
    for (final track in animation.animationTracks.values) {
      yield* track.frames;
    }
  }
}

/// A saved file keeps frame images as base64 text, and fromJson leaves
/// [KeyFrame.image] empty. This turns the text back into images.
///
/// Images found in [alreadyDecoded] (keyed by their base64 text) are reused
/// instead of decoded again, which is slow.
Future<void> restoreFrameImages(
  EntityManager entityManager, {
  Map<String, ui.Image> alreadyDecoded = const {},
}) async {
  final decoding = <Future<void>>[];
  for (final frame in allKeyFrames(entityManager)) {
    final base64 = frame.imageBase64;
    if (base64 == null || base64.isEmpty || frame.image != null) continue;

    final known = alreadyDecoded[base64];
    if (known != null) {
      frame.image = known;
      continue;
    }
    decoding.add(() async {
      try {
        frame.image = await _decode(base64);
      } catch (e) {
        log('Image decode failed for frame: $e');
      }
    }());
  }
  await Future.wait(decoding);
}

/// The decoded images in the scene and prefabs, keyed by their base64 text.
Map<String, ui.Image> decodedFrameImages(EntityManager entityManager) => {
      for (final frame in allKeyFrames(entityManager))
        if (frame.image != null && frame.imageBase64 != null)
          frame.imageBase64!: frame.image!,
    };

Future<ui.Image> _decode(String base64) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromList(base64Decode(base64), completer.complete);
  return completer.future;
}
