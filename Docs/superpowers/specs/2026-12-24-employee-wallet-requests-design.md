# Employee wallet: withdrawal requests, reserved balance and the Primula look — design

Date: 2026-12-24. Status: **approved by the owner 2026-12-24, including the seven calls at the end.**
Extends [EMPLOYEE-WALLET-DESIGN.md](../../employees/EMPLOYEE-WALLET-DESIGN.md) («the wallet plan» below).

## Why

Employees can see their wallet but cannot ask for their money from it. They ask in person, and
nothing records who asked, how much, or where to send it. Primula's staff app already solves this.
The owner wants Diaya's existing wallet developed with Primula's as the reference: not replaced,
and not copied whole.

## Goals

- An employee asks for a withdrawal from «محفظتي», follows it, and may cancel it while it is open.
- Finance pays or refuses requests from one queue.
- Money asked for is reserved, so it cannot be paid twice.
- An employee saves one bank account and stops retyping it.
- The home card and «محفظتي» follow Primula's layout, in Diaya's own colours.

## Non-goals

- Shopping from the salary, or any other Primula commercial service.
- New ledger entry types, or any change to salaries, design pay, deposits, credits or adjustments.
- Requesting an advance. An employee can request only what is available; an advance stays a direct
  withdrawal by someone holding `users.wallet.below_zero`.
- Daily limits, minimum amounts, partial approval, or editing a request (cancel and ask again).
- The customer wallet and the customer app.

## Anti-goals

- Any past balance, ledger row or treasury movement changing.
- A second stored balance that can disagree with the ledger.
- A request that pays twice, or reserved money leaving by another door.
- An amount or a bank number on a locked phone screen.

## What the owner decided (2026-12-24)

| # | Question | Decision |
| --- | --- | --- |
| 1 | How it is built | Requests in their own table; approval writes a normal withdrawal (approach A) |
| 2 | Who approves | A new permission, separate from direct withdrawal |
| 3 | Methods an employee may request | Cash and bank transfer. Direct withdrawal keeps all four |
| 4 | Receipt when approving a transfer | Required, as for every transfer in Diaya today |
| 5 | An administrator approving their own request | Allowed, by the existing own-wallet rule. Refused for everyone else |

This changes two earlier decisions in the wallet plan: §10 item 3 (no requests from the app) and
§5 option «أ» (the simple «محفظتي» row, chosen 2026-11-06).

## Approaches

- **A. A separate requests table (chosen).** The ledger holds only money that moved. Approval calls
  today's withdrawal code, so the treasury, the period lock, the receipt rule, reversal and
  `wallets:check` keep working as they are. Cost: request history is a separate list from movements.
- **B. Pending rows inside the ledger, as Primula does.** One list for everything. But ledger rows
  in Diaya cannot be edited and the balance is their sum, so both rules would have to change.
- **C. Stored total and reserved balances, as Primula does.** Cheaper to read. But it adds a second
  source of truth beside the ledger.

## The balance

- **Total** = the sum of the ledger, exactly as today.
- **Reserved** = the amount of the employee's open request, or zero. Computed, never stored.
- **Available** = total − reserved.

| Step | Total | Reserved | Available | Treasury |
| --- | --- | --- | --- | --- |
| Start | 1,000 | 0 | 1,000 | – |
| Request 400 | 1,000 | 400 | 600 | nothing moves |
| Cancelled or refused | 1,000 | 0 | 1,000 | nothing moves |
| Approved | 600 | 0 | 600 | 400 leaves the chosen account |

### Reserved money is protected everywhere

Three existing actions lower a balance: direct withdrawal, a downward adjustment, and reversing an
entry that added money. Each reads **available** instead of total, under the same employee lock.

While a request is open, none of them may go past available, **even with
`users.wallet.below_zero`**. The refusal names the reserved amount and says to settle the request
first. With no open request, below-zero works exactly as today.

Money coming in is never blocked by a request.

## The request

States: `pending` → `approved`, `rejected` or `cancelled`. All three endings are final.

**Asking**

- Amount above zero, two decimals at most, no more than available.
- One open request per employee, held by a partial unique index as well as the lock.
- Cash carries no bank details. A transfer needs bank name, account holder and account number.
- An optional note to finance, up to 500 characters.
- A `client_token`, so a double tap creates one request.

**Cancelling:** the employee only, while pending.

**Approving** («اعتماد وصرف»), in one transaction:

