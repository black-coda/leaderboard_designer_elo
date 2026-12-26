import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../../art/badge_sprites.dart';
import '../../data/models.dart';

/// Bubble radii (half of the painted badge size) per badge id.
const Map<String, double> kBadgeRadii = <String, double>{
  'snail': 43,
  'frog': 44,
  'owl': 40,
  'alien': 54,
  'dog': 50,
  'rabbit': 35,
  'cat': 37,
  'moon': 40,
  'ghost': 32,
};

/// Pure top-level layout warm-up, safe to run with `Isolate.run`.
///
/// Places [count] bubbles inside a nominal field and relaxes them so none
/// overlap at start. Returns 6 numbers per bubble: x, y, vx, vy, angle,
/// angular velocity.
List<double> computeBubbleSeeds({
  required int count,
  required double width,
  required double height,
  required double top,
  required double bottom,
  required List<double> radii,
  int seed = 0x2F6E2B1,
}) {
  int state = seed & 0x7fffffff;
  double next() {
    state = (1103515245 * state + 12345) & 0x7fffffff;
    return state / 0x7fffffff;
  }

  final List<List<double>> pts = <List<double>>[];
  for (int i = 0; i < count; i++) {
    final double r = radii[i];
    final double x = r + 8 + next() * math.max(1, width - 2 * r - 16);
    final double y = top + r + 8 + next() * math.max(1, height - top - bottom - 2 * r - 16);
    pts.add(<double>[x, y, (next() - 0.5) * 34, (next() - 0.5) * 26, (next() - 0.5) * 0.28, 0]);
  }
  for (int pass = 0; pass < 60; pass++) {
    for (int i = 0; i < count; i++) {
      for (int j = i + 1; j < count; j++) {
        final List<double> a = pts[i];
        final List<double> b = pts[j];
        double dx = b[0] - a[0];
        double dy = b[1] - a[1];
        double d = math.sqrt(dx * dx + dy * dy);
        final double minD = radii[i] + radii[j] + 10;
        if (d < 0.001) {
          dx = 1;
          dy = 0.3;
          d = 1;
        }
        if (d < minD) {
          final double push = (minD - d) * 0.5;
          dx /= d;
          dy /= d;
          a[0] -= dx * push;
          a[1] -= dy * push;
          b[0] += dx * push;
          b[1] += dy * push;
        }
      }
    }
    for (int i = 0; i < count; i++) {
      final double r = radii[i];
      final List<double> p = pts[i];
      p[0] = p[0].clamp(r + 6, math.max(r + 6, width - r - 6));
      p[1] = p[1].clamp(top + r + 6, math.max(top + r + 6, height - bottom - r - 6));
    }
  }
  final List<double> out = <double>[];
  for (final List<double> p in pts) {
    out.addAll(p);
  }
  return out;
}

class BadgeBody {
  BadgeBody({required this.id, required this.earned, required this.baseRadius});

  final String id;
  final bool earned;
  final double baseRadius;

  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  double angle = 0;
  double restAngle = 0;
  double vAng = 0;

  double r = 0;
  double vR = 0;
  double alpha = 1;
  double vAlpha = 0;

  bool hasTarget = false;
  double tx = 0;
  double ty = 0;
  double tr = 0;
  double tAngle = 0;
  double tAlpha = 1;

  bool get isRestless =>
      hasTarget ||
      vx.abs() > 0.4 ||
      vy.abs() > 0.4 ||
      vAng.abs() > 0.02 ||
      vR.abs() > 0.2 ||
      vAlpha.abs() > 0.01;
}

/// Drives all nine badge bubbles with a single Ticker.
///
/// It repaints through [ChangeNotifier] (wired into a CustomPainter's
/// `repaint`), so the screen never calls `setState` per frame.
class BadgePhysics extends ChangeNotifier {
  BadgePhysics({
    required TickerProvider vsync,
    required List<BadgeDef> badges,
    required this.reduceMotion,
  }) : bodies = <BadgeBody>[
         for (final BadgeDef b in badges)
           BadgeBody(
             id: b.id,
             earned: b.earned,
             baseRadius: kBadgeRadii[b.id] ?? 40,
           ),
       ] {
    _ticker = vsync.createTicker(_onTick);
  }

