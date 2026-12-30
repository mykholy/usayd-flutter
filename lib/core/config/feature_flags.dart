/// Feature flags from `10_roadmap/FEATURE_FLAGS.csv` (all default off), plus
/// the local `proposedApiV1` switch that gates PROPOSED operations.
class FeatureFlags {
  const FeatureFlags({
    this.kidsMode = false,
    this.guardianConsentV1 = false,
    this.quranSourceV1 = false,
    this.competitionRewardsV1 = false,
    this.aiAudioAnalysis = false,
    this.recordingV1 = false,
    this.fiqhConsultationV1 = false,
    this.proposedApiV1 = false,
    this.chatV1 = false,
    this.checkoutV1 = false,
    this.lessonChangesV1 = false,
    this.revisionV1 = false,
    this.competitionNativeV1 = false,
    this.accountRecoveryV1 = false,
    this.supportV1 = false,
    this.bookingV1 = false,
    this.notificationsV1 = false,
    this.privacySettingsV1 = false,
    this.teacherClassroomV1 = false,
  });

  /// Dev builds: show every designed experience; integrations stay off.
  const FeatureFlags.designPreview()
    : kidsMode = true,
      guardianConsentV1 = true,
      quranSourceV1 = false,
      competitionRewardsV1 = false,
      aiAudioAnalysis = false,
      recordingV1 = false,
      fiqhConsultationV1 = true,
      proposedApiV1 = false,
      chatV1 = true,
      checkoutV1 = true,
      revisionV1 = true,
      competitionNativeV1 = true,
      lessonChangesV1 = true,
      accountRecoveryV1 = true,
      supportV1 = true,
      bookingV1 = true,
      notificationsV1 = true,
      privacySettingsV1 = true,
      teacherClassroomV1 = true;

  /// `kids_mode` — Kids app style (D-35, D-36, D-37).
  /// Off → Professional mode for everyone.
  final bool kidsMode;

  /// `guardian_consent_v1` (O-04, O-05). Off → minors stay in limited mode.
  final bool guardianConsentV1;

  /// `quran_source_v1` (O-06). Off → placeholders only.
  final bool quranSourceV1;

  /// `competition_rewards_v1` (O-07).
  final bool competitionRewardsV1;

  /// `ai_audio_analysis` (O-05).
  final bool aiAudioAnalysis;

  /// `recording_v1` (O-05 + provider capability).
  final bool recordingV1;

  /// `fiqh_consultation_v1` (USYD-795, owner decisions USYD-808). Off → no
  /// fiqh consultation section on Home. Not in FEATURE_FLAGS.csv yet.
  final bool fiqhConsultationV1;

  /// Not in FEATURE_FLAGS.csv: gates every `@ProposedApi` call (P-xx, C-04).
  final bool proposedApiV1;

  /// Learner–teacher chat (USYD-756). Not in FEATURE_FLAGS.csv yet: the
  /// owner adds it with the chat safeguarding policy (USYD-31). Off in
  /// production; dev builds show the inbox on sample data.
  final bool chatV1;

  /// `checkout_v1` (USYD-772; owner decisions O-01, O-02 and USYD-770 D1).
  /// Off in production: prices hidden, no Pay button, “Available soon /
  /// Notify me” instead. Dev builds show the whole journey on sample data.
  final bool checkoutV1;

  /// `lesson_changes_v1` (USYD-781; owner decisions O-02 and USYD-770 D13,
  /// D4, D5). Off in production: Schedule looks exactly as before and no
  /// cancel, reschedule, makeup or credits card is shown, because the
  /// operations behind them are not approved yet. Dev builds show them on
  /// sample data.
  final bool lessonChangesV1;

  /// `revision_v1` (USYD-762; the session was web-only in the design). Off:
  /// “Review now” opens the web.
  final bool revisionV1;

  /// `competition_native_v1` (USYD-762; details and appeal were web-only in
  /// the design). Off: both open the web.
  final bool competitionNativeV1;

  /// `account_recovery_v1` (USYD-763; recovery was web-only in the design
  /// and needs the owner's sign-off). Off: “Forgot password?” opens the web.
  final bool accountRecoveryV1;

  /// `support_v1` (USYD-763; the help centre was web-only in the design).
  /// Off: “Help & support” opens the web.
  final bool supportV1;

  /// `booking_v1` (USYD-761; native booking was web-only in the design and
  /// needs the owner's sign-off). Off in production: “Book” opens the web.
  final bool bookingV1;

  /// Notification centre (USYD-760). Not in FEATURE_FLAGS.csv yet. Off in
  /// production: the bell opens Settings as before, because the inbox
  /// operations (USYD-481, USYD-482) are not approved.
  final bool notificationsV1;

  /// Device permissions and privacy screens (USYD-760). Off in production:
  /// the two Account rows do nothing, as before.
  final bool privacySettingsV1;

  /// `teacher_classroom_v1` (USYD-764). The design is web-only, so the
  /// native screen waits for the owner's sign-off. Off in production: the
  /// web page stays.
  final bool teacherClassroomV1;
}

/// Age bands for the default app style (D-35 proposal, remote config).
class AgeBandConfig {
  const AgeBandConfig({this.kidsFrom = 6, this.kidsTo = 12, this.proFrom = 13});

  final int kidsFrom;
  final int kidsTo;
  final int proFrom;
}
