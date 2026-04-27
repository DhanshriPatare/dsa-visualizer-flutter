import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../state/visualization_controller.dart';
import '../theme/colors.dart';
import '../widgets/binary_search_canvas.dart';
import '../widgets/sorting_canvas.dart';
import '../widgets/stack_canvas.dart';

class VisualizationScreen extends StatefulWidget {
  final AlgorithmId algorithmId;
  const VisualizationScreen({super.key, required this.algorithmId});

  @override
  State<VisualizationScreen> createState() => _VisualizationScreenState();
}

class _VisualizationScreenState extends State<VisualizationScreen> {
  late final VisualizationController controller;
  bool _showConfig = false;

  @override
  void initState() {
    super.initState();
    controller = VisualizationController();
    controller.initAlgorithm(widget.algorithmId);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final algo = AlgorithmRegistry.getById(widget.algorithmId);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(algo.name,
                style:
                    tt.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
            Text('Visualization',
                style: tt.labelSmall!
                    .copyWith(color: cs.onSurface.withOpacity(0.5))),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showConfig = !_showConfig),
            icon: const Icon(Icons.tune, size: 16),
            label: const Text('Configure'),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final state = controller.currentState;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: _showConfig
                      ? _ConfigPanel(
                          algorithmId: widget.algorithmId,
                          controller: controller,
                          onApply: () {
                            controller.initAlgorithm(widget.algorithmId);
                            setState(() => _showConfig = false);
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PhaseChip(phase: state.phase.displayName),
                    Row(
                      children: [
                        if (state.comparisons > 0)
                          _StatLabel('${state.comparisons} comparisons'),
                        if (state.swaps > 0) ...[
                          const SizedBox(width: 12),
                          _StatLabel('${state.swaps} swaps'),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 260),
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: controller.hasSteps
                        ? _buildCanvas(widget.algorithmId, state)
                        : const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: cs.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.info, size: 16, color: cs.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(state.message,
                            style: tt.bodySmall!.copyWith(
                                color: cs.onSurfaceVariant, height: 18 / 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _PlaybackControls(controller: controller),
                const SizedBox(height: 12),
                if (algo.pseudocode.isNotEmpty)
                  _PseudocodePanel(
                    pseudocode: algo.pseudocode,
                    currentLine: state.currentLineIndex,
                  ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCanvas(AlgorithmId id, VisualizationState state) {
    switch (id) {
      case AlgorithmId.bubbleSort:
      case AlgorithmId.selectionSort:
      case AlgorithmId.insertionSort:
        return SortingCanvas(state: state);
      case AlgorithmId.binarySearch:
        return BinarySearchCanvas(state: state);
      case AlgorithmId.stack:
        return StackCanvas(state: state, isQueue: false);
      case AlgorithmId.queue:
        return StackCanvas(state: state, isQueue: true);
    }
  }
}

class _PhaseChip extends StatelessWidget {
  final String phase;
  const _PhaseChip({required this.phase});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = switch (phase.toUpperCase()) {
      'COMPARING' => (cs.secondaryContainer, cs.onSecondaryContainer),
      'SWAPPING' => (cs.errorContainer, cs.onErrorContainer),
      'SORTED' => (cs.tertiaryContainer, cs.onTertiaryContainer),
      'SEARCHING' => (cs.primaryContainer, cs.onPrimaryContainer),
      'FOUND' => (cs.tertiaryContainer, cs.onTertiaryContainer),
      'NOT FOUND' => (cs.errorContainer, cs.onErrorContainer),
      'PUSHING' => (cs.primaryContainer, cs.onPrimaryContainer),
      'POPPING' => (cs.secondaryContainer, cs.onSecondaryContainer),
      'DONE' => (cs.tertiaryContainer, cs.onTertiaryContainer),
      _ => (cs.surfaceVariant, cs.onSurfaceVariant),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Container(
        key: ValueKey(phase),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(phase,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: fg,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                )),
      ),
    );
  }
}

class _StatLabel extends StatelessWidget {
  final String text;
  const _StatLabel(this.text);
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(text,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
              color: cs.onSurface.withOpacity(0.5),
              fontWeight: FontWeight.w500,
            ));
  }
}

class _PlaybackControls extends StatelessWidget {
  final VisualizationController controller;
  const _PlaybackControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final progress = controller.progress;
    final stepCount = (controller.steps.length - 1).clamp(0, 9999);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Step ${controller.currentStepIndex} of $stepCount',
                    style: tt.labelSmall!
                        .copyWith(color: cs.onSurface.withOpacity(0.5))),
                Text('${(progress * 100).toInt()}%',
                    style: tt.labelSmall!
                        .copyWith(color: cs.onSurface.withOpacity(0.5))),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: cs.surfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: controller.hasSteps &&
                              controller.currentStepIndex > 0
                          ? controller.reset
                          : null,
                      icon: const Icon(Icons.restart_alt),
                      iconSize: 20,
                      tooltip: 'Reset',
                    ),
                    IconButton(
                      onPressed: controller.canStepBack
                          ? controller.stepBackward
                          : null,
                      icon: const Icon(Icons.skip_previous),
                      iconSize: 22,
                      tooltip: 'Step Back',
                    ),
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: const CircleBorder(),
                        ),
                        onPressed: controller.hasSteps
                            ? () {
                                if (controller.isPlaying) {
                                  controller.pause();
                                } else {
                                  controller.play();
                                }
                              }
                            : null,
                        child: Icon(
                          controller.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          size: 26,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: controller.canStepForward
                          ? controller.stepForward
                          : null,
                      icon: const Icon(Icons.skip_next),
                      iconSize: 22,
                      tooltip: 'Step Forward',
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.speed,
                        size: 14,
                        color: cs.onSurface.withOpacity(0.4)),
                    const SizedBox(width: 4),
                    for (final spd in const [0.5, 1.0, 2.0, 3.0])
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _SpeedChip(
                          label:
                              spd == 0.5 ? '0.5x' : '${spd.toInt()}x',
                          active: controller.speed == spd,
                          onTap: () => controller.setSpeed(spd),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SpeedChip(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = active ? cs.primary : cs.surfaceVariant;
    final fg = active ? cs.onPrimary : cs.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .labelSmall!
                .copyWith(color: fg, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _PseudocodePanel extends StatelessWidget {
  final List<String> pseudocode;
  final int currentLine;
  const _PseudocodePanel(
      {required this.pseudocode, required this.currentLine});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: cs.surfaceVariant,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.code, size: 16, color: cs.primary),
                const SizedBox(width: 8),
                Text('Pseudocode',
                    style: tt.titleSmall!
                        .copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('— current line highlighted',
                      style: tt.labelSmall!.copyWith(
                          color:
                              cs.onSurfaceVariant.withOpacity(0.6))),
                ),
              ],
            ),
          ),
          Container(
            color: codeBackground,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < pseudocode.length; i++)
                  _buildLine(i, pseudocode[i]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(int i, String line) {
    final highlighted = i == currentLine;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFF2A2A4A) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: highlighted
            ? Border.all(
                color: const Color(0x996650A4),
                width: 2,
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 24,
            child: line.isNotEmpty
                ? Text('${i + 1}',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(0xFF4A4A6A)))
                : null,
          ),
          Expanded(
            child: Text(line,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: highlighted ? Colors.white : const Color(0xFFC0C0E0),
                  fontWeight:
                      highlighted ? FontWeight.w600 : FontWeight.normal,
                )),
          ),
        ],
      ),
    );
  }
}

