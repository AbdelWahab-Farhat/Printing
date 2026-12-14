import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_price_readers_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/widgets/instant_price_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «الاطلاع على الأسعار» — the product page's list of who has read the latest instant-sale price
/// change (owner's decision 5; a simple placeholder until a real design arrives).
///
/// Brings its own Cubit, so the product page only decides whether to show it.
class InstantPriceReadersSection extends StatelessWidget {
  const InstantPriceReadersSection({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InstantPriceReadersCubit>(
      create: (_) => sl<InstantPriceReadersCubit>(param1: productId)..load(),
      child: BlocBuilder<InstantPriceReadersCubit, InstantPriceReadersState>(
        builder: (context, state) => switch (state) {
          InstantPriceReadersLoading() => Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Center(child: CircularProgressIndicator()),
          ),
          InstantPriceReadersFailure(:final failure) => _Retry(
            message: failure.message,
            onRetry: context.read<InstantPriceReadersCubit>().load,
          ),
          InstantPriceReadersLoaded(:final readership) => InstantPriceReadersView(
            readership: readership,
          ),
        },
      ),
    );
  }
}

/// The list itself — drawn from a readership, so a test can hand one in.
class InstantPriceReadersView extends StatelessWidget {
  const InstantPriceReadersView({required this.readership, super.key});

  final InstantPriceReadership readership;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final revision = readership.revision;

    if (revision == null) {
      return Text(
        'لم يُسجَّل سعر بيع فوري لهذا المنتج بعد',
        style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }

    final counts = readership.counts;
    final price = revision.previous == null
        ? priceText(revision.price)
        : '${priceText(revision.previous!)} ← ${priceText(revision.price)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${revision.summary ?? 'أول سعر مسجّل'} — $price',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 4.h),
        Text(
          [
            if (revision.createdAt case final at?) at.toLocal().stampLabel,
            if (revision.changedBy?.name case final name?) 'بواسطة $name',
          ].join(' · '),
          style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        SizedBox(height: 10.h),
        Text(
          'اطّلع ${counts.seen.grouped} · لم يطّلع ${counts.notSeen.grouped}'
          ' · غير مطلوب ${counts.notRequired.grouped}',
          style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (readership.employees.isNotEmpty) SizedBox(height: 8.h),
        for (final reader in readership.employees) _ReaderRow(reader: reader),
      ],
    );
  }
}

class _ReaderRow extends StatelessWidget {
  const _ReaderRow({required this.reader});

  final InstantPriceReader reader;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    final (label, color) = switch (reader.status) {
      'seen' => ('اطّلع', scheme.paid),
      'not_seen' => ('لم يطّلع بعد', scheme.warn),
      _ => ('غير مطلوب', scheme.onSurfaceVariant),
    };

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Expanded(child: Text(reader.name, style: context.textTheme.bodyMedium)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (reader.seenAt case final at?)
                Text(
                  at.toLocal().stampLabel,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message, style: context.textTheme.bodyMedium)),
        TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
      ],
    );
  }
}
