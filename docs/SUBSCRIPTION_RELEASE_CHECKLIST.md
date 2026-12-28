# Turning on the subscription journey: owner checklist (USYD-784)

`checkout_v1` stays off in production until every box here is ticked. Ticking a
box needs a link to the decision or the evidence. Nothing here is approved by
being in this file. Store uploads have their own list in
[RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md); how the journey behaves is in
[SUBSCRIPTION.md](SUBSCRIPTION.md).

## Owner decisions and approvals

- [ ] USYD-770 decisions answered, **D1 (how the learner pays) first**.
- [ ] Apple and Google store policy for this way of paying confirmed in writing.
- [ ] O-01 (waitlist), O-02 (prices) and O-04 (minors and guardian consent)
      signed off for each launch market.
- [ ] Independent review of the child money lock and the guardian consent flow
      (USYD-783), including the proposed rule for a withdrawn consent.
- [ ] Every `COPY-PENDING` text of the journey reviewed in Arabic and English.
- [ ] Design sign-off.

## Contracts and backend

- [ ] USYD-771 gaps resolved.
- [ ] Contracts approved (USYD-92, USYD-99).
- [ ] Each production data source replaced by a real one, one at a time, with
      its negative policy tests. Until then it keeps failing with
      `NOT_INTEGRATED` (`test/unit/core/production_bindings_test.dart`).

## Still to build

- [ ] The pay step (USYD-777): payment provider, success, decline and retry,
      pending then success or failure, restart during payment.
- [ ] The journey tests that need it (USYD-784).
- [ ] A real device calendar, or the “Add to calendar” actions stay
      unavailable.

## Verification before the flag goes on

- [ ] Return links from the payment provider verified on a real iPhone and a
      real Android phone.
- [ ] J05 (USYD-713) run on staging with the real provider's test mode.
- [ ] A production build with the flag off shows no price, Pay, Subscribe or
      refund (`test/widget/subscription/checkout_off_test.dart` is green).

## Separate switches

`checkout_v1` does not cover these. Each has its own decision:

- `lesson_changes_v1`: cancel, reschedule, makeup and credits (O-02, D4, D5,
  D13).
- `guardian_consent_v1`: a guardian buying for a child (O-04, O-05).
- `fiqh_consultation_v1`: consultation prices and payment (USYD-808).
