import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_detail_cubit.dart';
import 'package:dayaa/features/orders/models/default_destination.dart';
import 'package:dayaa/features/orders/models/order_cards.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/compensation_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/delivery_payer_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/destination_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card_form.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_line_row.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_tabs.dart';
import 'package:dayaa/features/orders/presentation/widgets/place_picker_tile.dart';
import 'package:dayaa/features/orders/presentation/widgets/product_picker_sheet.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// طلبية جديدة — taking an order for a customer already known.
///
/// **The customer is read, never chosen.** This screen is only ever opened from inside one, and
/// there is no field here to name another: `customer_id` is read on create and ignored on
/// update, so the only correction for the wrong customer is to cancel the order and take it
/// again. A form that cannot name a customer cannot name the wrong one — the whole reason
/// «طلبية جديدة» lives on the customer's screen. See NEW-ORDER-DESIGN.md §١.
///
/// **No price is typed here** — except for the one category the catalogue prices «حسب الطلب».
/// A quantity is asked about as it is typed and the server answers; the total under the lines
/// is an estimate and says so, because the numbers that count are the ones that come back with
/// the order.
///
/// **The artwork is attached here, and that reverses an earlier decision.** It used to be a
/// second request against an order that already existed — see NEW-ORDER-DESIGN.md §٧ س٣, and the
/// revision under it. The reason was that `POST /orders` took no designs; the reason that
/// mattered was that an order still «جديدة» could not hold one at all, so the customer who
/// walked in with their finished file had it recorded by sending the order to the designer's
/// queue and pulling it straight back out. Both halves are gone: «جديدة» accepts artwork, and
/// the ids ride along with the order in one transaction — a file belonging to somebody else
/// refuses the order rather than leaving one behind without it.
class NewOrderPage extends StatelessWidget {
  const NewOrderPage({required this.customerId, this.customer, this.bundleId, super.key});

  final int customerId;

  /// The customer the caller was already looking at, so the form opens with their name in place
  /// instead of a spinner. Null on a cold deep link, where it is fetched.
  final Customer? customer;

  /// The bundle the orders are taken into, when the screen was opened from one. The group field
  /// is then that bundle, and cannot be changed.
  final int? bundleId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CustomerDetailCubit>(
          // Loaded even when `customer` was handed over: the shops decide whether that section
          // exists at all, and the caller may have been holding a customer without them.
          create: (_) => sl<CustomerDetailCubit>(param1: customerId)..load(),
        ),
        BlocProvider<TakeOrderCubit>(
          create: (_) => sl<TakeOrderCubit>(param1: customerId),
        ),
      ],
      child: _NewOrderView(fallback: customer, bundleId: bundleId),
    );
  }
}

class _NewOrderView extends StatefulWidget {
  const _NewOrderView({this.fallback, this.bundleId});

  final Customer? fallback;
  final int? bundleId;

  @override
  State<_NewOrderView> createState() => _NewOrderViewState();
}

class _NewOrderViewState extends State<_NewOrderView> {
  /// **The form owns its draft**, as every other form in this app does: controllers are
  /// widget-lifecycle resources that must be disposed, and a Cubit is not a disposal mechanism.
  /// What the Cubit holds is the one fact this form must not be able to change — the customer.
  ///
  /// Everything decided per order lives on a card; what is said once for the screen lives
  /// here. **One card is today's screen**: the cards only show themselves once there are two.
  final List<OrderCardDraft> _cards = [OrderCardDraft()];

  /// The card the clerk is working in — where a product goes when it fits. See [placeLine].
  int _active = 0;

  /// Which bundle the orders are saved into. See ORDER-BUNDLES-DESIGN.md §7.
  BundleChoice _group = const BundleChoice.none();

  /// Whether [_group] was switched to «مجموعة جديدة» by a second order appearing rather than by
  /// the clerk — and so goes back to «بدون مجموعة» when the screen is down to one order again.
  bool _groupSetBySplit = false;

  /// The cards the last save sent, in the order sent, and whether as a bundle — which is how a
  /// complaint keyed `orders.1.vendor_id` finds its card after an empty one was dropped.
  List<OrderCardDraft> _sent = const [];
  bool _sentAsBundle = false;

  final TextEditingController _recipientPhone = TextEditingController();

