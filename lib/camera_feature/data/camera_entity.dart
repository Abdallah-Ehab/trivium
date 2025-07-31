import 'dart:developer';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scratch_clone/entity/data/entity.dart';


class CameraEntity extends Entity {
  double zoom = 1.0;
  Size viewportSize = Size.zero;
  bool isActive;
  bool isEditorCamera;
  ui.Image? backgroundImage;
  String? backgroundImagePath;
  CameraEntity({
    super.tag = 'camera',
    required super.name,
    required super.position,
    required super.rotation,
    super.width = 500,
    super.height = 500,
    super.layerNumber,
    this.zoom = 1.0,
    this.isEditorCamera = true,
    this.isActive = false,
    this.backgroundImage,
    this.backgroundImagePath,
  });

   factory CameraEntity.fromJson(Map<String, dynamic> json) {
    final camera = CameraEntity(
      tag: json['tag'] as String,
      name: json['name'] as String,
      position: Entity.offsetFromJson(json['position'] as Map<String, dynamic>),
      rotation: (json['rotation'] as num).toDouble(),
      width: (json['width'] as num?)?.toDouble() ?? 500,
      height: (json['height'] as num?)?.toDouble() ?? 500,
      layerNumber: json['layerNumber'] as int? ?? 0,
      zoom: (json['zoom'] as num?)?.toDouble() ?? 1.0,
      isEditorCamera: json['isEditorCamera'] as bool? ?? true,
      backgroundImagePath: json['backgroundImagePath'] as String?,
    );
    
    // Load background image if path exists
    if (camera.backgroundImagePath != null) {
      camera._loadBackgroundImageFromPath(camera.backgroundImagePath!);
    }
    
    return camera;
  }

  void setBackgroundImage(ui.Image image){
    backgroundImage = image;
    notifyListeners();
  }

  Future<void> _loadBackgroundImageFromPath(String path) async {
    try {
      final ByteData data = await rootBundle.load(path);
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      backgroundImage = frameInfo.image;
      notifyListeners();
    } catch (e) {
      log('Failed to load background image: $e');
    }
  }


  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'camera',
      'tag' : 'camera',
      'name': name,
      'position': Entity.offsetToJson(position),
      'rotation': rotation,
      'width': width,
      'height': height,
      'layerNumber': layerNumber,
      'zoom': zoom,
      'isEditorCamera': isEditorCamera,
    };
  }

  

  void setViewportSize(Size size) {
    viewportSize = size;
    notifyListeners();
  }

  void pan(Offset delta) {
    position += delta;
    notifyListeners();
  }

  void setZoom(double newZoom) {
    zoom = newZoom.clamp(0.1, 5.0);
    notifyListeners();
  }

  void zoomAt(Offset point, double delta) {
    final newZoom = (zoom * delta).clamp(0.1, 5.0);
    final zoomFactor = newZoom / zoom;
    position = point - (point - position) * zoomFactor;
    zoom = newZoom;
    notifyListeners();
  }

  // Convert screen coordinates to world coordinates
  Offset screenToWorld(Offset screenPoint) {
    return (screenPoint / zoom) + position;
  }

  // Convert world coordinates to screen coordinates
  Offset worldToScreen(Offset worldPoint) {
    return (worldPoint - position) * zoom;
  }

  // Check if a world rectangle is visible in the viewport
  bool isRectVisible(Rect worldRect) {
    final viewportRect = Rect.fromLTWH(
      position.dx,
      position.dy,
    viewportSize.width / zoom,
      viewportSize.height / zoom,
    );
    return viewportRect.overlaps(worldRect);
  }

  // Get the world bounds visible in the viewport
  Rect getVisibleWorldBounds() {
    return Rect.fromLTWH(
      position.dx,
      position.dy,
      viewportSize.width / zoom,
      viewportSize.height / zoom,
    );
  }

  @override
  CameraEntity copy() {
    return CameraEntity(
      name: name,
      position: position,
      rotation: rotation,
      width: width,
      height: height,
      layerNumber: layerNumber,
      zoom: zoom,
      isEditorCamera: isEditorCamera,
    )
      ..components = {
        for (final entry in components.entries)
          entry.key: [for(final component in entry.value) component.copy()], // assumes each component has a .copy()
      }
      ..variables = Map<String, dynamic>.from(variables)
      ..widthScale = widthScale
      ..heigthScale = heigthScale;
  }
}



class CameraBackgroundPainter extends CustomPainter {
  final CameraEntity camera;
  final Size viewportSize;

  CameraBackgroundPainter({
    required this.camera,
    required this.viewportSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Fill with white background first (fallback)
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.transparent,
    );

    // Draw background image if available
    if (camera.backgroundImage != null) {
      final image = camera.backgroundImage!;
      
     
      final imageAspectRatio = image.width / image.height;
      final viewportAspectRatio = viewportSize.width / viewportSize.height;
      
      // Scale to fill the entire viewport
      double scaleX, scaleY;
      if (imageAspectRatio > viewportAspectRatio) {
        // Image is wider than viewport - scale by height
        scaleY = viewportSize.height;
        scaleX = scaleY * imageAspectRatio;
      } else {
        // Image is taller than viewport - scale by width
        scaleX = viewportSize.width;
        scaleY = scaleX / imageAspectRatio;
      }
      
      // Center the image in the viewport
      final offsetX = (viewportSize.width - scaleX) / 2;
      final offsetY = (viewportSize.height - scaleY) / 2;
      
      // Source rectangle (entire image)
      final srcRect = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      
      // Destination rectangle (scaled and centered in viewport)
      final dstRect = Rect.fromLTWH(
        offsetX,
        offsetY,
        scaleX,
        scaleY,
      );
      
      // Draw the background image
      canvas.drawImageRect(
        image,
        srcRect,
        dstRect,
        Paint()..filterQuality = FilterQuality.low, // Use low for pixel art, high for photos
      );
    }
  }

  @override
  bool shouldRepaint(covariant CameraBackgroundPainter oldDelegate) {
    return camera != oldDelegate.camera ||
        viewportSize != oldDelegate.viewportSize ||
        camera.backgroundImage != oldDelegate.camera.backgroundImage;
  }
}
