import '../models.dart';

class SelectionSortEngine {
  static List<VisualizationState> generateSteps(List<int> input) {
    final steps = <VisualizationState>[];
    final arr = List<int>.from(input);
    final n = arr.length;
    var comparisons = 0;
    var swaps = 0;
    final sortedIndices = <int>[];

    void addStep(List<int> highlights, AlgorithmPhase phase, String message, int line) {
      steps.add(VisualizationState(
        array: List<int>.from(arr),
        highlights: List<int>.from(highlights),
        sortedIndices: List<int>.from(sortedIndices),
        phase: phase,
        message: message,
        comparisons: comparisons,
        swaps: swaps,
        currentLineIndex: line,
      ));
    }

    addStep([], AlgorithmPhase.idle, 'Starting Selection Sort', 0);

    for (var i = 0; i < n - 1; i++) {
      var minIdx = i;
      addStep([i], AlgorithmPhase.comparing,
          'Pass ${i + 1}: Finding minimum in A[$i..${n - 1}]', 3);

      for (var j = i + 1; j < n; j++) {
        comparisons++;
        addStep([minIdx, j], AlgorithmPhase.comparing,
            'Comparing A[$j]=${arr[j]} with current min A[$minIdx]=${arr[minIdx]}', 5);
        if (arr[j] < arr[minIdx]) {
          minIdx = j;
          addStep([minIdx], AlgorithmPhase.comparing,
              'New minimum found: A[$minIdx]=${arr[minIdx]}', 6);
        }
      }

      if (minIdx != i) {
        addStep([i, minIdx], AlgorithmPhase.swapping,
            'Swapping minimum A[$minIdx]=${arr[minIdx]} to position $i', 10);
        final t = arr[i];
        arr[i] = arr[minIdx];
        arr[minIdx] = t;
        swaps++;
        addStep([i], AlgorithmPhase.swapping,
            'Placed ${arr[i]} at position $i', 10);
      }

      sortedIndices.add(i);
      addStep([], AlgorithmPhase.sorted,
          'Position $i sorted with value ${arr[i]}', 3);
    }

    sortedIndices.add(n - 1);
    addStep([], AlgorithmPhase.done,
        'Selection Sort complete! $comparisons comparisons, $swaps swaps', 12);

    final total = steps.length - 1;
    return [
      for (var i = 0; i < steps.length; i++)
        steps[i].copyWith(step: i, totalSteps: total)
    ];
  }
}
