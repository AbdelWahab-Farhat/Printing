# Docs

Every design document in this repository, **one folder per feature**. A folder holds everything
written about that feature — the specification, the backend changes, and the Flutter integration —
so a feature is read in one place rather than hunted for by filename.

Two files sit outside the feature folders because they belong to no single feature:

| File | What it is |
|---|---|
| [BACKLOG.md](BACKLOG.md) | Everything deliberately deferred, each item with **why** and where to resume. |
| `openapi.json` | The generated OpenAPI 3.1 spec. Not hand-written — see [../README.md](../README.md). |

Naming: folders are lowercase kebab-case; documents keep their `UPPER-KEBAB.md` names.
A document that plans the app side of an already-built API ends in `-FRONTEND-INTEGRATION.md`.

---

## [accounting/](accounting/)

| Document | |
|---|---|
| [ACCOUNTING-DESIGN.md](accounting/ACCOUNTING-DESIGN.md) | المحاسبة — دفتر الأستاذ المزدوج. **مقترح** ينتظر أجوبة §١١؛ الفرع `Accounting`. |

## [audit/](audit/)

| Document | |
|---|---|
| [AUDIT-VALUE-LABELS.md](audit/AUDIT-VALUE-LABELS.md) | تعريب القيم في سجلّ التغييرات — الأسماء عُرِّبت، والقيم لم تُعرَّب بعد. |

## [business-fields/](business-fields/)

| Document | |
|---|---|
| [BUSINESS-FIELDS-DESIGN.md](business-fields/BUSINESS-FIELDS-DESIGN.md) | مجالات العمل — الجداول والـ API والصلاحيات والشاشة. **مُنفَّذ.** |

## [changes/](changes/)

