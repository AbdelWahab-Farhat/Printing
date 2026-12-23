import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Why some of a bundle's orders cannot go to Nawris yet, a line per reason. A line that stands
/// for several orders lists their numbers when tapped.
class ShipBlocksView extends StatelessWidget {
  const ShipBlocksView({required this.blocks, super.key});

  final List<ShipBlock> blocks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in blocks) _BlockLine(key: ValueKey(block.message), block: block),
      ],
    );
  }
}

class _BlockLine extends StatefulWidget {
  const _BlockLine({required this.block, super.key});

  final ShipBlock block;

  @override
  State<_BlockLine> createState() => _BlockLineState();
}

class _BlockLineState extends State<_BlockLine> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final muted = context.colorScheme.onSurfaceVariant;
    final style = context.textTheme.bodySmall?.copyWith(color: muted);
    final codes = widget.block.codes;

    return InkWell(
      onTap: codes.isEmpty ? null : () => setState(() => _open = !_open),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(child: Text(widget.block.message, style: style)),
                if (codes.isNotEmpty)
                  Icon(_open ? AppIcons.collapse : AppIcons.expand, size: 18.sp, color: muted),
              ],
            ),
            if (_open)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                // A text per number: joined, they become one left-to-right run read backwards.
                child: Wrap(
                  spacing: 10.w,
                  runSpacing: 4.h,
                  children: [for (final code in codes) Text('#$code', style: style)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
