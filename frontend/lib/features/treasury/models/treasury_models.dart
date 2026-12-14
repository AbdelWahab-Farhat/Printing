/// الحسابات والكاش — ما ترسله نقاط الخزينة. TREASURY-DESIGN §٤، §٩.
///
/// **أصنافٌ عادية لا Freezed**، على نسق `ShortageCounts`: كلُّها للقراءة، و`fromJson` مكتوبٌ
/// باليد أقصر من التعليقات التوضيحية — فلا يحتاج الجزء كلُّه إلى توليد. وما يُرقَّع منها بعد
/// كتابةٍ نجحت له `copyWith` صغيرة بقدر الحاجة.
///
/// **المال نصٌّ من السلك إلى الشاشة**، كما في التطبيق كله: «1250.00» هو ما قاله الخادم، والمرور
/// بـ`double` تقريبٌ لم يطلبه أحد.
library;

String _string(Object? value, [String fallback = '']) => value?.toString() ?? fallback;

String? _stringOrNull(Object? value) => value?.toString();

int? _intOrNull(Object? value) => (value as num?)?.toInt();

DateTime? _dateOrNull(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

Map<String, dynamic>? _mapOrNull(Object? value) => value is Map<String, dynamic> ? value : null;

List<Map<String, dynamic>> _maps(Object? value) =>
    value is List ? value.whereType<Map<String, dynamic>>().toList(growable: false) : const [];

/// نوعُ المكان الذي فيه المال. [unknown] يُبقي نوعاً لم يسمع به هذا الإصدار مقروءاً بدل أن
/// يُسقط القائمة كلها.
///
/// [payable] is not a place money is: it is a receivable («ذمة مالية»), what a party and the
/// company owe each other. Above zero they owe us («لنا»), below zero we owe them («علينا»).
/// TREASURY-DESIGN §٢٠، §٢٦.
enum AccountKind {
  cash('cash'),
  bank('bank'),
  wallet('wallet'),
  custody('custody'),
  payable('payable'),
  unknown('unknown');

  const AccountKind(this.wire);

  final String wire;

  static AccountKind fromWire(Object? value) =>
      values.firstWhere((kind) => kind.wire == value, orElse: () => AccountKind.unknown);
}

/// The currency an account holds — USD-ACCOUNTS §٣. Every figure on an account is in its
/// currency; the one place two meet is «صرف عملة».
enum Currency {
  lyd('LYD', 'دينار', 'د.ل'),
  usd('USD', 'دولار', r'$');

  const Currency(this.wire, this.label, this.symbol);

  final String wire;
  final String label;
  final String symbol;

  /// An older server sends no currency; everything it knows is dinars.
  static Currency fromWire(Object? value) =>
      values.firstWhere((currency) => currency.wire == value, orElse: () => Currency.lyd);
}

/// من يحمل الحساب باسمه، أو من تسمّيه الحركة.
class TreasuryPerson {
  const TreasuryPerson({required this.id, required this.name, this.employeeCode});

  final int id;
  final String name;
  final String? employeeCode;

  static TreasuryPerson? fromJson(Object? json) {
    final map = _mapOrNull(json);
    if (map == null) return null;

    return TreasuryPerson(
      id: (map['id'] as num).toInt(),
      name: _string(map['name']),
      employeeCode: _stringOrNull(map['employee_code']),
    );
  }
}

/// مكانٌ فيه المال: الكاش الرئيسي، المصرف، مصرف علي، ليبيانا، النورس.
class TreasuryAccount {
  const TreasuryAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.kindLabel,
    required this.isDefault,
    required this.isActive,
    required this.isSystem,
    required this.isSpendable,
    this.holder,
    this.balance,
    this.notes,
    this.settlesIntoId,
    this.settlesIntoName,
    this.isCollected = true,
    this.pickupCityId,
    this.isPayable = false,
    this.isReceivable = false,
    this.sortOrder = 0,
    this.vendorId,
    this.currency = Currency.lyd,
  });

  /// A receivable kept by hand for a party («بريمولا»): the four receivable operations and
  /// «تصحيح حركة مالية» reach it. A vendor's or a system payable is a payable but not this.
  /// TREASURY-DESIGN §٢٦. False from an older server.
  final bool isReceivable;

  /// The hand order inside its kind — «ترتيب الحسابات». The default still comes first.
  final int sortOrder;

  final int id;
  final String name;
  final AccountKind kind;
  final String kindLabel;

  /// What its balance and every line of its ledger are in.
  final Currency currency;

  bool get isDollar => currency == Currency.usd;

  /// «علينا» — الرصيدُ دَينٌ تحت الصفر. TREASURY-DESIGN §٢٠.
  final bool isPayable;

  /// «علينا» لمورد: أوامرُ شرائه ودفعاتُه تحرّكه، ولا شيء باليد.
  final int? vendorId;

  bool get isVendorPayable => vendorId != null;

  /// «علينا» يحرّكه النظام وحده: «مبالغ زائدة للزبائن»، و«أرصدة محافظ الزبائن»، و«أرصدة محافظ
  /// الموظفين». كلُّ عمليةٍ باليد عليها يرفضها الخادم، فلا تُعرض أصلاً. EMPLOYEE-WALLET-DESIGN §٤.
  bool get isSystemPayable => isPayable && isSystem;

  /// ما يقول الحسابُ إنه علينا كما يقوله الناس — «1000.00» لرصيد −1000.00. وتحت الصفر حين
  /// يكون عند الدائن مالٌ للشركة.
  String get owed => negateAmount(balance ?? '0.00');

  /// للعهدة وحدها: أين يذهب مالها عند «تم التسوية» حين لا يختار أحد. فارغٌ = القاعدة المبنيّة:
  /// المصرف للنورس، والخزنة للمندوب.
  final int? settlesIntoId;
  final String? settlesIntoName;

  /// «يُجمَع عند التسوية» — مطفأً يُبقي مالَ الطلبيات حيث نزل ولو كان تجميعُ نوعه مفعّلاً.
  /// TREASURY-DESIGN §١٨.
  final bool isCollected;

  /// للنقد وحده: مكتبُ «استلام مكتب» الذي ينزل كاشُه هنا. TREASURY-DESIGN §١٩.
  final int? pickupCityId;

  /// الحساب الذي تنزل فيه الطريقة حين لا يُختار حساب — واحدٌ لكل نوع.
  final bool isDefault;
  final bool isActive;

  /// حساب النورس: يكتب فيه الـ webhook، ولا يُعطَّل.
  final bool isSystem;

  /// كاذبٌ للعهدة — تمتلئ من الزبائن وتُفرَّغ بالتسوية، فلا تُعرض عليها العمليات اليدوية التي
  /// ستُرفض.
  final bool isSpendable;

  /// «مصرف علي» — باسم من الحساب. فارغٌ لأدراج الشركة نفسها.
  final TreasuryPerson? holder;

  /// ما فيه — مجموعُ حركاته كما جمعها الخادم. فارغٌ حين لم يُطلب.
  final String? balance;
  final String? notes;

  /// تحت الصفر: يُرسم بالأحمر لأنه يجب أن يُرى (TREASURY-DESIGN §١٢). و«علينا» تحت الصفر
  /// بطبيعته؛ الغريبُ فيه أن يصعد فوقه.
  bool get isOverdrawn => isPayable ? owed.startsWith('-') : (balance ?? '').startsWith('-');

  /// نسخةٌ تختلف فيما سُمّي وحده — لترقيع صفٍّ بعد كتابةٍ يعرف التطبيقُ أثرها.
  ///
  /// [clearPickupCity] لأن `null` في [pickupCityId] يعني «اتركه كما هو».
  TreasuryAccount copyWith({
    bool? isDefault,
    bool? isActive,
    bool? isCollected,
    int? pickupCityId,
    bool clearPickupCity = false,
  }) => TreasuryAccount(
    id: id,
    name: name,
    kind: kind,
    kindLabel: kindLabel,
    isDefault: isDefault ?? this.isDefault,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem,
    isSpendable: isSpendable,
    holder: holder,
    balance: balance,
    notes: notes,
    settlesIntoId: settlesIntoId,
    settlesIntoName: settlesIntoName,
    isCollected: isCollected ?? this.isCollected,
    pickupCityId: clearPickupCity ? null : (pickupCityId ?? this.pickupCityId),
    isPayable: isPayable,
    isReceivable: isReceivable,
    sortOrder: sortOrder,
    vendorId: vendorId,
    currency: currency,
  );

  factory TreasuryAccount.fromJson(Map<String, dynamic> json) => TreasuryAccount(
    id: (json['id'] as num).toInt(),
    name: _string(json['name']),
    kind: AccountKind.fromWire(json['kind']),
    kindLabel: _string(json['kind_label']),
    isDefault: json['is_default'] == true,
    isActive: json['is_active'] != false,
    isSystem: json['is_system'] == true,
    isSpendable: json['is_spendable'] != false,
    holder: TreasuryPerson.fromJson(json['holder']),
    balance: _stringOrNull(json['balance']),
    notes: _stringOrNull(json['notes']),
    settlesIntoId: _intOrNull(json['settles_into_account_id']),
    settlesIntoName: _stringOrNull(_mapOrNull(json['settles_into'])?['name']),
    isCollected: json['is_collected'] != false,
    pickupCityId: _intOrNull(json['pickup_city_id']),
    isPayable: json['is_payable'] == true,
    isReceivable: json['is_receivable'] == true,
    sortOrder: _intOrNull(json['sort_order']) ?? 0,
    vendorId: _intOrNull(json['vendor_id']),
    currency: Currency.fromWire(json['currency']),
  );
}

