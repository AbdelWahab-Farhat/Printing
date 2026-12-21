# A permission for setting the designer's pay: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Only people with a new permission can enter or change «أجرة المصمم» on a design ticket,
and whoever approves a design is warned when no pay was set.

**Architecture:** The server decides. `DesignTicket::mayWritePay()` becomes a check on the new
grant alone, and create, accept and `PATCH /pay` all follow it. The app already draws its pay
controls from the server's `can_set_pay`; the two places that do not (the new-ticket form and the
accept prompt) are brought into line. The warning lives in the existing approval confirmation.

**Tech Stack:** Laravel 12 / PHPUnit (backend), Flutter + bloc (frontend).

**Spec:** the "Rules" section below. This plan replaces the "who writes it" rows of
[SERVICE-PAY-DESIGN §3](../../employees/SERVICE-PAY-DESIGN.md).

## Rules

The permission is `design_tickets.set_pay`, labelled «تحديد أجرة المصمم», in the group «تذاكر التصميم».

| Action | Today | After |
|---|---|---|
| Set the pay when creating a ticket | anyone who can create tickets | only with the permission |
| Set the pay when accepting a ticket | the designer accepting it | only with the permission |
| Change or clear it on an open ticket | whoever can create/edit, and the designer responsible | only with the permission |
| Change it on a closed ticket | nobody | nobody |
| Read the pay | whoever creates/edits or approves, and the designer | the same people, plus permission holders |

1. The migration gives the permission to **no role**. Admins have it automatically; the owner
   grants it from the roles screen.
2. A designer who is given the permission can set pay, their own included.
3. Create or accept **with** a pay but **without** the permission still succeeds, and the pay is
   ignored. Old app versions send it, and a designer must not be blocked from accepting a ticket.
4. `PATCH /design-tickets/{ticket}/pay` without the permission answers 403, as it does today for
   an outsider.
5. The warning shows when the pay was never set (`null`). A pay of `0` is a decision, so it gets
   no warning. The warning does not block: the reviewer can still approve.
6. Pay already on tickets stays. The suggested price is unchanged and never sets the pay itself.

**Out of scope:** the order's design fee, wallet entries, and who may approve a design.

## Global Constraints

- Code comments in English only; user-facing strings in Arabic (CLAUDE.md). Translate an Arabic
  comment to English when you change it.
- **No commits and no branches.** Leave changes uncommitted; the user commits.
- `PermissionName.php`, `app_permission.dart` and `Docs/openapi.json` already hold another
  session's uncommitted work. Add lines only; never revert or `git checkout` these files.
- Backend tests, from `backend/` in PowerShell, foreground, one run at a time:
  `php -d memory_limit=1G vendor/bin/phpunit <path>`. Never run `php artisan migrate`:
  the tests migrate their own database, and `.env` points at the dev database.
- Flutter is not on PATH: `C:\Users\ONYX\dev\flutter\bin\flutter.bat`, run from `frontend/`.
- No model changes, so do not run `build_runner`.
- The server is deployed before the app.

## Review Focus

1. **Old app, designer accepts and types an amount:** accepted, and the pay stays as it was, even
   when it was already 50. Test in Task 1.
2. **Designer whose role can also create/edit tickets** (both designer roles in the local database
   can): still cannot set pay on create or on their own ticket. Test in Task 1.
3. **Permission holder who cannot edit tickets:** sees the pay and can change it, on tickets they
   can open. Test in Task 1.
4. **Form without the permission, after picking a designer with a suggested price:** no field is
   shown and no pay is sent. Test in Task 2.
5. **Pay deliberately set to 0:** the normal confirmation, no warning. Test in Task 3.

---

### Task 1: The permission and the server rule

**Files:**
- Modify: `backend/app/Domain/Identity/Enums/PermissionName.php`
- Create: `backend/database/migrations/2026_12_21_100000_register_design_ticket_set_pay_permission.php`
- Modify: `backend/app/Domain/DesignTicket/Models/DesignTicket.php` (`mayReadPay`, `mayWritePay`)
- Modify: `backend/app/Domain/DesignTicket/Actions/AcceptDesignTicket.php`
- Modify: `backend/app/Application/Api/V1/Controllers/DesignTicketController.php` (`store`; `setPay` doc)
- Modify: `backend/app/Domain/Audit/AuditRestrictedAttributes.php`
- Modify: `backend/app/Application/Api/V1/Resources/UserResource.php` (`services`)
- Modify: `backend/routes/api.php` (comment above `design-tickets.pay` only)
- Test: `backend/tests/Feature/DesignTickets/DesignTicketPayTest.php`,
  `DesignTicketStatusChangedAtTest.php`, `backend/tests/Feature/EmployeeServices/EmployeeServicePriceTest.php`

