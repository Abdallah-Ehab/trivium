
import 'package:flutter/material.dart';
import 'package:scratch_clone/core/ui_widgets/pixelated_buttons.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';

class AddChildDialog extends StatefulWidget {
  final void Function(String selectedEntity) onSubmit;
  

  const AddChildDialog({
    super.key,
    required this.onSubmit,
  });

  @override
  State<AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<AddChildDialog> {
  Entity? _selectedEntity;
  final allEntities = EntityManager().getAbsolutelyAllEntities();
  @override
  void initState() {
    super.initState();
    if (allEntities.isNotEmpty) {
      _selectedEntity = allEntities.first;
    }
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
        'Add Child Entity',
        style: TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 18,
          color: Colors.white,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Entity>(
            dropdownColor: const Color(0xFF333333),
            value: _selectedEntity,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            style: const TextStyle(
              fontFamily: 'PressStart2P',
              fontSize: 12,
              color: Colors.white,
            ),
            onChanged: (Entity? newValue) {
              setState(() {
                _selectedEntity = newValue;
              });
            },
            items: allEntities.map<DropdownMenuItem<Entity>>((entity) {
              return DropdownMenuItem<Entity>(
                value: entity,
                child: Text(entity.name),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        PixelArtButton(
          fontsize: 12,
          text: 'Cancel',
          callback: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 12),
        PixelArtButton(
          fontsize: 12,
          text: 'Add',
          callback: () {
            if (_selectedEntity != null) {
              widget.onSubmit(_selectedEntity!.name);
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}
