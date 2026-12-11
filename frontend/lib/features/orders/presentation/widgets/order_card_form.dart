import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/print_colors/print_colors_sheet.dart';
import 'package:dayaa/core/print_colors/print_colors_view.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/customers/presentation/widgets/design_thumbnail.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/orders/models/one_bench.dart';
import 'package:dayaa/features/orders/models/order_cards.dart';
import 'package:dayaa/features/orders/models/print_artwork.dart';
import 'package:dayaa/features/orders/models/vendor_requirement.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/additional_cost_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/design_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_additional_cost.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_line_row.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_urgent_switch.dart';
import 'package:dayaa/features/orders/presentation/widgets/place_picker_tile.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/widgets/vendor_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One order on the new-order screen, as the form holds it: its lines and everything that is
/// decided per order rather than once for the whole screen.
///
/// **The form owns its draft**, as every other form in this app does: controllers are
/// widget-lifecycle resources that must be disposed, and a Cubit is not a disposal mechanism.
/// A plain mutable class, because it never crosses the wire and is never stored.
class OrderCardDraft {
  final List<OrderLineDraft> lines = [];

  final TextEditingController discount = TextEditingController();
  final TextEditingController notes = TextEditingController();

  /// Who will make it, for an order a vendor executes. Held as the model rather than an id so
  /// the tile can print the name without a second read of the list.
  Vendor? vendor;

  OrderDesignSource designSource = OrderDesignSource.none;

  /// The files chosen from the customer's library, in the order they were picked — which is the
  /// order the server numbers the versions in, so «التصميم الأول» means the first one here.
  ///
  /// Held as models rather than ids so the chips can show the thumbnail and the label without a
  /// second read of the library.
  List<CustomerDesign> designs = const [];

  /// Colours typed here for a chosen design, by library design id. Sent with the order; the
  /// server fills an uncoloured library design with them, or keeps them on this order's copy
  /// only (PRINT-COLORS.md §9). Anybody taking the order may type them.
  final Map<int, List<PrintColor>> typedColors = {};

  /// What the customer is being charged beyond the products, as the sheet last answered.
  ///
  /// **Held here rather than sent**, which is the one thing that differs from «تعديل الطلبية»:
  /// there is no order yet for a charge to be written against, so it waits for «إنشاء الطلبية»
  /// with the rest of the form. Null until the sheet is opened, and again when it is answered
  /// with an empty box.
  AdditionalCostDraft? additionalCost;

  /// Whether the customer asked for this one to jump the queue.
  ///
  /// Not behind a permission of its own: the person taking the order is the one being told it
  /// is urgent, and `orders.manage` — which this whole form already costs — is the grant.
  bool isUrgent = false;

  /// The bench this card's lines are made on, or null while it has none. See [benchOf].
  Bench? get bench => lines.isEmpty ? null : benchOf(lines.first.product);

  /// Whether this order needs, is offered, or has no use for a vendor — read off the products
  /// on its lines, by the server's own rule. See [vendorRequirementFor].
  VendorRequirement get vendorRequirement =>
      vendorRequirementFor([for (final line in lines) line.product]);

  /// Whether the lines hold a وسيط product beside one of ours — refused by the server, so the
  /// button stays shut and the lines say why. See `one_bench.dart`.
  bool get mixesBenches => linesMixBenches([
    for (final line in lines) line.product.productCategory?.productionMode.isOrderedAlone ?? false,
  ]);

  /// The colours this order will carry for [design]: what was typed here, else the library's.
  List<PrintColor> colorsOf(CustomerDesign design) => typedColors[design.id] ?? design.printColors;

  /// Whether a line goes through our press. A print order must carry a design with its colours.
  /// See [linesPrintHere].
  bool get printsHere => linesPrintHere([for (final line in lines) line.product]);

