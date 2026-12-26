import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/haptics.dart';
import '../core/theme.dart';

/// Gives every tappable element a touch "press" state (no hover on mobile).
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.onTapDown,
    this.scale = 0.96,
    this.behavior = HitTestBehavior.opaque,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onTapDown;
  final double scale;
  final HitTestBehavior behavior;
  final String? semanticLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = AnimatedScale(
      scale: _pressed ? widget.scale : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: widget.child,
    );
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: (_) {
          if (widget.onTap != null) {
            _setPressed(true);
            widget.onTapDown?.call();
          }
        },
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap == null
            ? null
            : () {
                _setPressed(false);
                widget.onTap!.call();
              },
        child: content,
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
    this.background = Palette.field,
    this.iconColor = Palette.ink,
    this.semanticLabel,
    this.iconSize,
  });

  final Widget icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color iconColor;
  final String? semanticLabel;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap == null
          ? null
          : () {
              Haptics.tap();
              onTap!.call();
            },
      semanticLabel: semanticLabel,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: IconTheme(
          data: IconThemeData(color: iconColor, size: iconSize ?? size * 0.52),
          child: icon,
        ),
      ),
    );
  }
}

/// Full-width pill action used in the badge focus view and sheets.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
    this.primary = true,
    this.height = 54,
    this.muted = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool primary;
  final double height;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final Color bg = primary ? Palette.ink : Palette.field;
    final Color fg = primary ? Colors.white : (muted ? Palette.inkSoft : Palette.ink);
    return PressableScale(
      onTap: onTap,
      scale: 0.975,
      semanticLabel: label,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              IconTheme(
                data: IconThemeData(color: fg, size: 20),
                child: leading!,
              ),
              const SizedBox(width: 8),
            ],
            Text(label, style: appText(16, 800, color: fg)),
          ],
        ),
      ),
    );
  }
}

/// Rounded white card with a very soft shadow.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.radius = 26,
    this.color = Palette.surface,
    this.padding,
    this.shadowOpacity = 0.06,
  });

  final Widget child;
  final double radius;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final double shadowOpacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1B1D2A).withValues(alpha: shadowOpacity),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small hand-drawn hat glyph used on the "Wear it" / "Take it off" buttons.
class HatGlyph extends StatelessWidget {
  const HatGlyph({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HatGlyphPainter(color)),
    );
  }
}

class _HatGlyphPainter extends CustomPainter {
  const _HatGlyphPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Path crown = Path()
      ..moveTo(w * 0.24, w * 0.64)
      ..quadraticBezierTo(w * 0.26, w * 0.2, w * 0.5, w * 0.18)
      ..quadraticBezierTo(w * 0.74, w * 0.2, w * 0.76, w * 0.64)
      ..close();
    canvas.drawPath(crown, paint);
    final RRect brim = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, w * 0.58, w * 0.84, w * 0.2),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(brim, paint);
  }

  @override
  bool shouldRepaint(covariant _HatGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Person-with-star glyph for "Show a friend".
class PersonStarGlyph extends StatelessWidget {
  const PersonStarGlyph({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PersonStarPainter(color)),
    );
  }
}

class _PersonStarPainter extends CustomPainter {
  const _PersonStarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final Paint paint = Paint()..color = color;
    canvas.drawCircle(Offset(w * 0.4, w * 0.3), w * 0.17, paint);
    final Path body = Path()
      ..moveTo(w * 0.12, w * 0.86)
      ..quadraticBezierTo(w * 0.14, w * 0.5, w * 0.4, w * 0.5)
      ..quadraticBezierTo(w * 0.58, w * 0.5, w * 0.64, w * 0.66)
      ..lineTo(w * 0.55, w * 0.86)
      ..close();
    canvas.drawPath(body, paint);
    final Path star = Path();
    const int points = 10;
    for (int i = 0; i < points; i++) {
      final double a = -1.5708 + i * 3.14159 * 2 / points;
      final double r = i.isEven ? w * 0.17 : w * 0.075;
      final double x = w * 0.75 + math.cos(a) * r;
      final double y = w * 0.32 + math.sin(a) * r;
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    canvas.drawPath(star, paint);
  }

  @override
  bool shouldRepaint(covariant _PersonStarPainter oldDelegate) =>
      oldDelegate.color != color;
}
