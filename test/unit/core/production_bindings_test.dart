import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:usayd_flutter/core/base/production_data_sources.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/assessment/data/assessment_data.dart';
import 'package:usayd_flutter/features/assessment/domain/assessment_entities.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/teacher_consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/notifications/data/datasources/notification_settings_remote_data_source.dart';
import 'package:usayd_flutter/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:usayd_flutter/features/notifications/domain/entities/notification_settings.dart';
import 'package:usayd_flutter/features/privacy/data/datasources/privacy_remote_data_source.dart';
import 'package:usayd_flutter/features/privacy/domain/device_permissions.dart';
import 'package:usayd_flutter/features/privacy/domain/repositories/privacy_repository.dart';
import 'package:usayd_flutter/features/schedule/data/datasources/lesson_change_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/activation_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/payment_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/refund_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/renewal_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/lesson_calendar.dart';

/// USYD-784: what a staging or production build binds for the subscription
/// journey. Every call of every port fails with NOT_INTEGRATED, so no sample
/// plan, price, booking or payment can reach a real learner.
void main() {
  late GetIt sl;
  setUp(() {
    sl = GetIt.asNewInstance();
    registerProductionDataSources(sl);
  });
  tearDown(() => sl.reset());

  Future<void> notIntegrated(
    Map<String, Future<Object?> Function()> calls,
  ) async {
    for (final MapEntry(key: name, value: call) in calls.entries) {
      await expectLater(
        call(),
        throwsA(
          isA<Failure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.notIntegrated,
          ),
        ),
        reason: name,
      );
    }
  }

  final at = DateTime.utc(2026, 12);

  test('the money flags are off', () {
    final flags = sl<FeatureFlags>();
    expect(flags.checkoutV1, isFalse);
    expect(flags.lessonChangesV1, isFalse);
    expect(flags.fiqhConsultationV1, isFalse);
    expect(flags.guardianConsentV1, isFalse);
    expect(flags.notificationsV1, isFalse);
    expect(flags.privacySettingsV1, isFalse);
  });

  test('plans, availability, hold and quote', () {
    final data = sl<SubscriptionRemoteDataSource>();
    return notIntegrated({
      'getCatalog': data.getCatalog,
      'joinWaitlist': () => data.joinWaitlist(planId: 'p'),
      'getAvailability': () =>
          data.getAvailability(teacherId: 't', fromUtc: at, toUtc: at),
      'holdSeries': () => data.holdSeries(
        planId: 'p',
        term: PlanTerm.monthly,
        teacherId: 't',
        startsUtc: [at],
        idempotencyKey: 'k',
      ),
      'releaseHold': () => data.releaseHold('h'),
      'requestQuote': () => data.requestQuote(holdId: 'h', idempotencyKey: 'k'),
    });
  });

  test('free assessment', () {
    final data = sl<AssessmentRemoteDataSource>();
    const answers = AssessmentAnswers();
    return notIntegrated({
      'getStatus': data.getStatus,
      'getSlots': () => data.getSlots(answers: answers),
      'joinWaitlist': () => data.joinWaitlist(answers),
      'book': () =>
          data.book(answers: answers, slotId: 's', idempotencyKey: 'k'),
    });
  });

  test('paying', () {
    final data = sl<PaymentRemoteDataSource>();
    return notIntegrated({
      'startCheckout': () =>
          data.startCheckout(quoteId: 'q', idempotencyKey: 'k'),
      'getStatus': () => data.getStatus('p'),
      'findPending': data.findPending,
    });
  });

  test('activation', () {
    return notIntegrated({
      'getActivation': sl<ActivationRemoteDataSource>().getActivation,
    });
  });

  test('billing, wallet, payments and invoices', () {
    final data = sl<BillingRemoteDataSource>();
    return notIntegrated({
      'getSummary': data.getSummary,
      'getWallet': data.getWallet,
      'getPayments': data.getPayments,
      'getInvoices': data.getInvoices,
      'getInvoiceLink': () => data.getInvoiceLink('i'),
      'getSummary (child)': () => data.getSummary(learnerId: 'c'),
    });
  });

  test('renewal and price change', () {
    final data = sl<RenewalRemoteDataSource>();
    return notIntegrated({
      'getRenewal': data.getRenewal,
      'previewAutoRenew': () => data.previewAutoRenew(enable: true),
      'setAutoRenew': () => data.setAutoRenew(
        subscriptionId: 's',
        previewId: 'p',
        enable: true,
        idempotencyKey: 'k',
      ),
      'answerPriceChange': () => data.answerPriceChange(
        noticeId: 'n',
        answer: PriceAnswer.accept,
        idempotencyKey: 'k',
      ),
      'getRenewalQuote': data.getRenewalQuote,
    });
  });

  test('refunds', () {
    final data = sl<RefundRemoteDataSource>();
    return notIntegrated({
      'getRefunds': data.getRefunds,
      'getRefundForm': () => data.getRefundForm('p'),
      'previewRefund': () => data.previewRefund(paymentId: 'p', reasonId: 'r'),
      'requestRefund': () => data.requestRefund(
        paymentId: 'p',
        previewId: 'v',
        reasonId: 'r',
        idempotencyKey: 'k',
      ),
    });
  });

  test('lesson changes, makeups and credits', () {
    final data = sl<LessonChangeRemoteDataSource>();
    return notIntegrated({
      'getManage': () => data.getManage('b'),
      'previewCancel': () => data.previewCancel('b'),
      'cancel': () =>
          data.cancel(bookingId: 'b', previewId: 'p', idempotencyKey: 'k'),
      'getRescheduleSlots': () =>
          data.getRescheduleSlots(bookingId: 'b', fromUtc: at, toUtc: at),
      'reschedule': () =>
          data.reschedule(bookingId: 'b', newStartUtc: at, idempotencyKey: 'k'),
      'getMakeupOffer': () => data.getMakeupOffer('o'),
      'acceptMakeup': () =>
          data.acceptMakeup(offerId: 'o', startUtc: at, idempotencyKey: 'k'),
      'keepCredit': () => data.keepCredit(offerId: 'o', idempotencyKey: 'k'),
      'getCreditsLeft': data.getCreditsLeft,
    });
  });

  test('guardian invitation and consent', () {
    final data = sl<GuardianRemoteDataSource>();
    return notIntegrated({
      'getMyGuardianAsk': data.getMyGuardianAsk,
      'askGuardian': () => data.askGuardian(
        channel: InvitationChannel.email,
        contact: 'guardian@example.com',
        purposes: const [ConsentPurpose.lessons],
        idempotencyKey: 'k',
      ),
      'remindGuardian': () => data.remindGuardian(idempotencyKey: 'k'),
      'getInvitation': () => data.getInvitation('t'),
      'requestOtp': () => data.requestOtp('t'),
      'verifyOtp': () => data.verifyOtp(token: 't', code: '000000'),
      'decide': () => data.decide(
        token: 't',
        decisions: const {ConsentPurpose.lessons: true},
        proof: const GuardianProof('p'),
        declaration: const GuardianDeclaration(fullName: 'n', version: 'v'),
        idempotencyKey: 'k',
      ),
      'getChildren': data.getChildren,
      'withdrawConsent': () => data.withdrawConsent('c'),
    });
  });

  test('fiqh consultation, learner and teacher', () {
    final data = sl<ConsultationRemoteDataSource>();
    final teacher = sl<TeacherConsultationRemoteDataSource>();
    return notIntegrated({
      'listTeachers': data.listTeachers,
      'listSlots': () =>
          data.listSlots(teacherId: 't', minutes: 30, fromUtc: at, toUtc: at),
      'hold': () => data.hold(teacherId: 't', minutes: 30, startUtc: at),
      'pay': () => data.pay('h'),
      'mine': data.mine,
      'cancel': () => data.cancel(consultationId: 'c', idempotencyKey: 'k'),
      'requests': teacher.requests,
      'accept': () => teacher.accept(id: 'c', idempotencyKey: 'k'),
      'decline': () => teacher.decline(id: 'c', idempotencyKey: 'k'),
    });
  });

  test('the notification inbox', () {
    final data = sl<NotificationsRemoteDataSource>();
    return notIntegrated({
      'list': data.list,
      'markRead': () => data.markRead(const ['n']),
      'markAllRead': data.markAllRead,
      'dismiss': () => data.dismiss('n'),
    });
  });

  test('notification preferences', () {
    final data = sl<NotificationSettingsRemoteDataSource>();
    return notIntegrated({
      'load': data.load,
      'save': () => data.save(
        const NotificationSettings(topics: {}, reminderLeadMinutes: 30),
        idempotencyKey: 'k',
      ),
    });
  });

  test('data requests and device permissions', () async {
    final data = sl<PrivacyRemoteDataSource>();
    final permissions = sl<DevicePermissions>();
    expect(
      (await permissions.statuses()).values,
      everyElement(PermissionState.unknown),
    );
    expect(await permissions.openSettings(), isFalse);
    await notIntegrated({
      'pending': data.pending,
      'request': () =>
          data.request(DataRequestKind.deletion, idempotencyKey: 'k'),
    });
  });

  test('the device calendar never pretends to have added a lesson', () async {
    final calendar = sl<LessonCalendar>();
    expect(await calendar.add(const []), CalendarOutcome.unavailable);
    expect(await calendar.openSettings(), isFalse);
  });
}
