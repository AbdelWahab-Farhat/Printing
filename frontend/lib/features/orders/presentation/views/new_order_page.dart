import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/print_colors/print_colors_sheet.dart';
import 'package:dayaa/core/print_colors/print_colors_view.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_detail_cubit.dart';
import 'package:dayaa/features/customers/presentation/widgets/design_thumbnail.dart';
import 'package:dayaa/features/orders/models/default_destination.dart';
import 'package:dayaa/features/orders/models/one_bench.dart';
import 'package:dayaa/features/orders/models/print_artwork.dart';
import 'package:dayaa/features/orders/models/vendor_requirement.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/additional_cost_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/compensation_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/delivery_payer_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/design_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/destination_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_additional_cost.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_line_row.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_urgent_switch.dart';
import 'package:dayaa/features/orders/presentation/widgets/place_picker_tile.dart';
import 'package:dayaa/features/orders/presentation/widgets/product_picker_sheet.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/widgets/vendor_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  const NewOrderPage({required this.customerId, this.customer, super.key});

  final int customerId;

  /// The customer the caller was already looking at, so the form opens with their name in place
  /// instead of a spinner. Null on a cold deep link, where it is fetched.
  final Customer? customer;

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
      child: _NewOrderView(fallback: customer),
    );
  }
}

class _NewOrderView extends StatefulWidget {
  const _NewOrderView({this.fallback});

  final Customer? fallback;

  @override
  State<_NewOrderView> createState() => _NewOrderViewState();
}

class _NewOrderViewState extends State<_NewOrderView> {
  /// **The form owns its draft**, as every other form in this app does: controllers are
  /// widget-lifecycle resources that must be disposed, and a Cubit is not a disposal mechanism.
  /// What the Cubit holds is the one fact this form must not be able to change — the customer.
  final List<OrderLineDraft> _lines = [];

  final TextEditingController _discount = TextEditingController();
  final TextEditingController _recipientPhone = TextEditingController();
  final TextEditingController _notes = TextEditingController();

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

  /// Who will make it, for an order a vendor executes. Held as the model rather than an id so
  /// the tile can print the name without a second read of the list.
  Vendor? _vendor;

  /// Whether this order needs, is offered, or has no use for a vendor — read off the products
  /// on its lines, by the server's own rule. See [vendorRequirementFor].
  VendorRequirement get _vendorRequirement =>
      vendorRequirementFor([for (final line in _lines) line.product]);

  /// Whether the lines hold a وسيط product beside one of ours — refused by the server, so the
  /// button stays shut and the lines say why. See `one_bench.dart`.
  bool get _mixesBenches => linesMixBenches([
    for (final line in _lines) line.product.productCategory?.productionMode.isOrderedAlone ?? false,
  ]);

  _DesignSource _designSource = _DesignSource.none;

  /// The files chosen from the customer's library, in the order they were picked — which is the
  /// order the server numbers the versions in, so «التصميم الأول» means the first one here.
  ///
  /// Held as models rather than ids so the chips can show the thumbnail and the label without a
  /// second read of the library.
  List<CustomerDesign> _designs = const [];

  /// Hidden without the grant — and refused by the server either way, which is the half that
  /// is a rule.
  bool get _mayDiscount => sl<Session>().can(AppPermission.discountOrders);

  /// What the vendor charges, on a وسيط line — read and written behind the same grant.
  bool get _seesVendorCost => sl<Session>().can(AppPermission.viewProductCost);

  /// The charge going the other way, behind a grant of its own.
  ///
  /// **`orders.additional_cost`, not `orders.discount`.** The two are money moving in opposite
  /// directions and the server guards them separately — a clerk who may charge for «تغليف خاص»
  /// is not thereby allowed to take money off an invoice.
  bool get _mayCharge => sl<Session>().can(AppPermission.addOrderAdditionalCost);

  /// Colours typed here for a chosen design, by library design id. Sent with the order; the
  /// server fills an uncoloured library design with them, or keeps them on this order's copy
  /// only (PRINT-COLORS.md §9). Anybody taking the order may type them.
  final Map<int, List<PrintColor>> _typedColors = {};

  /// The colours this order will carry for [design]: what was typed here, else the library's.
  List<PrintColor> _colorsOf(CustomerDesign design) =>
      _typedColors[design.id] ?? design.printColors;

  /// Whether a line goes through our press. A print order must carry a design with its colours.
  /// See [linesPrintHere].
  bool get _printsHere => linesPrintHere([for (final line in _lines) line.product]);

