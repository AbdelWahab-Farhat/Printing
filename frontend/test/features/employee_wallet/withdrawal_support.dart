import 'package:dartz/dartz.dart' hide State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/receipt_viewer.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/bank_account_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_entries_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_withdrawal_requests_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_queue_cubit.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/repositories/treasury_repository.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWallets extends Mock implements EmployeeWalletRepository {}

class MockRequests extends Mock implements WithdrawalRequestRepository {}

class MockTreasury extends Mock implements TreasuryRepository {}

const iban = 'LY83002048000020100120361';

const savedAccount = EmployeeBankAccount(
  accountName: 'سالم علي',
  bankName: 'مصرف الجمهورية',
  iban: iban,
);

const openRequest = WithdrawalRequest(
  id: 9,
  userId: 4,
  amount: '400.00',
  method: 'bank_transfer',
  methodLabel: 'حوالة',
  bankName: 'مصرف الجمهورية',
  accountName: 'سالم علي',
  accountNumber: iban,
  status: 'pending',
  statusLabel: 'قيد المراجعة',
  canCancel: true,
);

/// [openRequest] the way finance reads it: with whose it is, and the two buttons.
final waiting = openRequest.copyWith(
  canCancel: false,
  canDecide: true,
  createdAt: DateTime(2026, 12, 20, 10, 42),
  employee: const WithdrawalRequestPerson(id: 4, name: 'سالم علي', code: 'E4', phone: '0911111111'),
);

/// [openRequest] once finance paid it, with the photo of its transfer.
final paidTransfer = openRequest.copyWith(
  status: 'approved',
  statusLabel: 'تم الصرف',
  canCancel: false,
  decidedAt: DateTime(2026, 12, 21, 9),
  hasReceipt: true,
  receiptIsImage: true,
  receiptUrl: 'https://example.test/receipts/9.jpg',
  receiptFilename: 'حوالة.jpg',
);

const openWallet = EmployeeWallet(
  balance: '1000.00',
  held: '400.00',
  available: '600.00',
  pendingRequest: openRequest,
  bankAccount: savedAccount,
);

const freeWallet = EmployeeWallet(balance: '1000.00', available: '1000.00');

const offline = Failure.network(message: FailureMessages.noConnection);

Paginated<T> pageOf<T>(List<T> items, {Map<String, dynamic> extra = const {}}) => Paginated<T>(
  items: items,
  meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: items.length),
  extraMeta: extra,
);

void registerWithdrawalFallbacks() {
  registerFallbackValue(const EmployeeWalletLedger.mine());
  registerFallbackValue(EmployeeWalletEntryFilter.all);
  registerFallbackValue(WithdrawalRequestFilter.all);
  registerFallbackValue(
    const WithdrawalRequestDraft(amount: '1', method: EmployeeWalletMethod.cash),
  );
  registerFallbackValue(const WithdrawalApprovalDraft());
  registerFallbackValue(savedAccount);
}

/// The cubits the way the app registers them, over two mocked repositories.
void registerWithdrawalCubits(MockWallets wallets, MockRequests requests) {
  sl
    ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: GetMyWallet(wallets)))
    ..registerFactoryParam<EmployeeWalletEntriesCubit, EmployeeWalletLedger, void>(
      (ledger, _) => EmployeeWalletEntriesCubit(
        ledger: ledger,
        getEntries: GetEmployeeWalletEntries(wallets),
        reverseEntry: ReverseEmployeeWalletEntry(wallets),
      ),
    )
    ..registerFactory<MyWithdrawalRequestsCubit>(
      () => MyWithdrawalRequestsCubit(getRequests: GetMyWithdrawalRequests(requests)),
    )
    ..registerFactory<WithdrawalActionCubit>(
      () => WithdrawalActionCubit(
        submit: SubmitWithdrawalRequest(requests),
        cancel: CancelWithdrawalRequest(requests),
        approve: ApproveWithdrawalRequest(requests),
        reject: RejectWithdrawalRequest(requests),
      ),
    )
    ..registerFactory<WithdrawalQueueCubit>(
      () => WithdrawalQueueCubit(getQueue: GetWithdrawalQueue(requests)),
    )
    ..registerFactoryParam<EmployeeWalletCubit, int, void>(
      (userId, _) => EmployeeWalletCubit(
        userId: userId,
        getWallet: GetEmployeeWallet(wallets),
        deposit: DepositToEmployeeWallet(wallets),
        credit: CreditEmployeeWallet(wallets),
        withdraw: WithdrawFromEmployeeWallet(wallets),
        adjust: AdjustEmployeeWallet(wallets),
      ),
    )
    ..registerFactory<BankAccountCubit>(
      () => BankAccountCubit(
        save: SaveMyBankAccount(requests),
        remove: RemoveMyBankAccount(requests),
      ),
    );
}

