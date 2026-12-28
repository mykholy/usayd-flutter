# Fiqh consultation (USYD-795)

Sample data only, behind `fiqh_consultation_v1` (on in dev preview, off in
production; not in FEATURE_FLAGS.csv yet). Adult learners and teachers only: a
child never reaches it, and without the flag the learner routes do not exist.

## Built

* **Learner:** Home section, teacher list, length/day/hour with a hold, review
  and sample payment, “My consultations” (upcoming and past by the server's
  status; cancel only when the server allows it).
* **Teacher:** “Consultation requests” on Today, the in-app notice of a paid
  booking: first name, time in the teacher's zone, length, question, and
  Accept/Decline when the server asks for an answer. An unpaid hold is never
  listed. Push delivery belongs to the backend.

## Ports (PROPOSED, USYD-796)

`ConsultationRepository` and `TeacherConsultationRepository`. Production binds
`Pending*` data sources (NOT_INTEGRATED).

## Not built

* **Join:** the lesson join works with a lesson id; consultations have none,
  and the channel is undecided (F8).
* **Add to calendar.**
* **Idempotency-Key on hold and pay:** USYD-796 requires it; the learner port
  does not carry it yet.

## Open owner decisions (USYD-808)

F1 who may give consultations · F2 ruling disclaimer wording · F3 lengths and
prices · F4 payment method and plans · F5 teacher accept or auto-confirm ·
F6 cancellation, refund, no-show · F7 minors · F8 channel and recording ·
F9 question privacy.

## Before turning the flag on

1. F1–F9 decided and the copy reviewed (all strings are COPY-PENDING).
2. USYD-796 contract approved and integrated, with its negative policy tests.
3. Real payment (USYD-770 D1); the app handles no card data.
4. Independent review of the child lock.
