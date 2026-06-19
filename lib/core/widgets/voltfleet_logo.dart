import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Animated lightning-bolt / EV logo widget used on the login splash and
/// app bar.  Falls back to a custom-painted symbol when no raster asset
/// is present, so the app works even before assets are placed in the
/// project.
///
/// Wrap in a [Hero] with [heroTag] to animate between screens:
/// ```dart
/// Hero(
///   tag: 'voltfleet-logo',
///   child: VoltFleetLogo(size: 100),
/// )
/// ```
class VoltFleetLogo extends StatefulWidget {
  const VoltFleetLogo({
    super.key,
    this.size = 80.0,
    this.heroTag,
    this.showGlow = true,
  });

  /// Diameter of the logo circle.
  final double size;

  /// If non-null the widget wraps itself in a [Hero] with this tag.
  final String? heroTag;

  /// Whether to render the animated electric glow ring around the logo.
  final bool showGlow;

  @override
  State<VoltFleetLogo> createState() => _VoltFleetLogoState();
}

class _VoltFleetLogoState extends State<VoltFleetLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowCtrl;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  Widget _buildLogo() {
    final double s = widget.size;
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (context, child) {
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F1629), Color(0xFF141C35)],
            ),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: widget.showGlow ? _glowAnim.value : 0.6),
              width: 1.5,
            ),
            boxShadow: widget.showGlow
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: _glowAnim.value * 0.35),
                      blurRadius: 24 * _glowAnim.value,
                      spreadRadius: 2 * _glowAnim.value,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: Center(
        child: CustomPaint(
          size: Size(widget.size * 0.45, widget.size * 0.55),
          painter: _BoltPainter(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logo = _buildLogo();
    if (widget.heroTag != null) {
      return Hero(tag: widget.heroTag!, child: logo);
    }
    return logo;
  }
}

/// Custom painter that draws a stylised lightning-bolt symbol.
class _BoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    // Simple bolt path: top-right → middle-left → right → bottom-left
    final path = Path()
      ..moveTo(size.width * 0.65, 0)
      ..lineTo(size.width * 0.10, size.height * 0.52)
      ..lineTo(size.width * 0.48, size.height * 0.48)
      ..lineTo(size.width * 0.35, size.height)
      ..lineTo(size.width * 0.90, size.height * 0.48)
      ..lineTo(size.width * 0.52, size.height * 0.52)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Small helper widgets reused across auth screens
// ---------------------------------------------------------------------------

/// A horizontal divider row with a centre label — e.g. "or continue with".
class LabelledDivider extends StatelessWidget {
  const LabelledDivider({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: AppTextStyles.bodySmall),
        ),
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
      ],
    );
  }
}
