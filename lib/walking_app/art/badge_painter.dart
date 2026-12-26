import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// Paints one of the nine hand-drawn badges in a 100 x 100 logical box.
///
/// Locked badges are drawn in the same shapes but converted to soft greys
/// while their dashed "stitching" keeps a hint of its accent colour.
class BadgePainter extends CustomPainter {
  const BadgePainter({required this.id, this.locked = false, this.opacity = 1.0});

  final String id;
  final bool locked;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100.0;
    canvas.save();
    if (opacity < 1.0) {
      canvas.saveLayer(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0)),
      );
    }
    canvas.scale(s, s);
    final _Brush b = _Brush(canvas, locked);
    switch (id) {
      case 'snail':
        _snail(b);
      case 'frog':
        _frog(b);
      case 'owl':
        _owl(b);
      case 'alien':
        _alien(b);
      case 'dog':
        _dog(b);
      case 'rabbit':
        _rabbit(b);
      case 'cat':
        _cat(b);
      case 'moon':
        _moon(b);
      case 'ghost':
        _ghost(b);
      default:
        _frog(b);
    }
    if (opacity < 1.0) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BadgePainter oldDelegate) =>
      oldDelegate.id != id ||
      oldDelegate.locked != locked ||
      oldDelegate.opacity != opacity;

  // ------------------------------------------------------------------ snail
  void _snail(_Brush b) {
    final Canvas c = b.c;
    b.rotated(const Offset(50, 50), -0.09, () {
      b.rrect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(13, 15, 74, 72),
          const Radius.circular(26),
        ),
        const Color(0xFFB5A1F0),
        halo: 5,
      );
      b.dashed(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(20, 22, 60, 58),
              const Radius.circular(20),
            ),
          ),
        Colors.white.withValues(alpha: 0.75),
        2.4,
      );
    });
    // body
    b.oval(
      Rect.fromCenter(center: const Offset(53, 74), width: 58, height: 19),
      const Color(0xFFF4D7A4),
      halo: 3.5,
    );
    b.circle(const Offset(26, 63), 12, const Color(0xFFF4D7A4), halo: 3.5);
    // eye stalks
    b.line(const Offset(23, 54), const Offset(20, 42), const Color(0xFFF4D7A4), 4.4, halo: 2.6);
    b.line(const Offset(31, 54), const Offset(33, 42), const Color(0xFFF4D7A4), 4.4, halo: 2.6);
    b.circle(const Offset(20, 41), 5.4, Colors.white, halo: 2.2);
    b.circle(const Offset(33, 41), 5.4, Colors.white, halo: 2.2);
    c.drawCircle(const Offset(21.2, 42.4), 2.5, Paint()..color = const Color(0xFF2A1B24));
    c.drawCircle(const Offset(34.2, 42.4), 2.5, Paint()..color = const Color(0xFF2A1B24));
    // shell
    b.circle(const Offset(58, 51), 25, const Color(0xFFF0863A), halo: 4);
    b.circle(const Offset(58, 51), 19.5, const Color(0xFFFFC53D));
    b.circle(const Offset(58, 51), 13.5, const Color(0xFFFF5C9E));
    b.circle(const Offset(58, 51), 7, const Color(0xFFFFD84D));
    final Paint spiral = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final Path sp = Path()..moveTo(58, 51);
    for (int i = 1; i <= 46; i++) {
      final double a = i * 0.27;
      final double r = i * 0.42;
      sp.lineTo(58 + math.cos(a) * r, 51 + math.sin(a) * r);
    }
    c.drawPath(sp, spiral);
    c.drawArc(
      const Rect.fromLTWH(38, 31, 40, 40),
      3.4,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    // face
    b.circle(const Offset(31, 64), 3.4, const Color(0xFFFF8FB0));
    final Paint smile = Paint()
      ..color = const Color(0xFF8A5E35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    c.drawArc(const Rect.fromLTWH(21, 63, 10, 8), 0.25, 2.3, false, smile);
  }

  // ------------------------------------------------------------------- frog
  void _frog(_Brush b) {
    final Canvas c = b.c;
    final Path drop = Path()
      ..moveTo(50, 7)
      ..cubicTo(64, 25, 87, 43, 86, 64)
      ..cubicTo(85, 84, 69, 95, 50, 95)
      ..cubicTo(31, 95, 15, 84, 14, 64)
      ..cubicTo(13, 43, 36, 25, 50, 7)
      ..close();
    b.path(drop, const Color(0xFF49B6F2), halo: 5);
    final Path innerDrop = Path()
      ..moveTo(50, 15)
      ..cubicTo(61, 30, 78, 45, 77.5, 63)
      ..cubicTo(77, 79, 65, 88, 50, 88)
      ..cubicTo(35, 88, 23, 79, 22.5, 63)
      ..cubicTo(22, 45, 39, 30, 50, 15)
      ..close();
    b.dashed(innerDrop, Colors.white.withValues(alpha: 0.7), 2.4);
    // frog face
    b.oval(
      Rect.fromCenter(center: const Offset(50, 63), width: 56, height: 42),
      const Color(0xFF7ED957),
      halo: 3.6,
    );
    b.circle(const Offset(36, 46), 14.5, const Color(0xFF7ED957), halo: 3.2);
    b.circle(const Offset(64, 46), 14.5, const Color(0xFF7ED957), halo: 3.2);
    b.oval(
      Rect.fromCenter(center: const Offset(50, 74), width: 38, height: 17),
      const Color(0xFFA6EA72),
    );
    // eyes
    b.circle(const Offset(37, 46), 10.6, Colors.white, halo: 2.4);
    b.circle(const Offset(63, 46), 10.6, Colors.white, halo: 2.4);
    c.drawOval(
      Rect.fromCenter(center: const Offset(39, 48), width: 8.6, height: 13.6),
      Paint()..color = const Color(0xFF17181D),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(61, 48), width: 8.6, height: 13.6),
      Paint()..color = const Color(0xFF17181D),
    );
    c.drawCircle(const Offset(37.2, 44.4), 2.1, Paint()..color = Colors.white);
    c.drawCircle(const Offset(59.2, 44.4), 2.1, Paint()..color = Colors.white);
    // nostrils + cheeks
    c.drawCircle(const Offset(46.8, 58), 1.2, Paint()..color = const Color(0xFF2E7A32));
    c.drawCircle(const Offset(53.2, 58), 1.2, Paint()..color = const Color(0xFF2E7A32));
    b.circle(const Offset(28, 69), 4.2, const Color(0xFFFF9BB5));
    b.circle(const Offset(72, 69), 4.2, const Color(0xFFFF9BB5));
    // tongue
    b.rrect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43, 72, 14, 15),
        const Radius.circular(7),
      ),
      const Color(0xFFFF5C93),
      halo: 2.4,
    );
    c.drawLine(
      const Offset(50, 77),
      const Offset(50, 83),
      Paint()
        ..color = const Color(0xFFD93B74)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
    // smile
    final Path smile = Path()
      ..moveTo(37, 66)
      ..quadraticBezierTo(50, 75, 63, 66);
    b.stroke(smile, const Color(0xFF2E7A32), 2.4);
    // droplet shine
    c.drawArc(
      const Rect.fromLTWH(22, 40, 26, 40),
      3.5,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  // -------------------------------------------------------------------- owl
  void _owl(_Brush b) {
    final Canvas c = b.c;
    const Offset center = Offset(50, 53);
    // petals
    final Path petals = Path();
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi * 2 / 12;
      petals.addOval(
        Rect.fromCircle(
          center: center + Offset(math.cos(a) * 33, math.sin(a) * 33),
          radius: 13.5,
        ),
      );
    }
    b.path(petals, const Color(0xFFFFC83D), halo: 5);
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi * 2 / 12;
      final Offset p = center + Offset(math.cos(a) * 33, math.sin(a) * 33);
      c.drawArc(
        Rect.fromCircle(center: p, radius: 10),
        0.2,
        2.2,
        false,
        Paint()
          ..color = const Color(0xFFF2A51E).withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
    // inner disc
    b.circle(center, 29, const Color(0xFFFFE6A6), halo: 3.5);
    b.dashed(
      Path()..addOval(Rect.fromCircle(center: center, radius: 25.5)),
      Colors.white.withValues(alpha: 0.9),
      2.2,
      dash: 4.5,
      gap: 3.6,
    );
    // owl tufts
    b.path(
      Path()
        ..moveTo(40, 40)
        ..quadraticBezierTo(40, 27, 46, 33)
        ..close(),
      const Color(0xFF74472A),
      halo: 2.6,
    );
    b.path(
      Path()
        ..moveTo(60, 40)
        ..quadraticBezierTo(60, 27, 54, 33)
        ..close(),
      const Color(0xFF74472A),
      halo: 2.6,
    );
    // body + wings
    b.circle(const Offset(50, 56), 21, const Color(0xFF74472A), halo: 3.6);
    b.oval(
      Rect.fromCenter(center: const Offset(31, 60), width: 9, height: 17),
      const Color(0xFF5E3720),
      halo: 2.4,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(69, 60), width: 9, height: 17),
      const Color(0xFF5E3720),
      halo: 2.4,
    );
    // belly
    b.oval(
      Rect.fromCenter(center: const Offset(50, 71), width: 17, height: 12),
      const Color(0xFFFFF1DA),
      halo: 2.2,
    );
    // face
    b.oval(
      Rect.fromCenter(center: const Offset(50, 53), width: 32, height: 28),
      const Color(0xFFFF8A3D),
    );
    b.circle(const Offset(43, 51), 8, Colors.white, halo: 1.8);
    b.circle(const Offset(57, 51), 8, Colors.white, halo: 1.8);
    c.drawOval(
      Rect.fromCenter(center: const Offset(44.4, 52), width: 7, height: 9.6),
      Paint()..color = const Color(0xFF17181D),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(55.6, 52), width: 7, height: 9.6),
      Paint()..color = const Color(0xFF17181D),
    );
    c.drawCircle(const Offset(43, 49.5), 1.7, Paint()..color = Colors.white);
    c.drawCircle(const Offset(54.2, 49.5), 1.7, Paint()..color = Colors.white);
    // beak
    b.path(
      Path()
        ..moveTo(50, 54)
        ..lineTo(45.6, 58)
        ..lineTo(50, 65.5)
        ..lineTo(54.4, 58)
        ..close(),
      const Color(0xFFFFD23F),
      halo: 1.8,
    );
    b.stroke(
      Path()
        ..moveTo(46.5, 58)
        ..lineTo(53.5, 58),
      const Color(0xFFC4821C),
      1.2,
    );
    // feet
    b.line(const Offset(44, 80), const Offset(44, 85), const Color(0xFFF2A51E), 2.2);
    b.line(const Offset(56, 80), const Offset(56, 85), const Color(0xFFF2A51E), 2.2);
    // head tuft
    b.stroke(
      Path()
        ..moveTo(48, 34)
        ..quadraticBezierTo(45, 27, 43, 29)
        ..moveTo(50, 34)
        ..quadraticBezierTo(51, 26, 54, 28),
      const Color(0xFF74472A),
      2.2,
    );
  }

  // ------------------------------------------------------------------ alien
  void _alien(_Brush b) {
    final Canvas c = b.c;
    b.rotated(const Offset(50, 51), -0.05, () {
      b.rrect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(14, 16, 72, 70),
          const Radius.circular(25),
        ),
        const Color(0xFFFF4F9E),
        halo: 5,
      );
      b.dashed(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(21, 23, 58, 56),
              const Radius.circular(19),
            ),
          ),
        Colors.white.withValues(alpha: 0.8),
        2.6,
      );
    });
    // antennae
    b.line(const Offset(33, 24), const Offset(25, 9), const Color(0xFF8CE03F), 3.2, halo: 2.4);
    b.line(const Offset(67, 24), const Offset(76, 9), const Color(0xFF8CE03F), 3.2, halo: 2.4);
    b.circle(const Offset(25, 9), 4.8, const Color(0xFFFFD23F), halo: 2.4);
    b.circle(const Offset(76, 9), 4.8, const Color(0xFFFFD23F), halo: 2.4);
    // boots (behind the body edge)
    void boot(Offset center, double angle) {
      b.rotated(center, angle, () {
        b.rrect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: 9, height: 17),
            const Radius.circular(4),
          ),
          const Color(0xFFE8402E),
          halo: 2.2,
        );
        b.rrect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 6.5, center.dy + 5, 13, 4.6),
            const Radius.circular(2),
          ),
          const Color(0xFFE8402E),
          halo: 1.8,
        );
      });
    }

    boot(const Offset(62, 78), 0.32);
    boot(const Offset(72, 74), 0.55);
    boot(const Offset(81, 67), 0.8);
    // arm
    b.oval(
      Rect.fromCenter(center: const Offset(75, 62), width: 20, height: 12),
      const Color(0xFF8CE03F),
      halo: 2.8,
    );
    // body
    b.rrect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22, 28, 52, 50),
        const Radius.circular(25),
      ),
      const Color(0xFF8CE03F),
      halo: 3.8,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(40, 42), width: 22, height: 10),
      const Color(0xFFB4F06A).withValues(alpha: 0.7),
    );
    // eyes
    for (final double cx in const <double>[41, 58]) {
      c.save();
      c.translate(cx, 49);
      c.rotate(cx < 50 ? -0.12 : 0.12);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 21),
        Paint()..color = const Color(0xFF17181D),
      );
      c.drawCircle(const Offset(1.8, 6.2), 2.2, Paint()..color = Colors.white);
      c.restore();
    }
    // cheeks + smile
    b.circle(const Offset(31, 60), 3.8, const Color(0xFFFF7CA8));
    b.circle(const Offset(68, 60), 3.8, const Color(0xFFFF7CA8));
    final Path smile = Path()
      ..moveTo(40, 61)
      ..quadraticBezierTo(50, 70, 60, 61);
    b.stroke(smile, const Color(0xFF2E7A32), 2.4);
    b.stroke(
      Path()
        ..moveTo(37, 59)
        ..lineTo(39.4, 61.5)
        ..moveTo(63, 59)
        ..lineTo(60.6, 61.5),
      const Color(0xFF2E7A32),
      2.0,
    );
  }

  // -------------------------------------------------------------------- dog
  void _dog(_Brush b) {
    final Canvas c = b.c;
    b.rotated(const Offset(50, 52), 0.04, () {
      b.rrect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(11, 14, 78, 74),
          const Radius.circular(30),
        ),
        const Color(0xFFEDEEF1),
        halo: 5,
      );
      b.dashed(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(18, 21, 64, 60),
              const Radius.circular(23),
            ),
          ),
        b.tone(const Color(0xFFB5E36A), accent: true),
        2.6,
      );
    });
    // ears
    b.rotated(const Offset(28, 52), -0.16, () {
      b.oval(
        Rect.fromCenter(center: const Offset(28, 52), width: 16, height: 32),
        const Color(0xFFC4C7CE),
        halo: 3.4,
      );
    });
    b.rotated(const Offset(72, 52), 0.16, () {
      b.oval(
        Rect.fromCenter(center: const Offset(72, 52), width: 16, height: 32),
        const Color(0xFFC4C7CE),
        halo: 3.4,
      );
    });
    // head
    b.oval(
      Rect.fromCenter(center: const Offset(50, 55), width: 44, height: 42),
      const Color(0xFFDCDEE3),
      halo: 3.6,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(50, 64), width: 27, height: 25),
      const Color(0xFFF3F4F6),
    );
    // eyes
    b.stroke(
      Path()
        ..moveTo(35.5, 52)
        ..quadraticBezierTo(40, 57, 44.5, 52)
        ..moveTo(55.5, 52)
        ..quadraticBezierTo(60, 57, 64.5, 52),
      const Color(0xFF8A8D96),
      2.4,
    );
    // nose + mouth
    b.oval(
      Rect.fromCenter(center: const Offset(50, 59), width: 9, height: 6.6),
      const Color(0xFF9A9EA8),
    );
    b.stroke(
      Path()
        ..moveTo(50, 62)
        ..lineTo(50, 66)
        ..moveTo(50, 66)
        ..quadraticBezierTo(46, 70, 43, 66)
        ..moveTo(50, 66)
        ..quadraticBezierTo(54, 70, 57, 66),
      const Color(0xFF8A8D96),
      1.8,
    );
    // freckles
    final Paint dots = Paint()..color = const Color(0xFFC3C6CD);
    for (final Offset o in const <Offset>[
      Offset(34, 64),
      Offset(31, 61),
      Offset(66, 64),
      Offset(69, 61),
    ]) {
      c.drawCircle(o, 1.2, dots);
    }
    c.drawArc(
      const Rect.fromLTWH(30, 36, 40, 30),
      3.6,
      0.7,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  // ----------------------------------------------------------------- rabbit
  void _rabbit(_Brush b) {
    final Canvas c = b.c;
    b.path(
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(17, 13, 66, 76),
            topLeft: const Radius.circular(33),
            topRight: const Radius.circular(33),
            bottomLeft: const Radius.circular(13),
            bottomRight: const Radius.circular(13),
          ),
        ),
      const Color(0xFFE7E8EC),
      halo: 5,
    );
    b.dashed(
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(24, 20, 52, 62),
            topLeft: const Radius.circular(26),
            topRight: const Radius.circular(26),
            bottomLeft: const Radius.circular(9),
            bottomRight: const Radius.circular(9),
          ),
        ),
      b.tone(const Color(0xFFF26A6A), accent: true),
      2.6,
    );
    // ears
    for (final double x in const <double>[42, 58]) {
      b.rotated(Offset(x, 28), x < 50 ? -0.1 : 0.1, () {
        b.rrect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, 27), width: 12, height: 34),
            const Radius.circular(6),
          ),
          const Color(0xFFD3D6DC),
          halo: 3.2,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, 27), width: 5.4, height: 23),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFF0C6D0),
        );
      });
    }
    // head
    b.oval(
      Rect.fromCenter(center: const Offset(50, 55), width: 44, height: 37),
      const Color(0xFFE3E5EA),
      halo: 3.4,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(50, 63), width: 26, height: 20),
      const Color(0xFFF3F4F6),
    );
    b.stroke(
      Path()
        ..moveTo(35.5, 51.5)
        ..quadraticBezierTo(40, 56.5, 44.5, 51.5)
        ..moveTo(55.5, 51.5)
        ..quadraticBezierTo(60, 56.5, 64.5, 51.5),
      const Color(0xFF8A8D96),
      2.3,
    );
    b.path(
      Path()
        ..moveTo(50, 55.5)
        ..lineTo(46.8, 59.5)
        ..lineTo(50, 61.5)
        ..lineTo(53.2, 59.5)
        ..close(),
      const Color(0xFFB0B3BC),
    );
    b.stroke(
      Path()
        ..moveTo(50, 61.5)
        ..quadraticBezierTo(46, 66, 43, 63)
        ..moveTo(50, 61.5)
        ..quadraticBezierTo(54, 66, 57, 63),
      const Color(0xFF8A8D96),
      1.7,
    );
    // whiskers
    b.stroke(
      Path()
        ..moveTo(30, 60)
        ..lineTo(24, 58)
        ..moveTo(30, 63)
        ..lineTo(24, 65)
        ..moveTo(70, 60)
        ..lineTo(76, 58)
        ..moveTo(70, 63)
        ..lineTo(76, 65),
      const Color(0xFFB7BAC2),
      1.5,
    );
    b.circle(const Offset(33, 59), 2.4, const Color(0xFFE6B8C2));
    b.circle(const Offset(67, 59), 2.4, const Color(0xFFE6B8C2));
    b.text('100', const Offset(50, 82.5), 15, b.tone(const Color(0xFFA7AAB3)), halo: 2.2);
  }

  // -------------------------------------------------------------------- cat
  void _cat(_Brush b) {
    final Canvas c = b.c;
    b.path(
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(16, 16, 68, 74),
            topLeft: const Radius.circular(34),
            topRight: const Radius.circular(34),
            bottomLeft: const Radius.circular(15),
            bottomRight: const Radius.circular(15),
          ),
        ),
      const Color(0xFFDEE0E5),
      halo: 5,
    );
    b.dashed(
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(23, 23, 54, 60),
            topLeft: const Radius.circular(27),
            topRight: const Radius.circular(27),
            bottomLeft: const Radius.circular(11),
            bottomRight: const Radius.circular(11),
          ),
        ),
      b.tone(const Color(0xFF7D8FF0), accent: true),
      2.6,
    );
    // moon + stars
    final Paint moon = Paint()..color = b.tone(const Color(0xFFFFD76A), accent: true);
    c.drawCircle(const Offset(66, 35), 6.2, moon);
    c.drawCircle(const Offset(68.6, 33.4), 5.4, Paint()..color = b.tone(const Color(0xFFDEE0E5)));
    c.drawCircle(const Offset(30, 34), 1.3, moon);
    c.drawCircle(const Offset(35, 28), 1.0, moon);
    // ears
    b.path(
      Path()
        ..moveTo(32, 48)
        ..lineTo(33, 33)
        ..lineTo(43, 41)
        ..close(),
      const Color(0xFFCFD2D9),
      halo: 3,
    );
    b.path(
      Path()
        ..moveTo(68, 48)
        ..lineTo(67, 33)
        ..lineTo(57, 41)
        ..close(),
      const Color(0xFFCFD2D9),
      halo: 3,
    );
    // head
    b.oval(
      Rect.fromCenter(center: const Offset(50, 58), width: 42, height: 35),
      const Color(0xFFCFD2D9),
      halo: 3.4,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(50, 65), width: 24, height: 17),
      const Color(0xFFEDEEF1),
    );
    // stripes
    b.stroke(
      Path()
        ..moveTo(44, 43)
        ..lineTo(44, 48)
        ..moveTo(50, 42)
        ..lineTo(50, 49)
        ..moveTo(56, 43)
        ..lineTo(56, 48),
      const Color(0xFFA6A9B2),
      2.0,
    );
    b.stroke(
      Path()
        ..moveTo(35.5, 55)
        ..quadraticBezierTo(40, 59.5, 44.5, 55)
        ..moveTo(55.5, 55)
        ..quadraticBezierTo(60, 59.5, 64.5, 55),
      const Color(0xFF7F828B),
      2.3,
    );
    b.path(
      Path()
        ..moveTo(50, 59)
        ..lineTo(47.3, 62)
        ..lineTo(50, 63.8)
        ..lineTo(52.7, 62)
        ..close(),
      const Color(0xFFA0A3AC),
    );
    b.stroke(
      Path()
        ..moveTo(50, 63.8)
        ..quadraticBezierTo(46, 68, 43, 65.5)
        ..moveTo(50, 63.8)
        ..quadraticBezierTo(54, 68, 57, 65.5),
      const Color(0xFF7F828B),
      1.7,
    );
    b.stroke(
      Path()
        ..moveTo(31, 61)
        ..lineTo(25, 59)
        ..moveTo(31, 64)
        ..lineTo(25, 66)
        ..moveTo(69, 61)
        ..lineTo(75, 59)
        ..moveTo(69, 64)
        ..lineTo(75, 66),
      const Color(0xFFAAAEB8),
      1.5,
    );
  }

  // ------------------------------------------------------------------- moon
  void _moon(_Brush b) {
    final Canvas c = b.c;
    b.circle(const Offset(50, 52), 40, const Color(0xFFE5E7EB), halo: 5);
    b.dashed(
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 52), radius: 34)),
      const Color(0xFFB7BAC4),
      2.4,
    );
    // stars
    for (final List<double> s in const <List<double>>[
      <double>[27, 37, 3.6],
      <double>[23, 50, 2.8],
      <double>[29, 63, 3.2],
    ]) {
      b.path(
        _star(Offset(s[0], s[1]), s[2], s[2] * 0.42),
        b.tone(const Color(0xFF4FD4C4), accent: true),
      );
    }
    // sleepy bird body
    b.oval(
      Rect.fromCenter(center: const Offset(52, 61), width: 42, height: 28),
      const Color(0xFFF1F2F4),
      halo: 3.2,
    );
    b.circle(const Offset(60, 45), 13, const Color(0xFFF1F2F4), halo: 3.2);
    b.oval(
      Rect.fromCenter(center: const Offset(45, 60), width: 25, height: 17),
      const Color(0xFFCFD2D9),
    );
    b.stroke(
      Path()
        ..moveTo(38, 57)
        ..quadraticBezierTo(44, 62, 50, 57),
      const Color(0xFFA3A6AF),
      1.8,
    );
    b.stroke(
      Path()
        ..moveTo(56, 46)
        ..quadraticBezierTo(60, 50, 64, 46),
      const Color(0xFF8A8D96),
      2.2,
    );
    b.path(
      Path()
        ..moveTo(70, 46)
        ..lineTo(76, 48.5)
        ..lineTo(70, 51)
        ..close(),
      const Color(0xFFB9BCC4),
    );
    c.drawArc(
      const Rect.fromLTWH(34, 44, 12, 12),
      3.3,
      0.8,
      false,
      Paint()
        ..color = const Color(0xFFB9BCC4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
  }

  // ------------------------------------------------------------------ ghost
  void _ghost(_Brush b) {
    final Canvas c = b.c;
    b.circle(const Offset(50, 52), 39, const Color(0xFFE2E4E9), halo: 5);
    b.dashed(
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 52), radius: 33)),
      b.tone(const Color(0xFF6C8FF2), accent: true),
      2.6,
    );
    // nightcap
    b.path(
      Path()
        ..moveTo(35, 42)
        ..quadraticBezierTo(43, 21, 61, 24)
        ..quadraticBezierTo(52, 30, 53, 42)
        ..close(),
      const Color(0xFFC6C9D2),
      halo: 3,
    );
    b.circle(const Offset(62.5, 23.5), 4.4, const Color(0xFFEDEEF1), halo: 2.4);
    // sleepy face
    b.rrect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 38, 40, 40),
        const Radius.circular(20),
      ),
      const Color(0xFFF2F3F5),
      halo: 3.2,
    );
    b.stroke(
      Path()
        ..moveTo(37, 55)
        ..quadraticBezierTo(41.5, 60, 46, 55)
        ..moveTo(54, 55)
        ..quadraticBezierTo(58.5, 60, 63, 55),
      const Color(0xFF8A8D96),
      2.3,
    );
    b.oval(
      Rect.fromCenter(center: const Offset(50, 63), width: 4.6, height: 3.2),
      const Color(0xFFA3A6AF),
    );
    b.stroke(
      Path()
        ..moveTo(50, 65)
        ..quadraticBezierTo(46.5, 69.5, 44, 67)
        ..moveTo(50, 65)
        ..quadraticBezierTo(53.5, 69.5, 56, 67),
      const Color(0xFF8A8D96),
      1.7,
    );
    b.circle(const Offset(32, 64), 3.2, const Color(0xFFE6B8C2));
    b.circle(const Offset(68, 64), 3.2, const Color(0xFFE6B8C2));
    // little z z
    final Paint z = Paint()
      ..color = b.tone(const Color(0xFF6C8FF2), accent: true)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(
      Path()
        ..moveTo(68, 38)
        ..lineTo(73, 38)
        ..lineTo(68, 43)
        ..lineTo(73, 43),
      z,
    );
    c.drawPath(
      Path()
        ..moveTo(74, 30)
        ..lineTo(78, 30)
        ..lineTo(74, 34)
        ..lineTo(78, 34),
      z,
    );
  }

  Path _star(Offset c, double outer, double inner) {
    final Path p = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4 - math.pi / 2;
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
}

