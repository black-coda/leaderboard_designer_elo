import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:leaderboard_designer_elo/main.dart';
import 'package:leaderboard_designer_elo/walking_app/core/haptics.dart';

/// Where the PNGs go. On the iOS simulator the app process can write straight
/// to the host filesystem; override with
/// `--dart-define=SHOTS_DIR=/some/dir` when running elsewhere.
const String kShotsDir = String.fromEnvironment(
  'SHOTS_DIR',
  defaultValue:
      '/Users/black-coda/Workspace/flutter/leaderboard_designer_elo/reference/mine',
);

/// Drives the prototype through every scene on a real simulator.
///
/// Unlike `IntegrationTestWidgetsFlutterBinding.takeScreenshot` (which
/// captures stale UIKit snapshots for Metal layers on the iOS simulator), each
/// frame is rendered straight from the root [RepaintBoundary] — i.e. the exact
/// pixels Flutter painted on the UI thread for the current state.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Haptics.enabled = false;

  final GlobalKey rootKey = GlobalKey();

  /// Advances real time and renders frames along the way. In a `flutter drive`
  /// test the live binding only produces frames inside `pump()`, so every
  /// pause has to be a series of pumps for springs to actually progress.
  Future<void> settle(WidgetTester tester, int ms, {int step = 40}) async {
    int left = ms;
    while (left > 0) {
      final int d = left < step ? left : step;
      await tester.pump(Duration(milliseconds: d));
      left -= d;
    }
  }

  Future<void> capture(WidgetTester tester, String label) async {
    final RenderRepaintBoundary boundary =
        rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    final File file = File('$kShotsDir/$label.png');
    await file.writeAsBytes(data!.buffer.asUint8List(), flush: true);
  }

  Future<void> shot(
    WidgetTester tester,
    String label, [
    int ms = 900,
  ]) async {
    await settle(tester, ms);
    await capture(tester, label);
  }

  Future<int> waitFor(
    WidgetTester tester,
    bool Function() condition, {
    int timeoutMs = 3000,
  }) async {
    int waited = 0;
    while (waited < timeoutMs) {
      if (condition()) return waited;
      await tester.pump(const Duration(milliseconds: 40));
      waited += 40;
    }
    return waited;
  }

  testWidgets('demo flow', (WidgetTester tester) async {
    final Directory dir = Directory(kShotsDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    for (final FileSystemEntity f in dir.listSync()) {
      final String name = f.path.split('/').last;
      if (name.endsWith('.png') && !name.startsWith('ref_')) {
        f.deleteSync();
      }
    }

    await tester.pumpWidget(
      RepaintBoundary(key: rootKey, child: const WalkingDemoApp()),
    );
    await shot(tester, '01_leaderboard_week', 2400);

    await tester.tap(find.byKey(const ValueKey<String>('period-month')));
    await shot(tester, '02_leaderboard_month', 1500);

    await tester.tap(find.byKey(const ValueKey<String>('period-year')));
    await shot(tester, '03_leaderboard_year', 1500);

    await tester.tap(find.byKey(const ValueKey<String>('period-week')));
    await settle(tester, 1400);

    // Collapsed tray -> full floating bubble field.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badges-heading')));
    await shot(tester, '04_badge_bubbles', 1800);

    await tester.tap(find.byKey(const ValueKey<String>('badge-layout-toggle')));
    await shot(tester, '05_badge_bubbles_shuffled', 1500);

    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await waitFor(
      tester,
      () => find.byKey(const ValueKey<String>('tray-badge-alien')).evaluate().isNotEmpty,
    );
    await settle(tester, 500);

    // Focus First steps from the tray, then hop to its left neighbour (owl).
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await shot(tester, '06_badge_focus_first_steps', 1800);

    final Rect closeRect =
        tester.getRect(find.byKey(const ValueKey<String>('badge-close')));
    final double screenW =
        tester.getSize(find.byType(MaterialApp)).width;
    final double sheetTop = closeRect.top - 19;
    // Focus layout in badge_physics._assignFocusTargets: left neighbour sits
    // 116 left of centre and 58 below the focused badge's y (176).
    await tester.tapAt(Offset(screenW / 2 - 116, sheetTop + 176 + 58));
    await shot(tester, '07_badge_focus_early_bird', 1200);

    // Tap the focused bubble to drop back into the floating field.
    await tester.tapAt(Offset(screenW / 2, sheetTop + 176));
    await shot(tester, '08_badge_float_again', 1300);

    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await waitFor(
      tester,
      () => find.byKey(const ValueKey<String>('tray-badge-alien')).evaluate().isNotEmpty,
    );
    await settle(tester, 500);

    // Focus First steps again and wear it; badge flies to You's bucket hat.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, 1800);
    await tester.tap(find.byKey(const ValueKey<String>('badge-primary')));
    await shot(tester, '09_badge_flight', 300);
    await shot(tester, '10_leaderboard_badge_worn', 1500);

    // Chats list -> Callum chat.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Chats')));
    await shot(tester, '11_chats_tab', 900);

    await tester.tap(find.byKey(const ValueKey<String>('chat-card-callum')));
    await shot(tester, '12_chat_open', 1700);

    await tester.tap(find.byKey(const ValueKey<String>('chat-field')));
    await shot(tester, '13_chat_keyboard', 900);

    await tester.tap(find.byKey(const ValueKey<String>('key-h')));
    await settle(tester, 100);
    await tester.tap(find.byKey(const ValueKey<String>('key-i')));
    await shot(tester, '14_chat_typed', 500);

    await tester.tap(find.byKey(const ValueKey<String>('chat-send')));
    await shot(tester, '15_chat_typing', 800);
    await shot(tester, '16_chat_reply', 1500);

    // Drag the badge chip up into the conversation to send a badge card.
    final Offset chip = tester.getCenter(
      find.byKey(const ValueKey<String>('chat-badge-chip')),
    );
    final TestGesture gesture = await tester.startGesture(chip);
    await gesture.moveBy(const Offset(-40, -80));
    await settle(tester, 80);
    await gesture.moveBy(const Offset(-60, -200));
    await settle(tester, 200);
    await capture(tester, '17_chat_badge_dragging');
    await gesture.up();
    await shot(tester, '18_chat_badge_sent', 1000);
    await shot(tester, '19_chat_badge_reply_photos', 1300);

    await tester.tap(find.byKey(const ValueKey<String>('chat-close')));
    await shot(tester, '20_chats_after', 1200);

    // Shop: try items on, get rejected on headphones, swap accessories.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Shop')));
    await shot(tester, '21_shop', 1000);

    await tester.tap(find.byKey(const ValueKey<String>('shop-item-shades')));
    await shot(tester, '22_shop_shades', 1200);

    await tester.tap(find.byKey(const ValueKey<String>('shop-item-headphones')));
    await shot(tester, '23_shop_headphones_rejected', 260);

    await settle(tester, 1900);
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-bow')));
    await shot(tester, '24_shop_bow', 1300);

    await tester.tap(find.byKey(const ValueKey<String>('shop-item-stars')));
    await shot(tester, '25_shop_stars', 1300);

    await tester.tap(find.byKey(const ValueKey<String>('shop-item-hearts')));
    await shot(tester, '26_shop_hearts', 1300);

    // Map.
    await tester.tap(find.byKey(const ValueKey<String>('nav-Map')));
    await shot(tester, '27_map', 1300);

    await tester.tap(find.byKey(const ValueKey<String>('map-compass')));
    await shot(tester, '28_map_toast', 300);

    // Make sure nothing threw during the whole flow.
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
