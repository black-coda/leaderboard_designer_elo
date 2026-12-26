import 'dart:math' as math;

import 'package:flutter/physics.dart';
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
import '../../widgets/bottom_nav.dart';
import '../../widgets/common.dart';

/// Height of the floating badge tray collapsed in the bottom of the board.
const double kTrayHeight = 134;
/// Gap between tray and the floating nav pill.
const double kTrayNavGap = 12;
/// Height of the floating bottom nav pill.
const double kNavHeight = 62;
/// Gap below the nav pill before the home indicator area.
const double kNavBottomGap = 4;

/// Reserve at the bottom of the leaderboard page for tray + nav + indicator.
double leaderboardBottomReserve(BuildContext context) {
  final double safeBottom = MediaQuery.paddingOf(context).bottom;
  return safeBottom + kNavBottomGap + kNavHeight + kTrayNavGap + kTrayHeight + 12;
}

double leaderboardTrayTop(BuildContext context) {
  final Size size = MediaQuery.sizeOf(context);
  final double safeBottom = MediaQuery.paddingOf(context).bottom;
  return size.height - safeBottom - kNavBottomGap - kNavHeight - kTrayNavGap - kTrayHeight;
}

class LeaderboardView extends StatefulWidget {
  const LeaderboardView({
    super.key,
    required this.app,
    required this.onOpenChat,
    this.youSlotKey,
  });

  final AppState app;
  final ValueChanged<String> onOpenChat;

  /// Key attached to the badge pinned on the You avatar's hat.
  final GlobalKey? youSlotKey;

  @override
  State<LeaderboardView> createState() => _LeaderboardViewState();
}

class _LeaderboardViewState extends State<LeaderboardView> {
  @override
  Widget build(BuildContext context) {
    final double safeTop = MediaQuery.paddingOf(context).top;
    final Period period = widget.app.period;
    final String subtitle = leaderboardSubtitle(period);
    final bool reduce = reduceMotionOf(context);
    return Padding(
      padding: EdgeInsets.only(top: safeTop + 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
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
                        'Leaderboard',
                        key: const ValueKey<String>('leaderboard-title'),
                        style: appText(32, 800, height: 1.08, letterSpacing: -0.8),
                      ),
                      const SizedBox(height: 3),
                      AnimatedSwitcher(
                        duration: reduce
                            ? kReducedMotionFade
                            : const Duration(milliseconds: 220),
                        transitionBuilder: (Widget child, Animation<double> a) =>
                            FadeTransition(
                              opacity: a,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ).animate(a),
                                child: child,
                              ),
                            ),
                        child: Text(
                          subtitle,
                          key: ValueKey<String>(subtitle),
                          style: appText(14.5, 500, color: Palette.inkSoft, height: 1.15),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: HeaderCircleButton(
                    icon: Icons.bar_chart_rounded,
                    semanticLabel: 'Weekly stats',
                    onTap: () {
                      widget.app.showToast('Up 2 places since last week');
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 22, right: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _PeriodSelector(
                period: period,
                reduceMotion: reduce,
                onChanged: (Period p) {
                  widget.app.setPeriod(p);
                },
              ),
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: LeaderboardStage(
              key: const ValueKey<String>('leaderboard-stage'),
              app: widget.app,
              reduceMotion: reduce,
              youSlotKey: widget.youSlotKey,
              onOpenChat: widget.onOpenChat,
            ),
          ),
          SizedBox(height: leaderboardBottomReserve(context)),
        ],
      ),
    );
  }
}

class _PeriodSelector extends StatefulWidget {
  const _PeriodSelector({
    required this.period,
    required this.onChanged,
    required this.reduceMotion,
  });

  final Period period;
  final ValueChanged<Period> onChanged;
  final bool reduceMotion;

  @override
  State<_PeriodSelector> createState() => _PeriodSelectorState();
}

