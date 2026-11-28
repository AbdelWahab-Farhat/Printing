import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/core/print_colors/print_colors_sheet.dart';
import 'package:dayaa/core/print_colors/print_colors_view.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/attachment_sheet.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/customers/presentation/widgets/design_thumbnail.dart';
import 'package:dayaa/features/orders/models/transition_field.dart';
import 'package:dayaa/features/orders/presentation/widgets/design_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/destination_picker_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/shipping_company_picker_sheet.dart';
import 'package:dayaa/features/shipping_companies/models/shipping_company.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_picker.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/widgets/vendor_picker_sheet.dart';
import 'package:dayaa/features/warehouses/models/warehouse.dart';
import 'package:dayaa/features/warehouses/presentation/widgets/warehouse_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One field of a move, drawn from the description the server sent with it.
///
/// **A widget per kind, and nothing per field.** Adding «رقم التتبع» to «جاري التوصيل» is a line
/// on the backend: it arrives as a `text` field and lands here already knowing its own label,
/// whether it is required and what to say underneath. Only a *kind* nobody has drawn yet needs
/// a change in this file — and until it lands, [_Unsupported] says so out loud rather than
/// leaving a gap the user cannot fill.
class TransitionFieldInput extends StatelessWidget {
  const TransitionFieldInput({
    required this.field,
    required this.value,
    required this.customerId,
    required this.onChanged,
    this.paymentMethod,
    this.orderId,
    this.errorText,
    this.marksOptional = true,
    super.key,
  });

  /// Whether a field that is not required says "(optional)" after its label. True on a status
  /// change, where most boxes may be left empty; false on a form of figures that already hold a
  /// value and are only sent when changed, where every box would otherwise say it.
  final bool marksOptional;

  /// الطلبية التي تُنقل — بها يسمّي «تلقائي» خزنةَ مكتب الاستلام (§١٩).
  final int? orderId;

  final TransitionField field;

  /// الطريقة المختارة على النقل نفسه، لـ[TransitionField.paymentAccountKey]. فارغةٌ حتى تُختار.
  final String? paymentMethod;

  /// رفضُ الخادم لهذا الحقل (`fields.<key>`)، يُرسم تحت مربّعه حين يكون له مربّع.
  final String? errorText;

  /// Whatever this kind of field holds — a `String`, a `List<CustomerDesign>`, or null.
  final Object? value;

  /// Whose library the artwork is picked from. Only the design kinds use it.
  final int customerId;

  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    // **Locked is a state of any field, not a kind.** The server says the box is shown and not
    // answered — a figure that follows another box, or one a rule has shut — and it is drawn
    // read-only with the reason the server gave. Nothing here decides which.
    if (field.locked && field.type == TransitionFieldType.number) {
      return _Locked(field: field, value: value is String ? value! as String : field.value);
    }

