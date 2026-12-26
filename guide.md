# Build: Walking app leaderboard, badges and shop (Flutter)

You are implementing a UI animation from a reference clip. Read the whole brief, open the reference links (the keyframe sheet shows the motion frame by frame, with the time on each frame), then build it as a self-contained feature folder with a small demo screen. Match the reference closely. Where the brief and the footage disagree, follow the footage.

## Goal
Build a playful walking app prototype for mobile with hand-drawn style avatars.

## Stack
- Flutter (latest stable) and Dart with null safety, for Android and iOS.
- Built-in animation tools: `AnimationController`, `Ticker`, `SpringSimulation` (`package:flutter/physics.dart`), `CustomPainter`, `GestureDetector`.
- `HapticFeedback` from `package:flutter/services.dart`.
- Fragment shaders (`FragmentProgram`) only if a shader needs them. Draw particles with `CustomPainter`.
- Do not add a third-party package unless the built-in tools cannot do the job. State why if you add one.
- Keep demo data local. No backend.

## What to build, in order
1. **Leaderboard.** A side-scrolling row of tall gradient columns, one per friend. Column height depends on distance, and the avatar stands on top.
2. **Period change.** When the period changes between Week, Month and Year, the columns grow or shrink with springs, the avatars ride along and squash on landing, and the ranks roll to their new numbers.
3. **Badge tray.** A tray at the bottom holds earned badges. Pull it up and it becomes a full sheet where badges float freely like soft bubbles, using simple collision physics. Locked badges are grey. Earned badges are coloured and blink.
4. **Badge focus.** Tap a badge and it grows to the centre while the others are pushed aside. It shows its name, date and a "Wear it" button that flies it onto the avatar.
5. **Chat.** Tap a friend to open a chat sheet. The avatar peeks over the top edge and reacts to messages. A badge can be dragged into the conversation.
6. **Shop.** The shop tab is a striped market stall with items hanging from it. Drag an item onto your large avatar and it snaps into place with a wobble.

Use one set of springs everywhere, light haptics, and shared elements between screens.

## Edge cases
- Respect reduced motion: swap movement for fades.
- Rapid repeated input must not break or queue up the animation.

## Flutter implementation notes
- **Springs:** define all `SpringDescription` values in one file. Drive movement with `AnimationController.unbounded` and `animateWith(SpringSimulation(...))`.
- **Interruption:** when a target changes, start the new simulation from the current value and velocity. Do not reset the controller and do not chain futures.
- **Bubbles:** run the collision physics in one `Ticker` with a clamped time step. Repaint with `CustomPainter` or `Flow`. Do not call `setState` on the whole screen each frame.
- **Shared elements:** `Hero` flies only between page routes, not into a modal bottom sheet. For sheets, use a transparent `PageRoute` or animate the element in an `Overlay`.
- **Sheets:** build the badge and chat sheets so the drag position and release velocity feed the spring.
- **Performance:** Flutter runs Dart animation code on the UI isolate. Keep heavy work off it with `Isolate.run`. Use `RepaintBoundary` around parts that repaint often.
- **Reduced motion:** check `MediaQuery.disableAnimationsOf(context)` and `View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion` (iOS).
- **Touch:** replace hover with press states.

## Done when
- [ ] A period change grows or shrinks the columns with springs, the avatars ride along and squash on landing, and the ranks roll to their new numbers.
- [ ] The tray pulls up into a full sheet where badges float and collide. Locked badges are grey. Earned badges are coloured and blink.
- [ ] A tapped badge grows to the centre, pushes the others aside, shows its name and date, and "Wear it" flies it onto the avatar.
- [ ] A tapped friend opens a chat sheet where the avatar peeks over the top edge and reacts to messages, and a badge can be dragged into the conversation.
- [ ] A shop item dragged onto the large avatar snaps into place with a wobble.
- [ ] Runs at 60fps in profile mode on a real device, with no long work on the UI isolate.
- [ ] Animations are interruptible: a new gesture mid-animation retargets smoothly without jumping.
- [ ] With Reduce Motion on, movement is replaced by fades or instant changes.
- [ ] Side by side with the reference video and keyframes, timing, easing and layout match.
- [ ] `flutter analyze` reports no issues.

## Reference
- Keyframe sheet (frames in order, left to right, top to bottom, each stamped with its time): https://kitesmotion.com/frames/walking-app-leaderboard-badges-and-shop-894897.jpg
- Video (HD): https://video.twimg.com/amplify_video/2134952640811319296/vid/avc1/1300x2812/VoJqC1EM-ppaoYBH.mp4
- Poster frame: https://pbs.twimg.com/media/HaDgHYFXsAAnfiz.jpg?name=large
- Clip page: https://kitesmotion.com/a/walking-app-leaderboard-badges-and-shop-894897
- Original post: https://x.com/Designer_Elo/status/2134952866984894897

## Compare with the original, then fix
1. Open the keyframe sheet and the video before you write code. If you can't open links, say so and ask for the keyframe sheet or the video as an attachment. Don't guess what it looks like.
2. When it runs, capture your build at the times stamped on the sheet and put each frame next to the original.
3. Compare in this order: layout and sizes, colours and materials, what moves and in which direction, timing, easing and overshoot.
4. List every difference, fix the biggest first and compare again. Do at least two rounds, and tell the user what still differs.