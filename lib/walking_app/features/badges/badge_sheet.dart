import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' hide Springs;

import '../../art/avatar_painter.dart';
import '../../art/badge_painter.dart';
import '../../core/haptics.dart';
import '../../core/motion.dart';
import '../../core/springs.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'badge_physics.dart';

/// Height of the full sheet header.
const double kSheetHeaderH = 78;

class BadgeSheetHost extends StatefulWidget {
  const BadgeSheetHost({
    super.key,
    required this.app,
    required this.onWear,
    required this.onFindSomeone,
  });

  final AppState app;

  /// Called with the badge id and its current global rect when "Wear it" or
  /// "Take it off" is pressed. The demo screen runs the flight + haptic.
  final void Function(String badgeId, Rect sourceRect) onWear;
  final VoidCallback onFindSomeone;

  @override
  State<BadgeSheetHost> createState() => BadgeSheetHostState();
}

class BadgeSheetHostState extends State<BadgeSheetHost>
    with TickerProviderStateMixin {
  late final AnimationController _extent;
  late final BadgePhysics _physics;
  double _travelPx = 500;
  double _sheetTop = 0;
  int _reshuffles = 0;

  @override
  void initState() {
    super.initState();
    _extent = AnimationController.unbounded(vsync: this, value: 0)
      ..addListener(_onExtent);
    _physics = BadgePhysics(
      vsync: this,
      badges: kBadges,
      reduceMotion: false,
    );
    widget.app.addListener(_onAppChanged);
  }

  void _onAppChanged() {
    if (!mounted) return;
    if (widget.app.bubbleSeeds != null && widget.app.bubbleSeeds!.isNotEmpty) {
      _physics.provideSeeds(widget.app.bubbleSeeds, force: false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = reduceMotionOf(context);
    _physics.reduceMotion = reduce;
    if (reduce) {
      _physics.activate(false);
      final double target = _extent.value >= 0.5 ? 1 : 0;
      if (_extent.value != target) _extent.value = target;
    }
  }

  @override
  void dispose() {
    widget.app.removeListener(_onAppChanged);
    _extent.removeListener(_onExtent);
    _extent.dispose();
    _physics.dispose();
    super.dispose();
  }

  void _onExtent() {
    final double e = _extent.value;
    final bool shouldRun = e > 0.03 && !_physics.reduceMotion;
    if (shouldRun != _physics.isActive && (e > 0.03 || !_extent.isAnimating)) {
      if (shouldRun) {
        _physics.activate(true);
      } else if (e <= 0.02) {
        _physics.activate(false);
      }
    }
    // Drop the focus only once the sheet has actually settled back into the
    // tray; while it is still springing open at e≈0 the focused badge must
    // stay selected.
    if (e <= 0.015 && !_extent.isAnimating && _physics.isFocused) {
      _physics.exitFocus();
    }
  }

  bool get isOpen => _extent.value > 0.5;

  void open() => _animateTo(1);

  void close() => _animateTo(0);

  void focusBadge(String id) {
    final int idx = _physics.bodies.indexWhere((BadgeBody b) => b.id == id);
    if (idx < 0) return;
    open();
    _physics.enterFocus(idx);
  }

  void _animateTo(double target, {double velocityPx = 0}) {
    if (_physics.reduceMotion) {
      _extent.value = target;
      _onExtent();
      return;
    }
    retargetSpring(
      _extent,
      target,
      Springs.sheet,
      extraVelocity: velocityPx / math.max(1, _travelPx),
    );
  }

  void _handleDragStart(DragStartDetails d) {
    _extent.stop();
    _physics.activate(true);
  }

  void _handleDragUpdate(DragUpdateDetails d) {
    final double next = _extent.value - (d.primaryDelta ?? 0) / _travelPx;
    _extent.value = next.clamp(0.0, 1.0);
  }

  void _handleDragEnd(DragEndDetails d) {
    final double v = -d.primaryVelocity!; // negative = up
    final double target;
    if (v > 320) {
      target = 1;
    } else if (v < -320) {
      target = 0;
    } else {
      target = _extent.value > 0.45 ? 1 : 0;
    }
    _animateTo(target, velocityPx: v);
  }

  Rect? focusedBadgeGlobalRect() {
    final int? f = _physics.focusIndex;
    if (f == null) return null;
    final BadgeBody b = _physics.bodies[f];
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final Offset origin = box.localToGlobal(Offset.zero);
    final double r = b.r + 4;
    return Rect.fromCircle(
      center: origin + Offset(b.x, _sheetTop + b.y),
      radius: r,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenH = MediaQuery.sizeOf(context).height;
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool reduce = reduceMotionOf(context);
    final double collapsedTop = _collapsedTop(context);
    final double fullTop = safeTop + 71;
    _travelPx = math.max(1, collapsedTop - fullTop);
    const double bottomBlockExtra = 14 + 54 + 12 + 54 + 14;
    final double bottomBlock = safeBottom + bottomBlockExtra;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_extent, _physics]),
      builder: (BuildContext context, Widget? _) {
        final double e = _extent.value.clamp(0.0, 1.0);
        final double top = collapsedTop + (fullTop - collapsedTop) * e;
        _sheetTop = top;
        final double fullH = screenH - top;
        // Collapsed, the surface is only the tray so the nav pill below stays
        // uncovered (and tappable); it grows to the full screen as it opens.
        final double sheetH = _traySurfaceH + (fullH - _traySurfaceH) * e;
        final double scrimAlpha = (e * 0.42).clamp(0.0, 1.0);
        final double trayAlpha = 1 - ((e - 0.26) / 0.30).clamp(0.0, 1.0);
        final double sheetAlpha = ((e - 0.46) / 0.32).clamp(0.0, 1.0);
        final double radius = 30;
        return Stack(
          children: <Widget>[
            // scrim + blur
            Positioned.fill(
              child: IgnorePointer(
                ignoring: e < 0.04,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Haptics.tap();
                    close();
                  },
                  child: reduce || e < 0.02
                      ? Container(
                          color: const Color(0xFF1A1B22).withValues(
                            alpha: scrimAlpha,
                          ),
                        )
                      : BackdropFilter(
                          // Frosted, like the clip: the leaderboard melts
                          // into soft shapes behind the sheet. Tied to the
                          // sheet extent so it costs nothing when closed.
                          filter: ui.ImageFilter.blur(
                            sigmaX: 11 * e,
                            sigmaY: 11 * e,
                            tileMode: TileMode.mirror,
                          ),
                          child: Container(
                            color: const Color(0xFF1A1B22).withValues(
                              alpha: scrimAlpha,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: sheetH,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(radius),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(radius),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFF14151C).withValues(
                          alpha: 0.10 * e + 0.03,
                        ),
                        blurRadius: 28,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints c) {
                      _physics.reduceMotion = reduce;
                      _physics.sprites = widget.app.sprites;
                      _physics.configure(
                        Size(c.maxWidth, c.maxHeight),
                        bottom: bottomBlock,
                      );
                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: <Widget>[
                          if (sheetAlpha > 0.001)
                            Positioned.fill(
                              child: IgnorePointer(
                                ignoring: sheetAlpha < 0.5,
                                child: Opacity(
                                  opacity: sheetAlpha,
                                  child: _buildFullSheet(
                                    context: context,
                                    safeBottom: safeBottom,
                                    bottomBlock: bottomBlock,
                                    reduce: reduce,
                                  ),
                                ),
                              ),
                            ),
                          if (trayAlpha > 0.001)
                            Positioned.fill(
                              child: IgnorePointer(
                                ignoring: trayAlpha < 0.5,
                                child: Opacity(
                                  opacity: trayAlpha,
                                  child: _buildTray(context, safeBottom),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static const double _traySurfaceH = 134;

  double _collapsedTop(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    const double navH = 62;
    const double navGap = 12;
    const double bottomGap = 4;
    return size.height -
        safeBottom -
        bottomGap -
        navH -
        navGap -
        _traySurfaceH;
  }

  // -------------------------------------------------------------- tray layer
  Widget _buildTray(BuildContext context, double safeBottom) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onTap: () {
        Haptics.tap();
        open();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 9),
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD5D7E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  'Badges',
                  key: const ValueKey<String>('tray-badges-heading'),
                  style: appText(20, 800, height: 1.0),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 1),
                  child: Text(
                    '${widget.app.earnedCount} of ${kBadges.length}',
                    style: appText(14, 600, color: Palette.inkSoft, height: 1.1),
                  ),
                ),
                const Spacer(),
                Text(
                  'Drag up',
                  style: appText(12.5, 700, color: Palette.inkFaint, height: 1.1),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 20,
                  color: Palette.inkFaint,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < kBadges.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: PressableScale(
                        key: ValueKey<String>('tray-badge-${kBadges[i].id}'),
                        scale: 0.92,
                        onTap: () {
                          Haptics.tap();
                          _physics.enterFocus(i);
                          open();
                        },
                        semanticLabel: kBadges[i].name,
                        child: SizedBox(
                          width: 62,
                          height: 62,
                          child: FittedBox(
                            child: BadgeView(
                              id: kBadges[i].id,
                              size: 62,
                              locked: !kBadges[i].earned,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: safeBottom > 0 ? 2 : 8),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- full sheet
  Widget _buildFullSheet({
    required BuildContext context,
    required double safeBottom,
    required double bottomBlock,
    required bool reduce,
  }) {
    return Stack(
      children: <Widget>[
        // bubble field: painted by physics notifier, no setState per frame
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BubbleFieldPainter(physics: _physics),
            ),
          ),
        ),
        // gesture surface for bubbles
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (TapUpDetails d) {
              _physics.handleTap(d.localPosition);
              Haptics.tap();
            },
          ),
        ),
        // drag surface at the top of the sheet (header area)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: kSheetHeaderH,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragStart: _handleDragStart,
            onVerticalDragUpdate: _handleDragUpdate,
            onVerticalDragEnd: _handleDragEnd,
            onTap: () {
              Haptics.tap();
              close();
            },
          ),
        ),
        _buildHeader(context),
        // focus text
        Positioned(
          left: 24,
          right: 24,
          bottom: bottomBlock + 2,
          child: ValueListenableBuilder<String?>(
            valueListenable: _physics.focusId,
            builder: (BuildContext context, String? id, Widget? _) {
              return AnimatedSwitcher(
                duration: reduce
                    ? kReducedMotionFade
                    : const Duration(milliseconds: 240),
                transitionBuilder: (Widget child, Animation<double> a) =>
                    FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
                        child: child,
                      ),
                    ),
                child: id == null
                    ? const SizedBox(key: ValueKey<String>('no-focus'), height: 4)
                    : _FocusText(key: ValueKey<String>(id), badgeId: id),
              );
            },
          ),
        ),
        // buttons
        Positioned(
          left: 22,
          right: 22,
          bottom: safeBottom + 14,
          child: ValueListenableBuilder<String?>(
            valueListenable: _physics.focusId,
            builder: (BuildContext context, String? id, Widget? _) {
              if (id == null) return const SizedBox(height: 120);
              final BadgeDef badge = badgeById(id);
              final bool worn = widget.app.wornBadgeId == id;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (badge.earned)
                    PillButton(
                      key: const ValueKey<String>('badge-primary'),
                      label: worn ? 'Take it off' : 'Wear it',
                      leading: HatGlyph(
                        color: worn ? Colors.white : Colors.white,
                        size: 20,
                      ),
                      onTap: () {
                        Haptics.snap();
                        final Rect? rect = focusedBadgeGlobalRect();
                        widget.onWear(id, rect ?? Rect.zero);
                      },
                    )
                  else
                    PillButton(
                      key: const ValueKey<String>('badge-primary'),
                      label: 'Find someone',
                      leading: const Icon(Icons.location_on_rounded),
                      onTap: () {
                        Haptics.tap();
                        widget.onFindSomeone();
                      },
                    ),
                  const SizedBox(height: 12),
                  PillButton(
                    label: badge.earned ? 'Show a friend' : 'How far',
                    primary: false,
                    muted: true,
                    leading: badge.earned
                        ? const PersonStarGlyph(color: Palette.ink, size: 21)
                        : const Icon(Icons.timelapse_rounded),
                    onTap: () {
                      Haptics.tap();
                      widget.app.showToast(
                        badge.earned
                            ? '${badge.name} shared with your friends'
                            : '${badge.dateLabel} on ${badge.name}',
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: kSheetHeaderH,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          const Positioned(
            top: 9,
            left: 0,
            right: 0,
            child: Center(
              child: _HandleBar(),
            ),
          ),
          Positioned(
            left: 16,
            top: -24,
            child: _PeekAvatar(wornBadgeId: widget.app.wornBadgeId),
          ),
          Positioned(
            left: 100,
            top: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('Badges', style: appText(22, 800, height: 1.0)),
                const SizedBox(height: 3),
                Text(
                  '${widget.app.earnedCount} of ${kBadges.length}',
                  style: appText(13.5, 600, color: Palette.inkSoft, height: 1.05),
                ),
              ],
            ),
          ),
          Positioned(
            right: 60,
            top: 19,
            child: PressableScale(
              key: const ValueKey<String>('badge-layout-toggle'),
              onTap: () {
                Haptics.tap();
                reshuffleBubbles();
              },
              semanticLabel: 'Shuffle badges',
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.field,
                  shape: BoxShape.circle,
                ),
                child: const _ClusterDotsIcon(),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 19,
            child: PressableScale(
              key: const ValueKey<String>('badge-close'),
              onTap: () {
                Haptics.tap();
                close();
              },
              semanticLabel: 'Close badges',
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.field,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 26,
                  color: Palette.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Re-seeds the floating bubbles (layout toggle).
  void reshuffleBubbles() {
    if (_physics.isFocused) {
      _physics.exitFocus();
      return;
    }
    _reshuffles++;
    final List<double> seeds = computeBubbleSeeds(
      seed: 0x2F6E2B1 + _reshuffles * 7919,
      count: kBadges.length,
      width: 402,
      height: 744,
      top: 80,
      bottom: 182,
      radii: <double>[
        for (final BadgeDef b in kBadges) kBadgeRadii[b.id] ?? 40,
      ],
    );
    _physics.provideSeeds(seeds, force: true);
    _physics.activate(true);
  }
}

class _HandleBar extends StatelessWidget {
  const _HandleBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0xFFD5D7E0),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _PeekAvatar extends StatelessWidget {
  const _PeekAvatar({this.wornBadgeId});

  final String? wornBadgeId;

  @override
  Widget build(BuildContext context) {
    const double w = 86;
    final double h = w * 0.92;
    final double badgeSize = w * 0.36;
    return SizedBox(
      width: w + 6,
      height: h + 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 3,
            top: 3,
            child: AvatarView(spec: youAvatar, width: w),
          ),
          if (wornBadgeId != null && wornBadgeId!.isNotEmpty)
            Positioned(
              left: 3 + w * 0.70 - badgeSize / 2,
              top: 3 + h * 0.21 - badgeSize / 2,
              child: BadgeView(id: wornBadgeId!, size: badgeSize),
            ),
        ],
      ),
    );
  }
}

class _ClusterDotsIcon extends StatelessWidget {
  const _ClusterDotsIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _ClusterDotsPainter()),
    );
  }
}

class _ClusterDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final Paint dark = Paint()..color = Palette.ink;
    final Paint grey = Paint()..color = const Color(0xFFB6B9C4);
    // ring of tiny dots
    canvas.drawCircle(c + const Offset(5.5, 6.5), 4.4, grey);
    for (int i = 0; i < 7; i++) {
      final double a = -2.6 + i * 0.62;
      canvas.drawCircle(
        c + Offset(math.cos(a) * 6.6, math.sin(a) * 5.6 - 1.5),
        1.7,
        dark,
      );
    }
    canvas.drawCircle(c + const Offset(-1.5, 1.0), 1.7, dark);
    canvas.drawCircle(c + const Offset(2.6, 0.0), 1.7, dark);
    canvas.drawCircle(c + const Offset(0.3, -2.7), 1.7, dark);
  }

  @override
  bool shouldRepaint(covariant _ClusterDotsPainter oldDelegate) => false;
}

class _FocusText extends StatelessWidget {
  const _FocusText({super.key, required this.badgeId});

  final String badgeId;

  @override
  Widget build(BuildContext context) {
    final BadgeDef badge = badgeById(badgeId);
    final bool locked = !badge.earned;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          badge.name,
          textAlign: TextAlign.center,
          style: appText(
            28,
            800,
            color: locked ? const Color(0xFF7D808B) : Palette.ink,
            height: 1.08,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          badge.description,
          textAlign: TextAlign.center,
          style: appText(
            15.5,
            600,
            color: locked ? const Color(0xFF9A9DA8) : const Color(0xFF8E919C),
            height: 1.28,
          ),
        ),
        const SizedBox(height: 12),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _LockedProgress(label: badge.dateLabel),
          ),
        Text(
          badge.dateLabel,
          textAlign: TextAlign.center,
          style: appText(
            14.5,
            700,
            color: locked ? const Color(0xFF9A9DA8) : Palette.ink,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _LockedProgress extends StatelessWidget {
  const _LockedProgress({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    // deterministic small fill sampled from the label text
    final double fill = 0.12 + (label.hashCode.abs() % 7) * 0.06;
    return SizedBox(
      width: 204,
      height: 12,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: <Widget>[
          Container(
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFEDEEF3),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Container(
            width: 204 * fill.clamp(0.08, 0.6),
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFF6C6FE8),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints every badge bubble directly from [BadgePhysics].
///
/// It listens to physics as its `repaint` listenable, so repaints happen in
/// the paint phase with no widget rebuilds.
class _BubbleFieldPainter extends CustomPainter {
  _BubbleFieldPainter({required this.physics}) : super(repaint: physics);

  final BadgePhysics physics;

  @override
  void paint(Canvas canvas, Size size) {
    final List<BadgeBody> bodies = physics.bodies;
    // draw faded / background bubbles first, focused last
    final List<int> order = List<int>.generate(bodies.length, (int i) => i);
    final int? f = physics.focusIndex;
    if (f != null) {
      order
        ..remove(f)
        ..add(f);
    }
    for (final int i in order) {
      final BadgeBody b = bodies[i];
      final bool isFocusTarget = physics.isFocused && i == f;
      // While focused, the peeking neighbours fade back so the centre
      // sticker reads first.
      final double focusFade = physics.isFocused && !isFocusTarget ? 0.62 : 1.0;
      final double alpha =
          physics.opacityOf(i) * b.alpha.clamp(0.0, 1.0) * focusFade;
      if (alpha <= 0.01) continue;
      final double scale = (b.r * 2 * 1.14) / 100.0;
      canvas.save();
      canvas.translate(b.x, b.y);
      // squash / wobble while springing
      final double speed = math.sqrt(b.vx * b.vx + b.vy * b.vy);
      final double stretch = (speed * 0.0016).clamp(0.0, 0.08);
      if (stretch > 0.002) {
        final double a = math.atan2(b.vy, b.vx);
        canvas.rotate(a);
        canvas.scale(1 + stretch, 1 - stretch * 0.7);
        canvas.rotate(-a + b.angle);
      } else {
        canvas.rotate(b.angle);
      }
      canvas.scale(scale, scale);
      // soft glow behind earned badges
      final double glow = physics.glowOf(i);
      if (glow > 0.01 && alpha > 0.5) {
        canvas.drawCircle(
          Offset.zero,
          44,
          Paint()
            ..color = const Color(0xFFFFE27A).withValues(
              alpha: (0.10 + 0.14 * glow) * alpha,
            )
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
        );
      }
      // sticker drop shadow
      canvas.drawCircle(
        const Offset(0, 2.4),
        43,
        Paint()
          ..color = const Color(0xFF17181D).withValues(
            alpha: isFocusTarget ? 0.13 * alpha : 0.08 * alpha,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      final uiImage = _imageFor(b.id, locked: !b.earned);
      if (uiImage != null) {
        final Paint paint = Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..filterQuality = FilterQuality.medium;
        canvas.drawImageRect(
          uiImage,
          Rect.fromLTWH(0, 0, uiImage.width.toDouble(), uiImage.height.toDouble()),
          const Rect.fromLTWH(-50, -50, 100, 100),
          paint,
        );
      } else {
        canvas.saveLayer(
          Rect.fromCircle(center: Offset.zero, radius: 52),
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
        canvas.translate(-50, -50);
        BadgePainter(id: b.id, locked: !b.earned).paint(canvas, const Size(100, 100));
        canvas.restore();
      }
      canvas.restore();
    }
  }

  ui.Image? _imageFor(String id, {required bool locked}) {
    // Sprites are warmed up by AppState and injected via BadgePhysics.cache.
    return physics.sprites?.imageFor(id, locked: locked);
  }

  @override
  bool shouldRepaint(covariant _BubbleFieldPainter oldDelegate) =>
      oldDelegate.physics != physics;
}
