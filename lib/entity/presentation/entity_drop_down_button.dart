import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratch_clone/entity/data/entity_manager.dart';

class EntitySelectorArrows extends StatefulWidget {
  const EntitySelectorArrows({super.key});

  @override
  State<EntitySelectorArrows> createState() => _EntitySelectorArrowsState();
}

class _EntitySelectorArrowsState extends State<EntitySelectorArrows> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    final entityManager = context.watch<EntityManager>();
    final allEntities =
        entityManager.entities.values.expand((map) => map.values).toList();
    final activeEntity = entityManager.activeEntity;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_left),
          color: Colors.white,
          onPressed: currentIndex > 0
              ? () {
                  setState(() {
                    currentIndex--;
                  });
                  final prev = allEntities[currentIndex];
                  entityManager.setActiveEntityByName(prev.name);
                }
              : null,
        ),
        ChangeNotifierProvider.value(
          value: entityManager,
          child: Flexible(
            child: Text(
              activeEntity?.name ?? 'empty',
              style: const TextStyle(
                fontFamily: 'PressStart2P',
                fontSize: 14,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.arrow_right),
          color: Colors.white,
          onPressed: currentIndex < allEntities.length - 1
              ? () {
                  setState(() {
                    currentIndex++;
                  });
                  final next = allEntities[currentIndex];
                  entityManager.setActiveEntityByName(next.name);
                }
              : null, // disabled at end
        ),
      ],
    );
  }
}