  /// Whether the design picker is on screen: under «تصميم العميل» and «من عندنا», and under
  /// «بدون تصميم» too on a print order, where it means a reprint of a file already on record.
  bool get showsDesignPicker => designSource != OrderDesignSource.none || printsHere;

  /// Whether the artwork is what a print order needs. See [printArtworkIsReady].
  bool get artworkIsReady => printArtworkIsReady(
    printsHere: printsHere,
    drawnInHouse: designSource == OrderDesignSource.inHouse,
    designColors: [for (final design in designs) colorsOf(design)],
  );

  /// Every line has a quantity, every hand-priced line has a price, and there is a vendor where
  /// every line is a vendor's work — and the lines are all on one bench. The city is the
  /// screen's, and is checked there.
  bool get isComplete =>
      lines.isNotEmpty &&
      !mixesBenches &&
      artworkIsReady &&
      (!vendorRequirement.isRequired || vendor != null) &&
      lines.every(
        (line) =>
            line.quantity.text.trim().isNotEmpty &&
            (!line.isPricedByHand || line.unitPrice.text.trim().isNotEmpty),
      );

  /// Takes [line] off this card. The caller disposes it, or puts it on another card.
  void take(OrderLineDraft line) {
    lines.remove(line);
    // The vendor belonged to the وسيط lines. With the last of them gone the row disappears,
    // and an id kept behind a row nobody can see would be sent with nothing to explain it.
    if (!vendorRequirement.isOffered) vendor = null;
  }

  void dispose() {
    for (final line in lines) {
      line.dispose();
    }
    discount.dispose();
    notes.dispose();
  }
}

/// The three answers to «من صمّم؟», with the wire value each sends.
enum OrderDesignSource {
  none('none', 'بدون تصميم'),
  customer('customer', 'تصميم العميل'),
  inHouse('in_house', 'من عندنا');

  const OrderDesignSource(this.value, this.label);

  final String value;
  final String label;
}

/// One order card: its lines, its vendor, its artwork and its money — every section of the
/// new-order screen that belongs to one order rather than to the whole screen.
///
/// **One card is today's screen, section for section.** The compensation section sits between
/// the artwork and the discount, as it always has, through [compensation]. While it is the only
/// card the screen spreads [sections] straight into its list, so they are built lazily as they
/// always were; once there are more, each card is drawn whole inside an [OrderCardFrame].
class OrderCardForm extends StatelessWidget {
  const OrderCardForm({
    required this.card,
    required this.submission,
    required this.onChanged,
    required this.onAddLine,
    required this.onRemoveLine,
    this.errorCard,
    this.isCompensation = false,
    this.compensation,
    this.lineAction,
    super.key,
  });

  final OrderCardDraft card;

  /// The last save's answer. Its complaints are read for [errorCard].
  final TakeOrderState submission;

  /// Which `orders.N` of the last save this card was, or null when it went alone to
  /// `POST /orders`, whose keys carry no prefix.
  final int? errorCard;

  /// Called after every change to [card], so the screen can redraw and re-check its button.
  final VoidCallback onChanged;

  /// «إضافة منتج» on this card. The screen decides which card the product lands on.
  final VoidCallback onAddLine;

  final ValueChanged<OrderLineDraft> onRemoveLine;

  /// Whether the order goes out free — the discount and the additional cost are not asked.
  final bool isCompensation;

  /// The compensation section, drawn between the artwork and the discount when given.
  final Widget? compensation;

  /// A control beside a line's delete button — «نقل إلى…».
  final Widget? Function(OrderLineDraft line)? lineAction;

  OrderCardDraft get _card => card;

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

  void _changed() => onChanged();

