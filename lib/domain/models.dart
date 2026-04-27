import 'package:flutter/material.dart';

enum AlgorithmId {
  bubbleSort,
  selectionSort,
  insertionSort,
  binarySearch,
  stack,
  queue,
}

enum AlgorithmCategory { sorting, searching, dataStructures }

extension AlgorithmCategoryX on AlgorithmCategory {
  String get displayName => switch (this) {
        AlgorithmCategory.sorting => 'Sorting',
        AlgorithmCategory.searching => 'Searching',
        AlgorithmCategory.dataStructures => 'Data Structures',
      };

  IconData get icon => switch (this) {
        AlgorithmCategory.sorting => Icons.bar_chart,
        AlgorithmCategory.searching => Icons.search,
        AlgorithmCategory.dataStructures => Icons.layers,
      };
}

enum Difficulty { beginner, intermediate, advanced }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
        Difficulty.beginner => 'Beginner',
        Difficulty.intermediate => 'Intermediate',
        Difficulty.advanced => 'Advanced',
      };
}

class TimeComplexity {
  final String best, average, worst;
  const TimeComplexity(this.best, this.average, this.worst);
}

class AlgorithmMeta {
  final AlgorithmId id;
  final String name;
  final AlgorithmCategory category;
  final TimeComplexity timeComplexity;
  final String spaceComplexity;
  final String shortDescription;
  final String explanation;
  final List<String> pseudocode;
  final Difficulty difficulty;
  final bool isStable;
  final bool isInPlace;
  final bool requiresSorted;

  const AlgorithmMeta({
    required this.id,
    required this.name,
    required this.category,
    required this.timeComplexity,
    required this.spaceComplexity,
    required this.shortDescription,
    required this.explanation,
    required this.pseudocode,
    required this.difficulty,
    required this.isStable,
    required this.isInPlace,
    this.requiresSorted = false,
  });
}

enum AlgorithmPhase {
  idle,
  comparing,
  swapping,
  sorted,
  searching,
  found,
  notFound,
  pushing,
  popping,
  done,
}

extension AlgorithmPhaseX on AlgorithmPhase {
  String get displayName => switch (this) {
        AlgorithmPhase.idle => 'IDLE',
        AlgorithmPhase.comparing => 'COMPARING',
        AlgorithmPhase.swapping => 'SWAPPING',
        AlgorithmPhase.sorted => 'SORTED',
        AlgorithmPhase.searching => 'SEARCHING',
        AlgorithmPhase.found => 'FOUND',
        AlgorithmPhase.notFound => 'NOT FOUND',
        AlgorithmPhase.pushing => 'PUSHING',
        AlgorithmPhase.popping => 'POPPING',
        AlgorithmPhase.done => 'DONE',
      };
}

class VisualizationState {
  final List<int> array;
  final List<int> highlights;
  final Map<String, int> pointers;
  final List<int> sortedIndices;
  final List<int> stack;
  final int activeStackIndex;
  final AlgorithmPhase phase;
  final String message;
  final int step;
  final int totalSteps;
  final int comparisons;
  final int swaps;
  final int currentLineIndex;
  final List<int> eliminated;

  const VisualizationState({
    this.array = const [],
    this.highlights = const [],
    this.pointers = const {},
    this.sortedIndices = const [],
    this.stack = const [],
    this.activeStackIndex = -1,
    this.phase = AlgorithmPhase.idle,
    this.message = 'Press Play to start the visualization',
    this.step = 0,
    this.totalSteps = 0,
    this.comparisons = 0,
    this.swaps = 0,
    this.currentLineIndex = -1,
    this.eliminated = const [],
  });

  VisualizationState copyWith({
    List<int>? array,
    List<int>? highlights,
    Map<String, int>? pointers,
    List<int>? sortedIndices,
    List<int>? stack,
    int? activeStackIndex,
    AlgorithmPhase? phase,
    String? message,
    int? step,
    int? totalSteps,
    int? comparisons,
    int? swaps,
    int? currentLineIndex,
    List<int>? eliminated,
  }) =>
      VisualizationState(
        array: array ?? this.array,
        highlights: highlights ?? this.highlights,
        pointers: pointers ?? this.pointers,
        sortedIndices: sortedIndices ?? this.sortedIndices,
        stack: stack ?? this.stack,
        activeStackIndex: activeStackIndex ?? this.activeStackIndex,
        phase: phase ?? this.phase,
        message: message ?? this.message,
        step: step ?? this.step,
        totalSteps: totalSteps ?? this.totalSteps,
        comparisons: comparisons ?? this.comparisons,
        swaps: swaps ?? this.swaps,
        currentLineIndex: currentLineIndex ?? this.currentLineIndex,
        eliminated: eliminated ?? this.eliminated,
      );
}