  /// Whether the phone box has been filled from the customer yet.
  ///
  /// The customer arrives asynchronously, and this screen rebuilds on every keystroke — without
  /// this the prefill would run again on each rebuild and overwrite the number being typed.
  bool _phoneSeeded = false;

  /// Whether the shop chip and the destination have been filled from the customer yet — the
  /// same guard as [_phoneSeeded], for the same reason: a city the clerk changed must not be
  /// put back under them on the next rebuild.
  bool _destinationSeeded = false;

  City? _city;
  Region? _region;
  int? _shopId;

  /// Hidden without the grant — and refused by the server either way, which is the half that
  /// is a rule.
  bool get _mayDiscount => sl<Session>().can(AppPermission.discountOrders);

  /// What the vendor charges, on a وسيط line — read and written behind the same grant.
  bool get _seesVendorCost => sl<Session>().can(AppPermission.viewProductCost);

  /// The charge going the other way, behind a grant of its own. See [OrderCardForm].
  bool get _mayCharge => sl<Session>().can(AppPermission.addOrderAdditionalCost);

  /// «التوصيل علينا» — off, the recipient pays at the door. Only offered for a delivery.
  bool _wePayDelivery = false;

  /// «طلبية تعويض» — goods sent out free. Offered only to `orders.compensation`; when on, the
  /// discount and the additional cost are hidden and not sent.
  final CompensationDraft _compensation = CompensationDraft();

  bool get _mayCompensate => sl<Session>().can(AppPermission.compensationOrders);

  /// Whether the compensation section is on screen: **one order, and no group.** A compensation
  /// is never created inside a bundle (ORDER-BUNDLES-DESIGN.md §4, rule 4).
  bool get _offersCompensation =>
      _mayCompensate && _cards.length == 1 && _group is BundleNone && widget.bundleId == null;

  /// Whether this order goes out free — only ever true for a reader holding the grant.
  ///
  /// While it is on, the screen is frozen at one card: no group field, no split, no «نقل إلى…»,
  /// and a mix of benches is refused exactly as it always was.
  bool get _isCompensation => _offersCompensation && _compensation.isOn;

  /// The cards that will be sent. An empty card is ignored, and dropped on save.
  List<OrderCardDraft> get _filled => [
    for (final card in _cards)
      if (card.lines.isNotEmpty) card,
  ];

  List<Bench?> get _benches => [for (final card in _cards) card.bench];

  /// The bundle the orders join, when it is one that exists.
  int? get _bundleId =>
      widget.bundleId ??
      switch (_group) {
        BundleExisting(:final bundle) => bundle.id,
        _ => null,
      };

  @override
  void initState() {
    super.initState();

    if (widget.bundleId case final id?) unawaited(_loadBundle(id));
  }

  /// Names the bundle the screen was opened for. The save does not wait on it: it sends the id
  /// it was opened with.
  Future<void> _loadBundle(int id) async {
    final result = await context.read<TakeOrderCubit>().bundle(id);
    if (result == null || !mounted) return;

    result.fold((_) {}, (bundle) => setState(() => _group = BundleChoice.existing(bundle)));
  }

  @override
  void dispose() {
    _compensation.dispose();
    for (final card in _cards) {
      card.dispose();
    }
    _recipientPhone.dispose();
    super.dispose();
  }

  // ── the draft ──────────────────────────────────────────────────────────────────────────

  /// «إضافة منتج» on card [index]: into that card if the product fits it, else the first card it
  /// fits, else a new card — so the screen never builds an order the server refuses.
  Future<void> _addLine(int index) async {
    _active = index;

    // **One line per size, and the picker is where that is enforced.** Two lines of the same
    // size are quoted separately — 100 and 200 are priced as 100 and as 200, never as the 300
    // the customer is buying — so the size already on the form is greyed out where it is chosen
    // rather than refused after the fact.
    final picked = await showProductPicker(context: context, addedVariantIds: _takenSizes(index));
    if (picked == null || !mounted) return;

    setState(() {
      // A compensation is one order whatever it holds: a mix is refused as it always was.
      final target = _landing(index, benchOf(picked.product));
      if (target == _cards.length) _cards.add(OrderCardDraft());

      _cards[target].lines.add(
        OrderLineDraft(
          product: picked.product,
          variant: picked.variant,
          quote: sl<LineQuoteCubit>(),
        ),
      );
      _active = target;
      _followSplit();
    });
  }