  /// Opens the same picker the purchase-order screens use — the vendors we still deal with.
  ///
  /// **Never a free-text box.** The field is `exists:vendors,id` on the server, and the name on
  /// the order is snapshotted from the row chosen here, not typed.
  Future<void> _pickVendor(BuildContext context) async {
    final vendor = await showVendorPicker(context: context);
    if (vendor == null || !context.mounted) return;

    _card.vendor = vendor;
    _changed();
    // A refusal about the vendor disappears as the choice changes, rather than lingering under
    // a tile that no longer shows what was refused.
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// Opens the customer's library, where a file may also be uploaded into it.
  ///
  /// The same sheet the order screen uses, so uploading during the order is uploading into the
  /// customer's library — the file is their property and the next order points at the same one.
  Future<void> _pickDesigns(BuildContext context) async {
    final picked = await showDesignPicker(
      context: context,
      // From the Cubit, which is the one place this form cannot change the customer.
      customerId: context.read<TakeOrderCubit>().customerId,
      selected: _card.designs,
    );

    if (picked == null || !context.mounted) return;

    _card.designs = picked;
    _changed();
    // A refusal about the artwork disappears as the selection changes, rather than lingering
    // under a picker that no longer holds what was refused.
    context.read<TakeOrderCubit>().clearFailure();
  }

  /// «ألوان الطباعة» for a chosen design, held here and sent with the order. Nothing is written
  /// until «إنشاء الطلبية»: an abandoned form leaves the library as it was. The sheet refuses an
  /// empty list or a slot without its colour, so a two-colour job cannot leave with one.
  Future<void> _editDesignColors(BuildContext context, CustomerDesign design) async {
    final colors = await showPrintColorsSheet(
      context: context,
      initial: _card.colorsOf(design),
      required: true,
      confirmLabel: 'اعتماد الألوان',
    );
    if (colors == null || !context.mounted) return;

    _card.typedColors[design.id] = colors;
    _changed();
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
  Future<void> _editAdditionalCost(BuildContext context) async {
    final draft = await showAdditionalCostSheet(context: context, initial: _card.additionalCost);

    if (draft == null || !context.mounted) return;

    // An empty box is how a charge is taken back off, exactly as it is on the edit screen —
    // and here that means forgetting it rather than sending a zero.
    _card.additionalCost = draft.isCharging ? draft : null;
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections(context));
  }

  /// The card's sections, each its own child, with today's spacing between them.
  List<Widget> sections(BuildContext context) {
    final card = errorCard;
    final additionalCost = _card.additionalCost;

    return [
      OrderFormSection(
        title: 'البنود',
        // On the heading, not a full-width button under the list — see
        // [OrderFormSection.action].
        action: TextButton.icon(
          onPressed: onAddLine,
          icon: Icon(AppIcons.add, size: 18.sp),
          label: const Text('إضافة منتج'),
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
        ),
        child: _linesSection(context, card),
      ),

      // Under the lines, because the lines are what decide whether it is asked at all.
      if (_card.vendorRequirement.isOffered) ...[
        SizedBox(height: 14.h),
        OrderFormSection(title: 'المورد', child: _vendorSection(context, card)),
      ],

      SizedBox(height: 14.h),
      OrderFormSection(title: 'التصميم', child: _design(context, card)),

      // **Above the discount, because it replaces it**: a compensation owes nothing, so
      // the discount and the additional cost are not asked while it is on.
      if (compensation case final section?) ...[SizedBox(height: 14.h), section],

      if (_mayDiscount && !isCompensation) ...[
        SizedBox(height: 14.h),
        OrderFormSection(
          title: 'الخصم',
          child: AppTextField(
            controller: _card.discount,
            label: 'قيمة الخصم',
            hint: '0',
            // Whole dinars, and safe to strip the point here: this box starts empty.
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]'))],
            errorText: submission.discountError(card: card),
            onChanged: (_) => context.read<TakeOrderCubit>().clearFailure(),
          ),
        ),
      ],

      // **Beside the discount, because they are the same kind of decision** — money a
      // person adds to the invoice or takes off it, both behind a grant, neither
      // computed from anything. It is not in «إجمالي البنود (تقديري)» at the foot of
      // the form and must not read as though it were: that figure is the lines, and the
      // total this lands in is the server's.
      if (_mayCharge && !isCompensation) ...[
        SizedBox(height: 14.h),
        OrderFormSection(
          title: 'التكلفة الإضافية',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // What is being charged, in the words the invoice will use for it — see
              // [OrderAdditionalCost].
              if (additionalCost?.caption case final caption?) ...[
                OrderAdditionalCost(
                  caption: caption,
                  // Latin digits, like every other figure in the app — the sheet hands
                  // back exactly what was typed, «٢٥» and all.
                  amount: additionalCost!.normalisedAmount,
                ),
                SizedBox(height: 14.h),
              ],
              AppButton.tonal(
                // The word changes with the form, because the two are different acts:
                // one adds a charge, the other argues with one already agreed.
                label: additionalCost == null ? 'إضافة تكلفة إضافية' : 'تعديل التكلفة الإضافية',
                icon: additionalCost == null ? AppIcons.add : AppIcons.edit,
                onPressed: () => _editAdditionalCost(context),
              ),
            ],
          ),
        ),
      ],

