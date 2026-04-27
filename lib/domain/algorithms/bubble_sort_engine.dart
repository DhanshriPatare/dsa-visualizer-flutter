import '../models.dart';

class BubbleSortEngine {
  static List<VisualizationState> generateSteps(List<int> input) {
    final steps = <VisualizationState>[];
    final arr = List<int>.from(input);
    final n = arr.length;
    var comparisons = 0;
    var swaps = 0;
    final sortedIndices = <int>[];

    void addStep(List<int> highlights, AlgorithmPhase phase, String message,
        List<int> sorted, int lineIndex) {
      steps.add(VisualizationState(
        array: List<int>.from(arr),
        highlights: List<int>.from(highlights),
        sortedIndices: List<int>.from(sorted),
        phase: phase,
        message: message,
        comparisons: comparisons,
        swaps: swaps,
        currentLineIndex: lineIndex,
      ));
    }

    addStep([], AlgorithmPhase.idle, 'Starting Bubble Sort — unsorted array',
        sortedIndices, 0);

    for (var i = 0; i < n - 1; i++) {
      var swapped = false;
      for (var j = 0; j < n - i - 1; j++) {
        comparisons++;
        addStep([j, j + 1], AlgorithmPhase.comparing,
            'Pass ${i + 1}: Comparing A[$j]=${arr[j]} and A[${j + 1}]=${arr[j + 1]}',
            sortedIndices, 5);

        if (arr[j] > arr[j + 1]) {
          addStep([j, j + 1], AlgorithmPhase.swapping,
              'A[$j]=${arr[j]} > A[${j + 1}]=${arr[j + 1]} — Swapping!',
              sortedIndices, 6);
          final t = arr[j];
          arr[j] = arr[j + 1];
          arr[j + 1] = t;
          swaps++;
          swapped = true;
          addStep([j, j + 1], AlgorithmPhase.swapping, 'Swapped! Array updated',
              sortedIndices, 7);
        } else {
          addStep([j, j + 1], AlgorithmPhase.comparing,
              'A[$j]=${arr[j]} ≤ A[${j + 1}]=${arr[j + 1]} — No swap needed',
              sortedIndices, 5);
        }
      }
      sortedIndices.add(n - 1 - i);
      addStep([], AlgorithmPhase.sorted,
          'Pass ${i + 1} complete — ${arr[n - 1 - i]} is now in its correct position',
          sortedIndices, 4);

      if (!swapped) {
        final all = List.generate(n, (k) => k);
        addStep([], AlgorithmPhase.done, 'Already sorted — early exit!', all, 10);
        return _finalise(steps);
      }
    }

    if (!sortedIndices.contains(0)) sortedIndices.add(0);
    addStep([], AlgorithmPhase.done,
        'Bubble Sort complete! $comparisons comparisons, $swaps swaps',
        List.generate(n, (k) => k), 12);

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
