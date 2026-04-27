import '../models.dart';
import 'data_structure_op.dart';

class StackQueueEngine {
  static List<VisualizationState> generateStackSteps(List<DataStructureOp> ops) {
    final steps = <VisualizationState>[];
    final stack = <int>[];

    void snap(int activeIdx, AlgorithmPhase phase, String msg, int line) {
      steps.add(VisualizationState(
        stack: List<int>.from(stack),
        activeStackIndex: activeIdx,
        phase: phase,
        message: msg,
        currentLineIndex: line,
      ));
    }

    snap(-1, AlgorithmPhase.idle,
        'Stack initialized — empty stack ready for operations', 0);

    for (final op in ops) {
      if (op is PushOp) {
        snap(-1, AlgorithmPhase.pushing, 'Pushing ${op.value} onto the stack...', 4);
        stack.add(op.value);
        snap(stack.length - 1, AlgorithmPhase.pushing,
            'Pushed ${op.value} — top is now ${stack.last} at index ${stack.length - 1}', 5);
        snap(stack.length - 1, AlgorithmPhase.idle,
            'Stack size: ${stack.length}. Top element: ${stack.last}', 6);
      } else if (op is PopOp) {
        if (stack.isEmpty) {
          snap(-1, AlgorithmPhase.idle,
              'Cannot pop — stack is empty! (Stack Underflow)', 10);
        } else {
          final topVal = stack.last;
          snap(stack.length - 1, AlgorithmPhase.popping,
              'Popping top element $topVal...', 9);
          stack.removeLast();
          final newTop = stack.isNotEmpty ? stack.length - 1 : -1;
          snap(newTop, AlgorithmPhase.popping,
              'Popped $topVal — ${stack.isNotEmpty ? "new top is ${stack.last}" : "stack is now empty"}',
              10);
          snap(newTop, AlgorithmPhase.idle,
              'Stack size: ${stack.length}${stack.isNotEmpty ? ". Top: ${stack.last}" : ". Stack empty."}',
              11);
        }
      }
    }

    final finalIdx = stack.isNotEmpty ? stack.length - 1 : -1;
    snap(finalIdx, AlgorithmPhase.done,
        'All operations complete! Final stack size: ${stack.length}', 0);

    return _finalise(steps);
  }

  static List<VisualizationState> generateQueueSteps(List<DataStructureOp> ops) {
    final steps = <VisualizationState>[];
    final queue = <int>[];

    void snap(int activeIdx, AlgorithmPhase phase, String msg, int line) {
      steps.add(VisualizationState(
        stack: List<int>.from(queue),
        activeStackIndex: activeIdx,
        phase: phase,
        message: msg,
        currentLineIndex: line,
      ));
    }

    snap(-1, AlgorithmPhase.idle,
        'Queue initialized — empty queue ready for operations', 0);

    for (final op in ops) {
      if (op is PushOp) {
        snap(-1, AlgorithmPhase.pushing, 'Enqueueing ${op.value} at the rear...', 4);
        queue.add(op.value);
        snap(queue.length - 1, AlgorithmPhase.pushing,
            'Enqueued ${op.value} — rear is at index ${queue.length - 1}', 5);
        snap(0, AlgorithmPhase.idle,
            'Queue size: ${queue.length}. Front: ${queue.first}. Rear: ${queue.last}', 6);
      } else if (op is PopOp) {
        if (queue.isEmpty) {
          snap(-1, AlgorithmPhase.idle,
              'Cannot dequeue — queue is empty! (Queue Underflow)', 9);
        } else {
          final frontVal = queue.first;
          snap(0, AlgorithmPhase.popping,
              'Dequeueing front element $frontVal...', 9);
          queue.removeAt(0);
          snap(0, AlgorithmPhase.popping,
              'Dequeued $frontVal — ${queue.isNotEmpty ? "new front is ${queue.first}" : "queue is now empty"}',
              10);
          snap(queue.isNotEmpty ? 0 : -1, AlgorithmPhase.idle,
              'Queue size: ${queue.length}${queue.isNotEmpty ? ". Front: ${queue.first}" : ". Queue empty."}',
              11);
        }
      }
    }

    final finalIdx = queue.isNotEmpty ? 0 : -1;
    snap(finalIdx, AlgorithmPhase.done,
        'All operations complete! Final queue size: ${queue.length}', 0);

    return _finalise(steps);
  }

  static List<VisualizationState> _finalise(List<VisualizationState> steps) {
    final total = steps.length - 1;
    return [
      for (var i = 0; i < steps.length; i++)
        steps[i].copyWith(step: i, totalSteps: total)
    ];
  }
}
