import 'package:material_ui/material_ui.dart';

import '../art/avatar_spec.dart';
import 'models.dart';

// ---------------------------------------------------------------- avatars
const AvatarSpec youAvatar = AvatarSpec(
  id: 'you',
  skin: Color(0xFF8B4A2B),
  skinShade: Color(0xFF6E371E),
  hair: Color(0xFF2E1A13),
  hairStyle: HairStyle.puffs,
  hat: HatStyle.bucket,
  hatColor: Color(0xFFC6F45A),
  hatShade: Color(0xFFA8E23C),
  blush: Color(0xFFE0482F),
  lip: Color(0xFF7A1E1E),
  tongue: Color(0xFFFF6F9C),
  hasEarring: true,
  hasFlower: true,
);

const AvatarSpec callumAvatar = AvatarSpec(
  id: 'callum',
  skin: Color(0xFFF08A4F),
  skinShade: Color(0xFFDD7038),
  hair: Color(0xFFFF7A2F),
  hairStyle: HairStyle.curls,
  curlyBeard: true,
  hasPencil: true,
  blush: Color(0xFFFF5C7A),
  eyeTint: Color(0xFF3A2418),
  lip: Color(0xFF8E1F25),
);

const AvatarSpec priyaAvatar = AvatarSpec(
  id: 'priya',
  skin: Color(0xFF8A4B2D),
  skinShade: Color(0xFF6E3820),
  hair: Color(0xFF2A1B20),
  hairStyle: HairStyle.bob,
  accent: Color(0xFFFF8A3A),
  glasses: Color(0xFFFF3EA5),
  glassesLens: Color(0xFFFF6BB5),
  blush: Color(0xFFD9542F),
  lip: Color(0xFF8E1F2E),
);

const AvatarSpec minaAvatar = AvatarSpec(
  id: 'mina',
  skin: Color(0xFF5D3422),
  skinShade: Color(0xFF452516),
  hair: Color(0xFF231A1E),
  hairStyle: HairStyle.bob,
  accent: Color(0xFF4A90FF),
  glasses: Color(0xFFF0506E),
  glassesLens: Color(0xFFFF7A8F),
  lip: Color(0xFF8A2430),
  tongue: Color(0xFFFF6F9C),
);

const AvatarSpec marcusAvatar = AvatarSpec(
  id: 'marcus',
  skin: Color(0xFFF7D2B8),
  skinShade: Color(0xFFE2AE90),
  hair: Color(0xFFE9EAEE),
  hairStyle: HairStyle.short,
  hat: HatStyle.beanie,
  hatColor: Color(0xFF2F9E62),
  hatShade: Color(0xFF24834F),
  hatFeatureColor: Color(0xFFFF8A2F),
  moustache: Color(0xFFF2F3F6),
  beard: Color(0xFFECEEF2),
  lip: Color(0xFF5E3333),
);

const AvatarSpec tolaAvatar = AvatarSpec(
  id: 'tola',
  skin: Color(0xFF8C4E2B),
  skinShade: Color(0xFF6E3A1E),
  hair: Color(0xFF231714),
  hairStyle: HairStyle.short,
  hat: HatStyle.knit,
  hatColor: Color(0xFFF8C84B),
  hatShade: Color(0xFFE0A92E),
  hatAccent: Color(0xFFFF5C9E),
  lip: Color(0xFF8A2430),
  tongue: Color(0xFFFF6F9C),
  hasEarring: true,
);

const AvatarSpec leoAvatar = AvatarSpec(
  id: 'leo',
  skin: Color(0xFF5A3324),
  skinShade: Color(0xFF422416),
  hair: Color(0xFF2B1C1A),
  hairStyle: HairStyle.short,
  hat: HatStyle.beanie,
  hatColor: Color(0xFF2B49C4),
  hatShade: Color(0xFFFF5C9E),
  moustache: Color(0xFF3B6FE0),
  lip: Color(0xFF8A2430),
  tongue: Color(0xFFFF6F9C),
);

