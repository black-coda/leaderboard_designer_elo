import 'package:material_ui/material_ui.dart';

import '../art/avatar_spec.dart';

enum Period { week, month, year }

extension PeriodX on Period {
  String get label => switch (this) {
    Period.week => 'Week',
    Period.month => 'Month',
    Period.year => 'Year',
  };
}

class Friend {
  const Friend({
    required this.id,
    required this.name,
    required this.avatar,
    required this.columnColor,
    required this.columnInk,
    required this.weekKm,
    required this.monthKm,
    required this.yearKm,
  });

  final String id;
  final String name;
  final AvatarSpec avatar;
  final Color columnColor;
  final Color columnInk;
  final double weekKm;
  final double monthKm;
  final double yearKm;

  bool get isYou => id == 'you';

  double kmFor(Period p) => switch (p) {
    Period.week => weekKm,
    Period.month => monthKm,
    Period.year => yearKm,
  };
}

class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.dateLabel,
    required this.earned,
  });

  final String id;
  final String name;
  final String description;
  final String dateLabel;
  final bool earned;
}

class ShopItemDef {
  const ShopItemDef({
    required this.id,
    required this.name,
    required this.priceKm,
    required this.priceLabel,
  });

  final String id;
  final String name;
  final double priceKm;
  final String priceLabel;
}

enum ChatMessageKind { text, sticker, badge, photos }

class ChatMessage {
  const ChatMessage.text({
    required this.id,
    required this.fromMe,
    required this.text,
  }) : kind = ChatMessageKind.text,
       badgeId = null;

  const ChatMessage.sticker({required this.id, required this.fromMe})
    : kind = ChatMessageKind.sticker,
      text = '',
      badgeId = null;

  const ChatMessage.badge({
    required this.id,
    required this.fromMe,
    required this.badgeId,
  }) : kind = ChatMessageKind.badge,
       text = '';

  const ChatMessage.photos({required this.id})
    : kind = ChatMessageKind.photos,
      fromMe = false,
      text = '',
      badgeId = null;

  final String id;
  final bool fromMe;
  final ChatMessageKind kind;
  final String text;
  final String? badgeId;
}

class ChatThread {
  ChatThread({required this.friendId, required this.messages, required this.replies});

  final String friendId;
  final List<ChatMessage> messages;
  final List<ChatMessage> replies;
  int nextReply = 0;
}

class ChatPreview {
  const ChatPreview({
    required this.friendId,
    required this.timeLabel,
    required this.preview,
    this.unread = 0,
    this.freeIn,
  });

  final String friendId;
  final String timeLabel;
  final String preview;
  final int unread;
  final String? freeIn;
}

class MapSpot {
  const MapSpot({
    required this.friendId,
    required this.x,
    required this.y,
    this.label,
    this.bubble,
    this.badgeCount,
  });

  final String friendId;
  final double x;
  final double y;
  final String? label;
  final String? bubble;
  final int? badgeCount;
}