    return switch (field.type) {
      TransitionFieldType.text => _Text(
        field: field,
        value: value is String ? value! as String : '',
        errorText: errorText,
        onChanged: onChanged,
      ),
      TransitionFieldType.notice => _Notice(field: field),
      TransitionFieldType.printColors => _PrintColorsReminder(field: field),
      TransitionFieldType.printColorsInput => _PrintColorsAnswer(
        field: field,
        colors: value is List<PrintColor> ? value! as List<PrintColor> : const [],
        errorText: errorText,
        onChanged: onChanged,
      ),
      TransitionFieldType.number => _Number(
        field: field,
        value: value is String ? value! as String : '',
        errorText: errorText,
        marksOptional: marksOptional,
        onChanged: onChanged,
      ),
      TransitionFieldType.customerDesigns => _Designs(
        field: field,
        customerId: customerId,
        chosen: value is List<CustomerDesign> ? value! as List<CustomerDesign> : const [],
        onChanged: onChanged,
      ),
      TransitionFieldType.shippingCompany => _Carrier(
        field: field,
        chosen: value is ShippingCompany ? value! as ShippingCompany : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.vendor => _Vendor(
        field: field,
        chosen: value is Vendor ? value! as Vendor : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.file => _File(
        field: field,
        picked: value is PickedFile ? value! as PickedFile : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.paymentMethod => _Method(
        field: field,
        chosen: value is String ? value! as String : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.warehouse => _Store(
        field: field,
        chosen: value is Warehouse ? value! as Warehouse : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.treasuryAccount when field.key == TransitionField.paymentAccountKey =>
        _PaymentAccount(
          field: field,
          method: paymentMethod,
          orderId: orderId,
          chosen: value is String ? value! as String : null,
          errorText: errorText,
          onChanged: onChanged,
        ),
      TransitionFieldType.treasuryAccount => _Account(
        field: field,
        chosen: value is String ? value! as String : null,
        errorText: errorText,
        onChanged: onChanged,
      ),
      TransitionFieldType.destination => _Destination(
        field: field,
        chosen: value is DeliveryDestination ? value! as DeliveryDestination : null,
        onChanged: onChanged,
      ),
      TransitionFieldType.checkbox => _Checkbox(
        field: field,
        ticked: value == true,
        errorText: errorText,
        onChanged: onChanged,
      ),
      // Asked by the screen when the button is pressed, never drawn as a control.
      TransitionFieldType.confirmation => const SizedBox.shrink(),
      TransitionFieldType.unknown => _Unsupported(field: field),
    };
  }
}

/// أين ينزل المال — «استُلم المال في» عند التسوية، والحسابات تصل مع الحقل من الخادم.
///
/// **`AppDropdown` وأولُ صفوفه «تلقائي»**، وهو جوابٌ حقيقي لا فراغ: متروكاً يضع الخادم المال في
/// حساب صاحبه أو افتراضي الطريقة (TREASURY-DESIGN §٥). وما يصل مع الحقل من بيان — «في العهدة:
/// 100 (النورس)» — يُرسم تحته كما أرسله الخادم، ورفضُه تحته أيضاً.
class _Account extends StatelessWidget {
  const _Account({
    required this.field,
    required this.chosen,
    required this.errorText,
    required this.onChanged,
  });

  final TransitionField field;
  final String? chosen;
  final String? errorText;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    // Required only when there is nothing to decide by — «حسابك (مصرف)» for a settler holding
    // two banks (TREASURY-DESIGN §٢٢) — so no «تلقائي» to fall back on.
    final required = field.isRequired;

    return AppDropdown<TransitionFieldOption>(
      value: field.options.where((option) => option.value == chosen).firstOrNull,
      items: field.options,
      labelOf: (option) => option.label,
      label: required ? field.label : '${field.label} (اختياري)',
      prefixIcon: AppIcons.treasury,
      placeholder: required ? null : 'تلقائي',
      helperText: field.hint,
      errorText: errorText,
      onChanged: (option) => onChanged(option?.value),
    );
  }
}

/// «الحساب» بجانب دفعةٍ على النقل — الحسابات التي تقبلها الطريقة المختارة وحدها، تُسأل من
/// الخادم كما في شاشة المدفوعات، و«تلقائي» يسمّي أين سينزل المال.
///
/// **قبل اختيار الطريقة لا شيء يُضيَّق به**، فلا يُعرض إلا «تلقائي» — معطّلاً، بلا سطرٍ يشرح.
/// والـ Cubit يمسح الاختيار حين تتغيّر الطريقة، فلا يسافر حسابٌ قديم مع طريقةٍ جديدة.
class _PaymentAccount extends StatelessWidget {
  const _PaymentAccount({
    required this.field,
    required this.method,
    required this.orderId,
    required this.chosen,
    required this.errorText,
    required this.onChanged,
  });

  final TransitionField field;
  final String? method;
  final int? orderId;
  final String? chosen;
  final String? errorText;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final method = this.method;
    final label = '${field.label} (اختياري)';

    if (method == null) {
      return AppDropdown<TransitionFieldOption>(
        items: const [],
        labelOf: (option) => option.label,
        label: label,
        prefixIcon: AppIcons.treasury,
        placeholder: 'تلقائي',
        enabled: false,
        errorText: errorText,
        onChanged: (_) {},
      );
    }

    return TreasuryAccountPicker(
      method: method,
      orderId: orderId,
      label: label,
      value: int.tryParse(chosen ?? ''),
      errorText: errorText,
      onChanged: (id) => onChanged(id?.toString()),
    );
  }
}

/// A document or a photograph the move carries — «الواصل», today.
///
/// **The same three sources a design arrives through**, and for the same reason the payments
/// screen offers them: the receipt that actually turns up is a banking-app screenshot or a
/// photograph sent over WhatsApp, which on iOS lands in the photo library — a place the Files
/// app cannot see at all.
///
/// **Nothing here knows what a receipt is.** The label, the sentence under it, what may be
/// attached and how big it may be all arrive with the field, so a second file field on some
/// other move needs no Dart.
class _File extends StatelessWidget {
  const _File({required this.field, required this.picked, required this.onChanged});

  final TransitionField field;
  final PickedFile? picked;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final source = await showAttachmentSheet(context: context, title: 'إرفاق ${field.label}');

    if (source == null || !context.mounted) return;

    final files = await sl<AttachmentPicker>().pick(source);

    if (!context.mounted || files.isEmpty) return;

    final file = files.first;

    // The picker's own filters are a courtesy and this is money: a file the endpoint would
    // refuse is refused here, in its words, rather than after an upload somebody waited through.
    final refusal = field.rejectFile(file.name, file.sizeBytes);

    if (refusal != null) {
      context.showError(refusal);

      return;
    }

    onChanged(file);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final file = picked;

    // Which glyph sits beside the name: the photo one for a picked image, the PDF one for a
    // document or for the empty slot. The name is only the client's claim — but so is the file
    // itself at this point, and the server sniffs the bytes either way.
    final isImage = file != null && !file.name.toLowerCase().endsWith('.pdf');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? field.label : '${field.label} (اختياري)',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        if (file != null) ...[
          Row(
            children: [
              Icon(
                isImage ? AppIcons.photos : AppIcons.pdf,
                size: 18.sp,
                color: scheme.onSurfaceVariant,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: Icon(AppIcons.close, size: 18.sp),
                tooltip: 'إزالة ${field.label}',
                onPressed: () => onChanged(null),
              ),
            ],
          ),
          SizedBox(height: 8.h),
        ],
        AppButton.tonal(
          label: file == null ? 'اختيار ${field.label}' : 'تغيير ${field.label}',
          icon: AppIcons.document,
          onPressed: () => _pick(context),
        ),
      ],
    );
  }
}

