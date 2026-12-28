# Subscription journey (USYD-772)

Mobile subscription flow on **sample data**. Production stays safe: the
`checkout_v1` flag is off, every data source binds to `NOT_INTEGRATED`.

## Flag `checkout_v1`

Off in production, on in `FeatureFlags.designPreview()` (dev builds).
Tied to the owner decisions O-01 (waitlist only), O-02 (prices hidden) and
USYD-770 D1 (how the learner pays). Off means: no price, no Subscribe, no
Pay; the plan sheet says “Available soon” and offers “Notify me”.

With the flag off (USYD-784), even if a server sent everything:

* plan cards on Today and `/plans` show the price's empty slot, not a price;
* My subscription, the review step and the welcome step show “Available soon”;
* the review step holds no times and asks for no quote;
* the welcome never says “subscribed” before the server has settled (not
  while loading, after a failure or while it is still processing).

“Change your plan” on the plan lists still opens the web page placeholder.
Tests: `checkout_off_test.dart` (screens) and `production_bindings_test.dart`
(every journey call fails with `NOT_INTEGRATED` in a production build). What
must happen before the flag goes on:
[SUBSCRIPTION_RELEASE_CHECKLIST.md](SUBSCRIPTION_RELEASE_CHECKLIST.md).

## Money rules

The app never computes a price, tax, saving or refund. It formats the
integer minor units the server sends. Sample prices carry the Sample tag and
are **not** approved.

## Built so far

| Step | Ticket | What |
| --- | --- | --- |
| 1 Plan | USYD-773 | Plan sheet: term switcher, price, per lesson, saving, VAT note, renewal and policy text; states: checkout off, country not served, kids/minor, signed out, ready. `/plans/:planId` opens the sheet. |
| 3 Schedule | USYD-775 | Weekdays and a time each (the plan sets how many), start date, every date of the first cycle in the learner's and the teacher's time, DST gap/overlap notes, busy dates with nearest free times, single-date swap, "no room" state, zone change recomputes. Pure-Dart `SchedulePlanner`. "Pick times later" waits for USYD-770 D2. |
| 4 Hold and quote | USYD-776 | Every chosen time is held on Continue; the countdown and the server's expiry; partial hold, taken, expired and re-hold; the server's quote (merchant, subtotal, discount, tax, total, validity); a changed total needs a new agreement; Pay opens only after the agreements. The hold length is the server's (D3 is undecided; the sample uses 10 minutes). Idempotency-Key on every write. |
| 7 My subscription | USYD-779 | `/settings/subscription` (UX-LEARNER-029): one status card per server state (none, pending payment, active, renewal due soon, past due, cancelled, expired), the credit wallet (every balance and every reason), payments with a detail sheet, invoices and receipts, and “Contact support” for change or cancel. Read-only. |

`SubscribeDraft` keeps the chosen plan and term for the teacher and schedule
steps (USYD-775).

## Ports (PROPOSED, USYD-771)

`SubscriptionRepository.getCatalog`, `joinWaitlist`. Production binding:
`PendingSubscriptionRemoteDataSource` (NOT_INTEGRATED).

## Not decided here

* USYD-770 D5 (change plan while subscribed): the sheet shows “Contact
  support” for other plans until the owner decides.
* The plans list behind the sheet (USYD-761) hid nothing from a child; that is
  closed in USYD-783 (see Minors below).

## My subscription (USYD-779)

* **Entry:** Profile and settings → Subscription, only while `checkout_v1` is
  on and never for teachers. Kids and teachers are sent home by the route
  guard, and the screen blocks itself too. The Today banner, Notifications
  and the S6 receipt link are not built yet (they need their own screens:
  760 and 778).
* **The server names every judgment:** the status, “expiring soon” and its
  date, refund eligibility and whether the learner may subscribe again. The
  app does no date math to decide “due soon” or “past due”.
* **No card data:** a payment carries only a method label the server wrote and
  the provider reference. There is no card or last-4 field.
* **Invoices:** the list holds no link. Opening one asks for a fresh signed
  link (G7) and opens it outside the app, `https` only. Sharing uses the system
  viewer's own share action; a share sheet inside the app needs `share_plus`,
  which is not a dependency yet.
* **Offline:** the last good view lives in the open screen only (nothing is
  written to disk, so nothing can leak across accounts; USYD-74's
  account-scoped storage is still a draft). A failed refresh keeps it and
  shows “as of …”, with every action off.
* **Placeholders, on purpose:** “Check payment” on a pending payment opens
  the welcome (USYD-778), which says “Setting up your lessons…” until the
  server confirms; the pay screen itself is USYD-777 (parked). Pay now and
  Manage renewal were built in USYD-780, and Request a refund in USYD-782.
  Change or cancel goes to support until the owner decides D5 and D6, so no
  G8 operation is called.