/// «التفاصيل المالية» under the liquidity card — TREASURY-DESIGN §٢٦. Every figure is dinars,
/// dollars counted at «سعر النظام».
///
/// - [liquidity] cash + bank + wallets — custody is not in it.
/// - [owedToUs] and [weOwe] are added per receivable, never netted.
/// - [net] liquidity + custody + owed to us − we owe. Not profit, and not what the shop is worth.
class TreasurySummary {
  const TreasurySummary({
    required this.liquidity,
    required this.custody,
    required this.owedToUs,
    required this.weOwe,
    required this.net,
  });

  final String liquidity;
  final String custody;
  final String owedToUs;
  final String weOwe;
  final String net;

  /// Null from an older server, which the page then reads as its plain total.
  static TreasurySummary? fromJson(Object? json) {
    final map = _mapOrNull(json);
    if (map == null) return null;

    return TreasurySummary(
      liquidity: _string(map['liquidity'], '0.00'),
      custody: _string(map['custody'], '0.00'),
      owedToUs: _string(map['owed_to_us'], '0.00'),
      weOwe: _string(map['we_owe'], '0.00'),
      net: _string(map['net'], '0.00'),
    );
  }
}

/// يضع [saved] مكان نسخته في [accounts] — وإن صار افتراضياً لنوعه نزع اللقبَ عن الباقين، لأن
/// للنوع افتراضياً واحداً والخادمُ نزعه في المعاملة نفسها (`MakeSoleDefault`).
List<TreasuryAccount> withSavedAccount(List<TreasuryAccount> accounts, TreasuryAccount saved) => [
  for (final account in accounts)
    if (account.id == saved.id)
      saved
    else if (saved.isDefault && account.kind == saved.kind && account.isDefault)
      account.copyWith(isDefault: false)
    else
      account,
];

