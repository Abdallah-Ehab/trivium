import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_scene/full_screen_game_view.dart';
import 'package:scratch_clone/game_scene/game_scene.dart';
import 'package:scratch_clone/game_state/game_state.dart';

class TestGameLoop extends StatefulWidget {
  const TestGameLoop({super.key});

  @override
  State<TestGameLoop> createState() => _TestGameLoopState();
}

class _TestGameLoopState extends State<TestGameLoop> {
  void _startGame() async {
    final gameState = Provider.of<GameState>(context, listen: false);
    gameState.isPlaying = true;
    
    // Navigate to fullscreen game view
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullscreenGameView(
          onStop: _stopGame,
        ),
      ),
    );
    
  }

  void _stopGame() {
    final gameState = Provider.of<GameState>(context, listen: false);
    gameState.isPlaying = false;
    EntityManager().reset();
    
    // Pop back to editor if we're in fullscreen
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context, listen: false);
    
    return Scaffold(
      backgroundColor: Color(0xFF222222),
      body: const GameScene(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          ChangeNotifierProvider.value(
            value: gameState,
            child: Consumer<GameState>(
              builder: (context, gameState, child) => IconButton(
                color: Colors.white,
                onPressed: () {
                  if (gameState.isPlaying) {
                    _stopGame();
                  } else {
                    _startGame();
                  }
                },
                icon: gameState.isPlaying
                    ? const Icon(Icons.stop)
                    : const Icon(Icons.play_arrow),
              ),
            ),
          ),
        ],
      ),
    );
  }
}