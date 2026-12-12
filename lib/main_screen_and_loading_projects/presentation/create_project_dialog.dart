import 'package:flutter/material.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_buttons.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_text_feild.dart';
import 'package:scratch_clone/main_screen_and_loading_projects/data/project_name.dart';

/// Asks for a new project's name.
///
/// Closes with the name when it can be used, or with null on Cancel. It only
/// asks: creating the file is the caller's job.
///
/// The text box's controller lives here, so every dialog starts empty and the
/// typed text is thrown away when the dialog closes.
class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key, required this.existingNames});

  /// Names already taken, to refuse duplicates.
  final Iterable<String> existingNames;

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _nameController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _create() {
    final name = _nameController.text.trim();
    final error = projectNameError(name, widget.existingNames);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.white, width: 2),
      ),
      backgroundColor: const Color(0xFF222222),
      title: const Text(
        'Create New Project',
        style: TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 18,
          color: Colors.white,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          PixelatedTextField(
            borderColor: Colors.white,
            keyboardType: TextInputType.text,
            onChanged: (_) {},
            hintText: 'Project Name',
            controller: _nameController,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ],
          const SizedBox(height: 16),
        ],
      ),
      actions: [
        PixelArtButton(
          fontsize: 12,
          callback: () => Navigator.of(context).pop(),
          text: 'Cancel',
        ),
        PixelArtButton(
          fontsize: 12,
          callback: _create,
          text: 'Create',
        ),
      ],
    );
  }
}