| Document | |
|---|---|
| [README.md](changes/README.md) | شن تغيّر للمستخدم — ملف لكل PR مدموج، وقالبه. |
| [2026-12-24-employee-withdrawal-requests.md](changes/2026-12-24-employee-withdrawal-requests.md) | الموظف يطلب سحب فلوسه من التطبيق، والمالية تصرفها من «طلبات السحب». |
| [PR-44-DELIVERY-PAYER-AND-COMPENSATION.md](changes/PR-44-DELIVERY-PAYER-AND-COMPENSATION.md) | مين يدفع التوصيل، وطلبيات التعويض ببلاش. |
| [PR-43-PUSH-PREFERENCES.md](changes/PR-43-PUSH-PREFERENCES.md) | «إشعارات الهاتف» لكل موظف — المدير يسكّت الرنّة، والجرس يقعد. |
| [PR-42-MANDATORY-PRINT-COLORS.md](changes/PR-42-MANDATORY-PRINT-COLORS.md) | ألوان الطباعة إجبارية، وتذكرة تصميم من الطلبية. |
| [PR-41-USD-ACCOUNTS.md](changes/PR-41-USD-ACCOUNTS.md) | حسابات وأوامر شراء ودفعات ومصاريف بالدولار. |
| [PR-39-WHOLE-DINAR-ORDER-LINES.md](changes/PR-39-WHOLE-DINAR-ORDER-LINES.md) | البنود بالدينار الصحيح، بلا كسور. |
| [PR-40-NAWRIS-SETTLEMENT-IMPORT.md](changes/PR-40-NAWRIS-SETTLEMENT-IMPORT.md) | «تسوية ملف النورس» — طلبيات كثيرة تتسوّى من ملف واحد. |
| [PR-38-PO-COST-REFUND.md](changes/PR-38-PO-COST-REFUND.md) | «استرداد» تكاليف أمر الشراء. |
| [PR-37-PRINT-COLORS.md](changes/PR-37-PRINT-COLORS.md) | «ألوان الطباعة» على التصاميم والطلبيات والتذاكر. |
| [PR-36-AUTO-REINVEST-PROFIT.md](changes/PR-36-AUTO-REINVEST-PROFIT.md) | إعادة استثمار ربح المستثمر في الصندوق تلقائياً. |
| [PR-35-CUSTOMER-STAGE-REGROUP.md](changes/PR-35-CUSTOMER-STAGE-REGROUP.md) | مراحل الطلبية عند الزبون، وإرسال الطلبية مرة وحدة. |
| [PR-34-NAWRIS-CARRIER-FEE.md](changes/PR-34-NAWRIS-CARRIER-FEE.md) | نورس: الدفعة على قد اللي حصّله المندوب، والتعديل المرفوض ما يضيعش. |
| [PR-33-INVESTOR-PROFIT-SOURCES.md](changes/PR-33-INVESTOR-PROFIT-SOURCES.md) | «مصدر الربح» — من وين جا كل رقم في أرباح المستثمر، وطلبيات الفترة بحالة ربحها. |
| [PR-31-INTERNAL-TICKETS.md](changes/PR-31-INTERNAL-TICKETS.md) | «تذاكر الموظفين» — موظف يكتب لزميله. |
| [PR-30-PROFIT-CAPITALISATION-CASH.md](changes/PR-30-PROFIT-CAPITALISATION-CASH.md) | «تحويل أرباح إلى رأس مال» يخرج من نقد الصندوق. |
| [PR-28-OUTSOURCED-VENDOR-COST.md](changes/PR-28-OUTSOURCED-VENDOR-COST.md) | «تكلفة المورد» على بنود الوسيط. |
| [PR-27-CHECKOUT-DEPOSIT.md](changes/PR-27-CHECKOUT-DEPOSIT.md) | العربون في سلة الزبون، وبعد المراجعة. |
| [PR-26-CUSTOMER-WALLET.md](changes/PR-26-CUSTOMER-WALLET.md) | محفظة العميل، والشحن الإلكتروني عبر EzonePay. |
| [PR-25-ORDER-LINES-ADD-REMOVE.md](changes/PR-25-ORDER-LINES-ADD-REMOVE.md) | إضافة وحذف منتجات في الطلبية. |
| [PR-24-PURCHASE-ARRIVAL-COSTS.md](changes/PR-24-PURCHASE-ARRIVAL-COSTS.md) | «تكاليف الوصول» في طلبيات الشراء. |
| [PR-23-CUSTOMER-DEFAULT-ADDRESS.md](changes/PR-23-CUSTOMER-DEFAULT-ADDRESS.md) | العنوان الافتراضي للعميل. |
| [PR-22-PAYMENT-SETTLEMENT.md](changes/PR-22-PAYMENT-SETTLEMENT.md) | «تسوية الدفعات». |
| [PR-21-PERIOD-EXPENSES.md](changes/PR-21-PERIOD-EXPENSES.md) | «المصاريف» في شاشة الفترة. |
| [PR-20-PAYMENT-REVIEW-AND-OVERPAY.md](changes/PR-20-PAYMENT-REVIEW-AND-OVERPAY.md) | «مراجعة الدفعات» و«الزائد» — ومعه «الزائد إيراد دايماً». |

## [comments/](comments/)

| Document | |
|---|---|
| [GENERAL-COMMENTS.md](comments/GENERAL-COMMENTS.md) | الملاحظات مُعمَّمة — `commentable_type`/`commentable_id` وصلاحية واحدة. |
| [CUSTOMER-COMMENTS.md](comments/CUSTOMER-COMMENTS.md) | القرار الأصلي: ملاحظات الموظفين على العميل. |

## [costing/](costing/)

| Document | |
|---|---|
| [COST-TRACKING-UNIT-CONVERSION.md](costing/COST-TRACKING-UNIT-CONVERSION.md) | Cost tracking, units of measurement, order fulfilment. **Implemented.** |
| [PROFIT-AND-LOSS-COST-TRACKING.md](costing/PROFIT-AND-LOSS-COST-TRACKING.md) | P&L, batch inventory costing, manufacturing job costing. **Implemented.** |
| [PLAIN-TRANSFER-PRICE-DESIGN.md](costing/PLAIN-TRANSFER-PRICE-DESIGN.md) | سعر السادة — المطبعة تشتري بضاعة المستثمر عند خروجها. **مُنفَّذ.** |
| [PROFIT-FIELDS-MAP.md](costing/PROFIT-FIELDS-MAP.md) | **مرجع:** كل حقل له علاقة بالربح — مصدره وكاتبه ومتى يُكتب، بترتيب حياة الطلبية. |