  /// The card a product of [bench] lands on when added from card [index].
  int _landing(int index, Bench bench) =>
      _isCompensation ? index : placeLine(cards: _benches, active: index, line: bench);

  /// The sizes the picker refuses when adding from card [index]: each size already on the card
  /// its product would land on. The one-line-per-size rule, held to the card the line actually
  /// goes to rather than the one whose button was tapped. Exact, because a size belongs to one
  /// product and so to one bench.
  Set<int> _takenSizes(int index) => {
    for (final (at, card) in _cards.indexed)
      for (final line in card.lines)
        if (_landing(index, benchOf(line.product)) == at) line.variant.id,
  };

  void _removeLine(OrderCardDraft card, OrderLineDraft line) {
    setState(() {
      card.take(line);
      _dropIfEmpty(card);
      _followSplit();
    });
    line.dispose();
  }

  /// «نقل إلى…» — [line] onto card [to], or onto a new card when [to] is null.
  void _moveLine(OrderCardDraft from, OrderLineDraft line, int? to) {
    setState(() {
      from.take(line);

      final target = to == null ? OrderCardDraft() : _cards[to];
      if (to == null) _cards.add(target);

      target.lines.add(line);
      _dropIfEmpty(from);
      _active = _cards.indexOf(target);
      _followSplit();
    });
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// «إضافة طلبية» — an empty card, for example to split two jobs of ours with different
  /// deadlines.
  void _addCard() {
    setState(() {
      _cards.add(OrderCardDraft());
      _active = _cards.length - 1;
    });
  }

  void _removeCard(OrderCardDraft card) {
    setState(() {
      _cards.remove(card);
      _active = _active.clamp(0, _cards.length - 1);
      _followSplit();
    });
    _disposeLater(card);
  }

  /// Removes [card] once its last line has gone — unless it is the only one.
  void _dropIfEmpty(OrderCardDraft card) {
    if (card.lines.isNotEmpty || _cards.length == 1) return;

    final index = _cards.indexOf(card);
    _cards.removeAt(index);
    if (_active >= index && _active > 0) _active--;
    _disposeLater(card);
  }

  /// After this frame, when the card's fields have let go of its controllers.
  void _disposeLater(OrderCardDraft card) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => card.dispose());

  /// The second order switches «بدون مجموعة» to «مجموعة جديدة»; back to one, it switches back —
  /// unless the clerk chose the group themselves.
  void _followSplit() {
    if (widget.bundleId != null) return;

    final count = _filled.length;
    if (count > 1 && _group is BundleNone) {
      _group = const BundleChoice.newBundle();
      _groupSetBySplit = true;
    } else if (count <= 1 && _groupSetBySplit) {
      _group = const BundleChoice.none();
      _groupSetBySplit = false;
    }
  }

  Future<void> _pickGroup() async {
    final cubit = context.read<TakeOrderCubit>();
    final choice = await showBundleChoiceSheet(
      context: context,
      offersNone: _filled.length <= 1,
      loadBundles: cubit.openBundles,
    );
    if (choice == null || !mounted) return;

    setState(() {
      _group = choice;
      _groupSetBySplit = false;
    });
    cubit.clearFailure();
  }

  Future<void> _pickCity() async {
    final city = await showCityPicker(context: context, selectedId: _city?.id);
    if (city == null || !mounted) return;

    setState(() {
      _city = city;
      // The region belonged to the previous city. Keeping it would send the server a pair it
      // refuses — and «سوق الجمعة» under «زليتن» is wrong on screen long before that.
      _region = null;
    });
  }

  Future<void> _pickRegion() async {
    final city = _city;
    if (city == null) {
      context.showError('اختر المدينة أولاً');

      return;
    }

    final region = await showRegionPicker(
      context: context,
      cityId: city.id,
      selectedId: _region?.id,
    );

    if (region != null && mounted) setState(() => _region = region);
  }

