import 'dart:ui' as ui;

import 'package:dayaa_client/features/tools/models/ink_mode.dart';

/// An uploaded design, decoded, with the ink mode it most likely wants.
///
/// Owns [image]: whoever holds the `DesignImage` last calls [dispose] once.
class DesignImage {
  DesignImage(this.image, this.suggestedMode);

  final ui.Image image;
  final InkMode suggestedMode;

  void dispose() => image.dispose();
}
