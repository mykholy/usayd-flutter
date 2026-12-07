# Subscription journey (USYD-772)

Mobile subscription flow on **sample data**. Production stays safe: the
`checkout_v1` flag is off, every data source binds to `NOT_INTEGRATED`.

## Flag `checkout_v1`

Off in production, on in `FeatureFlags.designPreview()` (dev builds).
Tied to the owner decisions O-01 (waitlist only), O-02 (prices hidden) and
USYD-770 D1 (how the learner pays). Off means: no price, no Subscribe, no
Pay; the plan sheet says “Available soon” and offers “Notify me”.

## Money rules

The app never computes a price, tax, saving or refund. It formats the
integer minor units the server sends. Sample prices carry the Sample tag and
are **not** approved.

## Built so far

| Step | Ticket | What |
| --- | --- | --- |
| 1 Plan | USYD-773 | Plan sheet: term switcher, price, per lesson, saving, VAT note, renewal and policy text; states: checkout off, country not served, kids/minor, signed out, ready. `/plans/:planId` opens the sheet. |
| 3 Schedule | USYD-775 | Weekdays and a time each (the plan sets how many), start date, every date of the first cycle in the learner's and the teacher's time, DST gap/overlap notes, busy dates with nearest free times, single-date swap, "no room" state, zone change recomputes. Pure-Dart `SchedulePlanner`. "Pick times later" waits for USYD-770 D2. |

`SubscribeDraft` keeps the chosen plan and term for the teacher and schedule
steps (USYD-775).

## Ports (PROPOSED, USYD-771)

`SubscriptionRepository.getCatalog`, `joinWaitlist`. Production binding:
`PendingSubscriptionRemoteDataSource` (NOT_INTEGRATED).

## Not decided here

* USYD-770 D5 (change plan while subscribed): the sheet shows “Contact
  support” for other plans until the owner decides.
* The plans list behind the sheet (USYD-761) still shows its own sample
  prices to Kids; that is closed in USYD-783 (minors).