      SizedBox(height: 14.h),
      // **Above «ملاحظات», not inside it.** «مستعجلة» written into a free-text box is a
      // sentence nothing can filter on, which is exactly what this field replaces.
      OrderFormSection(
        title: 'الاستعجال',
        // The same control «تعديل الطلبية» carries, not a second copy of it: same word,
        // same red, same shape — and one of them to re-word the day it is re-worded.
        child: OrderUrgentSwitch(
          value: _card.isUrgent,
          onChanged: (value) {
            _card.isUrgent = value;
            _changed();
          },
        ),
      ),

      SizedBox(height: 14.h),
      OrderFormSection(
        title: 'ملاحظات',
        child: AppTextField(controller: _card.notes, hint: 'أي شيء يخص هذه الطلبية', maxLines: 3),
      ),

      SizedBox(height: 14.h),
      _Estimate(lines: _card.lines),
    ];
  }

  Widget _linesSection(BuildContext context, int? card) {
    final scheme = context.colorScheme;
    final itemsError =
        submission.itemsError(card: card) ?? (_card.mixesBenches ? mixedBenchesMessage : null);
    // A refusal of this order of a bundle as a whole (`orders.N`) — under its lines, so it is
    // seen whether or not the card is framed.
    final cardError = card == null ? null : submission.cardError(card);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_card.lines.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              'لم يُضَف أي منتج بعد',
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        for (final (index, line) in _card.lines.indexed)
          OrderLineRow(
            // Keyed by the line itself, so removing the middle one does not hand its
            // controllers — and its price — to the row below it.
            key: ObjectKey(line),
            line: line,
            quantityError: submission.quantityError(index, card: card),
            unitPriceError: submission.unitPriceError(index, card: card),
            unitCostError: submission.unitCostError(index, card: card),
            showVendorCost: _seesVendorCost,
            action: lineAction?.call(line),
            onChanged: () {
              context.read<TakeOrderCubit>().clearFailure();
              // The button's «is this complete» reads the controllers directly.
              _changed();
            },
            onRemove: () => onRemoveLine(line),
          ),
        if (cardError != null) ...[
          SizedBox(height: 6.h),
          Text(cardError, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
        ],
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
  /// تحتاج مورداً». A printed line beside وسيط ones is refused whole (see
  /// [OrderCardDraft.mixesBenches]), so «اختياري» is only ever seen mid-edit, while the line that
  /// does not belong is removed.
  ///
  /// The clerk **never sees or types a cost** on this screen. That is not a layout decision —
  /// the payload does not carry one for them.
  Widget _vendorSection(BuildContext context, int? card) {
    final scheme = context.colorScheme;
    final required = _card.vendorRequirement.isRequired;
    final error = submission.vendorError(card: card);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlacePickerTile(
          caption: 'المورد',
          // Named when there is one, invited when there is not — and the invitation says
          // whether the form will send without it. That word is the whole explanation; the
          // road the order takes is the server's business and is read off the order afterwards.
          value: _card.vendor?.name ?? (required ? 'مطلوب' : 'اختياري'),
          isChosen: _card.vendor != null,
          icon: AppIcons.vendors,
          onTap: () => _pickVendor(context),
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
  Widget _design(BuildContext context, int? card) {
    final designsError = submission.designsError(card: card);
    final designs = _card.designs;
    final printsHere = _card.printsHere;
    final inHouse = _card.designSource == OrderDesignSource.inHouse;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<OrderDesignSource>(
          segments: [
            for (final option in OrderDesignSource.values)
              ButtonSegment<OrderDesignSource>(value: option, label: Text(option.label)),
          ],
          selected: {_card.designSource},
          showSelectedIcon: false,
          onSelectionChanged: (choice) {
            _card.designSource = choice.first;
            _changed();
          },
        ),
        // **No «أجرة التصميم» box**, by the owner's decision (ORDER-DESIGN-FEE.md): employees
        // never see the fee, and whoever holds `orders.design_fee` sets it from the order.
        // Nothing is said under «بدون تصميم» on plain goods: the segment is the whole answer.
        // On a print order it means a reprint, and the file being reprinted is still picked.
        if (_card.showsDesignPicker) ...[
          SizedBox(height: 10.h),
          if (printsHere && designs.isEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                inHouse
                    ? 'يمكن إنشاء الطلبية الآن وفتح «تذكرة تصميم» منها — تُحدَّد الألوان في التذكرة'
                    : 'طلبية طباعة: اختر التصميم وحدّد ألوانه — لا تُنشأ دونها',
                style: context.textTheme.bodySmall?.copyWith(
                  color: inHouse ? context.colorScheme.onSurfaceVariant : context.colorScheme.error,
                ),
              ),
            ),
          if (designs.isNotEmpty) ...[
            for (final design in designs)
              _ChosenDesign(
                design: design,
                colors: _card.colorsOf(design),
                colorsRequired: printsHere,
                onEditColors: () => _editDesignColors(context, design),
                onRemove: () {
                  _card.designs = [
                    for (final kept in _card.designs)
                      if (kept.id != design.id) kept,
                  ];
                  _card.typedColors.remove(design.id);
                  _changed();
                },
              ),
            SizedBox(height: 4.h),
          ],
          AppButton.tonal(
            label: designs.isEmpty ? 'اختيار التصميم' : 'تعديل الاختيار (${designs.length})',
            icon: AppIcons.add,
            onPressed: () => _pickDesigns(context),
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
/// The print colours sit under the file they belong to, as on the order edit screen: the ink
/// and the version of the file at one glance.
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

    final totals = [for (final line in lines) ?line.quote.state.quote?.total];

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

/// A titled section of the new-order screen.
class OrderFormSection extends StatelessWidget {
  const OrderFormSection({required this.title, required this.child, this.action, super.key});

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

/// Which bundle the orders on the screen are saved into — the group field.
///
/// [BundleNone] with one order is today's plain `POST /orders`. See ORDER-BUNDLES-DESIGN.md §7,
/// «What Save sends».
sealed class BundleChoice {
  const BundleChoice();

  const factory BundleChoice.none() = BundleNone;

  const factory BundleChoice.newBundle() = BundleNew;

  const factory BundleChoice.existing(OrderBundle bundle) = BundleExisting;
}

final class BundleNone extends BundleChoice {
  const BundleNone();
}

final class BundleNew extends BundleChoice {
  const BundleNew();
}

final class BundleExisting extends BundleChoice {
  const BundleExisting(this.bundle);

  final OrderBundle bundle;
}

/// The frame around one card once the screen holds more than one: its number, its bench, and a
/// red outline when the last save was refused over it. What was refused is said inside, under
/// the field it is about — or under the lines, for the order as a whole.
///
/// **Absent while there is one card**, so a plain order is drawn exactly as it always was.
class OrderCardFrame extends StatelessWidget {
  const OrderCardFrame({
    required this.number,
    required this.bench,
    required this.child,
    this.hasErrors = false,
    this.onRemove,
    super.key,
  });

  /// From one, as the clerk counts — «الطلبية 1».
  final int number;

  final Bench? bench;
  final Widget child;

  /// Whether the last save was refused for anything on this card. The card is outlined in red.
  final bool hasErrors;

  /// Offered on an empty card only: one with lines empties itself by moving them.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final label = switch (bench) {
      Bench.ours => 'إنتاج لدينا',
      Bench.outside => 'مورد خارجي',
      null => 'فارغة',
    };

    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: hasErrors ? scheme.error : scheme.outlineVariant,
          width: hasErrors ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'الطلبية $number',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (onRemove case final remove?)
                IconButton(
                  onPressed: remove,
                  icon: Icon(AppIcons.close, size: 20.sp),
                  color: scheme.onSurfaceVariant,
                  tooltip: 'إزالة الطلبية',
                ),
            ],
          ),
          SizedBox(height: 8.h),
          child,
        ],
      ),
    );
  }
}

