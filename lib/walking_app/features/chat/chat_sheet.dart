import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart' hide Springs;

import '../../art/avatar_painter.dart';
import '../../art/avatar_spec.dart';
import '../../art/badge_painter.dart';
import '../../core/haptics.dart';
import '../../core/motion.dart';
import '../../core/springs.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// Floating chat sheet over the current page (kept inside the Demo Stack so
/// the friend avatar visually "peeks" over the top edge with no Hero).
class ChatOverlay extends StatefulWidget {
  const ChatOverlay({
    super.key,
    required this.app,
    required this.friendId,
    required this.onClose,
    required this.youSlotKey,
  });

  final AppState app;

  /// Non-null while a conversation should be presented.
  final String? friendId;
  final VoidCallback onClose;

  /// Slot on the big "You" avatar where the worn badge sits (for the badge chip).
  final GlobalKey? youSlotKey;

  @override
  State<ChatOverlay> createState() => ChatOverlayState();
}

class ChatOverlayState extends State<ChatOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _extent;
  late final AnimationController _react;
  late final AnimationController _dragReturn;
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  final GlobalKey _sheetKey = GlobalKey();

  String? _currentId;
  bool _keyboard = false;
  bool _typing = false;
  bool _shift = false;
  bool _symbols = false;
  double _dragChipDx = 0;
  double _dragChipDy = 0;
  bool _draggingChip = false;
  int _replySerial = 0;
  int _sendSerial = 0;
  final List<Timer> _timers = <Timer>[];
  double _travel = 700;

  @override
  void initState() {
    super.initState();
    _extent = AnimationController.unbounded(vsync: this, value: 0);
    _react = AnimationController.unbounded(vsync: this, value: 1);
    _dragReturn = AnimationController.unbounded(vsync: this, value: 0);
    _text.addListener(_onTextChanged);
    widget.app.addListener(_onAppChanged);
    if (widget.friendId != null) {
      _currentId = widget.friendId;
    }
  }

  void _onAppChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant ChatOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final String? id = widget.friendId;
    if (id != null) {
      final bool changed = _currentId != id;
      _currentId = id;
      if (changed) {
        _keyboard = false;
        _typing = false;
        _cancelTimers();
        _text.clear();
        _dragChipDx = 0;
        _dragChipDy = 0;
      }
      _openSheet();
    } else if (oldWidget.friendId != null) {
      _cancelTimers();
      _setTyping(false);
      _focus.unfocus();
      _closeSheet();
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  bool get _reduce => mounted && reduceMotionOf(context);

  void _openSheet() {
    final bool reduce = _reduce;
    if (reduce) {
      _extent.value = 1;
    } else {
      retargetSpring(_extent, 1, Springs.sheet);
    }
  }

  void _closeSheet() {
    final bool reduce = _reduce;
    if (reduce) {
      _extent.value = 0;
    } else {
      retargetSpring(_extent, 0, Springs.sheet);
    }
  }

  void _cancelTimers() {
    for (final Timer t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  @override
  void dispose() {
    _cancelTimers();
    widget.app.removeListener(_onAppChanged);
    _text.removeListener(_onTextChanged);
    _text.dispose();
    _focus.dispose();
    _extent.dispose();
    _react.dispose();
    _dragReturn.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- messaging
  ChatThread get _thread => widget.app.threads[_currentId]!;

  Friend get _friend => friendById(_currentId!);

  void _sendText() {
    final String value = _text.text.trim();
    if (value.isEmpty || _currentId == null) return;
    Haptics.tap();
    widget.app.addMessage(
      _currentId!,
      ChatMessage.text(
        id: 'out-${_sendSerial++}',
        fromMe: true,
        text: value,
      ),
    );
    _text.clear();
    _scheduleReply(badge: false);
  }

  void _sendBadge(String badgeId) {
    if (_currentId == null) return;
    Haptics.snap();
    widget.app.addMessage(
      _currentId!,
      ChatMessage.badge(
        id: 'outb-${_sendSerial++}',
        fromMe: true,
        badgeId: badgeId,
      ),
    );
    _scheduleReply(badge: true);
  }

  ChatMessage _nextReply({required bool badge}) {
    final ChatThread thread = _thread;
    if (thread.friendId == 'callum') {
      if (badge) {
        // "Of course I did." followed by the photo collage.
        final int idx = thread.nextReply.clamp(0, thread.replies.length - 1);
        final ChatMessage msg = thread.replies[1];
        thread.nextReply = math.max(thread.nextReply, 2);
        if (idx < thread.replies.length) {
          return ChatMessage.text(id: 'rep-${_replySerial++}', fromMe: false, text: msg.text);
        }
        return const ChatMessage.text(
          id: 'rep-badge',
          fromMe: false,
          text: 'Of course I did.',
        );
      }
      // First text reaction is "Get in! That deserves a snack.", then "Of course I did.", then photos.
      if (thread.nextReply == 0) {
        thread.nextReply = 1;
        return ChatMessage.text(
          id: 'rep-${_replySerial++}',
          fromMe: false,
          text: thread.replies[0].text,
        );
      }
      if (thread.nextReply == 1) {
        thread.nextReply = 2;
        return ChatMessage.text(
          id: 'rep-${_replySerial++}',
          fromMe: false,
          text: thread.replies[1].text,
        );
      }
    }
    final List<ChatMessage> replies = thread.replies;
    if (replies.isEmpty) {
      return ChatMessage.text(
        id: 'rep-${_replySerial++}',
        fromMe: false,
        text: 'Give me a sec, I’m on my way!',
      );
    }
    final ChatMessage base = replies[thread.nextReply % replies.length];
    thread.nextReply++;
    return ChatMessage.text(
      id: 'rep-${_replySerial++}',
      fromMe: false,
      text: base.text,
    );
  }

  void _scheduleReply({required bool badge}) {
    if (_currentId == null) return;
    final bool callum = _currentId == 'callum';
    // 1) typing indicator appears shortly after sending
    _timers.add(
      Timer(const Duration(milliseconds: 520), () {
        if (!mounted || widget.friendId == null) return;
        _setTyping(true);
        Haptics.light();
      }),
    );
    // 2) reply arrives
    _timers.add(
      Timer(Duration(milliseconds: callum ? 1500 : 1300), () {
        if (!mounted || widget.friendId == null) return;
        final ChatMessage reply = _nextReply(badge: badge);
        widget.app.addMessage(_currentId!, reply, incoming: false);
        _setTyping(false);
        _bumpAvatar();
        // Callum follows up with a photo collage after his second reply.
        if (callum && _sendSerial >= 1 && (reply.text == 'Of course I did.' || badge)) {
          _timers.add(
            Timer(const Duration(milliseconds: 650), () {
              if (!mounted || widget.friendId == null) return;
              widget.app.addMessage(
                _currentId!,
                ChatMessage.photos(id: 'photos-${_replySerial++}'),
              );
              _bumpAvatar();
            }),
          );
        }
      }),
    );
  }

  void _setTyping(bool value) {
    if (_typing == value || !mounted) return;
    setState(() => _typing = value);
  }

  /// Scripted reaction: the peeking avatar tilts and squashes on spring.
  void _bumpAvatar() {
    if (_reduce) return;
    _react.value = 0;
    _react.animateWith(
      SpringSimulation(Springs.bouncy, 0, 1, 2.4),
    );
  }

  // ------------------------------------------------------------- keyboard
  List<String> get _suggestions {
    final String raw = _text.text;
    final int sel = _text.selection.baseOffset >= 0
        ? _text.selection.baseOffset
        : raw.length;
    final String upto = raw.substring(0, sel.clamp(0, raw.length));
    final RegExpMatch? m = RegExp(r"[A-Za-z']+$").firstMatch(upto);
    if (m == null) return const <String>['Fancy', 'Morning', "I'm"];
    final String word = m.group(0)!.toLowerCase();
    const List<String> dict = <String>[
      'the',
      'thank',
      'thanks',
      'that',
      'this',
      'today',
      'tomorrow',
      'think',
      'then',
      'there',
      'together',
      'time',
    ];
    final List<String> matches = dict
        .where((String w) => w.startsWith(word) && w != word)
        .take(3)
        .toList();
    if (matches.isNotEmpty) return matches;
    return const <String>['Fancy', 'Morning', "I'm"];
  }

  void _onKey(String label) {
    final int sel = _text.selection.baseOffset < 0
        ? _text.text.length
        : _text.selection.baseOffset;
    final String before = _text.text.substring(0, sel.clamp(0, _text.text.length));
    final String after = _text.text.substring(sel.clamp(0, _text.text.length));
    final String insert = (_shift && !_symbols) ? label.toUpperCase() : label;
    _text.value = TextEditingValue(
      text: '$before$insert$after',
      selection: TextSelection.collapsed(offset: before.length + insert.length),
    );
    if (_shift) setState(() => _shift = false);
  }

  void _backspace() {
    final int sel = _text.selection.baseOffset < 0
        ? _text.text.length
        : _text.selection.baseOffset;
    if (sel <= 0) return;
    final String before = _text.text.substring(0, sel);
    final String after = _text.text.substring(sel);
    final String clipped = before.substring(0, before.length - 1);
    _text.value = TextEditingValue(
      text: '$clipped$after',
      selection: TextSelection.collapsed(offset: clipped.length),
    );
  }

  void _applySuggestion(String s) {
    final String raw = _text.text;
    final RegExpMatch? m = RegExp(r"[A-Za-z']+$").firstMatch(raw);
    if (m == null) {
      _text.value = TextEditingValue(
        text: '${raw.isNotEmpty && !raw.endsWith(' ') ? '$raw ' : raw}$s ',
        selection: TextSelection.collapsed(
          offset: '${raw.isNotEmpty && !raw.endsWith(' ') ? '$raw ' : raw}$s '.length,
        ),
      );
    } else {
      final String prefix = raw.substring(0, m.start);
      final String next = '$prefix$s ';
      _text.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  // ------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final double screenH = MediaQuery.sizeOf(context).height;
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool reduce = reduceMotionOf(context);
    final double chatTop = safeTop + 36;
    _travel = screenH - chatTop + 24;
    final String? id = _currentId;

    return AnimatedBuilder(
      animation: _extent,
      builder: (BuildContext context, Widget? _) {
        final double e = _extent.value.clamp(0.0, 1.0);
        final bool active = id != null && (e > 0.015 || widget.friendId != null);
        if (!active) return const SizedBox.shrink();
        final double scrim = (e * 0.40).clamp(0.0, 1.0);
        final double dy = (1 - e) * _travel;
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: IgnorePointer(
                ignoring: e < 0.3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Haptics.tap();
                    widget.onClose();
                  },
                  child: BackdropFilter(
                    filter: ColorFilter.mode(
                      Colors.transparent,
                      BlendMode.srcOver,
                    ),
                    child: Container(
                      color: const Color(0xFF17181F).withValues(alpha: scrim),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: chatTop,
              bottom: 0,
              child: Transform.translate(
                offset: Offset(0, dy),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Palette.chatBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: const Color(0xFF101118).withValues(alpha: 0.16),
                          blurRadius: 30,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: _buildSheetBody(
                      context: context,
                      id: id,
                      safeBottom: safeBottom,
                      reduce: reduce,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSheetBody({
    required BuildContext context,
    required String id,
    required double safeBottom,
    required bool reduce,
  }) {
    final Friend friend = _friend;
    final ChatThread thread = _thread;
    final List<ChatMessage> messages = thread.messages;
    final bool hasText = _text.text.trim().isNotEmpty;
    final String chipBadge = widget.app.wornBadgeId ?? 'alien';

    return GestureDetector(
      key: _sheetKey,
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // Tapping empty conversation space dismisses the faux keyboard.
        if (_keyboard) {
          setState(() => _keyboard = false);
          _focus.unfocus();
        }
      },
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              // header
              SizedBox(
                height: 86,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (DragUpdateDetails d) {
                    final double next =
                        _extent.value + (d.primaryDelta ?? 0) / _travel;
                    _extent.stop();
                    _extent.value = next.clamp(0.0, 1.0);
                  },
                  onVerticalDragEnd: (DragEndDetails d) {
                    final double v = d.primaryVelocity ?? 0;
                    if (v > 260 || _extent.value < 0.72) {
                      widget.onClose();
                    } else {
                      _openSheet();
                    }
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned(
                        top: 9,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD2D4DE),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        top: -22,
                        child: _ReactingAvatar(
                          spec: friend.avatar,
                          reaction: _react,
                          happy: _typing,
                          reduce: reduce,
                        ),
                      ),
                      Positioned(
                        left: 116,
                        top: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              friend.name,
                              style: appText(22, 800, height: 1.05),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _statusLine(friend),
                              style: appText(13, 600, color: Palette.inkSoft, height: 1.05),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 16,
                        top: 23,
                        child: PressableScale(
                          key: const ValueKey<String>('chat-close'),
                          onTap: () {
                            Haptics.tap();
                            widget.onClose();
                          },
                          semanticLabel: 'Close chat',
                          child: Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Palette.field,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 26,
                              color: Palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                  itemCount: messages.length + (_typing ? 1 : 0),
                  itemBuilder: (BuildContext context, int index) {
                    if (_typing && index == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 4, bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _TypingBubble(),
                        ),
                      );
                    }
                    final int i = messages.length - 1 - (index - (_typing ? 1 : 0));
                    final ChatMessage m = messages[i];
                    return _MessageView(
                      key: ValueKey<String>('msg-${m.id}-$i'),
                      message: m,
                      friend: friend,
                      youWorn: widget.app.wornBadgeId,
                    );
                  },
                ),
              ),
              // input row
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  children: <Widget>[
                    PressableScale(
                      onTap: () {
                        Haptics.tap();
                        widget.app.showToast(
                          '${friend.name} shared a pin: ${friend.name == 'Callum' ? 'east side of the lake' : 'by the park gates'}',
                        );
                      },
                      semanticLabel: 'Share location',
                      child: Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          size: 23,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: GestureDetector(
                                key: const ValueKey<String>('chat-field'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  _focus.requestFocus();
                                  setState(() => _keyboard = true);
                                },
                                child: AbsorbPointer(
                                  child: TextField(
                                    controller: _text,
                                    focusNode: _focus,
                                    readOnly: true,
                                    showCursor: true,
                                    cursorColor: Palette.blue,
                                    cursorWidth: 2,
                                    style: appText(16, 600, height: 1.2),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      hintText: 'Message ${friend.name}',
                                      hintStyle: appText(
                                        15.5,
                                        600,
                                        color: Palette.inkFaint,
                                        height: 1.2,
                                      ),
                                      contentPadding: const EdgeInsets.only(
                                        left: 16,
                                        right: 4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (!hasText) ...<Widget>[
                              const Icon(
                                Icons.attach_file_rounded,
                                size: 21,
                                color: Color(0xFF9A9DA8),
                              ),
                              const SizedBox(width: 2),
                              // draggable badge chip
                              GestureDetector(
                                key: const ValueKey<String>('chat-badge-chip'),
                                behavior: HitTestBehavior.opaque,
                                onPanStart: (DragStartDetails d) {
                                  Haptics.tap();
                                  setState(() {
                                    _draggingChip = true;
                                    _dragChipDx = d.globalPosition.dx;
                                    _dragChipDy = d.globalPosition.dy;
                                  });
                                },
                                onPanUpdate: (DragUpdateDetails d) {
                                  setState(() {
                                    _dragChipDx = d.globalPosition.dx;
                                    _dragChipDy = d.globalPosition.dy;
                                  });
                                },
                                onPanEnd: (DragEndDetails d) {
                                  _finishChipDrag();
                                },
                                onPanCancel: _finishChipDrag,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: SizedBox(
                                    width: 34,
                                    height: 34,
                                    child: BadgeView(id: chipBadge, size: 34),
                                  ),
                                ),
                              ),
                            ],
                            if (hasText)
                              Padding(
                                padding: const EdgeInsets.only(right: 3),
                                child: PressableScale(
                                  key: const ValueKey<String>('chat-send'),
                                  scale: 0.9,
                                  onTap: _sendText,
                                  semanticLabel: 'Send',
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: Palette.blue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_upward_rounded,
                                      size: 24,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // faux keyboard
              AnimatedSize(
                duration: reduce
                    ? kReducedMotionFade
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: _keyboard
                    ? _FauxKeyboard(
                        suggestions: _suggestions,
                        shift: _shift,
                        symbols: _symbols,
                        safeBottom: safeBottom,
                        onKey: _onKey,
                        onBackspace: _backspace,
                        onShift: () => setState(() => _shift = !_shift),
                        onSymbols: () => setState(() {
                          _symbols = !_symbols;
                          _shift = false;
                        }),
                        onSuggestion: _applySuggestion,
                        onSpace: () {
                          _text.value = TextEditingValue(
                            text: '${_text.text} ',
                            selection: TextSelection.collapsed(
                              offset: '${_text.text} '.length,
                            ),
                          );
                        },
                        onReturn: () {
                          if (_text.text.trim().isNotEmpty) {
                            _sendText();
                          } else {
                            setState(() => _keyboard = false);
                            _focus.unfocus();
                          }
                        },
                      )
                    : SizedBox(height: safeBottom > 0 ? safeBottom : 8),
              ),
            ],
          ),
          if (_draggingChip)
            Builder(
              builder: (BuildContext context) {
                final RenderBox? box =
                    _sheetKey.currentContext?.findRenderObject() as RenderBox?;
                if (box == null) return const SizedBox.shrink();
                final Offset local = box.globalToLocal(
                  Offset(_dragChipDx, _dragChipDy),
                );
                final double kbH = _keyboard ? 250 + safeBottom : safeBottom + 62;
                final bool inMessageArea = local.dy < box.size.height - kbH - 30;
                return Positioned(
                  left: local.dx - 38,
                  top: local.dy - 38,
                  child: IgnorePointer(
                    child: Transform.scale(
                      scale: inMessageArea ? 1.34 : 1.0,
                      child: Transform.rotate(
                        angle: -0.08,
                        child: SizedBox(
                          width: 76,
                          height: 76,
                          child: BadgeView(id: chipBadge, size: 76),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _finishChipDrag() {
    if (!_draggingChip) return;
    final RenderBox? box =
        _sheetKey.currentContext?.findRenderObject() as RenderBox?;
    final bool wasDragging = _draggingChip;
    setState(() {
      _draggingChip = false;
    });
    if (!wasDragging || box == null) return;
    final Offset local = box.globalToLocal(Offset(_dragChipDx, _dragChipDy));
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final double kbH = _keyboard ? 250 + safeBottom : safeBottom + 62;
    final bool inMessageArea = local.dy < box.size.height - kbH - 30;
    if (inMessageArea) {
      _sendBadge(widget.app.wornBadgeId ?? 'alien');
    }
  }

  String _statusLine(Friend friend) {
    return switch (friend.id) {
      'callum' => '2 min away · free till 13:00',
      'mina' => '5 min away · free till 12:30',
      'tola' => '6 min away · free till 12:15',
      'priya' => '7 min away · new here',
      'joan' => '9 min away · free till 13:00',
      'leo' => '6 min away · free till 12:45',
      'marcus' => '6 min away · free till 12:20',
      _ => 'Free now',
    };
  }
}

class _ReactingAvatar extends StatelessWidget {
  const _ReactingAvatar({
    required this.spec,
    required this.reaction,
    required this.happy,
    required this.reduce,
  });

  final AvatarSpec spec;
  final Animation<double> reaction;
  final bool happy;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    const double w = 86;
    final double h = w * 0.92;
    return AnimatedBuilder(
      animation: reaction,
      builder: (BuildContext context, Widget? child) {
        final double r = reaction.value;
        final double wave = reduce ? 0.0 : math.sin(math.pi * r.clamp(0.0, 1.3));
        return Transform.translate(
          offset: Offset(0, -6 * wave),
          child: Transform.rotate(
            angle: 0.13 * wave,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(
              scaleX: 1 - 0.08 * wave,
              scaleY: 1 + 0.12 * wave,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
      child: SizedBox(
        width: w,
        height: h,
        child: AvatarView(
          spec: spec,
          width: w,
          mood: happy ? AvatarMood.happy : AvatarMood.normal,
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, Widget? _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Opacity(
                    opacity: (0.35 + 0.65 * (0.5 + 0.5 * math.sin((_c.value * 2 * math.pi) - i * 0.9))).clamp(0.0, 1.0),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF9EA1AC),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    super.key,
    required this.message,
    required this.friend,
    required this.youWorn,
  });

  final ChatMessage message;
  final Friend friend;
  final String? youWorn;

  @override
  Widget build(BuildContext context) {
    switch (message.kind) {
      case ChatMessageKind.sticker:
        return Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AvatarView(spec: friend.avatar, width: 86, mood: AvatarMood.happy),
          ),
        );
      case ChatMessageKind.text:
        final bool mine = message.fromMe;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.72,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? Palette.blue : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(mine ? 20 : 7),
                    bottomRight: Radius.circular(mine ? 7 : 20),
                  ),
                ),
                child: Text(
                  message.text,
                  style: appText(
                    16,
                    600,
                    color: mine ? Colors.white : Palette.ink,
                    height: 1.24,
                  ),
                ),
              ),
            ),
          ),
        );
      case ChatMessageKind.badge:
        final bool mine = message.fromMe;
        final String id = message.badgeId ?? 'alien';
        final BadgeDef def = badgeById(id);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Transform.rotate(
                  angle: mine ? 0.06 : -0.06,
                  child: SizedBox(
                    width: 108,
                    height: 108,
                    child: BadgeView(
                      id: id,
                      size: 108,
                      // "First steps" sent from You's collection keeps colour.
                      locked: false,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(right: 8, left: 8),
                  child: Text(def.name, style: appText(14, 800, height: 1.1)),
                ),
              ],
            ),
          ),
        );
      case ChatMessageKind.photos:
        return Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 236,
              height: 140,
              child: Stack(
                clipBehavior: Clip.none,
                children: const <Widget>[
                  Positioned(
                    left: 4,
                    top: 18,
                    child: _PhotoCard(
                      angle: 0.07,
                      seed: 1,
                    ),
                  ),
                  Positioned(
                    left: 74,
                    top: 2,
                    child: _PhotoCard(
                      angle: -0.06,
                      seed: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

/// Little hand-drawn "photo" card (sticker style, white frame).
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.angle, required this.seed});

  final double angle;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 142,
        height: 114,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF1B1D2A).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: RepaintBoundary(
            child: CustomPaint(painter: _PhotoPainter(seed)),
          ),
        ),
      ),
    );
  }
}

class _PhotoPainter extends CustomPainter {
  const _PhotoPainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    // sky
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: seed == 1
              ? const <Color>[Color(0xFFBFE8FF), Color(0xFFE8F8FF)]
              : const <Color>[Color(0xFFFFE7C2), Color(0xFFFFF6E4)],
        ).createShader(rect),
    );
    // sun
    canvas.drawCircle(
      Offset(w * (seed == 1 ? 0.78 : 0.2), h * 0.22),
      9,
      Paint()..color = const Color(0xFFFFD34D),
    );
    // distant hill
    final Path hill = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.3, h * 0.44, w * 0.58, h * 0.58)
      ..quadraticBezierTo(w * 0.82, h * 0.68, w, h * 0.56)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFFA8DF7B));
    // path
    final Path path = Path()
      ..moveTo(w * 0.32, h)
      ..quadraticBezierTo(w * 0.48, h * 0.74, w * 0.55, h * 0.58)
      ..lineTo(w * 0.63, h * 0.58)
      ..quadraticBezierTo(w * 0.64, h * 0.78, w * 0.82, h)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFF4E7C8));
    // trees
    final Paint trunk = Paint()..color = const Color(0xFF8B5A2B);
    final Paint leaves = Paint()..color = const Color(0xFF5EBF58);
    for (final double fx in <double>[0.14, 0.88]) {
      canvas.drawRect(
        Rect.fromLTWH(w * fx - 1.6, h * 0.5, 3.2, h * 0.13),
        trunk,
      );
      canvas.drawCircle(Offset(w * fx, h * 0.46), 10, leaves);
    }
    // two little walkers
    void walker(double fx, double fy, Color shirt, Color skin, double s) {
      final Offset c = Offset(w * fx, h * fy);
      canvas.drawOval(
        Rect.fromCenter(center: c + Offset(0, 7 * s), width: 14 * s, height: 16 * s),
        Paint()..color = shirt,
      );
      canvas.drawCircle(c + Offset(0, -5 * s), 6.4 * s, Paint()..color = skin);
      canvas.drawArc(
        Rect.fromCircle(center: c + Offset(0, -6 * s), radius: 7.4 * s),
        math.pi * 1.05,
        math.pi * 0.9,
        false,
        Paint()
          ..color = seed == 1
              ? const Color(0xFFFF8A3D)
              : const Color(0xFF3D7EF0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4 * s
          ..strokeCap = StrokeCap.round,
      );
      final Paint leg = Paint()
        ..color = const Color(0xFF2C2F3A)
        ..strokeWidth = 2.4 * s
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c + Offset(-2.6 * s, 14 * s), c + Offset(-3.6 * s, 22 * s), leg);
      canvas.drawLine(c + Offset(2.6 * s, 14 * s), c + Offset(4.2 * s, 22 * s), leg);
    }

    walker(seed == 1 ? 0.42 : 0.56, 0.66, const Color(0xFFC6F45A), const Color(0xFF8B4A2B), 1.0);
    walker(seed == 1 ? 0.60 : 0.40, 0.72, seed == 1 ? const Color(0xFFFF7A3B) : const Color(0xFF2E97F5), const Color(0xFFF3C29E), 0.86);
    // sparkle
    final Paint spark = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(w * 0.16, h * 0.16), 2.0, spark);
    canvas.drawCircle(Offset(w * 0.86, h * 0.34), 1.6, spark);
  }

  @override
  bool shouldRepaint(covariant _PhotoPainter oldDelegate) => oldDelegate.seed != seed;
}

/// Custom lightweight keyboard so the sheet never pulls the system IME.
class _FauxKeyboard extends StatelessWidget {
  const _FauxKeyboard({
    required this.suggestions,
    required this.shift,
    required this.symbols,
    required this.safeBottom,
    required this.onKey,
    required this.onBackspace,
    required this.onShift,
    required this.onSymbols,
    required this.onSuggestion,
    required this.onSpace,
    required this.onReturn,
  });

  final List<String> suggestions;
  final bool shift;
  final bool symbols;
  final double safeBottom;
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;
  final VoidCallback onShift;
  final VoidCallback onSymbols;
  final ValueChanged<String> onSuggestion;
  final VoidCallback onSpace;
  final VoidCallback onReturn;

  static const List<String> _row1 = <String>[
    'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p',
  ];
  static const List<String> _row2 = <String>[
    'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l',
  ];
  static const List<String> _row3 = <String>[
    'z', 'x', 'c', 'v', 'b', 'n', 'm',
  ];
  static const List<String> _num1 = <String>[
    '1', '2', '3', '4', '5', '6', '7', '8', '9', '0',
  ];
  static const List<String> _num2 = <String>[
    '-', '/', ':', ';', '(', ')', '£', '&', '@',
  ];
  static const List<String> _num3 = <String>['.', ',', '?', '!', "'", '”', '”'];

  @override
  Widget build(BuildContext context) {
    final List<String> r1 = symbols ? _num1 : _row1;
    final List<String> r2 = symbols ? _num2 : _row2;
    final List<String> r3 = symbols ? _num3 : _row3;
    return Container(
      color: Palette.keyboardBg,
      padding: EdgeInsets.only(bottom: safeBottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // suggestion bar
          SizedBox(
            height: 40,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < suggestions.length; i++) ...<Widget>[
                  Expanded(
                    child: GestureDetector(
                      key: ValueKey<String>('key-sugg-$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Haptics.tap();
                        onSuggestion(suggestions[i]);
                      },
                      child: Center(
                        child: Text(
                          suggestions[i],
                          style: appText(16, 600, height: 1.0),
                        ),
                      ),
                    ),
                  ),
                  if (i < suggestions.length - 1)
                    Container(
                      width: 1,
                      height: 18,
                      color: const Color(0xFFCED1DB),
                    ),
                ],
              ],
            ),
          ),
          _KeyRow(
            keys: r1,
            onKey: onKey,
            keyPrefix: 'key-',
          ),
          _KeyRow(
            keys: r2,
            onKey: onKey,
            keyPrefix: 'key-',
            inset: 10,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Row(
              children: <Widget>[
                _KeyCap(
                  key: const ValueKey<String>('key-shift'),
                  width: 44,
                  special: true,
                  onTap: onShift,
                  child: Icon(
                    shift
                        ? Icons.keyboard_capslock_rounded
                        : Icons.keyboard_capslock_outlined,
                    size: 22,
                    color: Palette.ink,
                  ),
                ),
                const SizedBox(width: 4),
                for (final String k in r3)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.2),
                      child: _KeyCap(
                        key: ValueKey<String>('key-$k'),
                        onTap: () => onKey(k),
                        child: Text(
                          shift && !symbols ? k.toUpperCase() : k,
                          style: appText(22, 600, height: 1.0),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                _KeyCap(
                  key: const ValueKey<String>('key-backspace'),
                  width: 44,
                  special: true,
                  onTap: onBackspace,
                  child: const Icon(
                    Icons.backspace_outlined,
                    size: 21,
                    color: Palette.ink,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
            child: Row(
              children: <Widget>[
                _KeyCap(
                  key: const ValueKey<String>('key-123'),
                  width: 72,
                  special: true,
                  onTap: onSymbols,
                  child: Text(
                    symbols ? 'ABC' : '123',
                    style: appText(16, 600, height: 1.0),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _KeyCap(
                    key: const ValueKey<String>('key-space'),
                    onTap: onSpace,
                    child: Text('space', style: appText(15, 600, height: 1.0)),
                  ),
                ),
                const SizedBox(width: 6),
                _KeyCap(
                  key: const ValueKey<String>('key-return'),
                  width: 76,
                  special: true,
                  onTap: onReturn,
                  child: const Icon(
                    Icons.keyboard_return_rounded,
                    size: 22,
                    color: Palette.ink,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 28,
            child: Row(
              children: <Widget>[
                const SizedBox(width: 18),
                GestureDetector(
                  onTap: () {
                    Haptics.tap();
                    onSuggestion('🙂 ');
                  },
                  child: const Icon(
                    Icons.sentiment_satisfied_alt_rounded,
                    size: 21,
                    color: Color(0xFF555965),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Haptics.tap();
                  },
                  child: const Icon(
                    Icons.mic_none_rounded,
                    size: 22,
                    color: Color(0xFF555965),
                  ),
                ),
                const SizedBox(width: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({
    required this.keys,
    required this.onKey,
    required this.keyPrefix,
    this.inset = 0,
  });

  final List<String> keys;
  final ValueChanged<String> onKey;
  final String keyPrefix;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5 + inset * 0.52, vertical: 4),
      child: Row(
        children: <Widget>[
          for (final String k in keys)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.2),
                child: _KeyCap(
                  key: ValueKey<String>('$keyPrefix$k'),
                  height: 43,
                  onTap: () => onKey(k),
                  child: Text(
                    k,
                    style: appText(22, 600, height: 1.0),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap({
    super.key,
    required this.child,
    required this.onTap,
    this.width,
    this.height = 43,
    this.special = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final double? width;
  final double height;
  final bool special;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Haptics.tap();
        onTap();
      },
      child: Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: special ? Palette.keySpecial : Palette.keyCap,
          borderRadius: BorderRadius.circular(8.5),
          boxShadow: special
              ? null
              : <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1B1D2A).withValues(alpha: 0.10),
                    blurRadius: 1.6,
                    offset: const Offset(0, 1.2),
                  ),
                ],
        ),
        child: child,
      ),
    );
  }
}
