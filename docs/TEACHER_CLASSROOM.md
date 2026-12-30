# Teacher live classroom (USYD-764, UX-TEACHER-006)

The design is web-only, so the native screen needs the owner's sign-off. It is
behind `teacher_classroom_v1`, off in production, where the web page stays.

PROPOSED contract: `get__v1_teacher_lessons__lessonId__session` (lesson,
learner label, provider, today's ayah range with the ones before and after,
and whether recording is allowed). Dev builds use sample data; there is no real
integration and no video provider.