  static const double topInset = 80;
  static const double sideInset = 8;

  /// Distance kept clear at the bottom (home indicator + buttons).
  double bottomInset = 26;

  final List<BadgeBody> bodies;
  final ValueNotifier<String?> focusId = ValueNotifier<String?>(null);
  bool reduceMotion;

  /// Optional rasterised sprites (set by the host once warmed up).
  BadgeSpriteCache? sprites;

  late final Ticker _ticker;
  final Size _nominalSize = const Size(402, 744);
  Size _size = Size.zero;
  bool _initialized = false;
  Duration _last = Duration.zero;
  double _time = 0;
  int? _focusIndex;
  List<double>? _seeds;
  bool _seedsApplied = false;

  double get time => _time;
  int? get focusIndex => _focusIndex;
  bool get isFocused => _focusIndex != null;
  bool get isActive => _ticker.isActive;
  Size get size => _size;

  void setSeeds(List<double>? seeds) {
    _seeds = seeds;
  }

  /// Updates the field bounds. Call from LayoutBuilder with the full sheet box.
  void configure(Size size, {double? bottom}) {
    if (size.isEmpty) return;
    bottomInset = bottom ?? bottomInset;
    if (_size == size && _initialized) return;
    final bool first = !_initialized;
    _size = size;
    if (first) {
      _placeInitial();
      _initialized = true;
    } else {
      for (final BadgeBody b in bodies) {
        _clampBody(b);
        if (b.hasTarget) _assignFocusTargets();
      }
    }
    // Seeds are only applied once the field is close to its full size, so the
    // pre-computed layout isn't squashed into the collapsed tray.
    _applySeedsIfReady();
  }

  void _placeInitial() {
    const List<Offset> fractions = <Offset>[
      Offset(0.20, 0.14),
      Offset(0.70, 0.12),
      Offset(0.82, 0.34),
      Offset(0.48, 0.50),
      Offset(0.21, 0.47),
      Offset(0.79, 0.63),
      Offset(0.24, 0.73),
      Offset(0.57, 0.82),
      Offset(0.84, 0.88),
    ];
    final double left = sideInset;
    final double right = _size.width - sideInset;
    final double top = topInset;
    final double bottom = _size.height - bottomInset;
    for (int i = 0; i < bodies.length; i++) {
      final BadgeBody b = bodies[i];
      final Offset f = fractions[i % fractions.length];
      final double r = b.baseRadius;
      b.r = r;
      b.x = (left + r + f.dx * math.max(1, right - left - 2 * r));
      b.y = (top + r + f.dy * math.max(1, bottom - top - 2 * r - 34));
      b.vx = 16 * math.sin(i * 2.1 + 0.4);
      b.vy = 11 * math.cos(i * 1.7);
      b.restAngle = 0.16 * math.sin(i * 1.9 + 0.5);
      b.angle = b.restAngle;
      b.vAng = 0;
      b.vR = 0;
      b.vAlpha = 0;
      b.alpha = 1;
      b.hasTarget = false;
    }
  }