const AvatarSpec joanAvatar = AvatarSpec(
  id: 'joan',
  skin: Color(0xFFF7C9A9),
  skinShade: Color(0xFFE3AC8B),
  hair: Color(0xFFB79BF2),
  hairStyle: HairStyle.curls,
  glasses: Color(0xFF6C4BE0),
  glassesLens: Color(0xFFC9B6FF),
  lip: Color(0xFFFF7BA8),
  tongue: Color(0xFFFF7BA8),
);

const AvatarSpec niaAvatar = AvatarSpec(
  id: 'nia',
  skin: Color(0xFFB36A3E),
  skinShade: Color(0xFF95532C),
  hair: Color(0xFF3A2218),
  hairStyle: HairStyle.puffs,
  hat: HatStyle.bucket,
  hatColor: Color(0xFFFFD44D),
  hatShade: Color(0xFFF0B82E),
  blush: Color(0xFFE0482F),
  lip: Color(0xFF7A1E1E),
  hasEarring: true,
  hasFlower: true,
);

// ----------------------------------------------------------------- friends
/// Row order, left (lowest rank) to right (highest rank) for the Week board.
const List<Friend> kFriends = <Friend>[
  Friend(
    id: 'marcus',
    name: 'Marcus',
    avatar: marcusAvatar,
    columnColor: Color(0xFFC9F3D8),
    columnInk: Color(0xFF2A9D6B),
    weekKm: 3.1,
    monthKm: 15.4,
    yearKm: 164,
  ),
  Friend(
    id: 'mina',
    name: 'Mina',
    avatar: minaAvatar,
    columnColor: Color(0xFFFFD1DD),
    columnInk: Color(0xFFEF6E9C),
    weekKm: 4.2,
    monthKm: 18.0,
    yearKm: 210,
  ),
  Friend(
    id: 'priya',
    name: 'Priya',
    avatar: priyaAvatar,
    columnColor: Color(0xFFFFC4DD),
    columnInk: Color(0xFFF06AA0),
    weekKm: 9.8,
    monthKm: 31.2,
    yearKm: 430,
  ),
  Friend(
    id: 'you',
    name: 'You',
    avatar: youAvatar,
    columnColor: Color(0xFFCDFB63),
    columnInk: Color(0xFF8DBB22),
    weekKm: 11.6,
    monthKm: 34.8,
    yearKm: 545,
  ),
  Friend(
    id: 'callum',
    name: 'Callum',
    avatar: callumAvatar,
    columnColor: Color(0xFFFFD4BE),
    columnInk: Color(0xFFF08A4B),
    weekKm: 12.0,
    monthKm: 38.0,
    yearKm: 590,
  ),
  Friend(
    id: 'nia',
    name: 'Nia',
    avatar: niaAvatar,
    columnColor: Color(0xFFFFE7A3),
    columnInk: Color(0xFFDDA22E),
    weekKm: 12.6,
    monthKm: 27.5,
    yearKm: 322,
  ),
  Friend(
    id: 'tola',
    name: 'Tola',
    avatar: tolaAvatar,
    columnColor: Color(0xFFFFD9A6),
    columnInk: Color(0xFFE8963B),
    weekKm: 13.4,
    monthKm: 48.6,
    yearKm: 512,
  ),
  Friend(
    id: 'leo',
    name: 'Leo',
    avatar: leoAvatar,
    columnColor: Color(0xFFBFE4F7),
    columnInk: Color(0xFF4BA6D8),
    weekKm: 15.8,
    monthKm: 56.7,
    yearKm: 681,
  ),
  Friend(
    id: 'joan',
    name: 'Joan',
    avatar: joanAvatar,
    columnColor: Color(0xFFD9C7FF),
    columnInk: Color(0xFF8C6BE0),
    weekKm: 17.1,
    monthKm: 64.2,
    yearKm: 720,
  ),
];

