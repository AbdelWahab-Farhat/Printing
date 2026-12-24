# Employee wallet withdrawal requests Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Employees ask for their wallet money from the app, finance pays or refuses from one queue,
and money asked for is reserved until then.

**Architecture:** Requests live in their own table and never touch the ledger. Reserved is read from
the open request, available is total minus reserved, and the three actions that lower a balance check
it under the employee lock. Approval calls the existing `RecordEmployeeMoney`. The app gets a second
repository beside the wallet one, and the Primula layout drawn with Diaya's widgets.

**Tech Stack:** Laravel 13 / PHPUnit / PostgreSQL (`backend/`), Flutter + Cubit + freezed (`frontend/`).

**Spec:** [2026-12-24-employee-wallet-requests-design.md](../specs/2026-12-24-employee-wallet-requests-design.md)

## Global Constraints

- **No commit, no branch.** The owner commits. Everything stays in the working tree.
- Code comments in English only. User-facing strings in Arabic.
- `balance` keeps meaning the total in every response. No existing table or row is altered.
- No new packages in either app. No device or emulator.
- No `migrate` on any real database, the local `printing_bags` included, without the owner's word.
- Lock order everywhere: employee, then request, then account.
- Money is a decimal string with two places, compared with `bccomp`; the app never uses `double`.
- Colours from the theme, icons from `AppIcons`, buttons from `AppButton`.
- No amount, bank detail or refusal reason in a notification. No full bank number in the audit log.

## Review Focus

1. **The answer to an approval is lost and finance taps again:** the same payout comes back, not
   "already decided" and not a second payout. (Task 3)
2. **The employee cancels while finance has the approve sheet open:** finance reads that it was
   cancelled, nothing is paid, and the row leaves «معلّقة». (Tasks 3 and 8)
3. **The employee's account is stopped with a request open:** finance can still pay or refuse it, and
   the reserved money is not stuck. (Task 3)
4. **Coming back from «محفظتي» to the home screen:** the card shows the new available figure and chip
   without a pull to refresh. (Task 6)
5. **A long name and bank name on a narrow phone with large text:** nothing overflows on the card, the
   request row or the queue card. (Tasks 6, 7 and 8)

## Files

Backend, under `app/Domain/EmployeeWallet/` unless a path is given:

| File | Holds |
| --- | --- |
| `Enums/WithdrawalRequestStatus.php` | The four states and their labels |
| `Models/EmployeeWithdrawalRequest.php`, `Models/EmployeeBankAccount.php` | The two tables |
| `Support/LibyanIban.php` | `normalize`, `isValid`, `mask` |
| `Queries/EmployeeWalletHolds.php` | What is reserved |
| `Support/HeldMoneyGuard.php` | The refusal the three lowering actions share |
| `Actions/{RequestWithdrawal,CancelWithdrawalRequest,ApproveWithdrawalRequest,RejectWithdrawalRequest,SaveBankAccount,RemoveBankAccount}.php` | One write each |
| `Queries/WithdrawalRequests.php` | The two lists |
| `app/Application/Api/V1/Controllers/{MyWithdrawalRequestController,MyBankAccountController,EmployeeWithdrawalRequestController}.php` | The doors |

App, under `frontend/lib/features/employee_wallet/`:

| File | Holds |
| --- | --- |
| `models/withdrawal_request_models.dart` | Request, bank account, drafts, filter |
| `models/libyan_iban.dart` | The same rules as the server's |
| `repositories/withdrawal_request_repository(_impl).dart`, `usecases/withdrawal_request_usecases.dart` | The new endpoints |
| `presentation/viewmodel/` | `my_withdrawal_requests_cubit`, `withdrawal_queue_cubit`, `withdrawal_action_cubit`, `bank_account_cubit`, `balance_visibility_cubit` |
| `presentation/widgets/` | `home_wallet_panel`, `wallet_balance_card`, `pending_request_card`, `bank_account_section`, `bank_account_sheet`, `withdrawal_request_sheet`, `withdrawal_request_row`, `withdrawal_queue`, `withdrawal_queue_card`, `approve_withdrawal_sheet`, `reject_withdrawal_sheet` |

---

### Task 1: Tables, models, IBAN rule, permission

**Files:**
- Create: `database/migrations/2026_12_24_100000_create_employee_withdrawal_requests_table.php`,
  `…_100100_create_employee_bank_accounts_table.php`,
  `…_100200_register_approve_employee_withdrawals_permission.php`; the enum, two models, two
  factories, `Support/LibyanIban.php`