enum ElementColorKey {
  defaultColor,
  comparing,
  swapping,
  sorted,
  pointer,
  found,
  eliminated,
  active,
}

ElementColorKey getElementColorKey(int index, VisualizationState state) {
  if (state.phase == AlgorithmPhase.found && state.highlights.contains(index)) {
    return ElementColorKey.found;
  }
  if (state.pointers['mid'] == index) return ElementColorKey.pointer;
  if (state.pointers['left'] == index || state.pointers['right'] == index) {
    return ElementColorKey.comparing;
  }
  if (state.eliminated.contains(index)) return ElementColorKey.eliminated;
  if (state.sortedIndices.contains(index)) return ElementColorKey.sorted;
  if (state.highlights.contains(index)) {
    return state.phase == AlgorithmPhase.swapping
        ? ElementColorKey.swapping
        : ElementColorKey.comparing;
  }
  return ElementColorKey.defaultColor;
}

// ─── Registry ──────────────────────────────────────────────────────────────
class AlgorithmRegistry {
  static final List<AlgorithmMeta> all = [
    AlgorithmMeta(
      id: AlgorithmId.bubbleSort,
      name: 'Bubble Sort',
      category: AlgorithmCategory.sorting,
      timeComplexity: const TimeComplexity('O(n)', 'O(n²)', 'O(n²)'),
      spaceComplexity: 'O(1)',
      shortDescription: 'Repeatedly swaps adjacent elements that are in the wrong order',
      explanation: '''
Bubble Sort is the simplest sorting algorithm. It works by repeatedly stepping through the list, comparing adjacent elements, and swapping them if they are in the wrong order.

Larger elements "bubble up" to the end of the array in each pass. After each full pass, at least one more element is in its correct final position.

Despite being simple to implement, Bubble Sort is rarely used in practice because it's very slow for large datasets. However, it's excellent for learning algorithm fundamentals and can detect a sorted array early via the swap flag.''',
      pseudocode: const [
        'procedure bubbleSort(A)',
        '  n ← length(A)',
        '  for i ← 0 to n-1 do',
        '    swapped ← false',
        '    for j ← 0 to n-i-2 do',
        '      if A[j] > A[j+1] then',
        '        swap(A[j], A[j+1])',
        '        swapped ← true',
        '      end if',
        '    end for',
        '    if not swapped then break',
        '  end for',
        'end procedure',
      ],
      difficulty: Difficulty.beginner,
      isStable: true,
      isInPlace: true,
    ),
    AlgorithmMeta(
      id: AlgorithmId.selectionSort,
      name: 'Selection Sort',
      category: AlgorithmCategory.sorting,
      timeComplexity: const TimeComplexity('O(n²)', 'O(n²)', 'O(n²)'),
      spaceComplexity: 'O(1)',
      shortDescription: 'Finds the minimum element and places it at the beginning',
      explanation: '''
Selection Sort divides the array into two parts: a sorted subarray and an unsorted subarray. Initially, the sorted subarray is empty.

In each iteration, the algorithm finds the minimum element from the unsorted subarray and swaps it with the leftmost unsorted element, growing the sorted subarray by one.

Selection Sort always performs O(n²) comparisons regardless of input order. However, it makes the minimum number of swaps — at most n−1.''',
      pseudocode: const [
        'procedure selectionSort(A)',
        '  n ← length(A)',
        '  for i ← 0 to n-1 do',
        '    minIdx ← i',
        '    for j ← i+1 to n-1 do',
        '      if A[j] < A[minIdx] then',
        '        minIdx ← j',
        '      end if',
        '    end for',
        '    if minIdx ≠ i then',
        '      swap(A[i], A[minIdx])',
        '    end if',
        '  end for',
        'end procedure',
      ],
      difficulty: Difficulty.beginner,
      isStable: false,
      isInPlace: true,
    ),
    AlgorithmMeta(
      id: AlgorithmId.insertionSort,
      name: 'Insertion Sort',
      category: AlgorithmCategory.sorting,
      timeComplexity: const TimeComplexity('O(n)', 'O(n²)', 'O(n²)'),
      spaceComplexity: 'O(1)',
      shortDescription: 'Builds a sorted array by inserting elements one at a time',
      explanation: '''
Insertion Sort builds a sorted array one element at a time by inserting each new element into its correct position within the already-sorted portion.

It's similar to how you sort playing cards — pick up a card and slide it into the right spot among the cards you're already holding.

Insertion Sort is adaptive: it runs in O(n) time when the array is nearly sorted. It's also online — it can sort as it receives new data. For small or nearly-sorted arrays, it outperforms more complex algorithms.''',
      pseudocode: const [
        'procedure insertionSort(A)',
        '  n ← length(A)',
        '  for i ← 1 to n-1 do',
        '    key ← A[i]',
        '    j ← i - 1',
        '    while j >= 0 and A[j] > key do',
        '      A[j+1] ← A[j]',
        '      j ← j - 1',
        '    end while',
        '    A[j+1] ← key',
        '  end for',
        'end procedure',
      ],
      difficulty: Difficulty.beginner,
      isStable: true,
      isInPlace: true,
    ),
    AlgorithmMeta(
      id: AlgorithmId.binarySearch,
      name: 'Binary Search',
      category: AlgorithmCategory.searching,
      timeComplexity: const TimeComplexity('O(1)', 'O(log n)', 'O(log n)'),
      spaceComplexity: 'O(1)',
      shortDescription: 'Searches a sorted array by repeatedly halving the search space',
      explanation: '''
Binary Search is a fast algorithm that works on sorted arrays. It repeatedly divides the search space in half by comparing the target with the middle element.

If the target equals the middle element, we're done. If the target is less, we search the left half. If greater, we search the right half. This continues until the element is found or the search space is empty.

Binary Search has O(log n) complexity — it can search a million elements in just 20 steps! However, it requires the array to be sorted first.''',
      pseudocode: const [
        'function binarySearch(A, target)',
        '  left ← 0',
        '  right ← length(A) - 1',
        '  while left <= right do',
        '    mid ← floor((left + right) / 2)',
        '    if A[mid] = target then',
        '      return mid',
        '    else if A[mid] < target then',
        '      left ← mid + 1',
        '    else',
        '      right ← mid - 1',
        '    end if',
        '  end while',
        '  return -1',
        'end function',
      ],
      difficulty: Difficulty.intermediate,
      isStable: true,
      isInPlace: true,
      requiresSorted: true,
    ),
    AlgorithmMeta(
      id: AlgorithmId.stack,
      name: 'Stack',
      category: AlgorithmCategory.dataStructures,
      timeComplexity: const TimeComplexity('O(1)', 'O(1)', 'O(1)'),
      spaceComplexity: 'O(n)',
      shortDescription: 'LIFO data structure — Last In, First Out',
      explanation: '''
A Stack is a linear data structure that follows the LIFO (Last In, First Out) principle — the last element added is the first one removed.

Think of a stack of plates: you add to the top (push) and remove from the top (pop). You can also peek at the top element without removing it.

Stacks are fundamental in computer science: they power function call management (call stack), undo operations, expression evaluation, backtracking algorithms, and browser history navigation.''',
      pseudocode: const [
        'class Stack:',
        '  data ← []',
        '',
        '  procedure push(value)',
        '    data.append(value)',
        '    top ← size - 1',
        '  end procedure',
        '',
        '  procedure pop()',
        '    if isEmpty() then error',
        '    value ← data[top]',
        '    data.removeLast()',
        '    return value',
        '  end procedure',
        '',
        '  function peek()',
        '    return data[top]',
        '  end function',
      ],
      difficulty: Difficulty.beginner,
      isStable: true,
      isInPlace: false,
    ),
    AlgorithmMeta(
      id: AlgorithmId.queue,
      name: 'Queue',
      category: AlgorithmCategory.dataStructures,
      timeComplexity: const TimeComplexity('O(1)', 'O(1)', 'O(1)'),
      spaceComplexity: 'O(n)',
      shortDescription: 'FIFO data structure — First In, First Out',
      explanation: '''
A Queue is a linear data structure that follows the FIFO (First In, First Out) principle — the first element added is the first one removed.

Think of a queue at a ticket counter: people join at the back (enqueue) and are served from the front (dequeue).

Queues are essential in operating systems for process scheduling, in networking for packet buffering, in BFS graph traversal, and in event-driven systems for message handling.''',
      pseudocode: const [
        'class Queue:',
        '  data ← []',
        '  front ← 0',
        '',
        '  procedure enqueue(value)',
        '    data.append(value)',
        '  end procedure',
        '',
        '  procedure dequeue()',
        '    if isEmpty() then error',
        '    value ← data[front]',
        '    front ← front + 1',
        '    return value',
        '  end procedure',
        '',
        '  function peek()',
        '    return data[front]',
        '  end function',
      ],
      difficulty: Difficulty.beginner,
      isStable: true,
      isInPlace: false,
    ),
  ];

  static AlgorithmMeta getById(AlgorithmId id) =>
      all.firstWhere((a) => a.id == id);

  static List<AlgorithmMeta> getByCategory(AlgorithmCategory c) =>
      all.where((a) => a.category == c).toList();
}