**Interfaces:**
- Produces: `PermissionName::SetDesignTicketPay = 'design_tickets.set_pay'`; `can_set_pay` on a
  ticket is now true exactly when the ticket is open and the reader holds the grant, pool tickets
  included.

- [ ] **Step 1: Add the enum case, without using it yet**

`case SetDesignTicketPay = 'design_tickets.set_pay';` after `ReviewDesignTickets`, label
`'تحديد أجرة المصمم'`, and in the `'تذاكر التصميم'` group.

- [ ] **Step 2: Write the failing tests in `DesignTicketPayTest`**

| Test | Arrange / act | Assert |
|---|---|---|
| `test_a_creator_without_the_grant_raises_the_ticket_without_a_pay` | actor with View, Manage; `POST /design-tickets` with `designer_pay: '50'` | 201; stored `designer_pay` is null |
| `test_the_designer_responsible_cannot_change_the_pay` (replaces `..._can_change_the_pay`) | `designer()` on `ticketFor($designer)`; `setPay('70')` | 403; stored `50.00` |
| `test_a_designer_who_manages_tickets_still_cannot_change_their_pay` | actor with View, Accept, Submit, Manage, assigned to the ticket; `setPay('70')` | 403; stored `50.00` |
| `test_accepting_with_a_pay_but_no_grant_ignores_it` | `designer()` accepts a pool ticket with no pay, sending `'65'` | 200; status `in_progress`; stored null |
| `test_accepting_never_overwrites_a_pay_without_the_grant` | `designer()` accepts their ticket carrying 50, sending `'500'` | 200; stored `50.00` |
| `test_a_designer_holding_the_grant_states_the_pay_on_accepting` (replaces `test_whoever_takes_a_pool_ticket_can_state_the_pay`) | actor with View, Accept, Submit, SetDesignTicketPay sends `'65'` | 200; `data.designer_pay` is `65.00` |
| `test_the_grant_alone_reads_and_writes_the_pay` | actor with View, ViewAll, SetDesignTicketPay; GET, then `setPay('70')` | GET shows `50.00` and `can_set_pay` true; PATCH 200 with `70.00` |

In `EmployeeServicePriceTest`, add `test_the_designer_list_tells_a_pay_setter_the_price`: copy
`test_the_designer_list_tells_a_ticket_manager_the_price` with `SetDesignTicketPay` in place of
`ManageDesignTickets`. The pay setter needs the suggestion in the form.

- [ ] **Step 3: Run them and see them fail**

Run: `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/DesignTickets/DesignTicketPayTest.php`
Expected: the new tests fail on status or amount, except the "designer holding the grant" one,
which already passes.

- [ ] **Step 4: Implement the rule**

- `mayWritePay(?User $user): bool` returns `$user?->can(PermissionName::SetDesignTicketPay->value) === true`.
  The designer and `ManageDesignTickets` branches go.
- `mayReadPay()`: add `SetDesignTicketPay` to its `canAny` list. Keep everything else.
- `AcceptDesignTicket`: write `$pay` only when it is not null **and** `$ticket->mayWritePay($designer)`.
  Ignore it silently otherwise. Update the `@param $pay` doc.
- `DesignTicketController::store`: without the grant, `unset($data['designer_pay'])`, beside the
  existing `assigned_designer_id` rule and for the same reason.
- `AuditRestrictedAttributes`: add `SetDesignTicketPay` to the readers of `design_ticket.designer_pay`.
- `UserResource` `services`: add `SetDesignTicketPay` to its `canAny` list.
- `SetDesignTicketPay` (the action) needs no change: it already asks `mayWritePay()`.

- [ ] **Step 5: Write the migration**

Same shape as `*_register_wallet_below_zero_permissions.php`: `findOrCreate` in `up()`, delete in
`down()`, forget the permission cache in both. It grants the permission to no role.

