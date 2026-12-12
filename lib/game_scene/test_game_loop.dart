import 'package:scratch_clone/main_screen_and_loading_projects/presentation/project_loading_Screens.dart';
import 'package:scratch_clone/core/app_config.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_buttons.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/entity/presentation/add_component_button.dart';
import 'package:scratch_clone/entity/presentation/add_to_prefabs_button.dart';
import 'package:scratch_clone/entity/presentation/create_entity_button.dart';
import 'package:scratch_clone/game_scene/add_global_variable_button.dart';
import 'package:scratch_clone/game_scene/full_screen_game_view.dart';
import 'package:scratch_clone/game_scene/game_scene.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/game_state/save_game.dart';
import 'package:scratch_clone/game_state/scene_snapshot.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/authentacation_cubit.dart';
import 'package:scratch_clone/login_and_signup/presentation/login_screen.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';

class TestGameLoop extends StatefulWidget {
  const TestGameLoop({super.key});

  @override
  State<TestGameLoop> createState() => _TestGameLoopState();
}

class _TestGameLoopState extends State<TestGameLoop> {

  bool isPrefabExpanded = false;
  bool isGlobalVariablesExpanded = false;

  /// Plays the game full screen. However the player leaves it, the scene
  /// goes back to exactly how it was before Play.
  Future<void> _startGame() async {
    final gameState = Provider.of<GameState>(context, listen: false);
    final beforePlay = SceneSnapshot.take(EntityManager(), UiElementManager());
    gameState.isPlaying = true;

    // Waits here until the full-screen game is closed.
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullscreenGameView(
          onStop: _stopGame,
        ),
      ),
    );

    // Stop what the played scene still has running (sounds, destroy timers),
    // then throw that scene away and bring back the one from before Play.
    EntityManager().reset();
    await beforePlay.restore(EntityManager(), UiElementManager());
    gameState.isPlaying = false;
  }

  /// Closes the full-screen game; _startGame does the rest.
  void _stopGame() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context, listen: false);
    final entityManager = context.read<EntityManager>();
    return Scaffold(
      drawer: Drawer(
            backgroundColor: Colors.transparent,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CreateEntityButton(),
                      SizedBox(
                        height: 20,
                      ),
                      AddToPrefabsButton(),
                      SizedBox(
                        height: 20,
                      ),
                      AddComponentButton(),
                      SizedBox(
                        height: 20,
                      ),
                      AddUIElementButton(),
                      SizedBox(
                        height: 20,
                      ),
                      AddGlobalVariableButton(),
                      SizedBox(height: 20),
                      ChangeNotifierProvider.value(
                        value: entityManager,
                        child: Consumer<EntityManager>(
                          builder: (context, entityManager, child) =>
                              buildPrefabs(
                            title: "Prefabs",
                            prefabs: entityManager.prefabs,
                            isExpanded: isPrefabExpanded,
                            onToggle: () => setState(() {
                              isPrefabExpanded = !isPrefabExpanded;
                            }),
                          ),
                        ),
                      ),
                      ChangeNotifierProvider.value(
                        value: entityManager,
                        child: Consumer<EntityManager>(
                          builder: (context, value, child) {
                            return buildGlobalVariables(
                                title: 'glolab variables',
                                variables: entityManager.globalVariables,
                                isExpanded: isGlobalVariablesExpanded,
                                onToggle: () => setState(() {
                                      isGlobalVariablesExpanded =
                                          !isGlobalVariablesExpanded;
                                    }),
                                onVariableChanged:
                                    (String variableName, newValue) {
                                  entityManager.setGlobalVariable(
                                      variableName, newValue);
                                });
                          },
                        ),
                      ),
                      // Spacer(),
                      PixelArtButton(
                          text: AppConfig.isOffline ? "projects" : "log out",
                          callback: () {
                            // pushAndRemoveUntil(..., (_) => false) removes
                            // every screen below, so old project lists never
                            // pile up behind this one.
                            if (AppConfig.isOffline) {
                              Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoadProjectScreen(),
                                  ),
                                  (_) => false);
                              return;
                            }
                            context.read<AuthCubit>().signOut();
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                                (_) => false);
                          },
                          fontsize: 12),
                      SizedBox(
                        height: 20,
                      ),
                      SaveGameButton()
                    ],
                  ),
                ),
              ),
            ),
          ),
      backgroundColor:Colors.black,
      body: const GameScene(),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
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