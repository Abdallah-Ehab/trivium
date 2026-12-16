import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_buttons.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/login_and_signup/presentation/cubit/storage_cubit.dart';

/// What to do with unsaved work when leaving a project.
enum LeaveChoice { save, discard, cancel }

/// Asks "Save / Don't save / Cancel". Closes with the [LeaveChoice].
class UnsavedChangesDialog extends StatelessWidget {
  const UnsavedChangesDialog({super.key});

  static const _textStyle = TextStyle(
    fontFamily: 'PressStart2P',
    fontSize: 10,
    color: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    void choose(LeaveChoice choice) => Navigator.of(context).pop(choice);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.white, width: 2),
      ),
      backgroundColor: const Color(0xFF222222),
      title: const Text('Unsaved changes',
          style: TextStyle(
              fontFamily: 'PressStart2P', fontSize: 16, color: Colors.white)),
      content: const Text(
          'This project has changes that are not saved. Save them before leaving?',
          style: _textStyle),
      actions: [
        PixelArtButton(
            fontsize: 10,
            text: 'Cancel',
            callback: () => choose(LeaveChoice.cancel)),
        PixelArtButton(
            fontsize: 10,
            text: "Don't save",
            callback: () => choose(LeaveChoice.discard)),
        PixelArtButton(
            fontsize: 10,
            text: 'Save',
            callback: () => choose(LeaveChoice.save)),
      ],
    );
  }
}

/// Call before leaving the open project. Returns true when it's OK to leave:
/// nothing is unsaved, the user chose "Don't save", or saving worked.
/// A failed save returns false, so the user stays and keeps their work.
Future<bool> confirmLeaveProject(BuildContext context) async {
  final storage = context.read<StorageCubit>();
  final world = context.read<World>();
  if (!storage.hasUnsavedChanges(world)) return true;

  final choice = await showDialog<LeaveChoice>(
    context: context,
    builder: (_) => const UnsavedChangesDialog(),
  );
  switch (choice) {
    case LeaveChoice.discard:
      return true;
    case LeaveChoice.save:
      return storage.uploadCurrentJson(world);
    case LeaveChoice.cancel:
    case null: // tapped outside the dialog
      return false;
  }
}