- [ ] **Step 6: Bring the existing tests in line with the rule**

- `DesignTicketPayTest::manager()`: add `SetDesignTicketPay`.
- `test_the_pay_can_be_cleared` and the two "under the dialog" tests: the manager sets the pay,
  not the designer.
- `test_the_people_involved_read_the_pay`: the three amounts stay `50.00`; `can_set_pay` is now
  false for the designer and for the actor who only has Manage.
- `DesignTicketStatusChangedAtTest::test_a_message_reading_the_chat_...`: send the `/pay` request
  as an actor with View, ViewAll and SetDesignTicketPay.
- Do **not** add the grant to `DesignTicketTestCase::employee()` or `designer()`: they mirror real roles.

- [ ] **Step 7: Run the affected suites**

Run, one after the other: `tests/Feature/DesignTickets`, `tests/Feature/EmployeeServices`
Expected: all pass. If a test outside this plan fails, check whether it relied on the old rule
before changing it.

---

### Task 2: The app stops offering the pay without the permission

**Files:**
- Modify: `frontend/lib/core/permissions/app_permission.dart`
- Modify: `frontend/lib/features/design_tickets/presentation/views/design_ticket_form_page.dart`
- Modify: `frontend/lib/features/design_tickets/presentation/widgets/accept_ticket_prompt.dart`
- Modify: `frontend/lib/features/design_tickets/presentation/views/design_ticket_detail_page.dart` (`_editPay` doc only)
- Test: `frontend/test/features/design_tickets/design_ticket_form_page_test.dart`,
  `design_ticket_pay_screen_test.dart`

**Interfaces:**
- Consumes: `can_set_pay` from Task 1, already read as `DesignTicket.canSetPay`.
- Produces: `AppPermission.setDesignTicketPay('design_tickets.set_pay', 'تحديد أجرة المصمم')`.

- [ ] **Step 1: Add the `AppPermission` value** after `reviewDesignTickets`, and correct "Seven" to
  "Eight" in the comment above the group.

- [ ] **Step 2: Write the failing tests**

Form (`design_ticket_form_page_test.dart`):
- `without the grant the form has no pay field, and sends none`: sign in with
  `manageDesignTickets` and `assignDesignTickets`, pick a designer whose suggested price is `75`,
  send. Assert `payField()` finds nothing and `repository.sentPay` is null.
- `the pay written on the form travels with the request`: sign in with `setDesignTicketPay` too.

Accept (`design_ticket_pay_screen_test.dart`):
- `taking a ticket with no pay asks nothing about it without the grant`:
  `_ticket(canAccept: true)`, tap «قبول الطلب», no `TextFormField`; confirm; `wasAccepted` is true
  and `acceptedPay` is null.
- `taking a ticket with no pay asks for it, ...`: use `_ticket(canAccept: true, canSetPay: true)`.

- [ ] **Step 3: Run both files and see the two new tests fail**

Run: `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/design_tickets/design_ticket_form_page_test.dart test/features/design_tickets/design_ticket_pay_screen_test.dart`

- [ ] **Step 4: Implement**

- Form: `maySetPay = session.can(AppPermission.setDesignTicketPay)`. Without it, leave out the
  «أجرة المصمم» field and its spacing, and pass `designerPay: null` in `_save()`, whatever
  `_pickDesigner()` wrote into the controller.
- `confirmTicketAcceptance`: show the plain confirmation when
  `ticket.designerPay != null || !ticket.canSetPay`; otherwise the amount sheet, as today.
- The pencil on the ticket and the field in «تعديل الطلب» already follow `canSetPay`. No change.

- [ ] **Step 5: Run the folder**

Run: `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/design_tickets`
Expected: all pass.

---

### Task 3: The "pay not set" warning on approval

**Files:**
- Modify: `frontend/lib/features/design_tickets/presentation/widgets/review_version_sheet.dart`
- Modify: `frontend/lib/features/design_tickets/presentation/views/design_ticket_detail_page.dart` (`_review`)
- Test: `frontend/test/features/design_tickets/review_version_sheet_test.dart`,
  `design_ticket_pay_screen_test.dart`

**Interfaces:**
- Produces: `showReviewVersionSheet({..., ReviewPay? pay, bool payNotSet = false})`.

Exact copy when `payNotSet` is true, with `DialogSeverity.warning`:

| Part | Text |
|---|---|
| Title | `اعتماد بلا أجرة للمصمم؟` |
| Body | `لم تُحدَّد أجرة المصمم، فلن يدخل محفظته شيء. تُغلق التذكرة ويُحفظ التصميم في حساب الزبون. لا يمكن التراجع.` |
| Button | `اعتماد بلا أجرة` |

- [ ] **Step 1: Write the failing tests**

`review_version_sheet_test.dart` (give `open()` and `host()` a `payNotSet` argument):
- `a ticket whose pay was never set is confirmed with a warning`: tap «اعتماد التصميم»; title,
  body and button above are on screen.
- `the warning does not stop the approval`: tap «اعتماد بلا أجرة»; the answer's verdict is `approved`.
- `a ticket with no pay is confirmed as it always was` stays unchanged: it covers a pay of 0.

`design_ticket_pay_screen_test.dart`:
- Replace `with no pay the confirmation stays as it was, ...` with
  `with no pay set the confirmation warns, and says it saw none`: same arrange, expect the new
  title, tap «اعتماد بلا أجرة», `confirmedPay` is `'0'`.
- `a pay of zero is a decision and is not warned about`: `_ticket(pay: '0.00', canReview: true,
  versions: [_version])`; expect «اعتماد التصميم؟» and no «اعتماد بلا أجرة للمصمم؟».

- [ ] **Step 2: Run both files and see the new tests fail**

Expected: they fail to compile until `payNotSet` exists. That counts as the failure.

- [ ] **Step 3: Implement**

- Pass `payNotSet` through to `_ReviewSheet`. `_answer` takes an optional `DialogSeverity`
  (default `info`) and hands it to `showCustomDialog`. `_approve` picks the copy.
- `_review` in the detail page passes `payNotSet: ticket.designerPay == null`. This is safe
  because whoever can approve is always sent the pay, so `null` means "not set", not "hidden".

- [ ] **Step 4: Run the tests and the analyzer**

Run: `flutter.bat test test/features/design_tickets`, then `flutter.bat analyze lib/features/design_tickets lib/core/permissions`
Expected: all pass; no issues in the files changed.

---

### Task 4: Docs and the API spec

**Files:**
- Modify: `Docs/employees/SERVICE-PAY-DESIGN.md` (both tables in §3, and the suggested-price reader in §2)
- Modify: `Docs/design-tickets/DESIGN-TICKETS-BACKEND.md` (§5: `design_tickets.set_pay`, not seeded to «مصمم»)
- Modify: `Docs/changes/EMPLOYEE-WALLETS-AND-DESIGN-PAY.md` (who writes the pay; the pencil; the accept step; the approval warning; the checklist)
- Regenerate: `Docs/openapi.json`

- [ ] **Step 1: Update the three documents** to match the Rules table, in Arabic where the document
  is Arabic. Date the change 2026-12-21.
- [ ] **Step 2: Regenerate the spec** with `composer spec` from `backend/`. Check with `git diff`
  that `design_tickets.set_pay` was added and the other session's routes are still there.
- [ ] **Step 3: List the changed files and suggest commit messages** for the user:
  `feat(design-tickets): add a permission for setting the designer pay` (server) and
  `feat(design-tickets): hide the pay without the grant and warn on approval` (app).

---

## Going live

1. Deploy the server and run `php artisan migrate`.
2. **Straight away**, open the roles screen and give «تحديد أجرة المصمم» to whoever sets pay (for
   example `supervisor`). Until then only admins can set it. Do not give it to the designer roles.
3. Release the staff app.

Between steps 1 and 3, a designer on the old app is still asked for an amount when accepting a
ticket with no pay. The amount is ignored, so tell the designers.

## Phone checklist

- [ ] Designer accepts a ticket with no pay: no amount is asked for, and the ticket is theirs.
- [ ] Designer opens their ticket: they see the pay if one was set, and there is no pay pencil.
- [ ] Designer who can create tickets: the new-ticket form has no «أجرة المصمم» field.
- [ ] Supervisor with the permission: sets, changes and clears the pay.
- [ ] Approving with no pay: the warning shows, and approval still works.
- [ ] Approving with a pay of 50: «ويدخل 50 د.ل محفظة ...», as before.
- [ ] Approving with a pay of 0: the normal confirmation.
