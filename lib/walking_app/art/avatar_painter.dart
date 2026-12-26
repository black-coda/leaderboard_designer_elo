import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'avatar_spec.dart';

/// Hand-drawn, sticker-style avatar painter. Everything is laid out in a
/// 100 x 92 logical box and scaled to the widget.
class AvatarPainter extends CustomPainter {
  AvatarPainter({required this.spec, this.mood = AvatarMood.normal});

  final AvatarSpec spec;
  final AvatarMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100.0;
    canvas.save();
    canvas.scale(s, s);
    _draw(canvas, halo: true);
    _draw(canvas, halo: false);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AvatarPainter oldDelegate) =>
      oldDelegate.spec != spec || oldDelegate.mood != mood;

  void _draw(Canvas c, {required bool halo}) {
    final _Pen p = _Pen(c, halo);
    final AvatarSpec s = spec;
    final Color dark = Color.lerp(s.skin, Colors.black, 0.45)!;
    final Color eyeLine = const Color(0xFF2A1712);

    // ---- back hair -------------------------------------------------------
    switch (s.hairStyle) {
      case HairStyle.bob:
        p.rrect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(13, 27, 87, 89),
            const Radius.circular(29),
          ),
          fill: s.hair,
        );
        p.oval(
          const Rect.fromLTWH(13, 46, 20, 36),
          fill: s.hair,
        );
        p.oval(
          const Rect.fromLTWH(67, 46, 20, 36),
          fill: s.hair,
        );
      case HairStyle.curls:
        for (final List<double> b in const <List<double>>[
          <double>[23, 45, 12],
          <double>[29, 29, 12],
          <double>[43, 20, 12],
          <double>[57, 20, 12],
          <double>[71, 29, 12],
          <double>[77, 45, 12],
          <double>[19, 59, 10],
          <double>[81, 59, 10],
        ]) {
          p.circle(Offset(b[0], b[1]), b[2], fill: s.hair);
        }
      case HairStyle.puffs:
        p.oval(const Rect.fromLTWH(5, 38, 25, 33), fill: s.hair);
        p.oval(const Rect.fromLTWH(70, 38, 25, 33), fill: s.hair);
      case HairStyle.short:
      case HairStyle.none:
        break;
    }

    // ---- face ------------------------------------------------------------
    final Rect faceRect = RRect.fromLTRBAndCorners(
      22,
      29,
      78,
      87,
      topLeft: const Radius.circular(27),
      topRight: const Radius.circular(27),
      bottomLeft: const Radius.circular(25),
      bottomRight: const Radius.circular(25),
    ).outerRect;
    p.oval(faceRect, fill: s.skin);

    // ---- front hair ------------------------------------------------------
    switch (s.hairStyle) {
      case HairStyle.bob:
        final Path fringe = Path()
          ..moveTo(14, 58)
          ..cubicTo(13, 25, 32, 20, 50, 20)
          ..cubicTo(68, 20, 87, 25, 86, 58)
          ..cubicTo(82, 45, 74, 37, 64, 37)
          ..cubicTo(58, 42, 42, 42, 36, 37)
          ..cubicTo(26, 37, 18, 45, 14, 58)
          ..close();
        p.path(fringe, fill: s.hair);
      case HairStyle.curls:
        for (final List<double> b in const <List<double>>[
          <double>[31, 33, 10],
          <double>[42, 26, 10],
          <double>[55, 25, 10],
          <double>[67, 32, 10],
        ]) {
          p.circle(Offset(b[0], b[1]), b[2], fill: s.hair);
        }
      case HairStyle.puffs:
        if (!halo) {
          for (final bool left in const <bool>[true, false]) {
            for (int i = 0; i < 3; i++) {
              final double x = left ? 29.0 : 71.0;
              final double y = 45.0 + i * 10.0;
              p.line(
                Offset(x, y),
                Offset(left ? x + 4.5 : x - 4.5, y + 3.5),
                s.hair,
                3.6,
              );
            }
          }
        }
      case HairStyle.short:
      case HairStyle.none:
        break;
    }

    // ---- beard / moustache (silhouette shapes) --------------------------
    if (s.curlyBeard) {
      for (final List<double> b in const <List<double>>[
        <double>[21, 58, 10],
        <double>[24, 72, 10],
        <double>[34, 83, 9],
        <double>[50, 88, 8],
        <double>[66, 83, 9],
        <double>[76, 72, 10],
        <double>[79, 58, 10],
      ]) {
        p.circle(Offset(b[0], b[1]), b[2], fill: s.hair);
      }
    }
    if (s.beard != null) {
      for (final List<double> b in const <List<double>>[
        <double>[22, 60, 10],
        <double>[26, 73, 11],
        <double>[37, 83, 10],
        <double>[50, 86, 9.5],
        <double>[63, 83, 10],
        <double>[74, 73, 11],
        <double>[78, 60, 10],
      ]) {
        p.circle(Offset(b[0], b[1]), b[2], fill: s.beard!);
      }
    }
    if (s.moustache != null) {
      p.oval(
        Rect.fromCenter(
          center: const Offset(42, 68),
          width: 17,
          height: 9.5,
        ),
        fill: s.moustache!,
      );
      p.oval(
        Rect.fromCenter(
          center: const Offset(58, 68),
          width: 17,
          height: 9.5,
        ),
        fill: s.moustache!,
      );
    }

    // ---- hat (drawn over the hair) --------------------------------------
    _drawHat(c, p, s);

    // ---- details ---------------------------------------------------------
    if (halo) return;

    final Color shade = s.skinShade;
    if (s.curlyBeard) {
      // curl detail
      final Paint curl = Paint()
        ..color = Color.lerp(s.hair, Colors.black, 0.22)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round;
      for (final List<double> a in const <List<double>>[
        <double>[22, 54],
        <double>[27, 68],
        <double>[37, 81],
        <double>[76, 54],
        <double>[73, 68],
        <double>[63, 81],
        <double>[29, 27],
        <double>[43, 19],
        <double>[57, 19],
        <double>[71, 27],
      ]) {
        c.drawArc(
          Rect.fromCircle(center: Offset(a[0], a[1]), radius: 2.4),
          0.2,
          2.2,
          false,
          curl,
        );
      }
    }
    if (s.beard != null) {
      final Paint shadeStroke = Paint()
        ..color = Color.lerp(s.beard!, Colors.black, 0.10)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round;
      for (final Offset o in const <Offset>[
        Offset(30, 74),
        Offset(42, 84),
        Offset(58, 84),
        Offset(70, 74),
      ]) {
        c.drawArc(
          Rect.fromCircle(center: o, radius: 2.2),
          0.2,
          2.0,
          false,
          shadeStroke,
        );
      }
    }

    // hair accent / clip
    if (s.hairStyle == HairStyle.bob && s.accent != null) {
      if (s.id == 'mina') {
        c.save();
        c.translate(72, 40);
        c.rotate(0.35);
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -1.8, 8, 3.6),
            const Radius.circular(2),
          ),
          Paint()..color = s.accent!,
        );
        c.restore();
      } else {
        c.save();
        c.translate(73, 48);
        c.rotate(0.18);
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-2.6, -13, 5.2, 26),
            const Radius.circular(3),
          ),
          Paint()..color = s.accent!,
        );
        c.restore();
      }
    }

    // eyes
    if (mood == AvatarMood.normal) {
      _drawEye(c, const Offset(40, 58), -0.13, s.eyeTint);
      _drawEye(c, const Offset(60, 58), 0.13, s.eyeTint);
    } else {
      final Paint lid = Paint()
        ..color = eyeLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      for (final double dx in const <double>[-10, 10]) {
        final Path arc = Path()
          ..moveTo(50 + dx - 5, 60)
          ..quadraticBezierTo(50 + dx, 53.5, 50 + dx + 5, 60);
        c.drawPath(arc, lid);
      }
    }

    // glasses
    if (s.glasses != null) {
      final Color frame = s.glasses!;
      final Paint framePaint = Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      final Paint lensPaint = Paint()
        ..color = (s.glassesLens ?? frame).withValues(alpha: 0.30);
      for (final double cx in const <double>[40, 60]) {
        final RRect r = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, 58), width: 19.5, height: 16),
          const Radius.circular(7.5),
        );
        c.drawRRect(r, Paint()..color = lensPaint.color);
        c.drawRRect(
          r.inflate(1.1),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        c.drawRRect(r, framePaint);
      }
      final Paint bridge = Paint()
        ..color = frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      c.drawLine(const Offset(49.6, 56.5), const Offset(50.4, 56.5), bridge);
      c.drawLine(const Offset(30.6, 56), const Offset(25, 54), bridge);
      c.drawLine(const Offset(69.4, 56), const Offset(75, 54), bridge);
      final Paint shine = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      c.drawArc(
        Rect.fromCircle(center: const Offset(36.5, 55), radius: 5),
        3.4,
        1.0,
        false,
        shine,
      );
      c.drawArc(
        Rect.fromCircle(center: const Offset(56.5, 55), radius: 5),
        3.4,
        1.0,
        false,
        shine,
      );
    }

    // nose
    if (s.curlyBeard) {
      c.drawOval(
        Rect.fromCenter(center: const Offset(50, 64.5), width: 7, height: 5.2),
        Paint()..color = shade,
      );
    } else {
      final Path nose = Path()
        ..moveTo(48.2, 63.5)
        ..quadraticBezierTo(50, 66.5, 51.8, 63.5);
      c.drawPath(
        nose,
        Paint()
          ..color = dark.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // blush
    if (s.blush != null) {
      final Paint blushPaint = Paint()..color = s.blush!.withValues(alpha: 0.82);
      c.drawOval(
        Rect.fromCenter(center: const Offset(31, 70.5), width: 8, height: 4.6),
        blushPaint,
      );
      c.drawOval(
        Rect.fromCenter(center: const Offset(69, 70.5), width: 8, height: 4.6),
        blushPaint,
      );
    }

    // mouth
    if (s.beard != null) {
      // Marcus: small, kind smile tucked under the moustache
      final Path smile = Path()
        ..moveTo(43, 78)
        ..quadraticBezierTo(50, 83, 57, 78);
      c.drawPath(
        smile,
        Paint()
          ..color = const Color(0xFF5E3333)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round,
      );
    } else {
      final Rect mouthRect = s.moustache != null
          ? const Rect.fromLTWH(41.5, 72.5, 17, 11)
          : (s.curlyBeard
                ? const Rect.fromLTWH(37, 70, 26, 13.5)
                : const Rect.fromLTWH(35, 69, 30, 15));
      _drawGrin(c, mouthRect, s.lip, s.tongue);
    }

    // moustache curl detail
    if (s.moustache != null) {
      final Paint m = Paint()
        ..color = Color.lerp(s.moustache!, Colors.black, 0.16)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round;
      c.drawArc(
        Rect.fromCircle(center: const Offset(41, 68), radius: 2.6),
        0.1,
        2.1,
        false,
        m,
      );
      c.drawArc(
        Rect.fromCircle(center: const Offset(59, 68), radius: 2.6),
        1.0,
        2.1,
        false,
        m,
      );
    }

    // earrings
    if (s.hasEarring) {
      final Paint gold = Paint()
        ..color = const Color(0xFFF5B92E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      c.drawCircle(const Offset(20, 80), 3.6, gold);
      if (s.id == 'tola') c.drawCircle(const Offset(80, 80), 3.6, gold);
    }

    // pencil behind Callum's ear
    if (s.hasPencil) {
      c.save();
      c.translate(75, 21);
      c.rotate(0.33);
      final RRect body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-3.2, -16, 6.4, 30),
        const Radius.circular(2.6),
      );
      c.drawRRect(
        body.inflate(2.2),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0,
      );
      c.drawRRect(body, Paint()..color = const Color(0xFFFFD23F));
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-3.2, -16, 6.4, 6),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFFF7BA8),
      );
      c.drawPath(
        Path()
          ..moveTo(-3.2, 14)
          ..lineTo(0, 19.5)
          ..lineTo(3.2, 14)
          ..close(),
        Paint()..color = const Color(0xFFF6C995),
      );
      c.drawCircle(const Offset(0, 18.2), 1.0, Paint()..color = const Color(0xFF4B3B32));
      c.restore();
    }

    // hat details (flower, highlights, ribs)
    _drawHatDetails(c, s);
  }

  void _drawEye(Canvas c, Offset center, double tilt, Color tint) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(tilt);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 12.5, height: 16.5),
      Paint()..color = Colors.white,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 1.2), width: 8.2, height: 12.2),
      Paint()..color = tint,
    );
    c.drawCircle(const Offset(-1.9, -3.6), 1.9, Paint()..color = Colors.white);
    c.restore();
  }

  void _drawGrin(Canvas c, Rect r, Color lip, Color tongue) {
    final Path mouth = Path()
      ..moveTo(r.left, r.top)
      ..quadraticBezierTo(r.center.dx, r.top + r.height * 0.10, r.right, r.top)
      ..quadraticBezierTo(
        r.right - r.width * 0.06,
        r.bottom,
        r.center.dx,
        r.bottom,
      )
      ..quadraticBezierTo(
        r.left + r.width * 0.06,
        r.bottom,
        r.left,
        r.top,
      )
      ..close();
    c.drawPath(mouth, Paint()..color = lip);
    c.save();
    c.clipPath(mouth);
    c.drawRect(
      Rect.fromLTWH(r.left - 2, r.top - 3, r.width + 4, r.height * 0.44),
      Paint()..color = Colors.white,
    );
    final Paint gap = Paint()
      ..color = const Color(0xFFD3D3DE)
      ..strokeWidth = 0.6;
    c.drawLine(
      Offset(r.center.dx - r.width * 0.16, r.top - 1),
      Offset(r.center.dx - r.width * 0.16, r.top + r.height * 0.36),
      gap,
    );
    c.drawLine(
      Offset(r.center.dx + r.width * 0.16, r.top - 1),
      Offset(r.center.dx + r.width * 0.16, r.top + r.height * 0.36),
      gap,
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(r.center.dx, r.bottom - r.height * 0.02),
        width: r.width * 0.62,
        height: r.height * 0.56,
      ),
      Paint()..color = tongue,
    );
    c.restore();
  }

  void _drawHat(Canvas c, _Pen p, AvatarSpec s) {
    switch (s.hat) {
      case HatStyle.none:
        return;
      case HatStyle.bucket:
        final Path crown = Path()
          ..moveTo(26, 35)
          ..cubicTo(25.5, 20, 35, 8, 50, 8)
          ..cubicTo(65, 8, 74.5, 20, 74, 35)
          ..close();
        p.path(crown, fill: s.hatColor);
        final RRect brim = RRect.fromRectAndRadius(
          const Rect.fromLTWH(12, 30.5, 76, 13),
          const Radius.circular(6.5),
        );
        p.rrect(brim, fill: Color.lerp(s.hatColor, Colors.white, 0.10)!);
        if (!p.halo) {
          c.save();
          c.clipPath(crown);
          c.drawRect(
            const Rect.fromLTWH(20, 23, 60, 12),
            Paint()..color = s.hatShade,
          );
          c.restore();
          c.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(15, 39.5, 70, 3.2),
              const Radius.circular(2),
            ),
            Paint()..color = s.hatShade.withValues(alpha: 0.55),
          );
        }
      case HatStyle.beanie:
        final Path crown = Path()
          ..moveTo(25, 36)
          ..cubicTo(24, 21, 35, 11, 44, 10)
          ..cubicTo(46, 7, 54, 7, 56, 10)
          ..cubicTo(65, 11, 76, 21, 75, 36)
          ..close();
        p.path(crown, fill: s.hatColor);
        final RRect cuff = RRect.fromRectAndRadius(
          const Rect.fromLTWH(23, 28.5, 54, 14),
          const Radius.circular(6),
        );
        p.rrect(cuff, fill: s.hatShade);
        if (!p.halo) {
          final Paint rib = Paint()
            ..color = Colors.black.withValues(alpha: 0.10)
            ..strokeWidth = 1.0;
          for (double x = 29.5; x < 74; x += 6.5) {
            c.drawLine(Offset(x, 31), Offset(x, 40), rib);
          }
          final Paint hi = Paint()
            ..color = Colors.white.withValues(alpha: 0.30)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round;
          c.drawArc(
            const Rect.fromLTWH(34, 14, 20, 18),
            3.35,
            0.8,
            false,
            hi,
          );
        }
        if (s.hatFeatureColor != null) {
          c.save();
          c.translate(74, 14);
          c.rotate(0.42);
          final Path feather = Path()
            ..moveTo(-3, 9)
            ..quadraticBezierTo(-4.5, 0, 0, -11)
            ..quadraticBezierTo(4.5, 0, 3, 9)
            ..close();
          if (!p.halo) {
            c.drawPath(
              feather,
              Paint()
                ..color = Colors.white
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3.2
                ..strokeJoin = StrokeJoin.round,
            );
            c.drawPath(feather, Paint()..color = s.hatFeatureColor!);
            c.drawLine(
              const Offset(0, 6),
              const Offset(0, -6),
              Paint()
                ..color = Colors.white.withValues(alpha: 0.5)
                ..strokeWidth = 1.0,
            );
          }
          c.restore();
        }
      case HatStyle.knit:
        final Path crown = Path()
          ..moveTo(25, 35)
          ..cubicTo(25, 20, 36, 10, 50, 10)
          ..cubicTo(64, 10, 75, 20, 75, 35)
          ..close();
        p.path(crown, fill: s.hatColor);
        p.circle(
          const Offset(50, 7.5),
          6,
          fill: s.hatAccent ?? s.hatShade,
        );
        final RRect band = RRect.fromRectAndRadius(
          const Rect.fromLTWH(22.5, 28.5, 55, 14),
          const Radius.circular(6.5),
        );
        p.rrect(band, fill: s.hatAccent ?? s.hatShade);
        if (!p.halo) {
          final Paint knit = Paint()
            ..color = s.hatShade.withValues(alpha: 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..strokeCap = StrokeCap.round;
          for (final List<double> a in const <List<double>>[
            <double>[32, 25],
            <double>[41, 18],
            <double>[50, 15],
            <double>[59, 18],
            <double>[68, 25],
          ]) {
            c.drawArc(
              Rect.fromCircle(center: Offset(a[0], a[1]), radius: 2.6),
              0.2,
              2.0,
              false,
              knit,
            );
          }
          c.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(25, 36, 50, 3.2),
              const Radius.circular(2),
            ),
            Paint()..color = const Color(0xFFFFE9A8).withValues(alpha: 0.85),
          );
        }
    }
  }

  void _drawHatDetails(Canvas c, AvatarSpec s) {
    if (s.hat == HatStyle.bucket) {
      final Paint hi = Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      c.drawArc(const Rect.fromLTWH(33, 15, 26, 20), 3.5, 0.85, false, hi);
    }
    if (s.hasFlower) {
      const Offset center = Offset(67.5, 21.5);
      final Paint petal = Paint()..color = Colors.white;
      for (int i = 0; i < 5; i++) {
        final double a = i * math.pi * 2 / 5 - 0.4;
        c.drawCircle(
          center + Offset(math.cos(a) * 3.3, math.sin(a) * 3.3),
          2.9,
          petal,
        );
      }
      c.drawCircle(center, 2.4, Paint()..color = const Color(0xFFFFC93C));
    }
  }
}