1. Lock the employee, then the request, then the account (today's lock order, one step added).
2. Refuse if it is no longer pending. The same `client_token` again returns the first answer.
3. Write the withdrawal through the existing `RecordEmployeeMoney`, for the request's amount and
   method. The available check leaves out this request's own reservation.
4. Mark the request approved and link it to that ledger entry.

The approver sees the account the treasury would pick and may change it. A transfer needs its
receipt; a reference is optional. The entry is dated now. If the account cannot pay, or its period is
locked, nothing is written and the request stays pending.

**Refusing:** a reason is required, up to 500 characters, and the employee reads it.

**Undoing a payout:** today's «إلغاء الحركة» on the ledger entry returns the money to the wallet.
The request stays approved and is shown as «أُلغي الصرف». It does not reopen.

**A direct withdrawal** does not close or change an open request.

## The bank account

- One per employee: account holder, bank name and IBAN. Only the employee writes it.
- The IBAN is cleaned (spaces and invisible characters removed, Arabic digits turned to Latin,
  upper case), then must be `LY` plus 23 digits and pass the IBAN checksum.
- A transfer request offers the saved account, or another account for that request only. The other
  account takes any account number up to 50 characters.
- **Every request keeps its own copy** of the bank details. Editing or removing the saved account
  never changes a past request.
- Full details are visible to the owner and to whoever pays: holders of the new permission or of
  `users.wallet.withdraw`. Other readers see «LY83 •••• 0361».
- The audit log records that an account changed, by whom and when, with the number masked. Full
  numbers never reach it, from the account or from a request.

## Data

Two new tables. Nothing existing is altered and no old row is rewritten.

**`employee_withdrawal_requests`**

| Column | Notes |
| --- | --- |
| `user_id` | Whose wallet |
| `amount` | `DECIMAL(14,2)`, CHECK above zero |
| `method` | `cash` or `bank_transfer`, CHECK |
| `bank_name`, `account_name`, `account_number` | All set for a transfer, all null for cash, CHECK |
| `note` | The employee's |
| `status` | CHECK on the four states |
| `decided_by`, `decided_at` | Set on approve and reject |
| `rejection_reason` | Set only when rejected |
| `entry_id` | The ledger entry that paid it. Set only when approved, unique |
| `client_token`, `decision_token` | For repeats of the request and of the approval |
| timestamps, `deleted_at` | Project rule. The model refuses deletion |

Partial unique indexes: one `pending` per `user_id`; `client_token` per `user_id`.

**`employee_bank_accounts`**: `user_id` (partial unique), `account_name`, `bank_name`, `iban`,
timestamps, `deleted_at`. Removing the account soft-deletes it, as every model here does.

Both models follow RULES §10: `Auditable`, `SoftDeletes`, an `AuditSubject` case, and a `/logs`
endpoint for requests.

## Permission

`users.wallet.approve_withdrawal`, «اعتماد طلبات سحب الموظفين ورفضها», in the «محافظ الموظفين» group.
Granted to nobody by the migration. Administrators have it through the gate.

| Who | Can |
| --- | --- |
| Any employee | Request, cancel, and manage a bank account, on their own wallet |
| `users.wallet.view` | Read the queue, bank numbers masked |
| `users.wallet.approve_withdrawal` | Read the queue in full, approve, reject |
| `users.wallet.withdraw` | Direct withdrawal, as today. Does not approve requests |

The existing own-wallet rule covers both approving and rejecting. A non-administrator who wants to
drop their own request cancels it.

## API

| Method | Path | Access |
| --- | --- | --- |
| GET | `my-wallet` | Adds `held`, `available`, `pending_request`, `bank_account` |
| GET, POST | `my-wallet/withdrawal-requests` | Self. The list filters by `status` |
| POST | `my-wallet/withdrawal-requests/{request}/cancel` | Self. Another employee's is a 404 |
| PUT, DELETE | `my-wallet/bank-account` | Self |
| GET | `users/{user}/wallet` | Adds the same four fields for finance |
| GET | `employee-withdrawal-requests` | approve or view. Filters: `status`, `q`, `user_id` |
| POST | `employee-withdrawal-requests/{request}/approve` | approve |
| POST | `employee-withdrawal-requests/{request}/reject` | approve |
| GET | `employee-withdrawal-requests/{request}/logs` | `logs.view` |

`balance` keeps its meaning (the total) everywhere, so installed app versions keep working.
Pending requests are listed oldest first, all others newest first.

## Notifications

| Event | To | Opens |
| --- | --- | --- |
| New request | Holders of the new permission and administrators, never the requester | The queue |
| Approved | The employee | «محفظتي» |
| Refused | The employee | «محفظتي», where the reason is |

- **No amounts, bank details or refusal reasons in the text**, following the existing wallet
  notification. The approvers' one names the employee.
- An approval sends its own notification **instead of** «تم سحب مبلغ من محفظتك», not both.
- A cancellation notifies nobody.
- The approvers' notification is a group one, so it has a switch in the phone notification settings.

## Screens

Primula supplies the layout, wording and behaviour. Colours come from Diaya's theme, icons from
`AppIcons`, and sheets, fields and account picker from Diaya's own widgets. No new packages: where
Primula uses `flutter_hooks`, `skeletonizer` or its Solar icons, the screen is rewritten on what
Diaya already has.

### Home card, and above the designer's queue

```text
┌───────────────────────────────────┐
│ محفظتي · المتاح  ›            (👁) │
│ •••••                             │
│ [ طلب سحب قيد المراجعة ]          │
└───────────────────────────────────┘
```

- Hidden until the eye is tapped. The choice is kept on the phone **per employee**, because staff
  share devices and one person's choice must not reveal the next person's balance.
- Hidden also hides that a balance is negative. The pending chip never shows an amount.
- If the balance cannot be read, the card shows «—» and still opens «محفظتي».

### «محفظتي»

```text
┌───────────────────────────────────┐
│ الرصيد المتاح                     │
│ 600.00 د.ل                        │
│ ─────────────────────────────     │
│ الرصيد الكلي     │ محجوز          │
│ 1,000.00         │ 400.00         │
│ [ طلب سحب ]                       │
└───────────────────────────────────┘
  طلب سحب · كاش            400.00
  أُرسل اليوم 10:42      [إلغاء الطلب]

  الحساب المصرفي              إدارة
  مصرف الجمهورية   LY83 •••• 0361

  ( الحركات )  ( طلبات السحب )
```

- «طلب سحب» is disabled with its reason under it: an open request, nothing available, or a debt.
- «الحركات» is today's list with today's type chips and date range.
- «طلبات السحب» is the request history, filtered by status, with the refusal reason on the row.
- The balance is always visible here; the eye belongs to the home card.

### Request sheet

Amount with «كامل المتاح», then cash or transfer, then for a transfer the saved account or another
one, then the note. With no saved account, it offers to save one without leaving the sheet.

### Finance

- **The queue** is a new tab, «طلبات السحب», in «المعاملات المالية», where the owner gathered all
  money lists on 2026-11-07. It shows to holders of the approve or view permission, and the screen,
  its route and its drawer row open for the approve permission alone too.
- Status chips: «معلّقة» (with a count), «تم الصرف», «مرفوضة», «ملغاة».
- A card shows the employee, date, method, amount, note, and the bank account with a copy button.
  Pending cards carry «رفض» and «اعتماد وصرف». One's own request says another person must decide it.
- **An employee's wallet page** shows available, total and reserved, plus the open request with the
  same two buttons. «سحب», «إيداع» and «تعديل» stay, and their sheets check against available.

## Checks

`wallets:check` keeps its comparison unchanged and gains one: it fails if any wallet with an open
request has less in total than it has reserved.

Tests must prove at least:

- Requesting, cancelling and refusing write no ledger entry and no treasury movement.
- Approval writes exactly the entry and movements that a direct withdrawal writes.
- Two simultaneous requests, two simultaneous approvals, and a cancel racing an approval each end
  with one winner. A direct withdrawal racing an approval never pays more than the total.
- Each of the three lowering actions refuses to touch reserved money, with and without below-zero.
- Every permission row above, including own-wallet refusals and another employee's request.
- No full bank number in the audit log or in any notification.
- The whole existing employee wallet and treasury suites still pass, unchanged except where they
  name the new fields.

## Release and rollback

- Server first, then the app. An installed app ignores the new fields and cannot create a request, so
  nothing is reserved until employees update.
- After release, the owner grants the new permission. Until then only administrators can approve or
  refuse, and only they are notified. Whoever already holds `users.wallet.view` can read the queue
  from the first day, bank numbers masked.
- `migrate` runs on a server only with the owner's approval.
- Before the first request, the migrations can be rolled back. After that the tables stay: a paid
  request is part of the record.
- **Stopping the feature later** takes a small server release that refuses new requests and leaves
  approve, reject and cancel open until none is pending. Removing the permission from roles is not
  enough: employees need none to request, and a request left pending keeps its money reserved.
  There is no on/off switch in the settings. Ledger entries written by approvals remain valid.

## My calls, for the owner to check

1. Available, not total, is the large figure on the home card and on «محفظتي», as in Primula.
2. A new request is refused while the wallet is negative.
3. Someone with only `users.wallet.view` sees bank numbers masked.
4. The queue is a tab in «المعاملات المالية», not a new drawer row.
5. The eye setting is kept per employee. Primula keeps it per device.
6. Undoing a payout does not reopen the request.
7. No on/off switch for requests in the settings.

## Left to the builder

Class and widget names, resource field order, refusal wording not quoted here, how the masked number
reaches the audit log, and how the work is split into steps.

After the build, update the wallet plan (§5, §6, §7, §10, §13), the withdrawal-request item in
[BACKLOG.md](../../BACKLOG.md) and [README.md](../../README.md), and add a file under `Docs/changes`.
