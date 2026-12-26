import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../art/avatar_painter.dart';
import '../../art/map_painter.dart';
import '../../core/haptics.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

class MapPage extends StatefulWidget {
  const MapPage({
    super.key,
    required this.app,
    required this.onOpenChat,
    required this.youSlotKey,
  });

  final AppState app;
  final ValueChanged<String> onOpenChat;
  final GlobalKey? youSlotKey;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;
  bool _reduce = false;
  bool _free = true;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    if (_reduce) {
      if (_bob.isAnimating) _bob.stop();
    } else if (!_bob.isAnimating) {
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double w = size.width;
    final double h = size.height;

    return Stack(
      children: <Widget>[
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: MapBackgroundPainter()),
          ),
        ),
        // markers with soft idle bobbing
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _bob,
            builder: (BuildContext context, Widget? _) {
              final double t = _bob.value;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (int i = 0; i < kMapSpots.length; i++)
                    _buildSpot(context, kMapSpots[i], i, t, w, h),
                ],
              );
            },
          ),
        ),
        // "I'm free" pill
        Positioned(
          left: 14,
          top: safeTop + 12,
          child: PressableScale(
            key: const ValueKey<String>('map-free-pill'),
            scale: 0.95,
            semanticLabel: "I'm free status",
            onTap: () {
              Haptics.tap();
              setState(() => _free = !_free);
              widget.app.showToast(
                _free
                    ? "You're free — friends can see your pin"
                    : "Just looking — your pin stays soft",
              );
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.only(left: 18, right: 5),
              decoration: BoxDecoration(
                color: _free ? Palette.lime : Palette.field,
                borderRadius: BorderRadius.circular(24),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.13),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    _free ? "I'm free" : 'Just looking',
                    style: appText(17, 800, height: 1.1, letterSpacing: -0.2),
                  ),
                  const SizedBox(width: 9),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Palette.limeDeep, width: 2),
                    ),
                    child: ClipOval(
                      child: Container(
                        color: const Color(0xFFEAF6D6),
                        alignment: Alignment.bottomCenter,
                        child: OverflowBox(
                          maxHeight: 44,
                          alignment: Alignment.bottomCenter,
                          child: AvatarView(spec: youAvatar, width: 40),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // compass
        Positioned(
          right: 16,
          top: safeTop + 14,
          child: PressableScale(
            key: const ValueKey<String>('map-compass'),
            scale: 0.9,
            semanticLabel: 'Recentre map',
            onTap: () {
              Haptics.tap();
              widget.app.showToast('Lake loop · 2.4 km around');
            },
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Transform.rotate(
                angle: 0.55,
                child: const Icon(
                  Icons.near_me_rounded,
                  size: 23,
                  color: Palette.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpot(
    BuildContext context,
    MapSpot spot,
    int index,
    double t,
    double w,
    double h,
  ) {
    final Friend friend = friendById(spot.friendId);
    final double bob = (_reduce || friend.isYou)
        ? 0.0
        : math.sin((t + index * 0.17) * math.pi * 2) * 2.6;
    final Offset center = Offset(spot.x * w, spot.y * h + bob);

    return Positioned(
      left: center.dx,
      top: center.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (spot.bubble != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _Bubble(text: spot.bubble!),
              ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Haptics.tap();
                if (friend.isYou) {
                  widget.app.showToast('That’s you — out on the east side');
                } else {
                  widget.onOpenChat(friend.id);
                }
              },
              child: friend.isYou
                  ? _YouMarker(slotKey: widget.youSlotKey)
                  : _FriendMarker(friend: friend, badgeCount: spot.badgeCount),
            ),
            if (spot.label != null && !friend.isYou)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFF1B1D2A).withValues(alpha: 0.14),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    spot.label!,
                    style: appText(12.5, 800, height: 1.05),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FriendMarker extends StatelessWidget {
  const _FriendMarker({required this.friend, this.badgeCount});

  final Friend friend;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Container(
                  color: const Color(0xFFE3F1D8),
                  alignment: Alignment.bottomCenter,
                  child: OverflowBox(
                    maxHeight: 60,
                    alignment: Alignment.bottomCenter,
                    child: AvatarView(spec: friend.avatar, width: 54),
                  ),
                ),
              ),
            ),
          ),
          if (badgeCount != null && badgeCount! > 0)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF5A2A),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badgeCount',
                  style: appText(12, 800, color: Colors.white, height: 1.0),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _YouMarker extends StatelessWidget {
  const _YouMarker({this.slotKey});

  final GlobalKey? slotKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 4, right: 12, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: Palette.ink,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1B1D2A).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            key: slotKey,
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF6D6),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: OverflowBox(
                maxHeight: 34,
                alignment: Alignment.bottomCenter,
                child: AvatarView(spec: youAvatar, width: 31),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'You',
            style: appText(13.5, 800, color: Colors.white, height: 1.05),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(maxWidth: 190),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF1B1D2A).withValues(alpha: 0.16),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: appText(13.5, 700, height: 1.22),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -4.5),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(width: 10, height: 10, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
