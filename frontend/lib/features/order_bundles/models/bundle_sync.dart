import 'package:dayaa/core/error/failure.dart';
import 'package:flutter/foundation.dart';

/// What a change to one order's delivery details did to the rest of its bundle — the
/// response's `meta.bundle_sync` (ORDER-BUNDLES-DESIGN.md §11).
///
/// A plain class, like [DeliveryPayerChange]: it is read once, shown once, and never stored.
@immutable
class BundleSync {
  const BundleSync({required this.bundleCode, this.updated = const [], this.skipped = const []});

  factory BundleSync.fromJson(Map<String, dynamic> json) => BundleSync(
    bundleCode: json['bundle_code']?.toString() ?? '',
    updated: [for (final code in (json['updated'] as List<dynamic>? ?? const [])) code.toString()],
    skipped: [
      for (final entry in (json['skipped'] as List<dynamic>? ?? const []))
        if (entry is Map<String, dynamic>)
          (code: entry['code']?.toString() ?? '', reason: entry['reason']?.toString() ?? ''),
    ],
  );

  /// Null when the response carries none: the order is in no bundle, or nothing had to follow.
  static BundleSync? fromMeta(Map<String, dynamic> meta) => switch (meta['bundle_sync']) {
    final Map<String, dynamic> json => BundleSync.fromJson(json),
    _ => null,
  };

  final String bundleCode;

  /// The codes of the other orders that took the change.
  final List<String> updated;

  /// The other orders that kept at least one detail, and why.
  final List<({String code, String reason})> skipped;

  /// One line for the success toast — «وتحدّثت معها في المجموعة G12: 1043، 1047».
  String? get summary =>
      updated.isEmpty ? null : 'وتحدّثت معها في المجموعة $bundleCode: ${updated.join('، ')}';

  /// The orders that kept their details, one per line, for the toast's second line.
  String? get skippedDetails => skipped.isEmpty
      ? null
      : [for (final entry in skipped) 'لم تتغيّر ${entry.code}: ${entry.reason}'].join('\n');
}

/// The orders a refused change would move from «استلام مكتب» to «إعادة إرسال», when the server
/// refused it only to ask first — `data.reason: bundle_resend_needs_confirmation`. Null for any
/// other failure, which is shown as it is.
List<String>? bundleResendCodesOf(Failure failure) {
  if (failure is! ServerFailure) return null;

  final data = failure.data;
  if (data == null || data['reason'] != 'bundle_resend_needs_confirmation') return null;

  return [
    for (final entry in (data['orders'] as List<dynamic>? ?? const []))
      if (entry is Map<String, dynamic>) entry['code']?.toString() ?? '',
  ];
}