/// How the money just taken was handed over.
///
/// **Chips, not a picker sheet.** The carrier and the warehouse are chosen from lists of dozens
/// that this app fetches; the methods are three, they arrive with the field, and three things
/// that fit on one line should cost one tap rather than a sheet, a scroll and a dismissal.
///
/// **Nothing here knows what a payment method is.** The wire value and the Arabic both come from
/// the server — see [TransitionFieldType.paymentMethod] — so the day a fourth is usable at a
/// counter it appears with no release, and the day «حوالة» stops needing a receipt it appears
/// too. What is reported back is [TransitionFieldOption.value], never the label.
class _Method extends StatelessWidget {
  const _Method({required this.field, required this.chosen, required this.onChanged});

  final TransitionField field;
  final String? chosen;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.label,
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final option in field.options)
              ChoiceChip(
                label: Text(option.label),
                selected: option.value == chosen,
                // **Never unselectable.** A method is obligatory the moment an amount is typed,
                // so a tap that cleared the choice would only ever produce a refusal — and the
                // server fills one in already, so there is no empty state to return to.
                onSelected: (_) => onChanged(option.value),
              ),
          ],
        ),
      ],
    );
  }
}

/// Which shelf the run empties.
///
/// Holds the whole warehouse rather than its id for the same reason [_Carrier] holds the whole
/// company: the button has to say the name that was picked, and the cubit turns it into an id on
/// the way out.
///
/// **A dismissal leaves the field as it was**, and on the second pass that is the right answer
/// rather than a gap: a reprint has already taken its stock, so the server offers the picker
/// without requiring it and does nothing with a second reply.
class _Store extends StatelessWidget {
  const _Store({required this.field, required this.chosen, required this.onChanged});

  final TransitionField field;
  final Warehouse? chosen;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showWarehousePicker(context: context);

    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? field.label : '${field.label} (اختياري)',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        AppButton.tonal(
          label: chosen?.name ?? 'اختيار المخزن',
          icon: AppIcons.warehouse,
          onPressed: () => _pick(context),
        ),
      ],
    );
  }
}

/// Who takes the parcel.
///
/// Holds the whole company rather than its id, so the button can say the name that was picked;
/// the cubit turns it into an id on the way out, exactly as it does for the artwork.
class _Carrier extends StatelessWidget {
  const _Carrier({required this.field, required this.chosen, required this.onChanged});

  final TransitionField field;
  final ShippingCompany? chosen;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showShippingCompanyPicker(context: context, selected: chosen);

