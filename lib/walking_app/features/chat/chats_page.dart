import 'package:material_ui/material_ui.dart';

import '../../art/avatar_painter.dart';
import '../../art/avatar_spec.dart';
import '../../art/badge_painter.dart';
import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../leaderboard/leaderboard_view.dart';

class ChatsPage extends StatelessWidget {
  const ChatsPage({
    super.key,
    required this.app,
    required this.onOpenChat,
  });

  final AppState app;
  final ValueChanged<String> onOpenChat;

  @override
  Widget build(BuildContext context) {
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(top: safeTop + 6),
      child: ListView(
        padding: EdgeInsets.only(
          bottom: safeBottom + kNavBottomGap + kNavHeight + 22,
        ),
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Chats',
                    key: const ValueKey<String>('chats-title'),
                    style: appText(32, 800, height: 1.08, letterSpacing: -0.8),
                  ),
                ),
                PressableScale(
                  key: const ValueKey<String>('chats-new'),
                  scale: 0.9,
                  semanticLabel: 'New chat',
                  onTap: () {
                    Haptics.tap();
                    app.showToast('Pick a friend on the map to start a walk');
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.lime,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 28,
                      color: Palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 106,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                _Story(
                  friendId: 'you',
                  name: 'You',
                  spec: youAvatar,
                  wornBadgeId: app.wornBadgeId,
                  isYou: true,
                  onTap: () {
                    Haptics.tap();
                    app.showToast(
                      app.wornBadgeId == null
                          ? 'Wear a badge from the leaderboard tray'
                          : 'Wearing ${badgeById(app.wornBadgeId!).name}',
                    );
                  },
                ),
                for (final String id in const <String>['joan', 'marcus', 'priya', 'callum', 'mina', 'tola'])
                  _Story(
                    friendId: id,
                    name: friendById(id).name,
                    spec: friendById(id).avatar,
                    onTap: () => onOpenChat(id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final ChatPreview p in kChatPreviews)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: _ChatCard(
                key: ValueKey<String>('chat-card-${p.friendId}'),
                preview: p,
                unread: app.unread[p.friendId] ?? 0,
                onTap: () => onOpenChat(p.friendId),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
            child: Row(
              children: <Widget>[
                Text('Free near you', style: appText(19, 800, height: 1.1)),
                const SizedBox(width: 8),
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4FCB6B),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          for (final ChatPreview p in kFreeNearby)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: _ChatCard(
                key: ValueKey<String>('chat-card-${p.friendId}'),
                preview: p,
                unread: app.unread[p.friendId] ?? 0,
                onTap: () => onOpenChat(p.friendId),
              ),
            ),
        ],
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({
    required this.friendId,
    required this.name,
    required this.spec,
    required this.onTap,
    this.wornBadgeId,
    this.isYou = false,
  });

  final String friendId;
  final String name;
  final AvatarSpec spec;
  final VoidCallback onTap;
  final String? wornBadgeId;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final bool hasRing = !isYou;
    return PressableScale(
      key: ValueKey<String>('story-$friendId'),
      scale: 0.94,
      onTap: onTap,
      semanticLabel: '$name story',
      child: SizedBox(
        width: 82,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 68,
              height: 68,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned.fill(
                    child: Container(
                      padding: EdgeInsets.all(hasRing ? 3 : 0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasRing ? const Color(0xFF2E97F5) : Palette.field,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: ClipOval(
                          child: Container(
                            color: isYou
                                ? const Color(0xFFF0F1F6)
                                : const Color(0xFFDCEBCF),
                            alignment: Alignment.bottomCenter,
                            child: OverflowBox(
                              maxHeight: 82,
                              alignment: Alignment.bottomCenter,
                              child: AvatarView(spec: spec, width: 74),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isYou)
                    Positioned(
                      right: -2,
                      bottom: 0,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Palette.ink,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (wornBadgeId != null && wornBadgeId!.isNotEmpty)
                    Positioned(
                      right: 2,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: BadgeView(
                          id: wornBadgeId!,
                          size: 19,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              name,
              maxLines: 1,
              style: appText(
                13.5,
                isYou ? 700 : 600,
                height: 1.1,
                color: Palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatCard extends StatelessWidget {
  const _ChatCard({
    super.key,
    required this.preview,
    required this.unread,
    required this.onTap,
  });

  final ChatPreview preview;
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Friend friend = friendById(preview.friendId);
    final bool hasUnread = unread > 0;
    return PressableScale(
      scale: 0.975,
      semanticLabel: 'Chat with ${friend.name}',
      onTap: () {
        Haptics.tap();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF1B1D2A).withValues(alpha: 0.045),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 62,
              height: 62,
              child: ClipOval(
                child: Container(
                  color: const Color(0xFFEDEFF5),
                  alignment: Alignment.bottomCenter,
                  child: OverflowBox(
                    maxHeight: 74,
                    alignment: Alignment.bottomCenter,
                    child: AvatarView(spec: friend.avatar, width: 66),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          friend.name,
                          style: appText(19, 800, height: 1.15),
                        ),
                      ),
                      Text(
                        preview.timeLabel,
                        style: appText(
                          14.5,
                          hasUnread ? 600 : 500,
                          color: hasUnread
                              ? Palette.ink
                              : const Color(0xFF9396A1),
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          preview.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: appText(
                            15,
                            hasUnread ? 600 : 500,
                            color: hasUnread
                                ? Palette.ink
                                : const Color(0xFF8E919C),
                            height: 1.28,
                          ),
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          margin: const EdgeInsets.only(left: 8, bottom: 1),
                          width: 23,
                          height: 23,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF5A2A),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unread',
                            style: appText(12.5, 800, color: Colors.white, height: 1.0),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
