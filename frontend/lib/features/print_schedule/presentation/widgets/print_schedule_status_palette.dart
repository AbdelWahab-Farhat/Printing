import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// How a status looks inside the print schedule: one colour and one icon each.
///
/// **For the print schedule only** (owner's decision, 2026-12-23). Order lists and the order
/// screen keep the chip's grouped tones. To adopt these colours everywhere later, move
/// [_overrides] into [BoardPalette] and let the chip read from it.
///
/// The home board already gives almost every status the same colour the owner asked for here, so
/// it stays the source and only the four that differ are written down.
abstract final class PrintScheduleStatusPalette {
  static const Map<OrderStatus, ({Color dark, Color light, IconData icon})> _overrides = {
    OrderStatus.officePickup: (
      dark: Color(0xffc084fc),
      light: Color(0xff9333ea),
      icon: LucideIcons.store,
    ),
    OrderStatus.outForDelivery: (
      dark: Color(0xfffb923c),
      light: Color(0xffc2410c),
      icon: LucideIcons.truck,
    ),
    OrderStatus.returnedCourier: (
      dark: Color(0xfff97316),
      light: Color(0xffc2410c),
      icon: LucideIcons.undo2,
    ),
    OrderStatus.returnedOffice: (
      dark: Color(0xffa78bfa),
      light: Color(0xff6d28d9),
      icon: LucideIcons.warehouse,
    ),
  };

  static OrderStatusLook of(OrderStatus status, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final override = _overrides[status];
    final tone = BoardPalette.status(status.wire, scheme.brightness);
    final color = override == null ? tone.color : (isDark ? override.dark : override.light);

    return OrderStatusLook(
      foreground: color,
      // Barely tinted in light mode: with a stronger fill the cyan, red and yellow fall below
      // the 4.5:1 that small text needs. The border carries the colour there instead.
      background: Color.alphaBlend(
        color.withValues(alpha: isDark ? 0.16 : 0.02),
        scheme.surfaceContainerLowest,
      ),
      border: color.withValues(alpha: 0.45),
      icon: override?.icon ?? tone.icon,
    );
  }
}