/// «-1000.00» ⇄ «1000.00» على النصّ نفسه — المالُ لا يمرّ هنا بـ double.
String negateAmount(String amount) {
  if (amount.startsWith('-')) return amount.substring(1);
  if (RegExp(r'^0*(\.0*)?$').hasMatch(amount)) return amount;
  return '-$amount';
}

/// مكتبٌ يستلم منه الزبائن، والخزنة التي ينزل فيها كاشُه — فارغةٌ للقواعد العادية.
/// TREASURY-DESIGN §١٩.
class PickupOffice {
  const PickupOffice({required this.cityId, required this.name, this.accountId, this.accountName});

  final int cityId;
  final String name;
  final int? accountId;
  final String? accountName;

  /// المكتب نفسه بخزنةٍ أخرى — أو بلا خزنة حين يكون [account] فارغاً.
  PickupOffice servedBy(TreasuryAccount? account) =>
      PickupOffice(cityId: cityId, name: name, accountId: account?.id, accountName: account?.name);

  factory PickupOffice.fromJson(Map<String, dynamic> json) => PickupOffice(
    cityId: (json['city_id'] as num).toInt(),
    name: _string(json['name']),
    accountId: _intOrNull(json['account_id']),
    accountName: _stringOrNull(json['account_name']),
  );
}

/// «التجميع عند التسوية» لنوعٍ واحد: مفعّلٌ أم لا، والحساب الذي يُجمع فيه — فارغٌ لافتراضي
/// النوع. TREASURY-DESIGN §١٨.
class CollectionSetting {
  const CollectionSetting({required this.on, this.intoId});

  final bool on;
  final int? intoId;
}

/// «إعدادات المالية» — مفاتيح المالك على قواعد الخزينة. TREASURY-DESIGN §١٦.
class TreasurySettings {
  const TreasurySettings({
    required this.ownAccountFirst,
    required this.blockOverdraft,
    required this.withdrawalNeedsReason,
    required this.askCarrierFee,
    this.lockedUntil,
    this.collections = const {},
    this.settleIntoSettler = false,
    this.pickSettlementAccounts = false,
    this.pickupOffices = const [],
    this.onlineFeePayer,
    this.usdRate,
    this.autoSalaries,
    this.autoSalariesFrom,
  });

  /// «إضافة الرواتب تلقائياً» — EMPLOYEE-WALLET-DESIGN §١٤. Null from an older server, which
  /// hides the section.
  final bool? autoSalaries;

  /// `2026-12-01` — the first 1st the run posts on, set by the server when the switch goes on.
  /// Null while it is off.
  final String? autoSalariesFrom;

  /// «سعر النظام» — dinars per dollar, what a dollar is worth in the totals. Null until the
  /// owner writes one (USD-ACCOUNTS §٣).
  final String? usdRate;

  /// الدفعة تنزل في حساب من يسجّلها قبل افتراضي الطريقة.
  final bool ownAccountFirst;

  /// السحب والمصروف والتحويل ودفعة المورد تُرفض فوق الرصيد.
  final bool blockOverdraft;
  final bool withdrawalNeedsReason;

  /// خانة «احتفظ به الناقل» تُعرض على شاشة التسوية.
  final bool askCarrierFee;

  /// `2026-09-30` — لا شيء يدويّ بتاريخه أو قبله. فارغٌ: لا شيء مقفل.
  final String? lockedUntil;

  /// «التجميع عند التسوية» للنقد والمصارف وليبيانا. النوع الغائب منها مطفأ.
  final Map<AccountKind, CollectionSetting> collections;

  /// «التسوية إلى حساب المسوّي» — كل نوعٍ من مال الطلبية إلى حساب من يسوّي من النوع نفسه، قبل
  /// التجميع. غائبٌ عند خادمٍ أقدم = مطفأ. §٢٢.
  final bool settleIntoSettler;

  /// «اختيار حساب كل نوع عند التسوية» — شاشة التسوية تسأل حساباً لكل نوعٍ من مال الطلبية، من
  /// حسابات النوع وحده، ويغلب ما سواه. غائبٌ عند خادمٍ أقدم = مطفأ. §٢٤.
  final bool pickSettlementAccounts;

  /// «كاش كل مكتب استلام» — كل مكتب، وكاشه إن رُبط.
  final List<PickupOffice> pickupOffices;

  /// «عمولة الدفع الإلكتروني على» — `customer` أو `shop`. CUSTOMER-WALLET §٥. غائبٌ عند خادمٍ
  /// أقدم، فلا يُرسم القسم.
  final String? onlineFeePayer;

  CollectionSetting collectionOf(AccountKind kind) =>
      collections[kind] ?? const CollectionSetting(on: false);

  /// الإعدادات نفسها بمكاتب أخرى — حين يُعرف أثرُ ربط خزنةٍ دون إعادة القراءة.
  TreasurySettings withPickupOffices(List<PickupOffice> offices) => TreasurySettings(
    ownAccountFirst: ownAccountFirst,
    blockOverdraft: blockOverdraft,
    withdrawalNeedsReason: withdrawalNeedsReason,
    askCarrierFee: askCarrierFee,
    lockedUntil: lockedUntil,
    collections: collections,
    settleIntoSettler: settleIntoSettler,
    pickSettlementAccounts: pickSettlementAccounts,
    pickupOffices: offices,
    onlineFeePayer: onlineFeePayer,
    usdRate: usdRate,
    autoSalaries: autoSalaries,
    autoSalariesFrom: autoSalariesFrom,
  );

