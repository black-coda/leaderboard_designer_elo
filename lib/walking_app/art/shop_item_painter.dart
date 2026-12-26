import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Hand-drawn shop items in a 100 x 100 logical box with a white sticker halo.
class ShopItemPainter extends CustomPainter {
  const ShopItemPainter({required this.id});

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100.0;
    canvas.save();
    canvas.scale(s, s);
    switch (id) {
      case 'bow':
        _bow(canvas);
      case 'shades':
        _shades(canvas);
      case 'headphones':
        _headphones(canvas);
      case 'hearts':
        _hearts(canvas);
      case 'stars':
        _stars(canvas);
      default:
        _bow(canvas);
    }
    canvas.restore();
  }

  static const double _halo = 7.0;

  void _strokeHalo(Canvas c, Path p, double width) {
    c.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = width + _halo
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  // -------------------------------------------------------------------- bow
  void _bow(Canvas c) {
    Path wing({required bool left}) {
      final double d = left ? 1 : -1;
      final double ox = left ? 0 : 100;
      return Path()
        ..moveTo(ox + d * 42, 48)
        ..cubicTo(ox + d * 30, 30, ox + d * 18, 24, ox + d * 10, 27)
        ..quadraticBezierTo(ox + d * 2, 32, ox + d * 3, 50)
        ..quadraticBezierTo(ox + d * 2, 68, ox + d * 10, 73)
        ..cubicTo(ox + d * 18, 76, ox + d * 30, 70, ox + d * 42, 52)
        ..close();
    }

    final Path left = wing(left: true);
    final Path right = wing(left: false);
    for (final Path p in <Path>[left, right]) {
      _strokeHalo(c, p, 4);
      c.drawPath(p, Paint()..color = const Color(0xFFFF7FB0));
      // subtle darker underside
      c.save();
      c.clipPath(p);
      c.drawRect(
        const Rect.fromLTWH(0, 62, 100, 20),
        Paint()..color = const Color(0xFFF05592).withValues(alpha: 0.35),
      );
      c.restore();
    }
    // polka dots
    final Paint dot = Paint()..color = Colors.white.withValues(alpha: 0.92);
    for (final Offset o in const <Offset>[
      Offset(24, 40),
      Offset(13, 52),
      Offset(30, 58),
      Offset(22, 68),
      Offset(76, 40),
      Offset(87, 52),
      Offset(70, 58),
      Offset(78, 68),
      Offset(37, 48),
      Offset(63, 48),
    ]) {
      c.drawCircle(o, 3.4, dot);
    }
    // knot
    final RRect knot = RRect.fromRectAndRadius(
      const Rect.fromLTWH(41, 38, 18, 24),
      const Radius.circular(7),
    );
    c.drawRRect(
      knot.inflate(_halo / 2),
      Paint()..color = Colors.white,
    );
    c.drawRRect(knot, Paint()..color = const Color(0xFFE83B86));
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44.5, 41, 4, 18),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  // ----------------------------------------------------------------- shades
  void _shades(Canvas c) {
    final Paint frame = Paint()
      ..color = const Color(0xFF1B1C21)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    final Paint halo = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6 + _halo
      ..strokeCap = StrokeCap.round;

    final Path temples = Path()
      ..moveTo(13, 42)
      ..quadraticBezierTo(7, 40, 2, 42)
      ..moveTo(87, 42)
      ..quadraticBezierTo(93, 40, 98, 42);
    final Path bridge = Path()
      ..moveTo(42, 44)
      ..quadraticBezierTo(50, 38, 58, 44);

    for (final double cx in const <double>[29, 71]) {
      final Rect lens = Rect.fromCenter(center: Offset(cx, 54), width: 42, height: 40);
      c.drawOval(lens.inflate(6), Paint()..color = Colors.white);
      c.drawOval(
        lens.inflate(4),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF4A4D58), Color(0xFF1E1F25), Color(0xFF0E0F13)],
            stops: <double>[0.0, 0.55, 1.0],
          ).createShader(lens),
      );
    }
    c.drawPath(temples, halo);
    c.drawPath(bridge, halo);
    // frame ring
    for (final double cx in const <double>[29, 71]) {
      final Rect lens = Rect.fromCenter(center: Offset(cx, 54), width: 42, height: 40);
      c.drawOval(lens, frame);
    }
    c.drawPath(temples, frame);
    c.drawPath(bridge, frame);
    // reflection streaks
    final Paint shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    c.drawArc(
      Rect.fromCenter(center: const Offset(29, 54), width: 30, height: 28),
      3.5,
      0.9,
      false,
      shine,
    );
    c.drawArc(
      Rect.fromCenter(center: const Offset(71, 54), width: 30, height: 28),
      3.5,
      0.9,
      false,
      shine,
    );
  }

  // ------------------------------------------------------------- headphones
  void _headphones(Canvas c) {
    const Color band = Color(0xFFF25C33);
    const Color bandHi = Color(0xFFFF8A5C);
    final Rect arcRect = Rect.fromCircle(center: const Offset(50, 56), radius: 36);

    final Paint white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // white halo arc
    c.drawArc(arcRect, math.pi, math.pi, false, white..strokeWidth = 10 + _halo);
    // band
    c.drawArc(
      arcRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = band
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    // light stripe along band
    c.drawArc(
      Rect.fromCircle(center: const Offset(50, 56), radius: 37.6),
      math.pi + 0.25,
      math.pi - 0.5,
      false,
      Paint()
        ..color = bandHi
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    // inner lining
    c.drawArc(
      Rect.fromCircle(center: const Offset(50, 56), radius: 28.5),
      math.pi + 0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // cups
    for (final bool left in const <bool>[true, false]) {
      final double x = left ? 5 : 75;
      final RRect cup = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 50, 20, 38),
        const Radius.circular(8),
      );
      final RRect cupHi = RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 3.2, 53, 6, 24),
        const Radius.circular(3),
      );
      c.drawRRect(cup.inflate(_halo / 2), Paint()..color = Colors.white);
      c.drawRRect(cup, Paint()..color = band);
      c.drawRRect(cupHi, Paint()..color = bandHi.withValues(alpha: 0.85));
      // cushion
      final RRect pad = RRect.fromRectAndRadius(
        Rect.fromLTWH(left ? 22 : 72, 55, 6, 28),
        const Radius.circular(3),
      );
      c.drawRRect(pad, Paint()..color = const Color(0xFFD9451F));
    }
    // little connector highlights
    c.drawCircle(const Offset(15, 52), 2.2, Paint()..color = Colors.white.withValues(alpha: 0.4));
    c.drawCircle(const Offset(85, 52), 2.2, Paint()..color = Colors.white.withValues(alpha: 0.4));
  }

  // ----------------------------------------------------------------- hearts
  Path _heart(Offset center, double s) {
    final Path p = Path();
    final double x = center.dx;
    final double y = center.dy;
    p.moveTo(x, y + s * 0.92);
    p.cubicTo(x - s * 1.25, y + s * 0.20, x - s * 1.10, y - s * 0.85, x - s * 0.42, y - s * 0.80);
    p.cubicTo(x - s * 0.14, y - s * 0.78, x, y - s * 0.55, x, y - s * 0.40);
    p.cubicTo(x, y - s * 0.55, x + s * 0.14, y - s * 0.78, x + s * 0.42, y - s * 0.80);
    p.cubicTo(x + s * 1.10, y - s * 0.85, x + s * 1.25, y + s * 0.20, x, y + s * 0.92);
    p.close();
    return p;
  }

  void _hearts(Canvas c) {
    const Color frame = Color(0xFFFF3F93);
    final Path left = _heart(const Offset(29, 52), 19);
    final Path right = _heart(const Offset(71, 52), 19);
    final Path bridge = Path()
      ..moveTo(45, 45)
      ..quadraticBezierTo(50, 40, 55, 45);
    final Path temples = Path()
      ..moveTo(13, 47)
      ..lineTo(3, 42)
      ..moveTo(87, 47)
      ..lineTo(97, 42);

    // white halo shapes
    for (final Path p in <Path>[left, right]) {
      c.drawPath(
        p,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 + _halo
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 5 + _halo,
      );
      c.drawPath(p, Paint()..color = Colors.white);
    }
    c.drawPath(
      bridge,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 + _halo
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      temples,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 + _halo
        ..strokeCap = StrokeCap.round,
    );

    for (final Path p in <Path>[left, right]) {
      c.drawPath(p, Paint()..color = const Color(0xFFFFD3E6));
      c.drawPath(
        p,
        Paint()
          ..color = frame
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round,
      );
    }
    c.drawPath(
      bridge,
      Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      temples,
      Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // shine
    final Paint shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    c.drawArc(
      Rect.fromCircle(center: const Offset(25, 48), radius: 8),
      3.5,
      0.95,
      false,
      shine,
    );
    c.drawArc(
      Rect.fromCircle(center: const Offset(67, 48), radius: 8),
      3.5,
      0.95,
      false,
      shine,
    );
  }

  // ------------------------------------------------------------------ stars
  Path _star(Offset c, double outer, double inner) {
    final Path p = Path();
    for (int i = 0; i < 10; i++) {
      final double a = -math.pi / 2 + i * math.pi / 5;
      final double r = i.isEven ? outer : inner;
      final Offset pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    return p;
  }

  void _stars(Canvas c) {
    const Color frame = Color(0xFFF5A81C);
    const Color lens = Color(0xFFFFD84D);
    final Path bridge = Path()
      ..moveTo(44, 47)
      ..quadraticBezierTo(50, 42, 56, 47);
    final Path temples = Path()
      ..moveTo(14, 48)
      ..lineTo(3, 43)
      ..moveTo(86, 48)
      ..lineTo(97, 43);
    for (final Offset ctr in const <Offset>[Offset(30, 55), Offset(70, 55)]) {
      final Path star = _star(ctr, 22, 11.5);
      c.drawPath(
        star,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 + _halo
          ..strokeJoin = StrokeJoin.round,
      );
      c.drawPath(star, Paint()..color = Colors.white);
    }
    c.drawPath(
      bridge,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 + _halo
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      temples,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 + _halo
        ..strokeCap = StrokeCap.round,
    );
    for (final Offset ctr in const <Offset>[Offset(30, 55), Offset(70, 55)]) {
      final Path star = _star(ctr, 22, 11.5);
      c.drawPath(star, Paint()..color = lens);
      c.drawPath(
        star,
        Paint()
          ..color = frame
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.6
          ..strokeJoin = StrokeJoin.round,
      );
      // inner twinkle
      c.drawPath(
        _star(ctr + const Offset(-2, -2), 8.5, 3.2),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
    c.drawPath(
      bridge,
      Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      temples,
      Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant ShopItemPainter oldDelegate) => oldDelegate.id != id;
}

class ShopItemView extends StatelessWidget {
  const ShopItemView({super.key, required this.id, required this.size});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: ShopItemPainter(id: id)),
    );
  }
}
