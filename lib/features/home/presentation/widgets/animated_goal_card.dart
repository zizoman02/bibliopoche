
import 'package:flutter/material.dart';

class AnimatedGoalCard extends StatefulWidget {
  final int currentYear;
  final int completedBooks;
  final int goal;

  const AnimatedGoalCard({
    super.key,
    required this.currentYear,
    required this.completedBooks,
    required this.goal,
  });

  @override
  State<AnimatedGoalCard> createState() => _AnimatedGoalCardState();
}

class _AnimatedGoalCardState extends State<AnimatedGoalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  double get _targetProgress {
    if (widget.goal <= 0) return 0;
    return (widget.completedBooks / widget.goal)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      value: 0,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.animateTo(
          _targetProgress,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.completedBooks != widget.completedBooks ||
        oldWidget.goal != widget.goal) {
      _controller.animateTo(
        _targetProgress,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your ${widget.currentYear} reading goal 🎯',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            '${widget.completedBooks} of ${widget.goal} books completed',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _controller.value,
                  minHeight: 10,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            widget.completedBooks >= widget.goal
                ? 'Congratulations! You reached your goal! 🎉'
                : '${widget.goal - widget.completedBooks} books left to reach your goal.',
            style: TextStyle(color: colors.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}