  /// Whether the design picker is on screen: under «تصميم العميل» and «من عندنا», and under
  /// «بدون تصميم» too on a print order, where it means a reprint of a file already on record.
  bool get _showsDesignPicker => _designSource != _DesignSource.none || _printsHere;

  /// Whether the artwork is what a print order needs. See [printArtworkIsReady].
  bool get _artworkIsReady => printArtworkIsReady(
    printsHere: _printsHere,
    drawnInHouse: _designSource == _DesignSource.inHouse,
    designColors: [for (final design in _designs) _colorsOf(design)],
  );

  /// What the customer is being charged beyond the products, as the sheet last answered.
  ///
  /// **Held here rather than sent**, which is the one thing that differs from «تعديل الطلبية»:
  /// there is no order yet for a charge to be written against, so it waits for «إنشاء الطلبية»
  /// with the rest of the form. Null until the sheet is opened, and again when it is answered
  /// with an empty box.
  AdditionalCostDraft? _additionalCost;

  /// Whether the customer asked for this one to jump the queue.
  ///
  /// Not behind a permission of its own: the person taking the order is the one being told it
  /// is urgent, and `orders.manage` — which this whole form already costs — is the grant.
  bool _isUrgent = false;

  /// «التوصيل علينا» — off, the recipient pays at the door. Only offered for a delivery.
  bool _wePayDelivery = false;

  /// «طلبية تعويض» — goods sent out free. Offered only to `orders.compensation`; when on, the
  /// discount and the additional cost are hidden and not sent.
  final CompensationDraft _compensation = CompensationDraft();

  bool get _mayCompensate => sl<Session>().can(AppPermission.compensationOrders);

  /// Whether this order goes out free — only ever true for a reader holding the grant.
  bool get _isCompensation => _mayCompensate && _compensation.isOn;

  @override
  void dispose() {
    _compensation.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    _discount.dispose();
    _recipientPhone.dispose();
    _notes.dispose();
    super.dispose();
  }

  // ── the draft ──────────────────────────────────────────────────────────────────────────

  Future<void> _addLine() async {
    // **One line per size, and the picker is where that is enforced.** Two lines of the same
    // size are quoted separately — 100 and 200 are priced as 100 and as 200, never as the 300
    // the customer is buying — so the size already on the form is greyed out where it is chosen
    // rather than refused after the fact.
    final picked = await showProductPicker(
      context: context,
      addedVariantIds: {for (final line in _lines) line.variant.id},
    );
    if (picked == null || !mounted) return;

    setState(() {
      _lines.add(
        OrderLineDraft(
          product: picked.product,
          variant: picked.variant,
          quote: sl<LineQuoteCubit>(),
        ),
      );
    });
  }

  void _removeLine(OrderLineDraft line) {
    setState(() {
      _lines.remove(line);
      // The vendor belonged to the وسيط lines. With the last of them gone the row disappears,
      // and an id kept behind a row nobody can see would be sent with nothing to explain it.
      if (!_vendorRequirement.isOffered) _vendor = null;
    });
    line.dispose();
  }

