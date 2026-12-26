import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:leaderboard_designer_elo/main.dart';
import 'package:leaderboard_designer_elo/walking_app/core/haptics.dart';

/// Profile-mode frame timing probe (`flutter drive --profile ...`).
///
/// Pumps real frames at ~60 Hz through the heaviest interactions and lets
/// [IntegrationTestWidgetsFlutterBinding.watchPerformance] summarise the
/// engine's `FrameTiming` reports. The host driver
/// (`test_driver/perf_driver.dart`) writes them to `/tmp/perf_response.json`.
void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Haptics.enabled = false;

  Future<void> run(WidgetTester tester, int ms) async {
    int left = ms;
    while (left > 0) {
      final int d = left < 16 ? left : 16;
      await tester.pump(Duration(milliseconds: d));
      left -= d;
    }
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final Finder finder = find.byKey(ValueKey<String>(key));
    expect(finder, findsOneWidget, reason: 'missing $key');
    await tester.tap(finder);
  }

  testWidgets('frame timings across leaderboard, badges, chat and shop', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WalkingDemoApp());
    await run(tester, 900);

    // Warm-up (not measured): draw every layer once — sheet, blur, sprites,
    // keyboard, shop stall — so first-use shader compilation does not show
    // up as a fake hitch inside the measured window.
    await tapKey(tester, 'tray-badge-alien');
    await run(tester, 900);
    await tapKey(tester, 'badge-close');
    await run(tester, 800);
    await tapKey(tester, 'nav-Chats');
    await run(tester, 350);
    await tapKey(tester, 'chat-card-callum');
    await run(tester, 800);
    await tapKey(tester, 'chat-close');
    await run(tester, 700);
    await tapKey(tester, 'nav-Shop');
    await run(tester, 500);
    await tapKey(tester, 'nav-Leaderboard');
    await run(tester, 600);

    await binding.watchPerformance(() async {
      // Leaderboard: period switches (column springs + sky/slot rebuilds).
      await tapKey(tester, 'period-month');
      await run(tester, 700);
      await tapKey(tester, 'period-year');
      await run(tester, 700);
      await tapKey(tester, 'period-week');
      await run(tester, 700);

      // Badges: sheet spring up, float physics + shuffle, wear flight.
      await tapKey(tester, 'tray-badge-alien');
      await run(tester, 850);
      // Back to the floating field, shuffle it, then close the sheet.
      await tapKey(tester, 'badge-layout-toggle');
      await run(tester, 650);
      await tapKey(tester, 'badge-layout-toggle');
      await run(tester, 550);
      await tapKey(tester, 'badge-close');
      await run(tester, 750);
      // Focus the owl and wear it: button press -> flight -> landing.
      await tapKey(tester, 'tray-badge-owl');
      await run(tester, 850);
      await tapKey(tester, 'badge-primary');
      await run(tester, 1300);

      // Chats: tab switch, sheet spring, typing + reply.
      await tapKey(tester, 'nav-Chats');
      await run(tester, 350);
      await tapKey(tester, 'chat-card-callum');
      await run(tester, 800);
      await tapKey(tester, 'chat-field');
      await run(tester, 450);
      await tapKey(tester, 'key-h');
      await run(tester, 90);
      await tapKey(tester, 'key-i');
      await run(tester, 180);
      await tapKey(tester, 'chat-send');
      await run(tester, 1500);
      await tapKey(tester, 'chat-close');
      await run(tester, 700);

      // Shop: tab switch, stall parallax/springs, try-on + reject.
      await tapKey(tester, 'nav-Shop');
      await run(tester, 600);
      await tapKey(tester, 'shop-item-shades');
      await run(tester, 700);
      await tapKey(tester, 'shop-item-headphones');
      await run(tester, 600);
    }, reportKey: 'mixed_flow_profile');

    // Surfaced by the harness when the run fails.
    expect(tester.takeException(), isNull);
  });
}