class _Brush {
  _Brush(this.c, this.locked);

  final Canvas c;
  final bool locked;

  /// Maps a paint colour into the locked (grey) palette.
  Color tone(Color color, {bool accent = false}) {
    if (!locked) return color;
    if (accent) {
      return Color.lerp(color, const Color(0xFFC3C6CE), 0.35)!;
    }
    final double lum = color.computeLuminance();
    final double g = (0.46 + 0.48 * math.pow(lum, 0.7)).clamp(0.0, 1.0).toDouble();
    return Color.fromARGB(
      255,
      (g * 255).round(),
      (g * 255).round(),
      ((g * 1.012).clamp(0.0, 1.0) * 255).round(),
    );
  }

  void path(Path p, Color color, {double halo = 0}) {
    final Color mapped = tone(color);
    if (halo > 0) {
      c.drawPath(
        p,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = halo
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      c.drawPath(p, Paint()..color = Colors.white);
    }
    c.drawPath(p, Paint()..color = mapped);
  }

  void oval(Rect r, Color color, {double halo = 0}) =>
      path(Path()..addOval(r), color, halo: halo);

  void circle(Offset o, double radius, Color color, {double halo = 0}) =>
      oval(Rect.fromCircle(center: o, radius: radius), color, halo: halo);

  void rrect(RRect r, Color color, {double halo = 0}) =>
      path(Path()..addRRect(r), color, halo: halo);

  void stroke(Path p, Color color, double width) {
    c.drawPath(
      p,
      Paint()
        ..color = tone(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void line(Offset a, Offset b, Color color, double width, {double halo = 0}) {
    if (halo > 0) {
      c.drawLine(
        a,
        b,
        Paint()
          ..color = Colors.white
          ..strokeWidth = width + halo
          ..strokeCap = StrokeCap.round,
      );
    }
    c.drawLine(
      a,
      b,
      Paint()
        ..color = tone(color)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void dashed(
    Path path,
    Color color,
    double width, {
    double dash = 5,
    double gap = 4.2,
  }) {
    final Paint paint = Paint()
      ..color = tone(color, accent: true)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final PathMetric metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        c.drawPath(metric.extractPath(d, math.min(d + dash, metric.length)), paint);
        d += dash + gap;
      }
    }
  }

  void rotated(Offset center, double angle, void Function() draw) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);
    c.translate(-center.dx, -center.dy);
    draw();
    c.restore();
  }

  void text(String text, Offset center, double size, Color color, {double halo = 0}) {
    TextPainter build(TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    if (halo > 0) {
      final TextPainter outline = build(
        TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: FontWeight.w900,
          fontVariations: const <FontVariation>[FontVariation('wght', 900)],
          height: 1,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = halo
            ..strokeJoin = StrokeJoin.round
            ..color = Colors.white,
        ),
      );
      outline.paint(
        c,
        center - Offset(outline.width / 2, outline.height / 2),
      );
    }
    final TextPainter fill = build(
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: FontWeight.w900,
        fontVariations: const <FontVariation>[FontVariation('wght', 900)],
        height: 1,
        color: tone(color),
      ),
    );
    fill.paint(c, center - Offset(fill.width / 2, fill.height / 2));
  }
}

/// Simple badge widget for rows, cards and trays.
class BadgeView extends StatelessWidget {
  const BadgeView({
    super.key,
    required this.id,
    required this.size,
    this.locked = false,
    this.opacity = 1.0,
  });

  final String id;
  final double size;
  final bool locked;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: BadgePainter(id: id, locked: locked, opacity: opacity),
      ),
    );
  }
}