  factory TreasurySettings.fromJson(Map<String, dynamic> json) => TreasurySettings(
    ownAccountFirst: json['own_account_first'] != false,
    blockOverdraft: json['block_overdraft'] != false,
    withdrawalNeedsReason: json['withdrawal_needs_reason'] != false,
    askCarrierFee: json['ask_carrier_fee'] != false,
    lockedUntil: _stringOrNull(json['locked_until']),
    collections: {
      for (final kind in const [AccountKind.cash, AccountKind.bank, AccountKind.wallet])
        kind: CollectionSetting(
          on: json['collect_${kind.wire}'] == true,
          intoId: _intOrNull(json['collect_${kind.wire}_into_id']),
        ),
    },
    settleIntoSettler: json['settle_into_settler'] == true,
    pickSettlementAccounts: json['pick_settlement_accounts'] == true,
    pickupOffices: [
      for (final office in _maps(json['pickup_offices'])) PickupOffice.fromJson(office),
    ],
    onlineFeePayer: _stringOrNull(json['online_fee_payer']),
    usdRate: _stringOrNull(json['usd_rate']),
    autoSalaries: json.containsKey('auto_salaries') ? json['auto_salaries'] == true : null,
    autoSalariesFrom: _stringOrNull(json['auto_salaries_from']),
  );
}

/// كل حسابٍ يقرؤه هذا الشخص، وما فيها مجتمعة.
class TreasuryAccounts {
  const TreasuryAccounts({
    required this.accounts,
    required this.total,
    required this.canViewAll,
    this.payablesTotal = '0.00',
    this.dollars = const DollarHoldings(),
    this.owedDollars = const DollarHoldings(),
    this.summary,
  });

  final List<TreasuryAccount> accounts;

  /// Liquidity, custody, owed to us, we owe and the net — null from an older server.
  final TreasurySummary? summary;

  /// What the dollar accounts hold, beside [total] — USD-ACCOUNTS §٣.
  final DollarHoldings dollars;

  /// What the vendors' dollar «علينا» owe, beside [payablesTotal] — USD-ACCOUNTS §٤.
  final DollarHoldings owedDollars;

  /// مجموع الخادم نفسه للحسابات المفعّلة — ولمن يحمل حساباً، ماله هو وحده. مالٌ فقط: ما علينا
  /// في [payablesTotal].
  final String total;

  /// «علينا» — ما على الحسابات المفعّلة من دَينٍ معاً، رقماً موجباً.
  final String payablesTotal;

  /// كاذبٌ لمن يقرأ الحسابات التي باسمه وحدها.
  final bool canViewAll;

  TreasuryAccounts withAccounts(List<TreasuryAccount> accounts) => TreasuryAccounts(
    accounts: accounts,
    total: total,
    payablesTotal: payablesTotal,
    canViewAll: canViewAll,
    dollars: dollars,
    owedDollars: owedDollars,
    summary: summary,
  );

  factory TreasuryAccounts.fromJson(Map<String, dynamic> json) => TreasuryAccounts(
    accounts: [for (final account in _maps(json['accounts'])) TreasuryAccount.fromJson(account)],
    total: _string(json['total'], '0.00'),
    payablesTotal: _string(json['payables_total'], '0.00'),
    canViewAll: json['can_view_all'] == true,
    dollars: DollarHoldings.fromJson(json, held: 'usd_total', inLyd: 'usd_total_in_lyd'),
    owedDollars: DollarHoldings.fromJson(
      json,
      held: 'usd_payables_total',
      inLyd: 'usd_payables_total_in_lyd',
    ),
    summary: TreasurySummary.fromJson(json['summary']),
  );
}

/// Dollars beside a dinar total, and what they are worth in it at «سعر النظام» — USD-ACCOUNTS §٣.
///
/// **[inLyd] is already inside the dinar total** when there is a rate. With none, the dollars
/// cannot be valued, so the total leaves them out and the screen says so.
class DollarHoldings {
  const DollarHoldings({this.held = '0.00', this.rate, this.inLyd});

  final String held;

  /// Dinars per dollar, null until the owner writes one.
  final String? rate;
  final String? inLyd;

  /// Whether there is anything to say: an older server, or no dollar money, says nothing.
  bool get isEmpty => RegExp(r'^-?0*(\.0*)?$').hasMatch(held);

  factory DollarHoldings.fromJson(
    Map<String, dynamic> json, {
    required String held,
    required String inLyd,
  }) => DollarHoldings(
    held: _string(json[held], '0.00'),
    rate: _stringOrNull(json['usd_rate']),
    inLyd: _stringOrNull(json[inLyd]),
  );
}

/// رأس صفحة الحساب: الحساب ورصيده.
///
/// **بلا مجاميع بالنوع** — طلب المستخدم (2026-10-01): «داخل خارج هذي كلها ماليهاش فائدة»، فحلّ
/// محلَّها فلترُ [MovementFilter] والبحثُ برقم الطلبية.
class TreasuryAccountDetail {
  const TreasuryAccountDetail({required this.account});

  final TreasuryAccount account;

  /// الرأسُ نفسه بحسابٍ عُدّل — تعديلُ الحساب لا يحرّك مالاً، فيُرقَّع ولا يُعاد طلبه.
  TreasuryAccountDetail withAccount(TreasuryAccount account) =>
      TreasuryAccountDetail(account: account);

  factory TreasuryAccountDetail.fromJson(Map<String, dynamic> json) => TreasuryAccountDetail(
    account: TreasuryAccount.fromJson(json['account'] as Map<String, dynamic>),
  );
}

