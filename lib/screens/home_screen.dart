import 'package:flutter/material.dart';
import '../domain/models.dart';
import '../data/algorithm_repository.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AlgorithmRepository();
    final all = repo.getAllAlgorithms();
    final byCategory = <AlgorithmCategory, List<AlgorithmMeta>>{};
    for (final a in all) {
      byCategory.putIfAbsent(a.category, () => []).add(a);
    }
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.memory, color: cs.primary, size: 22),
            const SizedBox(width: 8),
            Text('DSA Visualizer',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge!
                    .copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const _HeroSection(),
          const SizedBox(height: 24),
          for (final cat in const [
            AlgorithmCategory.sorting,
            AlgorithmCategory.searching,
            AlgorithmCategory.dataStructures,
          ])
            if (byCategory[cat] != null) ...[
              _CategorySection(
                category: cat,
                algorithms: byCategory[cat]!,
                onTap: (id) => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DetailScreen(algorithmId: id)),
                ),
              ),
              const SizedBox(height: 24),
            ],
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text('INTERACTIVE LEARNING',
                    style: tt.labelSmall!.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    )),
              ],
            ),
            const SizedBox(height: 10),
            Text('Algorithm\nVisualizer',
                style: tt.headlineMedium!.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 8),
            Text(
              'Step-by-step visual walkthroughs of fundamental data structures and algorithms.',
              style: tt.bodyMedium!.copyWith(
                color: cs.onPrimaryContainer.withOpacity(0.75),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: const [
                _StatChip(label: '6 Algorithms', icon: Icons.layers),
                _StatChip(label: '3 Categories', icon: Icons.category),
                _StatChip(label: 'Animated', icon: Icons.play_arrow),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: cs.primary),
        const SizedBox(width: 4),
        Text(label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: cs.onPrimaryContainer.withOpacity(0.8),
                )),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  final AlgorithmCategory category;
  final List<AlgorithmMeta> algorithms;
  final void Function(AlgorithmId) onTap;

  const _CategorySection({
    required this.category,
    required this.algorithms,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(category.displayName,
                style:
                    tt.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('${algorithms.length} algorithms',
                style: tt.labelSmall!
                    .copyWith(color: cs.onSurface.withOpacity(0.5))),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < algorithms.length; i++) ...[
          _AnimatedEnter(
            delayMs: i * 80,
            child: _AlgorithmCard(
              algo: algorithms[i],
              onTap: () => onTap(algorithms[i].id),
            ),
          ),
          if (i < algorithms.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _AnimatedEnter extends StatefulWidget {
  final int delayMs;
  final Widget child;
  const _AnimatedEnter({required this.delayMs, required this.child});

  @override
  State<_AnimatedEnter> createState() => _AnimatedEnterState();
}

class _AnimatedEnterState extends State<_AnimatedEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.25),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _c, curve: Curves.easeOut);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _fade, child: SlideTransition(position: _slide, child: widget.child));
}

class _AlgorithmCard extends StatelessWidget {
  final AlgorithmMeta algo;
  final VoidCallback onTap;
  const _AlgorithmCard({required this.algo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(algo.category.icon, color: cs.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(algo.name,
                              style: tt.titleSmall!
                                  .copyWith(fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 6),
                        _DifficultyBadge(difficulty: algo.difficulty),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(algo.shortDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall!
                            .copyWith(color: cs.onSurface.withOpacity(0.6))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MetaChip(
                            icon: Icons.timer, text: algo.timeComplexity.average),
                        const SizedBox(width: 8),
                        _MetaChip(
                            icon: Icons.memory, text: algo.spaceComplexity),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurface.withOpacity(0.4)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: cs.onSurfaceVariant.withOpacity(0.7)),
          const SizedBox(width: 4),
          Text(text,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontFamily: 'monospace',
                    color: cs.onSurfaceVariant,
                  )),
        ],
      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(difficulty.label,
          style: Theme.of(context)
              .textTheme
              .labelSmall!
              .copyWith(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}
