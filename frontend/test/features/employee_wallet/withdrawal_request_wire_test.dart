import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// What really leaves the phone for a withdrawal request, and what is read back — RULES §6.
class _CapturingAdapter implements HttpClientAdapter {
  String? path;
  String? method;
  String? body;
  Map<String, String> query = const {};

  Object? data;
  Map<String, Object?>? meta;
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    path = options.path;
    method = options.method;
    query = options.uri.queryParameters;

    if (requestStream != null) {
      final chunks = await requestStream.toList();
      body = utf8.decode(chunks.expand((chunk) => chunk).toList(), allowMalformed: true);
    }

    return ResponseBody.fromString(
      jsonEncode({'status': status < 400, 'message': 'تم', 'data': data, 'meta': ?meta}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Arrange - Act - Assert throughout.
void main() {
  late _CapturingAdapter adapter;
  late WithdrawalRequestRepositoryImpl repository;

  const page = {'current_page': 1, 'per_page': 20, 'last_page': 1, 'total': 1};

  const request = {
    'id': 9,
    'user_id': 4,
    'amount': '400.00',
    'method': 'bank_transfer',
    'method_label': 'حوالة',
    'bank_name': 'مصرف الجمهورية',
    'account_name': 'سالم علي',
    'account_number': 'LY83002048000020100120361',
    'note': null,
    'status': 'pending',
    'status_label': 'قيد المراجعة',
    'rejection_reason': null,
    'entry_id': null,
    'is_payout_reversed': false,
    'decided_at': null,
    'created_at': '2026-12-24T10:42:00+02:00',
    'can_cancel': true,
    'can_decide': false,
  };

  const wallet = {
    'balance': '1000.00',
    'held': '400.00',
    'available': '600.00',
    'pending_request': request,
    'bank_account': {
      'account_name': 'سالم علي',
      'bank_name': 'مصرف الجمهورية',
      'iban': 'LY83002048000020100120361',
    },
  };

  Dio dio() => Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'))..httpClientAdapter = adapter;

  setUp(() {
    adapter = _CapturingAdapter()..data = {'request': request, 'wallet': wallet};
    repository = WithdrawalRequestRepositoryImpl(dio());
  });

  group('the wallet', () {
    test('reads what is held, what is available, the open request and the account', () async {
      // Arrange
      adapter.data = wallet;

      // Act
      final result = await EmployeeWalletRepositoryImpl(dio()).myWallet();

      // Assert
      final read = result.getOrElse(() => fail('the wallet was not read'));
      expect(read.balance, '1000.00');
      expect(read.held, '400.00');
      expect(read.spendable, '600.00');
      expect(read.pendingRequest?.amount, '400.00');
      expect(read.pendingRequest?.isPending, isTrue);
      expect(read.bankAccount?.iban, 'LY83002048000020100120361');
    });

    test('an older server that sends the balance alone still reads', () async {
      // Arrange
      adapter.data = {'balance': '1000.00'};

      // Act
      final result = await EmployeeWalletRepositoryImpl(dio()).myWallet();

      // Assert
      final read = result.getOrElse(() => fail('the wallet was not read'));
      expect(read.spendable, '1000.00');
      expect(read.held, '0.00');
      expect(read.pendingRequest, isNull);
      expect(read.knowsAvailable, isFalse);
    });
  });

  group('the employee', () {
    test('a paid transfer comes with its receipt, and an open one with none', () async {
      // Arrange
      adapter
        ..meta = page
        ..data = [
          {
            ...request,
            'status': 'approved',
            'status_label': 'تم الصرف',
            'has_receipt': true,
            'receipt_is_image': false,
            'receipt_url': 'https://example.test/receipts/9.pdf',
            'receipt_filename': 'حوالة.pdf',
          },
          request,
        ];

      // Act
      final result = await repository.mine(page: 1);

      // Assert
      final [paid, open] = result.getOrElse(() => fail('the requests were not read')).items;
      expect(paid.hasReceipt, isTrue);
      expect(paid.receiptIsImage, isFalse);
      expect(paid.receiptUrl, 'https://example.test/receipts/9.pdf');
      expect(paid.receiptFilename, 'حوالة.pdf');
      expect(open.hasReceipt, isFalse);
      expect(open.receiptUrl, isNull);
    });

    test('cash names no bank', () async {
      // Act
      final result = await SubmitWithdrawalRequest(repository)(
        const WithdrawalRequestDraft(amount: '٤٠٠٫٥', method: EmployeeWalletMethod.cash, note: ' '),
        clientToken: 'token-1',
      );

      // Assert
      expect(result.isRight(), isTrue);
      expect(adapter.method, 'POST');
      expect(adapter.path, '/my-wallet/withdrawal-requests');
      expect(jsonDecode(adapter.body!), {
        'amount': '400.5',
        'method': 'cash',
        'client_token': 'token-1',
      });
    });

    test('a transfer carries the account it goes to', () async {
      // Act
      await SubmitWithdrawalRequest(repository)(
        const WithdrawalRequestDraft(
          amount: '400',
          method: EmployeeWalletMethod.bankTransfer,
          bankName: ' مصرف الجمهورية ',
          accountName: 'سالم علي',
          accountNumber: 'LY83002048000020100120361',
          note: 'قبل الخميس',
        ),
        clientToken: 'token-2',
      );

      // Assert
      expect(jsonDecode(adapter.body!), {
        'amount': '400',
        'method': 'bank_transfer',
        'bank_name': 'مصرف الجمهورية',
        'account_name': 'سالم علي',
        'account_number': 'LY83002048000020100120361',
        'note': 'قبل الخميس',
        'client_token': 'token-2',
      });
    });

    test('the answer holds the request and the wallet after it', () async {
      // Act
      final result = await SubmitWithdrawalRequest(repository)(
        const WithdrawalRequestDraft(amount: '400', method: EmployeeWalletMethod.cash),
        clientToken: 'token-3',
      );

      // Assert
      final written = result.getOrElse(() => fail('not written'));
      expect(written.request.id, 9);
      expect(written.request.canCancel, isTrue);
      expect(written.request.createdAt, isNotNull);
      expect(written.wallet.spendable, '600.00');
    });

    test('cancelling names the request alone', () async {
      // Act
      await CancelWithdrawalRequest(repository)(9);

      // Assert
      expect(adapter.method, 'POST');
      expect(adapter.path, '/my-wallet/withdrawal-requests/9/cancel');
    });

    test('the history is narrowed by status, and «الكل» sends none', () async {
      // Arrange
      adapter
        ..data = [request]
        ..meta = page;

      // Act
      final all = await GetMyWithdrawalRequests(repository)(page: 1);
      final allQuery = adapter.query;
      await GetMyWithdrawalRequests(repository)(page: 2, filter: WithdrawalRequestFilter.rejected);

      // Assert
      expect(all.isRight(), isTrue);
      expect(allQuery, {'page': '1'});
      expect(adapter.path, '/my-wallet/withdrawal-requests');
      expect(adapter.query, {'page': '2', 'status': 'rejected'});
    });

    test('the account is saved cleaned, and comes back in the wallet', () async {
      // Arrange
      adapter.data = {'wallet': wallet};

      // Act
      final result = await SaveMyBankAccount(repository)(
        const EmployeeBankAccount(
          accountName: ' سالم علي ',
          bankName: 'مصرف الجمهورية',
          iban: 'ly83 0020 4800 0020 1001 2036 1',
        ),
      );

      // Assert
      expect(adapter.method, 'PUT');
      expect(adapter.path, '/my-wallet/bank-account');
      expect(jsonDecode(adapter.body!), {
        'account_name': 'سالم علي',
        'bank_name': 'مصرف الجمهورية',
        'iban': 'LY83002048000020100120361',
      });
      expect(result.getOrElse(() => fail('not saved')).bankAccount?.bankName, 'مصرف الجمهورية');
    });

    test('the account is removed', () async {
      // Arrange
      adapter.data = {
        'wallet': {...wallet, 'bank_account': null},
      };

      // Act
      final result = await RemoveMyBankAccount(repository)();

      // Assert
      expect(adapter.method, 'DELETE');
      expect(adapter.path, '/my-wallet/bank-account');
      expect(result.getOrElse(() => fail('not removed')).bankAccount, isNull);
    });
  });

  group('finance', () {
    test('the queue is asked for by status and by employee, and says how many wait', () async {
      // Arrange
      adapter
        ..data = [
          {
            ...request,
            'employee': {'id': 4, 'code': 'E12', 'name': 'سالم علي', 'phone': '0912345678'},
            'can_cancel': false,
            'can_decide': true,
          },
        ]
        ..meta = {...page, 'pending_count': 3};

      // Act
      final result = await GetWithdrawalQueue(repository)(
        page: 1,
        filter: WithdrawalRequestFilter.pending,
        search: 'سالم',
      );

      // Assert
      expect(adapter.path, '/employee-withdrawal-requests');
      expect(adapter.query, {'page': '1', 'status': 'pending', 'q': 'سالم'});
      final read = result.getOrElse(() => fail('not read'));
      expect(read.items.single.employee?.name, 'سالم علي');
      expect(read.items.single.canDecide, isTrue);
      expect(read.extraMeta['pending_count'], 3);
    });

    test('approving sends the account, the reference and the receipt', () async {
      // Arrange
      final receipt = File('${Directory.systemTemp.createTempSync('ewr').path}/receipt.pdf')
        ..writeAsStringSync('%PDF-1.4');
      addTearDown(() => receipt.parent.deleteSync(recursive: true));

      // Act
      final result = await ApproveWithdrawalRequest(repository)(
        9,
        WithdrawalApprovalDraft(
          treasuryAccountId: 2,
          reference: ' TR-77 ',
          receiptPath: receipt.path,
          receiptFilename: 'receipt.pdf',
        ),
        clientToken: 'token-4',
      );

      // Assert
      expect(result.isRight(), isTrue);
      expect(adapter.method, 'POST');
      expect(adapter.path, '/employee-withdrawal-requests/9/approve');
      expect(adapter.body, contains('name="treasury_account_id"'));
      expect(adapter.body, contains('TR-77'));
      expect(adapter.body, contains('filename="receipt.pdf"'));
      expect(adapter.body, contains('token-4'));
    });

    test('cash approved with nothing chosen sends the token alone', () async {
      // Act
      await ApproveWithdrawalRequest(repository)(
        9,
        const WithdrawalApprovalDraft(),
        clientToken: 'token-5',
      );

      // Assert
      expect(adapter.body, isNot(contains('name="treasury_account_id"')));
      expect(adapter.body, isNot(contains('name="reference"')));
      expect(adapter.body, isNot(contains('name="receipt"')));
      expect(adapter.body, contains('token-5'));
    });

    test('refusing sends the reason', () async {
      // Act
      await RejectWithdrawalRequest(repository)(9, reason: ' الحساب خاطئ ');

      // Assert
      expect(adapter.path, '/employee-withdrawal-requests/9/reject');
      expect(jsonDecode(adapter.body!), {'reason': 'الحساب خاطئ'});
    });

    test('a request somebody already decided is told apart from other refusals', () async {
      // Arrange
      adapter
        ..status = 409
        ..data = null;

      // Act
      final result = await RejectWithdrawalRequest(repository)(9, reason: 'سبب');

      // Assert
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      expect(failure?.isAlreadyDecided, isTrue);
      expect(const Failure.server(message: 'لا', statusCode: 422).isAlreadyDecided, isFalse);
      expect(const Failure.network(message: 'لا').isAlreadyDecided, isFalse);
    });
  });
}
