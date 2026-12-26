import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

/// Every spring in the app lives here so motion feels consistent everywhere.
///
/// The reference clip uses soft, slightly under-damped motion: columns and
/// avatars settle with one small overshoot, sheets glide in without wobbling,
/// and shop items bounce a little when they snap on.
class Springs {
  Springs._();

  /// Sheets (chat, badge focus), scrim-coupled motion.
  static const SpringDescription sheet = SpringDescription(
    mass: 1,
    stiffness: 210,
    damping: 26,
  );

  /// Small UI movement: period pill, rank roll, toggles.
  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 30,
  );

  /// Columns, avatars riding them and flying badges.
  static const SpringDescription bouncy = SpringDescription(
    mass: 1,
    stiffness: 190,
    damping: 14,
  );

  /// Soft collision bubbles & focus layout.
  static const SpringDescription gentle = SpringDescription(
    mass: 1,
    stiffness: 140,
    damping: 16,
  );

  /// Shop snap: a visible wobble that settles.
  static const SpringDescription wobble = SpringDescription(
    mass: 1,
    stiffness: 170,
    damping: 7,
  );

  /// Scroll clamping / rubber band.
  static const SpringDescription scroll = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 28,
  );
}

/// Retargets [controller] from its *current value and velocity* towards
/// [target]. Calling this mid-flight never jumps: the new spring picks up
/// exactly where the old one is.
void retargetSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double extraVelocity = 0,
}) {
  final double distance = target - controller.value;
  if (!controller.isAnimating && distance.abs() < 0.0005) {
    controller.value = target;
    return;
  }
  controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
      target,
      controller.velocity + extraVelocity,
    ),
  );
}
