import '../models.dart';

class InsertionSortEngine {
  static List<VisualizationState> generateSteps(List<int> input) {
    final steps = <VisualizationState>[];
    final arr = List<int>.from(input);
    final n = arr.length;
    var comparisons = 0;
    var swaps = 0;
    final sortedIndices = <int>[0];

    void addStep(List<int> highlights, AlgorithmPhase phase, String message,
        List<int> sorted, int line) {
      steps.add(VisualizationState(
        array: List<int>.from(arr),
        highlights: List<int>.from(highlights),
        sortedIndices: List<int>.from(sorted),
        phase: phase,
        message: message,
        comparisons: comparisons,
        swaps: swaps,
        currentLineIndex: line,
      ));
    }

    addStep([0], AlgorithmPhase.sorted,
        'Starting Insertion Sort — first element is trivially sorted',
        sortedIndices, 0);

    for (var i = 1; i < n; i++) {
      final key = arr[i];
      var j = i - 1;
      addStep([i], AlgorithmPhase.comparing,
          'Picking A[$i]=$key as key to insert', sortedIndices, 3);

      while (j >= 0 && arr[j] > key) {
        comparisons++;
        addStep([j, j + 1], AlgorithmPhase.comparing,
            'A[$j]=${arr[j]} > key=$key — shift right', sortedIndices, 5);
        arr[j + 1] = arr[j];
        swaps++;
        addStep([j + 1], AlgorithmPhase.swapping,
            'Shifted A[$j]=${arr[j + 1]} to position ${j + 1}', sortedIndices, 6);
        j--;
      }
      if (j >= 0) comparisons++;
      arr[j + 1] = key;
      sortedIndices.add(i);
      final newSorted = List.generate(i + 1, (k) => k);
      addStep([j + 1], AlgorithmPhase.sorted,
          'Inserted $key at position ${j + 1} — sorted subarray is A[0..$i]',
          newSorted, 9);
    }

    addStep([], AlgorithmPhase.done,
        'Insertion Sort complete! $comparisons comparisons, $swaps shifts',
        List.generate(n, (k) => k), 10);

    final total = steps.length - 1;
    return [
      for (var i = 0; i < steps.length; i++)
        steps[i].copyWith(step: i, totalSteps: total)
    ];
  }
}