/// ما يُقصر عليه سجلّ الحساب. «الطلبيات» كلّ مالٍ تملكه طلبية (دفعاتها وردودها وتسوياتها)،
/// و«المصاريف» المصروفات.
enum MovementFilter {
  all('الكل'),
  orders('الطلبيات'),
  expenses('المصاريف');

  const MovementFilter(this.label);

  final String label;

  /// ما يُرسل مع صفحة السجلّ ليقصرها الخادم، فالرصيد بعد كلّ حركة يبقى محسوباً على الحساب كلّه.
  Map<String, Object> get query => switch (this) {
    all => const {},
    orders => const {'has_order': 1},
    expenses => const {'kind': 'expense'},
  };
}

/// الفترة التي يُقصر عليها تبويب «المصاريف». «من – إلى» يحمل تاريخيه في الـCubit.
enum ExpensePeriod {
  thisMonth('هذا الشهر'),
  lastMonth('الشهر الماضي'),
  all('الكل'),
  custom('من – إلى');

  const ExpensePeriod(this.label);

  final String label;

  /// أول يومٍ وآخره، أو `null` لـ«الكل». [now] يُمرَّر ليُختبر الشهر بلا ساعة حقيقية؛ و«من – إلى»
  /// لا يعرف تاريخيه هنا فيجيب `null` — يملؤه الـCubit.
  ({DateTime from, DateTime to})? rangeAt(DateTime now) => switch (this) {
    thisMonth => (from: DateTime(now.year, now.month), to: DateTime(now.year, now.month + 1, 0)),
    lastMonth => (from: DateTime(now.year, now.month - 1), to: DateTime(now.year, now.month, 0)),
    all || custom => null,
  };
}

/// سطرٌ واحد من سجلّ الحساب.
class TreasuryMovement {
  const TreasuryMovement({
    required this.id,
    required this.kind,
    required this.kindLabel,
    required this.isIn,
    required this.signedAmount,
    required this.isReversal,
    this.isReversible = false,
    this.isReversed = false,
    this.reversesMovementId,
    this.balanceAfter,
    this.occurredAt,
    this.orderId,
    this.operationId,
    this.counterpartName,
    this.accountName,
    this.categoryName,
    this.employeeName,
    this.recorderName,
    this.notes,
    this.paymentReview,
    this.accountCurrency,
    this.dinarAmount,
    this.balanceBefore,
    this.correctsMovementId,
    this.isCorrected = false,
    this.correctsLine,
    this.correctedIntoParty,
  });

  /// What the account stood at before this line — printed beside [balanceAfter] (§٢٦).
  final String? balanceBefore;

  /// «تصحيح حركة مالية»: the line whose money this moved to a party.
  final int? correctsMovementId;

  /// The line [correctsMovementId] names — its date, amount and account — so the statement can
  /// say which movement this correction fixed (§٢٦).
  final CorrectedLine? correctsLine;

  /// On a corrected line: the party whose receivable its money was moved to.
  final String? correctedIntoParty;

  /// This line's money was moved to a party by a correction that still stands, so it is not
  /// offered for correction again.
  final bool isCorrected;

  /// The currency of the line's account — sent by «المصاريف», which reads every account at once.
  /// Null where the screen knows its account's currency already.
  final Currency? accountCurrency;

  /// An expense out of a dollar account, in dinars at its rate — what «المصاريف» adds
  /// (USD-ACCOUNTS §٨). Null on every other line.
  final String? dinarAmount;

  final int id;
  final String kind;
  final String kindLabel;
  final bool isIn;

  /// «+50.00» / «-300.00» — الإشارة هي المقصود.
  final String signedAmount;

  /// ما بقي في الحساب بعد هذا السطر — يجمعه الخادم على السجل كله، فلا تبدأ صفحةٌ مصفّاة من صفر.
  final String? balanceAfter;
  final DateTime? occurredAt;

  /// «الطلب المرتبط» — يفتح الطلبية حين تكون.
  final int? orderId;

  /// العملية اليدوية التي كتبته.
  final int? operationId;

  /// الطرف الآخر في التحويل والتسوية — «من النورس» / «إلى المصرف».
  final String? counterpartName;

  /// الحساب الذي فيه السطر — يُرسل في «المصاريف» وحدها، فهي تجمع الحسابات كلها. صفحةُ الحساب
  /// تعرف حسابها فلا يُرسل لها.
  final String? accountName;
  final String? categoryName;
  final String? employeeName;

  /// «الموظف الذي نفّذها».
  final String? recorderName;
  final bool isReversal;

  /// **الخادم وحده يقول إن كان يُعكس** (`is_reversible`). غائبٌ عند خادمٍ أقدم = لا عكس، فلا
  /// يُعرض زرٌّ يرفضه الخادم.
  final bool isReversible;

  /// عُكس هذا السطر — يُرسم مشطوباً.
  final bool isReversed;

  /// السطر الذي يعكسه هذا، إن كان عكساً.
  final int? reversesMovementId;
  final String? notes;

  /// «غير مراجَعة / تمت المراجعة» لدفعة الزبون أو ردّه الذي حرّك هذا السطر. يرسله سجلّ الحساب
  /// وحده، و`null` على كل سطرٍ لا دفعةَ وراءه تُراجَع.
  final MovementPaymentReview? paymentReview;