/// Somebody signed in as user [id], holding [permissions].
void signIn(List<String> permissions, {int id = 1}) => sl.registerSingleton<Session>(
  Session()..adopt(AuthUser(id: id, name: 'سارة', phone: '0911234567', permissions: permissions)),
);

/// Two accounts money may leave from, the first being the one the treasury picks by itself.
MockTreasury registerTreasury() {
  final treasury = MockTreasury();
  when(
    () => treasury.accountOptions(
      method: any(named: 'method'),
      incoming: any(named: 'incoming'),
      orderId: any(named: 'orderId'),
      currency: any(named: 'currency'),
    ),
  ).thenAnswer(
    (_) async => const Right(
      AccountOptions(
        accounts: [
          AccountOption(id: 1, name: 'مصرف الجمهورية', kindLabel: 'مصرف', isDefault: true),
          AccountOption(id: 2, name: 'مصرف الوحدة', kindLabel: 'مصرف', isDefault: false),
        ],
        suggestedId: 1,
        suggestedName: 'مصرف الجمهورية',
      ),
    ),
  );
  sl
    ..registerLazySingleton(() => GetAccountOptions(treasury))
    ..registerLazySingleton(() => GetTreasuryAccounts(treasury));

  return treasury;
}

/// Hands back one receipt whichever source is chosen.
class PickedReceipt implements AttachmentPicker {
  const PickedReceipt();

  static const file = PickedFile(path: '/tmp/receipt.pdf', name: 'receipt.pdf', sizeBytes: 2048);

  @override
  Future<List<PickedFile>> pick(
    AttachmentSource source, {
    List<String> extensions = AttachmentPicker.defaultExtensions,
  }) async => const [file];
}

/// No movements and no past requests, until a test says otherwise.
void arrangeEmptyLists(MockWallets wallets, MockRequests requests) {
  when(
    () => wallets.entries(
      any(),
      page: any(named: 'page'),
      filter: any(named: 'filter'),
      search: any(named: 'search'),
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).thenAnswer((_) async => Right(pageOf(const <EmployeeWalletEntry>[])));
  when(
    () => requests.mine(
      page: any(named: 'page'),
      filter: any(named: 'filter'),
    ),
  ).thenAnswer((_) async => Right(pageOf(const <WithdrawalRequest>[])));
}

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(430, 932),
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A button that opens a sheet, the way a page does.
class SheetHost extends StatelessWidget {
  const SheetHost({required this.open, super.key});

  final Future<void> Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) => TextButton(onPressed: () => open(context), child: const Text('افتح')),
      ),
    );
  }
}

Finder button(String label) => find.widgetWithText(AppButton, label);

/// [finder] inside the sheet on screen, not on the page under it.
Finder inSheet(Finder finder) => find.descendant(of: find.byType(BottomSheet), matching: finder);

/// The receipt drawn over the whole screen, or null while none is. It is waited for with single
/// frames: the picture itself never arrives in a test, so its spinner never settles.
Future<Receipt?> openReceipt(WidgetTester tester) async {
  await tester.ensureVisible(find.text('عرض الواصل'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('عرض الواصل'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));

  final viewer = find.byType(ReceiptViewer);

  return viewer.evaluate().isEmpty ? null : tester.widget<ReceiptViewer>(viewer).receipt;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

String typedIn(WidgetTester tester, String label) =>
    tester.widget<TextFormField>(field(label)).controller!.text;

/// Brings [finder] into view first: a sheet on a small phone scrolls.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Lets the message at the top of the screen go: it covers what is under it for three seconds.
Future<void> letMessageGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}
