import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/main_screen_and_loading_projects/presentation/project_loading_Screens.dart';
import 'package:scratch_clone/core/app_config.dart';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:scratch_clone/game_state/unsaved_changes_dialog.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/storage_cubit.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/authentacation_cubit.dart';
import 'package:scratch_clone/login_and_signup/presentation/login_screen.dart';
import 'package:scratch_clone/ui_element/ui_button/presentation/add_ui_element_button.dart';

class TestGameLoop extends StatefulWidget {
  const TestGameLoop({super.key});

  @override
  State<TestGameLoop> createState() => _TestGameLoopState();
}

class _TestGameLoopState extends State<TestGameLoop> {

  bool isPrefabExpanded = false;
  bool isGlobalVariablesExpanded = false;

  /// Hears the window being closed and the app going to the background.
  late final AppLifecycleListener _appLifecycle;

  /// While the game is playing: finishes once Stop has restored the scene.
  Future<void>? _playSession;

  @override
  void initState() {
    super.initState();
    // The project was just opened: that is its saved state.
    context.read<StorageCubit>().markSaved(context.read<World>());
    _appLifecycle = AppLifecycleListener(
      onExitRequested: _onExitRequested,
      onStateChange: _onAppStateChange,
    );
  }

  @override
  void dispose() {
    _appLifecycle.dispose();
    super.dispose();
  }

  /// The window is being closed (desktop): ask about unsaved work first.
  Future<AppExitResponse> _onExitRequested() async {
    await _stopPlaying(); // decide on the edited scene, not a played one
    if (!mounted) return AppExitResponse.exit;
    return await confirmLeaveProject(context)
        ? AppExitResponse.exit
        : AppExitResponse.cancel;
  }

  /// A phone can close a background app without asking, so save on the way
  /// there. Not while playing: that would save the played scene.
  void _onAppStateChange(AppLifecycleState state) {
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    if (state != AppLifecycleState.paused || _playSession != null) return;
    final storage = context.read<StorageCubit>();
    final world = context.read<World>();
    if (storage.hasUnsavedChanges(world)) storage.uploadCurrentJson(world);
  }

  /// Leaves the project through [goTo], after asking about unsaved work.
  Future<void> _leaveProject(Widget goTo) async {
    if (!await confirmLeaveProject(context)) return;
    if (!mounted) return;
    // pushAndRemoveUntil(..., (_) => false) removes every screen below, so
    // old project lists never pile up behind this one.
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => goTo), (_) => false);
  }

  void _startGame() => _playSession = _play();

  /// If the game is playing, stops it and waits until the scene is back.
  Future<void> _stopPlaying() async {
    final session = _playSession;
    if (session == null) return;
    _stopGame();
    await session;
  }

  /// Plays the game full screen. However the player leaves it, the scene
  /// goes back to exactly how it was before Play.
  Future<void> _play() async {
    final gameState = Provider.of<GameState>(context, listen: false);
    final storage = context.read<StorageCubit>();
    final world = context.read<World>();
    final beforePlay = SceneSnapshot.take(world.entities, world.ui);
    final savedBeforePlay = !storage.hasUnsavedChanges(world);
    // Errors are reported once per run; start this run with none.
    world.errors.clearErrors();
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
    world.entities.reset();
    await beforePlay.restore(world.entities, world.ui);
    // Same content as before Play, but loading gives node plugs new ids, so
    // the JSON text differs. Saved before Play means saved now.
    if (savedBeforePlay) storage.markSaved(world);
    gameState.isPlaying = false;
    _playSession = null;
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
    // Shows the result of every save: the Save button, and "Save" in the
    // unsaved-changes dialog.
    return BlocListener<StorageCubit, StorageState>(
      listener: (context, state) {
        if (state is! StorageSuccess && state is! StorageError) return;
        final failed = state is StorageError;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            backgroundColor: failed ? Colors.red[800] : Colors.green[800],
            content: Text(
              failed ? state.error : (state as StorageSuccess).message,
              style: const TextStyle(fontFamily: 'PressStart2P', fontSize: 10),
            ),
          ));
      },
      child: Scaffold(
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
                          callback: () async {
                            if (AppConfig.isOffline) {
                              await _leaveProject(const LoadProjectScreen());
                              return;
                            }
                            if (!await confirmLeaveProject(context)) return;
                            if (!context.mounted) return;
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
    ),
    );
  }
}