- Modify: `PermissionName`, `AuditSubject`, `EmployeeWalletMethod`
- Test: `tests/Unit/EmployeeWallet/LibyanIbanTest.php`,
  `tests/Feature/EmployeeWallet/WithdrawalRequestTableTest.php`

**Interfaces — Produces:**
- `PermissionName::ApproveEmployeeWithdrawals = 'users.wallet.approve_withdrawal'`
- `EmployeeWalletMethod::requestable(): list<self>` → cash, bank transfer
- `LibyanIban::normalize(string): string`, `::isValid(string): bool`, `::mask(string): string`
- `EmployeeWithdrawalRequest::isPending(): bool`, relations `employee`, `decider`, `entry`

- [ ] **Step 1: Failing tests**
  - `normalize(" ly٨٣ 0020 4800-…")` gives upper case Latin digits with no spaces or direction marks
  - `isValid` is true for a correct 25-character LY IBAN, false for one changed digit, another
    country, or 24 characters
  - `mask('LY83002048000020100120361')` is `'LY83 •••• 0361'`; a number under 9 characters shows only
    its last two
  - The database refuses: amount 0; a second pending row for one user; cash with a bank name; a
    transfer without one; `approved` without `entry_id`; `rejected` without a reason
  - Deleting a request through the model throws; its audit row holds the masked number only
- [ ] **Step 2:** Run both files. Expected: errors, classes missing.
- [ ] **Step 3:** Write the migrations from the spec's Data table, then the classes. The model logs
  `account_number` and `iban` masked, through the `Auditable` hook.
- [ ] **Step 4:** Run them, plus `ModelConventionsTest` and the permission tests. Expected: PASS.

### Task 2: Reserved money is protected

**Files:**
- Create: `Queries/EmployeeWalletHolds.php`, `Support/HeldMoneyGuard.php`,
  `Exceptions/EmployeeWalletMoneyHeld.php`
- Modify: `RecordEmployeeMoney`, `AdjustEmployeeWallet`, `ReverseEmployeeWalletEntry`, `CheckWallets`
- Test: `tests/Feature/EmployeeWallet/HeldMoneyTest.php`

**Interfaces — Produces:**
- `EmployeeWalletHolds::of(int $userId, ?int $exceptRequestId = null): string`,
  `::uncovered(): array<int, array{balance: string, held: string}>`
- `HeldMoneyGuard::assertFree(int $userId, string $amount, ?int $exceptRequestId = null): void`
- `RecordEmployeeMoney::__invoke(…, bool $mayGoBelowZero = false, ?int $settlesRequestId = null)`

- [ ] **Step 1: Failing tests,** each on a wallet of 1,000 with 400 reserved
  - Withdraw 600 passes and 600.01 is a 422 on `amount` naming 400.00; the same with below-zero
  - A downward adjustment: the same four cases
  - Reversing a 1,000 credit is refused with the reserved amount, with and without below-zero
  - Deposit, credit, salary and an upward adjustment all pass
  - With no open request, below-zero still takes the wallet to −500
  - `wallets:check` exits 0, then 1 once a ledger row is inserted that leaves 300 in total
- [ ] **Step 2:** Run. Expected: the withdrawals over 600 succeed, so the tests fail.
- [ ] **Step 3:** `assertFree` reads the hold first and returns when it is zero, so a wallet with no
  request costs one short query. Call it before each action's existing balance guard, which stays.
- [ ] **Step 4:** Run the file and all of `tests/Feature/EmployeeWallet`. Expected: PASS.

### Task 3: Asking, cancelling, approving, refusing

**Files:**
- Create: the four request actions, `DTOs/WithdrawalRequestData.php`,
  `DTOs/WithdrawalApprovalData.php`, `Exceptions/WithdrawalRequestRefused.php`,
  `Exceptions/WithdrawalRequestAlreadyDecided.php`, `Events/WithdrawalRequested.php`,
  `Events/WithdrawalDecided.php`
- Modify: `EmployeeWalletService`
- Test: `tests/Feature/EmployeeWallet/{WithdrawalRequestTest,WithdrawalDecisionTest,WithdrawalRaceTest}.php`

**Interfaces — Produces,** on `EmployeeWalletService`:
- `requestWithdrawal(User $employee, WithdrawalRequestData $data): EmployeeWithdrawalRequest`
- `cancelWithdrawal(EmployeeWithdrawalRequest $request, User $employee): EmployeeWithdrawalRequest`
- `approveWithdrawal(EmployeeWithdrawalRequest $request, WithdrawalApprovalData $data, User $actor): EmployeeWithdrawalRequest`
- `rejectWithdrawal(EmployeeWithdrawalRequest $request, string $reason, User $actor): EmployeeWithdrawalRequest`
- `heldOf(int $userId): string`, `availableOf(int $userId): string`, `pendingRequestOf(int $userId): ?EmployeeWithdrawalRequest`