Friend friendById(String id) =>
    kFriends.firstWhere((Friend f) => f.id == id, orElse: () => kFriends[3]);

/// 1-based rank for [friend] in the given [period] (largest distance = 1).
int rankOf(Friend friend, Period period) {
  final double d = friend.kmFor(period);
  int rank = 1;
  for (final Friend other in kFriends) {
    if (other.id == friend.id) continue;
    final double od = other.kmFor(period);
    if (od > d || (od == d && kFriends.indexOf(other) > kFriends.indexOf(friend))) {
      rank++;
    }
  }
  return rank;
}

Friend? friendAheadOf(Friend friend, Period period) {
  final int r = rankOf(friend, period);
  if (r <= 1) return null;
  for (final Friend other in kFriends) {
    if (rankOf(other, period) == r - 1) return other;
  }
  return null;
}

String ordinal(int n) {
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}

String formatKm(double km, Period period) {
  if (period == Period.year || km >= 100) return '${km.round()} km';
  return '${km.toStringAsFixed(1)} km';
}

String leaderboardSubtitle(Period period) {
  final Friend you = friendById('you');
  final int rank = rankOf(you, period);
  final Friend? ahead = friendAheadOf(you, period);
  if (ahead == null) return "You're 1st · top of the board";
  final double gap = ahead.kmFor(period) - you.kmFor(period);
  final String gapText = formatKm(gap, period);
  return "You're ${ordinal(rank)} · $gapText behind ${ahead.name}";
}

// ------------------------------------------------------------------ badges
const List<BadgeDef> kBadges = <BadgeDef>[
  BadgeDef(
    id: 'snail',
    name: 'Slow lane',
    description: 'You stopped to smell the flowers.',
    dateLabel: 'Sun 13 Dec',
    earned: true,
  ),
  BadgeDef(
    id: 'frog',
    name: 'Wet socks',
    description: 'Oops. You found the puddle.',
    dateLabel: 'Tue 15 Dec with Tola',
    earned: true,
  ),
  BadgeDef(
    id: 'owl',
    name: 'Early bird',
    description: 'Out of the door before eight.',
    dateLabel: 'Mon 14 Dec',
    earned: true,
  ),
  BadgeDef(
    id: 'alien',
    name: 'First steps',
    description: 'Your very first walk with somebody.',
    dateLabel: 'Sat 12 Dec with Callum',
    earned: true,
  ),
  BadgeDef(
    id: 'dog',
    name: 'Good company',
    description: 'Walk with the same friend five days in a row.',
    dateLabel: '2 of 5 walks',
    earned: false,
  ),
  BadgeDef(
    id: 'rabbit',
    name: 'Long way round',
    description: 'Go all the way round the lake in one walk.',
    dateLabel: '0.4 km at your best',
    earned: false,
  ),
  BadgeDef(
    id: 'cat',
    name: 'After dark',
    description: 'Set off after the streetlights come on.',
    dateLabel: 'Not yet',
    earned: false,
  ),
  BadgeDef(
    id: 'moon',
    name: 'Sleepyhead',
    description: 'Lights out before ten, five nights running.',
    dateLabel: 'Not yet',
    earned: false,
  ),
  BadgeDef(
    id: 'ghost',
    name: 'Sweet dreams',
    description: "A full night's rest, seven days in a row.",
    dateLabel: 'Not yet',
    earned: false,
  ),
];

BadgeDef badgeById(String id) =>
    kBadges.firstWhere((BadgeDef b) => b.id == id);

/// Badges visible in the collapsed tray, in the same order as the sheet.
List<BadgeDef> get kTrayBadges => kBadges;

