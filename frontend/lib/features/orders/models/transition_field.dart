import 'package:dayaa/core/print_colors/print_color.dart';
import 'package:dayaa/features/cities/models/city.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transition_field.freezed.dart';
part 'transition_field.g.dart';

/// The kinds of input a status change can ask for.
///
/// **The app draws a widget per kind, so this list is the one thing the two sides must share.**
/// A *field* added to a move on the server needs nothing here — it arrives, and the widget for
/// its kind renders it. A *kind* the server invents does need a release, and until it lands
/// [unknown] is what keeps the rest of the form usable instead of failing to parse the order.
enum TransitionFieldType {
  @JsonValue('text')
  text,

  /// A quantity — kilograms off a scale, pieces off a press. Carries [min] and [max], which are
  /// facts about *this* order rather than rules the app could know.
  @JsonValue('number')
  number,

  /// Versions of the artwork, chosen from the customer's own library — and uploaded into it
  /// first when the file is new. What travels to the server is only ever the design's id.
  @JsonValue('customer_designs')
  customerDesigns,

  /// جملةٌ تُقرأ لا خانةٌ تُملأ — تحذيرٌ بناه الخادم عن أثرٍ لا رجعةَ فيه.
  ///
  /// **لا قيمة له ولا يُرسَل مع الطلب.** وجودُه أن الشاشة تعرض ما سيقع قبل أن يُضغط الزرّ:
  /// إلغاءُ طلبيةٍ طُبعت بضاعتُها يشطبها خسارةً ولا يعيدها إلى الرفّ، وإلغاؤها قبل الطباعة
  /// يعيدها — والفرقُ مالٌ لا يجوز أن يكتشفه أحدٌ بعد الضغط.
  ///
  /// النصُّ كلُّه من الخادم، كما في `stock_effect`: يبلغ كلَّ نسخةٍ مثبَّتة بلا إصدار، ولا
  /// يستطيع أن يفترق عمّا يفعله الزرّ لأن المعاينة والفعل يقرآن المصدر نفسه.
  @JsonValue('notice')
  notice,

  /// «ألوان الطباعة» once more on the way to the press — read, never answered.
  ///
  /// A [notice] with the inks attached in [TransitionField.colors], so the screen draws swatches
  /// and codes rather than a sentence. The server offers it on the move into «قيد الطباعة» only
  /// when the artwork has colors on record: that move is the last moment they can be corrected,
  /// because the order's copy locks with the artwork as it lands. See PRINT-COLORS.md.
  @JsonValue('print_colors')
  printColors,

  /// «ألوان الطباعة» asked on the move into the press, answered as a `List<PrintColor>` that
  /// opens on [TransitionField.colors] (PRINT-COLORS.md §12).
  @JsonValue('print_colors_input')
  printColorsInput,

  /// One of the carriers the business maintains.
  ///
  /// No options arrive with the field: this app already owns that list — it manages it — so the
  /// picker fetches the active companies itself and only the id travels back.
  @JsonValue('shipping_company')
  shippingCompany,

  /// Which store the run's stock comes out of.
  ///
  /// Like the carrier, no options arrive with it — the app manages the list of warehouses, so
  /// the picker fetches them itself and only the id travels back. Asked on the way into
  /// «جاهزة», which is where stock leaves the shelf, and required exactly once: an order whose
  /// stock has already gone is offered the field but not made to answer it again.
  ///
  /// **Which move asks for it is the server's to decide, and this comment is not load-bearing.**
  /// It used to be «قيد الطباعة»; the screen followed the change without a line of Dart, because
  /// it renders `available_transitions[].fields` as sent and holds no map of its own.
  @JsonValue('warehouse')
  warehouse,

  /// How the money taken during the move was handed over.
  ///
  /// **The one kind whose choices arrive with it**, in [TransitionField.options]. The carrier
  /// and warehouse lists are this app's own, so it fetches those itself — but which payment
  /// methods are usable *on this screen* is the server's call, not the business's: «حوالة»
  /// obliges a receipt and a status change uploads no files, so it is not among them. Reading
  /// the app's own `PaymentMethod` here would offer four and be refused on the fourth.
  @JsonValue('payment_method')
  paymentMethod,

