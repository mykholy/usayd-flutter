# Booking a lesson (USYD-761, UX-LEARNER-008)

Behind `booking_v1`, off in production, where "Book" keeps opening the web:
native booking was web-only in the design and needs the owner's sign-off.
Dev builds use sample data; production binds a data source that reports
`NOT_INTEGRATED`.

Proposed operations: booking options (USYD-464), slots (USYD-415), create
booking (USYD-358). The app never decides whether a slot is free, what a
lesson costs in credits or what the cancellation rules are.

No prices and no payment UI: without credits the app sends the learner
elsewhere.

Screen: `/book/:teacherId` — type and time, review, done. Book on the teacher
profile opens it; Book on the schedule opens the teachers list first.

Teachers list (UX-MOBILE-016): search, filters (specialty, gender, language,
free this week), next free time and Book, only with `booking_v1`. The fields are
proposed (USYD-346, 347). No ratings or lesson counts: the approved design
excludes them, so adding them is an owner decision.

Plans (UX-MOBILE-018): compare and common questions under the cards, with
`checkout_v1`. The questions are sample text; the answers are the owner's.
Price per lesson is not shown: the app does not work out prices.
