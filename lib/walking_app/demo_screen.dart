import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Springs;
import 'package:flutter/physics.dart';

import 'art/badge_painter.dart';
import 'core/haptics.dart';
import 'core/motion.dart';
import 'core/springs.dart';
import 'core/theme.dart';
import 'features/badges/badge_sheet.dart';
import 'features/chat/chat_sheet.dart';
import 'features/chat/chats_page.dart';
import 'features/leaderboard/leaderboard_view.dart';
import 'features/map/map_page.dart';
import 'features/shop/shop_page.dart';
import 'state/app_state.dart';
import 'widgets/bottom_nav.dart';

/// Root widget: owns the [AppState] and lays out pages, sheets, flight and
/// toasts in one Stack (no Navigator routes for shared-element motion).
class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen>
    with SingleTickerProviderStateMixin {
  late final AppState _app;
  final GlobalKey _youSlotKey = GlobalKey();
  final GlobalKey<BadgeSheetHostState> _badgeHostKey =
      GlobalKey<BadgeSheetHostState>();

  late final AnimationController _flight;

  String? _chatFriendId;
  String? _flightBadgeId;
  Rect _flightFrom = Rect.zero;
  Rect _flightTo = Rect.zero;

  @override
  void initState() {
    super.initState();
    _app = AppState();
    _flight = AnimationController.unbounded(vsync: this, value: 1)
      ..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed && _flightBadgeId != null) {
          _landFlight();
        }
      });
  }

  @override
  void dispose() {
    _flight.dispose();
    _app.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- actions
  void _openChat(String friendId) {
    if (friendId == 'you') {
      _app.showToast('That’s you — tap a friend to chat');
      return;
    }
    _badgeHostKey.currentState?.close();
    _app.markRead(friendId);
    setState(() => _chatFriendId = friendId);
  }

  void _closeChat() {
    if (_chatFriendId == null) return;
    setState(() => _chatFriendId = null);
  }

  void _findSomeone() {
    _badgeHostKey.currentState?.close();
    _app.setTab(0);
    _app.showToast('3 friends are free right now — tap a face to say hi');
  }

  Rect? _slotRect() {
    final RenderBox? slot =
        _youSlotKey.currentContext?.findRenderObject() as RenderBox?;
    if (slot == null || !slot.hasSize) return null;
    final Offset origin = slot.localToGlobal(Offset.zero);
    return origin & slot.size;
  }

  void _onWearRequested(String badgeId, Rect source) {
    final bool remove = _app.wornBadgeId == badgeId;
    _badgeHostKey.currentState?.close();
    if (remove) {
      Haptics.tap();
      _app.wearBadge(null);
      return;
    }
    final bool reduce = reduceMotionOf(context);
    if (reduce) {
      _app.setTab(1);
      _app.wearBadge(badgeId);
      Haptics.snap();
      return;
    }
    // Bring the leaderboard forward first so the hat slot has a real rect.
    _app.setTab(1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final Rect? target = _slotRect();
      if (target == null || source == Rect.zero) {
        _app.wearBadge(badgeId);
        Haptics.snap();
        return;
      }
      setState(() {
        _flightBadgeId = badgeId;
        _flightFrom = source;
        _flightTo = target;
      });
      _flight.value = 0;
      _flight.animateWith(
        SpringSimulation(Springs.bouncy, 0, 1, 0.9),
      );
    });
  }

  void _landFlight() {
    final String? id = _flightBadgeId;
    if (id == null) return;
    _flightBadgeId = null;
    _app.wearBadge(id);
    Haptics.snap();
    if (mounted) setState(() {});
  }

  // --------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    return AnimatedBuilder(
      animation: _app,
      builder: (BuildContext context, Widget? _) {
        final int tab = _app.tab;
        return Scaffold(
          backgroundColor: Palette.bg,
          body: Stack(
            children: <Widget>[
              // page background gradient
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: Palette.pageGradient),
                ),
              ),
              // kept-alive pages (state survives tab switches)
              for (int i = 0; i < 4; i++)
                Positioned.fill(
                  child: Offstage(
                    offstage: tab != i,
                    child: TickerMode(
                      enabled: tab == i,
                      child: IgnorePointer(
                        ignoring: tab != i,
                        child: _pageFor(i),
                      ),
                    ),
                  ),
                ),
              // floating bottom nav
              Positioned(
                left: 24,
                right: 24,
                bottom: safeBottom + kNavBottomGap,
                child: BottomNav(
                  selected: tab,
                  unreadChats: _app.totalUnread,
                  onSelect: (int index) {
                    if (index == 2 || index == 1 || index == 3) {
                      _badgeHostKey.currentState?.close();
                    }
                    _app.setTab(index);
                  },
                ),
              ),
              // badge tray ↔ floating badge sheet: lives on the Leaderboard
              // tab only, like the reference (other tabs use the full height).
              Positioned.fill(
                child: Offstage(
                  offstage: tab != 1,
                  child: BadgeSheetHost(
                    key: _badgeHostKey,
                    app: _app,
                    onWear: _onWearRequested,
                    onFindSomeone: _findSomeone,
                  ),
                ),
              ),
              // chat overlay
              Positioned.fill(
                child: ChatOverlay(
                  app: _app,
                  friendId: _chatFriendId,
                  onClose: _closeChat,
                  youSlotKey: _youSlotKey,
                ),
              ),
              // badge flight to You's hat
              if (_flightBadgeId != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _BadgeFlight(
                      badgeId: _flightBadgeId!,
                      from: _flightFrom,
                      to: _flightTo,
                      progress: _flight,
                    ),
                  ),
                ),
              // toast
              Positioned(
                left: 24,
                right: 24,
                // Clear of both the nav pill and the page hint above it.
                bottom: safeBottom + kNavBottomGap + kNavHeight + 54,
                child: IgnorePointer(
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder:
                          (Widget child, Animation<double> a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.35),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          ),
                      child: _app.toast == null
                          ? const SizedBox(key: ValueKey<String>('no-toast'))
                          : Container(
                              key: ValueKey<String>('toast-${_app.toast}'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: Palette.ink,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: const Color(0xFF14151C).withValues(
                                      alpha: 0.22,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Text(
                                _app.toast!,
                                textAlign: TextAlign.center,
                                style: appText(
                                  14.5,
                                  700,
                                  color: Colors.white,
                                  height: 1.25,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pageFor(int index) {
    switch (index) {
      case 0:
        return MapPage(
          app: _app,
          onOpenChat: _openChat,
          youSlotKey: null,
        );
      case 1:
        return LeaderboardView(
          app: _app,
          onOpenChat: _openChat,
          youSlotKey: _youSlotKey,
        );
      case 2:
        return ChatsPage(app: _app, onOpenChat: _openChat);
      default:
        return ShopPage(app: _app);
    }
  }
}

/// Spring-driven flight of a focused badge from the sheet to You's hat.
class _BadgeFlight extends StatelessWidget {
  const _BadgeFlight({
    required this.badgeId,
    required this.from,
    required this.to,
    required this.progress,
  });

  final String badgeId;
  final Rect from;
  final Rect to;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (BuildContext context, Widget? child) {
        final double rawT = progress.value;
        final double t = rawT.clamp(0.0, 1.0);
        // arc: lift the badge up as it travels across the screen
        final Offset start = from.center;
        final Offset end = to.center;
        final Offset pos = Offset.lerp(start, end, t)! +
            Offset(0, -math.sin(math.pi * t) * 92);
        final double startSize = from.width * 1.14;
        final double endSize = to.width * 1.14;
        final double size = startSize + (endSize - startSize) * t;
        final double scale = (size / 100).clamp(0.05, 3.0);
        final double angle = math.sin(math.pi * t) * -0.55 + (rawT - 1) * 0.12;
        return Stack(
          children: <Widget>[
            Positioned(
              left: pos.dx - 50 * scale,
              top: pos.dy - 50 * scale,
              child: Transform.rotate(
                angle: angle,
                child: Transform.scale(
                  scale: scale,
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
      child: SizedBox(
        width: 100,
        height: 100,
        child: BadgeView(id: badgeId, size: 100),
      ),
    );
  }
}