  /// السطر نفسه بعد أن عُكس: مشطوب، ولا يُعكس مرةً ثانية.
  TreasuryMovement markedReversed() => TreasuryMovement(
    id: id,
    kind: kind,
    kindLabel: kindLabel,
    isIn: isIn,
    signedAmount: signedAmount,
    isReversal: isReversal,
    isReversed: true,
    reversesMovementId: reversesMovementId,
    balanceAfter: balanceAfter,
    occurredAt: occurredAt,
    orderId: orderId,
    operationId: operationId,
    counterpartName: counterpartName,
    accountName: accountName,
    categoryName: categoryName,
    employeeName: employeeName,
    recorderName: recorderName,
    notes: notes,
    paymentReview: paymentReview,
    accountCurrency: accountCurrency,
    dinarAmount: dinarAmount,
    balanceBefore: balanceBefore,
    correctsMovementId: correctsMovementId,
    isCorrected: isCorrected,
    correctsLine: correctsLine,
    correctedIntoParty: correctedIntoParty,
  );

  /// The line after a correction moved its money to [partyName]'s receivable.
  TreasuryMovement markedCorrected({String? partyName}) => TreasuryMovement(
    id: id,
    kind: kind,
    kindLabel: kindLabel,
    isIn: isIn,
    signedAmount: signedAmount,
    isReversal: isReversal,
    isReversible: isReversible,
    isReversed: isReversed,
    reversesMovementId: reversesMovementId,
    balanceAfter: balanceAfter,
    occurredAt: occurredAt,
    orderId: orderId,
    operationId: operationId,
    counterpartName: counterpartName,
    accountName: accountName,
    categoryName: categoryName,
    employeeName: employeeName,
    recorderName: recorderName,
    notes: notes,
    paymentReview: paymentReview,
    accountCurrency: accountCurrency,
    dinarAmount: dinarAmount,
    balanceBefore: balanceBefore,
    correctsMovementId: correctsMovementId,
    isCorrected: true,
    correctsLine: correctsLine,
    correctedIntoParty: partyName ?? correctedIntoParty,
  );

  /// Whether money that came in on this line can be moved to a party by «تصحيح حركة مالية»:
  /// an incoming line that still stands and was not corrected already. The server checks again.
  bool get isCorrectable => isIn && !isReversal && !isReversed && !isCorrected;

  factory TreasuryMovement.fromJson(Map<String, dynamic> json) => TreasuryMovement(
    accountCurrency: switch (_mapOrNull(json['account'])?['currency']) {
      final String wire => Currency.fromWire(wire),
      _ => null,
    },
    dinarAmount: _stringOrNull(json['dinar_amount']),
    id: (json['id'] as num).toInt(),
    kind: _string(json['kind']),
    kindLabel: _string(json['kind_label']),
    isIn: json['direction'] == 'in',
    signedAmount: _string(json['signed_amount'], '0.00'),
    balanceAfter: _stringOrNull(json['balance_after']),
    occurredAt: _dateOrNull(json['occurred_at']),
    orderId: _intOrNull(json['order_id']),
    operationId: _intOrNull(json['operation_id']),
    counterpartName: _stringOrNull(_mapOrNull(json['counterpart_account'])?['name']),
    accountName: _stringOrNull(_mapOrNull(json['account'])?['name']),
    categoryName: _stringOrNull(_mapOrNull(json['category'])?['name']),
    employeeName: _stringOrNull(_mapOrNull(json['employee'])?['name']),
    recorderName: _stringOrNull(_mapOrNull(json['recorder'])?['name']),
    isReversal: json['is_reversal'] == true,
    isReversible: json['is_reversible'] == true,
    isReversed: json['is_reversed'] == true,
    reversesMovementId: _intOrNull(json['reverses_movement_id']),
    balanceBefore: _stringOrNull(json['balance_before']),
    correctsMovementId: _intOrNull(json['corrects_movement_id']),
    isCorrected: json['is_corrected'] == true,
    correctsLine: switch (_mapOrNull(json['corrects_movement'])) {
      final line? => CorrectedLine.fromJson(line),
      null => null,
    },
    correctedIntoParty: _stringOrNull(_mapOrNull(json['corrected_by'])?['party_name']),
    notes: _stringOrNull(json['notes']),
    paymentReview: switch (_mapOrNull(json['payment_review'])) {
      final review? => MovementPaymentReview.fromJson(review),
      null => null,
    },
  );
}

/// The line a «تصحيح حركة مالية» moved money off — named on the correction's statement line.
class CorrectedLine {
  const CorrectedLine({required this.id, required this.amount, this.occurredAt, this.accountName});

  final int id;
  final String amount;
  final DateTime? occurredAt;
  final String? accountName;

  factory CorrectedLine.fromJson(Map<String, dynamic> json) => CorrectedLine(
    id: (json['id'] as num).toInt(),
    amount: _string(json['amount'], '0.00'),
    occurredAt: _dateOrNull(json['occurred_at']),
    accountName: _stringOrNull(json['account_name']),
  );
}

/// أين تقف دفعةُ الزبون التي وراء سطرٍ من سجلّ الحساب في المراجعة.
class MovementPaymentReview {
  const MovementPaymentReview({required this.isReviewed, this.reviewerName, this.reviewedAt});

  final bool isReviewed;
  final String? reviewerName;
  final DateTime? reviewedAt;

  factory MovementPaymentReview.fromJson(Map<String, dynamic> json) => MovementPaymentReview(
    isReviewed: json['is_reviewed'] == true,
    reviewerName: _stringOrNull(_mapOrNull(json['reviewer'])?['name']),
    reviewedAt: _dateOrNull(json['reviewed_at']),
  );
}

/// عمليةٌ يدوية، كما يجيب الخادم بعد كتابتها أو عكسها.
class TreasuryOperation {
  const TreasuryOperation({
    required this.id,
    required this.type,
    required this.typeLabel,
    required this.amount,
    required this.isReversible,
    this.counterAmount,
    this.rate,
  });

