import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_buttons.dart';

import '../login_and_signup/presentation/cubit/storage_cubit.dart';
import 'package:scratch_clone/core/world.dart';

/// Saves the open project. The result ("Project saved" or the error) is
/// shown by the editor, which listens to [StorageCubit].
class SaveGameButton extends StatelessWidget {
  const SaveGameButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StorageCubit, StorageState>(
      builder: (context, state) {
        final saving = state is StorageLoading;
        return PixelArtButton(
          text: saving ? 'Saving...' : 'Save Game',
          fontsize: 12,
          callback: () {
            if (saving) return;
            context.read<StorageCubit>().uploadCurrentJson(context.read<World>());
          },
        );
      },
    );
  }
}
