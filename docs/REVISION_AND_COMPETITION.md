# Revision, competition details and appeal (USYD-762)

Revision (UX-LEARNER-014): `/revision`, behind `revision_v1`, off in
production where "Review now" keeps opening the web. Proposed operations
USYD-354 and USYD-355; production reports `NOT_INTEGRATED`. The ayahs are the
reader placeholder (O-06). Recitation evidence is not built (`recording_v1`,
O-05). The self-check is not teacher-verified evidence.

Competition details (UX-LEARNER-021): `/competitions/:id`, behind
`competition_native_v1`, off in production. Proposed operations. No prizes
(O-07). A child asks the guardian to register them (O-04).

Result appeal (UX-LEARNER-025): `/competition-appeal`, same flag. A reason,
details, a confirmation and the status timeline. No attachment: no upload is
approved. A child asks the guardian.