  void _applySeedsIfReady() {
    final List<double>? seeds = _seeds;
    if (seeds == null || _seedsApplied || _focusIndex != null) return;
    if (seeds.length < bodies.length * 6) return;
    // Wait for the sheet to be (nearly) fully open before using the warm-up
    // layout; the collapsed tray is far too short for the bubbles.
    if (_size.height < _nominalSize.height * 0.94) return;
    final double sx = _size.width / _nominalSize.width;
    final double sy = _size.height / _nominalSize.height;
    for (int i = 0; i < bodies.length; i++) {
      final BadgeBody b = bodies[i];
      final int k = i * 6;
      b.x = (seeds[k] * sx).clamp(sideInset + b.baseRadius, _size.width - sideInset - b.baseRadius);
      b.y = (seeds[k + 1] * sy).clamp(topInset + b.baseRadius, _size.height - bottomInset - b.baseRadius);
      b.vx = seeds[k + 2];
      b.vy = seeds[k + 3];
      b.restAngle = seeds[k + 4];
      b.angle = seeds[k + 4];
      b.vAng = 0;
    }
    _seedsApplied = true;
  }

  /// Called once the `Isolate.run` warm-up returns.
  void provideSeeds(List<double>? seeds, {required bool force}) {
    _seeds = seeds;
    _seedsApplied = false;
    if (_initialized && (force || _focusIndex == null)) {
      _applySeedsIfReady();
      notifyListeners();
    }
  }