## [customer-app/](customer-app/)

| Document | |
|---|---|
| [CUSTOMER-APP-DESIGN.md](customer-app/CUSTOMER-APP-DESIGN.md) | تطبيق العميل — حارس `customer`، حالة «بانتظار المراجعة»، اللوحة والتذاكر. القرارات المعمارية وحُجَجُها. |
| [IMPLEMENTED-PLAN.md](customer-app/IMPLEMENTED-PLAN.md) | **ما بُني ويعمل** — الوجهات والشاشات، وأرقامُ الاختبارات مُشغَّلةً لا منقولة. |
| [FUTURE-FEATURES-PLAN.md](customer-app/FUTURE-FEATURES-PLAN.md) | **ما لم يُبنَ بعد** — تسعةُ بنود، خطّةُ كلٍّ منها وعائقُه الحقيقيّ، وكروتُ الشحن مؤجَّلة. |

## [customers/](customers/)

| Document | |
|---|---|
| [CUSTOMER-SHOP-LOCATION-DESIGN.md](customers/CUSTOMER-SHOP-LOCATION-DESIGN.md) | موقع المحل: مدينة ومنطقة بدل الإحداثيات. **مُنفَّذ.** |
| [CUSTOMER-DEFAULT-ADDRESS.md](customers/CUSTOMER-DEFAULT-ADDRESS.md) | عنوان العميل، ومن أين تبدأ الطلبية الجديدة: المحل ثم العنوان. **مُنفَّذ.** |
| [CUSTOMER-ORDERS-SECTION.md](customers/CUSTOMER-ORDERS-SECTION.md) | طلبيات العميل على شاشة العميل. |
| [CUSTOMERS-ACTIVITY-FILTER.md](customers/CUSTOMERS-ACTIVITY-FILTER.md) | تصفية شاشة العملاء حسب الطلبيات — «بمن نتّصل؟». |

## [design-tickets/](design-tickets/)

| Document | |
|---|---|
| [DESIGN-TICKETS-DESIGN.md](design-tickets/DESIGN-TICKETS-DESIGN.md) | تذاكر التصميم — من طلب الموظف إلى اعتماد التصميم في حساب الزبون. الخطة الكاملة والقرارات، مع مسار كامل بالأمثلة (§16) وتصحيح إرجاع التذكرة إلى الطابور (§17). **مُنفَّذ.** |
| [DESIGN-TICKETS-BACKEND.md](design-tickets/DESIGN-TICKETS-BACKEND.md) | الخادم — الجداول والحالات والصلاحيات والمسارات السبعة عشر والرفض والأمثلة. |
| [DESIGN-TICKETS-FRONTEND-INTEGRATION.md](design-tickets/DESIGN-TICKETS-FRONTEND-INTEGRATION.md) | نفس الميزة في تطبيق Flutter — الشاشات والقرارات وما لم يُبنَ بعد. |

## [employees/](employees/)

| Document | |
|---|---|
| [EMPLOYEE-DETAIL-DESIGN.md](employees/EMPLOYEE-DETAIL-DESIGN.md) | شاشة تفاصيل الموظف — التعديل وإعادة التعيين والإيقاف. |
| [EMPLOYEE-WALLET-DESIGN.md](employees/EMPLOYEE-WALLET-DESIGN.md) | محفظة الموظف — الإيداع والمستحق والسحب، متزامنةً مع الخزينة، والرواتب التلقائية (§١٤)، وطلبات السحب والحساب المصرفي (§١٦). **مُنفَّذ**، و§١٦ لم تُنشر ولم تُجرَّب على هاتف بعد. |
| [SERVICE-PAY-DESIGN.md](employees/SERVICE-PAY-DESIGN.md) | خدمات الموظفين وأجر التصميم — السعر المقترح للمصمم، والأجر على التذكرة الذي يدخل محفظته عند الاعتماد. |

## [home/](home/)

