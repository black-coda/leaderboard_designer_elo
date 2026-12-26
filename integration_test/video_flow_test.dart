import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:leaderboard_designer_elo/main.dart';
import 'package:leaderboard_designer_elo/walking_app/core/haptics.dart';

/// Drives the whole prototype with human-paced pauses for a screen recording.
///
/// Record the simulator (or device) while running this target, e.g.:
///
/// ```bash
/// xcrun simctl io booted recordVideo --codec=h264 --force /tmp/walk_demo.mp4 &
/// flutter drive --driver=test_driver/integration_test.dart \
///   --target=integration_test/video_flow_test.dart -d <device-id>
/// kill -INT %1
/// ```
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Haptics.enabled = false;

  Future<void> settle(WidgetTester tester, int ms, {int step = 40}) async {
    int left = ms;
    while (left > 0) {
      final int d = left < step ? left : step;
      await tester.pump(Duration(milliseconds: d));
      left -= d;
    }
  }

  Future<void> waitFor(
    WidgetTester tester,
    bool Function() condition, {
    int timeoutMs = 3000,
  }) async {
    int waited = 0;
    while (waited < timeoutMs) {
      if (condition()) return;
      await tester.pump(const Duration(milliseconds: 40));
      waited += 40;
    }
  }

  testWidgets('video flow', (WidgetTester tester) async {
    await tester.pumpWidget(const WalkingDemoApp());

    // Leaderboard: Week -> Month -> Year -> Week.
    await settle(tester, 3200);
    await tester.tap(find.byKey(const ValueKey<String>('period-month')));
    await settle(tester, 1900);
    await tester.tap(find.byKey(const ValueKey<String>('period-year')));
    await settle(tester, 1900);
    await tester.tap(find.byKey(const ValueKey<String>('period-week')));
    await settle(tester, 2000);

    // Badges: collapsed tray -> full floating bubble field, shuffle once.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badges-heading')));
    await settle(tester, 2200);
    await tester.tap(find.byKey(const ValueKey<String>('badge-layout-toggle')));
    await settle(tester, 1800);

    // Back to tray, focus a badge, hop to its neighbour, drop to float.
    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await waitFor(
      tester,
      () => find
          .byKey(const ValueKey<String>('tray-badge-alien'))
          .evaluate()
          .isNotEmpty,
    );
    await settle(tester, 650);

    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, 2100);

    final Rect closeRect =
        tester.getRect(find.byKey(const ValueKey<String>('badge-close')));
    final double screenW = tester.getSize(find.byType(MaterialApp)).width;
    final double sheetTop = closeRect.top - 19;
    await tester.tapAt(Offset(screenW / 2 - 116, sheetTop + 176 + 58));
    await settle(tester, 1500);

    await tester.tapAt(Offset(screenW / 2, sheetTop + 176));
    await settle(tester, 1500);

    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await waitFor(
      tester,
      () => find
          .byKey(const ValueKey<String>('tray-badge-alien'))
          .evaluate()
          .isNotEmpty,
    );
    await settle(tester, 650);

    // Focus First steps again, wear it, watch the flight land on You's hat.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, 1900);
    await tester.tap(find.byKey(const ValueKey<String>('badge-primary')));
    await settle(tester, 2300);

    // Chats: open Callum, type "hi", send, wait for reply.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Chats')));
    await settle(tester, 1300);
    await tester.tap(find.byKey(const ValueKey<String>('chat-card-callum')));
    await settle(tester, 1900);

    await tester.tap(find.byKey(const ValueKey<String>('chat-field')));
    await settle(tester, 1000);
    await tester.tap(find.byKey(const ValueKey<String>('key-h')));
    await settle(tester, 420);
    await tester.tap(find.byKey(const ValueKey<String>('key-i')));
    await settle(tester, 700);
    await tester.tap(find.byKey(const ValueKey<String>('chat-send')));
    await settle(tester, 1700);
    await settle(tester, 1900);

    // Drag the badge chip up into the conversation to send a badge card.
    final Offset chip = tester.getCenter(
      find.byKey(const ValueKey<String>('chat-badge-chip')),
    );
    final TestGesture gesture = await tester.startGesture(chip);
    await settle(tester, 120);
    await gesture.moveBy(const Offset(-20, -40));
    await settle(tester, 120);
    await gesture.moveBy(const Offset(-40, -80));
    await settle(tester, 140);
    await gesture.moveBy(const Offset(-40, -140));
    await settle(tester, 260);
    await gesture.up();
    await settle(tester, 1200);
    await settle(tester, 1700);

    await tester.tap(find.byKey(const ValueKey<String>('chat-close')));
    await settle(tester, 1500);

    // Shop: shades, rejected headphones, bow, stars, hearts.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Shop')));
    await settle(tester, 1600);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-shades')));
    await settle(tester, 1600);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-headphones')));
    await settle(tester, 500);
    await settle(tester, 1900);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-bow')));
    await settle(tester, 1500);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-stars')));
    await settle(tester, 1500);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-hearts')));
    await settle(tester, 1600);

    // Map and compass toast.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Map')));
    await settle(tester, 1700);
    await tester.tap(find.byKey(const ValueKey<String>('map-compass')));
    await settle(tester, 1600);

    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