- [ ] **Step 1: Failing tests**
  - Asking, cancelling and refusing leave the counts of ledger entries and treasury movements alone
  - Refused: 0; three decimals; above available; negative wallet; a second open request; card and
    Libyana; a transfer missing any bank field; cash that carries one
  - The same `client_token` twice returns one request
  - Approving cash writes the entry and two movements equal, field by field, to a direct withdrawal's
  - A transfer without a receipt is a 422 on `receipt`, and the request stays pending
  - The same for an account that cannot pay and for a locked period
  - The same approval token twice returns the first answer; a different one is refused
  - Approving a cancelled request says it was cancelled and pays nothing
  - A stopped employee's request can be approved and refused
  - Refusing needs a reason, 500 characters at most
  - Own request: 403 to approve and to reject; an administrator may
  - Reversing the payout restores the balance, leaves the request approved, and frees a new request
  - Races, with two connections: two approvals, cancel against approve, and direct withdrawal against
    approve each end with one winner and a total never below zero
- [ ] **Step 2:** Run. Expected: FAIL, methods missing.
- [ ] **Step 3:** Implement. Approval calls `RecordEmployeeMoney` with `settlesRequestId`, and the
  service does not announce that entry through `EmployeeWalletMoved`.
- [ ] **Step 4:** Run the wallet and treasury suites. Expected: PASS.

### Task 4: Bank account, API and access

**Files:**
- Create: `SaveBankAccount`, `RemoveBankAccount`, `DTOs/BankAccountData.php`,
  `Queries/WithdrawalRequests.php`, three controllers, five form requests, two resources
- Modify: `MyWalletController`, `EmployeeWalletController`, `routes/api.php`
- Test: `tests/Feature/EmployeeWallet/{BankAccountTest,WithdrawalRequestApiTest,WithdrawalAccessTest}.php`

**Interfaces — Produces:** the spec's API table, with these bodies.
- Wallet fields, in `GET my-wallet` and `GET users/{user}/wallet`: `balance`, `held`, `available`,
  `pending_request`, `bank_account`
- Every write here answers `{request, wallet}` or, for the bank account, `{wallet}`, where `wallet` is
  those five fields. Existing writes keep `{entry, balance}` and gain `held` and `available`.
- Request: `id, amount, method, method_label, bank_name, account_name, account_number, note, status,
  status_label, is_payout_reversed, rejection_reason, created_at, decided_at, employee{id,name},
  decider_name, entry_id, can_decide, can_cancel`
- Bank account: `account_name, bank_name, iban`

- [ ] **Step 1: Failing tests**
  - Saving stores the cleaned IBAN; a bad checksum is a 422 on `iban`; saving again edits the one row
  - Editing or removing the account leaves an earlier request's copy as it was
  - Every line of the spec's permission table, one test each, plus a 404 for another's request
  - `users.wallet.view` alone reads `LY83 •••• 0361`; approve or withdraw reads the full number
  - Pending is oldest first, the rest newest first; `q` finds by name, phone and employee code
  - The queue answers with the same number of queries for 2 rows as for 20
  - No activity log row contains a full account number
- [ ] **Step 2:** Run. Expected: 404s.
- [ ] **Step 3:** Implement. `rules()` written out in full, `$request->validated()` into the DTO.
- [ ] **Step 4:** Run them, then Pint on the changed files and `scramble:analyze`. Expected: clean.

### Task 5: Notifications

**Files:**
- Create: `app/Domain/Notification/Definitions/{WithdrawalRequestAwaitsYou,WithdrawalApprovedForYou,WithdrawalRejectedForYou}.php`
  and one listener per event
- Modify: `NotificationType`, `AppServiceProvider`, `Docs/notifications/PUSH-PREFERENCES.md`
- Test: `tests/Feature/EmployeeWallet/WithdrawalNotificationTest.php`

- [ ] **Step 1: Failing tests**
  - A new request reaches a holder of the permission and an administrator, not the requester and not a
    holder of `users.wallet.view`; it opens `/wallet-transactions?tab=withdrawals`
  - An approval sends one notification, not two; it opens `/my-wallet`, as a refusal does
  - Cancelling, and repeating a request or an approval, send none
  - No text holds the amount, the bank details or the refusal reason
- [ ] **Step 2:** Run. Expected: none sent.
- [ ] **Step 3:** Implement on the `SalariesPostedSummary` and `EmployeeWalletMovedForYou` patterns.
- [ ] **Step 4:** Run with `tests/Feature/Notifications`. Expected: PASS.

### Task 6: App foundation and the home card

