import 'package:scratch_clone/core/world.dart';
import 'package:scratch_clone/entity/data/entity.dart';
import 'package:scratch_clone/node_feature/data/node_model.dart';

/// Runs a chain of nodes (each connected under the one before), one game
/// step at a time, and remembers where it stopped.
///
/// Used for the whole script and for every body: If, Else, While, Branch.
/// It never asks what kind of node it is running; each node's [NodeModel.run]
/// says whether it is done, still running, or broken.
class ChainRunner {
  /// Stops a chain that is connected back into itself from freezing the game.
  static const maxNodesPerStep = 10000;

  NodeModel? _current;

  /// Runs from where it stopped (or from [first]) until a node is still
  /// running ([Running]), a node breaks ([Failed]), or the chain ends
  /// ([Done]). After the end, the next call starts again from [first].
  StepResult step(NodeModel? first, Entity entity, Duration gameTime, World world) {
    _current ??= first;
    var nodesRun = 0;

    while (_current != null) {
      final node = _current!;
      if (++nodesRun > maxNodesPerStep) {
        _current = null;
        return Failed(
            'The script ran $maxNodesPerStep nodes in one step. '
            'Is a node connected back to one above it?',
            node);
      }

      switch (node.run(entity, gameTime, world)) {
        case Running():
          return const Running();
        case final Failed failed:
          // Stay on this node: the next step tries it again.
          return failed;
        case Done(:final next):
          node.reset(); // ready for the next time the chain reaches it
          _current = next;
      }
    }
    return const Done(null);
  }

  /// Forgets where it stopped: the next step starts from the top.
  void reset() => _current = null;
}
