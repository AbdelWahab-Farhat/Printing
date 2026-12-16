import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/core/network/safe_request.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/usecases/decode_capped.dart';
import 'package:dio/dio.dart';

/// Downloads a mockup's photo and decodes it into an image ready to draw.
///
/// **[imageDio] is a bare `Dio`: no interceptors and no base URL.** The photo's URL is absolute
/// and may point at S3, which rejects a request carrying a foreign `Authorization` header — the
/// app's main client would add ours.
///
/// **Decoded images are cached by URL for the life of the instance** (registered as a lazy
/// singleton). Switching between items would otherwise download and decode again, and staff
/// flip between products to try one logo on all of them. A replaced photo gets a new URL, so a
/// stale entry is never served. The cached images are shared across screens and never disposed
/// here. Photos decode with their longest side capped at [maxDecodedSide], and concurrent loads
/// of one URL share a single download and decode.
class LoadMockupImage {
  LoadMockupImage(this._imageDio);

  final Dio _imageDio;

  final Map<String, ui.Image> _cache = {};
  final Map<String, Future<Either<Failure, ui.Image>>> _pending = {};

  Future<Either<Failure, ui.Image>> call(PreviewMockup mockup) {
    final url = mockup.imageUrl;
    if (_cache[url] case final cached?) return Future.value(Right(cached));

    return _pending[url] ??= _load(url).whenComplete(() {
      // A block body: the removed future must not be returned, or `whenComplete` awaits itself.
      _pending.remove(url);
    });
  }

  Future<Either<Failure, ui.Image>> _load(String url) async {
    final bytes = await safeDownload(
      () => _imageDio.get<List<int>>(url, options: Options(responseType: ResponseType.bytes)),
    );

    return bytes.fold((failure) async => Left(failure), (data) => _decode(url, data));
  }

  Future<Either<Failure, ui.Image>> _decode(String url, Uint8List data) async {
    final decoded = await safePlatformCall<ui.Image>(() async {
      return decodeCapped(data);
    });

    return decoded.fold(
      (failure) =>
          Left(Failure.unexpected(message: 'تعذّر تحميل صورة الصنف', cause: failure.message)),
      (image) => Right(_cache[url] = image),
    );
  }
}