  /// A document or a photograph, uploaded with the move.
  ///
  /// **The one kind that changes how the move is sent.** A file cannot travel in a JSON body,
  /// so a transition carrying one goes up as multipart — see `OrderRepositoryImpl.changeStatus`.
  /// What the endpoint will accept arrives with the field in [TransitionField.extensions] and
  /// [TransitionField.maxKilobytes], so a doomed file is refused here rather than after an
  /// upload the person waited through, and this app keeps no copy of `config/media.php`.
  @JsonValue('file')
  file,

  /// The outside vendor who will make a وسيط order.
  ///
  /// **Asked at acceptance, not at intake, and only for one road.** An order the customer app
  /// sent cannot name a vendor — the customer does not know we outsource anything, and it is
  /// not their choice — so `CreateOrder` lets a *request* be incomplete in exactly that one way
  /// and `ChangeOrderStatus` refuses «بانتظار المراجعة» → «جديدة» until somebody names one. See
  /// OUTSOURCED-PRODUCTS.md.
  ///
  /// No options arrive with it: like the carrier and the warehouse, this app manages the vendor
  /// list, so the picker fetches it and only the id travels back.
  @JsonValue('vendor')
  vendor,

  /// الحساب الذي ينزل فيه المال أو يصل إليه — TREASURY-DESIGN §٥/§٦.
  ///
  /// **الحسابات تصل معه** في [TransitionField.options]، لأن أيّ الحسابات يجوز اختيارُها قاعدةُ
  /// الخزينة. **واختياريٌّ دائماً**: فارغاً يختار الخادم حساب صاحب الدفعة أو افتراضي الطريقة،
  /// فـ«تلقائي» هنا جوابٌ حقيقي.
  @JsonValue('treasury_account')
  treasuryAccount,

  /// **A question asked when the button is pressed, not a box on the form.** [confirmWhen]
  /// names another field and a line; when that answer is past the line, the screen asks
  /// [TransitionField.label] — «المبلغ يزيد على المتبقي — تسجيل الزائد للزبون؟» — and sends
  /// `true` on a yes. Never drawn.
  @JsonValue('confirmation')
  confirmation,

  /// Where the order is delivered instead: a delivery city, and its region where the city has
  /// them. Asked on «استلام مكتب» → «إعادة إرسال», for the customer who asks for delivery rather
  /// than coming in. Held as a [DeliveryDestination]; sent as `{city_id, region_id}`.
  @JsonValue('destination')
  destination,

  /// A box the person ticks — «اعتماد التصميم رقم ٣» on the move into «بانتظار التجهيز». Sent as
  /// `true` when ticked and left out when not. When [TransitionField.isRequired], the button stays
  /// grey until it is ticked.
  @JsonValue('checkbox')
  checkbox,

  /// A kind this build has no widget for. Rendered as a note rather than silently skipped: a
  /// field the server thinks is required and the screen never shows is a form that cannot be
  /// submitted with nothing on screen to explain why.
  unknown,
}

