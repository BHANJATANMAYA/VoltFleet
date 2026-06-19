import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class StarRatingWidget extends StatelessWidget {
  final int rating;
  final void Function(int) onRatingChanged;

  const StarRatingWidget({
    required this.rating,
    required this.onRatingChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final int starValue = index + 1;
        final bool isFilled = starValue <= rating;

        return _StarButton(
          isFilled: isFilled,
          onTap: () => onRatingChanged(starValue),
        );
      }),
    );
  }
}

class _StarButton extends StatefulWidget {
  final bool isFilled;
  final VoidCallback onTap;

  const _StarButton({
    required this.isFilled,
    required this.onTap,
  });

  @override
  State<_StarButton> createState() => _StarButtonState();
}

class _StarButtonState extends State<_StarButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _StarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFilled != widget.isFilled && widget.isFilled) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color =
        widget.isFilled ? AppColors.accent : AppColors.textMuted;

    return GestureDetector(
      onTap: () {
        widget.onTap();
        _controller.forward(from: 0.0);
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              widget.isFilled ? Icons.star : Icons.star_border,
              key: ValueKey<bool>(widget.isFilled),
              color: color,
              size: 40.0,
              shadows: [
                if (widget.isFilled)
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    blurRadius: 10.0,
                    spreadRadius: 2.0,
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
