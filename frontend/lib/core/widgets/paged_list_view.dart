import 'dart:async';

import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/appear.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Renders a [PagedState] — every one of its cases — for any `T`.
///
/// The counterpart to `PagedCubit`: that one owns the five behaviours a paged list needs, this
/// one owns the five things it looks like. A screen supplies its state, how to draw one row, and
/// what to call when the bottom is near; it does not re-decide what an empty search looks like,
/// where the "loading more" spinner goes, or whether a failed page wipes the list.
///
/// **What it settles, once:**
///   * a skeleton on first load, so the layout does not jump when rows arrive,
///   * infinite scroll that asks *early* — 400 logical pixels from the end, so the list rarely
///     stops at the bottom to wait, **and asks at all** when a page came back too short to fill
///     the screen, which leaves nothing to scroll and used to end the list there,
///   * pull to refresh on every state that has content,
///   * an empty message that names the search term, because "nothing found" and "nothing found
///     **for this**" tell the user different things,
///   * the server's own Arabic on failure, with a retry — never a generic apology.
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
    this.emptyMessage = 'لا توجد نتائج',
    this.emptyAction,
    this.skeletonHeight,
    this.padding,
    this.separatorBuilder,
    this.header,
    this.headerFloats = true,
    super.key,
  });

  final PagedState<T> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onLoadMore;
  final Future<void> Function() onRefresh;

  /// Shown when the list is empty *and* nothing was searched for.
  final String emptyMessage;

  /// Drawn under the empty message, searched for or not: where else to look, say. The screen
  /// passes null when it has nothing to offer.
  final Widget? emptyAction;

  /// The height of one placeholder row. Defaults to a card-sized block.
  final double? skeletonHeight;

  final EdgeInsetsGeometry? padding;

  /// What sits between two rows. Defaults to the gap two cards keep; a ledger passes a hairline,
  /// because its rows are lines in a table rather than cards on a board.
  final IndexedWidgetBuilder? separatorBuilder;

  /// فوق الصفوف ويمرّ معها — فلاترُ قائمةٍ كانت ستمسك أعلى الشاشة كلَّه لو ثُبّتت («مراجعة وتسوية
  /// الدفعات»، ٢٠٢٦-١٠-٠٨). يختفي حين تُمرَّر القائمة إلى الأسفل، ويعود مع أوّل تمريرٍ إلى الأعلى
  /// ([SliverFloatingHeader]).
  ///
  /// **مرسومٌ في كل حال** — التحميل والفراغ والفشل — فتبقى فترةٌ لا تطابق شيئاً قابلةً للتغيير؛ و**في
  /// المكان نفسه من الشجرة دائماً**، فيحتفظ حقلُ البحث فيه بما كُتب وبلوحة المفاتيح بينما يعيد كلُّ
  /// حرفٍ تحميلَ الصفوف تحته.
  final Widget? header;

  /// Whether [header] comes back with the first scroll up. Off for a tall one — «محفظتي»'s
  /// balance, request and bank account — which would slide in over the rows being read; it is
  /// then met again only at the top.
  final bool headerFloats;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

/// Stateful for its [ScrollController] alone — a widget-lifecycle resource that has to be
/// disposed, which is not something a Cubit can do for it.
class _PagedListViewState<T> extends State<PagedListView<T>> {
  final _controller = ScrollController();

  /// How close to the end is close enough to ask for the next page.
  static const double _loadMoreThreshold = 400;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;

