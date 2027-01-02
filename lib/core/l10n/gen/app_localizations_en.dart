// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Usayd Academy';

  @override
  String get commonBack => 'Back';

  @override
  String get commonThemeToggle => 'Dark / light mode';

  @override
  String get commonNotificationsSettings => 'Notifications & settings';

  @override
  String get commonHelpSupport => 'Help & support';

  @override
  String get commonBottomNav => 'Bottom navigation';

  @override
  String get commonProgress => 'Progress';

  @override
  String get commonSampleData => 'Sample data';

  @override
  String get commonOwnerContent => 'owner content';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOn => 'On';

  @override
  String get commonOff => 'Off';

  @override
  String get commonChange => 'Change';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRequiredMark => '*';

  @override
  String get commonToday => 'today';

  @override
  String get commonSeparator => ' · ';

  @override
  String commonTimeWithOffset(String time, String offset) {
    return '$time ($offset)';
  }

  @override
  String commonZoneWithOffset(String city, String offset) {
    return '$city ($offset)';
  }

  @override
  String get lessonJoinWindowNote =>
      'The button works ten minutes before the lesson.';

  @override
  String get tabToday => 'Today';

  @override
  String get tabMemory => 'Memory';

  @override
  String get tabLessons => 'Lessons';

  @override
  String get tabChallenges => 'Challenges';

  @override
  String get tabAccount => 'Account';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabKidsMission => 'Mission';

  @override
  String get tabKidsPath => 'My path';

  @override
  String get tabKidsStars => 'My stars';

  @override
  String get tabKidsMe => 'Me';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateEmptyTitle => 'Nothing here yet';

  @override
  String get stateEmptyBody =>
      'New items will appear here. You can start from the primary action.';

  @override
  String get stateErrorTitle => 'We couldn’t load this';

  @override
  String stateErrorBody(String code) {
    return 'Check your connection and retry. Saved input is kept. Error code: $code';
  }

  @override
  String get stateRetry => 'Retry';

  @override
  String get stateDeniedTitleLearner =>
      'This page isn’t available on your account';

  @override
  String get stateDeniedBodyLearner =>
      'If you are a minor, some sections open after guardian consent. Contact support if you think this is a mistake.';

  @override
  String get stateDeniedTitleTeacher =>
      'This action is outside your permissions';

  @override
  String get stateDeniedBodyTeacher =>
      'Permissions are decided server-side by your role and assigned learners. Ask your supervisor for access with a reason.';

  @override
  String get stateBackToHome => 'Back to home';

  @override
  String get stateContactSupport => 'Contact support';

  @override
  String get stateOfflineTitle => 'You’re offline';

  @override
  String get stateOfflineBodyLearner =>
      'We show your last saved wird and plan. Recordings and answers stay on your device and are sent when you reconnect. No payments offline.';

  @override
  String get stateOfflineBodyTeacher =>
      'Report drafts autosave on this device and upload when you reconnect. You can’t start a lesson or approve a plan offline.';

  @override
  String get stateReconnect => 'Reconnect';

  @override
  String get connectionNoNetwork => 'No internet connection';

  @override
  String get connectionUnreachable => 'Can’t connect right now';

  @override
  String get connectionChecking => 'Connecting…';

  @override
  String get connectionRestored => 'Back online';

  @override
  String get gateUpdateTitle => 'Update to continue';

  @override
  String get gateUpdateBody =>
      'This version is no longer supported. Update now to keep learning.';

  @override
  String gateYourVersion(String version) {
    return 'Your version $version';
  }

  @override
  String gateRequiredVersion(String version) {
    return 'Required $version';
  }

  @override
  String get gateWhatsNew => 'What’s new';

  @override
  String get gateUpdateAction => 'Update now';

  @override
  String get gateNoStoreLink => 'Open the app store on this device to update.';

  @override
  String get gateMaintenanceTitle => 'We’ll be back soon';

  @override
  String get gateMaintenanceBody =>
      'We’re improving Usayd. Please try again in a little while.';

  @override
  String gateMaintenanceUntil(String time) {
    return 'Expected back by $time';
  }

  @override
  String get gateMaintenanceAuto => 'The app opens by itself when we’re done.';

  @override
  String get gateOptionalTitle => 'A new version is available';

  @override
  String gateOptionalBody(String version) {
    return 'Update to version $version for the latest improvements.';
  }

  @override
  String get gateLater => 'Later';

  @override
  String get stateUpToDate => 'This view is up to date';

  @override
  String get stateSaved => 'Your changes were saved';

  @override
  String get stateReady => 'Ready';

  @override
  String stateRateLimited(String seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get stateConflictTitle => 'Someone else changed this';

  @override
  String get stateConflictBody =>
      'Compare both versions and keep the right value for each field.';

  @override
  String get stateConflictMine => 'Mine';

  @override
  String get stateConflictTheirs => 'Server';

  @override
  String get slideHint => 'Slide to confirm, or tap twice';

  @override
  String get slideArmed => 'Press again to confirm';

  @override
  String get slideConfirmed => 'Confirmed';

  @override
  String get splashSubtitle => 'QURAN ACADEMY';

  @override
  String get splashTagline => 'Recite with a voice the angels draw near to';

  @override
  String get splashPreparing => 'Preparing your wird…';

  @override
  String splashVersion(String version) {
    return 'Version $version';
  }

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginHero => 'Memorize Quran with a teacher who knows you';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue your wird and lessons.';

  @override
  String get loginSecure => 'Secure sign-in';

  @override
  String get loginContactLabel => 'Email or phone';

  @override
  String get loginContactHint => 'name@example.com';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordCapsLock => 'Caps Lock is on';

  @override
  String get passwordRulesTitle => 'Your password needs';

  @override
  String get passwordRuleLength => 'At least 8 characters';

  @override
  String get passwordRuleDigit => 'At least one number';

  @override
  String get loginRememberMe => 'Remember me';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginOr => 'or continue with';

  @override
  String get loginPhoneCode => 'Phone code';

  @override
  String get loginBiometrics => 'Biometrics';

  @override
  String get loginNewHere => 'New here?';

  @override
  String get loginCreateAccount => 'Create a learner account';

  @override
  String get loginTeacher => 'Teacher sign-in';

  @override
  String get loginPhoneInvalid => 'Enter a valid phone number.';

  @override
  String get phoneSearchCountry => 'Search by country or code';

  @override
  String get phonePickerTitle => 'Choose a country code';

  @override
  String get phoneSuggested => 'Most used';

  @override
  String get phoneAllCountries => 'All countries';

  @override
  String get phoneNoMatch => 'No country matches your search';

  @override
  String phoneCountryCode(String country, String code) {
    return 'Country code: $country $code. Change';
  }

  @override
  String get loginFieldRequired => 'This field is required';

  @override
  String get registerTitle => 'Create learner account';

  @override
  String get registerSubtitle =>
      'One account for all ages. For minors we ask for guardian approval next.';

  @override
  String get registerName => 'Name';

  @override
  String get registerEmail => 'Email';

  @override
  String get registerPhone => 'Phone';

  @override
  String get registerPhoneHint => 'We’ll send a 6-digit code.';

  @override
  String get registerPasswordHint =>
      'At least 8 characters including a number.';

  @override
  String get registerCountry => 'Country';

  @override
  String get registerCountryHint =>
      'Suggested from your location — you can change it.';

  @override
  String get registerAgeBand => 'Age band';

  @override
  String get registerAgeAdult => '18+';

  @override
  String get registerAgeTeen => '13–17';

  @override
  String get registerAgeChild => 'Under 13';

  @override
  String get registerTerms => 'I agree to the Terms and Privacy Policy';

  @override
  String get registerReminders => 'Send me optional learning reminders';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerHaveAccount => 'Have an account?';

  @override
  String get registerLogin => 'Log in';

  @override
  String get registerCodeSent => 'Verification code sent';

  @override
  String get registerEmailInvalid => 'Enter a valid email address.';

  @override
  String get registerTermsRequired =>
      'Please accept the Terms and Privacy Policy to continue.';

  @override
  String get registerSectionAccount => 'Account details';

  @override
  String get registerSectionProfile => 'About you';

  @override
  String get registerEmailHelper =>
      'We’ll send a 6-digit verification code here.';

  @override
  String get countryAe => 'UAE';

  @override
  String get countryKw => 'Kuwait';

  @override
  String get countryQa => 'Qatar';

  @override
  String get countryBh => 'Bahrain';

  @override
  String get countryOm => 'Oman';

  @override
  String get otpTitle => 'Verification code sent';

  @override
  String get otpSubtitle => 'We’ll send a verification code.';

  @override
  String otpEnterCode(String contact) {
    return 'Enter the 6-digit code sent to $contact';
  }

  @override
  String get otpCodeLabel => 'Verification code';

  @override
  String get otpVerify => 'Verify';

  @override
  String get otpInvalid => 'That code is not correct. Try again.';

  @override
  String get otpResend => 'Resend code';

  @override
  String otpResendIn(String seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get otpVerified => 'Your account is verified';

  @override
  String get otpChangeContact => 'Change email or phone';

  @override
  String todayGreeting(String name) {
    return 'Assalamu alaykum, $name';
  }

  @override
  String get todaySubtitle => 'Today’s wird is ready. One steady step.';

  @override
  String todayNextLesson(String when) {
    return 'Next lesson · $when';
  }

  @override
  String todayLessonMeta(String program, String teacher) {
    return '$program · T. $teacher';
  }

  @override
  String get todaySlideJoin => 'Slide to join lesson';

  @override
  String get todayStartHere => 'Start here';

  @override
  String get todayWirdTitle => 'Today’s wird';

  @override
  String get todayWirdDue => 'Due today';

  @override
  String get todayWirdFromPlan => 'From your plan';

  @override
  String todayWirdReview(String surah, String from, String to) {
    return 'Review: $surah $from–$to';
  }

  @override
  String todayWirdNew(String surah, String from, String to) {
    return 'New: $surah $from–$to';
  }

  @override
  String todayStartTask(String surah, String from, String to, String minutes) {
    return 'Review $surah $from–$to · $minutes min';
  }

  @override
  String get todayCoachLink => 'AI coach';

  @override
  String get todayExamLink => 'Tajweed test';

  @override
  String get aiAwaiting => 'Suggestion — awaiting teacher';

  @override
  String get aiApproved => 'Approved by teacher';

  @override
  String get aiDeclined => 'Declined by teacher';

  @override
  String get aiWhyThis => 'Why this?';

  @override
  String get aiDismiss => 'Dismiss';

  @override
  String aiSource(String ref) {
    return 'Source: lesson report $ref · illustrative model';
  }

  @override
  String get aiSuggestionsOnly => 'Suggestions only — your teacher approves';

  @override
  String get classroomTitle => 'Live lesson';

  @override
  String get classroomCallTitle => 'Back after a phone call';

  @override
  String get classroomCallBody =>
      'Microphone is paused. Turn it on to continue.';

  @override
  String get classroomVideoArea => 'Video area';

  @override
  String get classroomTeacherVideo => 'Teacher video';

  @override
  String get classroomYou => 'You';

  @override
  String get classroomUnmute => 'Unmute';

  @override
  String get classroomCamera => 'Camera';

  @override
  String get classroomReader => 'Reader';

  @override
  String get classroomRaiseHand => 'Raise hand';

  @override
  String get classroomLeave => 'Leave lesson';

  @override
  String get classroomReconnecting => 'Reconnecting';

  @override
  String get classroomConnectionLost => 'Connection lost';

  @override
  String get classroomConnecting => 'Connecting…';

  @override
  String get classroomConsentOff =>
      'Recording and AI analysis are off until consent and provider support are confirmed.';

  @override
  String get quranLicensedPending => 'Licensed text — pending approval';

  @override
  String get quranAyahPlaceholder => 'Ayah text from the licensed Quran source';

  @override
  String get quranSourceNote =>
      'Source: Quran content service (Tanzil/KFGQPC — decision O-06). Never typed by hand or AI-generated.';

  @override
  String get scheduleUpcoming => 'Upcoming';

  @override
  String get schedulePast => 'Past';

  @override
  String get scheduleInApp => 'in-app';

  @override
  String scheduleExternal(String provider) {
    return '$provider (external)';
  }

  @override
  String get scheduleBook => 'Book a lesson';

  @override
  String get scheduleEmpty => 'No upcoming lessons';

  @override
  String get scheduleJoin => 'Join lesson';

  @override
  String scheduleJoinOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String get scheduleJoinOpen => 'Open now';

  @override
  String get scheduleEnded => 'Lesson time is over';

  @override
  String scheduleDuration(String minutes) {
    return '$minutes min';
  }

  @override
  String get schedulePastEmpty => 'No past lessons yet';

  @override
  String get scheduleStatusReserved => 'Reserved';

  @override
  String get scheduleStatusConfirmed => 'Confirmed';

  @override
  String get scheduleStatusReschedule => 'Reschedule pending';

  @override
  String get scheduleStatusCancelled => 'Cancelled';

  @override
  String get scheduleStatusCompleted => 'Completed';

  @override
  String get scheduleStatusDisputed => 'Under review';

  @override
  String get memoryTitle => 'Memory map';

  @override
  String get memoryVerified => 'Verified';

  @override
  String get memoryReviewDue => 'Review due';

  @override
  String get memoryInProgress => 'In progress';

  @override
  String get memoryStrengthen => 'Strengthen';

  @override
  String get memoryNotStarted => 'Not started';

  @override
  String memoryJuz(String number) {
    return 'Juz $number';
  }

  @override
  String memoryHighlight(String number) {
    return 'Juz $number · review due';
  }

  @override
  String get memoryReviewNow => 'Review now';

  @override
  String get coachBannerTitle => 'Your study companion';

  @override
  String get coachBannerBody => 'Suggests, never decides.';

  @override
  String get examOfflineTitle => 'Offline — answers saved on this device';

  @override
  String get examOfflineBody =>
      'They sync when you reconnect. Final submission needs a connection.';

  @override
  String examQuestion(String number) {
    return 'Question $number';
  }

  @override
  String get examSubmit => 'Submit exam';

  @override
  String get examSubmitOffline => 'Submit enables when online.';

  @override
  String get examLeaveTitle => 'Leave the test?';

  @override
  String get examLeaveBody => 'Your answers stay saved on this device.';

  @override
  String get examTimerLabel => 'Time remaining';

  @override
  String get compBannerTitle => 'Your challenges';

  @override
  String get compBannerBody => 'Opt-in; your result is private.';

  @override
  String get compMatches => 'Matches your level';

  @override
  String get compDetails => 'Details';

  @override
  String get compProvisional => 'Provisional';

  @override
  String compScore(String score) {
    return 'Your score: $score — private';
  }

  @override
  String get compRequestReview => 'Request review';

  @override
  String get teacherTitle => 'My day';

  @override
  String get teacherLearnersTitle => 'Today’s learners';

  @override
  String teacherLessonCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n lessons',
      one: '$n lesson',
    );
    return '$_temp0';
  }

  @override
  String teacherFirstIn(int count, String n) {
    return 'first in $n min';
  }

  @override
  String get teacherParticipants => 'Participants';

  @override
  String get teacherTodayCard => 'Today';

  @override
  String get teacherStart => 'Start';

  @override
  String teacherRowTitle(String time, String learner) {
    return '$time · $learner';
  }

  @override
  String get teacherMinor => '(minor)';

  @override
  String teacherReportFor(String learner) {
    return 'Report: $learner';
  }

  @override
  String get teacherReportDue => 'Due within 24 h';

  @override
  String get teacherWrite => 'Write';

  @override
  String get reportTitle => 'Lesson report';

  @override
  String get reportAttendance => 'Attendance';

  @override
  String get reportAttended => 'Attended fully';

  @override
  String get reportPartial => 'Partial';

  @override
  String get reportNoShow => 'No-show';

  @override
  String get reportNote => 'Note to learner';

  @override
  String get reportDraftSaved => 'Saved as a draft on this device';

  @override
  String get reportSlidePublish => 'Slide to publish';

  @override
  String get reportPublished => 'Report published';

  @override
  String get accountAppStyle => 'App style by age';

  @override
  String get accountAppStyleModes => 'Kids · Professional · Simple';

  @override
  String get accountAppearance => 'Appearance';

  @override
  String get accountThemeAuto => 'Auto (device)';

  @override
  String get accountThemeLight => 'Light';

  @override
  String get accountThemeDark => 'Dark';

  @override
  String get accountThemeNote =>
      'Auto follows your system setting; your choice is saved on this device and account.';

  @override
  String get accountRegion => 'Region & language';

  @override
  String get accountNotifications => 'Notifications';

  @override
  String get accountNotificationsSub => 'Reminders & quiet hours';

  @override
  String get accountPermissions => 'Device permissions';

  @override
  String get accountPrivacy => 'Privacy & consents';

  @override
  String get accountLogout => 'Log out';

  @override
  String get accountLogoutConfirm =>
      'You will need to sign in again on this device.';

  @override
  String get styleTitle => 'App style';

  @override
  String get styleHeading => 'Choose the style that suits you';

  @override
  String get styleSub => 'You can change it any time in Account.';

  @override
  String get styleKidsTitle => 'Kids — memorization adventure';

  @override
  String get styleKidsBody =>
      'Short daily missions, private stars and badges, a glowing memorization path. Guardian-controlled.';

  @override
  String get styleProTitle => 'Professional';

  @override
  String get styleProBody =>
      'All tools: your plan, memory map, lessons, challenges and reports.';

  @override
  String get styleSuggested => 'Suggested for your age';

  @override
  String styleAgeRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String styleAgeFrom(String from) {
    return '$from+';
  }

  @override
  String get styleUnder13Title => 'For learners under 13';

  @override
  String get styleUnder13Body => 'The guardian chooses and changes the style.';

  @override
  String get styleSave => 'Save choice';

  @override
  String get regionLanguage => 'Language';

  @override
  String get regionCountry => 'Country';

  @override
  String get regionTimezone => 'Timezone';

  @override
  String get regionIndependent => 'Each setting is independent';

  @override
  String get regionSaved => 'Saved · your lessons didn’t move';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageEnglish => 'English';

  @override
  String get countrySa => 'Saudi Arabia';

  @override
  String get countrySaShort => 'Saudi';

  @override
  String get countryEg => 'Egypt';

  @override
  String get currencySar => 'SAR';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get cityRiyadh => 'Riyadh';

  @override
  String get cityCairo => 'Cairo';

  @override
  String regionCountryOption(String country, String currency) {
    return '$country · $currency';
  }

  @override
  String regionZoneOption(String zoneId, String city) {
    return '$zoneId — $city';
  }

  @override
  String get kidsMissionTitle => 'My mission';

  @override
  String kidsHi(String name) {
    return 'Hi $name!';
  }

  @override
  String kidsStars(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n stars',
      one: '$n star',
    );
    return '$_temp0';
  }

  @override
  String kidsBadges(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n badges',
      one: '$n badge',
    );
    return '$_temp0';
  }

  @override
  String get kidsTodayMission => 'Today’s mission';

  @override
  String get kidsMissionSteps =>
      'Listen → repeat with the reciter → recite to your teacher';

  @override
  String get kidsStartMission => 'Start mission';

  @override
  String get kidsLessonCard => 'Your lesson with your teacher';

  @override
  String kidsLessonAt(String time) {
    return 'Today at $time';
  }

  @override
  String get kidsJoin => 'Join';

  @override
  String get kidsWeekTitle => 'This week’s lanterns';

  @override
  String kidsWeekLit(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You lit $n lanterns this week. Each day you read lights one.',
      one: 'You lit $n lantern this week. Each day you read lights one.',
    );
    return '$_temp0';
  }

  @override
  String get kidsDaySa => 'Sa';

  @override
  String get kidsDaySu => 'Su';

  @override
  String get kidsDayMo => 'Mo';

  @override
  String get kidsDayTu => 'Tu';

  @override
  String get kidsDayWe => 'We';

  @override
  String get kidsDayTh => 'Th';

  @override
  String get kidsDayFr => 'Fr';

  @override
  String get kidsNoteTitle => 'A note from your teacher';

  @override
  String kidsPathTitle(String surah) {
    return 'The $surah path';
  }

  @override
  String kidsPathProgress(String done, String total) {
    return '$done of $total stations';
  }

  @override
  String get kidsPathStations => 'Memorization stations';

  @override
  String kidsPathAyat(String from, String to) {
    return 'Ayat $from–$to';
  }

  @override
  String get kidsPathMastered => 'Mastered';

  @override
  String get kidsPathHere => 'You are here';

  @override
  String get kidsPathComing => 'Coming up';

  @override
  String get kidsPathSurahReview => 'Surah review';

  @override
  String kidsPathFinish(String badge) {
    return 'At the end of the path: the “$badge” badge';
  }

  @override
  String get kidsPathContinue => 'Continue this station';

  @override
  String get kidsStarsTitle => 'My stars and badges';

  @override
  String get kidsBadgesLabel => 'Badges';

  @override
  String get kidsBadgeLocked => 'Not yet earned';

  @override
  String get kidsPrivateTitle => 'Your stars are just for you';

  @override
  String get kidsPrivateBody =>
      'Only you, your guardian and your teacher see them. No ranking, no competition.';

  @override
  String get kidsEarnStar => 'Earn a star today';

  @override
  String get kidsStarsEmpty => 'Your stars will appear here';

  @override
  String get kidsLanternTitle => 'My lantern colour';

  @override
  String get kidsLanternGold => 'Gold';

  @override
  String get kidsLanternMint => 'Mint';

  @override
  String get kidsLanternSky => 'Sky';

  @override
  String get kidsLanternCoral => 'Coral';

  @override
  String get kidsReadAloud => 'Read instructions aloud';

  @override
  String get kidsReadAloudSub => 'Helpful while learning to read';

  @override
  String get kidsSounds => 'Celebration sounds';

  @override
  String get kidsSoundsSub => 'When you finish a mission';

  @override
  String get kidsGuardianTitle => 'Guardian settings';

  @override
  String get kidsGuardianBody =>
      'App style, consents and lessons — need the guardian PIN.';

  @override
  String get kidsGuardianOpen => 'Open with guardian PIN';

  @override
  String get kidsPinLabel => 'Guardian PIN';

  @override
  String get kidsPinWrong => 'That PIN didn’t match.';

  @override
  String get webFallbackBody =>
      'This step is available on the Usayd Academy website for now.';

  @override
  String get homeShortcuts => 'Shortcuts';

  @override
  String get homeShortcutReview => 'Today’s review';

  @override
  String get homeShortcutMemory => 'Memory map';

  @override
  String get homeShortcutCoach => 'AI coach';

  @override
  String get homeShortcutExam => 'Tajweed test';

  @override
  String get homeShortcutLessons => 'My lessons';

  @override
  String get homeShortcutChallenges => 'Challenges';

  @override
  String homeWirdDone(String percent) {
    return '$percent% of today’s wird done';
  }

  @override
  String homePercent(String percent) {
    return '$percent%';
  }

  @override
  String get homePlansTitle => 'Plans';

  @override
  String get homePlansAll => 'All plans';

  @override
  String get homePlansNote => 'Prices from your country’s approved price book.';

  @override
  String homePlanLessons(int count, String n, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n lessons a month · $minutes min',
      one: '$n lesson a month · $minutes min',
    );
    return '$_temp0';
  }

  @override
  String get homePlanPriceSoon => 'Prices coming soon in your country';

  @override
  String get homePlanTax => 'Tax included where applicable';

  @override
  String get homePlanYours => 'Your plan';

  @override
  String get homePlanSwitch => 'Switch to this plan';

  @override
  String get homePlanIncludes => 'Every plan includes';

  @override
  String get homePlanInclude1 =>
      'A memorization and review plan your teacher approves';

  @override
  String get homePlanInclude2 => 'A report after every lesson';

  @override
  String get homePlanInclude3 => 'Memory map and review reminders';

  @override
  String get homePlanInclude4 => 'Times in your own time zone';

  @override
  String get homeSubscriptionTitle => 'My subscription';

  @override
  String homeYourPlanNamed(String plan) {
    return 'Your plan: $plan';
  }

  @override
  String get homePlanOther => 'Want a different plan?';

  @override
  String get homePlanChange => 'Change your plan';

  @override
  String get homeTeachersTitle => 'Featured teachers';

  @override
  String get homeTeachersAll => 'All teachers';

  @override
  String get homeTeachersNote =>
      'Chosen by academic supervision — never paid placement.';

  @override
  String get homeTeachersNoRatings =>
      'We don’t show unverified ratings or learner counts.';

  @override
  String get homeTeacherVerified => 'Verified credentials';

  @override
  String get homeTeacherIjazah => 'Ijazah track';

  @override
  String get homeTeacherViewProfile => 'View profile';

  @override
  String get homeTeacherTeachesChildren => 'Teaches: children';

  @override
  String get homeTeacherTeachesAdults => 'Teaches: adults';

  @override
  String get homeTeacherTeachesAll => 'Teaches: children · adults';

  @override
  String get homePlanPerMonth => '/ month';

  @override
  String get homePlanUsageLabel => 'Lessons this month';

  @override
  String homePlanUsage(String used, String total) {
    return '$used of $total';
  }

  @override
  String homePlanLeft(int count, String left, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $left of $total lessons left this month.',
      one: 'You have $left of $total lessons left this month.',
    );
    return '$_temp0';
  }

  @override
  String get teacherProfileTitle => 'Teacher profile';

  @override
  String get teacherSafeguardingBadge => 'Safeguarding check done';

  @override
  String get teacherFactLanguages => 'Languages';

  @override
  String get teacherFactRiwayah => 'Riwayah';

  @override
  String get teacherFactTeaches => 'Teaches';

  @override
  String get teacherFactLength => 'Lesson length';

  @override
  String teacherMinutes(String n) {
    return '$n min';
  }

  @override
  String get teacherAudienceChildren => 'Children';

  @override
  String get teacherAudienceAdults => 'Adults';

  @override
  String get teacherAudienceAll => 'Children · adults';

  @override
  String get teacherAbout => 'About';

  @override
  String get teacherCredentials => 'Credentials';

  @override
  String get teacherIjazahChain => 'Ijazah and chain';

  @override
  String get teacherIjazahPending => 'Issuer and date after verification';

  @override
  String get teacherVerifiedChip => 'Verified';

  @override
  String get teacherSafeguardingCheck => 'Safeguarding check';

  @override
  String get teacherCompleted => 'Completed';

  @override
  String get teacherSpecialties => 'Specialties';

  @override
  String get teacherApproach => 'Teaching approach';

  @override
  String get teacherBook => 'Book a level assessment with this teacher';

  @override
  String homePlanRenews(String date) {
    return 'Renews on $date.';
  }

  @override
  String get homeHeadlineLead => 'Today\'s wird is ready,';

  @override
  String get homeHeadlineTail => 'one steady step a day.';

  @override
  String homeDueRevisions(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reviews due',
      one: '1 review due',
    );
    return '$_temp0';
  }

  @override
  String get homePlansChartCaption =>
      'Lessons a month and monthly price per plan';

  @override
  String homePlanLessonsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lessons a month',
      one: 'lesson a month',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String onboardingPage(String current, String total) {
    return 'Page $current of $total';
  }

  @override
  String get onboarding1Kicker => 'Welcome to Usayd!';

  @override
  String get onboarding1Title => 'A teacher who knows you';

  @override
  String get onboarding1Body =>
      'Teachers with verified credentials, chosen by academic supervision, for memorization, tajweed and children\'s foundations.';

  @override
  String get onboarding2Kicker => 'A wird every day';

  @override
  String get onboarding2Title => 'A memorization plan that keeps pace with you';

  @override
  String get onboarding2Body =>
      'A plan your teacher approves, and a memory map that reminds you to review on time.';

  @override
  String get onboarding3Kicker => 'A live lesson?';

  @override
  String get onboarding3Title => 'Book in your time, follow your progress';

  @override
  String get onboarding3Body =>
      'Lesson times in your local time zone, and a report after every lesson.';

  @override
  String get consultationClosedTitle => 'Consultations are not available here';

  @override
  String get consultationClosedBody =>
      'This account cannot book a fiqh consultation.';

  @override
  String get consultationKicker => 'Ask with confidence';

  @override
  String get consultationTitle => 'Fiqh consultation';

  @override
  String get consultationNote =>
      'One-to-one with a teacher you choose, at a time that suits you.';

  @override
  String get consultationBook => 'Book a consultation';

  @override
  String get consultationStep1 => 'Choose a teacher';

  @override
  String get consultationStep2 => 'Pick the length, day and hour';

  @override
  String get consultationStep3 => 'The teacher is told once you pay';

  @override
  String get consultationTeachersNote => 'Choose the teacher you want to ask.';

  @override
  String consultationFrom(String price) {
    return 'From $price';
  }

  @override
  String consultationNextFree(String when) {
    return 'Next free: $when';
  }

  @override
  String get consultationNoSlot => 'No free time right now';

  @override
  String get consultationChoose => 'Choose';

  @override
  String consultationMinutes(String n) {
    return '$n min';
  }

  @override
  String get consultationLengthTitle => 'How long?';

  @override
  String get consultationDayTitle => 'Pick a day';

  @override
  String get consultationHourTitle => 'Pick an hour';

  @override
  String consultationHourTaken(String time) {
    return '$time, taken';
  }

  @override
  String consultationZoneNote(String city, String offset) {
    return 'Times are in $city time ($offset).';
  }

  @override
  String get consultationQuestionLabel => 'Your question (optional)';

  @override
  String get consultationQuestionHint =>
      'Write it briefly so the teacher can prepare.';

  @override
  String get consultationContinue => 'Continue to payment';

  @override
  String get consultationSlotTakenTitle => 'That time was just taken';

  @override
  String get consultationSlotTakenBody => 'Pick another hour.';

  @override
  String get consultationSummaryTitle => 'Review and pay';

  @override
  String get consultationRowTeacher => 'Teacher';

  @override
  String get consultationRowLength => 'Length';

  @override
  String get consultationRowTime => 'Your time';

  @override
  String get consultationRowTeacherTime => 'Teacher\'s time';

  @override
  String get consultationRowTotal => 'Total, tax included';

  @override
  String consultationHeldUntil(String time) {
    return 'Held for you until $time';
  }

  @override
  String consultationPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get consultationPayNote => 'Sample payment: no money is taken.';

  @override
  String get consultationExpiredTitle => 'Your hold ended';

  @override
  String get consultationExpiredBody => 'Pick the time again.';

  @override
  String get consultationPayFailedTitle => 'Payment did not go through';

  @override
  String get consultationPayFailedBody => 'Nothing was charged. Try again.';

  @override
  String get consultationDoneTitle => 'Booked';

  @override
  String get consultationDoneBody =>
      'The teacher has been notified of your booking.';

  @override
  String get consultationDoneHome => 'Back to Home';

  @override
  String get consultationStartsIn =>
      'You can join 10 minutes before the start.';

  @override
  String get consultationUpcoming => 'Upcoming';

  @override
  String get consultationPast => 'Past';

  @override
  String get consultationStatusDeclined => 'Declined by the teacher';

  @override
  String get consultationCancel => 'Cancel consultation';

  @override
  String get consultationCancelTitle => 'Cancel this consultation?';

  @override
  String get consultationCancelBody =>
      'The booked time is given up. This cannot be undone.';

  @override
  String get consultationCancelKeep => 'Keep it';

  @override
  String get consultationCancelFailed =>
      'We couldn\'t cancel it. Check the list and try again.';

  @override
  String get consultationRequestsTitle => 'Consultation requests';

  @override
  String consultationRequestFrom(String name) {
    return '$name booked a consultation';
  }

  @override
  String get consultationAccept => 'Accept';

  @override
  String get consultationDecline => 'Decline';

  @override
  String get consultationDeclineTitle => 'Decline this request?';

  @override
  String get consultationDeclineBody =>
      'The learner will see that you declined. This cannot be undone.';

  @override
  String get consultationDecisionFailed =>
      'We couldn\'t record your answer. Check the list and try again.';

  @override
  String get consultationMineTitle => 'My consultations';

  @override
  String get consultationStatusAwaiting => 'Waiting for the teacher';

  @override
  String get consultationStatusConfirmed => 'Confirmed';

  @override
  String get consultationStatusCompleted => 'Completed';

  @override
  String get consultationStatusCancelled => 'Cancelled';

  @override
  String get toastSuccess => 'Success';

  @override
  String get toastInfo => 'Info';

  @override
  String get toastWarning => 'Warning';

  @override
  String get toastError => 'Error';

  @override
  String get chatTitle => 'Messages';

  @override
  String chatFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'unread': 'Unread',
      'pinned': 'Pinned',
      'other': 'All',
    });
    return '$_temp0';
  }

  @override
  String get chatTyping => 'typing…';

  @override
  String get chatYou => 'You';

  @override
  String chatKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'voice': 'Voice note',
      'image': 'Photo',
      'video': 'Video',
      'file': 'File',
      'recitation': 'Recitation',
      'homework': 'Homework',
      'quran': 'Qur’an passage',
      'lesson': 'Lesson summary',
      'system': 'Update',
      'other': 'Message',
    });
    return '$_temp0';
  }

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatEmpty => 'No conversations yet';

  @override
  String chatNoResults(String query) {
    return 'No conversations match “$query”';
  }

  @override
  String chatUnread(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String chatState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'pinned': 'Pinned',
      'muted': 'Muted',
      'other': 'Online',
    });
    return '$_temp0';
  }

  @override
  String chatDelivery(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'sending': 'Sending',
      'sent': 'Sent',
      'delivered': 'Delivered',
      'failed': 'Not sent',
      'other': 'Read',
    });
    return '$_temp0';
  }

  @override
  String get chatSearchHint => 'Search conversations';

  @override
  String get chatSearchClear => 'Clear search';

  @override
  String chatAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'pin': 'Pin',
      'unpin': 'Unpin',
      'mute': 'Mute',
      'unmute': 'Unmute',
      'read': 'Mark as read',
      'unread': 'Mark as unread',
      'other': 'More',
    });
    return '$_temp0';
  }

  @override
  String chatLastSeen(String when) {
    return 'Last seen $when';
  }

  @override
  String get chatToday => 'Today';

  @override
  String chatNewMessages(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String chatSystem(String event) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'booked': 'A lesson was booked',
      'moved': 'The lesson was moved',
      'other': 'Update',
    });
    return '$_temp0';
  }

  @override
  String chatNextLesson(String when) {
    return 'Next lesson · $when';
  }

  @override
  String get chatNotSent => 'Not sent. Tap to try again.';

  @override
  String get chatComposerHint => 'Write a message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatVoiceSoon => 'Voice messages are coming in an update soon.';

  @override
  String get chatOfflineHint =>
      'You\'re offline. Your messages will go out when you\'re back.';

  @override
  String get chatLatest => 'Go to the latest messages';

  @override
  String get chatThreadEmpty => 'No messages yet. Start with a salam.';

  @override
  String get chatEarlier => 'Loading earlier messages';

  @override
  String chatMessageAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'reply': 'Reply',
      'copy': 'Copy',
      'edit': 'Edit',
      'deleteMe': 'Delete for me',
      'deleteAll': 'Delete for everyone',
      'report': 'Report',
      'other': 'More',
    });
    return '$_temp0';
  }

  @override
  String chatReaction(String reaction) {
    String _temp0 = intl.Intl.selectLogic(reaction, {
      'thumbsUp': 'Like',
      'heart': 'Love',
      'dua': 'Dua',
      'star': 'Excellent',
      'check': 'Done',
      'other': 'Reaction',
    });
    return '$_temp0';
  }

  @override
  String chatReactions(String list) {
    return 'Reactions: $list';
  }

  @override
  String get chatEdited => 'Edited';

  @override
  String get chatDeleted => 'This message was deleted';

  @override
  String chatReplyingTo(String mine, String name) {
    String _temp0 = intl.Intl.selectLogic(mine, {
      'yes': 'Replying to your message',
      'other': 'Replying to $name',
    });
    return '$_temp0';
  }

  @override
  String get chatEditing => 'Editing message';

  @override
  String get chatSave => 'Save';

  @override
  String get chatCopied => 'Message copied';

  @override
  String get chatActionFailed => 'Couldn\'t do that. Try again.';

  @override
  String get chatReported => 'Sent for review.';

  @override
  String get chatReportTitle => 'Report this message?';

  @override
  String get chatReportBody => 'It will be sent for review.';

  @override
  String chatDeleteTitle(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'everyone': 'Delete for everyone?',
      'other': 'Delete for you?',
    });
    return '$_temp0';
  }

  @override
  String chatDeleteBody(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'everyone': 'It disappears for both of you; a note stays in its place.',
      'other': 'It disappears from this conversation for you only.',
    });
    return '$_temp0';
  }

  @override
  String get chatDelete => 'Delete';

  @override
  String get chatQuoteMissing => 'The original message isn\'t available.';

  @override
  String get chatShowQuoted => 'Show the original message';

  @override
  String get chatPlay => 'Play';

  @override
  String get chatPause => 'Pause';

  @override
  String chatSpeed(String speed) {
    return 'Speed $speed';
  }

  @override
  String chatProgress(String position, String length) {
    return '$position of $length';
  }

  @override
  String get chatPlaybackSoon => 'Playback arrives with the audio integration.';

  @override
  String get chatGrade => 'Teacher\'s grade';

  @override
  String get chatAwaitingGrade => 'Waiting for the teacher\'s grade';

  @override
  String get chatDueToday => 'Due today';

  @override
  String get chatDueTomorrow => 'Due tomorrow';

  @override
  String chatDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get chatOverdue => 'Overdue';

  @override
  String get chatHomeworkOpen => 'Not done yet';

  @override
  String get chatHomeworkDone => 'Done';

  @override
  String get chatMarkDone => 'Mark as done';

  @override
  String get chatMarkNotDone => 'Mark as not done';

  @override
  String chatAyahRange(String surah, String from, String to) {
    return 'Surah $surah · ayat $from–$to';
  }

  @override
  String get chatOpenPassage => 'Open passage';

  @override
  String get chatViewPhoto => 'View photo';

  @override
  String get chatPlayVideo => 'Play video';

  @override
  String get chatOpenFile => 'Open file';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatKeyboard => 'Keyboard';

  @override
  String chatEmojiGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'smileys': 'Smileys',
      'hands': 'Hands',
      'hearts': 'Hearts',
      'nature': 'Nature',
      'study': 'Study',
      'other': 'Emoji',
    });
    return '$_temp0';
  }

  @override
  String get chatDeleteChar => 'Delete';

  @override
  String get chatAttach => 'Attach';

  @override
  String get chatAttachSoon =>
      'Attaching photos, videos and files arrives with the media integration.';

  @override
  String get chatMediaSoon =>
      'Photos, videos and files open with the media integration.';

  @override
  String chatFileSize(String size, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'kb': 'KB',
      'mb': 'MB',
      'other': 'bytes',
    });
    return '$size $_temp0';
  }

  @override
  String get chatOpenReport => 'Open report';

  @override
  String get chatMessageOptions => 'Message options';

  @override
  String get chatQuickReplies => 'Quick replies';

  @override
  String chatQuickReply(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'praise': 'Well done, may Allah bless you.',
      'revise': 'Please revise this part before the lesson.',
      'homework': 'I\'ll send your homework soon.',
      'lesson': 'See you in our next lesson, in sha\' Allah.',
      'other': 'Thank you.',
    });
    return '$_temp0';
  }

  @override
  String get chatRecording => 'Recording a voice message';

  @override
  String get chatRecordStart => 'Starts recording';

  @override
  String get chatRecordDelete => 'Delete recording';

  @override
  String get chatRecordSend => 'Send voice message';

  @override
  String get chatRecordDeleted => 'Recording deleted.';

  @override
  String get chatRecordShort =>
      'Too short to send. Tap the mic, speak, then tap Send.';

  @override
  String chatRecordLimit(String limit) {
    return 'Voice messages stop at $limit, so this one was sent.';
  }

  @override
  String get chatRecordFailed => 'Couldn\'t start recording. Try again.';

  @override
  String get chatRecordSlide => 'Slide to cancel';

  @override
  String get chatRecordLocked =>
      'Recording locked. Tap Send when you\'re done.';

  @override
  String get chatAttachCamera => 'Camera';

  @override
  String get planYourPlan => 'Your plan';

  @override
  String planLessonsLine(String lessons, String minutes) {
    return '$lessons lessons a month · $minutes min each';
  }

  @override
  String get planTermMonthly => 'Monthly';

  @override
  String get planTermQuarterly => 'Every 3 months';

  @override
  String get planTermAnnual => 'Yearly';

  @override
  String get planBilledMonthly => 'billed every month';

  @override
  String get planBilledQuarterly => 'billed every 3 months';

  @override
  String get planBilledAnnual => 'billed every year';

  @override
  String planPerLesson(String price) {
    return '$price per lesson';
  }

  @override
  String planSaving(String price) {
    return 'Save $price';
  }

  @override
  String get planVatIncluded => 'VAT included';

  @override
  String get planRenewalTitle => 'Renewal';

  @override
  String get planPolicyTitle => 'Cancellation and refund policy';

  @override
  String get planSubscribe => 'Subscribe';

  @override
  String get planContactSupport => 'Contact support';

  @override
  String get planSoonTitle => 'Available soon';

  @override
  String get planSoonBody =>
      'Plans and prices open here soon. Add your name and we will tell you.';

  @override
  String get planNotifyMe => 'Notify me';

  @override
  String get planNotified => 'You are on the list';

  @override
  String get planNotifiedToast => 'We will tell you when plans open.';

  @override
  String get planNotifyFailed => 'Could not add you. Try again.';

  @override
  String get planCountryTitle => 'Not available in your country yet';

  @override
  String get planCountryBody =>
      'Join the waitlist and we will tell you when it opens.';

  @override
  String get planJoinWaitlist => 'Join the waitlist';

  @override
  String get planGuardianTitle => 'Ask your guardian';

  @override
  String get planGuardianBody => 'Your guardian chooses and pays for a plan.';

  @override
  String get planSignInTitle => 'Sign in to subscribe';

  @override
  String get planSignIn => 'Sign in';

  @override
  String get scheduleTitle => 'Choose your lessons';

  @override
  String scheduleIntro(String days, String lessons) {
    return 'Pick $days days a week. Your plan gives $lessons lessons a month.';
  }

  @override
  String get scheduleDaysTitle => 'Days and times';

  @override
  String scheduleDaysFull(String days) {
    return 'Your plan has $days lessons a week. Take a day off first.';
  }

  @override
  String get scheduleEarlier => 'Half an hour earlier';

  @override
  String get scheduleLater => 'Half an hour later';

  @override
  String get scheduleStartTitle => 'Start date';

  @override
  String get scheduleStartChange => 'Change';

  @override
  String scheduleZoneChanged(String city) {
    return 'Times recalculated for $city.';
  }

  @override
  String schedulePreviewTitle(String count) {
    return 'Your first $count lessons';
  }

  @override
  String scheduleTeacherTime(String time) {
    return 'Teacher: $time';
  }

  @override
  String get scheduleBusy => 'Teacher busy';

  @override
  String get scheduleSwapTo => 'Move to';

  @override
  String get scheduleSwapped => 'Moved';

  @override
  String get scheduleGapNote =>
      'This time does not exist on this date, so the lesson moves to the next valid time.';

  @override
  String get scheduleOverlapNote =>
      'This time happens twice on this date. The first one is used.';

  @override
  String get scheduleNoRoomTitle => 'The teacher has no room for these times';

  @override
  String get scheduleNoRoomBody =>
      'Try other days or times, or choose another teacher.';

  @override
  String get scheduleOtherTeacher => 'Choose another teacher';

  @override
  String get scheduleNoTeacher => 'Choose a teacher first';

  @override
  String get scheduleContinue => 'Continue';

  @override
  String get teacherContinuePlan => 'Continue with this teacher';

  @override
  String get reviewTitle => 'Review and agree';

  @override
  String reviewHoldLeft(String time) {
    return 'Your times are kept for $time';
  }

  @override
  String get reviewHoldWarn => 'One minute left to keep your times.';

  @override
  String get reviewExpiredTitle => 'Your times were released';

  @override
  String get reviewExpiredBody =>
      'They are kept only for a short while. Hold them again if they are still free.';

  @override
  String get reviewHoldAgain => 'Hold again';

  @override
  String get reviewPartialTitle => 'Some times were taken';

  @override
  String get reviewPartialBody =>
      'Pick other times for these dates. The rest stay yours.';

  @override
  String get reviewTakenTitle => 'These times are no longer free';

  @override
  String get reviewPickAgain => 'Pick times again';

  @override
  String get reviewNotSoldTitle => 'This plan is not sold in your market yet';

  @override
  String get reviewTooManyTitle => 'Too many attempts';

  @override
  String get reviewTooManyBody => 'Try again in a little while.';

  @override
  String get reviewTryAgain => 'Try again';

  @override
  String get reviewSummaryTitle => 'Your plan';

  @override
  String reviewTeacher(String name) {
    return 'Teacher: $name';
  }

  @override
  String reviewFirstLesson(String date) {
    return 'First lesson: $date';
  }

  @override
  String reviewDatesTitle(String count) {
    return 'All $count dates';
  }

  @override
  String get reviewQuoteTitle => 'Price';

  @override
  String reviewMerchant(String merchant) {
    return 'Sold by $merchant';
  }

  @override
  String get reviewSubtotal => 'Subtotal';

  @override
  String get reviewDiscount => 'Discount';

  @override
  String get reviewTax => 'VAT';

  @override
  String get reviewTaxIncluded => 'VAT (included)';

  @override
  String get reviewTotal => 'Total';

  @override
  String reviewQuoteValid(String time) {
    return 'This price is valid until $time';
  }

  @override
  String get reviewQuoteExpiredTitle => 'This price has expired';

  @override
  String get reviewQuoteRefresh => 'Get a new price';

  @override
  String get reviewChangedTitle => 'The price changed';

  @override
  String reviewChangedBody(String total) {
    return 'The new total is $total. Agree again to continue.';
  }

  @override
  String get reviewChangedConfirm => 'I have seen the new total';

  @override
  String get reviewRenewalTitle => 'Renewal';

  @override
  String get reviewRefundTitle => 'Cancellation and refunds';

  @override
  String get reviewAgreeRenewal => 'I agree that my plan renews by itself.';

  @override
  String reviewPay(String total) {
    return 'Pay $total';
  }

  @override
  String get reviewPayPlain => 'Pay';

  @override
  String get assessTitle => 'Free assessment';

  @override
  String get assessGoal => 'Your goal';

  @override
  String get assessGoalHifz => 'Memorisation';

  @override
  String get assessGoalTajweed => 'Tajweed';

  @override
  String get assessGoalIjazah => 'Ijazah';

  @override
  String get assessGoalRecitation => 'Recitation';

  @override
  String get assessLevel => 'Your level now';

  @override
  String get assessLanguage => 'Lesson language';

  @override
  String get assessTeacher => 'Teacher';

  @override
  String get assessTeacherAny => 'No preference';

  @override
  String get assessTeacherFemale => 'A woman';

  @override
  String get assessTeacherMale => 'A man';

  @override
  String get assessShowTimes => 'Show free times';

  @override
  String get assessNoTimes => 'No free time right now';

  @override
  String get assessWaitlist => 'Join the waiting list';

  @override
  String get assessWaitlisted => 'You are on the waiting list.';

  @override
  String get assessContact => 'We will reach you on';

  @override
  String get assessContinue => 'Continue';

  @override
  String get assessConfirm => 'Book the free assessment';

  @override
  String get assessNoPay => 'Free. No payment is taken.';

  @override
  String get assessBooked => 'Your assessment is booked';

  @override
  String get assessSlotTaken => 'That time was just taken. Choose another.';

  @override
  String get assessCheckFailed =>
      'The safety check did not pass. Try again later or contact support.';

  @override
  String get assessFailed => 'Something went wrong. Try again.';

  @override
  String get assessResult => 'Your teacher recommends';

  @override
  String get assessSubscribe => 'Subscribe to this plan';

  @override
  String get assessGuardian => 'Ask your guardian to book the assessment.';

  @override
  String get assessStart => 'Start with a free assessment';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentConfirming => 'Confirming your payment…';

  @override
  String get paymentConfirmingBody =>
      'This can take a minute. You will not be charged twice.';

  @override
  String get paymentPending => 'Your bank is still confirming';

  @override
  String get paymentPendingBody =>
      'You can leave this screen. Your times stay with this payment until the answer arrives.';

  @override
  String get paymentContinue => 'Continue payment';

  @override
  String get paymentCheckAgain => 'Check again';

  @override
  String get paymentDeclined => 'The payment did not go through';

  @override
  String get paymentNotStarted => 'We could not open the payment page';

  @override
  String get paymentNotStartedBody =>
      'Trying again is safe: it continues the same payment.';

  @override
  String get paymentBackToReview => 'Back to review';

  @override
  String get reviewPayOffline => 'You are offline. Connect to pay.';

  @override
  String get scheduleSaved => 'Your times are saved.';

  @override
  String get billingTitle => 'My subscription';

  @override
  String get billingNoneTitle => 'No subscription yet';

  @override
  String get billingNoneBody =>
      'Choose a plan and a teacher to start your lessons.';

  @override
  String get billingSeePlans => 'See plans';

  @override
  String get billingPendingTitle => 'Confirming your payment';

  @override
  String get billingPendingBody =>
      'Your lessons start once the payment is confirmed.';

  @override
  String get billingPendingAction => 'Check payment';

  @override
  String billingPlanLine(String plan, String term) {
    return '$plan · $term';
  }

  @override
  String billingRenewsOn(String date, String amount) {
    return 'Renews on $date for $amount';
  }

  @override
  String get billingAutoRenewOn => 'Auto-renewal is on';

  @override
  String get billingAutoRenewOff => 'Auto-renewal is off';

  @override
  String get billingManageRenewal => 'Manage renewal';

  @override
  String get billingDueSoonTitle => 'Renews soon';

  @override
  String get billingReviewRenewal => 'Review renewal';

  @override
  String get billingPastDueTitle => 'Payment needed';

  @override
  String get billingPayNow => 'Pay now';

  @override
  String get billingCancelledTitle => 'Cancelled';

  @override
  String billingEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get billingExpiredTitle => 'Ended';

  @override
  String billingEndedOn(String date) {
    return 'Ended on $date';
  }

  @override
  String get billingResubscribe => 'Subscribe again';

  @override
  String get billingNextStep => 'This step opens in the next update.';

  @override
  String get billingWalletTitle => 'Lesson credits';

  @override
  String get billingCreditAvailable => 'Available';

  @override
  String get billingCreditReserved => 'Booked';

  @override
  String get billingCreditConsumed => 'Used';

  @override
  String get billingCreditReturned => 'Returned';

  @override
  String get billingCreditExpired => 'Expired';

  @override
  String get billingCreditExpiringSoon => 'Expiring soon';

  @override
  String billingExpiringOn(String date) {
    return 'Expires on $date';
  }

  @override
  String get billingHistoryTitle => 'History';

  @override
  String get billingHistoryEmpty => 'No credit movements yet.';

  @override
  String get billingReasonBooked => 'Lesson booked';

  @override
  String get billingReasonDone => 'Lesson done';

  @override
  String get billingReasonCancelledInTime => 'Cancelled in time';

  @override
  String get billingReasonLateCancel => 'Late cancellation';

  @override
  String get billingReasonTeacherAbsence => 'Teacher was absent';

  @override
  String get billingReasonExpired => 'Credit expired';

  @override
  String get billingReasonRefund => 'Refund';

  @override
  String get billingReasonRenewal => 'Renewal';

  @override
  String billingCreditUp(String count) {
    return 'Adds $count to your credits';
  }

  @override
  String billingCreditDown(String count) {
    return 'Takes $count from your credits';
  }

  @override
  String get billingPaymentsTitle => 'Payments';

  @override
  String get billingPaymentsEmpty => 'No payments yet.';

  @override
  String get billingPaymentPaid => 'Paid';

  @override
  String get billingPaymentPending => 'Pending';

  @override
  String get billingPaymentFailed => 'Failed';

  @override
  String get billingPaymentRefunded => 'Refunded';

  @override
  String get billingPaymentDetail => 'Payment details';

  @override
  String get billingPaymentMethod => 'Method';

  @override
  String get billingPaymentReference => 'Reference';

  @override
  String get billingPaymentDate => 'Date';

  @override
  String get billingRefundRequest => 'Request a refund';

  @override
  String get billingInvoicesTitle => 'Invoices and receipts';

  @override
  String get billingInvoicesEmpty => 'No invoices yet.';

  @override
  String get billingInvoiceKind => 'Invoice';

  @override
  String get billingReceiptKind => 'Receipt';

  @override
  String get billingOpenPdf => 'Open PDF';

  @override
  String get billingOpening => 'Opening…';

  @override
  String get billingOpenFailed => 'We couldn’t open this document. Try again.';

  @override
  String get billingChangeTitle => 'Change or cancel your plan';

  @override
  String get billingChangeBody => 'Our team will help you with this.';

  @override
  String get billingContactSupport => 'Contact support';

  @override
  String billingAsOf(String time) {
    return 'Showing your last view from $time. Actions are off until you reconnect.';
  }

  @override
  String get accountSubscription => 'Subscription';

  @override
  String get accountSubscriptionSub => 'Plan, credits, payments and invoices';

  @override
  String get billingPlanTitle => 'Your plan';

  @override
  String get renewalAutoRenew => 'Auto-renew';

  @override
  String get renewalServerCharges =>
      'We charge your saved payment method on the renewal date and tell you the result.';

  @override
  String get renewalLearnerCharges => 'This renewal needs you to complete it.';

  @override
  String renewalGraceEnds(String date) {
    return 'Grace period ends on $date.';
  }

  @override
  String renewalCreditsExpire(String date) {
    return 'Unused credits expire on $date.';
  }

  @override
  String get renewalReviewPrice => 'Review the new price';

  @override
  String renewalPriceAlert(String date, String from, String to) {
    return 'The renewal price changes on $date: $from → $to';
  }

  @override
  String get renewalRenewNow => 'Renew now';

  @override
  String get renewalOffTitle => 'Turn off auto-renew?';

  @override
  String get renewalOnTitle => 'Turn on auto-renew?';

  @override
  String get renewalOffConfirm => 'Turn off auto-renew';

  @override
  String get renewalOnConfirm => 'Turn on auto-renew';

  @override
  String renewalConsent(String price) {
    return 'I agree to renew automatically at $price.';
  }

  @override
  String get renewalChanged =>
      'This changed since you opened it. Please read it again.';

  @override
  String get renewalDoneOff => 'Auto-renew is off.';

  @override
  String get renewalDoneOn => 'Auto-renew is on.';

  @override
  String get renewalFailed =>
      'We couldn\'t change auto-renew. Nothing changed.';

  @override
  String get priceChangeTitle => 'The renewal price is changing';

  @override
  String priceChangeFrom(String price) {
    return 'Now: $price';
  }

  @override
  String priceChangeTo(String date, String price) {
    return 'From $date: $price';
  }

  @override
  String get priceChangeAccept => 'Accept the new price';

  @override
  String get priceChangeTurnOff => 'Turn off renewal';

  @override
  String get priceChangePlan => 'Change plan';

  @override
  String get priceChangeChanged =>
      'The price changed again. Please read it again.';

  @override
  String get priceChangeMust =>
      'Please answer before you continue. Your plan does not renew at a new price without your answer.';

  @override
  String get priceChangeSaved => 'Your answer is saved.';

  @override
  String get priceChangeFailed =>
      'We couldn\'t save your answer. Nothing changed.';

  @override
  String get renewNowTitle => 'Renew your plan';

  @override
  String renewNowTotal(String price) {
    return 'Total: $price';
  }

  @override
  String renewNowValid(String time) {
    return 'This quote is valid until $time.';
  }

  @override
  String get renewNowLater => 'Payment arrives in a later step.';

  @override
  String get renewNowFailed => 'We couldn\'t get a quote. Nothing changed.';

  @override
  String get refundTitle => 'Request a refund';

  @override
  String get refundReasonLabel => 'Why are you asking for a refund?';

  @override
  String get refundNoteLabel => 'Anything else we should know? (optional)';

  @override
  String get refundSeePreview => 'See what happens';

  @override
  String refundPreviewAmount(String amount) {
    return 'You get back: $amount';
  }

  @override
  String refundPreviewDeduction(String amount) {
    return 'Deduction: $amount';
  }

  @override
  String refundPreviewDuration(String duration) {
    return 'How long it takes: $duration';
  }

  @override
  String get refundChanged => 'This changed. Please read it again.';

  @override
  String get refundConfirm => 'Request the refund';

  @override
  String get refundEdit => 'Change my answer';

  @override
  String get refundDone => 'Your refund request was sent.';

  @override
  String get refundFailed => 'We couldn\'t send your request. Nothing changed.';

  @override
  String get refundLoadFailed => 'We couldn\'t load this. Nothing changed.';

  @override
  String get refundNotEligibleTitle => 'This payment can\'t be refunded';

  @override
  String get refundGuardianOnly =>
      'Only a guardian can ask for a refund on a child\'s account.';

  @override
  String get refundTrackingTitle => 'Your refund request';

  @override
  String get refundViewRequest => 'View refund request';

  @override
  String get refundStatusRequested => 'Requested';

  @override
  String get refundStatusUnderReview => 'Under review';

  @override
  String get refundStatusApproved => 'Approved';

  @override
  String get refundStatusRejected => 'Rejected';

  @override
  String get refundStatusPaidOut => 'Paid out';

  @override
  String refundChip(String status) {
    return 'Refund: $status';
  }

  @override
  String refundRequestedOn(String date) {
    return 'Requested on $date';
  }

  @override
  String refundRejectedWhy(String reason) {
    return 'Why: $reason';
  }

  @override
  String refundPaidOn(String date) {
    return 'Paid out on $date';
  }

  @override
  String refundPaidTo(String method) {
    return 'Paid to: $method';
  }

  @override
  String get refundWhyNot => 'Can I get a refund?';

  @override
  String get activationTitle => 'You\'re subscribed';

  @override
  String get activationProcessingTitle => 'Setting up your lessons…';

  @override
  String get activationProcessingBody =>
      'Your payment is confirmed. This can take a moment.';

  @override
  String activationPlanLine(String plan, String term) {
    return '$plan · $term';
  }

  @override
  String activationRenews(String date) {
    return 'Renews on $date';
  }

  @override
  String activationEnds(String date) {
    return 'Ends on $date';
  }

  @override
  String activationCredits(int count) {
    return '$count lessons added to your account';
  }

  @override
  String activationFirstIn(String when) {
    return 'Your first lesson is $when';
  }

  @override
  String get activationLessonsTitle => 'Your booked lessons';

  @override
  String activationLessonLine(String teacher, int minutes) {
    return '$teacher · $minutes min';
  }

  @override
  String activationPartial(int count) {
    return '$count lessons still to book. Your credits are safe.';
  }

  @override
  String get activationBookThem => 'Book them';

  @override
  String get activationCreditsFirst =>
      'Your credits are ready. Pick your first lesson.';

  @override
  String get activationBookFirst => 'Book your first lesson';

  @override
  String get activationAddAll => 'Add all to calendar';

  @override
  String get activationAddOne => 'Add to calendar';

  @override
  String get activationInCalendar => 'In your calendar';

  @override
  String get activationCalendarAdded => 'The lessons are in your calendar.';

  @override
  String get activationCalendarDenied =>
      'Calendar access is off. Turn it on in Settings to add lessons.';

  @override
  String get activationOpenSettings => 'Open settings';

  @override
  String get activationCalendarUnavailable =>
      'Calendar isn\'t available in this version yet.';

  @override
  String get activationCalendarFailed =>
      'We couldn\'t add the lessons. Nothing was added.';

  @override
  String get activationReceipt => 'Receipt';

  @override
  String get activationDone => 'Go to Today';

  @override
  String get activationFailed =>
      'We couldn\'t load your subscription. Nothing changed.';

  @override
  String activationWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get lessonManageAction => 'Manage lesson';

  @override
  String get lessonManageTitle => 'Manage this lesson';

  @override
  String get lessonManageCancel => 'Cancel the lesson';

  @override
  String get lessonManageMove => 'Change the time';

  @override
  String get lessonManageMakeup => 'Book a makeup lesson';

  @override
  String get lessonManageNone => 'Nothing can be changed on this lesson.';

  @override
  String get lessonManageFailed =>
      'We couldn\'t load the options for this lesson.';

  @override
  String lessonRequestPending(String time) {
    return 'Waiting for the teacher to answer your request for $time.';
  }

  @override
  String get lessonRequestApproved => 'The teacher approved the new time.';

  @override
  String get lessonRequestDeclined =>
      'The teacher couldn\'t make that time. Your lesson stays as it is.';

  @override
  String get lessonRequestExpired =>
      'The request expired. Your lesson stays as it is.';

  @override
  String get lessonRequestSuggested => 'Times the teacher suggests';

  @override
  String get lessonCancelTitle => 'Cancel this lesson?';

  @override
  String get lessonCancelReturned => 'Your credit comes back';

  @override
  String get lessonCancelUsed => 'The lesson credit is used';

  @override
  String get lessonCancelKeep => 'Keep the lesson';

  @override
  String get lessonCancelNoUndo => 'This can\'t be undone.';

  @override
  String get lessonCancelChanged =>
      'The outcome changed since you opened this. Please read it again.';

  @override
  String get lessonCancelDoneReturned =>
      'Lesson cancelled. Your credit was returned.';

  @override
  String get lessonCancelDoneUsed =>
      'Lesson cancelled. The lesson credit was used.';

  @override
  String get lessonCancelBookAgain => 'Book again';

  @override
  String get lessonCancelFailed =>
      'We couldn\'t cancel the lesson. Nothing changed.';

  @override
  String get lessonMoveTitle => 'Change the time';

  @override
  String lessonMoveYourZone(String zone) {
    return 'Times in your time zone ($zone)';
  }

  @override
  String lessonMoveTeacherTime(String time) {
    return 'Teacher\'s time: $time';
  }

  @override
  String get lessonMoveNoRoom => 'The teacher has no free times right now.';

  @override
  String get lessonMoveTaken => 'That time was just taken. Choose another.';

  @override
  String get lessonMoveConfirm => 'Confirm the new time';

  @override
  String get lessonMoveSend => 'Send the request to the teacher';

  @override
  String lessonMoveDone(String time) {
    return 'Your lesson moved to $time.';
  }

  @override
  String get lessonMoveRequested =>
      'Request sent. Your lesson stays as it is until the teacher answers.';

  @override
  String get lessonMoveFailed =>
      'We couldn\'t change the time. Your lesson is unchanged.';

  @override
  String get makeupTitle => 'Book a makeup lesson';

  @override
  String get makeupBody =>
      'Your credit was returned. Choose a time for a makeup lesson, or keep the credit.';

  @override
  String makeupEnds(String time) {
    return 'This offer ends $time';
  }

  @override
  String get makeupBook => 'Book this time';

  @override
  String get makeupKeep => 'Keep the credit';

  @override
  String makeupBooked(String time) {
    return 'Makeup lesson booked for $time.';
  }

  @override
  String get makeupKept => 'The credit stays in your wallet.';

  @override
  String get makeupExpired =>
      'This offer has ended. Your credit stays in your wallet.';

  @override
  String get makeupFailed => 'We couldn\'t complete that. Nothing changed.';

  @override
  String get creditsLeftTitle => 'Lesson credits';

  @override
  String creditsLeftCount(String count) {
    return '$count left';
  }

  @override
  String get creditsLeftBook => 'Book another lesson';

  @override
  String get creditsLeftNone => 'No credits left';

  @override
  String creditsLeftRenews(String date) {
    return 'Your plan renews on $date.';
  }

  @override
  String get creditsLeftChange => 'Change plan';

  @override
  String get creditsLeftTopUp => 'Top up';

  @override
  String get askIntro =>
      'Your guardian chooses the plan and pays. We will send them a request.';

  @override
  String get askNotice =>
      'Your guardian answers on their own device, not in your account.';

  @override
  String get askChannelEmail => 'E-mail';

  @override
  String get askChannelSms => 'Text message';

  @override
  String get askContactEmail => 'Your guardian\'s e-mail';

  @override
  String get askContactSms => 'Your guardian\'s phone number';

  @override
  String get askContactEmpty => 'Enter your guardian\'s contact.';

  @override
  String get askContactInvalid => 'Check the contact and try again.';

  @override
  String get askSend => 'Send the request';

  @override
  String get askPendingTitle => 'Request sent';

  @override
  String askPendingBody(String contact) {
    return 'We sent it to $contact. Your guardian has to open it.';
  }

  @override
  String get askRemind => 'Remind my guardian';

  @override
  String get askRemindSent => 'Reminder sent.';

  @override
  String get askRemindTooSoon => 'You can remind again a little later.';

  @override
  String get askRemindFailed => 'We could not send it. Try again.';

  @override
  String get askApprovedTitle => 'Your guardian said yes';

  @override
  String get askApprovedBody => 'They will choose the plan for you.';

  @override
  String get askDeclinedTitle => 'Not for now';

  @override
  String get askDeclinedBody =>
      'Your guardian decided not to go ahead for now. You can keep learning with what you have.';

  @override
  String get askExpiredTitle => 'The request expired';

  @override
  String get askExpiredBody => 'Send it again so your guardian can open it.';

  @override
  String get askSendAgain => 'Send it again';

  @override
  String get guardianInvTitle => 'Approval for your child';

  @override
  String guardianInvIntro(String child) {
    return '$child asked you to approve their lessons on Usayd Academy.';
  }

  @override
  String get guardianInvWhat => 'What you would agree to';

  @override
  String guardianInvPolicy(String version) {
    return 'Policy version $version';
  }

  @override
  String guardianInvExpires(String date) {
    return 'Open until $date';
  }

  @override
  String get guardianInvVerify => 'Verify it is you';

  @override
  String get purposeLessons => 'Live lessons';

  @override
  String get purposeRecording => 'Recording lessons';

  @override
  String get purposeCompetitions => 'Competitions';

  @override
  String get purposeAiProcessing => 'AI feedback on recitation audio';

  @override
  String get guardianOtpTitle => 'Enter the code';

  @override
  String guardianOtpBody(String contact) {
    return 'We sent a code to $contact.';
  }

  @override
  String get guardianOtpField => 'Code';

  @override
  String get guardianOtpVerify => 'Verify';

  @override
  String get guardianOtpResend => 'Send the code again';

  @override
  String get guardianOtpWrong => 'That code is not right.';

  @override
  String get guardianOtpTooMany => 'Too many codes. Try again in a moment.';

  @override
  String get guardianOtpFailed => 'We could not send the code. Try again.';

  @override
  String get guardianDecideTitle => 'Your decision';

  @override
  String get guardianDecideHint =>
      'Choose for each item. Nothing is chosen for you.';

  @override
  String get guardianAllow => 'Allow';

  @override
  String get guardianDeny => 'Do not allow';

  @override
  String get guardianDeclTitle => 'Declaration';

  @override
  String get guardianDeclPending =>
      'The declaration text is being prepared by the academy.';

  @override
  String get guardianNameLabel => 'Your full name';

  @override
  String get guardianAgree =>
      'I confirm I am this child\'s guardian and these choices are mine.';

  @override
  String get guardianSubmit => 'Send my decision';

  @override
  String get guardianDoneTitle => 'Thank you';

  @override
  String get guardianDoneGranted =>
      'Your decision was recorded. You can change it later from your account.';

  @override
  String get guardianDoneDenied =>
      'Your decision was recorded. Nothing was allowed.';

  @override
  String get guardianAlreadyTitle => 'Already answered';

  @override
  String get guardianAlreadyBody => 'This request already has an answer.';

  @override
  String get guardianExpiredTitle => 'This link has expired';

  @override
  String get guardianExpiredBody => 'Ask your child to send the request again.';

  @override
  String get guardianInvFailed => 'We could not open this request. Try again.';

  @override
  String get familyTitle => 'My children';

  @override
  String get familyEmpty => 'No children are linked to your account yet.';

  @override
  String get familyConsents => 'What you agreed to';

  @override
  String get familyNoConsents => 'Nothing agreed yet.';

  @override
  String get consentApproved => 'Allowed';

  @override
  String get consentPending => 'Waiting';

  @override
  String get consentRevoked => 'Withdrawn';

  @override
  String get consentExpired => 'Expired';

  @override
  String get consentWithdraw => 'Withdraw';

  @override
  String get withdrawTitle => 'Withdraw this consent?';

  @override
  String withdrawBody(String child, String purpose) {
    return '$child will no longer be covered by “$purpose”.';
  }

  @override
  String get withdrawImpact =>
      'Withdrawing may affect your child\'s lessons. You will see what changes after you confirm.';

  @override
  String get withdrawConfirm => 'Withdraw';

  @override
  String get withdrawKeep => 'Keep it';

  @override
  String get withdrawDone => 'The consent was withdrawn.';

  @override
  String get withdrawFailed => 'We could not withdraw it. Try again.';

  @override
  String get switcherOwn => 'Mine';

  @override
  String get switcherViewing => 'Showing billing for';

  @override
  String get switcherTitle => 'Buying for';

  @override
  String switcherFor(String child) {
    return 'For $child';
  }

  @override
  String get switcherSelf => 'Myself';

  @override
  String switcherNeedsApproval(String child) {
    return '$child needs your approval for lessons first.';
  }

  @override
  String get guardianInvDone => 'Done';

  @override
  String get tcTitle => 'Lesson';

  @override
  String get tcLearnerVideo => 'Learner’s video';

  @override
  String get tcQuality => 'Connection: good';

  @override
  String tcElapsed(String time) {
    return 'Lesson time $time';
  }

  @override
  String get tcEnd => 'End lesson';

  @override
  String get tcEndConfirm => 'End the lesson and write the report?';

  @override
  String get tcLeaveConfirm => 'Leave now? Your marks and notes will be lost.';

  @override
  String get tcPlan => 'Lesson plan';

  @override
  String get tcToday => 'Today’s range';

  @override
  String get tcPrevious => 'Previous range';

  @override
  String get tcNext => 'Next range';

  @override
  String get tcChooseAyah => 'Choose an ayah, then the kind of mistake';

  @override
  String tcAyah(String number) {
    return 'Ayah $number';
  }

  @override
  String tcMistake(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'tajweed': 'Tajweed',
      'other': 'Memorization',
    });
    return '$_temp0';
  }

  @override
  String get tcMarks => 'Mistakes marked';

  @override
  String get tcNoMarks => 'None yet';

  @override
  String tcPlace(String surah, String number) {
    return '$surah, ayah $number';
  }

  @override
  String get tcRemove => 'Remove';

  @override
  String get tcNotes => 'Quick notes';

  @override
  String get tcHomework => 'Homework draft';

  @override
  String tcHomeworkLine(String text) {
    return 'Homework: $text';
  }

  @override
  String get tcRecord => 'Record';

  @override
  String get tcStopRecording => 'Stop recording';

  @override
  String get tcNotSaved => 'The report was not prepared. Try again.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String notifFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'lessons': 'Lessons',
      'homework': 'Homework',
      'messages': 'Messages',
      'competitions': 'Competitions',
      'account': 'Account',
      'other': 'All',
    });
    return '$_temp0';
  }

  @override
  String get notifEarlier => 'Earlier';

  @override
  String get notifMarkAll => 'Mark all read';

  @override
  String get notifDismiss => 'Dismiss';

  @override
  String get notifEmpty => 'No notifications here';

  @override
  String get notifMore => 'Show more';

  @override
  String get notifNew => 'New';

  @override
  String get notifFailed => 'That did not go through. Try again.';

  @override
  String notifUnread(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String get notifToday => 'Today';

  @override
  String notifTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'lessonReminders': 'Lesson reminders',
      'homework': 'Homework',
      'teacherMessages': 'Teacher messages',
      'reports': 'Reports',
      'competitions': 'Competitions',
      'other': 'Product news',
    });
    return '$_temp0';
  }

  @override
  String get notifLead => 'Remind me before the lesson';

  @override
  String notifLeadMinutes(String minutes) {
    return '$minutes minutes before';
  }

  @override
  String get notifPush => 'Push notifications';

  @override
  String get notifQuiet => 'Quiet hours';

  @override
  String notifQuietZone(String city) {
    return '$city time';
  }

  @override
  String get notifQuietFrom => 'From';

  @override
  String get notifQuietTo => 'To';

  @override
  String get notifQuietNextDay => 'Ends the next day';

  @override
  String get notifQuietSame => 'Choose two different times';

  @override
  String get notifSettingsLink => 'Notification settings';

  @override
  String permissionName(String permission) {
    String _temp0 = intl.Intl.selectLogic(permission, {
      'microphone': 'Microphone',
      'camera': 'Camera',
      'other': 'Notifications',
    });
    return '$_temp0';
  }

  @override
  String permissionState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'granted': 'Allowed',
      'denied': 'Not allowed',
      'notAsked': 'Not asked yet',
      'other': 'Cannot be checked in this version',
    });
    return '$_temp0';
  }

  @override
  String permissionWhy(String permission) {
    String _temp0 = intl.Intl.selectLogic(permission, {
      'microphone': 'So your teacher can hear you.',
      'camera': 'So your teacher can see you.',
      'other': 'To remind you of lessons.',
    });
    return '$_temp0';
  }

  @override
  String get permissionsOpenSettings => 'Open system settings';

  @override
  String get permissionsOpenFailed =>
      'Open your device settings to change this.';

  @override
  String privacyAsk(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'export': 'Request my data',
      'other': 'Request account deletion',
    });
    return '$_temp0';
  }

  @override
  String privacyReceived(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'export': 'Your data request was received.',
      'other': 'Your deletion request was received.',
    });
    return '$_temp0';
  }

  @override
  String get privacyAskBody =>
      'This sends a request. Nothing changes in your account now.';

  @override
  String get privacySend => 'Send request';

  @override
  String get privacyChild => 'Ask your guardian to make data requests for you.';

  @override
  String get privacyPolicySoon => 'The privacy policy will be linked here.';

  @override
  String get privacyConsentTitle => 'Guardian consent';

  @override
  String privacyConsent(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'Waiting for your guardian to answer.',
      'approved': 'Your guardian agreed.',
      'declined': 'Your guardian has not agreed for now.',
      'expired': 'The request to your guardian expired.',
      'other': 'No request has been sent to your guardian yet.',
    });
    return '$_temp0';
  }

  @override
  String get bookLesson => 'Lesson';

  @override
  String bookLength(int minutes, int credits) {
    String _temp0 = intl.Intl.pluralLogic(
      credits,
      locale: localeName,
      other: '$credits credits',
      one: '1 credit',
    );
    return '$minutes min · $_temp0';
  }

  @override
  String bookCreditsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lesson credits left',
      one: '1 lesson credit left',
      zero: 'No lesson credits left',
    );
    return '$_temp0';
  }

  @override
  String get bookDay => 'Day';

  @override
  String get bookTime => 'Time';

  @override
  String bookTeacherTime(String time) {
    return 'Teacher: $time';
  }

  @override
  String get bookNoSlot => 'No free times in the coming days.';

  @override
  String get bookSlotTaken => 'That time was just taken. Choose another.';

  @override
  String get bookNoCredits => 'Not enough lesson credits for this lesson.';

  @override
  String get bookAskGuardian => 'Ask your guardian to add lessons.';

  @override
  String get bookSeePlans => 'See plans';

  @override
  String get bookReview => 'Review';

  @override
  String get bookReviewTitle => 'Check your booking';

  @override
  String get bookConfirm => 'Confirm booking';

  @override
  String get bookChange => 'Change the time';

  @override
  String get bookFailed => 'We could not book it. Try again.';

  @override
  String get bookDone => 'Your lesson is booked';

  @override
  String get bookAddCalendar => 'Add to calendar';

  @override
  String bookCalendar(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'added': 'Added to your calendar.',
      'denied': 'Calendar access was not allowed.',
      'unavailable': 'The calendar cannot be reached from this app yet.',
      'other': 'We could not add it to your calendar.',
    });
    return '$_temp0';
  }

  @override
  String get bookToSchedule => 'Go to my schedule';

  @override
  String get bookTitle => 'Book a lesson';

  @override
  String get teachersSearch => 'Search teachers';

  @override
  String get teachersNoMatch => 'No teacher matches. Try fewer filters.';

  @override
  String teachersNextSlot(String time) {
    return 'Next free time: $time';
  }

  @override
  String get teachersTajweed => 'Tajweed';

  @override
  String get teachersHifz => 'Memorization';

  @override
  String get teachersIjazah => 'Ijazah';

  @override
  String get teachersFemale => 'Female teacher';

  @override
  String get teachersMale => 'Male teacher';

  @override
  String get teachersArabic => 'Arabic';

  @override
  String get teachersEnglish => 'English';

  @override
  String get teachersThisWeek => 'Free this week';

  @override
  String get plansCompare => 'Compare plans';

  @override
  String get plansLessonsPerMonth => 'Lessons a month';

  @override
  String get plansMinutes => 'Minutes per lesson';

  @override
  String get plansPrice => 'Price';

  @override
  String get plansFaq => 'Common questions';

  @override
  String get recoverTitle => 'Reset your password';

  @override
  String get recoverIntro =>
      'Enter the e-mail or phone number you signed up with.';

  @override
  String get recoverContact => 'E-mail or phone number';

  @override
  String get recoverSend => 'Send the code';

  @override
  String recoverSent(String contact) {
    return 'If an account uses $contact, we sent it a code.';
  }

  @override
  String get recoverResend => 'Send the code again';

  @override
  String get recoverNewPassword => 'New password';

  @override
  String get recoverSave => 'Save the password';

  @override
  String get recoverDone =>
      'Your password was changed. Sign in with the new one.';

  @override
  String get recoverToSignIn => 'Back to sign in';

  @override
  String get recoverContactInvalid => 'Check the e-mail or phone number.';

  @override
  String get recoverCodeWrong => 'That code is not right.';

  @override
  String get recoverCodeExpired => 'The code expired. Ask for a new one.';

  @override
  String get recoverTooMany => 'Too many tries. Wait a little and try again.';

  @override
  String get recoverFailed => 'Something went wrong. Try again.';

  @override
  String get supportReplyTime => 'We reply as soon as we can.';

  @override
  String get supportFaq => 'Common questions';

  @override
  String get supportSearch => 'Search the questions';

  @override
  String get supportNoMatch => 'No question matches.';

  @override
  String supportCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'lessons': 'Lessons',
      'payments': 'Payments',
      'technical': 'Technical',
      'account': 'Account',
      'other': 'Kids',
    });
    return '$_temp0';
  }

  @override
  String supportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'open': 'Open',
      'waitingForYou': 'Waiting for you',
      'other': 'Solved',
    });
    return '$_temp0';
  }

  @override
  String get supportContact => 'Contact us';

  @override
  String get supportTickets => 'My requests';

  @override
  String get supportNoTickets => 'You have no requests yet.';

  @override
  String get supportSignIn => 'Sign in to contact us and follow your requests.';

  @override
  String get supportAskGuardian => 'Ask your guardian to contact us for you.';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportMessage => 'Your message';

  @override
  String get supportSend => 'Send';

  @override
  String get supportFillBoth => 'Write a subject and a message.';

  @override
  String get supportNotSent => 'It was not sent. Try again.';

  @override
  String get supportReply => 'Reply';

  @override
  String get supportTeam => 'Support team';

  @override
  String get supportYou => 'You';

  @override
  String get revisionTitle => 'Today’s revision';

  @override
  String revisionRange(int from, int to) {
    return 'Ayahs $from to $to';
  }

  @override
  String revisionWhy(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'weak': 'needs strengthening',
      'other': 'due today',
    });
    return '$_temp0';
  }

  @override
  String revisionMinutes(int minutes) {
    return 'About $minutes min';
  }

  @override
  String revisionProgress(int current, int total) {
    return 'Task $current of $total';
  }

  @override
  String get revisionHowDidItGo => 'How did it go?';

  @override
  String revisionRating(String rating) {
    String _temp0 = intl.Intl.selectLogic(rating, {
      'strong': 'Strong',
      'ok': 'OK',
      'other': 'Weak',
    });
    return '$_temp0';
  }

  @override
  String get revisionDone => 'Done';

  @override
  String get revisionNotSaved => 'Not saved. Try again.';

  @override
  String get revisionAllDone => 'Today’s revision is done';

  @override
  String get revisionMapNote =>
      'Your memory map updates from this. Your teacher’s checks come first.';

  @override
  String get revisionToMap => 'See my memory map';

  @override
  String get compWhoCanJoin => 'Who can join';

  @override
  String get compRules => 'Rules';

  @override
  String get compSchedule => 'Schedule';

  @override
  String get compJudging => 'Judging';

  @override
  String get compRegister => 'Register';

  @override
  String get compRegistered => 'You are registered';

  @override
  String get compClosed => 'Registration is closed';

  @override
  String get compAskGuardian => 'Ask your guardian to register you.';

  @override
  String get compNotRegistered => 'You were not registered. Try again.';

  @override
  String get appealReasonTitle => 'What should be looked at again?';

  @override
  String appealReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'scoring': 'The score',
      'technical': 'A technical problem',
      'rules': 'How a rule was applied',
      'other': 'Something else',
    });
    return '$_temp0';
  }

  @override
  String get appealDetails => 'Tell us what happened';

  @override
  String get appealSend => 'Send the request';

  @override
  String get appealConfirm => 'Send this review request?';

  @override
  String get appealFill => 'Choose a reason and write the details.';

  @override
  String get appealNotSent => 'It was not sent. Try again.';

  @override
  String appealStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'received': 'Received',
      'inReview': 'In review',
      'other': 'Decided',
    });
    return '$_temp0';
  }

  @override
  String get appealReached => 'Done';

  @override
  String get appealWaiting => 'Not yet';

  @override
  String get appealAskGuardian =>
      'Ask your guardian to request a review for you.';
}
