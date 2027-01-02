// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أكاديمية أُسَيْد';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonThemeToggle => 'الوضع الليلي/النهاري';

  @override
  String get commonNotificationsSettings => 'الإشعارات والإعدادات';

  @override
  String get commonHelpSupport => 'المساعدة والدعم';

  @override
  String get commonBottomNav => 'التنقل السفلي';

  @override
  String get commonProgress => 'نسبة التقدّم';

  @override
  String get commonSampleData => 'بيانات توضيحية';

  @override
  String get commonOwnerContent => 'مطلوب من الأكاديمية';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'التأكيد';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonOn => 'مفعّل';

  @override
  String get commonOff => 'مغلق';

  @override
  String get commonChange => 'غيّر';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonSave => 'احفظ';

  @override
  String get commonRequiredMark => '*';

  @override
  String get commonToday => 'اليوم';

  @override
  String get commonSeparator => ' · ';

  @override
  String commonTimeWithOffset(String time, String offset) {
    return '$time (⁦$offset⁩)';
  }

  @override
  String commonZoneWithOffset(String city, String offset) {
    return '$city (⁦$offset⁩)';
  }

  @override
  String get lessonJoinWindowNote => 'الزر يعمل قبل الحصة بعشر دقائق.';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabMemory => 'الحفظ';

  @override
  String get tabLessons => 'الحصص';

  @override
  String get tabChallenges => 'التحديات';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get tabReports => 'التقارير';

  @override
  String get tabKidsMission => 'مهمتي';

  @override
  String get tabKidsPath => 'طريقي';

  @override
  String get tabKidsStars => 'نجومي';

  @override
  String get tabKidsMe => 'أنا';

  @override
  String get stateLoading => 'جارٍ التحميل…';

  @override
  String get stateEmptyTitle => 'لا توجد بيانات لعرضها بعد';

  @override
  String get stateEmptyBody =>
      'عند توفر عناصر جديدة ستظهر هنا. يمكنك البدء من الإجراء الرئيسي.';

  @override
  String get stateErrorTitle => 'تعذّر تحميل البيانات';

  @override
  String stateErrorBody(String code) {
    return 'تحقق من الاتصال ثم أعد المحاولة. لن يضيع أي إدخال محفوظ. رمز الخطأ: ⁦$code⁩';
  }

  @override
  String get stateRetry => 'أعد المحاولة';

  @override
  String get stateDeniedTitleLearner => 'هذه الصفحة غير متاحة لحسابك';

  @override
  String get stateDeniedBodyLearner =>
      'إن كنت قاصرًا، تُفتح بعض الأقسام بعد موافقة ولي الأمر. تواصل مع الدعم إن رأيت أن هذا خطأ.';

  @override
  String get stateDeniedTitleTeacher => 'هذا الإجراء خارج صلاحياتك';

  @override
  String get stateDeniedBodyTeacher =>
      'الصلاحيات تُحدَّد من الخادم حسب دورك والمتعلمين المسندين إليك. اطلب الوصول من مشرفك مع ذكر السبب.';

  @override
  String get stateBackToHome => 'العودة للرئيسية';

  @override
  String get stateContactSupport => 'تواصل مع الدعم';

  @override
  String get stateOfflineTitle => 'أنت غير متصل';

  @override
  String get stateOfflineBodyLearner =>
      'نعرض آخر نسخة محفوظة من وِردك وخطتك. التسجيلات والإجابات تبقى على جهازك وتُرسل عند عودة الاتصال. لا دفع دون اتصال.';

  @override
  String get stateOfflineBodyTeacher =>
      'تُحفظ مسودات التقارير على هذا الجهاز تلقائيًا وتُرفع عند عودة الاتصال. لا يمكن بدء حصة أو اعتماد خطة دون اتصال.';

  @override
  String get stateReconnect => 'أعد الاتصال';

  @override
  String get connectionNoNetwork => 'لا يوجد اتصال بالإنترنت';

  @override
  String get connectionUnreachable => 'تعذّر الاتصال الآن';

  @override
  String get connectionChecking => 'جارٍ الاتصال…';

  @override
  String get connectionRestored => 'عاد الاتصال';

  @override
  String get gateUpdateTitle => 'حدِّث التطبيق للمتابعة';

  @override
  String get gateUpdateBody =>
      'هذا الإصدار لم يعد مدعومًا. حدِّث الآن لتواصل التعلّم.';

  @override
  String gateYourVersion(String version) {
    return 'إصدارك $version';
  }

  @override
  String gateRequiredVersion(String version) {
    return 'المطلوب $version';
  }

  @override
  String get gateWhatsNew => 'الجديد في هذا الإصدار';

  @override
  String get gateUpdateAction => 'حدِّث الآن';

  @override
  String get gateNoStoreLink => 'افتح متجر التطبيقات على جهازك للتحديث.';

  @override
  String get gateMaintenanceTitle => 'سنعود قريبًا';

  @override
  String get gateMaintenanceBody =>
      'نعمل على تحسين أُسَيْد. حاول مرة أخرى بعد قليل.';

  @override
  String gateMaintenanceUntil(String time) {
    return 'العودة المتوقعة $time';
  }

  @override
  String get gateMaintenanceAuto =>
      'سيُفتح التطبيق تلقائيًا عند انتهاء الصيانة.';

  @override
  String get gateOptionalTitle => 'يتوفر إصدار جديد';

  @override
  String gateOptionalBody(String version) {
    return 'حدِّث إلى الإصدار $version لتحصل على أحدث التحسينات.';
  }

  @override
  String get gateLater => 'لاحقًا';

  @override
  String get stateUpToDate => 'البيانات محدَّثة الآن';

  @override
  String get stateSaved => 'تم حفظ التغييرات';

  @override
  String get stateReady => 'جاهز';

  @override
  String stateRateLimited(String seconds) {
    return 'محاولات كثيرة. أعد المحاولة بعد ⁦$seconds⁩ ث.';
  }

  @override
  String get stateConflictTitle => 'غيّر شخص آخر هذه البيانات';

  @override
  String get stateConflictBody =>
      'قارن النسختين واحتفظ بالقيمة الصحيحة لكل حقل.';

  @override
  String get stateConflictMine => 'نسختي';

  @override
  String get stateConflictTheirs => 'نسخة الخادم';

  @override
  String get slideHint => 'اسحب للتأكيد، أو اضغط مرتين';

  @override
  String get slideArmed => 'اضغط مرة أخرى للتأكيد';

  @override
  String get slideConfirmed => 'تم التأكيد';

  @override
  String get splashSubtitle => 'لتحفيظ القرآن الكريم';

  @override
  String get splashTagline => 'اقرأ بصوتٍ تدنو له الملائكة';

  @override
  String get splashPreparing => 'جارٍ تجهيز وِردك…';

  @override
  String splashVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginHero => 'احفظ القرآن مع معلمٍ يعرفك';

  @override
  String get loginWelcome => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لتكمل وِردك وحصصك.';

  @override
  String get loginSecure => 'دخول آمن';

  @override
  String get loginContactLabel => 'البريد أو الهاتف';

  @override
  String get loginContactHint => 'name@example.com';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginShowPassword => 'إظهار كلمة المرور';

  @override
  String get passwordHide => 'إخفاء كلمة المرور';

  @override
  String get passwordCapsLock => 'مفتاح الأحرف الكبيرة (Caps Lock) مفعّل';

  @override
  String get passwordRulesTitle => 'كلمة المرور تحتاج إلى';

  @override
  String get passwordRuleLength => '٨ أحرف على الأقل';

  @override
  String get passwordRuleDigit => 'رقم واحد على الأقل';

  @override
  String get loginRememberMe => 'تذكّرني';

  @override
  String get loginForgot => 'نسيت كلمة المرور؟';

  @override
  String get loginSubmit => 'دخول';

  @override
  String get loginOr => 'أو تابع باستخدام';

  @override
  String get loginPhoneCode => 'رمز على الهاتف';

  @override
  String get loginBiometrics => 'البصمة';

  @override
  String get loginNewHere => 'ليس لديك حساب؟';

  @override
  String get loginCreateAccount => 'أنشئ حساب متعلم';

  @override
  String get loginTeacher => 'دخول المعلم';

  @override
  String get loginPhoneInvalid => 'أدخل رقم هاتف صحيحًا.';

  @override
  String get phoneSearchCountry => 'ابحث باسم الدولة أو الرمز';

  @override
  String get phonePickerTitle => 'اختر رمز الدولة';

  @override
  String get phoneSuggested => 'الأكثر استخدامًا';

  @override
  String get phoneAllCountries => 'كل الدول';

  @override
  String get phoneNoMatch => 'لا توجد دولة تطابق بحثك';

  @override
  String phoneCountryCode(String country, String code) {
    return 'رمز الدولة: $country $code. تغيير';
  }

  @override
  String get loginFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get registerTitle => 'أنشئ حساب متعلم';

  @override
  String get registerSubtitle =>
      'حساب واحد لكل الأعمار. للقُصّر نطلب موافقة ولي الأمر لاحقًا.';

  @override
  String get registerName => 'الاسم';

  @override
  String get registerEmail => 'البريد الإلكتروني';

  @override
  String get registerPhone => 'رقم الهاتف';

  @override
  String get registerPhoneHint => 'سنرسل رمز تحقق من ٦ أرقام.';

  @override
  String get registerPasswordHint => '٨ أحرف على الأقل، منها رقم.';

  @override
  String get registerCountry => 'البلد';

  @override
  String get registerCountryHint => 'اقتراح من موقعك — يمكنك تغييره.';

  @override
  String get registerAgeBand => 'الفئة العمرية';

  @override
  String get registerAgeAdult => '١٨ فأكثر';

  @override
  String get registerAgeTeen => '١٣–١٧';

  @override
  String get registerAgeChild => 'أقل من ١٣';

  @override
  String get registerTerms => 'أوافق على الشروط وسياسة الخصوصية';

  @override
  String get registerReminders => 'أرغب في تلقي تذكيرات تعليمية اختيارية';

  @override
  String get registerSubmit => 'أنشئ الحساب';

  @override
  String get registerHaveAccount => 'لديك حساب؟';

  @override
  String get registerLogin => 'سجّل الدخول';

  @override
  String get registerCodeSent => 'أرسلنا رمز التحقق';

  @override
  String get registerEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get registerTermsRequired =>
      'يلزم قبول الشروط وسياسة الخصوصية للمتابعة.';

  @override
  String get registerSectionAccount => 'بيانات الحساب';

  @override
  String get registerSectionProfile => 'معلومات عنك';

  @override
  String get registerEmailHelper => 'سنرسل رمز تحقق من ٦ أرقام إلى هذا البريد.';

  @override
  String get countryAe => 'الإمارات';

  @override
  String get countryKw => 'الكويت';

  @override
  String get countryQa => 'قطر';

  @override
  String get countryBh => 'البحرين';

  @override
  String get countryOm => 'عُمان';

  @override
  String get otpTitle => 'أرسلنا رمز التحقق';

  @override
  String get otpSubtitle => 'سنرسل رمز تحقق.';

  @override
  String otpEnterCode(String contact) {
    return 'أدخل الرمز المكوّن من ٦ أرقام المرسل إلى ⁦$contact⁩';
  }

  @override
  String get otpCodeLabel => 'رمز التحقق';

  @override
  String get otpVerify => 'تحقّق';

  @override
  String get otpInvalid => 'الرمز غير صحيح. حاول مرة أخرى.';

  @override
  String get otpResend => 'أعد إرسال الرمز';

  @override
  String otpResendIn(String seconds) {
    return 'إعادة الإرسال بعد ⁦$seconds⁩ ث';
  }

  @override
  String get otpVerified => 'تم التحقق من حسابك';

  @override
  String get otpChangeContact => 'تغيير البريد أو الهاتف';

  @override
  String todayGreeting(String name) {
    return 'السلام عليكم، $name';
  }

  @override
  String get todaySubtitle => 'وِرد اليوم جاهز. خطوة ثابتة.';

  @override
  String todayNextLesson(String when) {
    return 'حصتك القادمة · $when';
  }

  @override
  String todayLessonMeta(String program, String teacher) {
    return '$program · أ. $teacher';
  }

  @override
  String get todaySlideJoin => 'اسحب لدخول الحصة';

  @override
  String get todayStartHere => 'ابدأ من هنا';

  @override
  String get todayWirdTitle => 'وِرد اليوم';

  @override
  String get todayWirdDue => 'مستحقة اليوم';

  @override
  String get todayWirdFromPlan => 'من خطتك';

  @override
  String todayWirdReview(String surah, String from, String to) {
    return 'مراجعة: $surah $from–$to';
  }

  @override
  String todayWirdNew(String surah, String from, String to) {
    return 'حفظ: $surah $from–$to';
  }

  @override
  String todayStartTask(String surah, String from, String to, String minutes) {
    return 'مراجعة $surah $from–$to · $minutes دقائق';
  }

  @override
  String get todayCoachLink => 'المرافق الذكي';

  @override
  String get todayExamLink => 'اختبار تجويد';

  @override
  String get aiAwaiting => 'اقتراح — بانتظار المعلم';

  @override
  String get aiApproved => 'اعتمده المعلم';

  @override
  String get aiDeclined => 'رفضه المعلم';

  @override
  String get aiWhyThis => 'لماذا هذا الاقتراح؟';

  @override
  String get aiDismiss => 'إخفاء';

  @override
  String aiSource(String ref) {
    return 'المصدر: تقرير الحصة ⁦$ref⁩ · نموذج توضيحي';
  }

  @override
  String get aiSuggestionsOnly => 'اقتراحات فقط — يعتمدها معلمك';

  @override
  String get classroomTitle => 'الحصة المباشرة';

  @override
  String get classroomCallTitle => 'عُدنا بعد مكالمة هاتفية';

  @override
  String get classroomCallBody => 'الميكروفون متوقف. فعّله للمتابعة.';

  @override
  String get classroomVideoArea => 'منطقة الفيديو';

  @override
  String get classroomTeacherVideo => 'فيديو المعلم';

  @override
  String get classroomYou => 'أنت';

  @override
  String get classroomUnmute => 'تشغيل الميكروفون';

  @override
  String get classroomCamera => 'الكاميرا';

  @override
  String get classroomReader => 'القارئ';

  @override
  String get classroomRaiseHand => 'رفع اليد';

  @override
  String get classroomLeave => 'إنهاء الحصة';

  @override
  String get classroomReconnecting => 'إعادة اتصال';

  @override
  String get classroomConnectionLost => 'فقد الاتصال';

  @override
  String get classroomConnecting => 'جارٍ الاتصال…';

  @override
  String get classroomConsentOff =>
      'التسجيل وتحليل الذكاء الاصطناعي متوقفان حتى تأكيد الموافقة ودعم المزوّد.';

  @override
  String get quranLicensedPending => 'نص مرخّص — قيد الاعتماد';

  @override
  String get quranAyahPlaceholder => 'نص الآية من المصدر القرآني المعتمد';

  @override
  String get quranSourceNote =>
      'المصدر: خدمة المحتوى القرآني (Tanzil/KFGQPC — قرار O-06). لا يُكتب يدويًا ولا يولّده الذكاء الاصطناعي.';

  @override
  String get scheduleUpcoming => 'القادمة';

  @override
  String get schedulePast => 'السابقة';

  @override
  String get scheduleInApp => 'داخل التطبيق';

  @override
  String scheduleExternal(String provider) {
    return '$provider (خارجي)';
  }

  @override
  String get scheduleBook => 'احجز حصة';

  @override
  String get scheduleEmpty => 'لا حصص قادمة';

  @override
  String get scheduleJoin => 'ادخل الحصة';

  @override
  String scheduleJoinOpensAt(String time) {
    return 'يُفتح الدخول $time';
  }

  @override
  String get scheduleJoinOpen => 'متاحة الآن';

  @override
  String get scheduleEnded => 'انتهى وقت الحصة';

  @override
  String scheduleDuration(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get schedulePastEmpty => 'لا حصص سابقة بعد';

  @override
  String get scheduleStatusReserved => 'محجوزة';

  @override
  String get scheduleStatusConfirmed => 'مؤكدة';

  @override
  String get scheduleStatusReschedule => 'بانتظار إعادة الجدولة';

  @override
  String get scheduleStatusCancelled => 'ملغاة';

  @override
  String get scheduleStatusCompleted => 'مكتملة';

  @override
  String get scheduleStatusDisputed => 'قيد المراجعة';

  @override
  String get memoryTitle => 'خريطة الحفظ';

  @override
  String get memoryVerified => 'مُثبت';

  @override
  String get memoryReviewDue => 'مراجعة مستحقة';

  @override
  String get memoryInProgress => 'قيد الحفظ';

  @override
  String get memoryStrengthen => 'يحتاج تقوية';

  @override
  String get memoryNotStarted => 'لم يبدأ';

  @override
  String memoryJuz(String number) {
    return 'الجزء $number';
  }

  @override
  String memoryHighlight(String number) {
    return 'الجزء $number · مراجعة مستحقة';
  }

  @override
  String get memoryReviewNow => 'راجع الآن';

  @override
  String get coachBannerTitle => 'مرافقك الدراسي';

  @override
  String get coachBannerBody => 'يقترح ولا يقرر.';

  @override
  String get examOfflineTitle => 'أنت غير متصل — إجاباتك محفوظة على الجهاز';

  @override
  String get examOfflineBody =>
      'سنزامنها عند عودة الاتصال. التسليم النهائي يتطلب اتصالًا.';

  @override
  String examQuestion(String number) {
    return 'السؤال $number';
  }

  @override
  String get examSubmit => 'سلّم الاختبار';

  @override
  String get examSubmitOffline => 'يتفعّل التسليم عند الاتصال.';

  @override
  String get examLeaveTitle => 'مغادرة الاختبار؟';

  @override
  String get examLeaveBody => 'تبقى إجاباتك محفوظة على هذا الجهاز.';

  @override
  String get examTimerLabel => 'الوقت المتبقي';

  @override
  String get compBannerTitle => 'تحدياتك';

  @override
  String get compBannerBody => 'اختيارية ونتيجتك خاصة بك.';

  @override
  String get compMatches => 'مناسبة لمستواك';

  @override
  String get compDetails => 'التفاصيل';

  @override
  String get compProvisional => 'نتائج مبدئية';

  @override
  String compScore(String score) {
    return 'نتيجتك: $score — خاصة بك';
  }

  @override
  String get compRequestReview => 'طلب مراجعة';

  @override
  String get teacherTitle => 'يومي';

  @override
  String get teacherLearnersTitle => 'متعلمو اليوم';

  @override
  String teacherLessonCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حصة',
      few: '$n حصص',
      two: '$n حصتان',
      one: '$n حصة',
    );
    return '$_temp0';
  }

  @override
  String teacherFirstIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أولها خلال $n دقيقة',
      few: 'أولها خلال $n دقائق',
    );
    return '$_temp0';
  }

  @override
  String get teacherParticipants => 'المشاركون';

  @override
  String get teacherTodayCard => 'حصص اليوم';

  @override
  String get teacherStart => 'ابدأ';

  @override
  String teacherRowTitle(String time, String learner) {
    return '$time · $learner';
  }

  @override
  String get teacherMinor => '(قاصر)';

  @override
  String teacherReportFor(String learner) {
    return 'تقرير $learner';
  }

  @override
  String get teacherReportDue => 'مستحق خلال ٢٤ ساعة';

  @override
  String get teacherWrite => 'اكتب';

  @override
  String get reportTitle => 'تقرير الحصة';

  @override
  String get reportAttendance => 'الحضور';

  @override
  String get reportAttended => 'حضر كاملًا';

  @override
  String get reportPartial => 'حضر جزئيًا';

  @override
  String get reportNoShow => 'لم يحضر';

  @override
  String get reportNote => 'ملاحظة للمتعلم';

  @override
  String get reportDraftSaved => 'محفوظ كمسودة على الجهاز';

  @override
  String get reportSlidePublish => 'اسحب للنشر';

  @override
  String get reportPublished => 'نُشر التقرير';

  @override
  String get accountAppStyle => 'شكل التطبيق حسب العمر';

  @override
  String get accountAppStyleModes => 'الأطفال · الاحترافي · المبسّط';

  @override
  String get accountAppearance => 'المظهر';

  @override
  String get accountThemeAuto => 'تلقائي (حسب الجهاز)';

  @override
  String get accountThemeLight => 'فاتح';

  @override
  String get accountThemeDark => 'داكن';

  @override
  String get accountThemeNote =>
      'الوضع التلقائي يتبع إعداد النظام، ويُحفظ اختيارك على هذا الجهاز وحسابك.';

  @override
  String get accountRegion => 'المنطقة واللغة';

  @override
  String get accountNotifications => 'الإشعارات';

  @override
  String get accountNotificationsSub => 'التذكيرات وساعات الهدوء';

  @override
  String get accountPermissions => 'أذونات الجهاز';

  @override
  String get accountPrivacy => 'الخصوصية والموافقات';

  @override
  String get accountLogout => 'تسجيل الخروج';

  @override
  String get accountLogoutConfirm =>
      'ستحتاج إلى تسجيل الدخول مجددًا على هذا الجهاز.';

  @override
  String get styleTitle => 'شكل التطبيق';

  @override
  String get styleHeading => 'اختر شكل التطبيق المناسب';

  @override
  String get styleSub => 'يمكنك تغييره في أي وقت من «حسابي».';

  @override
  String get styleKidsTitle => 'الأطفال — مغامرة الحفظ';

  @override
  String get styleKidsBody =>
      'مهام يومية قصيرة، نجوم وشارات خاصة بك، وطريق حفظ مضيء. بإشراف ولي الأمر.';

  @override
  String get styleProTitle => 'الاحترافي';

  @override
  String get styleProBody =>
      'كل الأدوات: خطتك، خريطة الحفظ، الحصص، التحديات والتقارير.';

  @override
  String get styleSuggested => 'مقترح لعمرك';

  @override
  String styleAgeRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String styleAgeFrom(String from) {
    return '+$from';
  }

  @override
  String get styleUnder13Title => 'للمتعلمين دون ١٣ عامًا';

  @override
  String get styleUnder13Body => 'ولي الأمر هو من يختار شكل التطبيق ويغيّره.';

  @override
  String get styleSave => 'حفظ الاختيار';

  @override
  String get regionLanguage => 'لغة الواجهة';

  @override
  String get regionCountry => 'البلد';

  @override
  String get regionTimezone => 'المنطقة الزمنية';

  @override
  String get regionIndependent => 'كل إعداد مستقل عن الآخر';

  @override
  String get regionSaved => 'حُفظ · لم تتغير مواعيدك';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get countrySa => 'السعودية';

  @override
  String get countrySaShort => 'السعودية';

  @override
  String get countryEg => 'مصر';

  @override
  String get currencySar => 'ر.س';

  @override
  String get currencyEgp => 'ج.م';

  @override
  String get cityRiyadh => 'الرياض';

  @override
  String get cityCairo => 'القاهرة';

  @override
  String regionCountryOption(String country, String currency) {
    return '$country · $currency';
  }

  @override
  String regionZoneOption(String zoneId, String city) {
    return '⁦$zoneId⁩ — $city';
  }

  @override
  String get kidsMissionTitle => 'مهمتي';

  @override
  String kidsHi(String name) {
    return 'أهلًا يا $name!';
  }

  @override
  String kidsStars(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n نجمة',
      few: '$n نجوم',
    );
    return '$_temp0';
  }

  @override
  String kidsBadges(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n شارة',
      few: '$n شارات',
    );
    return '$_temp0';
  }

  @override
  String get kidsTodayMission => 'مهمة اليوم';

  @override
  String get kidsMissionSteps => 'استمع ← كرّر مع القارئ ← سمّع لمعلمك';

  @override
  String get kidsStartMission => 'ابدأ المهمة';

  @override
  String get kidsLessonCard => 'حصتك مع المعلم';

  @override
  String kidsLessonAt(String time) {
    return 'اليوم الساعة $time';
  }

  @override
  String get kidsJoin => 'ادخل';

  @override
  String get kidsWeekTitle => 'قناديل الأسبوع';

  @override
  String kidsWeekLit(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أنرت $n قنديلًا هذا الأسبوع. كل يوم تقرأ فيه يضيء قنديلًا.',
      few: 'أنرت $n قناديل هذا الأسبوع. كل يوم تقرأ فيه يضيء قنديلًا.',
    );
    return '$_temp0';
  }

  @override
  String get kidsDaySa => 'س';

  @override
  String get kidsDaySu => 'ح';

  @override
  String get kidsDayMo => 'ن';

  @override
  String get kidsDayTu => 'ث';

  @override
  String get kidsDayWe => 'ر';

  @override
  String get kidsDayTh => 'خ';

  @override
  String get kidsDayFr => 'ج';

  @override
  String get kidsNoteTitle => 'رسالة من معلمك';

  @override
  String kidsPathTitle(String surah) {
    return 'طريق سورة $surah';
  }

  @override
  String kidsPathProgress(String done, String total) {
    return '$done من $total محطات';
  }

  @override
  String get kidsPathStations => 'محطات الحفظ';

  @override
  String kidsPathAyat(String from, String to) {
    return 'الآيات $from–$to';
  }

  @override
  String get kidsPathMastered => 'أتقنتها';

  @override
  String get kidsPathHere => 'أنت هنا';

  @override
  String get kidsPathComing => 'قريبًا';

  @override
  String get kidsPathSurahReview => 'مراجعة السورة';

  @override
  String kidsPathFinish(String badge) {
    return 'في نهاية الطريق: شارة «$badge»';
  }

  @override
  String get kidsPathContinue => 'أكمل المحطة الحالية';

  @override
  String get kidsStarsTitle => 'نجومي وشاراتي';

  @override
  String get kidsBadgesLabel => 'الشارات';

  @override
  String get kidsBadgeLocked => 'لم تُفتح بعد';

  @override
  String get kidsPrivateTitle => 'نجومك لك وحدك';

  @override
  String get kidsPrivateBody =>
      'لا يراها أحد غيرك وولي أمرك ومعلمك. لا ترتيب ولا منافسة.';

  @override
  String get kidsEarnStar => 'اكسب نجمة اليوم';

  @override
  String get kidsStarsEmpty => 'ستظهر نجومك هنا';

  @override
  String get kidsLanternTitle => 'لون قنديلي';

  @override
  String get kidsLanternGold => 'ذهبي';

  @override
  String get kidsLanternMint => 'نعناعي';

  @override
  String get kidsLanternSky => 'سماوي';

  @override
  String get kidsLanternCoral => 'مرجاني';

  @override
  String get kidsReadAloud => 'اقرأ لي التعليمات بصوت عالٍ';

  @override
  String get kidsReadAloudSub => 'مفيد لمن يتعلم القراءة';

  @override
  String get kidsSounds => 'أصوات الاحتفال';

  @override
  String get kidsSoundsSub => 'عند إنهاء مهمة';

  @override
  String get kidsGuardianTitle => 'إعدادات ولي الأمر';

  @override
  String get kidsGuardianBody =>
      'شكل التطبيق، الموافقات، والحصص — تحتاج رمز ولي الأمر.';

  @override
  String get kidsGuardianOpen => 'افتح بإذن ولي الأمر';

  @override
  String get kidsPinLabel => 'رمز ولي الأمر';

  @override
  String get kidsPinWrong => 'الرمز غير صحيح.';

  @override
  String get webFallbackBody =>
      'هذه الخطوة متاحة حاليًا على موقع أكاديمية أُسَيْد.';

  @override
  String get homeShortcuts => 'اختصارات';

  @override
  String get homeShortcutReview => 'مراجعة اليوم';

  @override
  String get homeShortcutMemory => 'خريطة الحفظ';

  @override
  String get homeShortcutCoach => 'المرافق الذكي';

  @override
  String get homeShortcutExam => 'اختبار تجويد';

  @override
  String get homeShortcutLessons => 'حصصي';

  @override
  String get homeShortcutChallenges => 'التحديات';

  @override
  String homeWirdDone(String percent) {
    return 'أنجزت $percent٪ من وِرد اليوم';
  }

  @override
  String homePercent(String percent) {
    return '$percent٪';
  }

  @override
  String get homePlansTitle => 'الباقات';

  @override
  String get homePlansAll => 'كل الباقات';

  @override
  String get homePlansNote => 'الأسعار من قائمة أسعار بلدك المعتمدة.';

  @override
  String homePlanLessons(int count, String n, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حصة شهريًا · $minutes دقيقة',
      few: '$n حصص شهريًا · $minutes دقيقة',
      two: 'حصتان شهريًا · $minutes دقيقة',
      one: 'حصة واحدة شهريًا · $minutes دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get homePlanPriceSoon => 'الأسعار قريبًا في بلدك';

  @override
  String get homePlanTax => 'شامل الضريبة إن وُجدت';

  @override
  String get homePlanYours => 'باقتك الحالية';

  @override
  String get homePlanSwitch => 'غيّر إلى هذه الباقة';

  @override
  String get homePlanIncludes => 'كل الباقات تشمل';

  @override
  String get homePlanInclude1 => 'خطة حفظ ومراجعة يعتمدها معلمك';

  @override
  String get homePlanInclude2 => 'تقرير بعد كل حصة';

  @override
  String get homePlanInclude3 => 'خريطة الحفظ وتذكير المراجعة';

  @override
  String get homePlanInclude4 => 'مواعيد بتوقيتك المحلي';

  @override
  String get homeSubscriptionTitle => 'اشتراكي';

  @override
  String homeYourPlanNamed(String plan) {
    return 'باقتك: $plan';
  }

  @override
  String get homePlanOther => 'تريد باقة أخرى؟';

  @override
  String get homePlanChange => 'غيّر باقتك';

  @override
  String get homeTeachersTitle => 'معلمون مميزون';

  @override
  String get homeTeachersAll => 'كل المعلمين';

  @override
  String get homeTeachersNote =>
      'يختارهم الإشراف الأكاديمي — ليست إعلانات مدفوعة.';

  @override
  String get homeTeachersNoRatings =>
      'لا نعرض تقييمات أو أعداد طلاب غير موثّقة.';

  @override
  String get homeTeacherVerified => 'مؤهلات موثّقة';

  @override
  String get homeTeacherIjazah => 'مسار الإجازة';

  @override
  String get homeTeacherViewProfile => 'عرض الملف';

  @override
  String get homeTeacherTeachesChildren => 'يدرّس: أطفال';

  @override
  String get homeTeacherTeachesAdults => 'يدرّس: بالغين';

  @override
  String get homeTeacherTeachesAll => 'يدرّس: أطفال · بالغين';

  @override
  String get homePlanPerMonth => '/ شهريًا';

  @override
  String get homePlanUsageLabel => 'الحصص هذا الشهر';

  @override
  String homePlanUsage(String used, String total) {
    return '$used من $total';
  }

  @override
  String homePlanLeft(int count, String left, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي لك هذا الشهر $left حصة من $total.',
      few: 'بقي لك هذا الشهر $left حصص من $total.',
      two: 'بقيت لك هذا الشهر حصتان من $total.',
      one: 'بقيت لك هذا الشهر حصة واحدة من $total.',
      zero: 'لم يبقَ لك هذا الشهر أي حصة من $total.',
    );
    return '$_temp0';
  }

  @override
  String get teacherProfileTitle => 'ملف المعلم';

  @override
  String get teacherSafeguardingBadge => 'فحص الحماية مكتمل';

  @override
  String get teacherFactLanguages => 'اللغات';

  @override
  String get teacherFactRiwayah => 'الرواية';

  @override
  String get teacherFactTeaches => 'يدرّس';

  @override
  String get teacherFactLength => 'مدة الحصة';

  @override
  String teacherMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get teacherAudienceChildren => 'أطفال';

  @override
  String get teacherAudienceAdults => 'بالغون';

  @override
  String get teacherAudienceAll => 'أطفال · بالغون';

  @override
  String get teacherAbout => 'نبذة';

  @override
  String get teacherCredentials => 'المؤهلات';

  @override
  String get teacherIjazahChain => 'الإجازة والسند';

  @override
  String get teacherIjazahPending => 'الجهة والتاريخ بعد التحقق';

  @override
  String get teacherVerifiedChip => 'موثّق';

  @override
  String get teacherSafeguardingCheck => 'فحص الحماية';

  @override
  String get teacherCompleted => 'مكتمل';

  @override
  String get teacherSpecialties => 'التخصصات';

  @override
  String get teacherApproach => 'أسلوب التدريس';

  @override
  String get teacherBook => 'احجز تقييم مستوى مع هذا المعلم';

  @override
  String homePlanRenews(String date) {
    return 'يتجدد يوم $date.';
  }

  @override
  String get homeHeadlineLead => 'وِردك اليوم جاهز،';

  @override
  String get homeHeadlineTail => 'وخطوة ثابتة كل يوم.';

  @override
  String homeDueRevisions(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مراجعة مستحقة',
      few: '$n مراجعات مستحقة',
      two: 'مراجعتان مستحقتان',
      one: 'مراجعة واحدة مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get homePlansChartCaption => 'الحصص في الشهر وسعر كل باقة شهريًا';

  @override
  String homePlanLessonsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حصة في الشهر',
      few: 'حصص في الشهر',
      two: 'حصتان في الشهر',
      one: 'حصة في الشهر',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingStart => 'ابدأ';

  @override
  String onboardingPage(String current, String total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get onboarding1Kicker => 'حيّاك في أُسَيد!';

  @override
  String get onboarding1Title => 'معلّم يعرفك ويتابعك';

  @override
  String get onboarding1Body =>
      'معلّمون بمؤهلات موثّقة يختارهم الإشراف الأكاديمي، للحفظ والتجويد وتأسيس الصغار.';

  @override
  String get onboarding2Kicker => 'وِرد كل يوم';

  @override
  String get onboarding2Title => 'خطة حفظ ومراجعة تمشي معك';

  @override
  String get onboarding2Body =>
      'خطة يعتمدها معلمك، وخريطة للحفظ تذكّرك بالمراجعة في وقتها.';

  @override
  String get onboarding3Kicker => 'حصة مباشرة؟';

  @override
  String get onboarding3Title => 'احجز بتوقيتك وتابع تقدّمك';

  @override
  String get onboarding3Body =>
      'مواعيد بتوقيتك المحلي، وتقرير بعد كل حصة يوصلك أول بأول.';

  @override
  String get consultationClosedTitle => 'الاستشارة غير متاحة هنا';

  @override
  String get consultationClosedBody =>
      'لا يمكن حجز استشارة فقهية من هذا الحساب.';

  @override
  String get consultationKicker => 'اسأل باطمئنان';

  @override
  String get consultationTitle => 'استشارة فقهية';

  @override
  String get consultationNote => 'مع معلم تختاره، في وقت يناسبك.';

  @override
  String get consultationBook => 'احجز استشارة';

  @override
  String get consultationStep1 => 'اختر المعلم';

  @override
  String get consultationStep2 => 'حدّد المدة واليوم والساعة';

  @override
  String get consultationStep3 => 'يصل المعلم إشعار بعد الدفع';

  @override
  String get consultationTeachersNote => 'اختر المعلم الذي تريد أن تسأله.';

  @override
  String consultationFrom(String price) {
    return 'ابتداءً من $price';
  }

  @override
  String consultationNextFree(String when) {
    return 'أقرب موعد: $when';
  }

  @override
  String get consultationNoSlot => 'لا مواعيد متاحة حاليًا';

  @override
  String get consultationChoose => 'اختيار';

  @override
  String consultationMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get consultationLengthTitle => 'كم المدة؟';

  @override
  String get consultationDayTitle => 'اختر اليوم';

  @override
  String get consultationHourTitle => 'اختر الساعة';

  @override
  String consultationHourTaken(String time) {
    return '$time، محجوز';
  }

  @override
  String consultationZoneNote(String city, String offset) {
    return 'الأوقات بتوقيت $city ($offset).';
  }

  @override
  String get consultationQuestionLabel => 'سؤالك (اختياري)';

  @override
  String get consultationQuestionHint => 'اكتبه باختصار ليستعد المعلم.';

  @override
  String get consultationContinue => 'تابع إلى الدفع';

  @override
  String get consultationSlotTakenTitle => 'تم حجز هذا الموعد للتو';

  @override
  String get consultationSlotTakenBody => 'اختر ساعة أخرى.';

  @override
  String get consultationSummaryTitle => 'المراجعة والدفع';

  @override
  String get consultationRowTeacher => 'المعلم';

  @override
  String get consultationRowLength => 'المدة';

  @override
  String get consultationRowTime => 'موعدك';

  @override
  String get consultationRowTeacherTime => 'بتوقيت المعلم';

  @override
  String get consultationRowTotal => 'الإجمالي شامل الضريبة';

  @override
  String consultationHeldUntil(String time) {
    return 'محجوز لك حتى $time';
  }

  @override
  String consultationPay(String amount) {
    return 'ادفع $amount';
  }

  @override
  String get consultationPayNote => 'دفع تجريبي: لا يُخصم أي مبلغ.';

  @override
  String get consultationExpiredTitle => 'انتهى حجز الموعد';

  @override
  String get consultationExpiredBody => 'اختر الوقت من جديد.';

  @override
  String get consultationPayFailedTitle => 'لم تتم عملية الدفع';

  @override
  String get consultationPayFailedBody => 'لم يُخصم أي مبلغ. حاول مرة أخرى.';

  @override
  String get consultationDoneTitle => 'تم الحجز';

  @override
  String get consultationDoneBody => 'تم إبلاغ المعلم بحجزك.';

  @override
  String get consultationDoneHome => 'العودة للرئيسية';

  @override
  String get consultationStartsIn => 'يمكنك الدخول قبل الموعد بعشر دقائق.';

  @override
  String get consultationUpcoming => 'القادمة';

  @override
  String get consultationPast => 'السابقة';

  @override
  String get consultationStatusDeclined => 'اعتذر المعلم';

  @override
  String get consultationCancel => 'إلغاء الاستشارة';

  @override
  String get consultationCancelTitle => 'إلغاء هذه الاستشارة؟';

  @override
  String get consultationCancelBody =>
      'سيُلغى الموعد المحجوز، ولا يمكن التراجع.';

  @override
  String get consultationCancelKeep => 'الاحتفاظ بالموعد';

  @override
  String get consultationCancelFailed =>
      'تعذّر الإلغاء. راجع القائمة وحاول مرة أخرى.';

  @override
  String get consultationRequestsTitle => 'طلبات الاستشارة';

  @override
  String consultationRequestFrom(String name) {
    return 'حجز $name استشارة';
  }

  @override
  String get consultationAccept => 'قبول';

  @override
  String get consultationDecline => 'اعتذار';

  @override
  String get consultationDeclineTitle => 'الاعتذار عن هذا الطلب؟';

  @override
  String get consultationDeclineBody =>
      'سيظهر للمتعلم أنك اعتذرت، ولا يمكن التراجع.';

  @override
  String get consultationDecisionFailed =>
      'تعذّر تسجيل ردك. راجع القائمة وحاول مرة أخرى.';

  @override
  String get consultationMineTitle => 'استشاراتي';

  @override
  String get consultationStatusAwaiting => 'بانتظار المعلم';

  @override
  String get consultationStatusConfirmed => 'مؤكدة';

  @override
  String get consultationStatusCompleted => 'منتهية';

  @override
  String get consultationStatusCancelled => 'ملغاة';

  @override
  String get toastSuccess => 'نجاح';

  @override
  String get toastInfo => 'معلومة';

  @override
  String get toastWarning => 'تنبيه';

  @override
  String get toastError => 'خطأ';

  @override
  String get chatTitle => 'الرسائل';

  @override
  String chatFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'unread': 'غير المقروءة',
      'pinned': 'المثبّتة',
      'other': 'الكل',
    });
    return '$_temp0';
  }

  @override
  String get chatTyping => 'يكتب الآن…';

  @override
  String get chatYou => 'أنت';

  @override
  String chatKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'voice': 'رسالة صوتية',
      'image': 'صورة',
      'video': 'فيديو',
      'file': 'ملف',
      'recitation': 'تلاوة',
      'homework': 'واجب',
      'quran': 'مقطع قرآني',
      'lesson': 'ملخص الحصة',
      'system': 'تحديث',
      'other': 'رسالة',
    });
    return '$_temp0';
  }

  @override
  String get chatYesterday => 'أمس';

  @override
  String get chatEmpty => 'لا توجد محادثات بعد';

  @override
  String chatNoResults(String query) {
    return 'لا توجد محادثات تطابق «$query»';
  }

  @override
  String chatUnread(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n رسالة غير مقروءة',
      few: '$n رسائل غير مقروءة',
      two: 'رسالتان غير مقروءتين',
      one: 'رسالة واحدة غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String chatState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'pinned': 'مثبّتة',
      'muted': 'مكتومة',
      'other': 'متصل الآن',
    });
    return '$_temp0';
  }

  @override
  String chatDelivery(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'sending': 'جارٍ الإرسال',
      'sent': 'أُرسلت',
      'delivered': 'وصلت',
      'failed': 'لم تُرسل',
      'other': 'قُرئت',
    });
    return '$_temp0';
  }

  @override
  String get chatSearchHint => 'ابحث في المحادثات';

  @override
  String get chatSearchClear => 'مسح البحث';

  @override
  String chatAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'pin': 'تثبيت',
      'unpin': 'إلغاء التثبيت',
      'mute': 'كتم',
      'unmute': 'إلغاء الكتم',
      'read': 'تعليم كمقروءة',
      'unread': 'تعليم كغير مقروءة',
      'other': 'المزيد',
    });
    return '$_temp0';
  }

  @override
  String chatLastSeen(String when) {
    return 'آخر ظهور $when';
  }

  @override
  String get chatToday => 'اليوم';

  @override
  String chatNewMessages(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n رسالة جديدة',
      few: '$n رسائل جديدة',
      two: 'رسالتان جديدتان',
      one: 'رسالة جديدة',
    );
    return '$_temp0';
  }

  @override
  String chatSystem(String event) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'booked': 'تم حجز حصة',
      'moved': 'تغيّر موعد الحصة',
      'other': 'تحديث',
    });
    return '$_temp0';
  }

  @override
  String chatNextLesson(String when) {
    return 'الحصة القادمة · $when';
  }

  @override
  String get chatNotSent => 'لم تُرسل. اضغط لإعادة المحاولة.';

  @override
  String get chatComposerHint => 'اكتب رسالة…';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatVoiceSoon => 'الرسائل الصوتية قادمة في تحديث قريب.';

  @override
  String get chatOfflineHint => 'أنت غير متصل. ستُرسل رسائلك عند عودة الاتصال.';

  @override
  String get chatLatest => 'الانتقال إلى أحدث الرسائل';

  @override
  String get chatThreadEmpty => 'لا توجد رسائل بعد. ابدأ بالسلام.';

  @override
  String get chatEarlier => 'جارٍ تحميل الرسائل السابقة';

  @override
  String chatMessageAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'reply': 'رد',
      'copy': 'نسخ',
      'edit': 'تعديل',
      'deleteMe': 'حذف لديّ',
      'deleteAll': 'حذف لدى الجميع',
      'report': 'إبلاغ',
      'other': 'المزيد',
    });
    return '$_temp0';
  }

  @override
  String chatReaction(String reaction) {
    String _temp0 = intl.Intl.selectLogic(reaction, {
      'thumbsUp': 'إعجاب',
      'heart': 'محبة',
      'dua': 'دعاء',
      'star': 'ممتاز',
      'check': 'تم',
      'other': 'تفاعل',
    });
    return '$_temp0';
  }

  @override
  String chatReactions(String list) {
    return 'التفاعلات: $list';
  }

  @override
  String get chatEdited => 'معدّلة';

  @override
  String get chatDeleted => 'حُذفت هذه الرسالة';

  @override
  String chatReplyingTo(String mine, String name) {
    String _temp0 = intl.Intl.selectLogic(mine, {
      'yes': 'ردًّا على رسالتك',
      'other': 'ردًّا على $name',
    });
    return '$_temp0';
  }

  @override
  String get chatEditing => 'تعديل الرسالة';

  @override
  String get chatSave => 'حفظ';

  @override
  String get chatCopied => 'نُسخت الرسالة';

  @override
  String get chatActionFailed => 'تعذّر ذلك. حاول مرة أخرى.';

  @override
  String get chatReported => 'أُرسلت للمراجعة.';

  @override
  String get chatReportTitle => 'الإبلاغ عن هذه الرسالة؟';

  @override
  String get chatReportBody => 'ستُرسل الرسالة للمراجعة.';

  @override
  String chatDeleteTitle(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'everyone': 'حذف الرسالة لدى الجميع؟',
      'other': 'حذف الرسالة لديك؟',
    });
    return '$_temp0';
  }

  @override
  String chatDeleteBody(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'everyone': 'ستختفي لديكما معًا، وتبقى مكانها إشارة إلى الحذف.',
      'other': 'ستختفي من هذه المحادثة لديك فقط.',
    });
    return '$_temp0';
  }

  @override
  String get chatDelete => 'حذف';

  @override
  String get chatQuoteMissing => 'الرسالة الأصلية غير متاحة.';

  @override
  String get chatShowQuoted => 'عرض الرسالة الأصلية';

  @override
  String get chatPlay => 'تشغيل';

  @override
  String get chatPause => 'إيقاف مؤقت';

  @override
  String chatSpeed(String speed) {
    return 'السرعة $speed';
  }

  @override
  String chatProgress(String position, String length) {
    return '$position من $length';
  }

  @override
  String get chatPlaybackSoon => 'التشغيل يصل مع ربط الصوت.';

  @override
  String get chatGrade => 'تقييم المعلم';

  @override
  String get chatAwaitingGrade => 'بانتظار تقييم المعلم';

  @override
  String get chatDueToday => 'التسليم اليوم';

  @override
  String get chatDueTomorrow => 'التسليم غدًا';

  @override
  String chatDueOn(String date) {
    return 'التسليم $date';
  }

  @override
  String get chatOverdue => 'متأخر';

  @override
  String get chatHomeworkOpen => 'لم يُنجز بعد';

  @override
  String get chatHomeworkDone => 'تمّ';

  @override
  String get chatMarkDone => 'تحديد كمنجز';

  @override
  String get chatMarkNotDone => 'إلغاء الإنجاز';

  @override
  String chatAyahRange(String surah, String from, String to) {
    return 'سورة $surah · الآيات $from–$to';
  }

  @override
  String get chatOpenPassage => 'افتح المقطع';

  @override
  String get chatViewPhoto => 'اعرض الصورة';

  @override
  String get chatPlayVideo => 'شغّل الفيديو';

  @override
  String get chatOpenFile => 'افتح الملف';

  @override
  String get chatEmoji => 'الرموز التعبيرية';

  @override
  String get chatKeyboard => 'لوحة المفاتيح';

  @override
  String chatEmojiGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'smileys': 'وجوه',
      'hands': 'أيدٍ',
      'hearts': 'قلوب',
      'nature': 'طبيعة',
      'study': 'دراسة',
      'other': 'رموز',
    });
    return '$_temp0';
  }

  @override
  String get chatDeleteChar => 'حذف';

  @override
  String get chatAttach => 'إرفاق';

  @override
  String get chatAttachSoon =>
      'إرفاق الصور والفيديو والملفات يصل مع ربط الوسائط.';

  @override
  String get chatMediaSoon => 'تُفتح الصور والفيديو والملفات مع ربط الوسائط.';

  @override
  String chatFileSize(String size, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'kb': 'ك.ب',
      'mb': 'م.ب',
      'other': 'بايت',
    });
    return '$size $_temp0';
  }

  @override
  String get chatOpenReport => 'افتح التقرير';

  @override
  String get chatMessageOptions => 'خيارات الرسالة';

  @override
  String get chatQuickReplies => 'ردود سريعة';

  @override
  String chatQuickReply(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'praise': 'أحسنت، بارك الله فيك.',
      'revise': 'راجع هذا الجزء قبل الحصة من فضلك.',
      'homework': 'سأرسل لك الواجب قريبًا.',
      'lesson': 'نلتقي في الحصة القادمة إن شاء الله.',
      'other': 'شكرًا.',
    });
    return '$_temp0';
  }

  @override
  String get chatRecording => 'جارٍ تسجيل رسالة صوتية';

  @override
  String get chatRecordStart => 'يبدأ التسجيل';

  @override
  String get chatRecordDelete => 'حذف التسجيل';

  @override
  String get chatRecordSend => 'إرسال الرسالة الصوتية';

  @override
  String get chatRecordDeleted => 'حُذف التسجيل.';

  @override
  String get chatRecordShort =>
      'التسجيل قصير جدًا فلم يُرسل. اضغط الميكروفون وتكلّم ثم اضغط إرسال.';

  @override
  String chatRecordLimit(String limit) {
    return 'تتوقف الرسالة الصوتية عند $limit، فأُرسلت هذه.';
  }

  @override
  String get chatRecordFailed => 'تعذّر بدء التسجيل. حاول مرة أخرى.';

  @override
  String get chatRecordSlide => 'اسحب للإلغاء';

  @override
  String get chatRecordLocked => 'ثُبّت التسجيل. اضغط إرسال عند الانتهاء.';

  @override
  String get chatAttachCamera => 'الكاميرا';

  @override
  String get planYourPlan => 'خطتك';

  @override
  String planLessonsLine(String lessons, String minutes) {
    return '$lessons دروس في الشهر · $minutes دقيقة للدرس';
  }

  @override
  String get planTermMonthly => 'شهري';

  @override
  String get planTermQuarterly => 'كل ٣ أشهر';

  @override
  String get planTermAnnual => 'سنوي';

  @override
  String get planBilledMonthly => 'تُدفع كل شهر';

  @override
  String get planBilledQuarterly => 'تُدفع كل ٣ أشهر';

  @override
  String get planBilledAnnual => 'تُدفع كل سنة';

  @override
  String planPerLesson(String price) {
    return '$price للدرس الواحد';
  }

  @override
  String planSaving(String price) {
    return 'وفّر $price';
  }

  @override
  String get planVatIncluded => 'شامل ضريبة القيمة المضافة';

  @override
  String get planRenewalTitle => 'التجديد';

  @override
  String get planPolicyTitle => 'سياسة الإلغاء والاسترداد';

  @override
  String get planSubscribe => 'اشترك';

  @override
  String get planContactSupport => 'تواصل مع الدعم';

  @override
  String get planSoonTitle => 'متاح قريبًا';

  @override
  String get planSoonBody =>
      'الباقات والأسعار تُفتح هنا قريبًا. سجّل اسمك وسنُخبرك.';

  @override
  String get planNotifyMe => 'أخبرني';

  @override
  String get planNotified => 'أنت على القائمة';

  @override
  String get planNotifiedToast => 'سنُخبرك عند فتح الباقات.';

  @override
  String get planNotifyFailed => 'تعذّرت إضافتك. حاول مرة أخرى.';

  @override
  String get planCountryTitle => 'غير متاح في بلدك بعد';

  @override
  String get planCountryBody => 'انضم إلى قائمة الانتظار وسنُخبرك عند الفتح.';

  @override
  String get planJoinWaitlist => 'انضم إلى قائمة الانتظار';

  @override
  String get planGuardianTitle => 'اسأل وليّ أمرك';

  @override
  String get planGuardianBody => 'وليّ أمرك هو من يختار الباقة ويدفع.';

  @override
  String get planSignInTitle => 'سجّل الدخول للاشتراك';

  @override
  String get planSignIn => 'تسجيل الدخول';

  @override
  String get scheduleTitle => 'اختر دروسك';

  @override
  String scheduleIntro(String days, String lessons) {
    return 'اختر $days أيام في الأسبوع. باقتك تعطيك $lessons دروس في الشهر.';
  }

  @override
  String get scheduleDaysTitle => 'الأيام والأوقات';

  @override
  String scheduleDaysFull(String days) {
    return 'باقتك فيها $days دروس في الأسبوع. أزل يومًا أولًا.';
  }

  @override
  String get scheduleEarlier => 'قبل نصف ساعة';

  @override
  String get scheduleLater => 'بعد نصف ساعة';

  @override
  String get scheduleStartTitle => 'تاريخ البدء';

  @override
  String get scheduleStartChange => 'تغيير';

  @override
  String scheduleZoneChanged(String city) {
    return 'أُعيد حساب المواعيد حسب $city.';
  }

  @override
  String schedulePreviewTitle(String count) {
    return 'أول $count دروس لك';
  }

  @override
  String scheduleTeacherTime(String time) {
    return 'عند المعلم: $time';
  }

  @override
  String get scheduleBusy => 'المعلم مشغول';

  @override
  String get scheduleSwapTo => 'انقل إلى';

  @override
  String get scheduleSwapped => 'منقول';

  @override
  String get scheduleGapNote =>
      'هذا الوقت غير موجود في هذا التاريخ، فينتقل الدرس إلى أقرب وقت صالح.';

  @override
  String get scheduleOverlapNote =>
      'يتكرر هذا الوقت مرتين في هذا التاريخ. نستخدم الأول.';

  @override
  String get scheduleNoRoomTitle => 'لا يتسع جدول المعلم لهذه الأوقات';

  @override
  String get scheduleNoRoomBody =>
      'جرّب أيامًا أو أوقاتًا أخرى، أو اختر معلمًا آخر.';

  @override
  String get scheduleOtherTeacher => 'اختر معلمًا آخر';

  @override
  String get scheduleNoTeacher => 'اختر معلمًا أولًا';

  @override
  String get scheduleContinue => 'متابعة';

  @override
  String get teacherContinuePlan => 'تابع مع هذا المعلم';

  @override
  String get reviewTitle => 'راجع ووافق';

  @override
  String reviewHoldLeft(String time) {
    return 'أوقاتك محجوزة لمدة $time';
  }

  @override
  String get reviewHoldWarn => 'بقيت دقيقة واحدة على حجز أوقاتك.';

  @override
  String get reviewExpiredTitle => 'أُفرجنا عن أوقاتك';

  @override
  String get reviewExpiredBody =>
      'تُحجز لمدة قصيرة فقط. احجزها من جديد إن كانت لا تزال متاحة.';

  @override
  String get reviewHoldAgain => 'احجز من جديد';

  @override
  String get reviewPartialTitle => 'بعض الأوقات أُخذت';

  @override
  String get reviewPartialBody =>
      'اختر أوقاتًا أخرى لهذه التواريخ. والباقي يبقى لك.';

  @override
  String get reviewTakenTitle => 'هذه الأوقات لم تعد متاحة';

  @override
  String get reviewPickAgain => 'اختر الأوقات من جديد';

  @override
  String get reviewNotSoldTitle => 'هذه الباقة غير متاحة في سوقك بعد';

  @override
  String get reviewTooManyTitle => 'محاولات كثيرة';

  @override
  String get reviewTooManyBody => 'حاول مرة أخرى بعد قليل.';

  @override
  String get reviewTryAgain => 'حاول مرة أخرى';

  @override
  String get reviewSummaryTitle => 'باقتك';

  @override
  String reviewTeacher(String name) {
    return 'المعلم: $name';
  }

  @override
  String reviewFirstLesson(String date) {
    return 'أول درس: $date';
  }

  @override
  String reviewDatesTitle(String count) {
    return 'كل المواعيد ($count)';
  }

  @override
  String get reviewQuoteTitle => 'السعر';

  @override
  String reviewMerchant(String merchant) {
    return 'البائع: $merchant';
  }

  @override
  String get reviewSubtotal => 'المجموع الفرعي';

  @override
  String get reviewDiscount => 'الخصم';

  @override
  String get reviewTax => 'ضريبة القيمة المضافة';

  @override
  String get reviewTaxIncluded => 'ضريبة القيمة المضافة (مشمولة)';

  @override
  String get reviewTotal => 'الإجمالي';

  @override
  String reviewQuoteValid(String time) {
    return 'هذا السعر ساري حتى $time';
  }

  @override
  String get reviewQuoteExpiredTitle => 'انتهى هذا السعر';

  @override
  String get reviewQuoteRefresh => 'احصل على سعر جديد';

  @override
  String get reviewChangedTitle => 'تغيّر السعر';

  @override
  String reviewChangedBody(String total) {
    return 'الإجمالي الجديد $total. وافق مرة أخرى للمتابعة.';
  }

  @override
  String get reviewChangedConfirm => 'رأيت الإجمالي الجديد';

  @override
  String get reviewRenewalTitle => 'التجديد';

  @override
  String get reviewRefundTitle => 'الإلغاء والاسترداد';

  @override
  String get reviewAgreeRenewal => 'أوافق على أن تتجدد باقتي تلقائيًا.';

  @override
  String reviewPay(String total) {
    return 'ادفع $total';
  }

  @override
  String get reviewPayPlain => 'ادفع';

  @override
  String get assessTitle => 'التقييم المجاني';

  @override
  String get assessGoal => 'هدفك';

  @override
  String get assessGoalHifz => 'الحفظ';

  @override
  String get assessGoalTajweed => 'التجويد';

  @override
  String get assessGoalIjazah => 'الإجازة';

  @override
  String get assessGoalRecitation => 'التلاوة';

  @override
  String get assessLevel => 'مستواك الآن';

  @override
  String get assessLanguage => 'لغة الحصة';

  @override
  String get assessTeacher => 'المعلّم';

  @override
  String get assessTeacherAny => 'بلا تفضيل';

  @override
  String get assessTeacherFemale => 'معلّمة';

  @override
  String get assessTeacherMale => 'معلّم';

  @override
  String get assessShowTimes => 'اعرض المواعيد المتاحة';

  @override
  String get assessNoTimes => 'لا يوجد موعد متاح الآن';

  @override
  String get assessWaitlist => 'انضم إلى قائمة الانتظار';

  @override
  String get assessWaitlisted => 'أنت في قائمة الانتظار.';

  @override
  String get assessContact => 'سنتواصل معك على';

  @override
  String get assessContinue => 'متابعة';

  @override
  String get assessConfirm => 'احجز التقييم المجاني';

  @override
  String get assessNoPay => 'مجاني. لا يُخصم أي مبلغ.';

  @override
  String get assessBooked => 'تم حجز تقييمك';

  @override
  String get assessSlotTaken => 'حُجز هذا الموعد للتو. اختر غيره.';

  @override
  String get assessCheckFailed =>
      'لم ينجح فحص الأمان. حاول لاحقًا أو تواصل مع الدعم.';

  @override
  String get assessFailed => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get assessResult => 'يوصي معلّمك';

  @override
  String get assessSubscribe => 'اشترك في هذه الباقة';

  @override
  String get assessGuardian => 'اطلب من وليّ أمرك حجز التقييم.';

  @override
  String get assessStart => 'ابدأ بتقييم مجاني';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get paymentConfirming => 'جارٍ تأكيد الدفع…';

  @override
  String get paymentConfirmingBody => 'قد يستغرق دقيقة. لن يُخصم المبلغ مرتين.';

  @override
  String get paymentPending => 'ما زال البنك يؤكد العملية';

  @override
  String get paymentPendingBody =>
      'يمكنك مغادرة الشاشة. تبقى مواعيدك مرتبطة بهذه العملية حتى يصل الرد.';

  @override
  String get paymentContinue => 'أكمل الدفع';

  @override
  String get paymentCheckAgain => 'تحقّق مرة أخرى';

  @override
  String get paymentDeclined => 'لم تتم عملية الدفع';

  @override
  String get paymentNotStarted => 'تعذّر فتح صفحة الدفع';

  @override
  String get paymentNotStartedBody =>
      'إعادة المحاولة آمنة: تكمل العملية نفسها.';

  @override
  String get paymentBackToReview => 'العودة إلى المراجعة';

  @override
  String get reviewPayOffline => 'أنت غير متصل. اتصل بالإنترنت للدفع.';

  @override
  String get scheduleSaved => 'حُفظت أوقاتك.';

  @override
  String get billingTitle => 'اشتراكي';

  @override
  String get billingNoneTitle => 'لا يوجد اشتراك بعد';

  @override
  String get billingNoneBody => 'اختر باقة ومعلّمًا لتبدأ حصصك.';

  @override
  String get billingSeePlans => 'عرض الباقات';

  @override
  String get billingPendingTitle => 'نتأكد من دفعتك';

  @override
  String get billingPendingBody => 'تبدأ حصصك بعد تأكيد الدفع.';

  @override
  String get billingPendingAction => 'تحقق من الدفع';

  @override
  String billingPlanLine(String plan, String term) {
    return '$plan · $term';
  }

  @override
  String billingRenewsOn(String date, String amount) {
    return 'تتجدد في $date بمبلغ $amount';
  }

  @override
  String get billingAutoRenewOn => 'التجديد التلقائي مفعّل';

  @override
  String get billingAutoRenewOff => 'التجديد التلقائي متوقف';

  @override
  String get billingManageRenewal => 'إدارة التجديد';

  @override
  String get billingDueSoonTitle => 'يتجدد قريبًا';

  @override
  String get billingReviewRenewal => 'مراجعة التجديد';

  @override
  String get billingPastDueTitle => 'مطلوب سداد';

  @override
  String get billingPayNow => 'ادفع الآن';

  @override
  String get billingCancelledTitle => 'ملغاة';

  @override
  String billingEndsOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get billingExpiredTitle => 'انتهت';

  @override
  String billingEndedOn(String date) {
    return 'انتهت في $date';
  }

  @override
  String get billingResubscribe => 'اشترك مجددًا';

  @override
  String get billingNextStep => 'تُفتح هذه الخطوة في التحديث القادم.';

  @override
  String get billingWalletTitle => 'رصيد الحصص';

  @override
  String get billingCreditAvailable => 'متاح';

  @override
  String get billingCreditReserved => 'محجوز';

  @override
  String get billingCreditConsumed => 'مستخدم';

  @override
  String get billingCreditReturned => 'مُعاد';

  @override
  String get billingCreditExpired => 'منتهٍ';

  @override
  String get billingCreditExpiringSoon => 'ينتهي قريبًا';

  @override
  String billingExpiringOn(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get billingHistoryTitle => 'السجل';

  @override
  String get billingHistoryEmpty => 'لا حركات على الرصيد بعد.';

  @override
  String get billingReasonBooked => 'حُجزت حصة';

  @override
  String get billingReasonDone => 'تمت الحصة';

  @override
  String get billingReasonCancelledInTime => 'أُلغيت في الوقت';

  @override
  String get billingReasonLateCancel => 'إلغاء متأخر';

  @override
  String get billingReasonTeacherAbsence => 'غاب المعلّم';

  @override
  String get billingReasonExpired => 'انتهى الرصيد';

  @override
  String get billingReasonRefund => 'استرداد';

  @override
  String get billingReasonRenewal => 'تجديد';

  @override
  String billingCreditUp(String count) {
    return 'تضيف $count إلى رصيدك';
  }

  @override
  String billingCreditDown(String count) {
    return 'تخصم $count من رصيدك';
  }

  @override
  String get billingPaymentsTitle => 'المدفوعات';

  @override
  String get billingPaymentsEmpty => 'لا مدفوعات بعد.';

  @override
  String get billingPaymentPaid => 'مدفوعة';

  @override
  String get billingPaymentPending => 'قيد التأكيد';

  @override
  String get billingPaymentFailed => 'فشلت';

  @override
  String get billingPaymentRefunded => 'مستردة';

  @override
  String get billingPaymentDetail => 'تفاصيل الدفعة';

  @override
  String get billingPaymentMethod => 'طريقة الدفع';

  @override
  String get billingPaymentReference => 'المرجع';

  @override
  String get billingPaymentDate => 'التاريخ';

  @override
  String get billingRefundRequest => 'طلب استرداد';

  @override
  String get billingInvoicesTitle => 'الفواتير والإيصالات';

  @override
  String get billingInvoicesEmpty => 'لا فواتير بعد.';

  @override
  String get billingInvoiceKind => 'فاتورة';

  @override
  String get billingReceiptKind => 'إيصال';

  @override
  String get billingOpenPdf => 'فتح PDF';

  @override
  String get billingOpening => 'جارٍ الفتح…';

  @override
  String get billingOpenFailed => 'تعذّر فتح المستند. حاول مرة أخرى.';

  @override
  String get billingChangeTitle => 'تغيير الباقة أو إلغاؤها';

  @override
  String get billingChangeBody => 'سيساعدك فريقنا في ذلك.';

  @override
  String get billingContactSupport => 'تواصل مع الدعم';

  @override
  String billingAsOf(String time) {
    return 'نعرض آخر ما حُمّل في $time. الإجراءات متوقفة حتى يعود الاتصال.';
  }

  @override
  String get accountSubscription => 'الاشتراك';

  @override
  String get accountSubscriptionSub => 'الباقة والرصيد والمدفوعات والفواتير';

  @override
  String get billingPlanTitle => 'باقتك';

  @override
  String get renewalAutoRenew => 'التجديد التلقائي';

  @override
  String get renewalServerCharges =>
      'نخصم من وسيلة الدفع المحفوظة في يوم التجديد ونُعلمك بالنتيجة.';

  @override
  String get renewalLearnerCharges => 'يحتاج هذا التجديد أن تُكمله بنفسك.';

  @override
  String renewalGraceEnds(String date) {
    return 'تنتهي فترة السماح في $date.';
  }

  @override
  String renewalCreditsExpire(String date) {
    return 'ينتهي رصيد الحصص غير المستخدم في $date.';
  }

  @override
  String get renewalReviewPrice => 'راجع السعر الجديد';

  @override
  String renewalPriceAlert(String date, String from, String to) {
    return 'يتغيّر سعر التجديد في $date: $from ← $to';
  }

  @override
  String get renewalRenewNow => 'جدّد الآن';

  @override
  String get renewalOffTitle => 'إيقاف التجديد التلقائي؟';

  @override
  String get renewalOnTitle => 'تشغيل التجديد التلقائي؟';

  @override
  String get renewalOffConfirm => 'أوقف التجديد التلقائي';

  @override
  String get renewalOnConfirm => 'شغّل التجديد التلقائي';

  @override
  String renewalConsent(String price) {
    return 'أوافق على التجديد التلقائي بسعر $price.';
  }

  @override
  String get renewalChanged => 'تغيّر هذا منذ فتحت الشاشة. اقرأه مرة أخرى.';

  @override
  String get renewalDoneOff => 'أُوقف التجديد التلقائي.';

  @override
  String get renewalDoneOn => 'شُغّل التجديد التلقائي.';

  @override
  String get renewalFailed => 'تعذّر تغيير التجديد التلقائي، ولم يتغير شيء.';

  @override
  String get priceChangeTitle => 'سعر التجديد سيتغيّر';

  @override
  String priceChangeFrom(String price) {
    return 'الآن: $price';
  }

  @override
  String priceChangeTo(String date, String price) {
    return 'من $date: $price';
  }

  @override
  String get priceChangeAccept => 'أقبل السعر الجديد';

  @override
  String get priceChangeTurnOff => 'أوقف التجديد';

  @override
  String get priceChangePlan => 'غيّر الباقة';

  @override
  String get priceChangeChanged => 'تغيّر السعر مرة أخرى. اقرأه من جديد.';

  @override
  String get priceChangeMust =>
      'أجب قبل أن تتابع. لن تتجدد باقتك بسعر جديد دون إجابتك.';

  @override
  String get priceChangeSaved => 'حُفظت إجابتك.';

  @override
  String get priceChangeFailed => 'تعذّر حفظ إجابتك، ولم يتغير شيء.';

  @override
  String get renewNowTitle => 'تجديد باقتك';

  @override
  String renewNowTotal(String price) {
    return 'الإجمالي: $price';
  }

  @override
  String renewNowValid(String time) {
    return 'هذا العرض صالح حتى $time.';
  }

  @override
  String get renewNowLater => 'الدفع يأتي في خطوة لاحقة.';

  @override
  String get renewNowFailed => 'تعذّر الحصول على عرض سعر، ولم يتغير شيء.';

  @override
  String get refundTitle => 'طلب استرداد';

  @override
  String get refundReasonLabel => 'ما سبب طلب الاسترداد؟';

  @override
  String get refundNoteLabel => 'هل هناك ما تود إخبارنا به؟ (اختياري)';

  @override
  String get refundSeePreview => 'اعرض ما سيحدث';

  @override
  String refundPreviewAmount(String amount) {
    return 'المبلغ المسترد: $amount';
  }

  @override
  String refundPreviewDeduction(String amount) {
    return 'الخصم: $amount';
  }

  @override
  String refundPreviewDuration(String duration) {
    return 'المدة: $duration';
  }

  @override
  String get refundChanged => 'تغيّر هذا. يرجى قراءته مرة أخرى.';

  @override
  String get refundConfirm => 'اطلب الاسترداد';

  @override
  String get refundEdit => 'تعديل إجابتي';

  @override
  String get refundDone => 'تم إرسال طلب الاسترداد.';

  @override
  String get refundFailed => 'تعذّر إرسال طلبك. لم يتغيّر شيء.';

  @override
  String get refundLoadFailed => 'تعذّر تحميل هذه الصفحة. لم يتغيّر شيء.';

  @override
  String get refundNotEligibleTitle => 'لا يمكن استرداد هذه الدفعة';

  @override
  String get refundGuardianOnly =>
      'وليّ الأمر وحده يمكنه طلب الاسترداد في حساب الطفل.';

  @override
  String get refundTrackingTitle => 'طلب الاسترداد الخاص بك';

  @override
  String get refundViewRequest => 'عرض طلب الاسترداد';

  @override
  String get refundStatusRequested => 'تم الطلب';

  @override
  String get refundStatusUnderReview => 'قيد المراجعة';

  @override
  String get refundStatusApproved => 'تمت الموافقة';

  @override
  String get refundStatusRejected => 'مرفوض';

  @override
  String get refundStatusPaidOut => 'تم الدفع';

  @override
  String refundChip(String status) {
    return 'الاسترداد: $status';
  }

  @override
  String refundRequestedOn(String date) {
    return 'تاريخ الطلب: $date';
  }

  @override
  String refundRejectedWhy(String reason) {
    return 'السبب: $reason';
  }

  @override
  String refundPaidOn(String date) {
    return 'تم الدفع بتاريخ $date';
  }

  @override
  String refundPaidTo(String method) {
    return 'وسيلة الدفع: $method';
  }

  @override
  String get refundWhyNot => 'هل يمكنني استرداد المبلغ؟';

  @override
  String get activationTitle => 'تم اشتراكك';

  @override
  String get activationProcessingTitle => 'نجهّز حصصك…';

  @override
  String get activationProcessingBody => 'تم تأكيد الدفع. قد يستغرق هذا لحظات.';

  @override
  String activationPlanLine(String plan, String term) {
    return '$plan · $term';
  }

  @override
  String activationRenews(String date) {
    return 'يتجدد في $date';
  }

  @override
  String activationEnds(String date) {
    return 'ينتهي في $date';
  }

  @override
  String activationCredits(int count) {
    return 'تمت إضافة $count حصص إلى حسابك';
  }

  @override
  String activationFirstIn(String when) {
    return 'حصتك الأولى $when';
  }

  @override
  String get activationLessonsTitle => 'حصصك المحجوزة';

  @override
  String activationLessonLine(String teacher, int minutes) {
    return '$teacher · $minutes دقيقة';
  }

  @override
  String activationPartial(int count) {
    return 'بقي $count حصص للحجز. رصيدك محفوظ.';
  }

  @override
  String get activationBookThem => 'احجزها';

  @override
  String get activationCreditsFirst => 'رصيدك جاهز. اختر حصتك الأولى.';

  @override
  String get activationBookFirst => 'احجز حصتك الأولى';

  @override
  String get activationAddAll => 'أضف الكل إلى التقويم';

  @override
  String get activationAddOne => 'أضف إلى التقويم';

  @override
  String get activationInCalendar => 'في تقويمك';

  @override
  String get activationCalendarAdded => 'أُضيفت الحصص إلى تقويمك.';

  @override
  String get activationCalendarDenied =>
      'الوصول إلى التقويم مغلق. فعّله من الإعدادات لإضافة الحصص.';

  @override
  String get activationOpenSettings => 'فتح الإعدادات';

  @override
  String get activationCalendarUnavailable =>
      'التقويم غير متاح في هذا الإصدار بعد.';

  @override
  String get activationCalendarFailed => 'تعذّرت إضافة الحصص. لم تُضف أي حصة.';

  @override
  String get activationReceipt => 'الإيصال';

  @override
  String get activationDone => 'الذهاب إلى اليوم';

  @override
  String get activationFailed => 'تعذّر تحميل اشتراكك. لم يتغيّر شيء.';

  @override
  String activationWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get lessonManageAction => 'إدارة الحصة';

  @override
  String get lessonManageTitle => 'إدارة هذه الحصة';

  @override
  String get lessonManageCancel => 'إلغاء الحصة';

  @override
  String get lessonManageMove => 'تغيير الموعد';

  @override
  String get lessonManageMakeup => 'حجز حصة تعويضية';

  @override
  String get lessonManageNone => 'لا يمكن تغيير هذه الحصة.';

  @override
  String get lessonManageFailed => 'تعذّر تحميل خيارات هذه الحصة.';

  @override
  String lessonRequestPending(String time) {
    return 'بانتظار ردّ المعلم على طلبك لموعد $time.';
  }

  @override
  String get lessonRequestApproved => 'وافق المعلم على الموعد الجديد.';

  @override
  String get lessonRequestDeclined =>
      'لم يتمكن المعلم من هذا الموعد، وتبقى حصتك كما هي.';

  @override
  String get lessonRequestExpired => 'انتهت مهلة الطلب، وتبقى حصتك كما هي.';

  @override
  String get lessonRequestSuggested => 'مواعيد يقترحها المعلم';

  @override
  String get lessonCancelTitle => 'إلغاء هذه الحصة؟';

  @override
  String get lessonCancelReturned => 'يعود رصيدك';

  @override
  String get lessonCancelUsed => 'يُستهلك رصيد الحصة';

  @override
  String get lessonCancelKeep => 'إبقاء الحصة';

  @override
  String get lessonCancelNoUndo => 'لا يمكن التراجع عن الإلغاء.';

  @override
  String get lessonCancelChanged =>
      'تغيّرت النتيجة منذ فتحت الشاشة. اقرأها مرة أخرى.';

  @override
  String get lessonCancelDoneReturned => 'أُلغيت الحصة وأُعيد رصيدك.';

  @override
  String get lessonCancelDoneUsed => 'أُلغيت الحصة واستُهلك رصيدها.';

  @override
  String get lessonCancelBookAgain => 'احجز من جديد';

  @override
  String get lessonCancelFailed => 'تعذّر إلغاء الحصة، ولم يتغير شيء.';

  @override
  String get lessonMoveTitle => 'تغيير الموعد';

  @override
  String lessonMoveYourZone(String zone) {
    return 'المواعيد بتوقيتك ($zone)';
  }

  @override
  String lessonMoveTeacherTime(String time) {
    return 'بتوقيت المعلم: $time';
  }

  @override
  String get lessonMoveNoRoom => 'لا يوجد وقت متاح لدى المعلم الآن.';

  @override
  String get lessonMoveTaken => 'حُجز هذا الموعد للتو. اختر موعدًا آخر.';

  @override
  String get lessonMoveConfirm => 'تأكيد الموعد الجديد';

  @override
  String get lessonMoveSend => 'إرسال الطلب إلى المعلم';

  @override
  String lessonMoveDone(String time) {
    return 'انتقلت حصتك إلى $time.';
  }

  @override
  String get lessonMoveRequested =>
      'أُرسل الطلب. تبقى حصتك كما هي حتى يردّ المعلم.';

  @override
  String get lessonMoveFailed => 'تعذّر تغيير الموعد، وحصتك كما هي.';

  @override
  String get makeupTitle => 'حجز حصة تعويضية';

  @override
  String get makeupBody =>
      'أُعيد رصيدك. اختر موعدًا لحصة تعويضية أو احتفظ بالرصيد.';

  @override
  String makeupEnds(String time) {
    return 'ينتهي هذا العرض $time';
  }

  @override
  String get makeupBook => 'احجز هذا الموعد';

  @override
  String get makeupKeep => 'احتفظ بالرصيد';

  @override
  String makeupBooked(String time) {
    return 'حُجزت الحصة التعويضية في $time.';
  }

  @override
  String get makeupKept => 'يبقى الرصيد في محفظتك.';

  @override
  String get makeupExpired => 'انتهى هذا العرض ويبقى رصيدك في محفظتك.';

  @override
  String get makeupFailed => 'تعذّر إتمام ذلك، ولم يتغير شيء.';

  @override
  String get creditsLeftTitle => 'رصيد الحصص';

  @override
  String creditsLeftCount(String count) {
    return 'المتبقي $count';
  }

  @override
  String get creditsLeftBook => 'احجز حصة إضافية';

  @override
  String get creditsLeftNone => 'لا يوجد رصيد';

  @override
  String creditsLeftRenews(String date) {
    return 'تتجدد باقتك في $date.';
  }

  @override
  String get creditsLeftChange => 'تغيير الباقة';

  @override
  String get creditsLeftTopUp => 'شحن الرصيد';

  @override
  String get askIntro => 'وليّ أمرك هو من يختار الباقة ويدفع. سنرسل له طلبًا.';

  @override
  String get askNotice => 'يردّ وليّ أمرك من جهازه هو، وليس من حسابك.';

  @override
  String get askChannelEmail => 'البريد الإلكتروني';

  @override
  String get askChannelSms => 'رسالة نصية';

  @override
  String get askContactEmail => 'بريد وليّ أمرك الإلكتروني';

  @override
  String get askContactSms => 'رقم جوال وليّ أمرك';

  @override
  String get askContactEmpty => 'اكتب وسيلة التواصل مع وليّ أمرك.';

  @override
  String get askContactInvalid => 'تحقّق من وسيلة التواصل وأعد المحاولة.';

  @override
  String get askSend => 'أرسل الطلب';

  @override
  String get askPendingTitle => 'تم إرسال الطلب';

  @override
  String askPendingBody(String contact) {
    return 'أرسلناه إلى $contact. على وليّ أمرك أن يفتحه.';
  }

  @override
  String get askRemind => 'ذكّر وليّ أمري';

  @override
  String get askRemindSent => 'تم إرسال التذكير.';

  @override
  String get askRemindTooSoon => 'يمكنك التذكير مرة أخرى بعد قليل.';

  @override
  String get askRemindFailed => 'تعذّر الإرسال. أعد المحاولة.';

  @override
  String get askApprovedTitle => 'وافق وليّ أمرك';

  @override
  String get askApprovedBody => 'سيختار لك الباقة.';

  @override
  String get askDeclinedTitle => 'ليس الآن';

  @override
  String get askDeclinedBody =>
      'قرّر وليّ أمرك ألا يمضي في ذلك الآن. يمكنك مواصلة التعلّم بما لديك.';

  @override
  String get askExpiredTitle => 'انتهت مدة الطلب';

  @override
  String get askExpiredBody => 'أرسله مرة أخرى ليتمكّن وليّ أمرك من فتحه.';

  @override
  String get askSendAgain => 'أرسله مرة أخرى';

  @override
  String get guardianInvTitle => 'موافقة لابنك';

  @override
  String guardianInvIntro(String child) {
    return 'طلب منك $child الموافقة على دروسه في أكاديمية أُسيد.';
  }

  @override
  String get guardianInvWhat => 'ما ستوافق عليه';

  @override
  String guardianInvPolicy(String version) {
    return 'إصدار السياسة $version';
  }

  @override
  String guardianInvExpires(String date) {
    return 'متاح حتى $date';
  }

  @override
  String get guardianInvVerify => 'تحقّق من هويتك';

  @override
  String get purposeLessons => 'الدروس المباشرة';

  @override
  String get purposeRecording => 'تسجيل الدروس';

  @override
  String get purposeCompetitions => 'المسابقات';

  @override
  String get purposeAiProcessing => 'ملاحظات الذكاء الاصطناعي على التلاوة';

  @override
  String get guardianOtpTitle => 'اكتب الرمز';

  @override
  String guardianOtpBody(String contact) {
    return 'أرسلنا رمزًا إلى $contact.';
  }

  @override
  String get guardianOtpField => 'الرمز';

  @override
  String get guardianOtpVerify => 'تحقّق';

  @override
  String get guardianOtpResend => 'أرسل الرمز مرة أخرى';

  @override
  String get guardianOtpWrong => 'الرمز غير صحيح.';

  @override
  String get guardianOtpTooMany => 'طلبات رموز كثيرة. حاول بعد قليل.';

  @override
  String get guardianOtpFailed => 'تعذّر إرسال الرمز. أعد المحاولة.';

  @override
  String get guardianDecideTitle => 'قرارك';

  @override
  String get guardianDecideHint => 'اختر لكل بند. لا شيء مختار نيابةً عنك.';

  @override
  String get guardianAllow => 'أسمح';

  @override
  String get guardianDeny => 'لا أسمح';

  @override
  String get guardianDeclTitle => 'الإقرار';

  @override
  String get guardianDeclPending => 'نصّ الإقرار قيد الإعداد من الأكاديمية.';

  @override
  String get guardianNameLabel => 'اسمك الكامل';

  @override
  String get guardianAgree =>
      'أقرّ بأنني وليّ أمر هذا الطفل وأن هذه الاختيارات اختياراتي.';

  @override
  String get guardianSubmit => 'أرسل قراري';

  @override
  String get guardianDoneTitle => 'شكرًا لك';

  @override
  String get guardianDoneGranted =>
      'تم تسجيل قرارك. يمكنك تغييره لاحقًا من حسابك.';

  @override
  String get guardianDoneDenied => 'تم تسجيل قرارك. لم يُسمح بشيء.';

  @override
  String get guardianAlreadyTitle => 'تمت الإجابة من قبل';

  @override
  String get guardianAlreadyBody => 'هذا الطلب له إجابة بالفعل.';

  @override
  String get guardianExpiredTitle => 'انتهت صلاحية هذا الرابط';

  @override
  String get guardianExpiredBody => 'اطلب من ابنك أن يرسل الطلب مرة أخرى.';

  @override
  String get guardianInvFailed => 'تعذّر فتح هذا الطلب. أعد المحاولة.';

  @override
  String get familyTitle => 'أبنائي';

  @override
  String get familyEmpty => 'لا يوجد أبناء مرتبطون بحسابك بعد.';

  @override
  String get familyConsents => 'ما وافقت عليه';

  @override
  String get familyNoConsents => 'لم توافق على شيء بعد.';

  @override
  String get consentApproved => 'مسموح';

  @override
  String get consentPending => 'بالانتظار';

  @override
  String get consentRevoked => 'مسحوب';

  @override
  String get consentExpired => 'منتهٍ';

  @override
  String get consentWithdraw => 'سحب';

  @override
  String get withdrawTitle => 'سحب هذه الموافقة؟';

  @override
  String withdrawBody(String child, String purpose) {
    return 'لن يكون $child مشمولًا بـ«$purpose» بعد الآن.';
  }

  @override
  String get withdrawImpact =>
      'قد يؤثر السحب على دروس ابنك. سترى ما يتغيّر بعد التأكيد.';

  @override
  String get withdrawConfirm => 'سحب الموافقة';

  @override
  String get withdrawKeep => 'إبقاؤها';

  @override
  String get withdrawDone => 'تم سحب الموافقة.';

  @override
  String get withdrawFailed => 'تعذّر سحب الموافقة. أعد المحاولة.';

  @override
  String get switcherOwn => 'اشتراكي';

  @override
  String get switcherViewing => 'عرض اشتراك';

  @override
  String get switcherTitle => 'الشراء لـ';

  @override
  String switcherFor(String child) {
    return 'لـ $child';
  }

  @override
  String get switcherSelf => 'لنفسي';

  @override
  String switcherNeedsApproval(String child) {
    return '$child يحتاج موافقتك على الدروس أولًا.';
  }

  @override
  String get guardianInvDone => 'تم';

  @override
  String get tcTitle => 'الحصة';

  @override
  String get tcLearnerVideo => 'فيديو المتعلم';

  @override
  String get tcQuality => 'الاتصال: جيد';

  @override
  String tcElapsed(String time) {
    return 'مدة الحصة $time';
  }

  @override
  String get tcEnd => 'إنهاء الحصة';

  @override
  String get tcEndConfirm => 'هل تريد إنهاء الحصة وكتابة التقرير؟';

  @override
  String get tcLeaveConfirm =>
      'هل تريد المغادرة الآن؟ ستفقد علاماتك وملاحظاتك.';

  @override
  String get tcPlan => 'خطة الحصة';

  @override
  String get tcToday => 'مقطع اليوم';

  @override
  String get tcPrevious => 'المقطع السابق';

  @override
  String get tcNext => 'المقطع التالي';

  @override
  String get tcChooseAyah => 'اختر الآية ثم نوع الخطأ';

  @override
  String tcAyah(String number) {
    return 'الآية $number';
  }

  @override
  String tcMistake(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'tajweed': 'تجويد',
      'other': 'حفظ',
    });
    return '$_temp0';
  }

  @override
  String get tcMarks => 'الأخطاء المسجلة';

  @override
  String get tcNoMarks => 'لا يوجد بعد';

  @override
  String tcPlace(String surah, String number) {
    return '$surah، الآية $number';
  }

  @override
  String get tcRemove => 'حذف';

  @override
  String get tcNotes => 'ملاحظات سريعة';

  @override
  String get tcHomework => 'مسودة الواجب';

  @override
  String tcHomeworkLine(String text) {
    return 'الواجب: $text';
  }

  @override
  String get tcRecord => 'تسجيل';

  @override
  String get tcStopRecording => 'إيقاف التسجيل';

  @override
  String get tcNotSaved => 'لم يتم تجهيز التقرير. حاول مرة أخرى.';

  @override
  String get notifTitle => 'الإشعارات';

  @override
  String notifFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'lessons': 'الحصص',
      'homework': 'الواجبات',
      'messages': 'الرسائل',
      'competitions': 'المسابقات',
      'account': 'الحساب',
      'other': 'الكل',
    });
    return '$_temp0';
  }

  @override
  String get notifEarlier => 'سابقًا';

  @override
  String get notifMarkAll => 'تحديد الكل كمقروء';

  @override
  String get notifDismiss => 'إزالة';

  @override
  String get notifEmpty => 'لا توجد إشعارات هنا';

  @override
  String get notifMore => 'عرض المزيد';

  @override
  String get notifNew => 'جديد';

  @override
  String get notifFailed => 'لم يتم ذلك. حاول مرة أخرى.';

  @override
  String notifUnread(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown إشعارًا غير مقروء',
      few: '$shown إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String get notifToday => 'اليوم';

  @override
  String notifTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'lessonReminders': 'تذكير الحصص',
      'homework': 'الواجبات',
      'teacherMessages': 'رسائل المعلم',
      'reports': 'التقارير',
      'competitions': 'المسابقات',
      'other': 'جديد المنصة',
    });
    return '$_temp0';
  }

  @override
  String get notifLead => 'ذكّرني قبل الحصة';

  @override
  String notifLeadMinutes(String minutes) {
    return 'قبلها بـ $minutes دقيقة';
  }

  @override
  String get notifPush => 'الإشعارات على الجهاز';

  @override
  String get notifQuiet => 'ساعات الهدوء';

  @override
  String notifQuietZone(String city) {
    return 'بتوقيت $city';
  }

  @override
  String get notifQuietFrom => 'من';

  @override
  String get notifQuietTo => 'إلى';

  @override
  String get notifQuietNextDay => 'تنتهي في اليوم التالي';

  @override
  String get notifQuietSame => 'اختر وقتين مختلفين';

  @override
  String get notifSettingsLink => 'إعدادات الإشعارات';

  @override
  String permissionName(String permission) {
    String _temp0 = intl.Intl.selectLogic(permission, {
      'microphone': 'الميكروفون',
      'camera': 'الكاميرا',
      'other': 'الإشعارات',
    });
    return '$_temp0';
  }

  @override
  String permissionState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'granted': 'مسموح',
      'denied': 'غير مسموح',
      'notAsked': 'لم يُطلب بعد',
      'other': 'لا يمكن معرفته في هذه النسخة',
    });
    return '$_temp0';
  }

  @override
  String permissionWhy(String permission) {
    String _temp0 = intl.Intl.selectLogic(permission, {
      'microphone': 'ليسمعك معلمك.',
      'camera': 'ليراك معلمك.',
      'other': 'لتذكيرك بالحصص.',
    });
    return '$_temp0';
  }

  @override
  String get permissionsOpenSettings => 'فتح إعدادات الجهاز';

  @override
  String get permissionsOpenFailed => 'غيّر ذلك من إعدادات جهازك.';

  @override
  String privacyAsk(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'export': 'طلب نسخة من بياناتي',
      'other': 'طلب حذف حسابي',
    });
    return '$_temp0';
  }

  @override
  String privacyReceived(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'export': 'استلمنا طلب بياناتك.',
      'other': 'استلمنا طلب الحذف.',
    });
    return '$_temp0';
  }

  @override
  String get privacyAskBody => 'سيُرسل طلب فقط. لن يتغير شيء في حسابك الآن.';

  @override
  String get privacySend => 'إرسال الطلب';

  @override
  String get privacyChild => 'اطلب من ولي أمرك تقديم طلبات البيانات.';

  @override
  String get privacyPolicySoon => 'سيظهر رابط سياسة الخصوصية هنا.';

  @override
  String get privacyConsentTitle => 'موافقة ولي الأمر';

  @override
  String privacyConsent(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'في انتظار رد ولي أمرك.',
      'approved': 'ولي أمرك وافق.',
      'declined': 'ولي أمرك لم يوافق حاليًا.',
      'expired': 'انتهت صلاحية الطلب المرسل لولي أمرك.',
      'other': 'لم يُرسل طلب لولي أمرك بعد.',
    });
    return '$_temp0';
  }

  @override
  String get bookLesson => 'الحصة';

  @override
  String bookLength(int minutes, int credits) {
    String _temp0 = intl.Intl.pluralLogic(
      credits,
      locale: localeName,
      other: '$credits من رصيدك',
      two: 'حصتان من رصيدك',
      one: 'حصة من رصيدك',
    );
    return '$minutes دقيقة · $_temp0';
  }

  @override
  String bookCreditsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رصيدك $count حصص',
      two: 'رصيدك حصتان',
      one: 'رصيدك حصة واحدة',
      zero: 'لا يوجد رصيد حصص',
    );
    return '$_temp0';
  }

  @override
  String get bookDay => 'اليوم';

  @override
  String get bookTime => 'الوقت';

  @override
  String bookTeacherTime(String time) {
    return 'المعلم: $time';
  }

  @override
  String get bookNoSlot => 'لا توجد مواعيد متاحة في الأيام القادمة.';

  @override
  String get bookSlotTaken => 'هذا الموعد حُجز للتو. اختر موعدًا آخر.';

  @override
  String get bookNoCredits => 'رصيدك لا يكفي لهذه الحصة.';

  @override
  String get bookAskGuardian => 'اطلب من ولي أمرك إضافة حصص.';

  @override
  String get bookSeePlans => 'عرض الباقات';

  @override
  String get bookReview => 'مراجعة';

  @override
  String get bookReviewTitle => 'راجع حجزك';

  @override
  String get bookConfirm => 'تأكيد الحجز';

  @override
  String get bookChange => 'تغيير الموعد';

  @override
  String get bookFailed => 'تعذّر الحجز. حاول مرة أخرى.';

  @override
  String get bookDone => 'تم حجز حصتك';

  @override
  String get bookAddCalendar => 'إضافة إلى التقويم';

  @override
  String bookCalendar(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'added': 'أُضيفت إلى تقويمك.',
      'denied': 'لم يُسمح بالوصول إلى التقويم.',
      'unavailable': 'لا يمكن الوصول إلى التقويم من التطبيق بعد.',
      'other': 'تعذّرت الإضافة إلى التقويم.',
    });
    return '$_temp0';
  }

  @override
  String get bookToSchedule => 'الذهاب إلى جدولي';

  @override
  String get bookTitle => 'احجز حصة';

  @override
  String get teachersSearch => 'ابحث عن معلم';

  @override
  String get teachersNoMatch => 'لا يوجد معلم مطابق. قلّل الفلاتر.';

  @override
  String teachersNextSlot(String time) {
    return 'أقرب موعد: $time';
  }

  @override
  String get teachersTajweed => 'تجويد';

  @override
  String get teachersHifz => 'حفظ';

  @override
  String get teachersIjazah => 'إجازة';

  @override
  String get teachersFemale => 'معلمة';

  @override
  String get teachersMale => 'معلم';

  @override
  String get teachersArabic => 'العربية';

  @override
  String get teachersEnglish => 'الإنجليزية';

  @override
  String get teachersThisWeek => 'متاح هذا الأسبوع';

  @override
  String get plansCompare => 'قارن الباقات';

  @override
  String get plansLessonsPerMonth => 'الحصص في الشهر';

  @override
  String get plansMinutes => 'دقائق كل حصة';

  @override
  String get plansPrice => 'السعر';

  @override
  String get plansFaq => 'أسئلة شائعة';

  @override
  String get recoverTitle => 'استعادة كلمة المرور';

  @override
  String get recoverIntro =>
      'أدخل البريد الإلكتروني أو رقم الجوال الذي سجّلت به.';

  @override
  String get recoverContact => 'البريد الإلكتروني أو رقم الجوال';

  @override
  String get recoverSend => 'إرسال الرمز';

  @override
  String recoverSent(String contact) {
    return 'إذا كان هناك حساب يستخدم $contact فقد أرسلنا له رمزًا.';
  }

  @override
  String get recoverResend => 'إرسال الرمز مرة أخرى';

  @override
  String get recoverNewPassword => 'كلمة المرور الجديدة';

  @override
  String get recoverSave => 'حفظ كلمة المرور';

  @override
  String get recoverDone =>
      'تم تغيير كلمة المرور. سجّل الدخول بالكلمة الجديدة.';

  @override
  String get recoverToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get recoverContactInvalid =>
      'تحقق من البريد الإلكتروني أو رقم الجوال.';

  @override
  String get recoverCodeWrong => 'الرمز غير صحيح.';

  @override
  String get recoverCodeExpired => 'انتهت صلاحية الرمز. اطلب رمزًا جديدًا.';

  @override
  String get recoverTooMany => 'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get recoverFailed => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get supportReplyTime => 'سنرد عليك في أقرب وقت ممكن.';

  @override
  String get supportFaq => 'أسئلة شائعة';

  @override
  String get supportSearch => 'ابحث في الأسئلة';

  @override
  String get supportNoMatch => 'لا يوجد سؤال مطابق.';

  @override
  String supportCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'lessons': 'الحصص',
      'payments': 'المدفوعات',
      'technical': 'مشكلة تقنية',
      'account': 'الحساب',
      'other': 'الأطفال',
    });
    return '$_temp0';
  }

  @override
  String supportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'open': 'مفتوحة',
      'waitingForYou': 'في انتظار ردك',
      'other': 'محلولة',
    });
    return '$_temp0';
  }

  @override
  String get supportContact => 'تواصل معنا';

  @override
  String get supportTickets => 'طلباتي';

  @override
  String get supportNoTickets => 'لا توجد طلبات بعد.';

  @override
  String get supportSignIn => 'سجّل الدخول للتواصل معنا ومتابعة طلباتك.';

  @override
  String get supportAskGuardian => 'اطلب من ولي أمرك التواصل معنا.';

  @override
  String get supportSubject => 'الموضوع';

  @override
  String get supportMessage => 'رسالتك';

  @override
  String get supportSend => 'إرسال';

  @override
  String get supportFillBoth => 'اكتب الموضوع والرسالة.';

  @override
  String get supportNotSent => 'لم يتم الإرسال. حاول مرة أخرى.';

  @override
  String get supportReply => 'ردك';

  @override
  String get supportTeam => 'فريق الدعم';

  @override
  String get supportYou => 'أنت';

  @override
  String get revisionTitle => 'مراجعة اليوم';

  @override
  String revisionRange(int from, int to) {
    return 'الآيات من $from إلى $to';
  }

  @override
  String revisionWhy(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'weak': 'تحتاج تثبيتًا',
      'other': 'موعدها اليوم',
    });
    return '$_temp0';
  }

  @override
  String revisionMinutes(int minutes) {
    return 'حوالي $minutes دقيقة';
  }

  @override
  String revisionProgress(int current, int total) {
    return 'المهمة $current من $total';
  }

  @override
  String get revisionHowDidItGo => 'كيف كان حفظك؟';

  @override
  String revisionRating(String rating) {
    String _temp0 = intl.Intl.selectLogic(rating, {
      'strong': 'قوي',
      'ok': 'مقبول',
      'other': 'ضعيف',
    });
    return '$_temp0';
  }

  @override
  String get revisionDone => 'تم';

  @override
  String get revisionNotSaved => 'لم يتم الحفظ. حاول مرة أخرى.';

  @override
  String get revisionAllDone => 'أنهيت مراجعة اليوم';

  @override
  String get revisionMapNote =>
      'تتحدّث خريطة حفظك بناءً على ذلك، وتقييم المعلم هو المعتمد.';

  @override
  String get revisionToMap => 'عرض خريطة حفظي';

  @override
  String get compWhoCanJoin => 'من يمكنه المشاركة';

  @override
  String get compRules => 'القواعد';

  @override
  String get compSchedule => 'المواعيد';

  @override
  String get compJudging => 'التحكيم';

  @override
  String get compRegister => 'سجّل في المسابقة';

  @override
  String get compRegistered => 'تم تسجيلك';

  @override
  String get compClosed => 'التسجيل مغلق';

  @override
  String get compAskGuardian => 'اطلب من ولي أمرك تسجيلك.';

  @override
  String get compNotRegistered => 'لم يتم تسجيلك. حاول مرة أخرى.';

  @override
  String get appealReasonTitle => 'ما الذي تريد مراجعته؟';

  @override
  String appealReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'scoring': 'الدرجة',
      'technical': 'مشكلة تقنية',
      'rules': 'تطبيق إحدى القواعد',
      'other': 'سبب آخر',
    });
    return '$_temp0';
  }

  @override
  String get appealDetails => 'اشرح لنا ما حدث';

  @override
  String get appealSend => 'إرسال الطلب';

  @override
  String get appealConfirm => 'هل تريد إرسال طلب المراجعة؟';

  @override
  String get appealFill => 'اختر السبب واكتب التفاصيل.';

  @override
  String get appealNotSent => 'لم يتم الإرسال. حاول مرة أخرى.';

  @override
  String appealStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'received': 'تم الاستلام',
      'inReview': 'قيد المراجعة',
      'other': 'صدر القرار',
    });
    return '$_temp0';
  }

  @override
  String get appealReached => 'تم';

  @override
  String get appealWaiting => 'لم يحن بعد';

  @override
  String get appealAskGuardian => 'اطلب من ولي أمرك طلب المراجعة نيابة عنك.';
}