// -------------------------------------------------------------------- shop
const List<ShopItemDef> kShopItems = <ShopItemDef>[
  ShopItemDef(id: 'bow', name: 'Bow tie', priceKm: 2, priceLabel: '2 km'),
  ShopItemDef(id: 'shades', name: 'Shades', priceKm: 3, priceLabel: '3 km'),
  ShopItemDef(
    id: 'headphones',
    name: 'Headphones',
    priceKm: 14,
    priceLabel: '14 km',
  ),
  ShopItemDef(id: 'hearts', name: 'Heart shades', priceKm: 5, priceLabel: '5 km'),
  ShopItemDef(id: 'stars', name: 'Star shades', priceKm: 8, priceLabel: '8 km'),
];

ShopItemDef shopItemById(String id) =>
    kShopItems.firstWhere((ShopItemDef i) => i.id == id);

const double kBudgetKm = 11.6;

// -------------------------------------------------------------------- chats
const List<ChatPreview> kChatPreviews = <ChatPreview>[
  ChatPreview(
    friendId: 'callum',
    timeLabel: 'Now',
    preview: 'Still warm. Better be quick.',
    unread: 1,
  ),
  ChatPreview(
    friendId: 'joan',
    timeLabel: '9:36',
    preview: 'Same again today?',
    unread: 1,
  ),
  ChatPreview(
    friendId: 'leo',
    timeLabel: '9:12',
    preview: 'You: Show-off',
  ),
  ChatPreview(
    friendId: 'marcus',
    timeLabel: '8:40',
    preview: "Behaving itself. Don't tell it I said …",
  ),
];

const List<ChatPreview> kFreeNearby = <ChatPreview>[
  ChatPreview(
    friendId: 'mina',
    timeLabel: '5 min',
    preview: 'Half an hour away from my screen.',
  ),
  ChatPreview(
    friendId: 'tola',
    timeLabel: '6 min',
    preview: 'Two laps of the lake, then coffee.',
  ),
  ChatPreview(
    friendId: 'priya',
    timeLabel: '7 min',
    preview: 'New round here. Show me about?',
  ),
];

// Mutable list: new messages are appended to it at runtime.
List<ChatMessage> _callumSeed() => <ChatMessage>[
  const ChatMessage.sticker(id: 'c0', fromMe: false),
  const ChatMessage.text(id: 'c1', fromMe: false, text: "Morning! I'm out already."),
  const ChatMessage.text(id: 'c2', fromMe: false, text: 'Come and find me.'),
];

List<ChatMessage> _callumReplies() => const <ChatMessage>[
  ChatMessage.text(
    id: 'cr1',
    fromMe: false,
    text: 'Get in! That deserves a snack.',
  ),
  ChatMessage.text(id: 'cr2', fromMe: false, text: 'Of course I did.'),
  ChatMessage.text(
    id: 'cr3',
    fromMe: false,
    text: 'Still warm. Better be quick.',
  ),
  ChatMessage.text(
    id: 'cr4',
    fromMe: false,
    text: "I'm by the lake, east side.",
  ),
  ChatMessage.text(
    id: 'cr5',
    fromMe: false,
    text: 'Same bench as last time?',
  ),
];

