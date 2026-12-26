# Walk Together — a playful walking-app prototype (Flutter)

A self-contained, backend-free Flutter prototype of the playful walking app in
[the reference clip](https://kitesmotion.com/a/walking-app-leaderboard-badges-and-shop-894897)
([video](https://video.twimg.com/amplify_video/2134952640811319296/vid/avc1/1300x2812/VoJqC1EM-ppaoYBH.mp4)).

Five connected scenes — a spring-loaded **leaderboard**, a floating **badge**
field, **chats** with an in-app keyboard, a striped market-stall **shop**, and
an illustrated **map** — all sharing one `AppState`. Every avatar, badge,
shop item, map tile and piece of scenery is drawn procedurally with
`CustomPainter`: there are no image assets and no third-party animation,
physics or state-management packages.

[![Watch the interaction demo](docs/media/poster_leaderboard.png)](docs/media/walk_demo.mp4)

**▶ Watch the 70-second interaction demo:** [`docs/media/walk_demo.mp4`](docs/media/walk_demo.mp4) (3.2 MB, H.264)
**· Animated GIF preview:** [`docs/media/walk_demo.gif`](docs/media/walk_demo.gif) (6.7 MB)

## Contents

- [What the app does](#what-the-app-does)
- [Demo video & screenshots](#demo-video--screenshots)
- [Running the app](#running-the-app)
- [Testing](#testing)
- [Regenerating the demo video](#regenerating-the-demo-video)
- [Project structure](#project-structure)
- [How it works](#how-it-works)
- [Performance](#performance)
- [Visual comparison with the reference](#visual-comparison-with-the-reference)
- [Dependencies & assets](#dependencies--assets)

## What the app does

| Scene | Interactions |
| --- | --- |
| **Leaderboard** | Side-scrolling sky with seven tall gradient columns, one per friend, each topped with a hand-drawn avatar. Switching `Week / Month / Year` springs the columns and avatars to their new heights, ranks roll to their new numbers and the header subtitle updates (e.g. *"You're 6th · 0.4 km behind Callum"*). |
| **Badges sheet** | A collapsed white tray on the leaderboard holds die-cut badge stickers (4 of 9 earned). Pull it up and it becomes a full floating-bubble field. Tap **First steps** to focus it: neighbours peek from the sides, locked badges appear greyed with a progress bar and *"Not yet"*, and the shuffle button re-seeds the field. **Wear it** closes the sheet and arcs the badge across the screen on a bouncy spring onto your avatar's bucket hat. |
| **Chats** | Conversation list with unread badge counts. Tapping a friend opens a chat sheet where their avatar peeks over the top edge and reacts. Includes an in-app illustrated keyboard, a typing indicator, canned replies, and a draggable badge chip: pull the badge into the conversation to send a badge card, after which the friend replies with a photo collage. |
| **Shop** | A striped market stall with scalloped awning, hanging bulbs, a wooden counter and five draggable/tappable items with price tags. With an 11.6 km walking budget, items snap onto your large avatar with a wobble (shades, bow, stars, hearts). The 14 km headphones are rejected with *"2.4 km short"*. Accessories persist on your avatar in the leaderboard and badge sheet. |
| **Map** | An illustrated neighbourhood map with roads, park, lake and bobbing friend markers. Includes the *"I'm free ↔ Just looking"* pill, the *"You"* pill, speech bubbles, a compass toast, and friend cards that open the chat sheet. |

All five tabs share one `AppState` (`ChangeNotifier`), so a badge worn in the
Badges sheet shows up on your avatar on the leaderboard, in the chat sheet and
on the shop avatar.

## Demo video & screenshots

The demo video is a real recording of the app running on an iPhone 17 Pro
simulator (iOS 26.4), driven end-to-end by
[`integration_test/video_flow_test.dart`](integration_test/video_flow_test.dart).
It walks through every interaction in the app at human pace:

| Time | What happens |
| --- | --- |
| 0:00 – 0:10 | Leaderboard opens on Week; tap Month, Year, then back to Week — columns grow/shrink on springs, avatars squash on landing, rank numbers roll. |
| 0:11 – 0:33 | Open the badge tray into the floating bubble field, shuffle the layout, close and focus **First steps**, hop to the neighbouring **Early bird**, drop back to the floating field, then focus **First steps** again and tap **Wear it** — the badge flies in an arc onto the hat. |
| 0:34 – 0:49 | Chats list → open Callum → in-app keyboard → type "hi" → send → typing indicator and reply → drag the badge chip into the conversation to send a badge card → friend replies with photos → close the chat. |
| 0:50 – 1:01 | Shop: try on shades, get rejected on the 14 km headphones with "2.4 km short", then swap through bow, stars and hearts; each snaps on with a wobble. |
| 1:02 – 1:10 | Map: friend markers, speech bubbles, the "You" pill and the compass toast. |

Frames extracted from the recording (full resolution 720 × 1566):

| Leaderboard | Badges focus | Chat |
| --- | --- | --- |
| <img src="docs/media/poster_leaderboard.png" width="260" alt="Leaderboard on Week with badge tray"> | <img src="docs/media/poster_badges.png" width="260" alt="Badge sheet with First steps focused"> | <img src="docs/media/poster_chat.png" width="260" alt="Chat with Callum after sending a badge"> |
| **Shop** | **Map** | **Live GIF** |
| <img src="docs/media/poster_shop.png" width="260" alt="Shop with headphones rejected"> | <img src="docs/media/poster_map.png" width="260" alt="Illustrated map"> | <img src="docs/media/walk_demo.gif" width="260" alt="Animated preview of the demo"> |

A further 28 state-by-state PNGs — rendered straight from the app's root
`RepaintBoundary` at 3× by [`integration_test/demo_flow_test.dart`](integration_test/demo_flow_test.dart)
— live in [`reference/mine/`](reference/mine), next to the reference stills in
`reference/hi/`, `reference/frames/` and `reference/keyframes.jpg`.

## Running the app

### Requirements

- Flutter **3.50+** (stable channel) with Dart **3.14+** (bundled SDK constraint: `^3.14.3`)
- Xcode with an iOS simulator, or Android Studio with an Android emulator/device
- The project targets **Android and iOS**; there is no backend and no API key

### Quick start

```bash
flutter pub get
flutter run                  # choose an iOS simulator, Android emulator or device
flutter analyze              # static analysis: no issues
flutter test                 # 9 widget/unit tests
```

The app boots directly into the prototype (`WalkingDemoApp` → `DemoScreen`);
there is no login or onboarding. To pick a device explicitly:

```bash
flutter devices
flutter run -d <device-id>
```

## Testing

| Command | What it does |
| --- | --- |
| `flutter test` | 9 fast tests: `test/widget_test.dart` (7 widget tests covering leaderboard periods, badge tray/focus/wear, shop try-on/reject, chat send/typing/reply, map/chat) and `test/badge_seeds_test.dart` (2 unit tests for deterministic, non-overlapping bubble seeds). |
| `flutter analyze` | Runs `flutter_lints` over the whole project. |
| `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/demo_flow_test.dart -d <device-id>` | Drives every scene on a live simulator/device and writes the 28 comparison PNGs to `reference/mine/` (override with `--dart-define=SHOTS_DIR=/some/dir`). |
| `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/video_flow_test.dart -d <device-id>` | Drives the same flow at human pace with no screenshot writes — used to record the demo video. |
| `flutter drive --profile --no-dds --driver=test_driver/perf_driver.dart --target=integration_test/perf_test.dart -d emulator-5554` | Runs the frame-timing probe and writes summaries to `/tmp/perf_response.json`. |

Notes:

- On the iOS simulator the app process can write to host paths directly, which
  is why `demo_flow_test.dart` renders PNGs straight from the root
  `RepaintBoundary` (`toImage(pixelRatio: 3.0)`). The built-in
  `IntegrationTestWidgetsFlutterBinding.takeScreenshot` returns stale UIKit
  snapshots for Metal layers on the iOS simulator.
- `demo_flow_test.dart` deletes old `*.png` files (not `ref_*`) from the shots
  folder before it starts.
- In a `flutter drive` live binding, frames and animations only advance inside
  `tester.pump(...)`, so the tests use a `settle(ms)` helper that pumps in 40 ms
  slices instead of `Future.delayed`; pumps are also how they wait for springs
  to settle before asserting or capturing.

## Regenerating the demo video

The checked-in video was recorded with the iOS simulator's screen recorder
while `integration_test/video_flow_test.dart` drove the app. On macOS with a
booted iOS simulator and `ffmpeg` installed:

```bash
# 1. Record the simulator while the integration test drives the app.
xcrun simctl io booted recordVideo --codec=h264 --force /tmp/walk_raw.mp4 &
REC_PID=$!
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/video_flow_test.dart \
  -d <simulator-udid>
kill -INT "$REC_PID"      # wait for "Recording completed"

# 2. Encode the shareable MP4 (720 × 1566, 30 fps, H.264, fast-start).
ffmpeg -i /tmp/walk_raw.mp4 -an \
  -vf "scale=720:-2:flags=lanczos,fps=30" \
  -c:v libx264 -preset slow -crf 23 -profile:v high -level 4.0 \
  -pix_fmt yuv420p -movflags +faststart docs/media/walk_demo.mp4

# 3. Optional: compact animated GIF preview.
ffmpeg -i docs/media/walk_demo.mp4 \
  -vf "fps=12,scale=360:-1:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=128:stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
  docs/media/walk_demo.gif
```

Tip: start `recordVideo` only after `flutter drive` logs
*"Connected to Flutter application"* to avoid recording the Xcode build and
app-launch splash; otherwise trim the start with `ffmpeg -ss`.

## Project structure

```text
.
├── lib/
│   ├── main.dart                              # WalkingDemoApp: MaterialApp, edge-to-edge bars, theme
│   └── walking_app/
│       ├── demo_screen.dart                   # owns AppState; Stack of kept-alive pages, bottom nav,
│       │                                      #   badge sheet host, chat overlay, badge flight, toast
│       ├── core/
│       │   ├── springs.dart                   # all SpringDescription values + retargetSpring()
│       │   ├── motion.dart                    # reduceMotionOf(context), kReducedMotionFade
│       │   ├── haptics.dart                   # thin HapticFeedback wrapper (disabled in tests)
│       │   └── theme.dart                     # Palette, appText() with Nunito variations, ThemeData
│       ├── state/app_state.dart               # shared mutable state, unread counts, sprite/seed warm-up
│       ├── data/
│       │   ├── models.dart                    # Friend, BadgeDef, ShopItemDef, ChatThread, MapSpot, Period
│       │   └── demo_data.dart                 # local friends, badges, shop, chat scripts, bubble seed solver
│       ├── art/
│       │   ├── avatar_spec.dart               # data model for a character (skin, hair, hat, glasses…)
│       │   ├── avatar_painter.dart            # hand-drawn style avatars
│       │   ├── badge_painter.dart             # die-cut badge stickers + BadgeView
│       │   ├── badge_sprites.dart             # ui.Image sprite cache per (badge, earned/locked)
│       │   ├── shop_item_painter.dart         # bow, shades, headphones, hearts, stars
│       │   └── map_painter.dart               # stylised neighbourhood map
│       ├── features/
│       │   ├── leaderboard/leaderboard_view.dart  # sky painter, column springs, rank/distance rolls
│       │   ├── badges/badge_physics.dart      # bubble field physics (float, collide, focus, seeds)
│       │   ├── badges/badge_sheet.dart        # tray ↔ full sheet, focus layout, buttons, painter
│       │   ├── chat/chats_page.dart           # conversation list, unread badges, friend cards
│       │   ├── chat/chat_sheet.dart           # chat overlay, in-app keyboard, badge drag, replies, photos
│       │   ├── shop/shop_page.dart            # stall painter, items, drag/try-on/reject springs
│       │   └── map/map_page.dart              # map, markers, pills, compass toast, friend cards
│       └── widgets/
│           ├── bottom_nav.dart                # floating bottom navigation pill
│           └── common.dart                    # shared pressable buttons, pills and layout helpers
├── test/
│   ├── widget_test.dart                       # 7 widget tests
│   └── badge_seeds_test.dart                  # 2 unit tests for deterministic bubble seeds
├── integration_test/
│   ├── demo_flow_test.dart                    # on-device flow → 28 comparison PNGs
│   ├── video_flow_test.dart                   # on-device flow at human pace for recording the demo
│   └── perf_test.dart                         # frame-timing probe (profile mode, Android)
├── test_driver/
│   ├── integration_test.dart                  # host-side driver for flutter drive
│   └── perf_driver.dart                       # host-side driver for the perf probe
├── docs/media/                                # demo MP4, GIF preview and poster frames
├── assets/fonts/                              # Nunito-Variable.ttf + OFL.txt
├── reference/                                 # reference clip stills, frames and comparison captures
└── guide.md                                   # original build brief and checklist
```

## How it works

### State and shared elements

- `DemoScreen` creates the single `AppState` and owns a `Stack`: the four
  pages stay alive (wrapped in `Offstage` + `TickerMode` + `IgnorePointer`), with
  the bottom nav, badge sheet host, chat overlay, badge flight and toast layered
  above them. Pages are switched by tab state, not by `Navigator` routes.
- `AppState` is a `ChangeNotifier` holding the selected tab, period, worn badge,
  worn shop item, chat threads, unread counts and toast. Any screen can mutate
  it and every screen updates from the same source of truth.
- **Hero only between routes.** Because the badge flight goes from a sheet to
  the leaderboard avatar, it is an in-Stack overlay (`_BadgeFlight`) driven by a
  single `AnimationController.unbounded` + spring; no `Hero` is used inside
  sheets.
- On boot, `AppState` warms badge sprites and solves the floating-bubble seed
  layout in an isolate via `Isolate.run`, with a deterministic synchronous
  fallback.

### Motion and physics

- **One place for springs.** Every `SpringDescription` lives in
  `lib/walking_app/core/springs.dart` (`sheet`, `snappy`, `bouncy`, `gentle`,
  `wobble`, `scroll`). Motion is always driven through
  `AnimationController.unbounded` + `animateWith(SpringSimulation(...))`.
- **Interruptible by construction.** `retargetSpring(controller, target)` reads
  the controller's current value and velocity and starts a new simulation from
  there, so slamming tabs, periods or toggles mid-flight never resets, jumps or
  queues an animation; the latest input always wins. There are no chained
  futures or `await`-based animation sequences.
- **Bubble field.** `BadgePhysics` owns a single `Ticker`; positions, collision
  push-apart, focus targets and radii all spring (`Springs.gentle` /
  `Springs.snappy`) in `_onTick` with a clamped `dt`. Repaints go straight
  through a `CustomPainter` that listens to the physics object (no per-frame
  `setState`). Floating seeds are solved as a relaxation problem
  (`computeBubbleSeeds`); the shuffle button re-seeds deterministically from a
  new seed.
- **Badge flight.** The worn badge arcs from the focused sheet card to the
  avatar's hat slot with `Springs.bouncy`, rotating, scaling and landing with a
  snap haptic; the sheet closes as the flight starts.

### Rendering and art

- Each art piece is a `CustomPainter`. The sky and market stall are wrapped in
  `RepaintBoundary` where it helps.
- Badge stickers are rasterised once per `(badge, earned/locked)` into
  `ui.Image` sprites by `BadgeSpriteCache`, so the floating field paints cached
  images instead of rebuilding sticker paths every frame.
- Avatars are composed from `AvatarSpec` (skin tones, hair style, hat, glasses,
  moustache/beard, accessories) by `AvatarPainter`, and are reused everywhere
  (leaderboard, badges header, chat, shop, map). Shop items and the worn badge
  are painted on top of the same avatar so try-on and badge-wearing are
  automatically consistent across tabs.
- The backdrop behind the open badge sheet is a real frosted blur whose opacity
  is tied to the sheet's spring extent.

### Accessibility, reduced motion and haptics

- **Reduced motion.** `reduceMotionOf(context)` checks
  `MediaQuery.disableAnimationsOf(context)` and
  `View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion`.
  When set, sheets and toasts use short fades (`kReducedMotionFade`) instead of
  travel, the backdrop blur is skipped, the floating field ticker is not
  started, and the badge lands immediately instead of flying.
- **Haptics.** Light, optional `HapticFeedback` taps/snaps via `Haptics` on
  button presses, focuses and landings; disabled in tests. Hover affordances
  are replaced with press states (`PressableScale`), appropriate for touch.
- **Touch targets.** Interactive elements use `ValueKey`s (`period-month`,
  `tray-badge-alien`, `badge-primary`, `shop-item-headphones`, `key-h`,
  `chat-badge-chip`, `map-compass`, …) so the widget tests and integration flow
  exercise the same controls a person taps.

## Performance

Profile builds are not supported on iOS simulators, so the probe was run on an
Android emulator (Pixel 9 Pro AVD, Android 17, x86_64 AOT):

```bash
flutter emulators --launch Pixel_9_Pro
flutter drive --profile --no-dds \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_test.dart \
  -d emulator-5554
# summaries are written to /tmp/perf_response.json
```

`integration_test/perf_test.dart` warms up every layer once (outside the
measured window), then pumps real frames at ~60 Hz through period switches,
sheet open/float/shuffle/close, focus + wear flight, chat open/typing/reply and
shop try-on/reject, while `IntegrationTestWidgetsFlutterBinding.watchPerformance`
collects the engine's `FrameTiming`s. `--no-dds` is required when connecting to
the VM service from the test itself.

Result of the last run (839 frames):

| Metric | Build (UI thread) | Raster |
| --- | --- | --- |
| average | 1.13 ms | 5.89 ms |
| 90th percentile | 2.01 ms | 7.67 ms |
| 99th percentile | 4.23 ms | 17.65 ms |
| worst frame | 7.50 ms | 67.18 ms |
| frames over 16.7 ms | 0 | 11 |

The UI thread is comfortably under budget. Raster is dominated by the
emulator's software/host GPU: the remaining misses are concentrated in the
frames where the full-screen backdrop blur is animating (sheet opening/closing).
On real hardware those frames are GPU blurs; if you want to harden further,
lower the blur sigma in the scrim `BackdropFilter` in `badge_sheet.dart` or
disable it on low-end devices.

## Visual comparison with the reference

Two comparison rounds were done against the reference frames in `reference/hi/`
(`leaderboard_top.png`, `badge_top.png`, `f_9.6.png`, `chats1.png`, `shop1.png`,
`f_33.5.png`, `f_36.5.png`, `f_37.3.png`, `f_37.9.png`) and the frame sheet.

Fixes from round 1:

- real frosted backdrop blur behind the open sheet (tied to sheet extent,
  skipped with reduced motion);
- row of clouds lowered and the stray centre cloud matched;
- hill/tree tones brought closer to the pale horizon;
- focus neighbours moved out to ±116 px and faded to 62% so the centre sticker
  reads first;
- shop bulbs re-hung to the reference positions (left of the headphones arch
  and two to its right, the outer one higher);
- toast raised clear of the nav pill and page hint;
- extra period-rank and shuffle tests added.

Remaining differences (intentional or out of scope for procedural art):

- **Badge art language.** The reference badges are individually illustrated
  die-cut characters (fox, owl, snail, ghost…) with a white contour hugging the
  silhouette and a diagonal gloss; ours are procedural sticker badges with a
  thick white border around a tinted rounded frame plus a dashed inner ring for
  locked ones. The illustrated avatars, shop items and stall are closer in
  spirit than in stroke.
- **Locked focus in the clip** shows the ghost badge at the centre for "After
  dark"; our clip-accurate focus test uses earned badges ("First steps", "Early
  bird"). The locked layout (greyed badge, progress bar with dot, "Not yet",
  "Find someone" + "How far") is implemented and reachable by focusing a locked
  badge, but is not in the 28 captured frames.
- **Status bar and Dynamic Island** are OS chrome: the PNG captures render only
  the Flutter layer (the app draws edge-to-edge under transparent system bars);
  the demo video includes the simulator's status bar.
- **Chat** is a local canned conversation with an in-app keyboard illustration;
  the keyboard is not the real IME and the reply timing is shortened for the
  demo.
- **Map detail** (building shapes, path curves) is an original illustration in
  the reference's palette rather than a pixel-traced copy.
- **Frame pacing** on the emulator still drops ~1.3% raster frames during the
  full backdrop-blur transitions; see [Performance](#performance).

## Dependencies & assets

- `assets/fonts/Nunito-Variable.ttf` — Nunito, SIL Open Font License 1.1
  (`assets/fonts/OFL.txt`). Bundled as a variable font and used through
  `appText()` with both `fontWeight` and `fontVariations`.
- `material_ui` — the extracted Material widget library used with Flutter 3.50+
  (where `package:flutter/material.dart` is deprecated); `cupertino_icons`
  supplies the icon font fallback.
- No animation, physics, state-management, image or drawing packages are used.
  All motion is built on `flutter/physics.dart` + `AnimationController`, all
  art on `CustomPainter`.
- Demo data is local (`lib/walking_app/data/demo_data.dart`); there is no
  network, backend or persistence layer.

## Reference

- Keyframe sheet:
  https://kitesmotion.com/frames/walking-app-leaderboard-badges-and-shop-894897.jpg
- Video (HD):
  https://video.twimg.com/amplify_video/2134952640811319296/vid/avc1/1300x2812/VoJqC1EM-ppaoYBH.mp4
- Poster frame: https://pbs.twimg.com/media/HaDgHYFXsAAnfiz.jpg?name=large
- Clip page:
  https://kitesmotion.com/a/walking-app-leaderboard-badges-and-shop-894897
- Original post:
  https://x.com/Designer_Elo/status/2134952866984894897
