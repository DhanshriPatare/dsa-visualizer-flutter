import '../models.dart';

class BinarySearchEngine {
  static List<VisualizationState> generateSteps(List<int> input, int target) {
    final steps = <VisualizationState>[];
    final arr = List<int>.from(input)..sort();
    var comparisons = 0;
    final eliminated = <int>[];

    void addStep(List<int> highlights, AlgorithmPhase phase, String message,
        int? left, int? mid, int? right, int line) {
      final pointers = <String, int>{};
      if (left != null) pointers['left'] = left;
      if (mid != null) pointers['mid'] = mid;
      if (right != null) pointers['right'] = right;
      pointers['target'] = target;
      steps.add(VisualizationState(
        array: arr,
        highlights: List<int>.from(highlights),
        pointers: pointers,
        sortedIndices: List.generate(arr.length, (i) => i),
        phase: phase,
        message: message,
        comparisons: comparisons,
        currentLineIndex: line,
        eliminated: List<int>.from(eliminated),
      ));
    }

    addStep([], AlgorithmPhase.searching,
        'Binary Search: Looking for target = $target in sorted array',
        0, null, arr.length - 1, 0);

    var left = 0;
    var right = arr.length - 1;

    while (left <= right) {
      final mid = (left + right) ~/ 2;
      comparisons++;
      addStep([mid], AlgorithmPhase.searching,
          'Checking middle A[$mid]=${arr[mid]} | left=$left, right=$right',
          left, mid, right, 4);

      if (arr[mid] == target) {
        addStep([mid], AlgorithmPhase.found,
            '✓ Found $target at index $mid! Search complete in $comparisons comparison${comparisons > 1 ? "s" : ""}',
            left, mid, right, 6);
        return _finalise(steps);
      } else if (arr[mid] < target) {
        addStep([mid], AlgorithmPhase.searching,
            'A[$mid]=${arr[mid]} < $target — search right half, move left to ${mid + 1}',
            left, mid, right, 8);
        for (var k = left; k <= mid; k++) {
          if (!eliminated.contains(k)) eliminated.add(k);
        }
        left = mid + 1;
      } else {
        addStep([mid], AlgorithmPhase.searching,
            'A[$mid]=${arr[mid]} > $target — search left half, move right to ${mid - 1}',
            left, mid, right, 10);
        for (var k = mid; k <= right; k++) {
          if (!eliminated.contains(k)) eliminated.add(k);
        }
        right = mid - 1;
      }
    }

    addStep([], AlgorithmPhase.notFound,
        '✗ Target $target not found after $comparisons comparison${comparisons > 1 ? "s" : ""}',
        null, null, null, 13);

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
