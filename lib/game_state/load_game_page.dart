import 'package:scratch_clone/core/app_config.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/animation_feature/data/frame_images.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_scene/test_game_loop.dart';
import 'package:scratch_clone/main_screen_and_loading_projects/presentation/project_loading_Screens.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class GameLoaderPage extends StatefulWidget {
  final String filename;
  const GameLoaderPage({super.key, required this.filename});

  @override
  State<GameLoaderPage> createState() => _GameLoaderPageState();
}

class _GameLoaderPageState extends State<GameLoaderPage> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _loadGame();
  }

  Future<void> _loadGame() async {
    try {
      final entityManager = context.read<EntityManager>();
      final uiElementManager = context.read<UiElementManager>();

      final String gameJsonString = await _loadGameJsonFromFile(widget.filename);
      final Map<String, dynamic> gameJson = jsonDecode(gameJsonString);

      entityManager.fromJson(gameJson);
      uiElementManager.fromJson(gameJson);

      await restoreFrameImages(entityManager);
      
      // Go to game view
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TestGameLoop()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load game: $e';
        _isLoading = false;
      });
    }
  }

  Future<String> _loadGameJsonFromFile(String filename) async {
    final uid = AppConfig.userId;
    if (uid == null) {
      return Future.error('User not authenticated');
    }
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$uid/$filename.json';
    final file = File(path);

    if (!await file.exists()) {
      return Future.error('Game JSON not found');
    }
    final fileContent = await file.readAsString();
    if (fileContent.isEmpty) {
      return Future.error('Game JSON is empty');
    }
    log('file content: $fileContent');
    return fileContent;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage ?? 'Unexpected error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoadProjectScreen()),
                (_) => false,
              ),
              child: const Text('Back to projects'),
            ),
          ],
        ),
      ),
    );
  }
}