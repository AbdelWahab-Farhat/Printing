import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// The longest side, in pixels, a decoded tools image may have. The preview and the export
/// (1600) never need more, and a full-size photo would sit in memory at width * height * 4 bytes.
const int maxDecodedSide = 2048;

/// Decodes [data] into an image whose longest side is at most [maxSide], keeping the aspect.
///
/// An image already within the cap decodes as is. Throws if [data] is not a decodable image.
Future<ui.Image> decodeCapped(Uint8List data, {int maxSide = maxDecodedSide}) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(data);

  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);

    try {
      final longest = math.max(descriptor.width, descriptor.height);
      final scale = longest > maxSide ? maxSide / longest : 1.0;
      final codec = await descriptor.instantiateCodec(
        targetWidth: scale < 1 ? math.max(1, (descriptor.width * scale).round()) : null,
        targetHeight: scale < 1 ? math.max(1, (descriptor.height * scale).round()) : null,
      );

      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}