  final int id;
  final String type;
  final String typeLabel;

  /// In the currency of the account it left.
  final String amount;
  final bool isReversible;

  /// «صرف عملة» alone: what arrived, in the other account's currency, and dinars per dollar.
  final String? counterAmount;
  final String? rate;

  factory TreasuryOperation.fromJson(Map<String, dynamic> json) => TreasuryOperation(
    id: (json['id'] as num).toInt(),
    type: _string(json['type']),
    typeLabel: _string(json['type_label']),
    amount: _string(json['amount'], '0.00'),
    isReversible: json['is_reversible'] == true,
    counterAmount: _stringOrNull(json['counter_amount']),
    rate: _stringOrNull(json['rate']),
  );
}

/// فيمَ صُرف المصروف — إيجار، رواتب، ما احتفظ به النورس.
class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.requiresEmployee,
    required this.isActive,
    required this.isSystem,
    this.code,
    this.isIncome = false,
    this.countsInProfit = true,
    this.canCountInProfit = true,
  });

  final int id;
  final String name;

  /// An income category — what «تسجيل دين لنا» names. Every other category is an expense.
  final bool isIncome;

  /// ما يعرف به الكودُ تصنيفَ النظام، ولو أعاد الناس تسميته. فارغٌ لما أضافوه هم.
  final String? code;

  /// «سلفة موظف» — لا معنى لها بلا الموظف الذي سُلِّمت إليه.
  final bool requiresEmployee;
  final bool isActive;
  final bool isSystem;

  /// A running cost that comes off net profit on the profit report.
  final bool countsInProfit;

  /// False on courier fees and employee advances, where the switch above must stay off: the
  /// first is already in gross profit, the second is a loan.
  final bool canCountInProfit;

  /// «رواتب» — اختيارُها على «مستحق» يقترح راتب الموظف. EMPLOYEE-WALLET-DESIGN §٩ س٣.
  bool get isSalary => code == 'salary';

  /// يصلح لمستحق موظف: ما أضافه الناس، و«رواتب» وحدها من تصنيفات النظام — قاعدة الخادم نفسها.
  bool get fitsEmployeeCredit => !isSystem || isSalary;

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) => ExpenseCategory(
    id: (json['id'] as num).toInt(),
    name: _string(json['name']),
    code: _stringOrNull(json['code']),
    requiresEmployee: json['requires_employee'] == true,
    isActive: json['is_active'] != false,
    isSystem: json['is_system'] == true,
    isIncome: json['kind'] == 'income',
    // Absent from a server that predates net profit, which counted every category alike.
    countsInProfit: json['counts_in_profit'] != false,
    canCountInProfit: json['can_count_in_profit'] != false,
  );
}

/// حسابٌ واحد قد ينزل فيه مال نموذج الدفع.
class AccountOption {
  const AccountOption({
    required this.id,
    required this.name,
    required this.kindLabel,
    required this.isDefault,
    this.isPayable = false,
    this.currency = Currency.lyd,
  });

  final int id;
  final String name;
  final String kindLabel;
  final bool isDefault;

  /// «علينا» — لا درجٌ خرج منه المال، بل دينٌ بقي لصاحبه. يُعرض «علينا لـX» لا «X» وحده.
  final bool isPayable;

  /// What the account holds — a dollar drawer is offered for a dollar purchase order's cost
  /// alone (USD-ACCOUNTS §٧), and the cost is then typed in dollars.
  final Currency currency;

  factory AccountOption.fromJson(Map<String, dynamic> json) => AccountOption(
    id: (json['id'] as num).toInt(),
    name: _string(json['name']),
    kindLabel: _string(json['kind_label']),
    isDefault: json['is_default'] == true,
  );
}

/// الحسابات التي تقبلها الطريقة، والذي سيختاره الخادم لهذا الشخص حين يُترك «تلقائي».
class AccountOptions {
  const AccountOptions({required this.accounts, required this.suggestedId, this.suggestedName});

  final List<AccountOption> accounts;
  final int? suggestedId;

  /// **اسمُ ما سيختاره الخادم كما سمّاه هو** (`suggested_name`) — وقد لا يكون بين [accounts]:
  /// كاشٌ يُكتب باليد وطردُ الطلبية مع النورس في الطريق ينزل في حساب النورس، وليس خياراً.
  final String? suggestedName;

  factory AccountOptions.fromJson(Map<String, dynamic> json) {
    final accounts = [
      for (final account in _maps(json['accounts'])) AccountOption.fromJson(account),
    ];
    final suggestedId = _intOrNull(json['suggested_id']);

    return AccountOptions(
      accounts: accounts,
      suggestedId: suggestedId,
      // خادمٌ أقدم لا يرسل الاسم: يُسمّى من القائمة إن كان فيها.
      suggestedName:
          _stringOrNull(json['suggested_name']) ??
          accounts.where((account) => account.id == suggestedId).firstOrNull?.name,
    );
  }
}

/// مستثمرٌ تحفظ الشركة ماله — رأس مالٍ في المحفظة، وربحٌ لم يُسحب.
class InvestorHolding {
  const InvestorHolding({
    required this.id,
    required this.name,
    required this.capital,
    required this.profit,
  });

  final int id;
  final String name;
  final String capital;
  final String profit;

  factory InvestorHolding.fromJson(Map<String, dynamic> json) => InvestorHolding(
    id: (json['id'] as num).toInt(),
    name: _string(json['name']),
    capital: _string(json['capital'], '0.00'),
    profit: _string(json['profit'], '0.00'),
  );
}

