import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../theme/colors.dart';
import 'visualization_screen.dart';

class DetailScreen extends StatefulWidget {
  final AlgorithmId algorithmId;
  const DetailScreen({super.key, required this.algorithmId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final algo = AlgorithmRegistry.getById(widget.algorithmId);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(algo.name,
            style: tt.titleLarge!.copyWith(fontWeight: FontWeight.w600)),
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        elevation: 8,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        VisualizationScreen(algorithmId: widget.algorithmId),
                  ));
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.play_arrow, size: 20),
                    SizedBox(width: 8),
                    Text('Start Visualization',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CategoryBadge(
                  text: algo.category.displayName,
                  bg: cs.primaryContainer,
                  fg: cs.primary),
              _DifficultyBadge(difficulty: algo.difficulty),
              if (algo.requiresSorted)
                _CategoryBadge(
                    text: 'Requires Sorted',
                    bg: cs.tertiaryContainer,
                    fg: cs.tertiary),
            ],
          ),
          const SizedBox(height: 16),
          Text(algo.shortDescription,
              style: tt.bodyLarge!
                  .copyWith(color: cs.onSurface.withOpacity(0.75))),
          const SizedBox(height: 16),
          _ComplexitySection(algo: algo),
          const SizedBox(height: 16),
          _PropertiesRow(algo: algo),
          const SizedBox(height: 16),
          DefaultTabController(
            length: 2,
            initialIndex: _selectedTab,
            child: Column(
              children: [
                TabBar(
                  onTap: (i) => setState(() => _selectedTab = i),
                  tabs: const [
                    Tab(text: 'Explanation'),
                    Tab(text: 'Pseudocode'),
                  ],
                ),
                const SizedBox(height: 16),
                if (_selectedTab == 0)
                  _ExplanationContent(text: algo.explanation)
                else
                  _PseudocodeContent(lines: algo.pseudocode),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplexitySection extends StatelessWidget {
  final AlgorithmMeta algo;
  const _ComplexitySection({required this.algo});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.timer, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text('Time Complexity',
              style: tt.titleSmall!.copyWith(fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _ComplexityChip(
                  label: 'Best',
                  value: algo.timeComplexity.best,
                  bg: cs.tertiaryContainer,
                  fg: cs.onTertiaryContainer)),
          const SizedBox(width: 8),
          Expanded(
              child: _ComplexityChip(
                  label: 'Average',
                  value: algo.timeComplexity.average,
                  bg: cs.primaryContainer,
                  fg: cs.onPrimaryContainer)),
          const SizedBox(width: 8),
          Expanded(
              child: _ComplexityChip(
                  label: 'Worst',
                  value: algo.timeComplexity.worst,
                  bg: cs.secondaryContainer,
                  fg: cs.onSecondaryContainer)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.memory, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text('Space Complexity',
              style: tt.titleSmall!.copyWith(fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: _ComplexityChip(
            label: 'Auxiliary',
            value: algo.spaceComplexity,
            bg: cs.surfaceVariant,
            fg: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ComplexityChip extends StatelessWidget {
  final String label, value;
  final Color bg, fg;
  const _ComplexityChip({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: [
          Text(label, style: tt.labelSmall!.copyWith(color: fg.withOpacity(0.7))),
          const SizedBox(height: 3),
          Text(value,
              style: tt.labelLarge!.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                color: fg,
              )),
        ],
      ),
    );
  }
}

class _PropertiesRow extends StatelessWidget {
  final AlgorithmMeta algo;
  const _PropertiesRow({required this.algo});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _PropertyChip(
          label: 'Stable',
          value: algo.isStable ? 'Yes' : 'No',
          positive: algo.isStable),
      const SizedBox(width: 10),
      _PropertyChip(
          label: 'In-Place',
          value: algo.isInPlace ? 'Yes' : 'No',
          positive: algo.isInPlace),
    ]);
  }
}

class _PropertyChip extends StatelessWidget {
  final String label, value;
  final bool positive;
  const _PropertyChip(
      {required this.label, required this.value, required this.positive});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positive ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: positive ? cs.tertiary : cs.error,
          ),
          const SizedBox(width: 6),
          Text('$label: ',
              style:
                  tt.labelMedium!.copyWith(fontWeight: FontWeight.w500)),
          Text(value,
              style: tt.labelMedium!
                  .copyWith(color: cs.onSurfaceVariant.withOpacity(0.7))),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const _CategoryBadge(
      {required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .labelSmall!
              .copyWith(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}

class _DifficultyBadge extends StatelessWidget {
  final Difficulty difficulty;
  const _DifficultyBadge({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = switch (difficulty) {
      Difficulty.beginner => (cs.tertiaryContainer, cs.tertiary),
      Difficulty.intermediate => (cs.secondaryContainer, cs.secondary),
      Difficulty.advanced => (cs.errorContainer, cs.error),
    };
    return _CategoryBadge(text: difficulty.label, bg: bg, fg: fg);
  }
}

class _ExplanationContent extends StatelessWidget {
  final String text;
  const _ExplanationContent({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: cs.onSurface, height: 22 / 14)),
      ),
    );
  }
}

class _PseudocodeContent extends StatelessWidget {
  final List<String> lines;
  const _PseudocodeContent({required this.lines});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: lines[i].isNotEmpty
                        ? Text('${i + 1}',
                            style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: Color(0xFF4A4A6A)))
                        : null,
                  ),
                  Expanded(
                    child: Text(lines[i],
                        style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: Color(0xFFC0C0E0))),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
