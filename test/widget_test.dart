import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:leaderboard_designer_elo/main.dart';
import 'package:leaderboard_designer_elo/walking_app/core/haptics.dart';

Future<void> settle(WidgetTester tester, {int frames = 18}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

void main() {
  setUp(() {
    Haptics.enabled = false;
  });

  testWidgets('leaderboard boots on Week and period switching rolls columns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.byKey(const ValueKey<String>('leaderboard-title')), findsOneWidget);
    expect(find.textContaining("You're 6th"), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Badges'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('period-month')));
    await settle(tester);
    expect(find.textContaining("You're 5th"), findsOneWidget);
    expect(find.textContaining('3.2 km behind Callum'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('period-year')));
    await settle(tester);
    expect(find.textContaining("You're 4th"), findsOneWidget);
    expect(find.textContaining('45 km behind Callum'), findsOneWidget);
  });

  testWidgets('period switching re-ranks columns and swaps distance labels', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ValueKey<String> rank(String id, int r) =>
        ValueKey<String>('rank-$id-$r');
    ValueKey<String> km(String id, String text) =>
        ValueKey<String>('$id-$text');

    await tester.pumpWidget(const WalkingDemoApp());
    await settle(tester, frames: 8);

    // Week: You 6th (11.6 km), Callum 5th (12.0 km), Priya 7th.
    expect(find.byKey(rank('you', 6)), findsOneWidget);
    expect(find.byKey(rank('callum', 5)), findsOneWidget);
    expect(find.byKey(rank('priya', 7)), findsOneWidget);
    expect(find.byKey(km('you', '11.6 km')), findsOneWidget);
    expect(find.byKey(km('callum', '12.0 km')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('period-month')));
    await settle(tester);
    expect(find.byKey(rank('you', 5)), findsOneWidget);
    expect(find.byKey(rank('callum', 4)), findsOneWidget);
    expect(find.byKey(rank('you', 6)), findsNothing);
    expect(find.byKey(km('you', '34.8 km')), findsOneWidget);
    expect(find.byKey(km('you', '11.6 km')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('period-year')));
    await settle(tester);
    expect(find.byKey(rank('you', 4)), findsOneWidget);
    expect(find.byKey(rank('callum', 3)), findsOneWidget);
    expect(find.byKey(rank('tola', 5)), findsOneWidget);
    expect(find.byKey(rank('you', 5)), findsNothing);
    expect(find.byKey(km('you', '545 km')), findsOneWidget);
    expect(find.byKey(km('callum', '590 km')), findsOneWidget);
    expect(find.byKey(km('you', '34.8 km')), findsNothing);
  });

  testWidgets('shuffle toggle re-seeds floating badges and sheet still works', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, frames: 22);
    expect(find.text('First steps'), findsOneWidget);

    // Shuffling while focused leaves focus instead of scrambling the cards.
    await tester.tap(
      find.byKey(const ValueKey<String>('badge-layout-toggle')),
    );
    await settle(tester, frames: 22);
    expect(find.byKey(const ValueKey<String>('badge-layout-toggle')), findsOneWidget);
    expect(find.text('Badges'), findsOneWidget);

    // Shuffling again while floating re-seeds and keeps the badge open.
    await tester.tap(
      find.byKey(const ValueKey<String>('badge-layout-toggle')),
    );
    await settle(tester, frames: 20);
    expect(
      find.byKey(const ValueKey<String>('badge-layout-toggle')),
      findsOneWidget,
    );

    // Close, then reopen a badge from the tray: the flow still works.
    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await settle(tester, frames: 20);
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-snail')));
    await settle(tester, frames: 22);
    expect(find.text('Slow lane'), findsOneWidget);
    expect(find.text('Wear it'), findsOneWidget);
  });

  testWidgets('badge tray opens sheet, focuses a badge and wears it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    // Tap a badge in the collapsed tray: sheet opens focused on it.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, frames: 22);
    expect(find.text('First steps'), findsOneWidget);
    expect(find.text('Wear it'), findsOneWidget);
    expect(find.text('Your very first walk with somebody.'), findsOneWidget);

    // Switch focus to the neighbouring badge (owl = index 2 -> left).
    // Return to float by tapping the focused centre, then focus owl again.
    await tester.tap(find.byKey(const ValueKey<String>('badge-primary')));
    await settle(tester, frames: 26);

    // After the flight the sheet is closed and the badge is worn.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, frames: 22);
    expect(find.text('Take it off'), findsOneWidget);

    // Take it off again: the sheet closes and the badge leaves the hat.
    await tester.tap(find.byKey(const ValueKey<String>('badge-primary')));
    await settle(tester, frames: 16);
    // Re-open the same badge from the tray: it is no longer worn.
    await tester.tap(find.byKey(const ValueKey<String>('tray-badge-alien')));
    await settle(tester, frames: 22);
    expect(find.text('Wear it'), findsOneWidget);

    // Close the sheet.
    await tester.tap(find.byKey(const ValueKey<String>('badge-close')));
    await settle(tester, frames: 16);
    expect(find.text('Badges'), findsOneWidget);
  });

  testWidgets('shop try-on works and headphones are rejected on budget', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    await tester.tap(find.byKey(const ValueKey<String>('nav-Shop')));
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('Tap or drag something onto your face'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('shop-item-shades')));
    await settle(tester, frames: 14);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('shop-item-headphones')),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('2.4 km short'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // Tapping the worn item takes it off.
    await tester.tap(find.byKey(const ValueKey<String>('shop-item-shades')));
    await settle(tester, frames: 14);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('chat sheet opens, sends text, shows typing + reply', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    await tester.tap(find.byKey(const ValueKey<String>('nav-Chats')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const ValueKey<String>('chats-title')), findsOneWidget);
    expect(find.text('Same again today?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('chat-card-callum')));
    await settle(tester, frames: 14);
    expect(find.text("Morning! I'm out already."), findsOneWidget);
    expect(find.text('Come and find me.'), findsOneWidget);

    // Open the faux keyboard through the field and type 'hi'.
    await tester.tap(find.byKey(const ValueKey<String>('chat-field')));
    await settle(tester, frames: 8);
    expect(find.byKey(const ValueKey<String>('key-q')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('key-h')));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.tap(find.byKey(const ValueKey<String>('key-i')));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('hi'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey<String>('chat-send')));
    await settle(tester, frames: 6);
    expect(find.text('hi'), findsOneWidget); // outgoing bubble

    // Wait for typing + contract reply.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Get in! That deserves a snack.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('chat-close')));
    await settle(tester, frames: 16);
    expect(find.byKey(const ValueKey<String>('chats-title')), findsOneWidget);
  });

  testWidgets('map page shows free pill, friends and opens chat', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WalkingDemoApp());
    await tester.pump(const Duration(milliseconds: 40));

    await tester.tap(find.byKey(const ValueKey<String>('nav-Map')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text("I'm free"), findsOneWidget);
    expect(find.text('Still warm. Better be quick.'), findsOneWidget);
    expect(find.text('Same again today?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('map-compass')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Lake loop · 2.4 km around'), findsOneWidget);
  });
}