    // Null is a dismissal and changes nothing — there is no "clear" here, because a parcel
    // that has left has a carrier.
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? field.label : '${field.label} (اختياري)',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        AppButton.tonal(
          label: chosen?.name ?? 'اختيار شركة التوصيل',
          icon: AppIcons.warehouse,
          onPressed: () => _pick(context),
        ),
      ],
    );
  }
}

/// Where an order waiting at the counter is delivered instead: a city, then its region.
///
/// **Delivery cities only.** A branch would turn the move back into a pickup, and the server
/// refuses one; the picker hides them. Picking another city drops the region, because a region
/// belongs to one city.
class _Destination extends StatelessWidget {
  const _Destination({required this.field, required this.chosen, required this.onChanged});

  /// Keys for tests: the two buttons.
  static const Key cityKey = Key('transition-destination-city');
  static const Key regionKey = Key('transition-destination-region');

  final TransitionField field;
  final DeliveryDestination? chosen;
  final ValueChanged<Object?> onChanged;

  Future<void> _pickCity(BuildContext context) async {
    final city = await showCityPicker(
      context: context,
      selectedId: chosen?.city.id,
      deliveryOnly: true,
    );

    if (city == null || city.id == chosen?.city.id) return;

    onChanged(DeliveryDestination(city: city));
  }

  Future<void> _pickRegion(BuildContext context, City city) async {
    final region = await showRegionPicker(
      context: context,
      cityId: city.id,
      selectedId: chosen?.region?.id,
    );

    if (region != null) onChanged(DeliveryDestination(city: city, region: region));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final city = chosen?.city;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.label,
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        AppButton.tonal(
          key: cityKey,
          label: city?.name ?? 'اختيار المدينة',
          icon: AppIcons.city,
          onPressed: () => _pickCity(context),
        ),
        if (city != null) ...[
          SizedBox(height: 8.h),
          AppButton.tonal(
            key: regionKey,
            label:
                chosen?.region?.name ??
                (city.isRegionRequired ? 'اختيار المنطقة' : 'اختيار المنطقة (اختياري)'),
            icon: AppIcons.mapPin,
            onPressed: () => _pickRegion(context, city),
          ),
        ],
      ],
    );
  }
}

/// Who is going to make it, for the one road where it is not us.
///
/// The twin of [_Carrier], and deliberately the same shape: the list is this app's own, so the
/// picker fetches it and only the vendor travels back.
class _Vendor extends StatelessWidget {
  const _Vendor({required this.field, required this.chosen, required this.onChanged});

  final TransitionField field;
  final Vendor? chosen;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showVendorPicker(context: context);

    // Null is a dismissal and changes nothing. There is no "clear": an order being accepted onto
    // the وسيط road has a vendor, and the server refuses the move without one.
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? field.label : '${field.label} (اختياري)',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        AppButton.tonal(
          label: chosen?.name ?? 'اختيار المورد',
          icon: AppIcons.vendors,
          onPressed: () => _pick(context),
        ),
      ],
    );
  }
}

class _Text extends StatefulWidget {
  const _Text({
    required this.field,
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  final TransitionField field;
  final String value;
  final String? errorText;
  final ValueChanged<Object?> onChanged;

  @override
  State<_Text> createState() => _TextState();
}

class _TextState extends State<_Text> {
  // Held here rather than rebuilt from the state on every keystroke: a controller recreated
  // mid-typing puts the caret back at the start, which is the classic way an Arabic form
  // becomes unusable.
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      label: widget.field.isRequired ? widget.field.label : '${widget.field.label} (اختياري)',
      helperText: widget.field.hint,
      errorText: widget.errorText,
      maxLines: widget.field.multiline ? 3 : 1,
      textInputAction: widget.field.multiline
          ? TextInputAction.newline
          : TextInputAction.done,
      onChanged: widget.onChanged,
    );
  }
}

/// A quantity: a weight off a scale, a count off a press.
///
/// Sent as the string that was typed, like every other field — the server parses it, and a
/// half-typed «12.» is not a number this app should be deciding about mid-keystroke.
/// A figure shown and not answered — see [TransitionField.locked].
///
/// Read-only rather than disabled, so it reads as a number on the form and not as a greyed-out
/// control. Follows [value] as it changes: the stock quantity of a line stocked in the unit it is
/// sold in is redrawn as the quantity beside it is typed. The reason under it is the server's;
/// without one, the field's own hint.
class _Locked extends StatefulWidget {
  const _Locked({required this.field, required this.value});