  /// Every line has a quantity, every hand-priced line has a price, there is a city — and a
  /// vendor, where every line is a vendor's work — and the lines are all on one bench.
  ///
  /// The button is disabled rather than the boxes marked red: nothing has been submitted yet,
  /// and an error under a field somebody has not reached is an accusation. The one exception is
  /// a mix of benches, which is said under the lines — the clerk made it, and nothing else on
  /// the form would explain the shut button.
  ///
  /// Per card, and over the cards that hold lines: an empty card is ignored.
  bool get _isComplete {
    final filled = _filled;

    return filled.isNotEmpty &&
        _city != null &&
        filled.every((card) => card.isComplete) &&
        (!_isCompensation || _compensation.isComplete);
  }

  /// One card's own fields as the use case takes them.
  DraftOrderCard _draftOf(OrderCardDraft card) => DraftOrderCard(
    designSource: card.designSource.value,
    // Dropped by the use case when the source is «بدون تصميم», the same way the fee is —
    // the picker being hidden is the suggestion, and that is the rule. A print order keeps
    // them: there the picker stays open for the file being reprinted.
    designIds: [for (final design in card.designs) design.id],
    designColors: {for (final design in card.designs) design.id: ?card.typedColors[design.id]},
    printsHere: card.printsHere,
    // Not merely hidden: a clerk without the grant sends no discount at all, so the server
    // has nothing to refuse.
    discount: _mayDiscount && !_isCompensation ? card.discount.text : null,
    // The same rule again, on the grant of its own. The three travel together or not at all —
    // the use case drops the category and the note with the money.
    additionalCost: _mayCharge && !_isCompensation ? card.additionalCost?.amount : null,
    additionalCostReason: _mayCharge && !_isCompensation ? card.additionalCost?.reason : null,
    additionalCostNote: _mayCharge && !_isCompensation ? card.additionalCost?.note : null,
    // Only while the row is on screen — the same rule the discount follows.
    vendorId: card.vendorRequirement.isOffered ? card.vendor?.id : null,
    notes: card.notes.text,
    // Only when it was ticked. A `false` on every ordinary order would be the app saying
    // something about a field nobody touched — see `OrderData::$isUrgent`.
    isUrgent: card.isUrgent ? true : null,
    lines: [
      for (final line in card.lines)
        DraftOrderLine(
          productId: line.product.id,
          productVariantId: line.variant.id,
          quantity: line.quantity.text,
          // Only for the category the API honours a typed price on; absent everywhere else.
          unitPrice: line.isPricedByHand ? line.unitPrice.text : null,
          // The same rule for the vendor's figure: only where the server honours one, and only
          // from a reader it would accept one from.
          unitCost: _seesVendorCost && line.takesVendorCost ? line.unitCost.text : null,
        ),
    ],
  );

  /// Sends the screen, by the table in ORDER-BUNDLES-DESIGN.md §7: one order with no group is
  /// today's `POST /orders`, unchanged; one order into a bundle that exists is the same call
  /// naming it; anything else is a bundle.
  void _submit() {
    final city = _city;
    if (city == null) return;

    final cards = _filled;
    final bundleId = _bundleId;
    final cubit = context.read<TakeOrderCubit>();
    // Only for a delivery: an office pickup has no courier to pay, whatever the switch said
    // before the city was changed.
    final wePayDelivery = _wePayDelivery && !city.isOfficePickup;

    _sent = cards;
    _sentAsBundle = !(cards.length == 1 && (_group is BundleNone || bundleId != null));

    if (!_sentAsBundle) {
      final card = _draftOf(cards.single);

      cubit.submit(
        cityId: city.id,
        regionId: _region?.id,
        customerShopId: _shopId,
        designSource: card.designSource,
        designIds: card.designIds,
        designColors: card.designColors,
        printsHere: card.printsHere,
        discount: card.discount,
        additionalCost: card.additionalCost,
        additionalCostReason: card.additionalCostReason,
        additionalCostNote: card.additionalCostNote,
        isCompensation: _isCompensation,
        compensationReason: _compensation.reason,
        compensationNote: _compensation.note.text,
        compensatesOrderId: _compensation.original?.id,
        vendorId: card.vendorId,
        recipientPhone: _recipientPhone.text,
        notes: card.notes,
        isUrgent: card.isUrgent,
        wePayDelivery: wePayDelivery,
        lines: card.lines,
        orderBundleId: bundleId,
      );

      return;
    }

    cubit.submitBundle(
      bundleId: bundleId,
      header: DraftOrderHeader(
        cityId: city.id,
        regionId: _region?.id,
        customerShopId: _shopId,
        recipientPhone: _recipientPhone.text,
        wePayDelivery: wePayDelivery,
      ),
      cards: [for (final card in cards) _draftOf(card)],
    );
  }