  void activate(bool active) {
    if (reduceMotion) active = false;
    if (active) {
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _ticker.start();
      }
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    if (!_ticker.isActive) return;
    double dt;
    if (_last == Duration.zero) {
      dt = 1 / 60;
    } else {
      dt = (elapsed - _last).inMicroseconds / 1e6;
    }
    _last = elapsed;
    dt = dt.clamp(0.001, 0.02);
    _time += dt;
    if (_focusIndex != null) {
      _stepFocus(dt);
    } else {
      _stepFloat(dt);
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ float physics
  void _stepFloat(double dt) {
    final double left = sideInset;
    final double right = _size.width - sideInset;
    final double top = topInset;
    final double bottom = _size.height - bottomInset;
    final double damp = math.exp(-0.30 * dt);

    for (int i = 0; i < bodies.length; i++) {
      final BadgeBody b = bodies[i];
      // gentle wandering so the field never looks frozen
      b.vx += 7.5 * math.sin(_time * 0.65 + i * 1.9) * dt;
      b.vy += 9.0 * math.cos(_time * 0.52 + i * 2.3) * dt;
      b.vx *= damp;
      b.vy *= damp;
      final double speed = math.sqrt(b.vx * b.vx + b.vy * b.vy);
      if (speed > 34) {
        b.vx *= 34 / speed;
        b.vy *= 34 / speed;
      }
      b.x += b.vx * dt;
      b.y += b.vy * dt;

      // soft rotational spring back to rest angle
      b.vAng += (-6.0 * (b.angle - b.restAngle) - 1.8 * b.vAng) * dt;
      b.angle += b.vAng * dt;

      // radius eases back to its float size
      b.r += (b.baseRadius - b.r) * math.min(1, dt * 9);
      b.vR = 0;
      // fade back in
      b.alpha += (1 - b.alpha) * math.min(1, dt * 9);
      b.vAlpha = 0;
      b.hasTarget = false;

      _wallBounce(b, left, right, top, bottom);
    }

    // pairwise circle collisions
    for (int i = 0; i < bodies.length; i++) {
      for (int j = i + 1; j < bodies.length; j++) {
        final BadgeBody a = bodies[i];
        final BadgeBody b = bodies[j];
        double dx = b.x - a.x;
        double dy = b.y - a.y;
        double dist = math.sqrt(dx * dx + dy * dy);
        final double minDist = a.r + b.r;
        if (dist >= minDist) continue;
        if (dist < 0.001) {
          dx = 1;
          dy = 0.2;
          dist = 1;
        }
        final double nx = dx / dist;
        final double ny = dy / dist;
        final double overlap = minDist - dist;
        a.x -= nx * overlap * 0.5;
        a.y -= ny * overlap * 0.5;
        b.x += nx * overlap * 0.5;
        b.y += ny * overlap * 0.5;
        final double rvx = b.vx - a.vx;
        final double rvy = b.vy - a.vy;
        final double vn = rvx * nx + rvy * ny;
        if (vn < 0) {
          const double restitution = 0.88;
          final double impulse = -(1 + restitution) * vn * 0.5;
          a.vx -= impulse * nx;
          a.vy -= impulse * ny;
          b.vx += impulse * nx;
          b.vy += impulse * ny;
          final double tangentKick = (rvx * -ny + rvy * nx) * 0.0006;
          a.vAng += tangentKick;
          b.vAng -= tangentKick;
        }
        _wallBounce(a, left, right, top, bottom);
        _wallBounce(b, left, right, top, bottom);
      }
    }
  }

  void _wallBounce(BadgeBody b, double left, double right, double top, double bottom) {
    if (b.x - b.r < left) {
      b.x = left + b.r;
      b.vx = b.vx.abs() * 0.86;
    } else if (b.x + b.r > right) {
      b.x = right - b.r;
      b.vx = -b.vx.abs() * 0.86;
    }
    if (b.y - b.r < top) {
      b.y = top + b.r;
      b.vy = b.vy.abs() * 0.86;
    } else if (b.y + b.r > bottom) {
      b.y = bottom - b.r;
      b.vy = -b.vy.abs() * 0.86;
    }
  }

  // ------------------------------------------------------------ focus springs
  void _stepFocus(double dt) {
    const double k = 190;
    const double c = 14;
    const double kR = 170;
    const double cR = 16;
    const double kA = 130;
    const double cA = 22;

    for (final BadgeBody b in bodies) {
      b.vx += (-k * (b.x - b.tx) - c * b.vx) * dt;
      b.x += b.vx * dt;
      b.vy += (-k * (b.y - b.ty) - c * b.vy) * dt;
      b.y += b.vy * dt;

      b.vR += (-kR * (b.r - b.tr) - cR * b.vR) * dt;
      b.r = math.max(2.0, b.r + b.vR * dt);

      b.vAlpha += (-kA * (b.alpha - b.tAlpha) - cA * b.vAlpha) * dt;
      final double nextAlpha = b.alpha + b.vAlpha * dt;
      if (nextAlpha <= 0) {
        b.alpha = 0;
        b.vAlpha = 0;
      } else if (nextAlpha >= 1) {
        b.alpha = 1;
        b.vAlpha = 0;
      } else {
        b.alpha = nextAlpha;
      }

      b.vAng += (-k * (b.angle - b.tAngle) - c * b.vAng) * dt;
      b.angle += b.vAng * dt;
    }
  }

  void _assignFocusTargets() {
    final int? f = _focusIndex;
    if (f == null || _size.isEmpty) return;
    final int n = bodies.length;
    final double cx = _size.width / 2;
    final double cy = math.min(176.0, _size.height * 0.25);
    final int leftIdx = (f - 1 + n) % n;
    final int rightIdx = (f + 1) % n;
    for (int i = 0; i < n; i++) {
      final BadgeBody b = bodies[i];
      b.hasTarget = true;
      if (i == f) {
        b.tx = cx;
        b.ty = cy;
        b.tr = 92;
        b.tAngle = 0;
        b.tAlpha = 1;
      } else if (i == leftIdx) {
        b.tx = cx - 116;
        b.ty = cy + 58;
        b.tr = 50;
        b.tAngle = -0.20;
        b.tAlpha = 1;
      } else if (i == rightIdx) {
        b.tx = cx + 116;
        b.ty = cy + 58;
        b.tr = 50;
        b.tAngle = 0.20;
        b.tAlpha = 1;
      } else {
        b.tx = b.x < cx ? sideInset + 14 : _size.width - sideInset - 14;
        b.ty = _size.height - 70;
        b.tr = 26;
        b.tAngle = b.x < cx ? -0.5 : 0.5;
        b.tAlpha = 0;
      }
    }
  }

  void _clampBody(BadgeBody b) {
    b.x = b.x.clamp(sideInset + b.r, math.max(sideInset + b.r, _size.width - sideInset - b.r));
    b.y = b.y.clamp(topInset + b.r, math.max(topInset + b.r, _size.height - bottomInset - b.r));
  }

  // -------------------------------------------------------------- interaction
  void enterFocus(int index) {
    if (index < 0 || index >= bodies.length) return;
    _focusIndex = index;
    focusId.value = bodies[index].id;
    if (reduceMotion) {
      _assignFocusTargets();
      for (final BadgeBody b in bodies) {
        b.x = b.tx;
        b.y = b.ty;
        b.r = b.tr;
        b.angle = b.tAngle;
        b.alpha = b.tAlpha;
        b.vx = b.vy = b.vR = b.vAlpha = b.vAng = 0;
      }
      notifyListeners();
      return;
    }
    _assignFocusTargets();
    _ensureTicking();
  }

  void exitFocus() {
    if (_focusIndex == null) return;
    _focusIndex = null;
    focusId.value = null;
    for (int i = 0; i < bodies.length; i++) {
      final BadgeBody b = bodies[i];
      b.hasTarget = false;
      if (reduceMotion) {
        b.r = b.baseRadius;
        b.angle = b.restAngle;
        b.alpha = 1;
        b.vx = b.vy = b.vR = b.vAlpha = b.vAng = 0;
        _clampBody(b);
      } else {
        if (b.y > _size.height - bottomInset - b.baseRadius - 4) {
          b.vy = -26 - (i % 3) * 5.0;
        } else if (b.vx.abs() + b.vy.abs() < 12) {
          b.vx += 10 * math.sin(i * 2.3);
          b.vy += 8 * math.cos(i * 1.7);
        }
      }
    }
    if (reduceMotion) {
      notifyListeners();
    } else {
      _ensureTicking();
    }
  }

  /// Handles a tap in sheet-local coordinates.
  void handleTap(Offset local) {
    if (_focusIndex != null) {
      final int f = _focusIndex!;
      final BadgeBody focused = bodies[f];
      if ((local - Offset(focused.x, focused.y)).distance <= focused.r + 6) {
        exitFocus();
        return;
      }
      final int n = bodies.length;
      for (final int i in <int>[(f - 1 + n) % n, (f + 1) % n]) {
        final BadgeBody b = bodies[i];
        if (b.tAlpha > 0.5 && (local - Offset(b.x, b.y)).distance <= b.r + 8) {
          enterFocus(i);
          return;
        }
      }
      return;
    }
    for (int i = bodies.length - 1; i >= 0; i--) {
      final BadgeBody b = bodies[i];
      if ((local - Offset(b.x, b.y)).distance <= b.r) {
        enterFocus(i);
        return;
      }
    }
  }

  void _ensureTicking() {
    if (reduceMotion) return;
    activate(true);
  }

  /// Blink / pulse opacity for earned badges in the floating field.
  double opacityOf(int index) {
    final BadgeBody b = bodies[index];
    double a = b.alpha;
    if (reduceMotion || _focusIndex != null) return a;
    if (b.earned) {
      final double pulse = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(_time * 2.1 + index * 1.2));
      final double phase = ((_time + index * 0.9) % 3.2) / 3.2;
      double blink = 1;
      if (phase < 0.055) {
        final double u = phase / 0.055;
        blink = 0.42 + 0.58 * u;
      } else if (phase < 0.11) {
        final double u = (phase - 0.055) / 0.055;
        blink = 1 - 0.58 * u;
      }
      a *= pulse * blink;
    }
    return a.clamp(0.0, 1.0);
  }

  /// Soft glow strength behind earned badges (0 when locked / reduced motion).
  double glowOf(int index) {
    final BadgeBody b = bodies[index];
    if (!b.earned || reduceMotion) return 0;
    return 0.5 + 0.5 * math.sin(_time * 2.1 + index * 1.2);
  }

  @override
  void dispose() {
    _ticker.dispose();
    focusId.dispose();
    super.dispose();
  }
}
