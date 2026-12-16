import 'package:scratch_clone/node_feature/data/node_model.dart';

/// What happened when a node ran for one game step.
///
/// `sealed`: these three are the only kinds, so a `switch` over a [StepResult]
/// must handle all of them or it doesn't compile.
sealed class StepResult {
  const StepResult();
}

/// The node has finished. Carry on with [next] (null: the chain ends).
final class Done extends StepResult {
  final NodeModel? next;
  const Done(this.next);
}

/// The node isn't finished (a Wait still waiting, a body still running).
/// Run it again next step.
final class Running extends StepResult {
  const Running();
}

/// The node can't run. [node] is the one that broke, which may be inside
/// the body of the node that returned this.
final class Failed extends StepResult {
  final String message;
  final NodeModel node;
  const Failed(this.message, this.node);
}
