part of '../app_router.dart';

/// Full-screen and pushed routes outside the tab shells. The chat routes
/// exist only with `chatV1`.
List<RouteBase> _rootRoutes(
  GlobalKey<NavigatorState> root,
  FeatureFlags flags,
) => [
  _screen(AppRoute.splash, 'UX-MOBILE-000', (_) => const SplashScreen()),
  _screen(AppRoute.appGate, 'UX-APP-GATE', (_) => const AppGateScreen()),
  _screen(
    AppRoute.onboarding,
    'UX-ONBOARDING-001',
    (_) => const OnboardingScreen(),
  ),
  _screen(AppRoute.auth, 'UX-MOBILE-001', (_) => const LoginScreen()),
  _screen(AppRoute.register, 'UX-AUTH-001', (_) => const RegisterScreen()),
  ..._helpAndAccountRoutes(root, flags),
  if (flags.accountRecoveryV1)
    _screen(AppRoute.recover, 'UX-AUTH-004', (_) => const RecoveryScreen()),
  _screen(
    AppRoute.verify,
    'UX-AUTH-001-OTP',
    (s) => OtpScreen(contact: s.uri.queryParameters['contact'] ?? ''),
  ),
  _screen(
    '/lesson/:id/classroom',
    'UX-MOBILE-003',
    (s) => ClassroomScreen(lessonId: s.pathParameters['id']!),
    parent: root,
  ),
  if (flags.teacherClassroomV1)
    _screen(
      '/teacher/lesson/:lessonId/classroom',
      'UX-TEACHER-006',
      (s) => TeacherClassroomScreen(lessonId: s.pathParameters['lessonId']!),
      parent: root,
    ),
  _screen(
    '/exam/:attemptId',
    'UX-MOBILE-007',
    (s) => ExamScreen(attemptId: s.pathParameters['attemptId']!),
    parent: root,
  ),
  _screen(
    '/profiles/teacher/:id',
    'UX-MOBILE-017',
    (s) => TeacherProfileScreen(
      teacher: switch (s.extra) {
        final FeaturedTeacher t => t,
        _ => null,
      },
    ),
    parent: root,
  ),
  // Only with the flag: a deep link cannot open the journey without it.
  if (flags.fiqhConsultationV1) ...[
    _screen(
      AppRoute.consultation,
      'UX-MOBILE-019',
      (_) => const ConsultationGate(child: ConsultationTeachersScreen()),
      parent: root,
    ),
    _screen(
      AppRoute.consultationMine,
      'UX-MOBILE-019-MINE',
      (_) => const ConsultationGate(child: ConsultationMineScreen()),
      parent: root,
    ),
    _screen(
      AppRoute.consultationPay,
      'UX-MOBILE-019-PAY',
      (s) => ConsultationGate(
        child: ConsultationPayScreen(
          hold: switch (s.extra) {
            final ConsultationHold h => h,
            _ => null,
          },
        ),
      ),
      parent: root,
    ),
    _screen(
      AppRoute.consultationDone,
      'UX-MOBILE-019-DONE',
      (s) => ConsultationGate(
        child: ConsultationDoneScreen(
          consultation: switch (s.extra) {
            final Consultation c => c,
            _ => null,
          },
        ),
      ),
      parent: root,
    ),
    _screen(
      '/consultation/:teacherId',
      'UX-MOBILE-019-BOOK',
      (s) => ConsultationGate(
        child: ConsultationBookingScreen(
          teacherId: s.pathParameters['teacherId']!,
        ),
      ),
      parent: root,
    ),
  ],
  _screen(
    AppRoute.plans,
    'UX-MOBILE-018',
    (_) => const PlansScreen(),
    parent: root,
  ),
  _screen(
    '/plans/:planId',
    'UX-MOBILE-018-PLAN',
    (s) => PlansScreen(openPlanId: s.pathParameters['planId']),
    parent: root,
  ),
  _screen(
    AppRoute.subscribeSchedule,
    'UX-MOBILE-018-SCHEDULE',
    (_) => const ChildMoneyGate(child: ScheduleBuilderScreen()),
    parent: root,
  ),
  _screen(
    AppRoute.subscribeReview,
    'UX-MOBILE-018-REVIEW',
    (_) => const ChildMoneyGate(child: CheckoutReviewScreen()),
    parent: root,
  ),
  _screen(
    AppRoute.subscribeConfirm,
    'UX-MOBILE-018-CONFIRM',
    (s) => ChildMoneyGate(
      child: PaymentConfirmScreen(
        quoteId: s.extra as String?,
        paymentId: s.uri.queryParameters['payment'],
      ),
    ),
    parent: root,
  ),
  _screen(
    AppRoute.subscribeWelcome,
    'UX-MOBILE-018-WELCOME',
    (_) => const ChildMoneyGate(child: ActivationScreen()),
    parent: root,
  ),
  if (flags.competitionNativeV1)
    _screen(
      '/competitions/:competitionId',
      'UX-LEARNER-021',
      (s) => CompetitionDetailScreen(
        competitionId: s.pathParameters['competitionId']!,
      ),
      parent: root,
    ),
  if (flags.competitionNativeV1)
    _screen(
      AppRoute.competitionAppeal,
      'UX-LEARNER-025',
      (_) => const AppealScreen(),
      parent: root,
    ),
  if (flags.revisionV1)
    _screen(
      AppRoute.revision,
      'UX-LEARNER-014',
      (_) => const RevisionScreen(),
      parent: root,
    ),
  if (flags.bookingV1)
    _screen(
      AppRoute.assessment,
      'UX-LEARNER-004',
      (s) => AssessmentScreen(teacherId: s.uri.queryParameters['teacher']),
      parent: root,
    ),
  if (flags.bookingV1)
    _screen(
      '/book/:teacherId',
      'UX-LEARNER-008',
      (s) => BookingScreen(teacherId: s.pathParameters['teacherId']!),
      parent: root,
    ),
  _screen(
    AppRoute.teachers,
    'UX-MOBILE-016',
    (_) => const TeachersScreen(),
    parent: root,
  ),
  _screen(
    AppRoute.appStyle,
    'UX-MOBILE-012',
    (_) => const AppStyleScreen(),
    parent: root,
  ),
  _screen(
    AppRoute.billing,
    'UX-LEARNER-029',
    (_) => const ChildMoneyGate(child: BillingScreen()),
    parent: root,
  ),
  _screen(
    AppRoute.region,
    'UX-GLOB-017',
    (_) => const RegionScreen(),
    parent: root,
  ),
  if (flags.guardianConsentV1)
    _screen(
      AppRoute.guardianChildren,
      'UX-JR-02-FAMILY',
      (s) => const GuardianFamilyScreen(),
      parent: root,
    ),
  if (flags.guardianConsentV1)
    _screen(
      AppRoute.guardianInvitationPath,
      // The route name is the screen id only: the token never reaches
      // analytics or crash breadcrumbs.
      'UX-JR-02',
      (s) => GuardianInvitationScreen(token: s.pathParameters['token']!),
      parent: root,
    ),
  if (flags.chatV1) ...[
    _screen(
      AppRoute.messages,
      'UX-CHAT-001',
      (_) => const InboxScreen(),
      parent: root,
    ),
    _screen(
      '${AppRoute.messages}/:id',
      'UX-CHAT-002',
      (s) => ChatThreadScreen(conversationId: s.pathParameters['id']!),
      parent: root,
    ),
  ],
  _screen(
    '/web/:destination',
    'WEB-FALLBACK',
    (s) => WebFallbackScreen(
      destination: WebDestination.parse(s.pathParameters['destination']),
    ),
    parent: root,
  ),
];