  /// Opens the same picker the purchase-order screens use — the vendors we still deal with.
  ///
  /// **Never a free-text box.** The field is `exists:vendors,id` on the server, and the name on
  /// the order is snapshotted from the row chosen here, not typed.
  Future<void> _pickVendor() async {
    final vendor = await showVendorPicker(context: context);
    if (vendor == null || !mounted) return;

    setState(() => _vendor = vendor);
    // A refusal about the vendor disappears as the choice changes, rather than lingering under
    // a tile that no longer shows what was refused.
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// Opens the customer's library, where a file may also be uploaded into it.
  ///
  /// The same sheet the order screen uses, so uploading during the order is uploading into the
  /// customer's library — the file is their property and the next order points at the same one.
  Future<void> _pickDesigns() async {
    final picked = await showDesignPicker(
      context: context,
      // From the Cubit, which is the one place this form cannot change the customer.
      customerId: context.read<TakeOrderCubit>().customerId,
      selected: _designs,
    );

    if (picked == null || !mounted) return;

    setState(() => _designs = picked);
    // A refusal about the artwork disappears as the selection changes, rather than lingering
    // under a picker that no longer holds what was refused.
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// «ألوان الطباعة» for a chosen design, held here and sent with the order. Nothing is written
  /// until «إنشاء الطلبية»: an abandoned form leaves the library as it was. The sheet refuses an
  /// empty list or a slot without its colour, so a two-colour job cannot leave with one.
  Future<void> _editDesignColors(CustomerDesign design) async {
    final colors = await showPrintColorsSheet(
      context: context,
      initial: _colorsOf(design),
      required: true,
      confirmLabel: 'اعتماد الألوان',
    );
    if (colors == null || !mounted) return;

    setState(() => _typedColors[design.id] = colors);
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// Charges the customer for something no line on the order describes — «تغليف خاص»، «نقل».
  ///
  /// **The same sheet «تعديل الطلبية» opens**, so the five categories and the two rules about
  /// them are one vocabulary rather than two copies of one. It reopens on its own last answer,
  /// because there is no order here to read the charge back off.
  ///
  /// **Nothing is sent.** The edit screen posts the moment its sheet closes, since the order
  /// exists; here the answer is held and goes down with the order itself — one request, and no
  /// charge left behind if the order is abandoned.
  Future<void> _editAdditionalCost() async {
    final draft = await showAdditionalCostSheet(
      context: context,
      initial: _additionalCost,
    );

    if (draft == null || !mounted) return;

    // An empty box is how a charge is taken back off, exactly as it is on the edit screen —
    // and here that means forgetting it rather than sending a zero.
    setState(() => _additionalCost = draft.isCharging ? draft : null);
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
  bool get _isComplete =>
      _lines.isNotEmpty &&
      _city != null &&
      !_mixesBenches &&
      _artworkIsReady &&
      (!_isCompensation || _compensation.isComplete) &&
      (!_vendorRequirement.isRequired || _vendor != null) &&
      _lines.every(
        (line) =>
            line.quantity.text.trim().isNotEmpty &&
            (!line.isPricedByHand || line.unitPrice.text.trim().isNotEmpty),
      );

  void _submit() {
    final city = _city;
    if (city == null) return;

    context.read<TakeOrderCubit>().submit(
      cityId: city.id,
      regionId: _region?.id,
      customerShopId: _shopId,
      designSource: _designSource.value,
      // Dropped by the use case when the source is «بدون تصميم», the same way the fee is —
      // the picker being hidden is the suggestion, and that is the rule. A print order keeps
      // them: there the picker stays open for the file being reprinted.
      designIds: [for (final design in _designs) design.id],
      designColors: {
        for (final design in _designs) design.id: ?_typedColors[design.id],
      },
      printsHere: _printsHere,
      // Not merely hidden: a clerk without the grant sends no discount at all, so the server
      // has nothing to refuse.
      discount: _mayDiscount && !_isCompensation ? _discount.text : null,
      // The same rule again, on the grant of its own. The three travel together or not at all —
      // the use case drops the category and the note with the money.
      additionalCost: _mayCharge && !_isCompensation ? _additionalCost?.amount : null,
      additionalCostReason: _mayCharge && !_isCompensation ? _additionalCost?.reason : null,
      additionalCostNote: _mayCharge && !_isCompensation ? _additionalCost?.note : null,
      isCompensation: _isCompensation,
      compensationReason: _compensation.reason,
      compensationNote: _compensation.note.text,
      compensatesOrderId: _compensation.original?.id,
      // Only while the row is on screen — the same rule the discount follows.
      vendorId: _vendorRequirement.isOffered ? _vendor?.id : null,
      recipientPhone: _recipientPhone.text,
      notes: _notes.text,
      // Only when it was ticked. A `false` on every ordinary order would be the app saying
      // something about a field nobody touched — see `OrderData::$isUrgent`.
      isUrgent: _isUrgent ? true : null,
      // Only for a delivery: an office pickup has no courier to pay, whatever the switch said
      // before the city was changed.
      wePayDelivery: _wePayDelivery && !city.isOfficePickup,
      lines: [
        for (final line in _lines)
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
  }

  // ── the screen ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocListener<TakeOrderCubit, TakeOrderState>(
      listener: (context, state) {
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
                _Section(title: 'المحل', child: _shops(customer, shops)),
              ],

              // Where it goes and who answers the phone for it, together: they are the two
              // halves of one question, and the number used to sit three sections lower under a
              // heading of its own.
              SizedBox(height: 14.h),
              _Section(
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

              SizedBox(height: 14.h),
              _Section(
                title: 'البنود',
                // On the heading, not a full-width button under the list — see [_Section.action].
                action: TextButton.icon(
                  onPressed: _addLine,
                  icon: Icon(AppIcons.add, size: 18.sp),
                  label: const Text('إضافة منتج'),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
                child: _linesSection(submission),
              ),

              // Under the lines, because the lines are what decide whether it is asked at all.
              if (_vendorRequirement.isOffered) ...[
                SizedBox(height: 14.h),
                _Section(title: 'المورد', child: _vendorSection(submission)),
              ],

              SizedBox(height: 14.h),
              _Section(title: 'التصميم', child: _design(submission)),

              // **Above the discount, because it replaces it**: a compensation owes nothing, so
              // the discount and the additional cost are not asked while it is on.
              if (_mayCompensate) ...[
                SizedBox(height: 14.h),
                _Section(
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
                ),
              ],

              if (_mayDiscount && !_isCompensation) ...[
                SizedBox(height: 14.h),
                _Section(
                  title: 'الخصم',
                  child: AppTextField(
                    controller: _discount,
                    label: 'قيمة الخصم',
                    hint: '0',
                    // Whole dinars, and safe to strip the point here: this box starts empty.
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]'))],
                    errorText: submission.discountError,
                    onChanged: (_) => context.read<TakeOrderCubit>().clearFailure(),
                  ),
                ),
              ],

              // **Beside the discount, because they are the same kind of decision** — money a
              // person adds to the invoice or takes off it, both behind a grant, neither
              // computed from anything. It is not in «إجمالي البنود (تقديري)» at the foot of
              // the form and must not read as though it were: that figure is the lines, and the
              // total this lands in is the server's.
              if (_mayCharge && !_isCompensation) ...[
                SizedBox(height: 14.h),
                _Section(
                  title: 'التكلفة الإضافية',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // What is being charged, in the words the invoice will use for it — see
                      // [OrderAdditionalCost].
                      if (_additionalCost?.caption case final caption?) ...[
                        OrderAdditionalCost(
                          caption: caption,
                          // Latin digits, like every other figure in the app — the sheet hands
                          // back exactly what was typed, «٢٥» and all.
                          amount: _additionalCost!.normalisedAmount,
                        ),
                        SizedBox(height: 14.h),
                      ],
                      AppButton.tonal(
                        // The word changes with the form, because the two are different acts:
                        // one adds a charge, the other argues with one already agreed.
                        label: _additionalCost == null
                            ? 'إضافة تكلفة إضافية'
                            : 'تعديل التكلفة الإضافية',
                        icon: _additionalCost == null ? AppIcons.add : AppIcons.edit,
                        onPressed: _editAdditionalCost,
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 14.h),
              // **Above «ملاحظات», not inside it.** «مستعجلة» written into a free-text box is a
              // sentence nothing can filter on, which is exactly what this field replaces.
              _Section(
                title: 'الاستعجال',
                // The same control «تعديل الطلبية» carries, not a second copy of it: same word,
                // same red, same shape — and one of them to re-word the day it is re-worded.
                child: OrderUrgentSwitch(
                  value: _isUrgent,
                  onChanged: (value) => setState(() => _isUrgent = value),
                ),
              ),

              SizedBox(height: 14.h),
              _Section(
                title: 'ملاحظات',
                child: AppTextField(
                  controller: _notes,
                  hint: 'أي شيء يخص هذه الطلبية',
                  maxLines: 3,
                ),
              ),

              SizedBox(height: 14.h),
              _Estimate(lines: _lines),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: AppButton(
              label: 'إنشاء الطلبية',
              // Busy, not unavailable: AppButton refuses the tap itself while loading.
              isLoading: submission.isSubmitting,
              onPressed: _isComplete ? _submit : null,
            ),
          ),
        ),
      ],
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

  Widget _linesSection(TakeOrderState submission) {
    final scheme = context.colorScheme;
    final itemsError = submission.itemsError ?? (_mixesBenches ? mixedBenchesMessage : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_lines.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              'لم يُضَف أي منتج بعد',
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        for (final (index, line) in _lines.indexed)
          OrderLineRow(
            // Keyed by the line itself, so removing the middle one does not hand its
            // controllers — and its price — to the row below it.
            key: ObjectKey(line),
            line: line,
            quantityError: submission.quantityError(index),
            unitPriceError: submission.unitPriceError(index),
            unitCostError: submission.unitCostError(index),
            showVendorCost: _seesVendorCost,
            onChanged: () {
              context.read<TakeOrderCubit>().clearFailure();
              // The button's «is this complete» reads the controllers directly.
              setState(() {});
            },
            onRemove: () => _removeLine(line),
          ),
        if (itemsError != null) ...[
          SizedBox(height: 6.h),
          Text(itemsError, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
        ],
      ],
    );
  }

  /// Who will make it — drawn only when something on the order is a vendor's work.
  ///
  /// **Required where the server requires it, and nowhere else.** Every line وسيط puts the
  /// order on the vendor road, and `CreateOrder` refuses it without one — «الطلبية الوسيطة
  /// تحتاج مورداً». A printed line beside وسيط ones is refused whole (see [_mixesBenches]), so
  /// «اختياري» is only ever seen mid-edit, while the line that does not belong is removed.
  ///
  /// The clerk **never sees or types a cost** on this screen. That is not a layout decision —
  /// the payload does not carry one for them.
  Widget _vendorSection(TakeOrderState submission) {
    final scheme = context.colorScheme;
    final required = _vendorRequirement.isRequired;
    final error = submission.vendorError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlacePickerTile(
          caption: 'المورد',
          // Named when there is one, invited when there is not — and the invitation says
          // whether the form will send without it. That word is the whole explanation; the
          // road the order takes is the server's business and is read off the order afterwards.
          value: _vendor?.name ?? (required ? 'مطلوب' : 'اختياري'),
          isChosen: _vendor != null,
          icon: AppIcons.vendors,
          onTap: _pickVendor,
        ),
        // Only the server's refusal, when there is one — nothing is said under the tile otherwise.
        if (error != null) ...[
          SizedBox(height: 6.h),
          Text(error, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
        ],
      ],
    );
  }

  /// Whose work the artwork was — and the files.
  ///
  /// **The picker is hidden under «بدون تصميم» and shown under the other two.** That source
  /// means a repeat print of something already agreed, or plain bags with nothing on them:
  /// there is no file, and offering to pick one would invite a selection the use case then
  /// drops on the way out.
  ///
  /// It is shown under «من عندنا» as well as «تصميم العميل», and deliberately. The two answer
  /// *whose work it was* — the question that moves money — not whether a file exists yet. Our
  /// own designer often finishes before the order is taken, and an order whose fee we charge is
  /// no less able to carry the file it was charged for.
  Widget _design(TakeOrderState submission) {
    final designsError = submission.designsError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_DesignSource>(
          segments: [
            for (final option in _DesignSource.values)
              ButtonSegment<_DesignSource>(value: option, label: Text(option.label)),
          ],
          selected: {_designSource},
          showSelectedIcon: false,
          onSelectionChanged: (choice) => setState(() => _designSource = choice.first),
        ),
        // **No «أجرة التصميم» box**, by the owner's decision (ORDER-DESIGN-FEE.md): employees
        // never see the fee, and whoever holds `orders.design_fee` sets it from the order.
        // Nothing is said under «بدون تصميم» on plain goods: the segment is the whole answer.
        // On a print order it means a reprint, and the file being reprinted is still picked.
        if (_showsDesignPicker) ...[
          SizedBox(height: 10.h),
          if (_printsHere && _designs.isEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                _designSource == _DesignSource.inHouse
                    ? 'يمكن إنشاء الطلبية الآن وفتح «تذكرة تصميم» منها — تُحدَّد الألوان في التذكرة'
                    : 'طلبية طباعة: اختر التصميم وحدّد ألوانه — لا تُنشأ دونها',
                style: context.textTheme.bodySmall?.copyWith(
                  color: _designSource == _DesignSource.inHouse
                      ? context.colorScheme.onSurfaceVariant
                      : context.colorScheme.error,
                ),
              ),
            ),
          if (_designs.isNotEmpty) ...[
            for (final design in _designs)
              _ChosenDesign(
                design: design,
                colors: _colorsOf(design),
                colorsRequired: _printsHere,
                onEditColors: () => _editDesignColors(design),
                onRemove: () => setState(() {
                  _designs = [
                    for (final kept in _designs)
                      if (kept.id != design.id) kept,
                  ];
                  _typedColors.remove(design.id);
                }),
              ),
            SizedBox(height: 4.h),
          ],
          AppButton.tonal(
            label: _designs.isEmpty ? 'اختيار التصميم' : 'تعديل الاختيار (${_designs.length})',
            icon: AppIcons.add,
            onPressed: _pickDesigns,
          ),
          // Only the server's refusal, when there is one.
          if (designsError != null) ...[
            SizedBox(height: 6.h),
            Text(
              designsError,
              style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
            ),
          ],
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

/// One file the order is about to carry, and the way to take it back off.
///
/// **The thumbnail, not a glyph standing for it.** Two versions of one logo are «الشعار الأزرق»
/// and «الشعار الأزرق — نسخة معدّلة»; told apart by their names alone they are two identical
/// rows of text, and the wrong one goes to the press. The picker shows them the same way.
///
/// Removing here unpicks the file from this order. Nothing leaves the customer's library — it
/// is their property, and this screen never had the right to delete it.
///
/// «ألوان الطباعة» تحت الملف الذي تخصّه، كما في «تعديل الطلبية»: الحبرُ ونسخةُ الملف في نظرةٍ
/// واحدة.
///
/// On a print order ([colorsRequired]) the colours are mandatory (PRINT-COLORS.md §9): until
/// they are complete the card is outlined in red, says «مطلوب», and the button is a full one.
class _ChosenDesign extends StatelessWidget {
  const _ChosenDesign({
    required this.design,
    required this.colors,
    required this.onRemove,
    required this.onEditColors,
    this.colorsRequired = false,
  });

  final CustomerDesign design;

  /// What this order will carry: typed in the form, or the library's.
  final List<PrintColor> colors;
  final bool colorsRequired;
  final VoidCallback onRemove;
  final VoidCallback onEditColors;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final complete = PrintColor.listIsComplete(colors);
    final missing = colorsRequired && !complete;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14.r),
          border: missing ? Border.all(color: scheme.error, width: 1.5) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DesignThumbnail(design: design, size: 40),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    design.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(AppIcons.close, size: 20.sp),
                  color: scheme.onSurfaceVariant,
                  tooltip: 'إزالة من الطلبية',
                ),
              ],
            ),
            if (colors.isNotEmpty)
              Padding(
                padding: EdgeInsetsDirectional.only(top: 8.h, end: 8.w),
                child: PrintColorsView(colors: colors),
              ),
            if (missing) ...[
              Padding(
                padding: EdgeInsetsDirectional.only(top: 8.h, end: 8.w),
                child: Text(
                  colors.isEmpty
                      ? 'مطلوب: ألوان الطباعة — كم لوناً، وما هو كل لون'
                      : 'مطلوب: لونٌ بلا عيّنة — اختر لون كل خانة',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(top: 8.h, end: 8.w),
                child: AppButton(
                  label: 'تحديد ألوان الطباعة',
                  icon: AppIcons.printColors,
                  onPressed: onEditColors,
                ),
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: Icon(AppIcons.printColors, size: 18.r),
                  label: Text(colors.isEmpty ? 'إضافة ألوان الطباعة' : 'تعديل الألوان'),
                  onPressed: onEditColors,
                ),
              ),
          ],
        ),
      ),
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

/// What the lines add up to — **an estimate, and it says so.**
///
/// Delivery is not in it, and is in no total the server sends back either — the fee is the
/// courier's, billed to the customer at the door. Nothing here is shown at all until every line
/// has a price from the server, because a partial sum labelled «الإجمالي» is the kind of number
/// somebody reads out down a phone.
class _Estimate extends StatelessWidget {
  const _Estimate({required this.lines});

  final List<OrderLineDraft> lines;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    final totals = [
      for (final line in lines) ?line.quote.state.quote?.total,
    ];

    final isComplete = lines.isNotEmpty && totals.length == lines.length;
    final sum = totals.fold<num>(0, (running, total) => running + (num.tryParse(total) ?? 0));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'إجمالي البنود (تقديري)',
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Text(
            isComplete ? '${groupedDecimal(sum.toString())} د.ل' : '—',
            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// The three answers to «من صمّم؟», with the wire value each sends.
enum _DesignSource {
  none('none', 'بدون تصميم'),
  customer('customer', 'تصميم العميل'),
  inHouse('in_house', 'من عندنا');

  const _DesignSource(this.value, this.label);

  final String value;
  final String label;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});

  final String title;
  final Widget child;

  /// A small control at the far end of the title row — «إضافة منتج» beside «البنود». On the
  /// heading rather than under the list, so it costs the form no row of its own and is found
  /// where a reader's eye already is when they decide the list is short.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            ?action,
          ],
        ),
        SizedBox(height: action == null ? 8.h : 4.h),
        child,
      ],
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