* **Ports (PROPOSED, USYD-771 G6, G7):** `BillingRepository.getSummary`,
  `getWallet`, `getPayments`, `getInvoices`, `getInvoiceLink`. The operation
  ids are proposals: this repository holds no OpenAPI file to check which of
  the payment and checkout reads already exist (USYD-366, 368, 480). Production
  binding: `PendingBillingRemoteDataSource` (NOT_INTEGRATED).

## Renewal (USYD-780)

* **Auto-renew:** the switch lives on My subscription and moves only after the
  server confirms. Turning it on or off first asks the server for a preview
  (what happens, at what price) and the learner consents to that preview. A
  changed preview needs consent again.
* **Price change blocks the app:** a learner with a pending price change sees
  the notice before anything else on every launch until they accept or turn
  renewal off. It is not shown to teachers, Kids or a limited child, and only
  with `checkout_v1`. If the server cannot be reached the app stays usable
  (fail open) and asks again next launch. “Change plan” is offered only when
  the server says so (D5); it leaves the notice for this launch and does not
  answer it.
* **Renew now / Pay now:** from Past due, and from Renewal due soon when the
  learner completes the renewal, shows the server's new quote (total and how long it
  holds). The pay button is off until the pay step (USYD-777, parked) exists.
  The app never works out a price.
* **Resubscribe:** from Expired or Cancelled, only when the server allows it
  (`canResubscribe`). The server's offer fills the plan, the teacher and the
  zone; the weekly times are kept only when the server says they are still
  free, otherwise the schedule builder opens on an empty week.
* **Idempotency:** one key per decision, reused on retry, replaced when the
  preview or price the learner agreed to changes. `PREVIEW_CHANGED` and
  `PRICE_CHANGED` conflicts show the new terms for a fresh decision.
* **Not built:** push reminders before renewal and on a failed charge
  (USYD-257, 760, gap G13), the Today past-due banner, next-term lessons
  (G12) and the pay step (USYD-777).
* **Ports (PROPOSED, USYD-771):** `RenewalRepository.getRenewal`,
  `previewAutoRenew`, `setAutoRenew` (USYD-480 `setRenewalConsent`),
  `answerPriceChange`, `getRenewalQuote` (USYD-411). Production binding:
  `PendingRenewalRemoteDataSource` (NOT_INTEGRATED).

## Refund requests (USYD-782)

* **Where:** a payment's detail on My subscription. The “Request a refund”
  button shows only when the server marks the payment eligible. For another
  paid payment, “Can I get a refund?” opens the server's reason and Contact
  support.
* **Steps:** a reason from the server's list and an optional note → the
  server's preview (amount, deduction, what happens to credits and booked
  lessons, how long it takes) → confirm. The app adds up nothing.
* **One open request per payment:** a payment that already has a request
  shows where that request is instead of a new form. If a second request
  races in (`ALREADY_REQUESTED`) the existing one is shown.
* **Statuses:** requested, under review, approved, rejected (with the server's
  reason), paid out (with the date and the method label). They show on the
  payment and in its row on My subscription.
* **Idempotency:** one key per decision (preview, reason and note), reused on
  retry. A different reason or note, or a preview that moved
  (`PREVIEW_CHANGED`), is a new decision with a new key.
* **Minors:** when the server says the account is a child's, the sheet tells
  the learner only a guardian can ask (O-04; the guardian screens, S11, are
  not built).
* **Not built:** push on each status change (USYD-771 G13); the store-refund
  link if D1 ends up as in-app purchase; the Contact support link opens the
  support page (USYD-763 is the screen that will own it).
* **Ports (PROPOSED, USYD-771 G9, G13):** `RefundRepository.getRefunds`,
  `getRefundForm`, `previewRefund`, `requestRefund` (USYD-495). Production
  binding: `PendingRefundRemoteDataSource` (NOT_INTEGRATED).

## Activation (USYD-778)

* **When:** once the server confirms the payment. Only the server's confirmed
  status activates anything; there is no unlock while a payment is pending.
  Until the pay step (USYD-777) exists, “Check payment” on a pending payment
  is the way in (`/subscribe/welcome`). Adult learners only: Kids and teachers
  are sent home by the route guard.
