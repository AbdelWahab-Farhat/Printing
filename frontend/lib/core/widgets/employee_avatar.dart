import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// An employee's face: their profile photo, or [fallback] when there is none.
///
/// **The fallback is the caller's own letter avatar, passed in whole.** Each screen already draws
/// the first letter of the name in its own colours — the admin accent in the staff list, the
/// card's ink on the home card — and those stay exactly as they were for everybody without a
/// photo. This widget only decides whether a photo replaces them.
///
/// A photo that fails to load (offline, file gone) shows [fallback] too, never a broken-image
/// icon: the letter is still a correct answer to «who is this».
///
/// **The URL is the cache key**: the server stores photos under a random file name and a new
/// upload gets a new one, so a changed photo is a new URL and the old one is never shown again.
class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({
    required this.photoUrl,
    required this.size,
    required this.fallback,
    this.borderRadius,
    super.key,
  });

  final String? photoUrl;

  /// Width and height, already scaled by the caller.
  final double size;

  /// Drawn when [photoUrl] is null and while a photo fails to load.
  final Widget fallback;

  /// Null draws a circle; otherwise the rounded square the caller's fallback uses.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    if (url == null || url.isEmpty) return fallback;

    // Decoded at the size it is drawn, not at the upload's 512 px: a list of forty faces would
    // otherwise hold forty full images in memory.
    final cacheSide = (size * MediaQuery.devicePixelRatioOf(context)).round();

    final image = CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      memCacheWidth: cacheSide,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );

    return SizedBox.square(
      dimension: size,
      child: borderRadius == null
          ? ClipOval(child: image)
          : ClipRRect(borderRadius: borderRadius!, child: image),
    );
  }
}