  // ── the screen ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocListener<TakeOrderCubit, TakeOrderState>(
      listener: (context, state) {
        // **Opened from a bundle, every save goes back to it** — one order or several — and the
        // bundle page, awaiting this screen, reloads. Popped where there is a page to pop to;
        // a cold deep link goes to the bundle instead.
        if (widget.bundleId case final bundleId?) {
          final saved = switch (state) {
            TakeOrderSuccess(:final order) => 'تم إنشاء الطلبية رقم ${order.code}',
            TakeOrderBundleSuccess(:final bundle) => 'تم حفظ الطلبيات في المجموعة ${bundle.code}',
            _ => null,
          };

          if (saved != null) {
            context.showSuccess(saved);
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.orderBundle(bundleId));
            }

            return;
          }
        }

        if (state case TakeOrderSuccess(:final order)) {
          context.showSuccess('تم إنشاء الطلبية رقم ${order.code}');
          // The order, to an opener that asked for one — «طلبية جديدة» on a follow-up task links
          // it to the call (CUSTOMER-FOLLOWUP-PLAN.md D11), then opens the order itself. Popped
          // rather than replaced for that opener: go_router never completes a replaced route, so
          // the opener would never hear back and the call would go unrecorded.
          if (context.handBack(order)) {
            context.pop();

            return;
          }

          // Replaced, not pushed: back from the order must not return to a form that has
          // already been sent, where a second tap would take a second order.
          context.pushReplacement(Routes.order(order.id));

          return;
        }

        // Several orders: the bundle page shows them together. An opener waiting on an order
        // gets the bundle's first one and the form pops, as above; anybody else lands on the
        // bundle, replacing the form for the reason above — this form has been sent.
        if (state case TakeOrderBundleSuccess(:final bundle)) {
          context.showSuccess('تم حفظ الطلبيات في المجموعة ${bundle.code}');
          if (context.handBack(bundle.orders.firstOrNull)) {
            context.pop();

            return;
          }

          context.pushReplacement(Routes.orderBundle(bundle.id));

          return;
        }

        // A refused bundle opens the first order the refusal is about: the others are out of
        // sight behind their tabs, and the clerk should land where the red text is.
        if (state case TakeOrderFailure() when _sentAsBundle) {
          final refused = [
            for (final (index, card) in _sent.indexed)
              if (state.cardHasErrors(index) && _cards.contains(card)) card,
          ];
          if (refused.isNotEmpty) {
            setState(() => _active = _cards.indexOf(refused.first));
          }
        }

        // Anything with nowhere on the form to sit — a deactivated customer, a shop that
        // belongs to somebody else, a dropped connection. What is rendered inline is not
        // repeated here.
        if (state case TakeOrderFailure(:final failure) when state.hasUnrenderedErrors) {
          context.showFailure(failure);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('طلبية جديدة')),
        body: BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
          builder: (context, customerState) {
            final customer = customerState.customer ?? widget.fallback;

            if (customer == null) {
              return switch (customerState) {
                CustomerDetailFailure(:final failure) => _Failure(
                  message: failure.message,
                  onRetry: context.read<CustomerDetailCubit>().load,
                ),
                _ => const Center(child: CircularProgressIndicator()),
              };
            }

            return BlocBuilder<TakeOrderCubit, TakeOrderState>(
              builder: (context, submission) => _body(customer, submission),
            );
          },
        ),
      ),
    );
  }

  /// Fills the phone box with the customer's number, once.
  ///
  /// Guarded by [_phoneSeeded] rather than by «is the box empty»: a clerk who deliberately
  /// clears the field would otherwise have it filled back in under them on the next rebuild —
  /// and this screen rebuilds on every keystroke elsewhere on the form.
  void _seedPhone(Customer customer) {
    if (_phoneSeeded) return;

    _phoneSeeded = true;
    _recipientPhone.text = customer.phone;
  }

  /// Starts the form where the customer's record says their orders go — see
  /// [defaultDestinationFor]. Once, like the phone.
  ///
  /// Waits for a customer whose shops were loaded: that is the response that also carries the
  /// default address, and a [widget.fallback] handed over without them would seed an empty form
  /// and then, guarded, never fill it.
  void _seedDestination(Customer customer) {
    if (_destinationSeeded || customer.shops == null) return;

    _destinationSeeded = true;

    final shop = initialShopFor(customer);
    final destination = defaultDestinationFor(customer, shop);

    _shopId = shop?.id;
    _city = destination.city;
    _region = destination.region;
  }

  /// A shop chip — or «بدون تحديد» — tapped.
  ///
  /// **Tapping one is choosing where the order goes**, so the tiles move to that shop's place, or
  /// back to the customer's own address for «بدون تحديد». A source that names no place leaves
  /// the tiles as they are: clearing a city somebody picked by hand would be the form inventing
  /// a decision nobody made.
  void _chooseShop(Customer customer, CustomerShop? shop) {
    final destination = defaultDestinationFor(customer, shop);

    setState(() {
      _shopId = shop?.id;
      if (destination.city != null) {
        _city = destination.city;
        _region = destination.region;
      }
    });
    context.read<TakeOrderCubit>().clearFailure();
  }

  Widget _body(Customer customer, TakeOrderState submission) {
    final shops = customer.shops ?? const <CustomerShop>[];

    _seedPhone(customer);
    _seedDestination(customer);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            children: [
              _CustomerBanner(customer: customer),

              if (shops.isNotEmpty) ...[
                SizedBox(height: 14.h),
                OrderFormSection(title: 'المحل', child: _shops(customer, shops)),
              ],

              // Where it goes and who answers the phone for it, together: they are the two
              // halves of one question, and the number used to sit three sections lower under a
              // heading of its own.
              SizedBox(height: 14.h),
              OrderFormSection(
                title: 'الاستلام',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _destination(submission),
                    SizedBox(height: 10.h),
                    _recipient(submission),
                  ],
                ),
              ),

              // One card is spread into the list section by section, as the screen always was.
              // Several get a tab each, and only the open one's fields are drawn — straight in
              // the list under its heading, never boxed inside a frame of their own.
              if (_cards.length == 1) ...[
                SizedBox(height: 14.h),
                ..._cardForm(customer, submission, 0, _cards.single).sections(context),
              ] else ...[
                SizedBox(height: 14.h),
                OrderSplitNotice(
                  count: _filled.length,
                  hasVendorOrder: _cards.any((card) => card.bench == Bench.outside),
                ),
                SizedBox(height: 12.h),
                OrderTabs(
                  tabs: [
                    for (final card in _cards)
                      OrderTabData(
                        bench: card.bench,
                        linesCount: card.lines.length,
                        missing: card.missing,
                        hasErrors: _hasErrors(card, submission),
                      ),
                  ],
                  active: _active,
                  onSelect: (index) => setState(() => _active = index),
                  onAdd: _addCard,
                ),
                SizedBox(height: 14.h),
                _openOrder(customer, submission),
              ],

              // **Under the orders, not above them**: the group is said once for all of them, and a
              // clerk taking one plain order finds every section where it always was. Not asked of
              // a compensation, which is never taken into a bundle.
              if (!_isCompensation) ...[
                // Several orders add another from the «+» at the end of their tabs.
                if (_cards.length == 1) ...[
                  SizedBox(height: 6.h),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: _addCard,
                      icon: Icon(AppIcons.add, size: 18.sp),
                      label: const Text('إضافة طلبية'),
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    ),
                  ),
                ],
                SizedBox(height: 6.h),
                _groupField(),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: _filled.length > 1
                      ? 'حفظ ${ordersCount(_filled.length)} في مجموعة واحدة'
                      : 'إنشاء الطلبية',
                  // Busy, not unavailable: AppButton refuses the tap itself while loading.
                  isLoading: submission.isSubmitting,
                  onPressed: _isComplete ? _submit : null,
                ),
                if (_blockers case final blockers?) ...[
                  SizedBox(height: 6.h),
                  Text(
                    blockers,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// What keeps the save shut while the screen holds several orders, shown as "complete first:
  /// order 2 (vendor)". The orders that are not open are out of sight, so the button says what
  /// they lack rather than leaving the clerk to open each tab to find it. Null for one order,
  /// which keeps the single-order screen, and once nothing is missing.
  String? get _blockers {
    if (_cards.length == 1) return null;

    final parts = [
      if (_city == null) 'المدينة',
      for (final (index, card) in _cards.indexed)
        if (card.missing case final missing when missing.isNotEmpty)
          'الطلبية ${index + 1} (${missing.join('، ')})',
    ];

    return parts.isEmpty ? null : 'أكمل أولاً: ${parts.join('، ')}';
  }

  /// Which `orders.N` of the last save [card] was — null for a plain `POST /orders`, or for a
  /// card that was not sent.
  int? _errorCardOf(OrderCardDraft card) =>
      _sentAsBundle && _sent.contains(card) ? _sent.indexOf(card) : null;

  /// One order card's fields. A card the last save did not send has nothing to answer for.
  OrderCardForm _cardForm(
    Customer customer,
    TakeOrderState submission,
    int index,
    OrderCardDraft card,
  ) {
    return OrderCardForm(
      card: card,
      submission: _sent.contains(card) ? submission : const TakeOrderState.initial(),
      errorCard: _errorCardOf(card),
      isCompensation: _isCompensation,
      onChanged: () => setState(() {}),
      onAddLine: () => _addLine(index),
      onRemoveLine: (line) => _removeLine(card, line),
      lineAction: (line) => _moveAction(index, card, line),
      compensation: _offersCompensation
          ? OrderFormSection(
              title: 'التعويض',
              child: CompensationFields(
                draft: _compensation,
                customerId: customer.id,
                reasonError: submission.compensationReasonError,
                originalError: submission.compensatesOrderError,
                onChanged: () {
                  context.read<TakeOrderCubit>().clearFailure();
                  setState(() {});
                },
              ),
            )
          : null,
    );
  }

  /// Whether the last save was refused for anything on [card].
  bool _hasErrors(OrderCardDraft card, TakeOrderState submission) {
    final errorCard = _errorCardOf(card);

    return errorCard != null && submission.cardHasErrors(errorCard);
  }

  /// The open order of several: its heading, then its fields straight under it.
  Widget _openOrder(Customer customer, TakeOrderState submission) {
    final card = _cards[_active];

    // Keyed by the card, so switching tabs never hands one order's fields to another.
    return KeyedSubtree(
      key: ObjectKey(card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OpenOrderHeading(
            number: _active + 1,
            bench: card.bench,
            hasErrors: _hasErrors(card, submission),
            onRemove: card.lines.isEmpty ? () => _removeCard(card) : null,
          ),
          SizedBox(height: 14.h),
          _cardForm(customer, submission, _active, card),
        ],
      ),
    );
  }

  /// «نقل إلى…» on one line: the other cards it fits, and «طلبية جديدة».
  ///
  /// **Not drawn while there is one card**, so a plain order's lines are exactly today's; to
  /// split one, «إضافة طلبية» opens a second card first. Not on a compensation either, which is
  /// one order.
  ///
  /// A card that already holds this size is listed and refused, as the picker refuses a size
  /// already on the card: two lines of one size would be priced apart.
  Widget? _moveAction(int index, OrderCardDraft card, OrderLineDraft line) {
    if (_isCompensation || _cards.length == 1) return null;

    final targets = moveTargets(cards: _benches, from: index, line: benchOf(line.product));

    return PopupMenuButton<int>(
      tooltip: 'نقل إلى…',
      icon: Icon(AppIcons.transfer, size: 20.r),
      // -1 is «طلبية جديدة»: a card that does not exist yet has no index.
      onSelected: (to) => _moveLine(card, line, to < 0 ? null : to),
      itemBuilder: (_) => [
        for (final target in targets)
          if (_cards[target].lines.any((held) => held.variant.id == line.variant.id))
            PopupMenuItem<int>(
              value: target,
              enabled: false,
              child: Text('الطلبية ${target + 1} — المقاس مضاف فيها'),
            )
          else
            PopupMenuItem<int>(value: target, child: Text('الطلبية ${target + 1}')),
        const PopupMenuItem<int>(value: -1, child: Text('طلبية جديدة')),
      ],
    );
  }

  /// Which bundle the orders go into — «بدون مجموعة» for a plain order. Fixed when the screen
  /// was opened from a bundle.
  Widget _groupField() {
    final locked = widget.bundleId != null;
    final value = switch (_group) {
      BundleExisting(:final bundle) => 'مجموعة ${bundle.code}',
      // Opened from a bundle that is still being named.
      _ when locked => 'المجموعة المختارة',
      BundleNew() => 'مجموعة جديدة',
      BundleNone() => 'بدون مجموعة',
    };

    return PlacePickerTile(
      caption: 'المجموعة',
      value: value,
      isChosen: _group is! BundleNone || locked,
      icon: locked ? AppIcons.locked : AppIcons.bundle,
      onTap: locked ? () {} : _pickGroup,
    );
  }

  /// Which branch the bags are for. Optional, and absent for a customer with no shops.
  Widget _shops(Customer customer, List<CustomerShop> shops) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        ChoiceChip(
          label: const Text('بدون تحديد'),
          selected: _shopId == null,
          onSelected: (_) => _chooseShop(customer, null),
        ),
        for (final shop in shops)
          ChoiceChip(
            label: Text(shop.name),
            selected: _shopId == shop.id,
            onSelected: (_) => _chooseShop(customer, shop),
          ),
      ],
    );
  }

  /// Where the order goes.
  ///
  /// **The office branches are in the same list as the delivery cities**, so choosing
  /// «إستلام مكتب(قرجي)» is how an order becomes a collection — the server reads the fulfilment
  /// type off whichever city is chosen, and there is no second switch here to disagree with it.
  Widget _destination(TakeOrderState submission) {
    final scheme = context.colorScheme;
    final city = _city;
    final error = submission.cityError ?? submission.regionError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: PlacePickerTile(
                caption: 'المدينة',
                value: city?.name ?? 'مطلوبة',
                isChosen: city != null,
                // The delivery price, inside the box of the city it comes from. It is added
                // to no total, here or on the server — the courier bills it to the customer at
                // the door — and the box it sits in is the whole of what it is about.
                trailing: city != null && city.hasDeliveryPrice
                    ? '${city.deliveryPrice!.grouped} د.ل'
                    : null,
                onTap: _pickCity,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: PlacePickerTile(
                caption: 'المنطقة',
                // Named when there is one, invited when there is not — «بلا منطقة» would read
                // as a choice somebody made rather than as a box still to fill.
                value: _region?.name ?? 'اختياري',
                isChosen: _region != null,
                onTap: _pickRegion,
              ),
            ),
          ],
        ),
        // Only the server's refusal, when there is one.
        if (error != null) ...[
          SizedBox(height: 6.h),
          Text(error, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
        ],
        // **Who pays the courier, asked where the courier's price is shown.** Off by default —
        // the recipient pays at the door — and absent for an office pickup, which has no courier.
        if (city != null && !city.isOfficePickup) ...[
          SizedBox(height: 6.h),
          DeliveryPayerSwitch(
            value: _wePayDelivery,
            onChanged: (value) => setState(() => _wePayDelivery = value),
            deliveryPrice: city.deliveryPrice,
            isCompensation: _isCompensation,
          ),
        ],
      ],
    );
  }

  /// **One field, and it is the only thing here the customer's record does not already say.**
  ///
  /// The name is the customer's and the address is their shop's — both are on the order from
  /// the moment it is taken, through `customer_id` and `customer_shop_id`. Asking for them
  /// again was asking the clerk to copy out what the screen behind them was already showing,
  /// and every copy is a chance to mistype.
  ///
  /// The number is the exception: it is the one the courier rings, and it is *sometimes*
  /// somebody else — a brother at the shop, a driver. So it is offered already filled with the
  /// customer's own number and left open to be changed.
  Widget _recipient(TakeOrderState submission) {
    return AppTextField(
      controller: _recipientPhone,
      label: 'هاتف الاستلام',
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      errorText: submission.recipientPhoneError,
    );
  }
}

/// Who this order is for — stated, not asked.
class _CustomerBanner extends StatelessWidget {
  const _CustomerBanner({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: scheme.primary,
            child: Text(
              customer.name.characters.firstOrNull ?? '؟',
              style: context.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  customer.code,
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: 12.h),
            AppButton.outlined(label: 'إعادة المحاولة', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
