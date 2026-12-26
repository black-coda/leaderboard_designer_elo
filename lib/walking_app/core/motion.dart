import 'dart:ui' show FlutterView;

import 'package:flutter/widgets.dart';

/// True when the platform asks us to reduce motion.
///
/// Covers the Flutter/Android flag ([MediaQuery.disableAnimationsOf]) and the
/// iOS accessibility flag (`reduceMotion`) read straight from the view.
bool reduceMotionOf(BuildContext context) {
  final MediaQueryData? mq = MediaQuery.maybeOf(context);
  if (mq != null && mq.disableAnimations) return true;
  final FlutterView? view = View.maybeOf(context);
  if (view != null &&
      view.platformDispatcher.accessibilityFeatures.reduceMotion) {
    return true;
  }
  return WidgetsBinding
      .instance.platformDispatcher.accessibilityFeatures.reduceMotion;
}

/// Fade duration used when motion is reduced: movement becomes a soft fade.
const Duration kReducedMotionFade = Duration(milliseconds: 140);