class _Pen {
  _Pen(this.c, this.halo);

  final Canvas c;
  final bool halo;

  static const double haloW = 6.0;
  static const Color white = Color(0xFFFFFFFF);

  void path(
    Path p, {
    Color? fill,
    Color? stroke,
    double sw = 0,
  }) {
    if (halo) {
      c.drawPath(p, Paint()..color = white);
      c.drawPath(
        p,
        Paint()
          ..color = white
          ..style = PaintingStyle.stroke
          ..strokeWidth = haloW
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    } else {
      if (fill != null) c.drawPath(p, Paint()..color = fill..isAntiAlias = true);
      if (stroke != null && sw > 0) {
        c.drawPath(
          p,
          Paint()
            ..color = stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = sw
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void oval(Rect r, {Color? fill, Color? stroke, double sw = 0}) =>
      path(Path()..addOval(r), fill: fill, stroke: stroke, sw: sw);

  void circle(Offset o, double radius, {Color? fill, Color? stroke, double sw = 0}) =>
      oval(Rect.fromCircle(center: o, radius: radius), fill: fill, stroke: stroke, sw: sw);

  void rrect(RRect r, {Color? fill, Color? stroke, double sw = 0}) =>
      path(Path()..addRRect(r), fill: fill, stroke: stroke, sw: sw);

  void line(Offset a, Offset b, Color color, double sw) {
    if (halo) return;
    c.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );
  }
}

/// Convenience widget that draws an avatar at a fixed width.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.spec,
    required this.width,
    this.mood = AvatarMood.normal,
  });

  final AvatarSpec spec;
  final double width;
  final AvatarMood mood;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.92,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: AvatarPainter(spec: spec, mood: mood),
          isComplex: true,
          willChange: false,
        ),
      ),
    );
  }
}
