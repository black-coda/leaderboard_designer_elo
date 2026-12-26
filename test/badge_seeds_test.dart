import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:leaderboard_designer_elo/walking_app/data/demo_data.dart';
import 'package:leaderboard_designer_elo/walking_app/data/models.dart';
import 'package:leaderboard_designer_elo/walking_app/features/badges/badge_physics.dart';

List<double> _seeds({int seed = 0x2F6E2B1}) => computeBubbleSeeds(
      seed: seed,
      count: kBadges.length,
      width: 402,
      height: 744,
      top: 80,
      bottom: 182,
      radii: <double>[
        for (final BadgeDef b in kBadges) kBadgeRadii[b.id] ?? 40,
      ],
    );

void main() {
  test('bubble seeds stay inside the play area and never overlap', () {
    final List<double> seeds = _seeds();
    expect(seeds.length, kBadges.length * 6);
    final List<double> radii = <double>[
      for (final BadgeDef b in kBadges) kBadgeRadii[b.id] ?? 40,
    ];
    for (int i = 0; i < kBadges.length; i++) {
      final double x = seeds[i * 6];
      final double y = seeds[i * 6 + 1];
      final double r = radii[i];
      expect(x, inInclusiveRange(r + 5, 402 - r - 5));
      expect(y, inInclusiveRange(80 + r + 5, 744 - 182 - r - 5));
      for (int j = i + 1; j < kBadges.length; j++) {
        final double dx = x - seeds[j * 6];
        final double dy = y - seeds[j * 6 + 1];
        final double d = math.sqrt(dx * dx + dy * dy);
        // Clamping against the walls can squeeze a pair a little.
        expect(d, greaterThan(r + radii[j] - 6));
      }
    }
  });

  test('reshuffle seeds are deterministic and give a fresh layout', () {
    final List<double> first = _seeds();
    final List<double> again = _seeds();
    final List<double> shuffled = _seeds(seed: 0x2F6E2B1 + 7919);
    expect(again, first);
    expect(shuffled, isNot(first));

    double moved = 0;
    for (int i = 0; i < first.length; i += 6) {
      final double dx = shuffled[i] - first[i];
      final double dy = shuffled[i + 1] - first[i + 1];
      moved += math.sqrt(dx * dx + dy * dy);
    }
    expect(moved / kBadges.length, greaterThan(20));
  });
}