// ─── Config Panel ────────────────────────────────────────────────────────
class _ConfigPanel extends StatefulWidget {
  final AlgorithmId algorithmId;
  final VisualizationController controller;
  final VoidCallback onApply;

  const _ConfigPanel({
    required this.algorithmId,
    required this.controller,
    required this.onApply,
  });

  @override
  State<_ConfigPanel> createState() => _ConfigPanelState();
}

class _ConfigPanelState extends State<_ConfigPanel> {
  late final TextEditingController _arrayCtrl;
  late final TextEditingController _targetCtrl;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _arrayCtrl = TextEditingController(
        text: widget.controller.inputArray.join(', '));
    _targetCtrl = TextEditingController(
        text: widget.controller.searchTarget.toString());
  }

  @override
  void dispose() {
    _arrayCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  bool get _isSorting =>
      widget.algorithmId == AlgorithmId.bubbleSort ||
      widget.algorithmId == AlgorithmId.selectionSort ||
      widget.algorithmId == AlgorithmId.insertionSort;
  bool get _isSearch => widget.algorithmId == AlgorithmId.binarySearch;

  void _apply() {
    if (_isSorting || _isSearch) {
      final nums = _arrayCtrl.text
          .split(RegExp(r'[,\s\n]+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .map(int.tryParse)
          .whereType<int>()
          .toList();
      if (nums.length < 2 || nums.length > 20) {
        setState(() => _error = 'Enter 2–20 valid numbers');
        return;
      }
      widget.controller.setInputArray(nums);
    }
    if (_isSearch) {
      final t = int.tryParse(_targetCtrl.text.trim());
      if (t == null) {
        setState(() => _error = 'Invalid search target');
        return;
      }
      widget.controller.setSearchTarget(t);
    }
    widget.onApply();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Card(
      color: cs.surfaceVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Configure Input',
                style:
                    tt.titleSmall!.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (_isSorting || _isSearch) ...[
              TextField(
                controller: _arrayCtrl,
                onChanged: (_) {
                  if (_error.isNotEmpty) setState(() => _error = '');
                },
                decoration: InputDecoration(
                  labelText: 'Array (comma-separated, 2-20 numbers)',
                  errorText: _error.isNotEmpty ? _error : null,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.shuffle),
                    onPressed: () {
                      widget.controller.generateRandomArray();
                      _arrayCtrl.text =
                          widget.controller.inputArray.join(', ');
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_isSearch) ...[
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _targetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Search Target',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Note: Array will be sorted automatically before searching',
                style: tt.labelSmall!.copyWith(
                    color: cs.onSurfaceVariant.withOpacity(0.7)),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onApply,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _apply,
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Apply & Restart'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