/// Asks which bundle the orders go into. Pops with the [BundleChoice], or null when dismissed.
///
/// [offersNone] is false once the screen holds two orders: they are saved as a bundle whatever
/// the field says, so «بدون مجموعة» would be a choice the save then ignores.
Future<BundleChoice?> showBundleChoiceSheet({
  required BuildContext context,
  required bool offersNone,
  required Future<Either<Failure, List<OrderBundle>>> Function() loadBundles,
}) {
  return showModalBottomSheet<BundleChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (_) => _BundleChoiceSheet(offersNone: offersNone, loadBundles: loadBundles),
  );
}

class _BundleChoiceSheet extends StatefulWidget {
  const _BundleChoiceSheet({required this.offersNone, required this.loadBundles});

  final bool offersNone;
  final Future<Either<Failure, List<OrderBundle>>> Function() loadBundles;

  @override
  State<_BundleChoiceSheet> createState() => _BundleChoiceSheetState();
}

class _BundleChoiceSheetState extends State<_BundleChoiceSheet> {
  late final Future<Either<Failure, List<OrderBundle>>> _bundles = widget.loadBundles();

  void _choose(BundleChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('المجموعة', style: context.textTheme.titleMedium),
            SizedBox(height: 8.h),
            if (widget.offersNone)
              ListTile(
                leading: Icon(AppIcons.close, color: scheme.onSurfaceVariant),
                title: const Text('بدون مجموعة'),
                onTap: () => _choose(const BundleChoice.none()),
              ),
            ListTile(
              leading: Icon(AppIcons.add, color: scheme.primary),
              title: const Text('مجموعة جديدة'),
              onTap: () => _choose(const BundleChoice.newBundle()),
            ),
            const Divider(),
            Flexible(
              child: FutureBuilder<Either<Failure, List<OrderBundle>>>(
                future: _bundles,
                builder: (context, snapshot) {
                  final result = snapshot.data;
                  if (result == null) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  return result.fold(
                    (failure) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Center(child: Text(failure.message)),
                    ),
                    _list,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<OrderBundle> bundles) {
    if (bundles.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: Text(
            'لا مجموعات مفتوحة لهذا الزبون',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      children: [
        for (final bundle in bundles)
          ListTile(
            leading: Icon(AppIcons.bundle, color: context.colorScheme.primary),
            title: Text('مجموعة ${bundle.code}'),
            subtitle: Text(ordersCount(bundle.ordersCount)),
            onTap: () => _choose(BundleChoice.existing(bundle)),
          ),
      ],
    );
  }
}
