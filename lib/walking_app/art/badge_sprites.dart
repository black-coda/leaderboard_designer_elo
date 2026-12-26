import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../data/models.dart';
import 'badge_painter.dart';

/// Rasterises every badge once into a small GPU texture, so the floating
/// bubble field only blits images each frame instead of replaying hundreds of
/// vector path commands.
class BadgeSpriteCache extends ChangeNotifier {
  BadgeSpriteCache({this.pixelSize = 300});

  final double pixelSize;
  final Map<String, ui.Image> _images = <String, ui.Image>{};
  bool _started = false;
  bool _disposed = false;

  bool get isReady => _images.isNotEmpty;

  ui.Image? imageFor(String id, {required bool locked}) =>
      _images['$id:${locked ? 1 : 0}'];

  Future<void> warmUp() async {
    if (_started) return;
    _started = true;
    final List<BadgeDef> badges = kBadges;
    for (final BadgeDef def in badges) {
      final bool locked = !def.earned;
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      canvas.scale(pixelSize / 100.0, pixelSize / 100.0);
      BadgePainter(id: def.id, locked: locked).paint(canvas, const Size(100, 100));
      final ui.Picture picture = recorder.endRecording();
      final ui.Image image = await picture.toImage(
        pixelSize.round(),
        pixelSize.round(),
      );
      picture.dispose();
      if (_disposed) {
        image.dispose();
        return;
      }
      _images['${def.id}:${locked ? 1 : 0}'] = image;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final ui.Image image in _images.values) {
      image.dispose();
    }
    _images.clear();
    super.dispose();
  }
}