/// One thing a move asks the person making it for.
///
/// **Written by the server, on the transition itself.** The screen renders exactly what it was
/// handed — no list of "designing needs artwork" in Dart — which is what makes adding a field to
/// a path a change on one side. See `TransitionFields` on the backend.
@freezed
abstract class TransitionField with _$TransitionField {
  const factory TransitionField({
    /// What the value is sent back as, inside `fields`.
    required String key,

    @JsonKey(unknownEnumValue: TransitionFieldType.unknown)
    required TransitionFieldType type,

    /// The Arabic the server chose. Rendered as-is, like every other label in this app.
    required String label,

    @JsonKey(name: 'required') @Default(false) bool isRequired,

    /// The field takes several values. Only meaningful for kinds that can hold more than one.
    @Default(false) bool multiple,

    /// A text field of several lines rather than one.
    @Default(false) bool multiline,

    /// A sentence under the field, when the server has something to say about it.
    String? hint,

    /// Bounds for [TransitionFieldType.number]. [max] is typically what was ordered of one
    /// line — «الناقص من 30*30» can never exceed it — so it travels with the field.
    num? min,
    num? max,

    /// A [TransitionFieldType.number] that takes whole dinars only — the عربون boxes. The box
    /// offers no decimal point, and the server refuses one all the same.
    @Default(false) bool whole,

    /// The choices, for the one kind that carries its own — see
    /// [TransitionFieldType.paymentMethod]. Empty for every other kind.
    @Default(<TransitionFieldOption>[]) List<TransitionFieldOption> options,

    /// The field-and-answer that makes this one mandatory — the sibling of [requiredWith], for
    /// a rule that turns on a *particular* answer rather than on any answer at all.
    ///
    /// «الواصل» is optional beside a card and obligatory beside a transfer, and which of the two
    /// is decided by a chip on the same screen. Sent down so the day a fourth method starts
    /// obliging one, this app follows with no release.
    @JsonKey(name: 'required_if') TransitionFieldCondition? requiredIf,

    /// What a [TransitionFieldType.file] will accept — the endpoint's own limits, so nothing
    /// here restates `config/media.php`.
    @Default(<String>[]) List<String> extensions,
    @JsonKey(name: 'max_kilobytes') int? maxKilobytes,

    /// The key of the field that makes this one mandatory: empty is fine on its own, and
    /// refused the moment that other field is answered.
    ///
    /// «طريقة الدفع» is meaningless without an amount and obligatory with one, and neither
    /// [isRequired] nor its absence can say that. Sent down so [canSubmit] can hold the same
    /// rule the endpoint enforces rather than this app keeping a second copy of it.
    @JsonKey(name: 'required_with') String? requiredWith,

    /// What the box opens holding — **an answer, not a placeholder.**
    ///
    /// Leaving «نواقص» asks how much of the shortage arrived, and nearly always the answer is
    /// all of it: the server fills that in, and agreeing costs a tap. Null on almost every
    /// field, because a box that suggests a wrong number is worse than an empty one.
    String? value,

    /// What to write on the box when [value] is an id rather than something a person reads.
    ///
    /// «شركة التوصيل» travels as an id, so a form opening on the usual carrier would open on a
    /// number nobody recognises. The name comes down beside it and the button says «النورس»
    /// without this app fetching the list to learn one word. Both halves or neither: an answer
    /// nobody can read is an answer nobody agreed to.
    @JsonKey(name: 'value_label') String? valueLabel,

    /// When a [TransitionFieldType.confirmation] is asked: the answer to `key` went past
    /// `above`. Null on every other kind.
    @JsonKey(name: 'confirm_when') TransitionFieldThreshold? confirmWhen,

    /// The inks a [TransitionFieldType.printColors] reminder shows. Absent — and so empty — on
    /// every other kind.
    @JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)
    @Default(<PrintColor>[])
    List<PrintColor> colors,

    /// The unit the figure is counted in ("kg", "piece"), as the server named it. Null on every
    /// status-change field; set on the line management screen.
    String? unit,

    /// **Shown, never answered.** The box draws [value] read-only and nothing is sent for it —
    /// the server refuses it outright. [lockReason] says why when the lock is a refusal; null
    /// when the box simply follows another one.
    @Default(false) bool locked,
    @JsonKey(name: 'lock_reason') String? lockReason,

    /// The key of the field whose answer this read-only box shows as it changes — the stock
    /// quantity of a line stocked in the unit it is sold in is the quantity itself.
    String? follows,

    /// The key whose change empties this box: its answer belonged to the old value of that one,
    /// so it has to be typed again. The server refuses the old figure beside a moved partner.
    @JsonKey(name: 'reset_with') String? resetWith,
  }) = _TransitionField;

  const TransitionField._();

  /// «الحساب» الذي يرافق دفعةً على النقل — يضيق بما تقبله الطريقة المختارة على النقل نفسه،
  /// ويُمسح حين تتغيّر. أما «استُلم المال في» عند التسوية فبلا طريقة، ويبقى بقائمة الخادم.
  static const paymentAccountKey = 'payment_account_id';

  factory TransitionField.fromJson(Map<String, dynamic> json) =>
      _$TransitionFieldFromJson(json);

  /// Whether this build can put a control on screen for it.
  bool get isRenderable => type != TransitionFieldType.unknown;

  /// Whether it is a question asked at the moment of sending rather than a control — drawn by
  /// nothing, and answered by the screen's own dialog.
  bool get isConfirmation => type == TransitionFieldType.confirmation;

  /// Whether this field has to be answered, given everything else on the form.
  ///
  /// [isRequired] alone is not the whole rule: a field may be optional in itself and obligatory
  /// once its [requiredWith] partner is filled in. Asked of the values rather than of the field
  /// so that clearing the amount releases the method again.
  bool isDemandedBy(Map<String, Object?> values) {
    if (isRequired) return true;

    if (requiredWith case final partner? when _isAnswered(values[partner])) return true;

    if (requiredIf case final condition?) {
      return values[condition.key] == condition.value;
    }

    return false;
  }

  static bool _isAnswered(Object? value) => switch (value) {
    null => false,
    final String text => text.trim().isNotEmpty,
    final Iterable<Object?> many => many.isNotEmpty,
    _ => true,
  };

  /// Why this file cannot be attached, in the words the server would have used — or null.
  ///
  /// **The server's own limits, applied before the upload rather than after it.** Pushing a
  /// doomed file over a Libyan mobile connection to be told it is the wrong kind is a person's
  /// time and data allowance spent to learn something knowable instantly. Nothing is duplicated
  /// to do it: [extensions] and [maxKilobytes] came down with the field.
  String? rejectFile(String filename, int sizeBytes) {
    final dot = filename.lastIndexOf('.');
    final extension = dot == -1 ? '' : filename.substring(dot + 1).toLowerCase();

    if (extensions.isNotEmpty && !extensions.contains(extension)) {
      return '$label يجب أن يكون بصيغة ${extensions.map((e) => e.toUpperCase()).join(' أو ')}';
    }

    if (maxKilobytes case final limit? when sizeBytes > limit * 1024) {
      return 'حجم $label يجب ألا يتجاوز ${limit ~/ 1024} ميجابايت';
    }

    return null;
  }
}

