import 'package:flutter/painting.dart';

enum HairStyle { none, short, bob, curls, puffs }

enum HatStyle { none, bucket, beanie, knit }

enum AvatarMood { normal, happy }

/// Everything the hand-drawn avatar painter needs for one character.
class AvatarSpec {
  const AvatarSpec({
    required this.id,
    required this.skin,
    required this.skinShade,
    required this.hair,
    required this.hairStyle,
    this.accent,
    this.hat = HatStyle.none,
    this.hatColor = const Color(0xFFC6F45A),
    this.hatShade = const Color(0xFFA8E23C),
    this.hatAccent,
    this.glasses,
    this.glassesLens,
    this.eyeTint = const Color(0xFF241512),
    this.moustache,
    this.beard,
    this.lip = const Color(0xFF7E1F2A),
    this.blush,
    this.tongue = const Color(0xFFFF6F9C),
    this.hasPencil = false,
    this.hasEarring = false,
    this.hasFlower = false,
    this.curlyBeard = false,
    this.hatFeatureColor,
  });

  final String id;
  final Color skin;
  final Color skinShade;
  final Color hair;
  final HairStyle hairStyle;
  final Color? accent;

  final HatStyle hat;
  final Color hatColor;
  final Color hatShade;
  final Color? hatAccent;
  final Color? hatFeatureColor;

  final Color? glasses;
  final Color? glassesLens;
  final Color eyeTint;
  final Color? moustache;
  final Color? beard;
  final Color lip;
  final Color? blush;
  final Color tongue;

  final bool hasPencil;
  final bool hasEarring;
  final bool hasFlower;
  final bool curlyBeard;
}
