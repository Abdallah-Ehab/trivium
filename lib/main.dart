import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/core/app_config.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';
import 'package:scratch_clone/game_error.dart';
import 'package:scratch_clone/game_scene/inspector_tools_provider.dart';
import 'package:scratch_clone/game_state/game_state.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/authentacation_cubit.dart';
import 'package:scratch_clone/login_and_signup/presentation/lottie-screen.dart';
import 'package:scratch_clone/node_feature/data/node_component_index_provider.dart';
import 'package:scratch_clone/node_feature/domain/connection_provider.dart';
import 'package:scratch_clone/ui_element/ui_element_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_and_signup/presentation/cubit/storage_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.isOffline) {
    await Supabase.initialize(
        url: AppConfig.supabaseUrl, anonKey: AppConfig.supabaseAnonKey);
  }
  runApp(const TestApp());
}

class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_)=> GameErrorManager()),
        ChangeNotifierProvider(create: (_) => GameState()),
        ChangeNotifierProvider(create: (_) => UiElementManager()),
        ChangeNotifierProvider(create: (_) => EntityManager()),
        // The running game. For now it wraps the same shared managers as the
        // providers above; later each project gets its own World.
        Provider(
          create: (_) => World(
            entities: EntityManager(),
            ui: UiElementManager(),
            errors: GameErrorManager(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => ConnectionProvider()),
        ChangeNotifierProvider(create: (_) => NodeComponentIndexProvider(0)),
        ChangeNotifierProvider(create: (_)=> InspectorToolsProvider()),
        ChangeNotifierProvider(create: (context) {
          final entityManager =
              Provider.of<EntityManager>(context, listen: false);
          return entityManager.activeEntity;
        }),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthCubit(AppConfig.isOffline ? null : Supabase.instance.client),
          ),
          BlocProvider(
            create: (context) => StorageCubit(),
          ),
        ],

        child: const MaterialApp(
          home: GamepadScreen(),
        ),
      ),
    );
  }
}
