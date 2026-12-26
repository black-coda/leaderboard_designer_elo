import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart' hide Springs;

import '../../art/avatar_painter.dart';
import '../../art/badge_painter.dart';
import '../../art/shop_item_painter.dart';
import '../../core/haptics.dart';
import '../../core/motion.dart';
import '../../core/springs.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../leaderboard/leaderboard_view.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.app});

  final AppState app;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> with TickerProviderStateMixin {
  final GlobalKey _pageKey = GlobalKey();
  final GlobalKey _avatarKey = GlobalKey();
  final Map<String, GlobalKey> _itemKeys = <String, GlobalKey>{
    for (final ShopItemDef item in kShopItems) item.id: GlobalKey(),
  };

  late final AnimationController _wobble;
  late final AnimationController _reject;

  String? _dragId;
  Offset _ghostCenter = Offset.zero;
  Offset _grabOffset = Offset.zero;
  double _ghostSize = 80;

  bool get _reduce => mounted ? reduceMotionOf(context) : false;

  @override
  void initState() {
    super.initState();
    _wobble = AnimationController.unbounded(vsync: this, value: 1);
    _reject = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void dispose() {
    _wobble.dispose();
    _reject.dispose();
    super.dispose();
  }

  Offset _toPage(Offset global) {
    final RenderBox? box =
        _pageKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return global;
    return box.globalToLocal(global);
  }

  Rect? _rectInPage(GlobalKey key) {
    final RenderBox? box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final Offset topLeft = _toPage(box.localToGlobal(Offset.zero));
    return topLeft & box.size;
  }

  void _onDragStart(ShopItemDef item, Offset globalPos) {
    final RenderBox? box =
        _itemKeys[item.id]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final Offset center = _toPage(box.localToGlobal(box.size.center(Offset.zero)));
    final Offset pos = _toPage(globalPos);
    setState(() {
      _dragId = item.id;
      _ghostCenter = center;
      _grabOffset = pos - center;
      _ghostSize = box.size.width * 1.12;
    });
    Haptics.light();
  }

  void _onDragUpdate(Offset globalPos) {
    if (_dragId == null) return;
    setState(() {
      _ghostCenter = _toPage(globalPos) - _grabOffset;
    });
  }

  void _onDragEnd(ShopItemDef item) {
    if (_dragId == null) return;
    final Offset center = _ghostCenter;
    setState(() => _dragId = null);
    final Rect? avatar = _rectInPage(_avatarKey);
    if (avatar == null) return;
    // Generous face area: the whole sticker head.
    final Rect face = Rect.fromCenter(
      center: Offset(avatar.center.dx, avatar.top + avatar.height * 0.46),
      width: avatar.width * 1.08,
      height: avatar.height * 0.98,
    );
    if (face.contains(center)) {
      _tryOn(item);
    }
  }

  void _tryOn(ShopItemDef item) {
    if (item.priceKm > widget.app.kmToSpend) {
      final double short = item.priceKm - widget.app.kmToSpend;
      widget.app.showToast('${short.toStringAsFixed(1)} km short');
      if (!_reduce) {
        _reject.value = 0;
        _reject.animateWith(SpringSimulation(Springs.snappy, 0, 1, 6.0));
      }
      Haptics.light();
      return;
    }
    final bool wasWorn = widget.app.wornShopItemId == item.id;
    widget.app.toggleShopItem(item.id);
    Haptics.snap();
    if (!_reduce) {
      _wobble.value = 0.18;
      _wobble.animateWith(
        SpringSimulation(Springs.wobble, 0.18, 1.0, wasWorn ? -1.4 : 2.6),
      );
    } else {
      _wobble.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final double reserve =
        safeBottom + kNavBottomGap + kNavHeight + 14;
    final AppState app = widget.app;

    return Stack(
      key: _pageKey,
      clipBehavior: Clip.hardEdge,
      children: <Widget>[
        Positioned.fill(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: safeTop + 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Shop',
                            style: appText(
                              32,
                              800,
                              height: 1.08,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              children: <InlineSpan>[
                                TextSpan(
                                  text: app.kmToSpend.toStringAsFixed(1),
                                  style: appText(15.5, 800, height: 1.2),
                                ),
                                TextSpan(
                                  text: ' km to spend',
                                  style: appText(
                                    15.5,
                                    500,
                                    color: const Color(0xFF8B8E99),
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    PressableScale(
                      key: const ValueKey<String>('shop-header-button'),
                      onTap: () {
                        Haptics.tap();
                        app.showToast('Your stall · 11.6 km to spend');
                      },
                      semanticLabel: 'Stall info',
                      child: Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: const BoxDecoration(
                          color: Palette.field,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          size: 24,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 290,
                child: _ShopStall(
                  app: app,
                  itemKeys: _itemKeys,
                  draggingId: _dragId,
                  onItemTap: _tryOn,
                  onDragStart: _onDragStart,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                ),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: Center(
                        child: _BigAvatar(
                          avatarKey: _avatarKey,
                          wornBadgeId: app.wornBadgeId,
                          wornItemId: app.wornShopItemId,
                          wobble: _wobble,
                          reject: _reject,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 2, 24, 10),
                      child: Text(
                        'Tap or drag something onto your face',
                        textAlign: TextAlign.center,
                        style: appText(
                          14.5,
                          600,
                          color: const Color(0xFF8D909B),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: reserve),
            ],
          ),
        ),
        if (_dragId != null)
          Positioned(
            left: _ghostCenter.dx - _ghostSize / 2,
            top: _ghostCenter.dy - _ghostSize / 2,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.06,
                child: Transform.scale(
                  scale: 1.06,
                  child: ShopItemView(id: _dragId!, size: _ghostSize),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BigAvatar extends StatelessWidget {
  const _BigAvatar({
    required this.avatarKey,
    required this.wornBadgeId,
    required this.wornItemId,
    required this.wobble,
    required this.reject,
  });

  final GlobalKey avatarKey;
  final String? wornBadgeId;
  final String? wornItemId;
  final AnimationController wobble;
  final AnimationController reject;

  @override
  Widget build(BuildContext context) {
    const double w = 200;
    const double h = w * 0.92;
    final double badgeSize = w * 0.36;
    final Widget? item = wornItemId == null ? null : _wornItem(wornItemId!, w, h);
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[wobble, reject]),
      builder: (BuildContext context, Widget? child) {
        final double v = wobble.value;
        final double over = (v - 1).clamp(-0.6, 0.6);
        final double rv = reject.value.clamp(0.0, 1.2);
        final double shakePhase = rv >= 0.999
            ? 0.0
            : math.sin(rv * math.pi * 3.0) * (1 - rv.clamp(0.0, 1.0));
        final double dx = 12 * shakePhase;
        final double rot = over * 0.22 + 0.05 * shakePhase;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: rot,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(
              scaleX: 1 + over * 0.30,
              scaleY: 1 - over * 0.22,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
      child: SizedBox(
        key: avatarKey,
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              child: RepaintBoundary(
                child: AvatarView(spec: youAvatar, width: w),
              ),
            ),
            if (wornBadgeId != null && wornBadgeId!.isNotEmpty)
              Positioned(
                left: w * 0.70 - badgeSize / 2,
                top: h * 0.21 - badgeSize / 2,
                child: BadgeView(id: wornBadgeId!, size: badgeSize),
              ),
            ?item,
          ],
        ),
      ),
    );
  }

  Widget? _wornItem(String id, double w, double h) {
    switch (id) {
      case 'shades':
      case 'hearts':
      case 'stars':
        final double size =
            w * (id == 'stars' ? 0.66 : 0.60);
        return Positioned(
          left: w * 0.5 - size / 2,
          top: h * 0.60 - size / 2,
          child: ShopItemView(id: id, size: size),
        );
      case 'headphones':
        final double size = w * 1.0;
        return Positioned(
          left: (w - size) / 2,
          top: -size * 0.10,
          child: ShopItemView(id: id, size: size),
        );
      case 'bow':
        final double size = w * 0.40;
        return Positioned(
          left: w * 0.5 - size / 2,
          top: h - size * 0.60,
          child: ShopItemView(id: id, size: size),
        );
      default:
        return null;
    }
  }
}

class _ShopStall extends StatelessWidget {
  const _ShopStall({
    required this.app,
    required this.itemKeys,
    required this.draggingId,
    required this.onItemTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final AppState app;
  final Map<String, GlobalKey> itemKeys;
  final String? draggingId;
  final ValueChanged<ShopItemDef> onItemTap;
  final void Function(ShopItemDef item, Offset globalPos) onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final ValueChanged<ShopItemDef> onDragEnd;

  static const List<String> _drawOrder = <String>[
    'headphones',
    'bow',
    'shades',
    'hearts',
    'stars',
  ];

  // centre fractions (x, y), rotation and size relative to stall height
  static const Map<String, List<double>> _spec = <String, List<double>>{
    'headphones': <double>[0.50, 0.515, 0.0, 176],
    'bow': <double>[0.135, 0.80, -0.16, 64],
    'shades': <double>[0.335, 0.765, -0.14, 86],
    'hearts': <double>[0.705, 0.755, 0.03, 92],
    'stars': <double>[0.885, 0.80, 0.0, 48],
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _StallPainter()),
              ),
            ),
            // hanging items (headphones hang furthest back; the smaller
            // accessories sit in front so every item stays tappable)
            for (final String id in _drawOrder)
              if (kShopItems.where((ShopItemDef i) => i.id == id).firstOrNull
                  case final ShopItemDef item)
                _buildItem(item, w, h),
            // price tags
            ..._priceTags(w, h),
          ],
        );
      },
    );
  }

  Widget _buildItem(ShopItemDef item, double w, double h) {
    final List<double> sp = _spec[item.id] ?? const <double>[0.5, 0.8, 0, 70];
    final double size = sp[3];
    final double cx = sp[0] * w;
    final double cy = sp[1] * h;
    final bool dragging = draggingId == item.id;
    final bool worn = app.wornShopItemId == item.id;
    return Positioned(
      left: cx - size / 2,
      top: cy - size / 2,
      width: size,
      height: size,
      child: Transform.rotate(
        angle: sp[2],
        child: GestureDetector(
          key: ValueKey<String>('shop-item-${item.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onItemTap(item),
          onPanStart: (DragStartDetails d) => onDragStart(item, d.globalPosition),
          onPanUpdate: (DragUpdateDetails d) => onDragUpdate(d.globalPosition),
          onPanEnd: (DragEndDetails d) => onDragEnd(item),
          onPanCancel: () => onDragEnd(item),
          child: Opacity(
            opacity: dragging ? 0.25 : 1.0,
            child: KeyedSubtree(
              key: itemKeys[item.id],
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  ShopItemView(id: item.id, size: size),
                  if (worn)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Palette.ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _priceTags(double w, double h) {
    Widget tag(String text, double fx, double fy, double angle, double fontSize) {
      return Positioned(
        left: fx * w,
        top: fy * h,
        child: FractionalTranslation(
          translation: const Offset(-0.5, -0.5),
          child: Transform.rotate(
            angle: angle,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: fontSize * 0.42,
                vertical: fontSize * 0.16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(fontSize * 0.5),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                text,
                style: appText(fontSize, 800, height: 1.05),
              ),
            ),
          ),
        ),
      );
    }

    return <Widget>[
      tag('2 km', 0.155, 0.905, -0.18, 12.5),
      tag('3 km', 0.325, 0.905, -0.07, 19.5),
      tag('14 km', 0.50, 0.91, 0.0, 19.5),
      tag('5 km', 0.675, 0.90, 0.02, 19.5),
      tag('8 km', 0.865, 0.905, 0.16, 12.5),
    ];
  }
}

/// Painted market stall: striped awning, indigo curtain, string lights,
/// wooden posts, shelves/counter, bushes and a grass mound.
class _StallPainter extends CustomPainter {
  const _StallPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double y0 = 4;
    final double stripW = (w - 4) / 11;
    final double roofH = 8;
    final double canopyTop = y0 + roofH;
    final double canopyBodyH = 46;
    final double canopyBottom = canopyTop + canopyBodyH + stripW * 0.42;
    final double counterTop = h * 0.80;
    final double baseBottom = h - 18;

    // ---- pale sky band behind stall -------------------------------------
    // (page background shows through; nothing to draw)

    // ---- bushes peeking behind the posts --------------------------------
    void bush(Offset c, double r, Color color) {
      final Paint p = Paint()..color = color;
      canvas.drawCircle(c, r, p);
      canvas.drawCircle(c + Offset(-r * 0.8, r * 0.25), r * 0.72, p);
      canvas.drawCircle(c + Offset(r * 0.8, r * 0.3), r * 0.7, p);
      canvas.drawCircle(c + Offset(0, r * 0.55), r * 0.8, p);
    }

    bush(Offset(w * 0.05, h * 0.66), 26, const Color(0xFF4DBE62));
    bush(Offset(w * 0.96, h * 0.63), 28, const Color(0xFF43B158));
    bush(Offset(w * 0.02, h * 0.78), 18, const Color(0xFF5FCB70));
    bush(Offset(w * 0.99, h * 0.76), 18, const Color(0xFF5FCB70));

    // ---- wooden posts ----------------------------------------------------
    final double postW = 11;
    for (final double x in <double>[16, w - 16 - postW]) {
      final Rect post = Rect.fromLTWH(x, canopyTop + 10, postW, counterTop - canopyTop - 2);
      canvas.drawRect(post, Paint()..color = const Color(0xFFB5703A));
      canvas.drawRect(
        Rect.fromLTWH(x, post.top, postW * 0.34, post.height),
        Paint()..color = const Color(0xFFC98550),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + postW * 0.78, post.top, postW * 0.22, post.height),
        Paint()..color = const Color(0xFF9A5A2C),
      );
    }

    // ---- indigo curtain --------------------------------------------------
    final Rect curtain = Rect.fromLTRB(
      16 + postW,
      canopyTop + 10,
      w - 16 - postW,
      counterTop,
    );
    canvas.drawRect(curtain, Paint()..color = const Color(0xFF2C2B86));
    final int stripes = 12;
    final double sw = curtain.width / stripes;
    for (int i = 0; i < stripes; i++) {
      if (i.isEven) continue;
      canvas.drawRect(
        Rect.fromLTWH(curtain.left + i * sw, curtain.top, sw, curtain.height),
        Paint()..color = const Color(0xFF37369B),
      );
    }
    // curtain inner shadow under awning
    canvas.drawRect(
      Rect.fromLTWH(curtain.left, curtain.top, curtain.width, 16),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFF14133F).withValues(alpha: 0.45),
            const Color(0xFF14133F).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromLTWH(curtain.left, curtain.top, curtain.width, 16),
        ),
    );
    // curtain bottom scallops suggestion
    canvas.drawRect(
      Rect.fromLTWH(curtain.left, curtain.bottom - 10, curtain.width, 10),
      Paint()..color = const Color(0xFF232270),
    );

    // ---- string lights ---------------------------------------------------
    // Hung clear of the awning scallops so the bulbs read on the curtain.
    final double wireY = canopyBottom + 16;
    final Path wire = Path()
      ..moveTo(curtain.left, wireY - 4)
      ..quadraticBezierTo(w * 0.5, wireY + 16, curtain.right, wireY - 2);
    canvas.drawPath(
      wire,
      Paint()
        ..color = const Color(0xFF1E1D5E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Left of the headphones arch and two to its right (as in the clip);
    // the wire sags so the outer bulbs hang a touch lower.
    for (final double fx in const <double>[0.285, 0.71, 0.835]) {
      final double sag = fx < 0.4 ? 9 : (fx < 0.8 ? 7 : 4);
      final Offset c = Offset(w * fx, wireY + sag);
      canvas.drawCircle(
        c,
        15,
        Paint()..color = const Color(0xFFFFDF6B).withValues(alpha: 0.22),
      );
      canvas.drawCircle(c, 7.4, Paint()..color = const Color(0xFFFFD23F));
      canvas.drawCircle(
        c + const Offset(-2, -2),
        2.4,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
      canvas.drawRect(
        Rect.fromCenter(center: c + const Offset(0, -9), width: 6, height: 5),
        Paint()..color = const Color(0xFFB98A2F),
      );
    }

    // ---- shelves and boxes ----------------------------------------------
    final double shelfTop = counterTop - 58;
    // back shelf plank (left)
    void plank(double x1, double x2, double top, Color color, {double radius = 4}) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x1, top, x2 - x1, 12),
          Radius.circular(radius),
        ),
        Paint()..color = color,
      );
    }

    // left low shelf + right shelf
    plank(w * 0.08, w * 0.44, shelfTop + 38, const Color(0xFFF1BC7C));
    plank(w * 0.56, w * 0.92, shelfTop + 38, const Color(0xFFF1BC7C));
    // left box
    final RRect leftBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.145, shelfTop + 6, w * 0.20, 38),
      const Radius.circular(5),
    );
    canvas.drawRRect(leftBox, Paint()..color = const Color(0xFFE7A55B));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.145, shelfTop + 6, w * 0.20, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFF5C184),
    );
    // right box
    final RRect rightBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.60, shelfTop + 12, w * 0.23, 32),
      const Radius.circular(5),
    );
    canvas.drawRRect(rightBox, Paint()..color = const Color(0xFFE7A55B));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.60, shelfTop + 12, w * 0.23, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFF5C184),
    );
    // centre pedestal
    final RRect pedestal = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.425, shelfTop - 12, w * 0.15, 62),
      const Radius.circular(6),
    );
    canvas.drawRRect(pedestal, Paint()..color = const Color(0xFFE3A159));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.425, shelfTop - 12, w * 0.15, 11),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFF7CB92),
    );
    // plank highlights
    canvas.drawLine(
      Offset(w * 0.10, shelfTop + 41),
      Offset(w * 0.42, shelfTop + 41),
      Paint()
        ..color = const Color(0xFFFFD9A6).withValues(alpha: 0.8)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // ---- counter / base --------------------------------------------------
    final Rect base = Rect.fromLTRB(2, counterTop, w - 2, baseBottom);
    canvas.drawRect(base, Paint()..color = const Color(0xFFD98F4F));
    // panels
    for (final List<double> f in const <List<double>>[
      <double>[0.055, 0.26],
      <double>[0.30, 0.66],
      <double>[0.70, 0.945],
    ]) {
      final RRect panel = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * f[0], counterTop + 14, w * (f[1] - f[0]), baseBottom - counterTop - 22),
        const Radius.circular(5),
      );
      canvas.drawRRect(panel, Paint()..color = const Color(0xFFC67B3E));
      canvas.drawRRect(
        panel.deflate(2.2),
        Paint()
          ..color = const Color(0xFFD98F4F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    // counter top plank
    final RRect counter = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, counterTop - 12, w, 20),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      counter.shift(const Offset(0, 3)),
      Paint()..color = const Color(0xFF8E5226).withValues(alpha: 0.28),
    );
    canvas.drawRRect(counter, Paint()..color = const Color(0xFFF3BE80));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, counterTop - 12, w - 12, 5),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFD9A8),
    );

    // ---- grass mound at the bottom ---------------------------------------
    final double grassTop = baseBottom - 10;
    final Path grass = Path()
      ..moveTo(0, grassTop + 12)
      ..quadraticBezierTo(w * 0.25, grassTop - 2, w * 0.52, grassTop + 8)
      ..quadraticBezierTo(w * 0.78, grassTop + 16, w, grassTop + 2)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(grass, Paint()..color = const Color(0xFF3DB157));
    final Path grassDark = Path()
      ..moveTo(0, grassTop + 22)
      ..quadraticBezierTo(w * 0.30, grassTop + 10, w * 0.55, grassTop + 20)
      ..quadraticBezierTo(w * 0.8, grassTop + 28, w, grassTop + 14)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(grassDark, Paint()..color = const Color(0xFF2F9E4B));

    // little grass tufts on the bushes sides
    void tuft(Offset c, Color color) {
      final Paint p = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c, c + const Offset(0, -7), p);
      canvas.drawLine(c, c + const Offset(-3.4, -3.6), p);
      canvas.drawLine(c, c + const Offset(3.4, -3.6), p);
    }

    tuft(Offset(w * 0.055, h * 0.80), const Color(0xFF2F8F47));
    tuft(Offset(w * 0.955, h * 0.79), const Color(0xFF2F8F47));

    // ---- awning ----------------------------------------------------------
    const Color red = Color(0xFFF2553A);
    const Color cream = Color(0xFFFFF0DB);
    canvas.save();
    final double awningBottom = canopyBottom;
    // stripes with scalloped bottoms
    final Path clip = Path()..addRect(Rect.fromLTWH(0, y0, w, awningBottom - y0 + stripW * 0.7));
    canvas.clipPath(clip);
    for (int i = 0; i < 11; i++) {
      final double x = 2 + i * stripW;
      final Color color = i.isEven ? red : cream;
      canvas.drawRect(
        Rect.fromLTWH(x, canopyTop, stripW + 0.6, canopyBodyH + stripW * 0.4),
        Paint()..color = color,
      );
      // scallop
      canvas.drawCircle(
        Offset(x + stripW / 2, canopyTop + canopyBodyH + stripW * 0.2),
        stripW * 0.56,
        Paint()..color = color,
      );
      // inner shading on red stripes
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(x + stripW * 0.72, canopyTop, stripW * 0.28, canopyBodyH),
          Paint()..color = const Color(0xFFDD432B).withValues(alpha: 0.55),
        );
      } else {
        canvas.drawRect(
          Rect.fromLTWH(x + stripW * 0.8, canopyTop, stripW * 0.2, canopyBodyH),
          Paint()..color = const Color(0xFFF6DDBD).withValues(alpha: 0.8),
        );
      }
      // scallop inner shadow
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(x + stripW / 2, canopyTop + canopyBodyH + stripW * 0.2),
          radius: stripW * 0.56,
        ),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = (i.isEven ? const Color(0xFFC93520) : const Color(0xFFEBD3B3))
              .withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    canvas.restore();

    // awning roof bar
    final RRect roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(14, y0, w - 28, roofH + 3),
      const Radius.circular(5),
    );
    canvas.drawRRect(roof, Paint()..color = const Color(0xFFD8452C));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, y0 + 1, w - 40, 3),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFF8B6B).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _StallPainter oldDelegate) => false;
}
