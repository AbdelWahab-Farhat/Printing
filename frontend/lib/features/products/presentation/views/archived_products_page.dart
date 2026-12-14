import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/presentation/viewmodel/archived_products_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/products_cubit.dart';
import 'package:dayaa/features/products/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «أرشيف المنتجات» — the products deleted from the catalogue, and the way back for each.
///
/// Reached from the catalogue's app bar, behind `products.archive`. An archived product has no
/// detail screen — every read endpoint but this list hides it — so a card here does one thing:
/// tapping it offers to restore it. See Docs/products/PRODUCT-ARCHIVE.md.
///
/// Hands back `true` once anything was restored, so the catalogue behind re-reads: where a
/// restored product sits is the business's `sort_order`, which only the server can answer.
class ArchivedProductsPage extends StatelessWidget {
  const ArchivedProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ArchivedProductsCubit>(
      create: (_) => sl<ArchivedProductsCubit>()..load(),
      child: const _ArchivedProductsView(),
    );
  }
}

class _ArchivedProductsView extends StatelessWidget {
  const _ArchivedProductsView();

  Future<void> _restore(BuildContext context, Product product) async {
    final cubit = context.read<ArchivedProductsCubit>();

    final confirmed = await showCustomDialog(
      context: context,
      title: 'استعادة المنتج؟',
      description: 'يرجع «${product.name}» إلى الكتالوج كما كان قبل حذفه.',
      confirmLabel: 'استعادة',
    );

    if (confirmed != true || !context.mounted) return;

    final failure = await cubit.restore(product);
    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.handBack(true);
    context.showSuccess('رجع المنتج إلى الكتالوج');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ArchivedProductsCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('أرشيف المنتجات')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SearchField(hint: 'ابحث في الأرشيف', onChanged: cubit.search),
          ),
          Expanded(
            child: BlocBuilder<ArchivedProductsCubit, ProductsState>(
              builder: (context, state) => PagedListView<Product>(
                state: state,
                emptyMessage: 'الأرشيف فارغ',
                onLoadMore: cubit.loadMore,
                onRefresh: cubit.refresh,
                // The same card as the catalogue, so the measured height is the same too.
                skeletonHeight: 210.h,
                itemBuilder: (context, product, index) => ProductCard(
                  key: ValueKey(product.id),
                  product: product,
                  onTap: () => _restore(context, product),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
