import 'dart:async';
import 'dart:isolate';

import 'package:material_ui/material_ui.dart';

import '../art/badge_sprites.dart';
import '../data/demo_data.dart';
import '../data/models.dart';
import '../features/badges/badge_physics.dart';

/// Single source of truth for prototype state shared between tabs and sheets.
class AppState extends ChangeNotifier {
  AppState() {
    _boot();
  }

  int tab = 1; // 0 Map · 1 Leaderboard · 2 Chats · 3 Shop
  Period period = Period.week;

  String? wornBadgeId;
  String? wornShopItemId;

  final Map<String, ChatThread> threads = buildChatThreads();
  final Map<String, int> unread = <String, int>{
    'callum': 0,
    'joan': 1,
    'leo': 0,
    'marcus': 0,
    'mina': 0,
    'tola': 0,
    'priya': 0,
  };

  final BadgeSpriteCache sprites = BadgeSpriteCache();
  List<double>? bubbleSeeds;

  String? toast;

  /// Walking budget available to spend in the shop.
  double get kmToSpend => kBudgetKm;

  Timer? _toastTimer;
  bool _disposed = false;

  int get totalUnread => unread.values.fold(0, (int a, int b) => a + b);

  int get earnedCount => kBadges.where((BadgeDef b) => b.earned).length;

  bool isEarned(String badgeId) => badgeById(badgeId).earned;

  bool isWorn(String badgeId) => wornBadgeId == badgeId;

  Future<void> _boot() async {
    // Heavy-ish prep runs off the UI isolate.
    sprites.warmUp().catchError((Object _) {});
    try {
      final List<double> seeds = await Isolate.run(_bubbleWarmUp);
      if (_disposed) return;
      bubbleSeeds = seeds;
      notifyListeners();
    } catch (_) {
      if (_disposed) return;
      bubbleSeeds = computeBubbleSeeds(
        count: kBadges.length,
        width: 402,
        height: 744,
        top: 80,
        bottom: 182,
        radii: <double>[
          for (final BadgeDef b in kBadges) kBadgeRadii[b.id] ?? 40,
        ],
      );
      notifyListeners();
    }
  }

  void setTab(int index) {
    if (tab == index) return;
    tab = index;
    notifyListeners();
  }

  void setPeriod(Period next) {
    if (period == next) return;
    period = next;
    notifyListeners();
  }

  void wearBadge(String? badgeId) {
    if (wornBadgeId == badgeId) return;
    wornBadgeId = badgeId;
    notifyListeners();
  }

  void toggleShopItem(String itemId) {
    wornShopItemId = wornShopItemId == itemId ? null : itemId;
    notifyListeners();
  }

  void markRead(String friendId) {
    if ((unread[friendId] ?? 0) == 0) return;
    unread[friendId] = 0;
    notifyListeners();
  }

  void addMessage(String friendId, ChatMessage message, {bool incoming = false}) {
    final ChatThread? thread = threads[friendId];
    if (thread == null) return;
    thread.messages.add(message);
    if (incoming && (unread[friendId] ?? 0) >= 0) {
      // Only counts as unread while the sheet is closed; the chat sheet marks
      // it read right after delivery.
      unread[friendId] = (unread[friendId] ?? 0) + 1;
    }
    notifyListeners();
  }

  void showToast(String message) {
    toast = message;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 1900), () {
      if (_disposed) return;
      toast = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _toastTimer?.cancel();
    sprites.dispose();
    super.dispose();
  }
}

/// Top-level so the closure sent to [Isolate.run] captures nothing unsendable.
List<double> _bubbleWarmUp() {
  return computeBubbleSeeds(
    count: kBadges.length,
    width: 402,
    height: 744,
    top: 80,
    bottom: 182,
    radii: <double>[for (final BadgeDef b in kBadges) kBadgeRadii[b.id] ?? 40],
  );
}
