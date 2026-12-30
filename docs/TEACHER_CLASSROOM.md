# Teacher live classroom (USYD-764, UX-TEACHER-006)

The design is web-only, so the native screen needs the owner's sign-off. It is
behind `teacher_classroom_v1`, off in production, where the web page stays.

PROPOSED contract: `get__v1_teacher_lessons__lessonId__session` (lesson,
learner label, provider, today's ayah range with the ones before and after,
and whether recording is allowed). Dev builds use sample data; there is no real
integration and no video provider.

## Screen

`/teacher/lesson/:lessonId/classroom`, teachers only. Ending the lesson puts the
marks, notes and homework into the local report draft. A marked segment starts
as “needs strengthening” (editable); nothing is set to verified and attendance
is left to the teacher. `LessonReportRequest` has homework tasks but the report
form has no field for them, so the homework draft goes into the note.