    final remaining = _controller.position.maxScrollExtent - _controller.position.pixels;
    // `onLoadMore` is expected to be idempotent — `PagedCubit` ignores the call while a page is
    // already in flight, which is what makes it safe to fire this on every scroll frame.
    if (remaining < _loadMoreThreshold) unawaited(widget.onLoadMore());
  }

  /// A page that does not fill the screen leaves nothing to scroll — and scrolling is the only
  /// thing that asks for the next page, so the list stops there with more waiting behind it.
  ///
  /// Unreachable while every row was one API row and fifteen of them were taller than a phone.
  /// A screen that *groups* its rows reaches it easily: fifteen shelves of one bag are two
  /// cards. Asked once per frame that ends unscrollable, and it stops when the last page lands.
  void _fillViewport() {
    if (!mounted || !_controller.hasClients) return;
    if (_controller.position.maxScrollExtent > 0) return;

    unawaited(widget.onLoadMore());
  }

  @override
  Widget build(BuildContext context) {
    final padding = widget.padding ?? EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h);

    // After the frame, because whether the rows overflow the viewport is not known until they
    // have been laid out.
    if (widget.state case PagedLoaded<T>(:final page, isLoadingMore: false) when page.hasMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fillViewport());
    }

    if (widget.header case final header?) return _withHeader(header, padding);

    return switch (widget.state) {
      PagedInitial<T>() ||
      PagedLoading<T>() => _Skeleton(padding: padding, rowHeight: widget.skeletonHeight ?? 106.h),
      PagedFailure<T>(:final failure) => _FailureView(
        message: failure.message,
        onRetry: widget.onRefresh,
      ),
      PagedLoaded<T>(:final page, :final isLoadingMore, :final search) =>
        page.isEmpty
            ? _EmptyView(
                search: search,
                message: widget.emptyMessage,
                action: widget.emptyAction,
                onRefresh: widget.onRefresh,
              )
            : RefreshIndicator(
                onRefresh: widget.onRefresh,
                child: ListView.separated(
                  controller: _controller,
                  padding: padding,
                  // Two cards do not fill a phone, and a list with nothing to scroll swallows
                  // the drag before the RefreshIndicator ever sees it — so the short lists,
                  // the ones a user is most likely to pull on, were the ones that would not
                  // refresh.
                  physics: const AlwaysScrollableScrollPhysics(),
                  // One extra row while a page is on its way: the footer is part of the list, so
                  // it scrolls with it instead of floating over the last card.
                  itemCount: page.items.length + (isLoadingMore ? 1 : 0),
                  separatorBuilder: _separator,
                  itemBuilder: (context, index) => _item(context, page.items, index),
                ),
              ),
    };
  }

  IndexedWidgetBuilder get _separator =>
      widget.separatorBuilder ?? (context, index) => SizedBox(height: 12.h);

  /// One row — or, one past the last, the spinner of the page on its way.
  Widget _item(BuildContext context, List<T> items, int index) {
    if (index >= items.length) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Appear(index: index, child: widget.itemBuilder(context, items[index], index));
  }

  /// The same five states under a [header] that scrolls with them.
  ///
  /// **One shape for all of them** — a refresh around one [CustomScrollView] whose first sliver is
  /// the header — so the header's element survives every change of state beneath it. A shape per
  /// state would rebuild it, and the search box inside would lose its text and its keyboard on
  /// every keystroke.
  Widget _withHeader(Widget header, EdgeInsetsGeometry padding) {
    final rows = switch (widget.state) {
      PagedInitial<T>() || PagedLoading<T>() => SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: 6,
          separatorBuilder: (context, index) => SizedBox(height: 12.h),
          itemBuilder: (context, index) => _SkeletonRow(height: widget.skeletonHeight ?? 106.h),
        ),
      ),
      PagedFailure<T>(:final failure) => SliverFillRemaining(
        hasScrollBody: false,
        child: _FailureView(message: failure.message, onRetry: widget.onRefresh),
      ),
      PagedLoaded<T>(:final page, :final search) when page.isEmpty => SliverToBoxAdapter(
        child: _EmptyMessage(
          search: search,
          message: widget.emptyMessage,
          action: widget.emptyAction,
          top: 72.h,
        ),
      ),
      PagedLoaded<T>(:final page, :final isLoadingMore) => SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: page.items.length + (isLoadingMore ? 1 : 0),
          separatorBuilder: _separator,
          itemBuilder: (context, index) => _item(context, page.items, index),
        ),
      ),
    };

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (widget.headerFloats)
            SliverFloatingHeader(child: header)
          else
            SliverToBoxAdapter(child: header),
          rows,
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.padding, required this.rowHeight});

  final EdgeInsetsGeometry padding;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: 6,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _SkeletonRow(height: rowHeight),
    );
  }
}

/// One placeholder row, card-shaped.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20.r),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({
    required this.search,
    required this.message,
    required this.action,
    required this.onRefresh,
  });

  final String? search;
  final String message;
  final Widget? action;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    // Scrollable despite having nothing to scroll: without it, pull-to-refresh is unavailable
    // on exactly the screen where the user most wants to try again.
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [_EmptyMessage(search: search, message: message, action: action, top: 120.h)],
      ),
    );
  }
}

/// «لا توجد نتائج لـ «…»» or the screen's own sentence, under the empty-box icon.
class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({
    required this.search,
    required this.message,
    required this.action,
    required this.top,
  });

  final String? search;
  final String message;
  final Widget? action;

  /// The gap above the icon — less under a header, which already holds the top of the screen.
  final double top;

  @override
  Widget build(BuildContext context) {
    final hasSearch = search != null && search!.isNotEmpty;

    return Column(
      children: [
        SizedBox(height: top),
        Icon(AppIcons.empty, size: 52.sp, color: context.colorScheme.outline),
        SizedBox(height: 14.h),
        Text(
          hasSearch ? 'لا توجد نتائج لـ «$search»' : message,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        if (action case final action?) ...[SizedBox(height: 10.h), action],
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 48.sp, color: context.colorScheme.error),
            SizedBox(height: 16.h),
            Text(
              // The server's own Arabic: it usually says what to do about it.
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 20.h),
            FilledButton.icon(
              onPressed: () => unawaited(onRetry()),
              icon: Icon(AppIcons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
