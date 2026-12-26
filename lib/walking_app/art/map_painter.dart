import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Stylised, hand-drawn map used behind the friends markers.
class MapBackgroundPainter extends CustomPainter {
  const MapBackgroundPainter();

  static const List<double> _roadsH = <double>[
    0.055,
    0.185,
    0.335,
    0.475,
    0.60,
    0.715,
    0.84,
  ];
  static const List<double> _roadsV = <double>[
    0.115,
    0.255,
    0.46,
    0.60,
    0.755,
    0.90,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect full = Offset.zero & size;

    // base
    canvas.drawRect(full, Paint()..color = const Color(0xFFE9EBF2));

    // ---- city blocks ------------------------------------------------------
    canvas.save();
    canvas.clipRect(full);
    for (int i = 0; i <= _roadsH.length; i++) {
      final double top = i == 0 ? 0 : _roadsH[i - 1] * h + 7;
      final double bottom = i == _roadsH.length ? h : _roadsH[i] * h - 7;
      for (int j = 0; j <= _roadsV.length; j++) {
        final double left = j == 0 ? -4 : _roadsV[j - 1] * w + 7;
        final double right = j == _roadsV.length ? w + 4 : _roadsV[j] * w - 7;
        final Rect r = Rect.fromLTRB(left, top, right, bottom);
        if (r.width < 12 || r.height < 12) continue;
        final bool wide = r.width > r.height;
        final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(7));
        canvas.drawRRect(rr, Paint()..color = const Color(0xFFE1E3EB));
        // subtle inner buildings
        final Paint inner = Paint()..color = const Color(0xFFDCDEE8);
        if (wide) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(
                r.left + r.width * 0.12,
                r.top + r.height * 0.24,
                r.left + r.width * 0.46,
                r.bottom - r.height * 0.22,
              ),
              const Radius.circular(4),
            ),
            inner,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(
                r.left + r.width * 0.54,
                r.top + r.height * 0.30,
                r.right - r.width * 0.10,
                r.bottom - r.height * 0.26,
              ),
              const Radius.circular(4),
            ),
            inner,
          );
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(
                r.left + r.width * 0.2,
                r.top + r.height * 0.10,
                r.right - r.width * 0.2,
                r.top + r.height * 0.44,
              ),
              const Radius.circular(4),
            ),
            inner,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(
                r.left + r.width * 0.16,
                r.top + r.height * 0.52,
                r.right - r.width * 0.18,
                r.bottom - r.height * 0.08,
              ),
              const Radius.circular(4),
            ),
            inner,
          );
        }
      }
    }

    // ---- parks ------------------------------------------------------------
    const Color park = Color(0xFFC9ECAF);
    void green(Rect r, double radius) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.inflate(6), Radius.circular(radius + 6)),
        Paint()..color = const Color(0xFFEDF3E4),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(radius)),
        Paint()..color = park,
      );
    }

    // top park
    green(Rect.fromLTWH(w * 0.20, h * 0.05, w * 0.44, h * 0.20), 18);
    // big lake park (right)
    green(Rect.fromLTWH(w * 0.49, h * 0.05, w * 0.54, h * 0.52), 26);
    // small pocket parks
    green(Rect.fromLTWH(w * 0.27, h * 0.37, w * 0.165, h * 0.09), 14);
    green(Rect.fromLTWH(w * 0.48, h * 0.385, w * 0.08, h * 0.075), 12);
    green(Rect.fromLTWH(-w * 0.06, h * 0.86, w * 0.22, h * 0.2), 22);
    green(Rect.fromLTWH(w * 0.77, h * 0.85, w * 0.28, h * 0.2), 22);
    green(Rect.fromLTWH(w * 0.61, h * 0.86, w * 0.10, h * 0.09), 12);

    // ---- roads ------------------------------------------------------------
    final Paint casing = Paint()
      ..color = const Color(0xFFD9DCE6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final Paint asphalt = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.5
      ..strokeCap = StrokeCap.round;

    final List<List<double>> hRoads = <List<double>>[
      <double>[0.055, 0.17, 1.0],
      <double>[0.185, 0.0, 0.66],
      <double>[0.335, 0.0, 0.62],
      <double>[0.475, 0.0, 0.56],
      <double>[0.60, 0.0, 1.0],
      <double>[0.715, 0.02, 0.72],
      <double>[0.84, 0.0, 0.86],
    ];
    for (final List<double> r in hRoads) {
      final Offset a = Offset(w * r[1], h * r[0]);
      final Offset b = Offset(w * r[2], h * r[0] + (r[0] == 0.055 ? 0 : h * 0.004));
      canvas.drawLine(a, b, casing);
      canvas.drawLine(a, b, asphalt);
    }
    final List<List<double>> vRoads = <List<double>>[
      <double>[0.115, 0.0, 1.0],
      <double>[0.255, 0.0, 0.34],
      <double>[0.46, 0.06, 0.72],
      <double>[0.60, 0.0, 0.62],
      <double>[0.755, 0.18, 1.0],
      <double>[0.90, 0.36, 1.0],
    ];
    for (final List<double> r in vRoads) {
      final Offset a = Offset(w * r[0], h * r[1]);
      final Offset b = Offset(w * r[0] + w * 0.006, h * r[2]);
      canvas.drawLine(a, b, casing);
      canvas.drawLine(a, b, asphalt);
    }
    // a curvy connecting lane around the lake
    final Path lane = Path()
      ..moveTo(w * 0.60, h * 0.10)
      ..quadraticBezierTo(w * 0.68, h * 0.05, w * 0.80, h * 0.045)
      ..quadraticBezierTo(w * 1.0, h * 0.035, w * 1.0, h * 0.10);
    canvas.drawPath(lane, casing);
    canvas.drawPath(lane, asphalt);

    // ---- lake -------------------------------------------------------------
    final Offset lc = Offset(w * 0.87, h * 0.255);
    final double rx = w * 0.19;
    final double ry = h * 0.185;
    final Path lake = Path()
      ..moveTo(lc.dx - rx * 0.95, lc.dy - ry * 0.25)
      ..cubicTo(
        lc.dx - rx * 0.75, lc.dy - ry * 0.95,
        lc.dx - rx * 0.15, lc.dy - ry * 1.05,
        lc.dx + rx * 0.25, lc.dy - ry * 0.96,
      )
      ..cubicTo(
        lc.dx + rx * 0.85, lc.dy - ry * 0.90,
        lc.dx + rx * 1.15, lc.dy - ry * 0.35,
        lc.dx + rx * 0.96, lc.dy + ry * 0.10,
      )
      ..cubicTo(
        lc.dx + rx * 0.86, lc.dy + ry * 0.62,
        lc.dx + rx * 0.38, lc.dy + ry * 0.98,
        lc.dx - rx * 0.10, lc.dy + ry * 0.96,
      )
      ..cubicTo(
        lc.dx - rx * 0.62, lc.dy + ry * 0.92,
        lc.dx - rx * 1.08, lc.dy + ry * 0.45,
        lc.dx - rx * 0.95, lc.dy - ry * 0.25,
      )
      ..close();
    canvas.drawPath(
      lake,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFB2DFFA), Color(0xFF9FD2F4)],
        ).createShader(Rect.fromCircle(center: lc, radius: rx)),
    );
    final Paint wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final List<double> waveData in const <List<double>>[
      <double>[0.80, 0.16],
      <double>[0.88, 0.22],
      <double>[0.78, 0.30],
      <double>[0.86, 0.37],
    ]) {
      final Offset c = Offset(w * waveData[0], h * waveData[1]);
      final Path p = Path()
        ..moveTo(c.dx - 7, c.dy)
        ..quadraticBezierTo(c.dx - 3.5, c.dy - 3.4, c.dx, c.dy)
        ..quadraticBezierTo(c.dx + 3.5, c.dy + 3.4, c.dx + 7, c.dy);
      canvas.drawPath(p, wave);
    }

    // ---- trees ------------------------------------------------------------
    const List<List<double>> trees = <List<double>>[
      <double>[0.235, 0.085], <double>[0.305, 0.105], <double>[0.265, 0.155],
      <double>[0.385, 0.075], <double>[0.425, 0.125], <double>[0.345, 0.175],
      <double>[0.47, 0.09], <double>[0.445, 0.165], <double>[0.56, 0.085],
      <double>[0.53, 0.19], <double>[0.565, 0.155], <double>[0.555, 0.31],
      <double>[0.535, 0.43], <double>[0.585, 0.47], <double>[0.615, 0.375],
      <double>[0.63, 0.085], <double>[0.705, 0.085], <double>[0.735, 0.48],
      <double>[0.975, 0.46], <double>[0.94, 0.50], <double>[0.52, 0.385],
      <double>[0.045, 0.91], <double>[0.085, 0.95], <double>[0.03, 0.96],
      <double>[0.815, 0.885], <double>[0.865, 0.915], <double>[0.83, 0.955],
      <double>[0.93, 0.885], <double>[0.955, 0.95], <double>[0.625, 0.885],
      <double>[0.665, 0.915],
    ];
    for (final List<double> t in trees) {
      final Offset c = Offset(w * t[0], h * t[1]);
      final double r = 5.4 + (t[0] * 7 % 3);
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF9DD882));
      canvas.drawCircle(
        c + Offset(-r * 0.25, -r * 0.25),
        r * 0.55,
        Paint()..color = const Color(0xFFB5E59B),
      );
    }

    // ---- little landmarks -------------------------------------------------
    _cottage(canvas, Offset(w * 0.635, h * 0.29));
    _gazebo(canvas, Offset(w * 0.615, h * 0.475));
    _cart(canvas, Offset(w * 0.905, h * 0.51));
    canvas.restore();

    // ---- street labels ----------------------------------------------------
    _label(canvas, 'Lakeside', Offset(w * 0.77, h * 0.05), 0.0, 9.5);
    _label(canvas, 'Daisy Lane', Offset(w * 0.30, h * 0.185), -0.03, 9.5);
    _label(canvas, 'Mill Lane', Offset(w * 0.345, h * 0.335), 0.0, 9.5);
    _label(canvas, 'Press Lane', Offset(w * 0.29, h * 0.475), 0.01, 9.5);
    _label(canvas, 'Mercer Road', Offset(w * 0.48, h * 0.60), 0.015, 9.5);
    _label(canvas, 'Nettle Lane', Offset(w * 0.68, h * 0.72), -0.05, 9.5);
    _label(canvas, 'Hope Street', Offset(w * 0.115, h * 0.29), -math.pi / 2 + 0.03, 9.5);
    _label(canvas, 'Park Row', Offset(w * 0.46, h * 0.315), -math.pi / 2 + 0.02, 9.5);
    _label(canvas, 'Tanner Street', Offset(w * 0.755, h * 0.86), -math.pi / 2 + 0.12, 9.5);
    _label(canvas, 'Albert Street', Offset(w * 0.335, h * 0.875), -math.pi / 2 + 0.04, 9.5);
    _label(canvas, 'Hope Street', Offset(w * 0.03, h * 0.68), -math.pi / 2 + 0.02, 9.5);
  }

  void _label(Canvas c, String text, Offset center, double angle, double size) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: FontWeight.w700,
          fontVariations: const <FontVariation>[FontVariation('wght', 700)],
          color: const Color(0xFF9DA1AE),
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }

  void _cottage(Canvas c, Offset o) {
    // halo
    c.drawCircle(o + const Offset(0, -2), 21, Paint()..color = Colors.white.withValues(alpha: 0.9));
    // body
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o + const Offset(0, 2), width: 24, height: 18),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFF4E3C2),
    );
    // roof
    final Path roof = Path()
      ..moveTo(o.dx - 17, o.dy - 5)
      ..lineTo(o.dx, o.dy - 20)
      ..lineTo(o.dx + 17, o.dy - 5)
      ..close();
    c.drawPath(roof, Paint()..color = const Color(0xFF3F8F6F));
    c.drawRect(
      Rect.fromLTWH(o.dx + 7, o.dy - 18, 4, 8),
      Paint()..color = const Color(0xFF2E6F57),
    );
    // door + window
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 8, o.dy + 2, 7, 9),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB5703A),
    );
    c.drawRect(
      Rect.fromLTWH(o.dx + 3, o.dy + 2, 6, 5),
      Paint()..color = const Color(0xFF9AD2F2),
    );
    c.drawRect(
      Rect.fromLTWH(o.dx - 23, o.dy + 9, 46, 4),
      Paint()..color = const Color(0xFF8B5A2B),
    );
  }

  void _gazebo(Canvas c, Offset o) {
    c.drawCircle(o + const Offset(0, -2), 21, Paint()..color = Colors.white.withValues(alpha: 0.85));
    // posts
    final Paint post = Paint()..color = const Color(0xFF2F6F7A);
    for (final double dx in const <double>[-11, -3.5, 3.5, 11]) {
      c.drawRect(Rect.fromLTWH(o.dx + dx - 1.1, o.dy - 3, 2.2, 13), post);
    }
    // floor
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o + const Offset(0, 10), width: 30, height: 4),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFE4C58E),
    );
    // roof
    final Path roof = Path()
      ..moveTo(o.dx - 18, o.dy - 4)
      ..lineTo(o.dx - 7, o.dy - 15)
      ..lineTo(o.dx + 7, o.dy - 15)
      ..lineTo(o.dx + 18, o.dy - 4)
      ..close();
    c.drawPath(roof, Paint()..color = const Color(0xFF2F6F7A));
    c.drawLine(
      Offset(o.dx, o.dy - 15),
      Offset(o.dx, o.dy - 20),
      Paint()
        ..color = const Color(0xFF2F6F7A)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    // railing
    c.drawRect(
      Rect.fromLTWH(o.dx - 12, o.dy + 2, 24, 1.6),
      Paint()..color = const Color(0xFF4A8B95),
    );
  }

  void _cart(Canvas c, Offset o) {
    // tiny ice-cream cart at the right edge of the park
    c.drawCircle(o + const Offset(0, -2), 19, Paint()..color = Colors.white.withValues(alpha: 0.85));
    // wheels
    for (final double dx in const <double>[-8, 8]) {
      c.drawCircle(o + Offset(dx, 10), 4.2, Paint()..color = const Color(0xFF2D3A36));
      c.drawCircle(o + Offset(dx, 10), 1.6, Paint()..color = const Color(0xFFD7DBD9));
    }
    // body
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o + const Offset(0, 2), width: 30, height: 13),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF27544B),
    );
    // striped canopy
    final Rect canopy = Rect.fromCenter(center: o + const Offset(0, -9), width: 34, height: 12);
    c.drawRRect(
      RRect.fromRectAndRadius(canopy, const Radius.circular(4)),
      Paint()..color = const Color(0xFFFFE7D2),
    );
    for (int i = 0; i < 5; i++) {
      final double x = canopy.left + 3 + i * 6.6;
      c.drawRect(
        Rect.fromLTWH(x, canopy.top + 1, 3.4, canopy.height - 2),
        Paint()..color = i.isEven ? const Color(0xFFF26D7D) : const Color(0xFFFFF3E4),
      );
    }
    // cone on top
    final Path cone = Path()
      ..moveTo(o.dx - 4, o.dy - 15)
      ..lineTo(o.dx, o.dy - 22)
      ..lineTo(o.dx + 4, o.dy - 15)
      ..close();
    c.drawPath(cone, Paint()..color = const Color(0xFFE7A65A));
    c.drawCircle(o + const Offset(0, -22), 3.6, Paint()..color = const Color(0xFFFF9AB5));
  }

  @override
  bool shouldRepaint(covariant MapBackgroundPainter oldDelegate) => false;
}