class _PeriodSelectorState extends State<_PeriodSelector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pos;
  static const double _width = 246;
  static const double _height = 38;

  @override
  void initState() {
    super.initState();
    _pos = AnimationController.unbounded(
      vsync: this,
      value: widget.period.index.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant _PeriodSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      if (widget.reduceMotion) {
        _pos.value = widget.period.index.toDouble();
      } else {
        retargetSpring(_pos, widget.period.index.toDouble(), Springs.snappy);
      }
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double seg = _width / 3;
    return Container(
      width: _width,
      height: _height,
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedBuilder(
            animation: _pos,
            builder: (BuildContext context, Widget? child) {
              final double x = 2.5 + _pos.value.clamp(-0.15, 2.15) * seg;
              return Positioned(
                left: x,
                top: 2.5,
                width: seg - 1,
                height: _height - 5,
                child: child!,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.07),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: <Widget>[
              for (final Period p in Period.values)
                Expanded(
                  child: PressableScale(
                    key: ValueKey<String>('period-${p.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (widget.period == p) return;
                      Haptics.tap();
                      widget.onChanged(p);
                    },
                    semanticLabel: '${p.label} leaderboard',
                    child: SizedBox(
                      height: _height,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: widget.reduceMotion
                              ? kReducedMotionFade
                              : const Duration(milliseconds: 160),
                          style: appText(
                            14.5,
                            widget.period == p ? 800 : 600,
                            color: widget.period == p
                                ? Palette.ink
                                : const Color(0xFF8F92A0),
                            height: 1.1,
                          ),
                          child: Text(p.label),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendSprings {
  _FriendSprings({
    required this.height,
    required this.rank,
    required this.squash,
  });

  final AnimationController height;
  final AnimationController rank;
  final AnimationController squash;
}

/// The sky + side-scrolling columns + avatars on top.
class LeaderboardStage extends StatefulWidget {
  const LeaderboardStage({
    super.key,
    required this.app,
    required this.reduceMotion,
    required this.onOpenChat,
    this.youSlotKey,
  });

  final AppState app;
  final bool reduceMotion;
  final ValueChanged<String> onOpenChat;
  final GlobalKey? youSlotKey;

  @override
  State<LeaderboardStage> createState() => _LeaderboardStageState();
}

class _LeaderboardStageState extends State<LeaderboardStage>
    with TickerProviderStateMixin {
  final Map<String, _FriendSprings> _springs = <String, _FriendSprings>{};
  final Set<String> _pendingLanding = <String>{};
  late final AnimationController _scroll;
  final Map<String, double> _lastTargets = <String, double>{};
  double _maxScroll = 0;
  bool _scrollInitialised = false;
  final double _columnGap = 10;
  final double _regularW = 92;
  final double _youW = 112;
  late Period _appliedPeriod;

  @override
  void initState() {
    super.initState();
    final Period period = widget.app.period;
    _appliedPeriod = period;
    for (final Friend f in kFriends) {
      final AnimationController height = AnimationController.unbounded(
        vsync: this,
        value: _fractionFor(f, period),
      );
      final AnimationController rank = AnimationController.unbounded(
        vsync: this,
        value: rankOf(f, period).toDouble(),
      );
      final AnimationController squash = AnimationController.unbounded(
        vsync: this,
        value: 1,
      );
      _springs[f.id] = _FriendSprings(
        height: height,
        rank: rank,
        squash: squash,
      );
      _lastTargets[f.id] = height.value;
      height.addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed &&
            _pendingLanding.remove(f.id) &&
            mounted &&
            !widget.reduceMotion) {
          _land(f.id);
        }
      });
    }
    _scroll = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void didUpdateWidget(covariant LeaderboardStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // AppState is a single mutable instance shared by every page, so compare
    // against the period this stage last animated to rather than oldWidget.
    if (_appliedPeriod != widget.app.period) {
      _appliedPeriod = widget.app.period;
      _retargetTo(widget.app.period);
    }
  }

  void _retargetTo(Period period) {
    for (final Friend f in kFriends) {
      final _FriendSprings s = _springs[f.id]!;
      final double target = _fractionFor(f, period);
      final double rankTarget = rankOf(f, period).toDouble();
      if (widget.reduceMotion) {
        s.height.value = target;
        s.rank.value = rankTarget;
        s.squash.value = 1;
        _pendingLanding.remove(f.id);
        _lastTargets[f.id] = target;
        continue;
      }
      final bool heightChanged = (target - s.height.value).abs() > 0.012;
      if (heightChanged) {
        _pendingLanding.add(f.id);
        _lastTargets[f.id] = target;
        retargetSpring(s.height, target, Springs.bouncy);
      }
      if ((rankTarget - s.rank.value).abs() > 0.001) {
        retargetSpring(s.rank, rankTarget, Springs.snappy);
      }
    }
  }

  void _land(String friendId) {
    final _FriendSprings? s = _springs[friendId];
    if (s == null) return;
    Haptics.light();
    s.squash.value = 1;
    s.squash.animateWith(
      SpringSimulation(Springs.bouncy, 0.82, 1.0, 3.4),
    );
  }

  double _fractionFor(Friend friend, Period period) {
    double minKm = double.infinity;
    double maxKm = 0;
    for (final Friend f in kFriends) {
      final double d = f.kmFor(period);
      if (d < minKm) minKm = d;
      if (d > maxKm) maxKm = d;
    }
    final double d = friend.kmFor(period);
    final double norm = maxKm == minKm ? 0.5 : (d - minKm) / (maxKm - minKm);
    return 0.50 + 0.50 * norm;
  }

  @override
  void dispose() {
    for (final _FriendSprings s in _springs.values) {
      s.height.dispose();
      s.rank.dispose();
      s.squash.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  double _columnWidth(Friend f) => f.isYou ? _youW : _regularW;

  double _columnLeft(Friend f) {
    double x = 0;
    for (final Friend other in kFriends) {
      if (other.id == f.id) return x;
      x += _columnWidth(other) + _columnGap;
    }
    return x;
  }

  double get _contentWidth {
    double w = 0;
    for (final Friend f in kFriends) {
      w += _columnWidth(f);
    }
    w += _columnGap * (kFriends.length - 1);
    return w;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        final double contentW = _contentWidth;
        _maxScroll = math.max(0, contentW - w);
        if (!_scrollInitialised && w > 0) {
          _scrollInitialised = true;
          final Friend you = friendById('you');
          final double youCentre = _columnLeft(you) + _youW / 2;
          _scroll.value = (youCentre - w * 0.52).clamp(0.0, _maxScroll);
        }
        final double maxH = (h * 0.50).clamp(120.0, 236.0);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (DragStartDetails d) {
            _scroll.stop();
          },
          onHorizontalDragUpdate: (DragUpdateDetails d) {
            double next = _scroll.value - (d.primaryDelta ?? 0);
            if (next < 0) {
              next = next * 0.35;
            } else if (next > _maxScroll) {
              next = _maxScroll + (next - _maxScroll) * 0.35;
            }
            _scroll.value = next;
          },
          onHorizontalDragEnd: (DragEndDetails d) {
            final double v = -(d.primaryVelocity ?? 0);
            final double target = (_scroll.value + v * 0.10).clamp(0.0, _maxScroll);
            if (widget.reduceMotion) {
              _scroll.value = target;
            } else {
              retargetSpring(_scroll, target, Springs.scroll, extraVelocity: v * 0.25);
            }
          },
          child: ClipRect(
            child: Stack(
              children: <Widget>[
                const Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _SkyPainter()),
                  ),
                ),
                AnimatedBuilder(
                  animation: _scroll,
                  builder: (BuildContext context, Widget? child) {
                    final double offset = _scroll.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        for (final Friend f in kFriends)
                          Positioned(
                            left: _columnLeft(f) - offset,
                            top: 0,
                            width: _columnWidth(f),
                            height: h,
                            child: _FriendColumn(
                              friend: f,
                              springs: _springs[f.id]!,
                              stageHeight: h,
                              maxHeight: maxH,
                              period: widget.app.period,
                              wornBadgeId: f.isYou ? widget.app.wornBadgeId : null,
                              youSlotKey: widget.youSlotKey,
                              reduceMotion: widget.reduceMotion,
                              onTap: () {
                                Haptics.tap();
                                widget.onOpenChat(f.id);
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FriendColumn extends StatelessWidget {
  const _FriendColumn({
    required this.friend,
    required this.springs,
    required this.stageHeight,
    required this.maxHeight,
    required this.period,
    required this.wornBadgeId,
    required this.youSlotKey,
    required this.reduceMotion,
    required this.onTap,
  });

  final Friend friend;
  final _FriendSprings springs;
  final double stageHeight;
  final double maxHeight;
  final Period period;
  final String? wornBadgeId;
  final GlobalKey? youSlotKey;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double colW = friend.isYou ? 112 : 92;
    final double avatarW = friend.isYou ? 96 : 80;
    final double avatarH = avatarW * 0.92;
    final double rankSize = friend.isYou ? 46 : 42;
    final String kmText = formatKm(friend.kmFor(period), period);

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[springs.height, springs.squash]),
      builder: (BuildContext context, Widget? child) {
        final double frac = springs.height.value.clamp(0.2, 1.2);
        final double colH = frac * maxHeight;
        final double top = stageHeight - colH;
        final double stretch =
            (1 + (springs.height.velocity * 0.022).clamp(-0.055, 0.10));
        final double sy = (springs.squash.value * stretch).clamp(0.7, 1.2);
        final double sx = 1 + (1 - sy) * 0.85;
        final double pillTop = top - 11.5;
        final double avatarTop = pillTop + 3 + 5 - avatarH;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: colW,
            height: stageHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: top,
                  height: math.min(colH + 4, stageHeight - top),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          friend.columnColor,
                          friend.columnColor,
                          friend.columnColor.withValues(alpha: 0.0),
                        ],
                        stops: const <double>[0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
                // avatar sits on top of the column and stretches while riding
                Positioned(
                  left: (colW - avatarW) / 2,
                  top: avatarTop,
                  width: avatarW,
                  height: avatarH,
                  child: Transform.scale(
                    scaleX: sx,
                    scaleY: sy,
                    alignment: Alignment.bottomCenter,
                    child: _AvatarWithBadge(
                      friend: friend,
                      width: avatarW,
                      wornBadgeId: wornBadgeId,
                      slotKey: friend.isYou ? youSlotKey : null,
                      reduceMotion: reduceMotion,
                      hatScale: 1,
                    ),
                  ),
                ),
                // name pill pinned to the column top
                Positioned(
                  left: 0,
                  right: 0,
                  top: pillTop,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: friend.isYou ? Palette.ink : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(0xFF1B1D2A).withValues(alpha: 0.10),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        friend.name,
                        style: appText(
                          13,
                          700,
                          color: friend.isYou ? Colors.white : Palette.ink,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
                // rank number: a vertical rolling reel driven by spring
                Positioned(
                  left: 0,
                  right: 0,
                  top: top + 27,
                  height: 48,
                  child: KeyedSubtree(
                    key: ValueKey<String>(
                      'rank-${friend.id}-${rankOf(friend, period)}',
                    ),
                    child: AnimatedBuilder(
                    animation: springs.rank,
                    builder: (BuildContext context, Widget? _) {
                      final double v = springs.rank.value.clamp(0.0, 12.0);
                      return Center(
                        child: ClipRect(
                          child: SizedBox(
                            width: 76,
                            height: 48,
                            child: Stack(
                              clipBehavior: Clip.hardEdge,
                              children: <Widget>[
                                Positioned(
                                  top: -(v - 1) * 48,
                                  left: 0,
                                  right: 0,
                                  child: Column(
                                    children: <Widget>[
                                      for (int n = 1; n <= 12; n++)
                                        SizedBox(
                                          height: 48,
                                          child: Center(
                                            child: Text(
                                              '$n',
                                              style: appText(
                                                rankSize,
                                                800,
                                                color: friend.columnInk,
                                                height: 1.0,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    ),
                  ),
                ),
                // distance
                Positioned(
                  left: 2,
                  right: 2,
                  top: top + 77,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? kReducedMotionFade
                          : const Duration(milliseconds: 170),
                      child: Text(
                        kmText,
                        key: ValueKey<String>('${friend.id}-$kmText'),
                        style: appText(
                          friend.isYou ? 15.5 : 14,
                          friend.isYou ? 700 : 600,
                          color: friend.isYou
                              ? Palette.ink
                              : Color.lerp(friend.columnInk, Palette.ink, 0.30)!,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({
    required this.friend,
    required this.width,
    required this.wornBadgeId,
    required this.slotKey,
    required this.reduceMotion,
    this.hatScale = 1,
  });

  final Friend friend;
  final double width;
  final String? wornBadgeId;
  final GlobalKey? slotKey;
  final bool reduceMotion;
  final double hatScale;

  @override
  Widget build(BuildContext context) {
    final double height = width * 0.92;
    final double badgeSize = width * 0.36;
    final double badgeLeft = width * 0.68 - badgeSize / 2;
    final double badgeTop = height * 0.21 - badgeSize / 2;
    final Widget badge = wornBadgeId == null || wornBadgeId!.isEmpty
        ? const SizedBox.shrink()
        : BadgeView(id: wornBadgeId!, size: badgeSize);
    Widget poppedBadge = badge;
    if (wornBadgeId != null && wornBadgeId!.isNotEmpty) {
      if (!reduceMotion) {
        poppedBadge = TweenAnimationBuilder<double>(
          key: ValueKey<String>('wear-${wornBadgeId!}'),
          tween: Tween<double>(begin: 0.55, end: 1),
          duration: const Duration(milliseconds: 460),
          curve: Curves.elasticOut,
          child: badge,
          builder: (BuildContext context, double v, Widget? child) =>
              Transform.scale(scale: v, child: child),
        );
      }
    }
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: AvatarPainter(spec: friend.avatar),
                isComplex: true,
              ),
            ),
          ),
          // The slot is always laid out (even when empty) so the badge
          // flight can measure its landing rect before the badge is worn.
          Positioned(
            left: badgeLeft,
            top: badgeTop,
            width: badgeSize,
            height: badgeSize,
            child: KeyedSubtree(
              key: slotKey,
              child: wornBadgeId != null && wornBadgeId!.isNotEmpty
                  ? poppedBadge
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // soft pale hills
    final Paint hill = Paint()..color = const Color(0xFFE8EAF4);
    final Path p = Path()
      ..moveTo(0, h * 0.74)
      ..quadraticBezierTo(w * 0.18, h * 0.60, w * 0.36, h * 0.71)
      ..quadraticBezierTo(w * 0.55, h * 0.82, w * 0.78, h * 0.68)
      ..quadraticBezierTo(w * 0.92, h * 0.60, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(p, hill);

    // clouds
    void cloud(Offset c, double s, double alpha) {
      final Paint paint = Paint()..color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(c, 18 * s, paint);
      canvas.drawCircle(c + Offset(-22 * s, 6 * s), 13 * s, paint);
      canvas.drawCircle(c + Offset(22 * s, 5 * s), 14 * s, paint);
      canvas.drawCircle(c + Offset(4 * s, -10 * s), 14 * s, paint);
    }

    cloud(Offset(w * 0.17, 34), 1.0, 0.85);
    cloud(Offset(w * 0.80, 46), 1.1, 0.8);
    cloud(Offset(w * 0.55, 22), 0.6, 0.55);

    // tiny pale trees / houses
    final Paint tree = Paint()..color = const Color(0xFFD7DAEA);
    for (final Offset o in <Offset>[
      Offset(w * 0.12, h * 0.70),
      Offset(w * 0.20, h * 0.73),
      Offset(w * 0.86, h * 0.72),
    ]) {
      canvas.drawCircle(o, 8, tree);
      canvas.drawRect(
        Rect.fromLTWH(o.dx - 1.2, o.dy + 4, 2.4, 8),
        tree,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) => false;
}