| Document | |
|---|---|
| [HOME-DASHBOARD-DESIGN.md](home/HOME-DASHBOARD-DESIGN.md) | الرئيسية الجديدة — ترتيبها، ألوان الحالات وأيقوناتها، «تحتاج إلى متابعة»، وحفظ الطي. وثيقة المهمة كما وصلت، وملحق بقرارات التنفيذ. **مُنفَّذ.** |

## [internal-tickets/](internal-tickets/)

| Document | |
|---|---|
| [INTERNAL-TICKETS-DESIGN.md](internal-tickets/INTERNAL-TICKETS-DESIGN.md) | تذاكر الموظفين كبريمولا — الجداول والـ API والرسائل الصوتية والتذكير والشاشات. **مُنفَّذ** (PR #31). |

## [inventory/](inventory/)

| Document | |
|---|---|
| [STOCK-ITEMS.md](inventory/STOCK-ITEMS.md) | Stock items and materials — what changed, and what the app has to do. |
| [INVENTORY-STOCK-SCREEN.md](inventory/INVENTORY-STOCK-SCREEN.md) | شاشة الأرصدة — عرض الأرقام والإحصائيات. |
| [INVENTORY-STOCK-GROUPED-BY-PRODUCT.md](inventory/INVENTORY-STOCK-GROUPED-BY-PRODUCT.md) | شاشة الأرصدة — تجميع المقاسات تحت منتجها. |
| [STOCK-ITEM-LEDGER-SCREEN.md](inventory/STOCK-ITEM-LEDGER-SCREEN.md) | شاشة المادة — سجل الحركات كدفتر أستاذ. |
| [STOCK-COST-FROM-INVENTORY.md](inventory/STOCK-COST-FROM-INVENTORY.md) | Setting stock cost from inventory. Backend built; **app not wired up.** |
| [STOCK-COST-FROM-INVENTORY-FRONTEND-INTEGRATION.md](inventory/STOCK-COST-FROM-INVENTORY-FRONTEND-INTEGRATION.md) | The plan for the app side of the above. **Not started.** |
| [STOCK-UNIT-COST-ON-ENTRY.md](inventory/STOCK-UNIT-COST-ON-ENTRY.md) | تكلفة الوحدة عند إدخال كمية إلى المخزون. **مُنفَّذ.** |
| [STOCK-UNIT-AND-READY-DEDUCTION-BACKEND-CHANGES.md](inventory/STOCK-UNIT-AND-READY-DEDUCTION-BACKEND-CHANGES.md) | Settable stock unit, fulfilment moved to «جاهزة» — backend. |
| [STOCK-UNIT-AND-READY-DEDUCTION-FRONTEND-INTEGRATION.md](inventory/STOCK-UNIT-AND-READY-DEDUCTION-FRONTEND-INTEGRATION.md) | The same change in the Flutter app. |

## [investor-deals/](investor-deals/)

| Document | |
|---|---|
| [INVESTOR-DEALS-HOW-IT-WORKS.md](investor-deals/INVESTOR-DEALS-HOW-IT-WORKS.md) | كيف يعمل النظام: حياة صفقة، وكيف يُحسب كل رقم. **مُنفَّذ.** ابدأ من هنا. |
| [INVESTOR-DEALS-DESIGN.md](investor-deals/INVESTOR-DEALS-DESIGN.md) | المواصفة والقرارات وأسئلة §١١ وأجوبتها؛ الفرع `investor_deals`. |
| [INVESTOR-PROFIT-FIELDS.md](investor-deals/INVESTOR-PROFIT-FIELDS.md) | **مرجع:** حقول ربح المستثمر — الشروط، الطريقان، القيود، الأرصدة، والإقفال. |
| [FUND-EXPENSE-ON-GOODS.md](investor-deals/FUND-EXPENSE-ON-GOODS.md) | مصروفُ الصندوق على البضاعة: مربوطٌ بأمر شراء يتوزّع على كل وحداته — الرفُّ في التكلفة، والمباعُ على فترة بيعه. **مُنفَّذ** على `main`. |
| [CONTINUOUS-FUND-DESIGN.md](investor-deals/CONTINUOUS-FUND-DESIGN.md) | الصندوق المستمرّ بفترات أرباح ووحدات: المواصفة، وأجوبة المالك في §٠، وخطة الشرائح في §٨. **مُنفَّذ** على الفرع `v2_investors`. |
| [PROFIT-CAPITALISATION-CASH-FRONTEND-INTEGRATION.md](investor-deals/PROFIT-CAPITALISATION-CASH-FRONTEND-INTEGRATION.md) | «أرباح صارت رأس مال» في «سجل الخزينة» — صفٌّ جديد، سطرٌ واحد في التطبيق. **مُنفَّذ** (PR #30). |

## [nawris/](nawris/)

| Document | |
|---|---|
| [NAWRIS-INTEGRATION.md](nawris/NAWRIS-INTEGRATION.md) | Nawris carrier integration — the design. |
| [NAWRIS-CHANGES.md](nawris/NAWRIS-CHANGES.md) | What actually changed: parcels, webhooks, carrier settlement. |
| [NAWRIS-FRONTEND-INTEGRATION.md](nawris/NAWRIS-FRONTEND-INTEGRATION.md) | Connecting the Flutter app to it. |
| [NAWRIS-SETTLEMENT-IMPORT.md](nawris/NAWRIS-SETTLEMENT-IMPORT.md) | تسوية الطلبيات بتقرير النورس — معاينة ثم تنفيذ، والمبلغ المستلم، والفرق أجرة. |

## [notifications/](notifications/)

| Document | |
|---|---|
| [NOTIFICATIONS-BACKEND-CHANGES.md](notifications/NOTIFICATIONS-BACKEND-CHANGES.md) | الإشعارات — مركز داخل التطبيق ودفع FCM. **مخطَّط، لم يُبنَ بعد.** ابدأ من هنا. |
| [NOTIFICATIONS-FRONTEND-INTEGRATION.md](notifications/NOTIFICATIONS-FRONTEND-INTEGRATION.md) | الجانب التطبيقي — الجرس، رمز الجهاز، إذن النظام. **لم يبدأ.** |

## [order-bundles/](order-bundles/)

| Document | |
|---|---|
| [ORDER-BUNDLES-DESIGN.md](order-bundles/ORDER-BUNDLES-DESIGN.md) | مجموعات الطلبيات — عدة طلبيات لزبون واحد، تقسيم تلقائي في شاشة الطلبية، وشحنها في طرد واحد. **تصميم، لم يُنفَّذ.** |
| [ORDER-BUNDLES-PLAN.md](order-bundles/ORDER-BUNDLES-PLAN.md) | خطة التنفيذ: ١٤ مهمة، الخادم ثم تطبيق الموظفين. |
| [ORDER-BUNDLES-READINESS-DESIGN.md](order-bundles/ORDER-BUNDLES-READINESS-DESIGN.md) | تحسين المجموعات — مؤشر الجاهزية وألوانه، الفلاتر والبحث، وصفحة مجموعة مختصرة. **مُنفَّذ؛ يُنشر الخادم قبل التطبيق.** |
| [ORDER-BUNDLES-READINESS-PLAN.md](order-bundles/ORDER-BUNDLES-READINESS-PLAN.md) | خطة تنفيذ تحسين المجموعات: ٩ مهام، الخادم ثم تطبيق الموظفين. |

## [orders/](orders/)

| Document | |
|---|---|
| [ORDERS-DESIGN.md](orders/ORDERS-DESIGN.md) | الطلبيات — تصميم آلة الحالات. **كل القرارات محسومة.** |
| [ORDERS-STATUS-FLOW.md](orders/ORDERS-STATUS-FLOW.md) | شاشة تغيير الحالة — حقول يقرّرها الخادم. **مُنفَّذ.** |
| [ORDERS-SHORTAGE-AND-LINES.md](orders/ORDERS-SHORTAGE-AND-LINES.md) | النواقص تنقص الفاتورة · وبندٌ واحد لكل مقاس. |
| [NEW-ORDER-DESIGN.md](orders/NEW-ORDER-DESIGN.md) | طلبية جديدة — من داخل العميل. **مُنفَّذ.** |
| [ORDER-DETAIL-HEADER-DESIGN.md](orders/ORDER-DETAIL-HEADER-DESIGN.md) | رأس شاشة الطلبية — Sliver واحد ملوّن بدل أربع بطاقات. |
| [ORDER-ITEM-PRODUCT-CARD.md](orders/ORDER-ITEM-PRODUCT-CARD.md) | The product's card on an order line. **Implemented.** |
| [ORDER-INVOICE-MESSAGE.md](orders/ORDER-INVOICE-MESSAGE.md) | نسخ الفاتورة ومشاركتها. |
| [ORDER-UNIT-COST-DISPLAY.md](orders/ORDER-UNIT-COST-DISPLAY.md) | عرض تكلفة الوحدة على بند الطلبية — رقم مشتقّ، بلا هجرة. |
| [ORDER-ADDITIONAL-COST-BACKEND-CHANGES.md](orders/ORDER-ADDITIONAL-COST-BACKEND-CHANGES.md) | Additional cost on an order — backend. |
| [ORDER-ADDITIONAL-COST-FRONTEND-INTEGRATION.md](orders/ORDER-ADDITIONAL-COST-FRONTEND-INTEGRATION.md) | The same charge, read and set in the app. |
| [READY-DEDUCTION-PER-LINE.md](orders/READY-DEDUCTION-PER-LINE.md) | الكمية المخصومة — تُسأل عند «جاهزة» لا عند الإنشاء. |
| [ORDER-READY-MESSAGE.md](orders/ORDER-READY-MESSAGE.md) | «هل أُبلِغ الزبون أنّ طلبه جاهز؟» — علامةٌ وصلاحية وطابور. **مُنفَّذ**، وأسئلة §٧ مفتوحة. |
| [PARTIAL-DELIVERY-DESIGN.md](orders/PARTIAL-DELIVERY-DESIGN.md) | التسليم الجزئي — الباقي يعود للمخزن إن كان سادة، ويُسجَّل خسارة إن كان مطبوعاً. **مُنفَّذ في الخادم**؛ الفرع `feat/partial-delivery`، وكل قرارات §٣ محسومة. |
| [PARTIAL-DELIVERY-FRONTEND-INTEGRATION.md](orders/PARTIAL-DELIVERY-FRONTEND-INTEGRATION.md) | التسليم الجزئي في التطبيق — صلاحية ومفاتيح عقدٍ حمراء الآن، ثم العرض. **لم يبدأ.** |

## [outsourced-products/](outsourced-products/)

| Document | |
|---|---|
| [OUTSOURCED-PRODUCTS.md](outsourced-products/OUTSOURCED-PRODUCTS.md) | وسيط — products a vendor makes for us. |
| [OUTSOURCED-PRODUCTS-FRONTEND-INTEGRATION.md](outsourced-products/OUTSOURCED-PRODUCTS-FRONTEND-INTEGRATION.md) | Connecting the Flutter app to it. |
| [VENDOR-COST-ENTRY-FRONTEND-INTEGRATION.md](outsourced-products/VENDOR-COST-ENTRY-FRONTEND-INTEGRATION.md) | «تكلفة المورد» في التطبيق: الطلبية، «جاهزة»، والتعبئة المتأخرة. **مُنفَّذ** (PR #28). |

## [payments/](payments/)

| Document | |
|---|---|
| [PAYMENTS-DESIGN.md](payments/PAYMENTS-DESIGN.md) | مدفوعات الطلبية — الجدول والـ API والصلاحيات والشاشة. **مُنفَّذة.** |
| [PAYMENT-AT-STATUS-CHANGE.md](payments/PAYMENT-AT-STATUS-CHANGE.md) | المبلغ المقبوض يُسأل في شاشة تغيير الحالة ويُسجَّل دفعةً. |

## [products/](products/)

| Document | |
|---|---|
| [PRODUCT-CATEGORIES.md](products/PRODUCT-CATEGORIES.md) | تصنيفات المنتجات — أكياس، علب، ستيكرات. |
| [PRODUCT-IMAGE-REQUIRED-DESIGN.md](products/PRODUCT-IMAGE-REQUIRED-DESIGN.md) | صورة المنتج — قاعدة إلزامية. |
| [PRODUCT-IMAGES-SCREEN-DESIGN.md](products/PRODUCT-IMAGES-SCREEN-DESIGN.md) | صور المنتج — شاشة مستقلة لإدارتها. **مُنفَّذ.** |
| [LINK-VARIATIONS-FROM-MATERIAL.md](products/LINK-VARIATIONS-FROM-MATERIAL.md) | ربط المقاسات من المادة — spec, and what it costs. |

## [purchase-orders/](purchase-orders/)

| Document | |
|---|---|
| [PURCHASE-ORDERS-DESIGN.md](purchase-orders/PURCHASE-ORDERS-DESIGN.md) | Purchase Orders — backend. **Implemented.** |
| [PURCHASE-ORDERS-FRONTEND-INTEGRATION.md](purchase-orders/PURCHASE-ORDERS-FRONTEND-INTEGRATION.md) | Connecting the Flutter app to it. |
| [PURCHASE-ORDER-ADDITIONAL-COSTS-BACKEND-CHANGES.md](purchase-orders/PURCHASE-ORDER-ADDITIONAL-COSTS-BACKEND-CHANGES.md) | Additional costs & line proportioning — backend. |
| [PURCHASE-ORDER-ADDITIONAL-COSTS-FRONTEND-INTEGRATION.md](purchase-orders/PURCHASE-ORDER-ADDITIONAL-COSTS-FRONTEND-INTEGRATION.md) | The same, in the app. **Implemented.** |
| [PURCHASE-ORDER-RECEIPT-REVERSAL.md](purchase-orders/PURCHASE-ORDER-RECEIPT-REVERSAL.md) | Undoing a receipt entered in error — 24 hours, and only while nothing has been drawn on. **Implemented.** |
| [PURCHASE-ORDER-RECEIPT-REVERSAL-FRONTEND-INTEGRATION.md](purchase-orders/PURCHASE-ORDER-RECEIPT-REVERSAL-FRONTEND-INTEGRATION.md) | The same, in the app. **Planned — not built.** |

## [shortages/](shortages/)

| Document | |
|---|---|
| [SHORTAGES-DESIGN.md](shortages/SHORTAGES-DESIGN.md) | النواقص — قسمٌ مستقل، والمطابقة مع `order_items.shortage_quantity`. **الخادم مُنفَّذ.** |
| [SHORTAGES-FLOW.md](shortages/SHORTAGES-FLOW.md) | **ابدأ من هنا:** التدفق كاملاً بأمثلة، وكل سيناريو — الإنشاء والإسناد والتوفير والعكس ودورة حياة الطلبية. |
| [SHORTAGES-SCENARIOS.md](shortages/SHORTAGES-SCENARIOS.md) | كل سيناريو مشروحاً بمثال: الطلب، الرد، وما يبقى في قاعدة البيانات — ٦٨ حالة. |
| [SHORTAGES-FRONTEND-INTEGRATION.md](shortages/SHORTAGES-FRONTEND-INTEGRATION.md) | ربط التطبيق بالمنافذ التسعة. **لم يبدأ.** |

## [tools/](tools/)

| Document | |
|---|---|
| [TOOLS-DESIGN.md](tools/TOOLS-DESIGN.md) | قسم الأدوات: **أداة QR مُنفَّذة**، ومعاينة التصميم على الكيس تنتظر أجوبة §٧. |

## [vendors/](vendors/)

| Document | |
|---|---|
| [VENDORS-AND-PURCHASE-ORDERS.md](vendors/VENDORS-AND-PURCHASE-ORDERS.md) | الموردون وأوامر الشراء — الجانب الذي كان ناقصاً (التطبيق). |
| [VENDOR-PURCHASE-ORDERS-SECTION.md](vendors/VENDOR-PURCHASE-ORDERS-SECTION.md) | أوامر الشراء على شاشة المورد. |

## [web/](web/)

| Document | |
|---|---|
| [STAFF-WEB.md](web/STAFF-WEB.md) | نسخة الويب لتطبيق الموظفين: الروابط، ما جُرّب، ما يختلف عن الهاتف، والنشر — **CORS للصور ينتظر الموافقة**. |