* **What it shows:** plan and term, the renewal date (or the end date when
  auto-renew is off), the credits added, the booked lessons, and a countdown
  to the first one (in days, from the server's start time).
* **Outcomes:**
  * all booked: the full list;
  * partial (a hold expired during a slow webhook): the booked ones, “N lessons
    still to book; your credits are safe”, and **Book them**, which fills the
    plan and teacher and opens the schedule on a free week (USYD-771 G5). The
    schedule is not limited to “just those N” yet;
  * credits first (D2): no dates, **Book your first lesson**;
  * still processing: “Setting up your lessons…” with Retry, never blank.
* **Calendar:** “Add all to calendar” and one tap per lesson, through a
  `LessonCalendar` port. No calendar plugin is a dependency yet and the
  permission screens (USYD-760) are not built, so production binds an
  *unavailable* calendar that says so and never pretends to add anything.
  Denied shows a note and **Open settings**. Needs an owner/tech decision on
  the plugin and its Android/iOS permission text before it can be switched on.
* **Receipt:** opens My subscription (the payment detail needs a payment
  deep-link, not built).
* **Not built:** Today and Schedule picking up the new lessons, the teacher
  chat “booked” message (USYD-765) and the inbox entry (USYD-760): they come
  from the server's bookings (`get_bookings`) and its events, so the app adds
  nothing locally. The celebration is one check that settles in and stays
  still when animations are off.
* **Ports (PROPOSED, USYD-771 G5):** `ActivationRepository.getActivation`.
  Production binding: `PendingActivationRemoteDataSource` (NOT_INTEGRATED).

## Minors (USYD-783)

A **child** is the Kids profile *or* a minor learner in limited mode (O-04).
`isChildAccount(session, mode)` is the one answer every money surface asks. It
never sits behind a feature flag: hiding money from a child fails safe.

* **Never built for a child:** My subscription, the schedule step, the review
  step and the welcome step. The route guard sends a child home for billing
  and every `/subscribe/*` path; `ChildMoneyGate` is the second lock: it does
  not build the screen at all, so nothing loads, holds or quotes.
* **Plans:** no price pill, no price in the screen-reader label, no “Change
  your plan”; the plan sheet shows “Ask your guardian”. `PlanPriceText` draws
  nothing for a child even if a caller forgets to hide it.
* **Settings:** the Subscription row is not shown.
* **Test:** `child_lockdown_test.dart` runs every money route and both locks
  alone, for a Kids profile and for a limited minor.
* **Fiqh consultation (USYD-795):** the same rule. `/consultation/*` sends a
  child (and a teacher) home, `ConsultationGate` is the second lock, the Home
  section is not shown, and without `fiqh_consultation_v1` the routes do not
  exist. Test: `consultation_lockdown_test.dart`.

### A guardian and a child

Fixtures only (dev flavor), behind `guardianConsentV1`.

* **Buying for a child (`/plans`):** “Buying for” picks the learner. A child
  without an approved `lessons` consent cannot be picked, and the hold carries
  `learnerId`. The journey ends at the server's quote (paying is USYD-777).
* **A child's billing (My subscription):** “Showing billing for” changes whose
  status, credits, payments, invoices, renewal and refunds are read. Looking
  does not change whom a purchase is for; “See plans” and “Resubscribe” set it
  to the viewed learner first. An offer naming anyone else is not prefilled.
* **After a withdrawal (PROPOSED, O-04):** the child's records stay readable.
  Refunds, invoices and turning auto-renew **off** stay available; buying,
  paying, resubscribing, accepting a new price and turning auto-renew **on** are
  hidden. The server
  has the last word.
* **Gaps (USYD-771):** reading a child's billing, renewal and refunds needs a
  `learnerId` on those reads; there is no child activation read, so a child's
  pending payment has no action; no guardian grant-consent operation.

## Trying the journey on sample data (USYD-784)

The dev menu has, under “Sample account”: a new learner, an active
subscriber, past due, expired, a guardian with two children and a Kids child.
An account sets the sample subscription; the lessons on Today and Schedule and
the plan marks on Today are the same samples for all of them. The clock can be
moved forward 11 or 16 minutes, so a hold or a quote runs out without waiting.
The dev sample server does not link its parts: what you pick on the schedule
is not what the welcome or Schedule list.

| Case | Test |
| --- | --- |
| New learner: plan → teacher → times → hold → quote → agreements | `journey_test.dart` |
| Welcome → cancel in time → credit back → refund request | `journey_test.dart` |
| Hold expiry; partial booking after a slow confirm; credits first | `journey_test.dart` |
| Quote expiry with a new price | `checkout_review_test.dart` |
| Price change → accept; past due → pay now | `price_change_gate_test.dart`, `renewal_test.dart` |
| A child never sees money; a guardian buys for a child | `child_lockdown_test.dart`, `child_purchase_test.dart` |
| A guardian refuses consent | `guardian_invitation_test.dart`, `ask_guardian_test.dart` |

After the payment, the tests start from a test-only “the server confirmed”
state: no screen can reach it, and the app never claims a payment itself.

Not covered, because the app has nothing to test yet: paying, decline and
retry, pending then success or failure, restart during payment (USYD-777);
a reassigned teacher losing access, and chat staying closed until a teacher is
assigned (the server's rules, USYD-771).