  final TransitionField field;
  final String? value;

  @override
  State<_Locked> createState() => _LockedState();
}

class _LockedState extends State<_Locked> {
  late final TextEditingController _controller = TextEditingController(text: _shown(widget.value));

  static String _shown(String? value) => value == null || value.isEmpty ? '—' : trimDecimals(value);

  @override
  void didUpdateWidget(covariant _Locked oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shown = _shown(widget.value);
    if (_controller.text != shown) _controller.text = shown;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      label: widget.field.label,
      readOnly: true,
      prefixIcon: AppIcons.locked,
      helperText: widget.field.lockReason ?? widget.field.hint,
    );
  }
}

class _Number extends StatefulWidget {
  const _Number({
    required this.field,
    required this.value,
    required this.errorText,
    required this.onChanged,
    this.marksOptional = true,
  });

  final TransitionField field;
  final String value;
  final String? errorText;
  final bool marksOptional;
  final ValueChanged<Object?> onChanged;

  @override
  State<_Number> createState() => _NumberState();
}

class _NumberState extends State<_Number> {
  // «1000», not «1000.000». The server trims what it suggests, and this trims it again for the
  // same reason `digits.dart` gives: a box opening with the padding of a `decimal:3` column is
  // a box asking to be cleared before it can be agreed with. `trimDecimals` and not `grouped`,
  // because a separator here comes back through the Arabic keyboard as a decimal point.
  late final TextEditingController _controller =
      TextEditingController(text: trimDecimals(widget.value));

  /// Follows an answer changed from outside the box — a box the screen emptied because the one
  /// it belongs to moved. What was typed here comes back unchanged and is left alone.
  @override
  void didUpdateWidget(covariant _Number oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _controller.text) {
      _controller.text = trimDecimals(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      label: widget.field.isRequired || !widget.marksOptional
          ? widget.field.label
          : '${widget.field.label} (اختياري)',
      helperText: widget.field.hint,
      errorText: widget.errorText,
      keyboardType: widget.field.whole
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      // Arabic-Indic digits are what the keyboard produces, so they are allowed through and
      // normalised on the way out — the same rule the invoice editor follows.
      //
      // **A whole box can drop the point because it never opens on one**: the server sends it
      // whole. Stripping the point out of a figure already in the box would make 25.50 read 2550.
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          widget.field.whole ? RegExp(r'[0-9٠-٩۰-۹]') : RegExp(r'[0-9٠-٩۰-۹.,]'),
        ),
      ],
      textInputAction: TextInputAction.done,
      onChanged: widget.onChanged,
    );
  }
}

/// The artwork field: what has been chosen, and the one way to change it.
class _Designs extends StatelessWidget {
  const _Designs({
    required this.field,
    required this.customerId,
    required this.chosen,
    required this.onChanged,
  });

  final TransitionField field;
  final int customerId;
  final List<CustomerDesign> chosen;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDesignPicker(
      context: context,
      customerId: customerId,
      selected: chosen,
    );

    // Null is a dismissal and changes nothing. An empty list is an answer: they cleared it.
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? field.label : '${field.label} (اختياري)',
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (field.hint case final hint?) ...[
          SizedBox(height: 4.h),
          Text(
            hint,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        SizedBox(height: 10.h),
        for (final design in chosen)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  // What was picked, shown as itself — the same square the picker offered it in.
                  DesignThumbnail(design: design, size: 40),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      design.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        AppButton.tonal(
          label: chosen.isEmpty ? 'اختيار التصاميم' : 'تعديل الاختيار (${chosen.length})',
          icon: AppIcons.designs,
          onPressed: () => _pick(context),
        ),
      ],
    );
  }
}

/// A kind this build has no control for.
///
/// Said rather than skipped: a required field the screen never showed is a form that cannot be
/// submitted, and «حدّث التطبيق» is an answer somebody can act on.
/// تحذيرٌ يُقرأ ولا يُجاب.
///
/// **لا سطرَ من نصّه مكتوبٌ هنا** — العنوان والأسطر كلُّها تصل من الخادم، على سُنّة
/// `stock_effect_dialog.dart` و`TransitionFields::deductionPreview()`. وهي ليست أناقة: المعاينة
/// والفعل يقرآن `UndeliveredDisposition` نفسه، فلا تستطيع الجملةُ أن تفترق عمّا يفعله الزرّ.
///
/// **واللوحةُ هي الجزءُ العالي الصوت لا العنوان**، تماماً كما في حوار أثر المخزون: القارئ يُسأل
/// عن بضاعةٍ لن تعود، فتسكن الأسطر في `errorContainer` ليقرأها سطراً سطراً قبل أن يوافق.
class _Notice extends StatelessWidget {
  const _Notice({required this.field});

