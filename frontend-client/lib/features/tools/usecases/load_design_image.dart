import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/core/files/picked_file.dart';
import 'package:dayaa_client/features/tools/models/design_image.dart';
import 'package:dayaa_client/features/tools/models/ink_filter.dart';
import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:dayaa_client/features/tools/usecases/decode_capped.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// يفكّ ترميز التصميم المرفوع صورةً جاهزة للرسم.
///
/// **PDF يُرفض هنا برسالته**، وهو الفخّ الوحيد في هذا الملف: مكتبة تصاميم العميل تقبل الـ PDF
/// (`DesignRules.extensions`) لأنه ما يرسله المصمّم غالباً، وهذه المعاينة لا تستطيع رسمه — لا
/// مُصيِّر PDF في التطبيق، وإضافته محرّكٌ أصلي كامل من أجل معاينة. فالرسالة تقول للموظف ماذا
/// يفعل بدل أن تتركه أمام شاشةٍ لا يظهر فيها شيء.
class LoadDesignImage {
  const LoadDesignImage();

  /// The longest side of the copy the ink suggestion reads. Enough to tell a white logo from a
  /// black one; a full-size scan of a big design would cost memory for nothing.
  static const int sampleSide = 256;

  Future<Either<Failure, DesignImage>> call(PickedFile file) async {
    if (file.name.toLowerCase().endsWith('.pdf')) {
      return const Left(
        Failure.unexpected(message: 'المعاينة تحتاج صورة — حوّل ملف PDF إلى PNG أو JPG ثم ارفعه'),
      );
    }

    try {
      final bytes = await File(file.path).readAsBytes();
      final image = await decodeCapped(bytes);
      var handedOff = false;

      try {
        final design = DesignImage(image, await _suggest(image, bytes));
        handedOff = true;

        return Right(design);
      } finally {
        // The decoded image is owned here until the DesignImage takes it.
        if (!handedOff) image.dispose();
      }
    } on Object catch (error, stack) {
      // واسعة عمداً: تحتها نظام ملفات ومفكِّك ترميز صور، وأيٌّ منهما قد يكون من سقط — ملفٌ
      // مُصدَّر بامتداد يكذب على محتواه يصل إلى هنا صورةً لا تُفكّ.
      debugPrint('⚠️ التصميم لم يُقرأ: $error\n$stack');

      return Left(Failure.unexpected(message: 'تعذّر قراءة ملف التصميم', cause: '$error'));
    }
  }

  static Future<ui.Image> _decode(Uint8List bytes, {int? width, int? height}) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: width, targetHeight: height);

    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  /// The ink mode for [image], read off a copy whose longest side is at most [sampleSide].
  static Future<InkMode> _suggest(ui.Image image, Uint8List bytes) async {
    final longest = image.width > image.height ? image.width : image.height;

    // Already small: its own pixels are the sample.
    if (longest <= sampleSide) return suggestInkMode(await _rgba(image));

    final scale = sampleSide / longest;
    final small = await _decode(
      bytes,
      width: (image.width * scale).round().clamp(1, sampleSide),
      height: (image.height * scale).round().clamp(1, sampleSide),
    );

    try {
      return suggestInkMode(await _rgba(small));
    } finally {
      small.dispose();
    }
  }

  static Future<Uint8List> _rgba(ui.Image image) async {
    final data = await image.toByteData();
    if (data == null) throw StateError('the design has no readable pixels');

    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