**Files:**
- Create: the models, IBAN helper, repository, use cases, `balance_visibility_cubit`,
  `home_wallet_panel.dart`
- Modify: `AppPermission` (`approveEmployeeWithdrawals`), `EmployeeWalletEndpoints`, `EmployeeWallet`
  (`held`, `available`, `pendingRequest`, `bankAccount`), `MyWalletCubit`, `injector.dart`,
  `home_page.dart`, `design_tickets_page.dart`; delete `my_wallet_row.dart`
- Test: `test/features/employee_wallet/{libyan_iban,withdrawal_request_wire,balance_visibility,home_wallet_panel}_test.dart`

**Interfaces — Produces:**
- `EmployeeWallet.spendable` → `available ?? balance`, so an older server still reads
- `MyWalletState.loaded(EmployeeWallet wallet, {Failure? refreshFailure})`, `MyWalletCubit.show(EmployeeWallet)`
- `HomeWalletPanel()` and `HomeWalletPanel.strip()`

- [ ] **Step 1: Failing tests**
  - Hidden at first: «•••••» and no figure; the eye shows it; the choice survives a restart
  - Employee 1's choice does not open employee 2's balance on the same phone
  - A negative balance is not hinted at while hidden; the chip never shows an amount
  - A failed read shows «—» and the panel still opens «محفظتي»
  - Coming back from «محفظتي» shows the new figure
  - 320 wide at 1.6 text scale: no overflow
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement, then run code generation and check no generated file went missing.
- [ ] **Step 4:** Run the feature, home and design ticket tests, and the permission contract test.

### Task 7: «محفظتي»

**Files:**
- Create: balance card, pending request card, bank account section and sheet, request sheet, request
  row, `my_withdrawal_requests_cubit`, `withdrawal_action_cubit`, `bank_account_cubit`
- Modify: `my_wallet_page.dart`
- Test: `test/features/employee_wallet/{my_wallet,withdrawal_request_sheet,bank_account_sheet}_test.dart`

- [ ] **Step 1: Failing tests**
  - Available is the large figure, with total and reserved under it
  - «طلب سحب» is off with its reason for an open request, nothing available, and a debt
  - «كامل المتاح» fills the exact figure; Arabic digits are read; above available is refused in place
  - A transfer offers the saved account or another; with none saved, saving one keeps the sheet's
    amount and note
  - Retrying after a lost connection sends the same `client_token`
  - Cancelling asks first, then the card goes and available grows
  - «طلبات السحب» filters by status and shows the refusal reason and «أُلغي الصرف»
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement with `EmployeeWalletSheetFrame` and `EmployeeMoneyFields`' pieces.
- [ ] **Step 4:** Run the feature's tests. Expected: PASS.

### Task 8: The finance side

**Files:**
- Create: the queue, its card, `withdrawal_queue_cubit`, the approve and reject sheets
- Modify: `wallet_transactions_page.dart`, `app_router.dart`, `root_drawer.dart`,
  `employee_wallet_page.dart`, `employee_withdraw_sheet.dart`, the adjustment sheet's check
- Test: `test/features/employee_wallet/{withdrawal_queue,approve_withdrawal_sheet}_test.dart`, and the
  existing page, doors and routes tests

- [ ] **Step 1: Failing tests**
  - The tab shows for approve or view and not otherwise; `?tab=withdrawals` opens on it
  - Approve alone opens the screen, its route and its drawer row
  - Buttons show only with the permission and only while pending; one's own request says why not
  - A transfer needs its receipt; the treasury's account is preselected and can be changed
  - Approving takes the row out of «معلّقة» and lowers the count
  - "Already cancelled" from the server closes the sheet and reloads the queue
  - The wallet page shows available, total and reserved, and the open request with both buttons
  - The withdraw and adjust sheets check against available, and offer below-zero only with no open
    request
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter analyze` and the whole app suite. Expected: no issues, all pass.

### Task 9: Whole-change checks, review and documents

- [ ] **Step 1:** Whole backend suite in parallel parts, each on its own scratch database. Compare any
  failure with the same test on a clean copy of `HEAD`.
- [ ] **Step 2:** One fresh reviewer on the whole diff, with the spec. Fix what it finds, test first.
- [ ] **Step 3:** Update `EMPLOYEE-WALLET-DESIGN.md` §5, §6, §7, §10 and §13, `BACKLOG.md`,
  `Docs/README.md`, and add `Docs/changes/2026-12-24-employee-withdrawal-requests.md`.
- [ ] **Step 4:** Hand over: changed files, suggested commit messages, and what only the owner can do
  (the phone trial, granting the permission, `migrate`).