  final TransitionField field;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: scheme.error,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (field.hint case final body? when body.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              body,
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ],
    );
  }
}

/// A box the person ticks — «اعتماد التصميم رقم ٣».
///
/// **Unticked is sent as nothing, not as `false`**, so a required box left alone keeps the button
/// grey and an optional one is simply absent from the request.
class _Checkbox extends StatelessWidget {
  const _Checkbox({
    required this.field,
    required this.ticked,
    required this.onChanged,
    this.errorText,
  });

  final TransitionField field;
  final bool ticked;
  final String? errorText;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final hint = field.hint;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          value: ticked,
          onChanged: (value) => onChanged(value == true ? true : null),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            field.label,
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: hint != null && hint.isNotEmpty
              ? Text(
                  hint,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                )
              : null,
        ),
        if (errorText case final error? when error.isNotEmpty)
          Text(
            error,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
      ],
    );
  }
}

/// «ألوان الطباعة» once more before the press — a box to read, with nothing to fill in.
///
/// Calm rather than [_Notice]'s red: nothing irreversible is about to happen to the colors
/// themselves. The one warning in it is the server's [TransitionField.hint] — match the code, not
/// the screen; and after this move the colors can no longer be changed.
class _PrintColorsReminder extends StatelessWidget {
  const _PrintColorsReminder({required this.field});

  final TransitionField field;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final text = context.textTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.printColors, size: 18.r, color: scheme.primary),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  field.label,
                  style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          PrintColorsView(colors: field.colors),
          if (field.hint case final hint? when hint.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(hint, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

/// «ألوان الطباعة» answered on the move into the press (PRINT-COLORS.md §12): asked here because
/// the move is refused without them, so the person at the press sets them without leaving the
/// screen. The same sheet as everywhere else — basic inks, «عدد الألوان», every slot filled.
/// Outlined in red while a required answer is missing or incomplete.
class _PrintColorsAnswer extends StatelessWidget {
  const _PrintColorsAnswer({
    required this.field,
    required this.colors,
    required this.errorText,
    required this.onChanged,
  });

  final TransitionField field;
  final List<PrintColor> colors;
  final String? errorText;
  final ValueChanged<Object?> onChanged;

  Future<void> _edit(BuildContext context) async {
    final edited = await showPrintColorsSheet(
      context: context,
      initial: colors.isNotEmpty ? colors : field.colors,
      required: field.isRequired,
      confirmLabel: 'اعتماد الألوان',
    );

    if (edited != null) onChanged(edited.isEmpty ? null : edited);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final text = context.textTheme;
    final complete = PrintColor.listIsComplete(colors);
    final missing = field.isRequired && !complete;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: missing ? scheme.error : scheme.outlineVariant,
          width: missing ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.printColors, size: 18.r, color: scheme.primary),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  field.isRequired ? field.label : '${field.label} (إن لم تكن على التصميم)',
                  style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (colors.isNotEmpty) ...[
            SizedBox(height: 10.h),
            PrintColorsView(colors: colors),
          ],
          if (field.hint case final hint? when hint.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(hint, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
          if (missing) ...[
            SizedBox(height: 8.h),
            Text(
              colors.isEmpty
                  ? 'مطلوب: لا تنتقل الطلبية إلى «قيد الطباعة» دون ألوانها'
                  : 'مطلوب: لونٌ بلا عيّنة — اختر لون كل خانة',
              style: text.bodySmall?.copyWith(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          if (errorText case final error?) ...[
            SizedBox(height: 6.h),
            Text(error, style: text.bodySmall?.copyWith(color: scheme.error)),
          ],
          SizedBox(height: 10.h),
          AppButton.tonal(
            label: colors.isEmpty ? 'تحديد ألوان الطباعة' : 'تعديل الألوان',
            icon: AppIcons.printColors,
            onPressed: () => _edit(context),
          ),
        ],
      ),
    );
  }
}

class _Unsupported extends StatelessWidget {
  const _Unsupported({required this.field});

  final TransitionField field;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        '«${field.label}» يحتاج نسخة أحدث من التطبيق',
        style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}
