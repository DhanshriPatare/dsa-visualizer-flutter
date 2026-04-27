import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

import '../domain/algorithms/binary_search_engine.dart';
import '../domain/algorithms/bubble_sort_engine.dart';
import '../domain/algorithms/data_structure_op.dart';
import '../domain/algorithms/insertion_sort_engine.dart';
import '../domain/algorithms/selection_sort_engine.dart';
import '../domain/algorithms/stack_queue_engine.dart';
import '../domain/models.dart';

enum PlaybackStatus { idle, playing, paused, done }

class VisualizationController extends ChangeNotifier {
  AlgorithmId? algorithmId;
  List<VisualizationState> steps = const [];
  int currentStepIndex = 0;
  VisualizationState currentState = const VisualizationState();
  PlaybackStatus playbackStatus = PlaybackStatus.idle;
  double speed = 1.0;

  List<int> inputArray = _generateRandom();
  int searchTarget = 42;
  List<DataStructureOp> stackOperations = _defaultOps();

  Timer? _playbackTimer;

  static List<int> _generateRandom([int size = 12]) {
    final r = Random();
    return List.generate(size, (_) => r.nextInt(90) + 10);
  }

  static List<DataStructureOp> _defaultOps() => const [
        PushOp(10),
        PushOp(25),
        PushOp(8),
        PushOp(42),
        PopOp(),
        PushOp(17),
        PopOp(),
        PopOp(),
      ];

  // ── derived ──────────────────────────────────────────────────────────────
  double get progress =>
      steps.length > 1 ? currentStepIndex / (steps.length - 1) : 0.0;
  bool get canStepBack => currentStepIndex > 0;
  bool get canStepForward => currentStepIndex < steps.length - 1;
  bool get isPlaying => playbackStatus == PlaybackStatus.playing;
  bool get hasSteps => steps.isNotEmpty;

  // ── init ─────────────────────────────────────────────────────────────────
  void initAlgorithm(AlgorithmId id) {
    _stopPlayback();
    final s = _buildSteps(id);
    algorithmId = id;
    steps = s;
    currentStepIndex = 0;
    currentState = s.isNotEmpty ? s.first : const VisualizationState();
    playbackStatus = PlaybackStatus.paused;
    notifyListeners();
  }

  List<VisualizationState> _buildSteps(AlgorithmId id) {
    switch (id) {
      case AlgorithmId.bubbleSort:
        return BubbleSortEngine.generateSteps(inputArray);
      case AlgorithmId.selectionSort:
        return SelectionSortEngine.generateSteps(inputArray);
      case AlgorithmId.insertionSort:
        return InsertionSortEngine.generateSteps(inputArray);
      case AlgorithmId.binarySearch:
        return BinarySearchEngine.generateSteps(inputArray, searchTarget);
      case AlgorithmId.stack:
        return StackQueueEngine.generateStackSteps(stackOperations);
      case AlgorithmId.queue:
        return StackQueueEngine.generateQueueSteps(stackOperations);
    }
  }

  // ── playback ─────────────────────────────────────────────────────────────
  void play() {
    if (!hasSteps) return;
    if (playbackStatus == PlaybackStatus.done) {
      reset();
      return;
    }
    playbackStatus = PlaybackStatus.playing;
    notifyListeners();
    _startLoop();
  }

  void pause() {
    _stopPlayback();
    playbackStatus = PlaybackStatus.paused;
    notifyListeners();
  }

  void stepForward() {
    _stopPlayback();
    if (!canStepForward) return;
    currentStepIndex++;
    currentState = steps[currentStepIndex];
    playbackStatus = PlaybackStatus.paused;
    notifyListeners();
  }

  void stepBackward() {
    _stopPlayback();
    if (!canStepBack) return;
    currentStepIndex--;
    currentState = steps[currentStepIndex];
    playbackStatus = PlaybackStatus.paused;
    notifyListeners();
  }

  void reset() {
    _stopPlayback();
    currentStepIndex = 0;
    currentState = steps.isNotEmpty ? steps.first : const VisualizationState();
    playbackStatus = PlaybackStatus.paused;
    notifyListeners();
  }

  void setSpeed(double s) {
    speed = s;
    notifyListeners();
    if (isPlaying) {
      _stopPlayback();
      _startLoop();
    }
  }

  void _startLoop() {
    final intervalMs = (800 / speed).round();
    _playbackTimer =
        Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!canStepForward) {
        playbackStatus = PlaybackStatus.done;
        _stopPlayback();
        notifyListeners();
        return;
      }
      currentStepIndex++;
      currentState = steps[currentStepIndex];
      notifyListeners();
    });
  }

  void _stopPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
  }

  // ── input config ─────────────────────────────────────────────────────────
  void setInputArray(List<int> arr) {
    inputArray = arr;
    notifyListeners();
  }

  void setSearchTarget(int t) {
    searchTarget = t;
    notifyListeners();
  }

  void setStackOperations(List<DataStructureOp> ops) {
    stackOperations = ops;
    notifyListeners();
  }

  void generateRandomArray([int size = 12]) {
    inputArray = _generateRandom(size);
    notifyListeners();
  }

  @override
  void dispose() {
    _stopPlayback();
    super.dispose();
  }
}