/// The answer to a [TransitionFieldType.destination] field.
///
/// Holds the whole city and region rather than their ids, so the buttons can say what was picked;
/// [toJson] is what crosses the wire.
class DeliveryDestination {
  const DeliveryDestination({required this.city, this.region});

  final City city;
  final Region? region;

  /// Whether the server will take it: a city that needs a region has one.
  bool get isComplete => !city.isRegionRequired || region != null;

  Map<String, Object?> toJson() => {'city_id': city.id, 'region_id': region?.id};
}

/// «هذا الحقل مطلوب حين تكون إجابة ذاك كذا» — a rule the server states and this app applies.
@freezed
abstract class TransitionFieldCondition with _$TransitionFieldCondition {
  const factory TransitionFieldCondition({
    required String key,
    required String value,
  }) = _TransitionFieldCondition;

  factory TransitionFieldCondition.fromJson(Map<String, dynamic> json) =>
      _$TransitionFieldConditionFromJson(json);
}

/// The line a [TransitionFieldType.confirmation] watches: the answer to [key] past [above].
///
/// [above] is a decimal string, the server's own — compared in fixed point, never as a double.
@freezed
abstract class TransitionFieldThreshold with _$TransitionFieldThreshold {
  const factory TransitionFieldThreshold({
    required String key,
    required String above,
  }) = _TransitionFieldThreshold;

  factory TransitionFieldThreshold.fromJson(Map<String, dynamic> json) =>
      _$TransitionFieldThresholdFromJson(json);
}

/// One choice on a field that carries its own list.
///
/// Both halves come from the server: [value] is what crosses the wire and [label] is the Arabic
/// drawn on the chip. The app translates neither — the same rule every other label on this
/// screen follows.
@freezed
abstract class TransitionFieldOption with _$TransitionFieldOption {
  const factory TransitionFieldOption({
    required String value,
    required String label,
  }) = _TransitionFieldOption;

  factory TransitionFieldOption.fromJson(Map<String, dynamic> json) =>
      _$TransitionFieldOptionFromJson(json);
}