Map<String, ChatThread> buildChatThreads() {
  final Map<String, ChatThread> threads = <String, ChatThread>{};
  threads['callum'] = ChatThread(
    friendId: 'callum',
    messages: _callumSeed(),
    replies: _callumReplies(),
  );
  threads['joan'] = ChatThread(
    friendId: 'joan',
    messages: <ChatMessage>[
      const ChatMessage.text(id: 'j0', fromMe: false, text: 'Same again today?'),
      const ChatMessage.text(id: 'j1', fromMe: true, text: 'Only if you bring snacks.'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'jr1', fromMe: false, text: 'Deal. Usual loop?'),
      ChatMessage.text(id: 'jr2', fromMe: false, text: 'I’ll wait by the gate.'),
    ],
  );
  threads['leo'] = ChatThread(
    friendId: 'leo',
    messages: <ChatMessage>[
      const ChatMessage.text(id: 'l0', fromMe: true, text: 'Show-off'),
      const ChatMessage.text(id: 'l1', fromMe: false, text: 'Just good pacing. 😌'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'lr1', fromMe: false, text: 'Rematch tomorrow?'),
      ChatMessage.text(id: 'lr2', fromMe: false, text: 'Bring your fast shoes.'),
    ],
  );
  threads['marcus'] = ChatThread(
    friendId: 'marcus',
    messages: <ChatMessage>[
      const ChatMessage.text(
        id: 'm0',
        fromMe: false,
        text: "Behaving itself. Don't tell it I said so.",
      ),
      const ChatMessage.text(id: 'm1', fromMe: true, text: 'My lips are sealed.'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'mr1', fromMe: false, text: 'Good lad.'),
      ChatMessage.text(id: 'mr2', fromMe: false, text: 'See you by the bandstand.'),
    ],
  );
  threads['mina'] = ChatThread(
    friendId: 'mina',
    messages: <ChatMessage>[
      const ChatMessage.text(
        id: 'mi0',
        fromMe: false,
        text: 'Half an hour away from my screen.',
      ),
      const ChatMessage.text(id: 'mi1', fromMe: true, text: 'I’m free now!'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'mir1', fromMe: false, text: 'Give me five minutes.'),
      ChatMessage.text(id: 'mir2', fromMe: false, text: 'Coffee first?'),
    ],
  );
  threads['tola'] = ChatThread(
    friendId: 'tola',
    messages: <ChatMessage>[
      const ChatMessage.text(
        id: 't0',
        fromMe: false,
        text: 'Two laps of the lake, then coffee.',
      ),
      const ChatMessage.text(id: 't1', fromMe: true, text: 'Save me a seat.'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'tr1', fromMe: false, text: 'Already sitting down.'),
      ChatMessage.text(id: 'tr2', fromMe: false, text: 'Latte or flat white?'),
    ],
  );
  threads['priya'] = ChatThread(
    friendId: 'priya',
    messages: <ChatMessage>[
      const ChatMessage.text(
        id: 'p0',
        fromMe: false,
        text: 'New round here. Show me about?',
      ),
      const ChatMessage.text(id: 'p1', fromMe: true, text: 'Lake loop it is.'),
    ],
    replies: const <ChatMessage>[
      ChatMessage.text(id: 'pr1', fromMe: false, text: 'Perfect, lead the way.'),
      ChatMessage.text(id: 'pr2', fromMe: false, text: 'Is the path buggy-friendly?'),
    ],
  );
  return threads;
}

const List<ChatMessage> kPhotosMessage = <ChatMessage>[
  ChatMessage.photos(id: 'photos'),
];

// ---------------------------------------------------------------------- map
const List<MapSpot> kMapSpots = <MapSpot>[
  MapSpot(friendId: 'priya', x: 0.53, y: 0.295, label: '7 min'),
  MapSpot(friendId: 'marcus', x: 0.30, y: 0.415, label: '6 min'),
  MapSpot(friendId: 'tola', x: 0.66, y: 0.455, label: '6 min'),
  MapSpot(
    friendId: 'callum',
    x: 0.20,
    y: 0.555,
    bubble: 'Still warm. Better be quick.',
  ),
  MapSpot(friendId: 'you', x: 0.39, y: 0.60, label: 'You'),
  MapSpot(friendId: 'leo', x: 0.14, y: 0.695, label: '6 min'),
  MapSpot(
    friendId: 'mina',
    x: 0.75,
    y: 0.695,
    label: '5 min',
  ),
  MapSpot(
    friendId: 'joan',
    x: 0.47,
    y: 0.775,
    bubble: 'Same again today?',
    badgeCount: 1,
  ),
];

const List<String> kMapFreeFriends = <String>['priya', 'marcus', 'tola'];
