/// Route paths (§7.1). Screen IDs live in route metadata for analytics.
abstract final class AppRoute {
  static const splash = '/splash';

  /// Force update or maintenance (USYD-755); every route leads here while
  /// the app status gate is closed.
  static const appGate = '/app-gate';
  static const onboarding = '/onboarding';
  static const auth = '/auth';
  static const register = '/auth/register';
  static const verify = '/auth/verify';

  /// Password recovery (UX-AUTH-004), behind `account_recovery_v1`.
  static const recover = '/auth/recover';

  /// Help centre (UX-PUBLIC-011), behind `support_v1`.
  static const support = '/support';
  static const supportNew = '/support/new';
  static String supportTicket(String id) => '/support/tickets/$id';
  static String verifyContact(String contact) =>
      Uri(path: verify, queryParameters: {'contact': contact}).toString();

  // Learner — Professional shell.
  static const home = '/home';
  static const coach = '/coach';
  static const memory = '/memory';
  static const schedule = '/schedule';
  static const competition = '/competition';
  static const settings = '/settings';

  // Shared pushed / full-screen.
  static const appStyle = '/settings/app-style';
  static const region = '/settings/region';

  /// Notification preferences (USYD-760), behind `notificationsV1`.
  static const notificationSettings = '/settings/notifications';

  /// Device permissions and privacy (USYD-760), behind `privacySettingsV1`.
  static const permissions = '/settings/permissions';
  static const privacy = '/settings/privacy';

  /// My subscription and billing (USYD-779). Learners only, behind
  /// `checkoutV1`; Kids and teachers are sent home by the route guard.
  static const billing = '/settings/subscription';
  static String classroom(String lessonId) => '/lesson/$lessonId/classroom';
  static String exam(String attemptId) => '/exam/$attemptId';

  /// Teacher profile (UX-MOBILE-017). Not under `/teacher`, which is the
  /// teacher-role shell.
  static String teacherProfile(String teacherId) =>
      '/profiles/teacher/$teacherId';

  /// All plans (UX-MOBILE-018) and all featured teachers (UX-MOBILE-016).
  static const plans = '/plans';

  /// A link to one plan: the plans screen with that plan's sheet open.
  static String plan(String planId) => '/plans/$planId';

  /// Fiqh consultation (USYD-795): teacher list and the booking of one.
  static const consultation = '/consultation';
  static String consultationBook(String teacherId) =>
      '/consultation/$teacherId';
  static const consultationMine = '/consultation/mine';
  static const consultationPay = '/consultation/pay';
  static const consultationDone = '/consultation/done';
  static const teachers = '/teachers';

  /// Today's revision (UX-LEARNER-014), behind `revision_v1`.
  static const revision = '/revision';

  /// Appeal of a result (UX-LEARNER-025), behind `competition_native_v1`.
  static const competitionAppeal = '/competition-appeal';

  /// One competition (UX-LEARNER-021), behind `competition_native_v1`.
  static String competitionDetail(String id) => '/competitions/$id';

  /// Book a lesson with a teacher (UX-LEARNER-008), behind `booking_v1`.
  static String book(String teacherId) => '/book/$teacherId';

  /// The free first assessment (USYD-774), behind `booking_v1`.
  static const assessment = '/assessment';

  /// Subscription journey (USYD-772): the weekly schedule of the plan.
  static const subscribeSchedule = '/subscribe/schedule';

  /// Hold, quote and agreement before paying (USYD-776).
  static const subscribeReview = '/subscribe/review';

  /// Waiting for the server's answer about a payment (USYD-777). The quote
  /// to pay travels as `extra`, so a link alone never starts a payment.
  static const subscribeConfirm = '/subscribe/confirm';

  /// “You're subscribed”: what the confirmed payment turned into (USYD-778).
  static const subscribeWelcome = '/subscribe/welcome';
  static String web(WebDestination d) => '/web/${d.name}';

  /// The guardian opens an invitation by link (USYD-488). The token is a
  /// secret: it is never a route name, and never sent to telemetry.
  static const guardianInvitationPath = '/guardian/invitation/:token';
  static String guardianInvitation(String token) =>
      '/guardian/invitation/$token';

  /// The guardian's children and what they agreed to (USYD-783).
  static const guardianChildren = '/guardian/children';

  /// The inbox behind the bell (USYD-760), behind `notificationsV1`.
  static const notifications = '/notifications';

  /// Learner–teacher chat (USYD-756), behind `chatV1`.
  static const messages = '/messages';
  static String chatThread(String conversationId) =>
      '$messages/$conversationId';

  // Teacher shell.
  static const teacher = '/teacher';
  static String teacherReport(String lessonId) => '/teacher/report/$lessonId';

  /// The teacher's live lesson (UX-TEACHER-006), behind
  /// `teacher_classroom_v1`.
  static String teacherLive(String lessonId) =>
      '/teacher/lesson/$lessonId/classroom';
  static const teacherReportDue = '/teacher/report/due';
  static const teacherSettings = '/teacher/settings';

  // Kids shell.
  static const kidsToday = '/kids/today';
  static const kidsPath = '/kids/path';
  static const kidsStars = '/kids/stars';
  static const kidsMe = '/kids/me';

  static const proShell = {
    home,
    coach,
    memory,
    schedule,
    competition,
    settings,
  };
}

/// Web-only destinations linked from the mobile design. Opened as an
/// in-app placeholder (no WebView to unknown URLs).
enum WebDestination {
  signup('UX-AUTH-001'),
  passwordRecovery('UX-AUTH-004'),
  booking('UX-LEARNER-008'),
  revision('UX-LEARNER-014'),
  competitionDetail('UX-LEARNER-021'),
  competitionAppeal('UX-LEARNER-025'),
  teacherClassroom('UX-TEACHER-006'),
  teacherSignIn('UX-TEACHER-001'),
  support('UX-PUBLIC-011'),
  plans('UX-MOBILE-018'),
  teachers('UX-MOBILE-016');

  const WebDestination(this.screenId);

  final String screenId;

  static WebDestination? parse(String? name) {
    for (final d in values) {
      if (d.name == name) return d;
    }
    return null;
  }
}