/// «لمن المال» — ما في الأدراج، ناقصاً ما يُحفظ لغيرنا. TREASURY-DESIGN §٩.
class TreasuryOwnership {
  const TreasuryOwnership({
    required this.totalHeld,
    required this.investors,
    required this.investorsTotal,
    required this.fundCash,
    required this.companyOwn,
    this.payablesTotal = '0.00',
    this.dollars = const DollarHoldings(),
    this.owedDollars = const DollarHoldings(),
  });

  final String totalHeld;

  /// The dollar accounts, valued into [totalHeld] at «سعر النظام» when there is one.
  final DollarHoldings dollars;

  /// The vendors' dollar «علينا», valued into [payablesTotal] at «سعر النظام» when there is one.
  final DollarHoldings owedDollars;
  final List<InvestorHolding> investors;
  final String investorsTotal;
  final String fundCash;

  /// «علينا» — what the company owes, taken off its own money. TREASURY-DESIGN §٢٠.
  final String payablesTotal;
  final String companyOwn;

  factory TreasuryOwnership.fromJson(Map<String, dynamic> json) => TreasuryOwnership(
    totalHeld: _string(json['total_held'], '0.00'),
    investors: [
      for (final investor in _maps(json['investors'])) InvestorHolding.fromJson(investor),
    ],
    investorsTotal: _string(json['investors_total'], '0.00'),
    fundCash: _string(json['fund_cash'], '0.00'),
    payablesTotal: _string(json['payables_total'], '0.00'),
    companyOwn: _string(json['company_own'], '0.00'),
    dollars: DollarHoldings.fromJson(json, held: 'usd_held', inLyd: 'usd_held_in_lyd'),
    owedDollars: DollarHoldings.fromJson(json, held: 'usd_payables', inLyd: 'usd_payables_in_lyd'),
  );
}

/// سطرٌ في بطاقة المخزون — مخزنٌ أو صنف، وقيمته بالتكلفة.
class ValueLine {
  const ValueLine({required this.name, required this.value, this.quantity});

  final String name;
  final String value;
  final String? quantity;

  factory ValueLine.fromJson(Map<String, dynamic> json) => ValueLine(
    name: _string(json['name']),
    value: _string(json['value'], '0.00'),
    quantity: _stringOrNull(json['quantity']),
  );
}

/// قيمةُ الرفوف بما كلّفته — مجموعُ دفتر المخزون، لا حساب.
class InventoryValue {
  const InventoryValue({
    required this.total,
    required this.company,
    required this.fund,
    required this.byWarehouse,
    required this.topItems,
  });

  final String total;
  final String company;
  final String fund;
  final List<ValueLine> byWarehouse;

  /// «أعلى الأصناف قيمة» — TREASURY-DESIGN §٩.
  final List<ValueLine> topItems;

  factory InventoryValue.fromJson(Map<String, dynamic> json) => InventoryValue(
    total: _string(json['total'], '0.00'),
    company: _string(json['company'], '0.00'),
    fund: _string(json['fund'], '0.00'),
    byWarehouse: [for (final line in _maps(json['by_warehouse'])) ValueLine.fromJson(line)],
    topItems: [for (final line in _maps(json['top_items'])) ValueLine.fromJson(line)],
  );
}

/// ما يفعله الإنسان بالخزينة بيده. [wire] هو ما تنتظره نقطة الخادم.
enum OperationKind {
  deposit('deposit', 'إيداع'),
  withdrawal('withdrawal', 'سحب'),
  expense('expense', 'مصروف'),
  transfer('transfer', 'تحويل'),
  adjustment('adjustment', 'جرد الحساب'),
  opening('opening', 'رصيد افتتاحي'),

  /// Dinars into dollars or back — its own sheet, `currency_exchange_sheet.dart`.
  exchange('exchange', 'صرف عملة'),

  /// The receivable operations — TREASURY-DESIGN §٢٦. Their own sheet,
  /// `receivable_operation_sheet.dart`.
  receivableReceipt('receivable_receipt', 'استلام منهم'),
  receivablePayment('receivable_payment', 'تحويل إليهم'),
  receivableCharge('receivable_charge', 'تسجيل دين لنا'),
  receivableCredit('receivable_credit', 'تسجيل دين علينا'),
  reclassification('reclassification', 'تصحيح حركة مالية');

  const OperationKind(this.wire, this.label);

  final String wire;
  final String label;

  /// المال يخرج من الحساب الذي فُتح منه النموذج.
  bool get takesFrom => this == withdrawal || this == expense || this == transfer;

  /// السبب إجباريٌّ دائماً في الجرد. وفي السحب يتبع «السبب إجباري عند السحب» في «إعدادات
  /// المالية»، والخادم يفرضه — والنموذج يسأل عنه فقط.
  bool get needsNotes => this == adjustment;

  /// هل يسمّي النموذج ملاحظته «السبب» بدل ملاحظةٍ اختيارية.
  bool get asksReason => this == withdrawal || this == adjustment;

  /// One of the receivable operations, behind `treasury.receivables`, whose reason is required.
  bool get isReceivable =>
      this == receivableReceipt ||
      this == receivablePayment ||
      this == receivableCharge ||
      this == receivableCredit ||
      this == reclassification;

  /// Money moves between the party and a money account — the two debts move none.
  bool get movesMoney => this != receivableCharge && this != receivableCredit;

  /// Which way the party's signed balance goes: up for what they owe us more, down for what we
  /// owe them more. Null for every other kind.
  int? get receivableSign => switch (this) {
    receivablePayment || receivableCharge || reclassification => 1,
    receivableReceipt || receivableCredit => -1,
    _ => null,
  };
}
