import 'dart:math' as math;

import 'package:dayaa/core/theme/theme.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_status_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The status colours of the print schedule, as the owner's table gives them.
void main() {
  final light = MaterialTheme.lightScheme();
  final dark = MaterialTheme.darkScheme();

  const table = <OrderStatus, (int dark, int light, IconData icon)>{
    OrderStatus.readyToPrint: (0xff22d3ee, 0xff087e96, LucideIcons.packageCheck),
    OrderStatus.printing: (0xff548bfa, 0xff1d4ed8, LucideIcons.printer),
    OrderStatus.ready: (0xff4ade80, 0xff15803d, LucideIcons.circleCheck),
    OrderStatus.officePickup: (0xffc084fc, 0xff9333ea, LucideIcons.store),
    OrderStatus.outForDelivery: (0xfffb923c, 0xffc2410c, LucideIcons.truck),
    OrderStatus.returnedCourier: (0xfff97316, 0xffc2410c, LucideIcons.undo2),
    OrderStatus.returnedCarrier: (0xfffda4af, 0xffbe4055, LucideIcons.truck),
    OrderStatus.returnedOffice: (0xffa78bfa, 0xff6d28d9, LucideIcons.warehouse),
    OrderStatus.resend: (0xffd9e86b, 0xff657900, LucideIcons.send),
    OrderStatus.delivered: (0xff4ade80, 0xff15803d, LucideIcons.packageCheck),
    OrderStatus.settled: (0xff93c5fd, 0xff1d4ed8, LucideIcons.badgeCheck),
    OrderStatus.cancelled: (0xfff87171, 0xffdc2626, LucideIcons.circleX),
  };

  for (final MapEntry(key: status, value: (darkHex, lightHex, icon)) in table.entries) {
    test('${status.wire} wears its own colour and icon in both themes', () {
      final inDark = PrintScheduleStatusPalette.of(status, dark);
      final inLight = PrintScheduleStatusPalette.of(status, light);

      expect(inDark.foreground, Color(darkHex));
      expect(inLight.foreground, Color(lightHex));
      expect(inDark.icon, icon);
      expect(inLight.icon, icon);
    });
  }

  test('a status outside the table wears the home board colour and icon', () {
    final look = PrintScheduleStatusPalette.of(OrderStatus.designing, dark);
    final tone = BoardPalette.status('designing', Brightness.dark);

    expect(look.foreground, tone.color);
    expect(look.icon, tone.icon);
  });

  double contrast(Color a, Color b) {
    final (first, second) = (a.computeLuminance(), b.computeLuminance());

    return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
  }

  for (final scheme in [light, dark]) {
    test('every status is readable on its own background, ${scheme.brightness.name}', () {
      for (final status in OrderStatus.values) {
        final look = PrintScheduleStatusPalette.of(status, scheme);

        expect(look.background.a, 1, reason: 'opaque, so the card behind cannot change it');
        expect(
          contrast(look.foreground, look.background),
          greaterThanOrEqualTo(4.5),
          reason: status.wire,
        );
      }
    });
  }
}
