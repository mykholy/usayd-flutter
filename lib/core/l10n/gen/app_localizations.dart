import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Usayd Academy'**
  String get appName;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonThemeToggle.
  ///
  /// In en, this message translates to:
  /// **'Dark / light mode'**
  String get commonThemeToggle;

  /// No description provided for @commonNotificationsSettings.
  ///
  /// In en, this message translates to:
  /// **'Notifications & settings'**
  String get commonNotificationsSettings;

  /// No description provided for @commonHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get commonHelpSupport;

  /// No description provided for @commonBottomNav.
  ///
  /// In en, this message translates to:
  /// **'Bottom navigation'**
  String get commonBottomNav;

  /// No description provided for @commonProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get commonProgress;

  /// No description provided for @commonSampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get commonSampleData;

  /// No description provided for @commonOwnerContent.
  ///
  /// In en, this message translates to:
  /// **'owner content'**
  String get commonOwnerContent;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get commonOn;

  /// No description provided for @commonOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get commonOff;

  /// No description provided for @commonChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get commonChange;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRequiredMark.
  ///
  /// In en, this message translates to:
  /// **'*'**
  String get commonRequiredMark;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get commonToday;

  /// No description provided for @commonSeparator.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get commonSeparator;

  /// No description provided for @commonTimeWithOffset.
  ///
  /// In en, this message translates to:
  /// **'{time} ({offset})'**
  String commonTimeWithOffset(String time, String offset);

  /// No description provided for @commonZoneWithOffset.
  ///
  /// In en, this message translates to:
  /// **'{city} ({offset})'**
  String commonZoneWithOffset(String city, String offset);

  /// No description provided for @lessonJoinWindowNote.
  ///
  /// In en, this message translates to:
  /// **'The button works ten minutes before the lesson.'**
  String get lessonJoinWindowNote;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get tabMemory;

  /// No description provided for @tabLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get tabLessons;

  /// No description provided for @tabChallenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get tabChallenges;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabKidsMission.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get tabKidsMission;

  /// No description provided for @tabKidsPath.
  ///
  /// In en, this message translates to:
  /// **'My path'**
  String get tabKidsPath;

  /// No description provided for @tabKidsStars.
  ///
  /// In en, this message translates to:
  /// **'My stars'**
  String get tabKidsStars;

  /// No description provided for @tabKidsMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tabKidsMe;

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get stateLoading;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get stateEmptyTitle;

  /// No description provided for @stateEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New items will appear here. You can start from the primary action.'**
  String get stateEmptyBody;

  /// No description provided for @stateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load this'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and retry. Saved input is kept. Error code: {code}'**
  String stateErrorBody(String code);

  /// No description provided for @stateRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get stateRetry;

  /// No description provided for @stateDeniedTitleLearner.
  ///
  /// In en, this message translates to:
  /// **'This page isn’t available on your account'**
  String get stateDeniedTitleLearner;

  /// No description provided for @stateDeniedBodyLearner.
  ///
  /// In en, this message translates to:
  /// **'If you are a minor, some sections open after guardian consent. Contact support if you think this is a mistake.'**
  String get stateDeniedBodyLearner;

  /// No description provided for @stateDeniedTitleTeacher.
  ///
  /// In en, this message translates to:
  /// **'This action is outside your permissions'**
  String get stateDeniedTitleTeacher;

  /// No description provided for @stateDeniedBodyTeacher.
  ///
  /// In en, this message translates to:
  /// **'Permissions are decided server-side by your role and assigned learners. Ask your supervisor for access with a reason.'**
  String get stateDeniedBodyTeacher;

  /// No description provided for @stateBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get stateBackToHome;

  /// No description provided for @stateContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get stateContactSupport;

  /// No description provided for @stateOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get stateOfflineTitle;

  /// No description provided for @stateOfflineBodyLearner.
  ///
  /// In en, this message translates to:
  /// **'We show your last saved wird and plan. Recordings and answers stay on your device and are sent when you reconnect. No payments offline.'**
  String get stateOfflineBodyLearner;

  /// No description provided for @stateOfflineBodyTeacher.
  ///
  /// In en, this message translates to:
  /// **'Report drafts autosave on this device and upload when you reconnect. You can’t start a lesson or approve a plan offline.'**
  String get stateOfflineBodyTeacher;

  /// No description provided for @stateReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get stateReconnect;

  /// COPY-PENDING (USYD-754): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get connectionNoNetwork;

  /// COPY-PENDING (USYD-754): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Can’t connect right now'**
  String get connectionUnreachable;

  /// COPY-PENDING (USYD-754): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectionChecking;

  /// COPY-PENDING (USYD-754): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get connectionRestored;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Update to continue'**
  String get gateUpdateTitle;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Update now to keep learning.'**
  String get gateUpdateBody;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your version {version}'**
  String gateYourVersion(String version);

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Required {version}'**
  String gateRequiredVersion(String version);

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get gateWhatsNew;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get gateUpdateAction;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Open the app store on this device to update.'**
  String get gateNoStoreLink;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We’ll be back soon'**
  String get gateMaintenanceTitle;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We’re improving Usayd. Please try again in a little while.'**
  String get gateMaintenanceBody;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Expected back by {time}'**
  String gateMaintenanceUntil(String time);

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The app opens by itself when we’re done.'**
  String get gateMaintenanceAuto;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get gateOptionalTitle;

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Update to version {version} for the latest improvements.'**
  String gateOptionalBody(String version);

  /// COPY-PENDING (USYD-755): not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get gateLater;

  /// No description provided for @stateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'This view is up to date'**
  String get stateUpToDate;

  /// No description provided for @stateSaved.
  ///
  /// In en, this message translates to:
  /// **'Your changes were saved'**
  String get stateSaved;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stateReady;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String stateRateLimited(String seconds);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this'**
  String get stateConflictTitle;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Compare both versions and keep the right value for each field.'**
  String get stateConflictBody;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get stateConflictMine;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get stateConflictTheirs;

  /// No description provided for @slideHint.
  ///
  /// In en, this message translates to:
  /// **'Slide to confirm, or tap twice'**
  String get slideHint;

  /// No description provided for @slideArmed.
  ///
  /// In en, this message translates to:
  /// **'Press again to confirm'**
  String get slideArmed;

  /// No description provided for @slideConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get slideConfirmed;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'QURAN ACADEMY'**
  String get splashSubtitle;

  /// D-44: tagline wording awaits academic approval.
  ///
  /// In en, this message translates to:
  /// **'Recite with a voice the angels draw near to'**
  String get splashTagline;

  /// No description provided for @splashPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your wird…'**
  String get splashPreparing;

  /// No description provided for @splashVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String splashVersion(String version);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginHero.
  ///
  /// In en, this message translates to:
  /// **'Memorize Quran with a teacher who knows you'**
  String get loginHero;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your wird and lessons.'**
  String get loginSubtitle;

  /// No description provided for @loginSecure.
  ///
  /// In en, this message translates to:
  /// **'Secure sign-in'**
  String get loginSecure;

  /// No description provided for @loginContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or phone'**
  String get loginContactLabel;

  /// No description provided for @loginContactHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get loginContactHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Caps Lock is on'**
  String get passwordCapsLock;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your password needs'**
  String get passwordRulesTitle;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRuleLength;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'At least one number'**
  String get passwordRuleDigit;

  /// No description provided for @loginRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get loginRememberMe;

  /// No description provided for @loginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgot;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get loginOr;

  /// No description provided for @loginPhoneCode.
  ///
  /// In en, this message translates to:
  /// **'Phone code'**
  String get loginPhoneCode;

  /// No description provided for @loginBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get loginBiometrics;

  /// No description provided for @loginNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get loginNewHere;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a learner account'**
  String get loginCreateAccount;

  /// No description provided for @loginTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher sign-in'**
  String get loginTeacher;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get loginPhoneInvalid;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Search by country or code'**
  String get phoneSearchCountry;

  /// COPY-PENDING: country picker sheet title; not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Choose a country code'**
  String get phonePickerTitle;

  /// COPY-PENDING: picker section for the academy's main markets.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get phoneSuggested;

  /// COPY-PENDING: picker section with every country A–Z.
  ///
  /// In en, this message translates to:
  /// **'All countries'**
  String get phoneAllCountries;

  /// COPY-PENDING: empty search result in the country picker.
  ///
  /// In en, this message translates to:
  /// **'No country matches your search'**
  String get phoneNoMatch;

  /// COPY-PENDING: screen-reader label of the country code button.
  ///
  /// In en, this message translates to:
  /// **'Country code: {country} {code}. Change'**
  String phoneCountryCode(String country, String code);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get loginFieldRequired;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create learner account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One account for all ages. For minors we ask for guardian approval next.'**
  String get registerSubtitle;

  /// No description provided for @registerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get registerName;

  /// No description provided for @registerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get registerEmail;

  /// No description provided for @registerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get registerPhone;

  /// No description provided for @registerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a 6-digit code.'**
  String get registerPhoneHint;

  /// No description provided for @registerPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters including a number.'**
  String get registerPasswordHint;

  /// No description provided for @registerCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get registerCountry;

  /// No description provided for @registerCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested from your location — you can change it.'**
  String get registerCountryHint;

  /// No description provided for @registerAgeBand.
  ///
  /// In en, this message translates to:
  /// **'Age band'**
  String get registerAgeBand;

  /// No description provided for @registerAgeAdult.
  ///
  /// In en, this message translates to:
  /// **'18+'**
  String get registerAgeAdult;

  /// No description provided for @registerAgeTeen.
  ///
  /// In en, this message translates to:
  /// **'13–17'**
  String get registerAgeTeen;

  /// No description provided for @registerAgeChild.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get registerAgeChild;

  /// No description provided for @registerTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Privacy Policy'**
  String get registerTerms;

  /// No description provided for @registerReminders.
  ///
  /// In en, this message translates to:
  /// **'Send me optional learning reminders'**
  String get registerReminders;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get registerHaveAccount;

  /// No description provided for @registerLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get registerLogin;

  /// No description provided for @registerCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent'**
  String get registerCodeSent;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get registerEmailInvalid;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms and Privacy Policy to continue.'**
  String get registerTermsRequired;

  /// COPY-PENDING: register form section heading (name, email, phone, password); needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get registerSectionAccount;

  /// COPY-PENDING: register form section heading (country, age band); needs copy review.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get registerSectionProfile;

  /// COPY-PENDING: helper under the register email field; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a 6-digit verification code here.'**
  String get registerEmailHelper;

  /// No description provided for @countryAe.
  ///
  /// In en, this message translates to:
  /// **'UAE'**
  String get countryAe;

  /// No description provided for @countryKw.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKw;

  /// No description provided for @countryQa.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQa;

  /// No description provided for @countryBh.
  ///
  /// In en, this message translates to:
  /// **'Bahrain'**
  String get countryBh;

  /// No description provided for @countryOm.
  ///
  /// In en, this message translates to:
  /// **'Oman'**
  String get countryOm;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a verification code.'**
  String get otpSubtitle;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {contact}'**
  String otpEnterCode(String contact);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCodeLabel;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerify;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct. Try again.'**
  String get otpInvalid;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResend;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String otpResendIn(String seconds);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your account is verified'**
  String get otpVerified;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Change email or phone'**
  String get otpChangeContact;

  /// No description provided for @todayGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaykum, {name}'**
  String todayGreeting(String name);

  /// No description provided for @todaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s wird is ready. One steady step.'**
  String get todaySubtitle;

  /// No description provided for @todayNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson · {when}'**
  String todayNextLesson(String when);

  /// No description provided for @todayLessonMeta.
  ///
  /// In en, this message translates to:
  /// **'{program} · T. {teacher}'**
  String todayLessonMeta(String program, String teacher);

  /// No description provided for @todaySlideJoin.
  ///
  /// In en, this message translates to:
  /// **'Slide to join lesson'**
  String get todaySlideJoin;

  /// No description provided for @todayStartHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get todayStartHere;

  /// No description provided for @todayWirdTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s wird'**
  String get todayWirdTitle;

  /// No description provided for @todayWirdDue.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get todayWirdDue;

  /// No description provided for @todayWirdFromPlan.
  ///
  /// In en, this message translates to:
  /// **'From your plan'**
  String get todayWirdFromPlan;

  /// No description provided for @todayWirdReview.
  ///
  /// In en, this message translates to:
  /// **'Review: {surah} {from}–{to}'**
  String todayWirdReview(String surah, String from, String to);

  /// No description provided for @todayWirdNew.
  ///
  /// In en, this message translates to:
  /// **'New: {surah} {from}–{to}'**
  String todayWirdNew(String surah, String from, String to);

  /// No description provided for @todayStartTask.
  ///
  /// In en, this message translates to:
  /// **'Review {surah} {from}–{to} · {minutes} min'**
  String todayStartTask(String surah, String from, String to, String minutes);

  /// No description provided for @todayCoachLink.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get todayCoachLink;

  /// No description provided for @todayExamLink.
  ///
  /// In en, this message translates to:
  /// **'Tajweed test'**
  String get todayExamLink;

  /// No description provided for @aiAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Suggestion — awaiting teacher'**
  String get aiAwaiting;

  /// No description provided for @aiApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by teacher'**
  String get aiApproved;

  /// No description provided for @aiDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined by teacher'**
  String get aiDeclined;

  /// No description provided for @aiWhyThis.
  ///
  /// In en, this message translates to:
  /// **'Why this?'**
  String get aiWhyThis;

  /// No description provided for @aiDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get aiDismiss;

  /// No description provided for @aiSource.
  ///
  /// In en, this message translates to:
  /// **'Source: lesson report {ref} · illustrative model'**
  String aiSource(String ref);

  /// No description provided for @aiSuggestionsOnly.
  ///
  /// In en, this message translates to:
  /// **'Suggestions only — your teacher approves'**
  String get aiSuggestionsOnly;

  /// No description provided for @classroomTitle.
  ///
  /// In en, this message translates to:
  /// **'Live lesson'**
  String get classroomTitle;

  /// No description provided for @classroomCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Back after a phone call'**
  String get classroomCallTitle;

  /// No description provided for @classroomCallBody.
  ///
  /// In en, this message translates to:
  /// **'Microphone is paused. Turn it on to continue.'**
  String get classroomCallBody;

  /// No description provided for @classroomVideoArea.
  ///
  /// In en, this message translates to:
  /// **'Video area'**
  String get classroomVideoArea;

  /// No description provided for @classroomTeacherVideo.
  ///
  /// In en, this message translates to:
  /// **'Teacher video'**
  String get classroomTeacherVideo;

  /// No description provided for @classroomYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get classroomYou;

  /// No description provided for @classroomUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get classroomUnmute;

  /// No description provided for @classroomCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get classroomCamera;

  /// No description provided for @classroomReader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get classroomReader;

  /// No description provided for @classroomRaiseHand.
  ///
  /// In en, this message translates to:
  /// **'Raise hand'**
  String get classroomRaiseHand;

  /// No description provided for @classroomLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave lesson'**
  String get classroomLeave;

  /// No description provided for @classroomReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get classroomReconnecting;

  /// No description provided for @classroomConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get classroomConnectionLost;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get classroomConnecting;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Recording and AI analysis are off until consent and provider support are confirmed.'**
  String get classroomConsentOff;

  /// No description provided for @quranLicensedPending.
  ///
  /// In en, this message translates to:
  /// **'Licensed text — pending approval'**
  String get quranLicensedPending;

  /// No description provided for @quranAyahPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ayah text from the licensed Quran source'**
  String get quranAyahPlaceholder;

  /// No description provided for @quranSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Source: Quran content service (Tanzil/KFGQPC — decision O-06). Never typed by hand or AI-generated.'**
  String get quranSourceNote;

  /// No description provided for @scheduleUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get scheduleUpcoming;

  /// No description provided for @schedulePast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get schedulePast;

  /// No description provided for @scheduleInApp.
  ///
  /// In en, this message translates to:
  /// **'in-app'**
  String get scheduleInApp;

  /// No description provided for @scheduleExternal.
  ///
  /// In en, this message translates to:
  /// **'{provider} (external)'**
  String scheduleExternal(String provider);

  /// No description provided for @scheduleBook.
  ///
  /// In en, this message translates to:
  /// **'Book a lesson'**
  String get scheduleBook;

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming lessons'**
  String get scheduleEmpty;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Join lesson'**
  String get scheduleJoin;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Opens at {time}'**
  String scheduleJoinOpensAt(String time);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get scheduleJoinOpen;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Lesson time is over'**
  String get scheduleEnded;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String scheduleDuration(String minutes);

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No past lessons yet'**
  String get schedulePastEmpty;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get scheduleStatusReserved;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get scheduleStatusConfirmed;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Reschedule pending'**
  String get scheduleStatusReschedule;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get scheduleStatusCancelled;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get scheduleStatusCompleted;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get scheduleStatusDisputed;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory map'**
  String get memoryTitle;

  /// No description provided for @memoryVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get memoryVerified;

  /// No description provided for @memoryReviewDue.
  ///
  /// In en, this message translates to:
  /// **'Review due'**
  String get memoryReviewDue;

  /// No description provided for @memoryInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get memoryInProgress;

  /// No description provided for @memoryStrengthen.
  ///
  /// In en, this message translates to:
  /// **'Strengthen'**
  String get memoryStrengthen;

  /// No description provided for @memoryNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get memoryNotStarted;

  /// No description provided for @memoryJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String memoryJuz(String number);

  /// No description provided for @memoryHighlight.
  ///
  /// In en, this message translates to:
  /// **'Juz {number} · review due'**
  String memoryHighlight(String number);

  /// No description provided for @memoryReviewNow.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get memoryReviewNow;

  /// No description provided for @coachBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your study companion'**
  String get coachBannerTitle;

  /// No description provided for @coachBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Suggests, never decides.'**
  String get coachBannerBody;

  /// No description provided for @examOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline — answers saved on this device'**
  String get examOfflineTitle;

  /// No description provided for @examOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'They sync when you reconnect. Final submission needs a connection.'**
  String get examOfflineBody;

  /// No description provided for @examQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String examQuestion(String number);

  /// No description provided for @examSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit exam'**
  String get examSubmit;

  /// No description provided for @examSubmitOffline.
  ///
  /// In en, this message translates to:
  /// **'Submit enables when online.'**
  String get examSubmitOffline;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Leave the test?'**
  String get examLeaveTitle;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay saved on this device.'**
  String get examLeaveBody;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get examTimerLabel;

  /// No description provided for @compBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your challenges'**
  String get compBannerTitle;

  /// No description provided for @compBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Opt-in; your result is private.'**
  String get compBannerBody;

  /// No description provided for @compMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches your level'**
  String get compMatches;

  /// No description provided for @compDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get compDetails;

  /// No description provided for @compProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get compProvisional;

  /// No description provided for @compScore.
  ///
  /// In en, this message translates to:
  /// **'Your score: {score} — private'**
  String compScore(String score);

  /// No description provided for @compRequestReview.
  ///
  /// In en, this message translates to:
  /// **'Request review'**
  String get compRequestReview;

  /// No description provided for @teacherTitle.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get teacherTitle;

  /// No description provided for @teacherLearnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s learners'**
  String get teacherLearnersTitle;

  /// No description provided for @teacherLessonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} lesson} other{{n} lessons}}'**
  String teacherLessonCount(int count, String n);

  /// No description provided for @teacherFirstIn.
  ///
  /// In en, this message translates to:
  /// **'first in {n} min'**
  String teacherFirstIn(int count, String n);

  /// No description provided for @teacherParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get teacherParticipants;

  /// No description provided for @teacherTodayCard.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get teacherTodayCard;

  /// No description provided for @teacherStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get teacherStart;

  /// No description provided for @teacherRowTitle.
  ///
  /// In en, this message translates to:
  /// **'{time} · {learner}'**
  String teacherRowTitle(String time, String learner);

  /// No description provided for @teacherMinor.
  ///
  /// In en, this message translates to:
  /// **'(minor)'**
  String get teacherMinor;

  /// No description provided for @teacherReportFor.
  ///
  /// In en, this message translates to:
  /// **'Report: {learner}'**
  String teacherReportFor(String learner);

  /// No description provided for @teacherReportDue.
  ///
  /// In en, this message translates to:
  /// **'Due within 24 h'**
  String get teacherReportDue;

  /// No description provided for @teacherWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get teacherWrite;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson report'**
  String get reportTitle;

  /// No description provided for @reportAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get reportAttendance;

  /// No description provided for @reportAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended fully'**
  String get reportAttended;

  /// No description provided for @reportPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get reportPartial;

  /// No description provided for @reportNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get reportNoShow;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Note to learner'**
  String get reportNote;

  /// No description provided for @reportDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft on this device'**
  String get reportDraftSaved;

  /// No description provided for @reportSlidePublish.
  ///
  /// In en, this message translates to:
  /// **'Slide to publish'**
  String get reportSlidePublish;

  /// No description provided for @reportPublished.
  ///
  /// In en, this message translates to:
  /// **'Report published'**
  String get reportPublished;

  /// No description provided for @accountAppStyle.
  ///
  /// In en, this message translates to:
  /// **'App style by age'**
  String get accountAppStyle;

  /// No description provided for @accountAppStyleModes.
  ///
  /// In en, this message translates to:
  /// **'Kids · Professional · Simple'**
  String get accountAppStyleModes;

  /// No description provided for @accountAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get accountAppearance;

  /// No description provided for @accountThemeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (device)'**
  String get accountThemeAuto;

  /// No description provided for @accountThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get accountThemeLight;

  /// No description provided for @accountThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get accountThemeDark;

  /// No description provided for @accountThemeNote.
  ///
  /// In en, this message translates to:
  /// **'Auto follows your system setting; your choice is saved on this device and account.'**
  String get accountThemeNote;

  /// No description provided for @accountRegion.
  ///
  /// In en, this message translates to:
  /// **'Region & language'**
  String get accountRegion;

  /// No description provided for @accountNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountNotifications;

  /// No description provided for @accountNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders & quiet hours'**
  String get accountNotificationsSub;

  /// No description provided for @accountPermissions.
  ///
  /// In en, this message translates to:
  /// **'Device permissions'**
  String get accountPermissions;

  /// No description provided for @accountPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & consents'**
  String get accountPrivacy;

  /// No description provided for @accountLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogout;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again on this device.'**
  String get accountLogoutConfirm;

  /// No description provided for @styleTitle.
  ///
  /// In en, this message translates to:
  /// **'App style'**
  String get styleTitle;

  /// No description provided for @styleHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose the style that suits you'**
  String get styleHeading;

  /// No description provided for @styleSub.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time in Account.'**
  String get styleSub;

  /// No description provided for @styleKidsTitle.
  ///
  /// In en, this message translates to:
  /// **'Kids — memorization adventure'**
  String get styleKidsTitle;

  /// No description provided for @styleKidsBody.
  ///
  /// In en, this message translates to:
  /// **'Short daily missions, private stars and badges, a glowing memorization path. Guardian-controlled.'**
  String get styleKidsBody;

  /// No description provided for @styleProTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get styleProTitle;

  /// No description provided for @styleProBody.
  ///
  /// In en, this message translates to:
  /// **'All tools: your plan, memory map, lessons, challenges and reports.'**
  String get styleProBody;

  /// No description provided for @styleSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested for your age'**
  String get styleSuggested;

  /// No description provided for @styleAgeRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}'**
  String styleAgeRange(String from, String to);

  /// No description provided for @styleAgeFrom.
  ///
  /// In en, this message translates to:
  /// **'{from}+'**
  String styleAgeFrom(String from);

  /// No description provided for @styleUnder13Title.
  ///
  /// In en, this message translates to:
  /// **'For learners under 13'**
  String get styleUnder13Title;

  /// No description provided for @styleUnder13Body.
  ///
  /// In en, this message translates to:
  /// **'The guardian chooses and changes the style.'**
  String get styleUnder13Body;

  /// No description provided for @styleSave.
  ///
  /// In en, this message translates to:
  /// **'Save choice'**
  String get styleSave;

  /// No description provided for @regionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get regionLanguage;

  /// No description provided for @regionCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get regionCountry;

  /// No description provided for @regionTimezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get regionTimezone;

  /// No description provided for @regionIndependent.
  ///
  /// In en, this message translates to:
  /// **'Each setting is independent'**
  String get regionIndependent;

  /// No description provided for @regionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved · your lessons didn’t move'**
  String get regionSaved;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @countrySa.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySa;

  /// No description provided for @countrySaShort.
  ///
  /// In en, this message translates to:
  /// **'Saudi'**
  String get countrySaShort;

  /// No description provided for @countryEg.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get countryEg;

  /// No description provided for @currencySar.
  ///
  /// In en, this message translates to:
  /// **'SAR'**
  String get currencySar;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgp;

  /// No description provided for @cityRiyadh.
  ///
  /// In en, this message translates to:
  /// **'Riyadh'**
  String get cityRiyadh;

  /// No description provided for @cityCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get cityCairo;

  /// No description provided for @regionCountryOption.
  ///
  /// In en, this message translates to:
  /// **'{country} · {currency}'**
  String regionCountryOption(String country, String currency);

  /// No description provided for @regionZoneOption.
  ///
  /// In en, this message translates to:
  /// **'{zoneId} — {city}'**
  String regionZoneOption(String zoneId, String city);

  /// No description provided for @kidsMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'My mission'**
  String get kidsMissionTitle;

  /// No description provided for @kidsHi.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}!'**
  String kidsHi(String name);

  /// No description provided for @kidsStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} star} other{{n} stars}}'**
  String kidsStars(int count, String n);

  /// No description provided for @kidsBadges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} badge} other{{n} badges}}'**
  String kidsBadges(int count, String n);

  /// No description provided for @kidsTodayMission.
  ///
  /// In en, this message translates to:
  /// **'Today’s mission'**
  String get kidsTodayMission;

  /// No description provided for @kidsMissionSteps.
  ///
  /// In en, this message translates to:
  /// **'Listen → repeat with the reciter → recite to your teacher'**
  String get kidsMissionSteps;

  /// No description provided for @kidsStartMission.
  ///
  /// In en, this message translates to:
  /// **'Start mission'**
  String get kidsStartMission;

  /// No description provided for @kidsLessonCard.
  ///
  /// In en, this message translates to:
  /// **'Your lesson with your teacher'**
  String get kidsLessonCard;

  /// No description provided for @kidsLessonAt.
  ///
  /// In en, this message translates to:
  /// **'Today at {time}'**
  String kidsLessonAt(String time);

  /// No description provided for @kidsJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get kidsJoin;

  /// No description provided for @kidsWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s lanterns'**
  String get kidsWeekTitle;

  /// No description provided for @kidsWeekLit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You lit {n} lantern this week. Each day you read lights one.} other{You lit {n} lanterns this week. Each day you read lights one.}}'**
  String kidsWeekLit(int count, String n);

  /// No description provided for @kidsDaySa.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get kidsDaySa;

  /// No description provided for @kidsDaySu.
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get kidsDaySu;

  /// No description provided for @kidsDayMo.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get kidsDayMo;

  /// No description provided for @kidsDayTu.
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get kidsDayTu;

  /// No description provided for @kidsDayWe.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get kidsDayWe;

  /// No description provided for @kidsDayTh.
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get kidsDayTh;

  /// No description provided for @kidsDayFr.
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get kidsDayFr;

  /// No description provided for @kidsNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'A note from your teacher'**
  String get kidsNoteTitle;

  /// No description provided for @kidsPathTitle.
  ///
  /// In en, this message translates to:
  /// **'The {surah} path'**
  String kidsPathTitle(String surah);

  /// No description provided for @kidsPathProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} stations'**
  String kidsPathProgress(String done, String total);

  /// No description provided for @kidsPathStations.
  ///
  /// In en, this message translates to:
  /// **'Memorization stations'**
  String get kidsPathStations;

  /// No description provided for @kidsPathAyat.
  ///
  /// In en, this message translates to:
  /// **'Ayat {from}–{to}'**
  String kidsPathAyat(String from, String to);

  /// No description provided for @kidsPathMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get kidsPathMastered;

  /// No description provided for @kidsPathHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get kidsPathHere;

  /// No description provided for @kidsPathComing.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get kidsPathComing;

  /// No description provided for @kidsPathSurahReview.
  ///
  /// In en, this message translates to:
  /// **'Surah review'**
  String get kidsPathSurahReview;

  /// No description provided for @kidsPathFinish.
  ///
  /// In en, this message translates to:
  /// **'At the end of the path: the “{badge}” badge'**
  String kidsPathFinish(String badge);

  /// No description provided for @kidsPathContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue this station'**
  String get kidsPathContinue;

  /// No description provided for @kidsStarsTitle.
  ///
  /// In en, this message translates to:
  /// **'My stars and badges'**
  String get kidsStarsTitle;

  /// No description provided for @kidsBadgesLabel.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get kidsBadgesLabel;

  /// No description provided for @kidsBadgeLocked.
  ///
  /// In en, this message translates to:
  /// **'Not yet earned'**
  String get kidsBadgeLocked;

  /// No description provided for @kidsPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Your stars are just for you'**
  String get kidsPrivateTitle;

  /// No description provided for @kidsPrivateBody.
  ///
  /// In en, this message translates to:
  /// **'Only you, your guardian and your teacher see them. No ranking, no competition.'**
  String get kidsPrivateBody;

  /// No description provided for @kidsEarnStar.
  ///
  /// In en, this message translates to:
  /// **'Earn a star today'**
  String get kidsEarnStar;

  /// D-36 empty state (EN from build prompt; AR pending review).
  ///
  /// In en, this message translates to:
  /// **'Your stars will appear here'**
  String get kidsStarsEmpty;

  /// No description provided for @kidsLanternTitle.
  ///
  /// In en, this message translates to:
  /// **'My lantern colour'**
  String get kidsLanternTitle;

  /// No description provided for @kidsLanternGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get kidsLanternGold;

  /// No description provided for @kidsLanternMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get kidsLanternMint;

  /// No description provided for @kidsLanternSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get kidsLanternSky;

  /// No description provided for @kidsLanternCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get kidsLanternCoral;

  /// No description provided for @kidsReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read instructions aloud'**
  String get kidsReadAloud;

  /// No description provided for @kidsReadAloudSub.
  ///
  /// In en, this message translates to:
  /// **'Helpful while learning to read'**
  String get kidsReadAloudSub;

  /// No description provided for @kidsSounds.
  ///
  /// In en, this message translates to:
  /// **'Celebration sounds'**
  String get kidsSounds;

  /// No description provided for @kidsSoundsSub.
  ///
  /// In en, this message translates to:
  /// **'When you finish a mission'**
  String get kidsSoundsSub;

  /// No description provided for @kidsGuardianTitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian settings'**
  String get kidsGuardianTitle;

  /// No description provided for @kidsGuardianBody.
  ///
  /// In en, this message translates to:
  /// **'App style, consents and lessons — need the guardian PIN.'**
  String get kidsGuardianBody;

  /// No description provided for @kidsGuardianOpen.
  ///
  /// In en, this message translates to:
  /// **'Open with guardian PIN'**
  String get kidsGuardianOpen;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Guardian PIN'**
  String get kidsPinLabel;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'That PIN didn’t match.'**
  String get kidsPinWrong;

  /// COPY-PENDING: not present in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This step is available on the Usayd Academy website for now.'**
  String get webFallbackBody;

  /// No description provided for @homeShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get homeShortcuts;

  /// No description provided for @homeShortcutReview.
  ///
  /// In en, this message translates to:
  /// **'Today’s review'**
  String get homeShortcutReview;

  /// No description provided for @homeShortcutMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory map'**
  String get homeShortcutMemory;

  /// No description provided for @homeShortcutCoach.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get homeShortcutCoach;

  /// No description provided for @homeShortcutExam.
  ///
  /// In en, this message translates to:
  /// **'Tajweed test'**
  String get homeShortcutExam;

  /// No description provided for @homeShortcutLessons.
  ///
  /// In en, this message translates to:
  /// **'My lessons'**
  String get homeShortcutLessons;

  /// No description provided for @homeShortcutChallenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get homeShortcutChallenges;

  /// No description provided for @homeWirdDone.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of today’s wird done'**
  String homeWirdDone(String percent);

  /// No description provided for @homePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String homePercent(String percent);

  /// No description provided for @homePlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get homePlansTitle;

  /// No description provided for @homePlansAll.
  ///
  /// In en, this message translates to:
  /// **'All plans'**
  String get homePlansAll;

  /// No description provided for @homePlansNote.
  ///
  /// In en, this message translates to:
  /// **'Prices from your country’s approved price book.'**
  String get homePlansNote;

  /// No description provided for @homePlanLessons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} lesson a month · {minutes} min} other{{n} lessons a month · {minutes} min}}'**
  String homePlanLessons(int count, String n, String minutes);

  /// No description provided for @homePlanPriceSoon.
  ///
  /// In en, this message translates to:
  /// **'Prices coming soon in your country'**
  String get homePlanPriceSoon;

  /// No description provided for @homePlanTax.
  ///
  /// In en, this message translates to:
  /// **'Tax included where applicable'**
  String get homePlanTax;

  /// No description provided for @homePlanYours.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get homePlanYours;

  /// No description provided for @homePlanSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch to this plan'**
  String get homePlanSwitch;

  /// No description provided for @homePlanIncludes.
  ///
  /// In en, this message translates to:
  /// **'Every plan includes'**
  String get homePlanIncludes;

  /// No description provided for @homePlanInclude1.
  ///
  /// In en, this message translates to:
  /// **'A memorization and review plan your teacher approves'**
  String get homePlanInclude1;

  /// No description provided for @homePlanInclude2.
  ///
  /// In en, this message translates to:
  /// **'A report after every lesson'**
  String get homePlanInclude2;

  /// No description provided for @homePlanInclude3.
  ///
  /// In en, this message translates to:
  /// **'Memory map and review reminders'**
  String get homePlanInclude3;

  /// No description provided for @homePlanInclude4.
  ///
  /// In en, this message translates to:
  /// **'Times in your own time zone'**
  String get homePlanInclude4;

  /// No description provided for @homeSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'My subscription'**
  String get homeSubscriptionTitle;

  /// No description provided for @homeYourPlanNamed.
  ///
  /// In en, this message translates to:
  /// **'Your plan: {plan}'**
  String homeYourPlanNamed(String plan);

  /// No description provided for @homePlanOther.
  ///
  /// In en, this message translates to:
  /// **'Want a different plan?'**
  String get homePlanOther;

  /// No description provided for @homePlanChange.
  ///
  /// In en, this message translates to:
  /// **'Change your plan'**
  String get homePlanChange;

  /// No description provided for @homeTeachersTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured teachers'**
  String get homeTeachersTitle;

  /// No description provided for @homeTeachersAll.
  ///
  /// In en, this message translates to:
  /// **'All teachers'**
  String get homeTeachersAll;

  /// No description provided for @homeTeachersNote.
  ///
  /// In en, this message translates to:
  /// **'Chosen by academic supervision — never paid placement.'**
  String get homeTeachersNote;

  /// No description provided for @homeTeachersNoRatings.
  ///
  /// In en, this message translates to:
  /// **'We don’t show unverified ratings or learner counts.'**
  String get homeTeachersNoRatings;

  /// No description provided for @homeTeacherVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified credentials'**
  String get homeTeacherVerified;

  /// No description provided for @homeTeacherIjazah.
  ///
  /// In en, this message translates to:
  /// **'Ijazah track'**
  String get homeTeacherIjazah;

  /// No description provided for @homeTeacherViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get homeTeacherViewProfile;

  /// No description provided for @homeTeacherTeachesChildren.
  ///
  /// In en, this message translates to:
  /// **'Teaches: children'**
  String get homeTeacherTeachesChildren;

  /// No description provided for @homeTeacherTeachesAdults.
  ///
  /// In en, this message translates to:
  /// **'Teaches: adults'**
  String get homeTeacherTeachesAdults;

  /// No description provided for @homeTeacherTeachesAll.
  ///
  /// In en, this message translates to:
  /// **'Teaches: children · adults'**
  String get homeTeacherTeachesAll;

  /// No description provided for @homePlanPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get homePlanPerMonth;

  /// No description provided for @homePlanUsageLabel.
  ///
  /// In en, this message translates to:
  /// **'Lessons this month'**
  String get homePlanUsageLabel;

  /// No description provided for @homePlanUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total}'**
  String homePlanUsage(String used, String total);

  /// No description provided for @homePlanLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have {left} of {total} lessons left this month.} other{You have {left} of {total} lessons left this month.}}'**
  String homePlanLeft(int count, String left, String total);

  /// No description provided for @teacherProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher profile'**
  String get teacherProfileTitle;

  /// No description provided for @teacherSafeguardingBadge.
  ///
  /// In en, this message translates to:
  /// **'Safeguarding check done'**
  String get teacherSafeguardingBadge;

  /// No description provided for @teacherFactLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get teacherFactLanguages;

  /// No description provided for @teacherFactRiwayah.
  ///
  /// In en, this message translates to:
  /// **'Riwayah'**
  String get teacherFactRiwayah;

  /// No description provided for @teacherFactTeaches.
  ///
  /// In en, this message translates to:
  /// **'Teaches'**
  String get teacherFactTeaches;

  /// No description provided for @teacherFactLength.
  ///
  /// In en, this message translates to:
  /// **'Lesson length'**
  String get teacherFactLength;

  /// No description provided for @teacherMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String teacherMinutes(String n);

  /// No description provided for @teacherAudienceChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get teacherAudienceChildren;

  /// No description provided for @teacherAudienceAdults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get teacherAudienceAdults;

  /// No description provided for @teacherAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'Children · adults'**
  String get teacherAudienceAll;

  /// No description provided for @teacherAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get teacherAbout;

  /// No description provided for @teacherCredentials.
  ///
  /// In en, this message translates to:
  /// **'Credentials'**
  String get teacherCredentials;

  /// No description provided for @teacherIjazahChain.
  ///
  /// In en, this message translates to:
  /// **'Ijazah and chain'**
  String get teacherIjazahChain;

  /// No description provided for @teacherIjazahPending.
  ///
  /// In en, this message translates to:
  /// **'Issuer and date after verification'**
  String get teacherIjazahPending;

  /// No description provided for @teacherVerifiedChip.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get teacherVerifiedChip;

  /// No description provided for @teacherSafeguardingCheck.
  ///
  /// In en, this message translates to:
  /// **'Safeguarding check'**
  String get teacherSafeguardingCheck;

  /// No description provided for @teacherCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get teacherCompleted;

  /// No description provided for @teacherSpecialties.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get teacherSpecialties;

  /// No description provided for @teacherApproach.
  ///
  /// In en, this message translates to:
  /// **'Teaching approach'**
  String get teacherApproach;

  /// No description provided for @teacherBook.
  ///
  /// In en, this message translates to:
  /// **'Book a level assessment with this teacher'**
  String get teacherBook;

  /// No description provided for @homePlanRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}.'**
  String homePlanRenews(String date);

  /// COPY-PENDING (paper redesign): new home copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Today\'s wird is ready,'**
  String get homeHeadlineLead;

  /// COPY-PENDING (paper redesign): new home copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'one steady step a day.'**
  String get homeHeadlineTail;

  /// COPY-PENDING (paper redesign): new home copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review due} other{{n} reviews due}}'**
  String homeDueRevisions(int count, String n);

  /// COPY-PENDING (paper redesign): new home copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Lessons a month and monthly price per plan'**
  String get homePlansChartCaption;

  /// COPY-PENDING (paper redesign): new home copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{lesson a month} other{lessons a month}}'**
  String homePlanLessonsUnit(int count);

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPage(String current, String total);

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Usayd!'**
  String get onboarding1Kicker;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A teacher who knows you'**
  String get onboarding1Title;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teachers with verified credentials, chosen by academic supervision, for memorization, tajweed and children\'s foundations.'**
  String get onboarding1Body;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A wird every day'**
  String get onboarding2Kicker;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A memorization plan that keeps pace with you'**
  String get onboarding2Title;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A plan your teacher approves, and a memory map that reminds you to review on time.'**
  String get onboarding2Body;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A live lesson?'**
  String get onboarding3Kicker;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Book in your time, follow your progress'**
  String get onboarding3Title;

  /// COPY-PENDING (onboarding): new welcome-page copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Lesson times in your local time zone, and a report after every lesson.'**
  String get onboarding3Body;

  /// COPY-PENDING (USYD-795): shown to a child account; whether a child may book is an owner decision (USYD-808 F7).
  ///
  /// In en, this message translates to:
  /// **'Consultations are not available here'**
  String get consultationClosedTitle;

  /// COPY-PENDING (USYD-795): shown to a child account; whether a child may book is an owner decision (USYD-808 F7).
  ///
  /// In en, this message translates to:
  /// **'This account cannot book a fiqh consultation.'**
  String get consultationClosedBody;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Ask with confidence'**
  String get consultationKicker;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Fiqh consultation'**
  String get consultationTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'One-to-one with a teacher you choose, at a time that suits you.'**
  String get consultationNote;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Book a consultation'**
  String get consultationBook;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose a teacher'**
  String get consultationStep1;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick the length, day and hour'**
  String get consultationStep2;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The teacher is told once you pay'**
  String get consultationStep3;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose the teacher you want to ask.'**
  String get consultationTeachersNote;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String consultationFrom(String price);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Next free: {when}'**
  String consultationNextFree(String when);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No free time right now'**
  String get consultationNoSlot;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get consultationChoose;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String consultationMinutes(String n);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get consultationLengthTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get consultationDayTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick an hour'**
  String get consultationHourTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{time}, taken'**
  String consultationHourTaken(String time);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Times are in {city} time ({offset}).'**
  String consultationZoneNote(String city, String offset);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your question (optional)'**
  String get consultationQuestionLabel;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Write it briefly so the teacher can prepare.'**
  String get consultationQuestionHint;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get consultationContinue;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken'**
  String get consultationSlotTakenTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick another hour.'**
  String get consultationSlotTakenBody;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Review and pay'**
  String get consultationSummaryTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get consultationRowTeacher;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get consultationRowLength;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your time'**
  String get consultationRowTime;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s time'**
  String get consultationRowTeacherTime;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Total, tax included'**
  String get consultationRowTotal;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Held for you until {time}'**
  String consultationHeldUntil(String time);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String consultationPay(String amount);

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Sample payment: no money is taken.'**
  String get consultationPayNote;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your hold ended'**
  String get consultationExpiredTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick the time again.'**
  String get consultationExpiredBody;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Payment did not go through'**
  String get consultationPayFailedTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged. Try again.'**
  String get consultationPayFailedBody;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get consultationDoneTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The teacher has been notified of your booking.'**
  String get consultationDoneBody;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get consultationDoneHome;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You can join 10 minutes before the start.'**
  String get consultationStartsIn;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get consultationUpcoming;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get consultationPast;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Declined by the teacher'**
  String get consultationStatusDeclined;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Cancel consultation'**
  String get consultationCancel;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Cancel this consultation?'**
  String get consultationCancelTitle;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The booked time is given up. This cannot be undone.'**
  String get consultationCancelBody;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get consultationCancelKeep;

  /// COPY-PENDING (USYD-801): fiqh consultation copy; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t cancel it. Check the list and try again.'**
  String get consultationCancelFailed;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Consultation requests'**
  String get consultationRequestsTitle;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{name} booked a consultation'**
  String consultationRequestFrom(String name);

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get consultationAccept;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get consultationDecline;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get consultationDeclineTitle;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The learner will see that you declined. This cannot be undone.'**
  String get consultationDeclineBody;

  /// COPY-PENDING (USYD-801): fiqh consultation, teacher side; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t record your answer. Check the list and try again.'**
  String get consultationDecisionFailed;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'My consultations'**
  String get consultationMineTitle;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the teacher'**
  String get consultationStatusAwaiting;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get consultationStatusConfirmed;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get consultationStatusCompleted;

  /// COPY-PENDING (fiqh-consultation): new copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get consultationStatusCancelled;

  /// COPY-PENDING (USYD-758): not present in the design exports; needs copy review. Tone named before the text when a toast is read aloud.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get toastSuccess;

  /// COPY-PENDING (USYD-758): not present in the design exports; needs copy review. Tone named before the text when a toast is read aloud.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get toastInfo;

  /// COPY-PENDING (USYD-758): not present in the design exports; needs copy review. Tone named before the text when a toast is read aloud.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get toastWarning;

  /// COPY-PENDING (USYD-758): not present in the design exports; needs copy review. Tone named before the text when a toast is read aloud.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get toastError;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatTitle;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, unread{Unread} pinned{Pinned} other{All}}'**
  String chatFilter(String filter);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get chatTyping;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, voice{Voice note} image{Photo} video{Video} file{File} recitation{Recitation} homework{Homework} quran{Qur’an passage} lesson{Lesson summary} system{Update} other{Message}}'**
  String chatKind(String kind);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatEmpty;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No conversations match “{query}”'**
  String chatNoResults(String query);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{n} unread messages}}'**
  String chatUnread(int count, String n);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{state, select, pinned{Pinned} muted{Muted} other{Online}}'**
  String chatState(String state);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{status, select, sending{Sending} sent{Sent} delivered{Delivered} failed{Not sent} other{Read}}'**
  String chatDelivery(String status);

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get chatSearchHint;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get chatSearchClear;

  /// COPY-PENDING (USYD-765): chat inbox copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{action, select, pin{Pin} unpin{Unpin} mute{Mute} unmute{Unmute} read{Mark as read} unread{Mark as unread} other{More}}'**
  String chatAction(String action);

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Last seen {when}'**
  String chatLastSeen(String when);

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new message} other{{n} new messages}}'**
  String chatNewMessages(int count, String n);

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{event, select, booked{A lesson was booked} moved{The lesson was moved} other{Update}}'**
  String chatSystem(String event);

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Next lesson · {when}'**
  String chatNextLesson(String when);

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to try again.'**
  String get chatNotSent;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get chatComposerHint;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Voice messages are coming in an update soon.'**
  String get chatVoiceSoon;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your messages will go out when you\'re back.'**
  String get chatOfflineHint;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Go to the latest messages'**
  String get chatLatest;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Start with a salam.'**
  String get chatThreadEmpty;

  /// COPY-PENDING (USYD-766): chat thread copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Loading earlier messages'**
  String get chatEarlier;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{action, select, reply{Reply} copy{Copy} edit{Edit} deleteMe{Delete for me} deleteAll{Delete for everyone} report{Report} other{More}}'**
  String chatMessageAction(String action);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{reaction, select, thumbsUp{Like} heart{Love} dua{Dua} star{Excellent} check{Done} other{Reaction}}'**
  String chatReaction(String reaction);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Reactions: {list}'**
  String chatReactions(String list);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get chatEdited;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get chatDeleted;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{mine, select, yes{Replying to your message} other{Replying to {name}}}'**
  String chatReplyingTo(String mine, String name);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get chatEditing;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get chatSave;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get chatCopied;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t do that. Try again.'**
  String get chatActionFailed;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Sent for review.'**
  String get chatReported;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Report this message?'**
  String get chatReportTitle;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'It will be sent for review.'**
  String get chatReportBody;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{scope, select, everyone{Delete for everyone?} other{Delete for you?}}'**
  String chatDeleteTitle(String scope);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{scope, select, everyone{It disappears for both of you; a note stays in its place.} other{It disappears from this conversation for you only.}}'**
  String chatDeleteBody(String scope);

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDelete;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The original message isn\'t available.'**
  String get chatQuoteMissing;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Show the original message'**
  String get chatShowQuoted;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get chatPlay;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get chatPause;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed}'**
  String chatSpeed(String speed);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{position} of {length}'**
  String chatProgress(String position, String length);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Playback arrives with the audio integration.'**
  String get chatPlaybackSoon;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s grade'**
  String get chatGrade;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the teacher\'s grade'**
  String get chatAwaitingGrade;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get chatDueToday;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get chatDueTomorrow;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String chatDueOn(String date);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get chatOverdue;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get chatHomeworkOpen;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get chatHomeworkDone;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get chatMarkDone;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get chatMarkNotDone;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Surah {surah} · ayat {from}–{to}'**
  String chatAyahRange(String surah, String from, String to);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Open passage'**
  String get chatOpenPassage;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get chatViewPhoto;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get chatPlayVideo;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get chatOpenFile;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get chatEmoji;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get chatKeyboard;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{group, select, smileys{Smileys} hands{Hands} hearts{Hearts} nature{Nature} study{Study} other{Emoji}}'**
  String chatEmojiGroup(String group);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDeleteChar;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get chatAttach;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Attaching photos, videos and files arrives with the media integration.'**
  String get chatAttachSoon;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and files open with the media integration.'**
  String get chatMediaSoon;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{size} {unit, select, kb{KB} mb{MB} other{bytes}}'**
  String chatFileSize(String size, String unit);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Open report'**
  String get chatOpenReport;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get chatMessageOptions;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Quick replies'**
  String get chatQuickReplies;

  /// COPY-PENDING (USYD-767): chat interaction copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{key, select, praise{Well done, may Allah bless you.} revise{Please revise this part before the lesson.} homework{I\'ll send your homework soon.} lesson{See you in our next lesson, in sha\' Allah.} other{Thank you.}}'**
  String chatQuickReply(String key);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Recording a voice message'**
  String get chatRecording;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Starts recording'**
  String get chatRecordStart;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get chatRecordDelete;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Send voice message'**
  String get chatRecordSend;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Recording deleted.'**
  String get chatRecordDeleted;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Too short to send. Tap the mic, speak, then tap Send.'**
  String get chatRecordShort;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Voice messages stop at {limit}, so this one was sent.'**
  String chatRecordLimit(String limit);

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start recording. Try again.'**
  String get chatRecordFailed;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Slide to cancel'**
  String get chatRecordSlide;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Recording locked. Tap Send when you\'re done.'**
  String get chatRecordLocked;

  /// COPY-PENDING (USYD-768): rich message copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get chatAttachCamera;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planYourPlan;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{lessons} lessons a month · {minutes} min each'**
  String planLessonsLine(String lessons, String minutes);

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planTermMonthly;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get planTermQuarterly;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planTermAnnual;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'billed every month'**
  String get planBilledMonthly;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'billed every 3 months'**
  String get planBilledQuarterly;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'billed every year'**
  String get planBilledAnnual;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{price} per lesson'**
  String planPerLesson(String price);

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Save {price}'**
  String planSaving(String price);

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'VAT included'**
  String get planVatIncluded;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get planRenewalTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and refund policy'**
  String get planPolicyTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get planSubscribe;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get planContactSupport;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Available soon'**
  String get planSoonTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Plans and prices open here soon. Add your name and we will tell you.'**
  String get planSoonBody;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get planNotifyMe;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You are on the list'**
  String get planNotified;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We will tell you when plans open.'**
  String get planNotifiedToast;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Could not add you. Try again.'**
  String get planNotifyFailed;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Not available in your country yet'**
  String get planCountryTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Join the waitlist and we will tell you when it opens.'**
  String get planCountryBody;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Join the waitlist'**
  String get planJoinWaitlist;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian'**
  String get planGuardianTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your guardian chooses and pays for a plan.'**
  String get planGuardianBody;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Sign in to subscribe'**
  String get planSignInTitle;

  /// COPY-PENDING (USYD-773): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get planSignIn;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose your lessons'**
  String get scheduleTitle;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Pick {days} days a week. Your plan gives {lessons} lessons a month.'**
  String scheduleIntro(String days, String lessons);

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Days and times'**
  String get scheduleDaysTitle;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your plan has {days} lessons a week. Take a day off first.'**
  String scheduleDaysFull(String days);

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Half an hour earlier'**
  String get scheduleEarlier;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Half an hour later'**
  String get scheduleLater;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get scheduleStartTitle;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get scheduleStartChange;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Times recalculated for {city}.'**
  String scheduleZoneChanged(String city);

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your first {count} lessons'**
  String schedulePreviewTitle(String count);

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {time}'**
  String scheduleTeacherTime(String time);

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher busy'**
  String get scheduleBusy;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get scheduleSwapTo;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get scheduleSwapped;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This time does not exist on this date, so the lesson moves to the next valid time.'**
  String get scheduleGapNote;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This time happens twice on this date. The first one is used.'**
  String get scheduleOverlapNote;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The teacher has no room for these times'**
  String get scheduleNoRoomTitle;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Try other days or times, or choose another teacher.'**
  String get scheduleNoRoomBody;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose another teacher'**
  String get scheduleOtherTeacher;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose a teacher first'**
  String get scheduleNoTeacher;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get scheduleContinue;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Continue with this teacher'**
  String get teacherContinuePlan;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Review and agree'**
  String get reviewTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Your times are kept for {time}'**
  String reviewHoldLeft(String time);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'One minute left to keep your times.'**
  String get reviewHoldWarn;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Your times were released'**
  String get reviewExpiredTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'They are kept only for a short while. Hold them again if they are still free.'**
  String get reviewExpiredBody;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Hold again'**
  String get reviewHoldAgain;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Some times were taken'**
  String get reviewPartialTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Pick other times for these dates. The rest stay yours.'**
  String get reviewPartialBody;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'These times are no longer free'**
  String get reviewTakenTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Pick times again'**
  String get reviewPickAgain;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'This plan is not sold in your market yet'**
  String get reviewNotSoldTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts'**
  String get reviewTooManyTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Try again in a little while.'**
  String get reviewTooManyBody;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reviewTryAgain;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get reviewSummaryTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {name}'**
  String reviewTeacher(String name);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'First lesson: {date}'**
  String reviewFirstLesson(String date);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'All {count} dates'**
  String reviewDatesTitle(String count);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get reviewQuoteTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Sold by {merchant}'**
  String reviewMerchant(String merchant);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get reviewSubtotal;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get reviewDiscount;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get reviewTax;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'VAT (included)'**
  String get reviewTaxIncluded;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reviewTotal;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'This price is valid until {time}'**
  String reviewQuoteValid(String time);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'This price has expired'**
  String get reviewQuoteExpiredTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Get a new price'**
  String get reviewQuoteRefresh;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'The price changed'**
  String get reviewChangedTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'The new total is {total}. Agree again to continue.'**
  String reviewChangedBody(String total);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'I have seen the new total'**
  String get reviewChangedConfirm;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get reviewRenewalTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and refunds'**
  String get reviewRefundTitle;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'I agree that my plan renews by itself.'**
  String get reviewAgreeRenewal;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Pay {total}'**
  String reviewPay(String total);

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get reviewPayPlain;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Free assessment'**
  String get assessTitle;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get assessGoal;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Memorisation'**
  String get assessGoalHifz;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get assessGoalTajweed;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Ijazah'**
  String get assessGoalIjazah;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get assessGoalRecitation;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your level now'**
  String get assessLevel;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Lesson language'**
  String get assessLanguage;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get assessTeacher;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No preference'**
  String get assessTeacherAny;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A woman'**
  String get assessTeacherFemale;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'A man'**
  String get assessTeacherMale;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Show free times'**
  String get assessShowTimes;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No free time right now'**
  String get assessNoTimes;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Join the waiting list'**
  String get assessWaitlist;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You are on the waiting list.'**
  String get assessWaitlisted;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We will reach you on'**
  String get assessContact;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get assessContinue;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Book the free assessment'**
  String get assessConfirm;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Free. No payment is taken.'**
  String get assessNoPay;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your assessment is booked'**
  String get assessBooked;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Choose another.'**
  String get assessSlotTaken;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The safety check did not pass. Try again later or contact support.'**
  String get assessCheckFailed;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get assessFailed;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your teacher recommends'**
  String get assessResult;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to this plan'**
  String get assessSubscribe;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to book the assessment.'**
  String get assessGuardian;

  /// COPY-PENDING (USYD-774): free assessment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Start with a free assessment'**
  String get assessStart;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get paymentConfirming;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'This can take a minute. You will not be charged twice.'**
  String get paymentConfirmingBody;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your bank is still confirming'**
  String get paymentPending;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen. Your times stay with this payment until the answer arrives.'**
  String get paymentPendingBody;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Continue payment'**
  String get paymentContinue;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get paymentCheckAgain;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through'**
  String get paymentDeclined;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'We could not open the payment page'**
  String get paymentNotStarted;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Trying again is safe: it continues the same payment.'**
  String get paymentNotStartedBody;

  /// COPY-PENDING (USYD-777): payment copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Back to review'**
  String get paymentBackToReview;

  /// COPY-PENDING (USYD-776): checkout copy, not in the design exports; needs copy review. Legal text comes from the server.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to pay.'**
  String get reviewPayOffline;

  /// COPY-PENDING (USYD-775): subscription copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Your times are saved.'**
  String get scheduleSaved;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'My subscription'**
  String get billingTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'No subscription yet'**
  String get billingNoneTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan and a teacher to start your lessons.'**
  String get billingNoneBody;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get billingSeePlans;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment'**
  String get billingPendingTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your lessons start once the payment is confirmed.'**
  String get billingPendingBody;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Check payment'**
  String get billingPendingAction;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'{plan} · {term}'**
  String billingPlanLine(String plan, String term);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date} for {amount}'**
  String billingRenewsOn(String date, String amount);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewal is on'**
  String get billingAutoRenewOn;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewal is off'**
  String get billingAutoRenewOff;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Manage renewal'**
  String get billingManageRenewal;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renews soon'**
  String get billingDueSoonTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Review renewal'**
  String get billingReviewRenewal;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Payment needed'**
  String get billingPastDueTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get billingPayNow;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get billingCancelledTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String billingEndsOn(String date);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get billingExpiredTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String billingEndedOn(String date);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Subscribe again'**
  String get billingResubscribe;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'This step opens in the next update.'**
  String get billingNextStep;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson credits'**
  String get billingWalletTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get billingCreditAvailable;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get billingCreditReserved;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get billingCreditConsumed;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get billingCreditReturned;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get billingCreditExpired;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get billingCreditExpiringSoon;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Expires on {date}'**
  String billingExpiringOn(String date);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get billingHistoryTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'No credit movements yet.'**
  String get billingHistoryEmpty;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson booked'**
  String get billingReasonBooked;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson done'**
  String get billingReasonDone;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Cancelled in time'**
  String get billingReasonCancelledInTime;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Late cancellation'**
  String get billingReasonLateCancel;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Teacher was absent'**
  String get billingReasonTeacherAbsence;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Credit expired'**
  String get billingReasonExpired;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get billingReasonRefund;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get billingReasonRenewal;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Adds {count} to your credits'**
  String billingCreditUp(String count);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Takes {count} from your credits'**
  String billingCreditDown(String count);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get billingPaymentsTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get billingPaymentsEmpty;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billingPaymentPaid;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get billingPaymentPending;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get billingPaymentFailed;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get billingPaymentRefunded;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get billingPaymentDetail;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get billingPaymentMethod;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get billingPaymentReference;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get billingPaymentDate;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Request a refund'**
  String get billingRefundRequest;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Invoices and receipts'**
  String get billingInvoicesTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get billingInvoicesEmpty;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get billingInvoiceKind;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get billingReceiptKind;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get billingOpenPdf;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get billingOpening;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t open this document. Try again.'**
  String get billingOpenFailed;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change or cancel your plan'**
  String get billingChangeTitle;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Our team will help you with this.'**
  String get billingChangeBody;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get billingContactSupport;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Showing your last view from {time}. Actions are off until you reconnect.'**
  String billingAsOf(String time);

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get accountSubscription;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Plan, credits, payments and invoices'**
  String get accountSubscriptionSub;

  /// COPY-PENDING (USYD-779): billing copy, not in the design exports; needs copy review. Amounts, states and policy text come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get billingPlanTitle;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew'**
  String get renewalAutoRenew;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'We charge your saved payment method on the renewal date and tell you the result.'**
  String get renewalServerCharges;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'This renewal needs you to complete it.'**
  String get renewalLearnerCharges;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Grace period ends on {date}.'**
  String renewalGraceEnds(String date);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Unused credits expire on {date}.'**
  String renewalCreditsExpire(String date);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Review the new price'**
  String get renewalReviewPrice;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'The renewal price changes on {date}: {from} → {to}'**
  String renewalPriceAlert(String date, String from, String to);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renew now'**
  String get renewalRenewNow;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Turn off auto-renew?'**
  String get renewalOffTitle;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Turn on auto-renew?'**
  String get renewalOnTitle;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Turn off auto-renew'**
  String get renewalOffConfirm;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Turn on auto-renew'**
  String get renewalOnConfirm;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'I agree to renew automatically at {price}.'**
  String renewalConsent(String price);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'This changed since you opened it. Please read it again.'**
  String get renewalChanged;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew is off.'**
  String get renewalDoneOff;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew is on.'**
  String get renewalDoneOn;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change auto-renew. Nothing changed.'**
  String get renewalFailed;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'The renewal price is changing'**
  String get priceChangeTitle;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Now: {price}'**
  String priceChangeFrom(String price);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'From {date}: {price}'**
  String priceChangeTo(String date, String price);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Accept the new price'**
  String get priceChangeAccept;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Turn off renewal'**
  String get priceChangeTurnOff;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get priceChangePlan;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'The price changed again. Please read it again.'**
  String get priceChangeChanged;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Please answer before you continue. Your plan does not renew at a new price without your answer.'**
  String get priceChangeMust;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your answer is saved.'**
  String get priceChangeSaved;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your answer. Nothing changed.'**
  String get priceChangeFailed;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renew your plan'**
  String get renewNowTitle;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Total: {price}'**
  String renewNowTotal(String price);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'This quote is valid until {time}.'**
  String renewNowValid(String time);

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'Payment arrives in a later step.'**
  String get renewNowLater;

  /// COPY-PENDING (USYD-780): renewal copy, not in the design exports; needs copy review. Prices, dates, consequences and who charges come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get a quote. Nothing changed.'**
  String get renewNowFailed;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Request a refund'**
  String get refundTitle;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Why are you asking for a refund?'**
  String get refundReasonLabel;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get refundNoteLabel;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'See what happens'**
  String get refundSeePreview;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'You get back: {amount}'**
  String refundPreviewAmount(String amount);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Deduction: {amount}'**
  String refundPreviewDeduction(String amount);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'How long it takes: {duration}'**
  String refundPreviewDuration(String duration);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'This changed. Please read it again.'**
  String get refundChanged;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Request the refund'**
  String get refundConfirm;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change my answer'**
  String get refundEdit;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your refund request was sent.'**
  String get refundDone;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your request. Nothing changed.'**
  String get refundFailed;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Nothing changed.'**
  String get refundLoadFailed;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'This payment can\'t be refunded'**
  String get refundNotEligibleTitle;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Only a guardian can ask for a refund on a child\'s account.'**
  String get refundGuardianOnly;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your refund request'**
  String get refundTrackingTitle;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'View refund request'**
  String get refundViewRequest;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get refundStatusRequested;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get refundStatusUnderReview;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get refundStatusApproved;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get refundStatusRejected;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get refundStatusPaidOut;

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Refund: {status}'**
  String refundChip(String status);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Requested on {date}'**
  String refundRequestedOn(String date);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Why: {reason}'**
  String refundRejectedWhy(String reason);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Paid out on {date}'**
  String refundPaidOn(String date);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Paid to: {method}'**
  String refundPaidTo(String method);

  /// COPY-PENDING (USYD-782): refund copy, not in the design exports; needs copy review. Amounts, reasons, statuses and timing come from the server.
  ///
  /// In en, this message translates to:
  /// **'Can I get a refund?'**
  String get refundWhyNot;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'You\'re subscribed'**
  String get activationTitle;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Setting up your lessons…'**
  String get activationProcessingTitle;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your payment is confirmed. This can take a moment.'**
  String get activationProcessingBody;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'{plan} · {term}'**
  String activationPlanLine(String plan, String term);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String activationRenews(String date);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String activationEnds(String date);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons added to your account'**
  String activationCredits(int count);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your first lesson is {when}'**
  String activationFirstIn(String when);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your booked lessons'**
  String get activationLessonsTitle;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'{teacher} · {minutes} min'**
  String activationLessonLine(String teacher, int minutes);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons still to book. Your credits are safe.'**
  String activationPartial(int count);

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book them'**
  String get activationBookThem;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your credits are ready. Pick your first lesson.'**
  String get activationCreditsFirst;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book your first lesson'**
  String get activationBookFirst;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Add all to calendar'**
  String get activationAddAll;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get activationAddOne;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'In your calendar'**
  String get activationInCalendar;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'The lessons are in your calendar.'**
  String get activationCalendarAdded;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Calendar access is off. Turn it on in Settings to add lessons.'**
  String get activationCalendarDenied;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get activationOpenSettings;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Calendar isn\'t available in this version yet.'**
  String get activationCalendarUnavailable;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t add the lessons. Nothing was added.'**
  String get activationCalendarFailed;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get activationReceipt;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'Go to Today'**
  String get activationDone;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your subscription. Nothing changed.'**
  String get activationFailed;

  /// COPY-PENDING (USYD-778): activation copy, not in the design exports; needs copy review. Plan, dates, credits and the list of lessons come from the server.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{tomorrow} other{in {count} days}}'**
  String activationWhen(int count);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Manage lesson'**
  String get lessonManageAction;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Manage this lesson'**
  String get lessonManageTitle;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Cancel the lesson'**
  String get lessonManageCancel;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get lessonManageMove;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book a makeup lesson'**
  String get lessonManageMakeup;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Nothing can be changed on this lesson.'**
  String get lessonManageNone;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the options for this lesson.'**
  String get lessonManageFailed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the teacher to answer your request for {time}.'**
  String lessonRequestPending(String time);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The teacher approved the new time.'**
  String get lessonRequestApproved;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The teacher couldn\'t make that time. Your lesson stays as it is.'**
  String get lessonRequestDeclined;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The request expired. Your lesson stays as it is.'**
  String get lessonRequestExpired;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Times the teacher suggests'**
  String get lessonRequestSuggested;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Cancel this lesson?'**
  String get lessonCancelTitle;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your credit comes back'**
  String get lessonCancelReturned;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The lesson credit is used'**
  String get lessonCancelUsed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Keep the lesson'**
  String get lessonCancelKeep;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get lessonCancelNoUndo;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The outcome changed since you opened this. Please read it again.'**
  String get lessonCancelChanged;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson cancelled. Your credit was returned.'**
  String get lessonCancelDoneReturned;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson cancelled. The lesson credit was used.'**
  String get lessonCancelDoneUsed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get lessonCancelBookAgain;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t cancel the lesson. Nothing changed.'**
  String get lessonCancelFailed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get lessonMoveTitle;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Times in your time zone ({zone})'**
  String lessonMoveYourZone(String zone);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s time: {time}'**
  String lessonMoveTeacherTime(String time);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The teacher has no free times right now.'**
  String get lessonMoveNoRoom;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Choose another.'**
  String get lessonMoveTaken;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new time'**
  String get lessonMoveConfirm;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Send the request to the teacher'**
  String get lessonMoveSend;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your lesson moved to {time}.'**
  String lessonMoveDone(String time);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Your lesson stays as it is until the teacher answers.'**
  String get lessonMoveRequested;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t change the time. Your lesson is unchanged.'**
  String get lessonMoveFailed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book a makeup lesson'**
  String get makeupTitle;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your credit was returned. Choose a time for a makeup lesson, or keep the credit.'**
  String get makeupBody;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'This offer ends {time}'**
  String makeupEnds(String time);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book this time'**
  String get makeupBook;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Keep the credit'**
  String get makeupKeep;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Makeup lesson booked for {time}.'**
  String makeupBooked(String time);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'The credit stays in your wallet.'**
  String get makeupKept;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'This offer has ended. Your credit stays in your wallet.'**
  String get makeupExpired;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete that. Nothing changed.'**
  String get makeupFailed;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Lesson credits'**
  String get creditsLeftTitle;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String creditsLeftCount(String count);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Book another lesson'**
  String get creditsLeftBook;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'No credits left'**
  String get creditsLeftNone;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Your plan renews on {date}.'**
  String creditsLeftRenews(String date);

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get creditsLeftChange;

  /// COPY-PENDING (USYD-781): lesson-change copy, not in the design exports; needs copy review. Outcomes, windows and approvals come from the server.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get creditsLeftTopUp;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian chooses the plan and pays. We will send them a request.'**
  String get askIntro;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian answers on their own device, not in your account.'**
  String get askNotice;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get askChannelEmail;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get askChannelSms;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian\'s e-mail'**
  String get askContactEmail;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian\'s phone number'**
  String get askContactSms;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Enter your guardian\'s contact.'**
  String get askContactEmpty;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Check the contact and try again.'**
  String get askContactInvalid;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Send the request'**
  String get askSend;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get askPendingTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We sent it to {contact}. Your guardian has to open it.'**
  String askPendingBody(String contact);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Remind my guardian'**
  String get askRemind;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent.'**
  String get askRemindSent;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'You can remind again a little later.'**
  String get askRemindTooSoon;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We could not send it. Try again.'**
  String get askRemindFailed;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian said yes'**
  String get askApprovedTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'They will choose the plan for you.'**
  String get askApprovedBody;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Not for now'**
  String get askDeclinedTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your guardian decided not to go ahead for now. You can keep learning with what you have.'**
  String get askDeclinedBody;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'The request expired'**
  String get askExpiredTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Send it again so your guardian can open it.'**
  String get askExpiredBody;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Send it again'**
  String get askSendAgain;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Approval for your child'**
  String get guardianInvTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'{child} asked you to approve their lessons on Usayd Academy.'**
  String guardianInvIntro(String child);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'What you would agree to'**
  String get guardianInvWhat;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Policy version {version}'**
  String guardianInvPolicy(String version);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Open until {date}'**
  String guardianInvExpires(String date);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Verify it is you'**
  String get guardianInvVerify;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Live lessons'**
  String get purposeLessons;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Recording lessons'**
  String get purposeRecording;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Competitions'**
  String get purposeCompetitions;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'AI feedback on recitation audio'**
  String get purposeAiProcessing;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get guardianOtpTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {contact}.'**
  String guardianOtpBody(String contact);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get guardianOtpField;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get guardianOtpVerify;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get guardianOtpResend;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'That code is not right.'**
  String get guardianOtpWrong;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Too many codes. Try again in a moment.'**
  String get guardianOtpTooMany;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We could not send the code. Try again.'**
  String get guardianOtpFailed;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your decision'**
  String get guardianDecideTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Choose for each item. Nothing is chosen for you.'**
  String get guardianDecideHint;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get guardianAllow;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Do not allow'**
  String get guardianDeny;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Declaration'**
  String get guardianDeclTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'The declaration text is being prepared by the academy.'**
  String get guardianDeclPending;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get guardianNameLabel;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'I confirm I am this child\'s guardian and these choices are mine.'**
  String get guardianAgree;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Send my decision'**
  String get guardianSubmit;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get guardianDoneTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your decision was recorded. You can change it later from your account.'**
  String get guardianDoneGranted;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Your decision was recorded. Nothing was allowed.'**
  String get guardianDoneDenied;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Already answered'**
  String get guardianAlreadyTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'This request already has an answer.'**
  String get guardianAlreadyBody;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'This link has expired'**
  String get guardianExpiredTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Ask your child to send the request again.'**
  String get guardianExpiredBody;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We could not open this request. Try again.'**
  String get guardianInvFailed;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'My children'**
  String get familyTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'No children are linked to your account yet.'**
  String get familyEmpty;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'What you agreed to'**
  String get familyConsents;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Nothing agreed yet.'**
  String get familyNoConsents;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get consentApproved;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get consentPending;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get consentRevoked;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get consentExpired;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get consentWithdraw;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this consent?'**
  String get withdrawTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'{child} will no longer be covered by “{purpose}”.'**
  String withdrawBody(String child, String purpose);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Withdrawing may affect your child\'s lessons. You will see what changes after you confirm.'**
  String get withdrawImpact;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawConfirm;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get withdrawKeep;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'The consent was withdrawn.'**
  String get withdrawDone;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'We could not withdraw it. Try again.'**
  String get withdrawFailed;

  /// COPY-PENDING (USYD-783): guardian billing copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get switcherOwn;

  /// COPY-PENDING (USYD-783): guardian billing copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Showing billing for'**
  String get switcherViewing;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Buying for'**
  String get switcherTitle;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'For {child}'**
  String switcherFor(String child);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Myself'**
  String get switcherSelf;

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'{child} needs your approval for lessons first.'**
  String switcherNeedsApproval(String child);

  /// COPY-PENDING (USYD-783): minors and guardian copy, not in the design exports; needs copy review. The declaration and policy wording are the owner's (O-04); what withdrawal does to lessons is decision D11.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guardianInvDone;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get tcTitle;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Learner’s video'**
  String get tcLearnerVideo;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Connection: good'**
  String get tcQuality;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Lesson time {time}'**
  String tcElapsed(String time);

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'End lesson'**
  String get tcEnd;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'End the lesson and write the report?'**
  String get tcEndConfirm;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Leave now? Your marks and notes will be lost.'**
  String get tcLeaveConfirm;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Lesson plan'**
  String get tcPlan;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Today’s range'**
  String get tcToday;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Previous range'**
  String get tcPrevious;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Next range'**
  String get tcNext;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Choose an ayah, then the kind of mistake'**
  String get tcChooseAyah;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String tcAyah(String number);

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, tajweed{Tajweed} other{Memorization}}'**
  String tcMistake(String kind);

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Mistakes marked'**
  String get tcMarks;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get tcNoMarks;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{surah}, ayah {number}'**
  String tcPlace(String surah, String number);

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tcRemove;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Quick notes'**
  String get tcNotes;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Homework draft'**
  String get tcHomework;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Homework: {text}'**
  String tcHomeworkLine(String text);

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get tcRecord;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get tcStopRecording;

  /// COPY-PENDING (USYD-764): teacher classroom copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'The report was not prepared. Try again.'**
  String get tcNotSaved;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifTitle;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, lessons{Lessons} homework{Homework} messages{Messages} competitions{Competitions} account{Account} other{All}}'**
  String notifFilter(String filter);

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notifEarlier;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAll;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get notifDismiss;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'No notifications here'**
  String get notifEmpty;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get notifMore;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notifNew;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'That did not go through. Try again.'**
  String get notifFailed;

  /// COPY-PENDING (USYD-760): notification centre copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread} other{{shown} unread}}'**
  String notifUnread(int count, String shown);

  /// COPY-PENDING (USYD-760): notification centre group heading.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notifToday;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, lessonReminders{Lesson reminders} homework{Homework} teacherMessages{Teacher messages} reports{Reports} competitions{Competitions} other{Product news}}'**
  String notifTopic(String topic);

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Remind me before the lesson'**
  String get notifLead;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before'**
  String notifLeadMinutes(String minutes);

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notifPush;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifQuiet;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'{city} time'**
  String notifQuietZone(String city);

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get notifQuietFrom;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get notifQuietTo;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Ends the next day'**
  String get notifQuietNextDay;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Choose two different times'**
  String get notifQuietSame;

  /// COPY-PENDING (USYD-760): notification preferences copy, not in the design exports; needs copy review.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notifSettingsLink;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'{permission, select, microphone{Microphone} camera{Camera} other{Notifications}}'**
  String permissionName(String permission);

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'{state, select, granted{Allowed} denied{Not allowed} notAsked{Not asked yet} other{Cannot be checked in this version}}'**
  String permissionState(String state);

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'{permission, select, microphone{So your teacher can hear you.} camera{So your teacher can see you.} other{To remind you of lessons.}}'**
  String permissionWhy(String permission);

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get permissionsOpenSettings;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'Open your device settings to change this.'**
  String get permissionsOpenFailed;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, export{Request my data} other{Request account deletion}}'**
  String privacyAsk(String kind);

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, export{Your data request was received.} other{Your deletion request was received.}}'**
  String privacyReceived(String kind);

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'This sends a request. Nothing changes in your account now.'**
  String get privacyAskBody;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get privacySend;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to make data requests for you.'**
  String get privacyChild;

  /// COPY-PENDING (USYD-760): permissions and privacy copy, not in the design exports. The privacy wording and the request policy are the owner’s.
  ///
  /// In en, this message translates to:
  /// **'The privacy policy will be linked here.'**
  String get privacyPolicySoon;

  /// COPY-PENDING (USYD-760): consent status a minor sees; wording is the owner’s. No reason is shown for a no.
  ///
  /// In en, this message translates to:
  /// **'Guardian consent'**
  String get privacyConsentTitle;

  /// COPY-PENDING (USYD-760): consent status a minor sees; wording is the owner’s. No reason is shown for a no.
  ///
  /// In en, this message translates to:
  /// **'{status, select, pending{Waiting for your guardian to answer.} approved{Your guardian agreed.} declined{Your guardian has not agreed for now.} expired{The request to your guardian expired.} other{No request has been sent to your guardian yet.}}'**
  String privacyConsent(String status);

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get bookLesson;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {credits, plural, =1{1 credit} other{{credits} credits}}'**
  String bookLength(int minutes, int credits);

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No lesson credits left} =1{1 lesson credit left} other{{count} lesson credits left}}'**
  String bookCreditsLeft(int count);

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get bookDay;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bookTime;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Teacher: {time}'**
  String bookTeacherTime(String time);

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'No free times in the coming days.'**
  String get bookNoSlot;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Choose another.'**
  String get bookSlotTaken;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Not enough lesson credits for this lesson.'**
  String get bookNoCredits;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to add lessons.'**
  String get bookAskGuardian;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get bookSeePlans;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get bookReview;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Check your booking'**
  String get bookReviewTitle;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get bookConfirm;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get bookChange;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'We could not book it. Try again.'**
  String get bookFailed;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Your lesson is booked'**
  String get bookDone;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get bookAddCalendar;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{outcome, select, added{Added to your calendar.} denied{Calendar access was not allowed.} unavailable{The calendar cannot be reached from this app yet.} other{We could not add it to your calendar.}}'**
  String bookCalendar(String outcome);

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Go to my schedule'**
  String get bookToSchedule;

  /// COPY-PENDING (USYD-761): booking copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Book a lesson'**
  String get bookTitle;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Search teachers'**
  String get teachersSearch;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'No teacher matches. Try fewer filters.'**
  String get teachersNoMatch;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Next free time: {time}'**
  String teachersNextSlot(String time);

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get teachersTajweed;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Memorization'**
  String get teachersHifz;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ijazah'**
  String get teachersIjazah;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Female teacher'**
  String get teachersFemale;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Male teacher'**
  String get teachersMale;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get teachersArabic;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get teachersEnglish;

  /// COPY-PENDING (USYD-761): teachers search and filter copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Free this week'**
  String get teachersThisWeek;

  /// COPY-PENDING (USYD-761): plan comparison copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Compare plans'**
  String get plansCompare;

  /// COPY-PENDING (USYD-761): plan comparison copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Lessons a month'**
  String get plansLessonsPerMonth;

  /// COPY-PENDING (USYD-761): plan comparison copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Minutes per lesson'**
  String get plansMinutes;

  /// COPY-PENDING (USYD-761): plan comparison copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get plansPrice;

  /// COPY-PENDING (USYD-761): plan comparison copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get plansFaq;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get recoverTitle;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Enter the e-mail or phone number you signed up with.'**
  String get recoverIntro;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'E-mail or phone number'**
  String get recoverContact;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Send the code'**
  String get recoverSend;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'If an account uses {contact}, we sent it a code.'**
  String recoverSent(String contact);

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get recoverResend;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get recoverNewPassword;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Save the password'**
  String get recoverSave;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed. Sign in with the new one.'**
  String get recoverDone;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get recoverToSignIn;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Check the e-mail or phone number.'**
  String get recoverContactInvalid;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'That code is not right.'**
  String get recoverCodeWrong;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'The code expired. Ask for a new one.'**
  String get recoverCodeExpired;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a little and try again.'**
  String get recoverTooMany;

  /// COPY-PENDING (USYD-763): password recovery copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get recoverFailed;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'We reply as soon as we can.'**
  String get supportReplyTime;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get supportFaq;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Search the questions'**
  String get supportSearch;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'No question matches.'**
  String get supportNoMatch;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{category, select, lessons{Lessons} payments{Payments} technical{Technical} account{Account} other{Kids}}'**
  String supportCategory(String category);

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{status, select, open{Open} waitingForYou{Waiting for you} other{Solved}}'**
  String supportStatus(String status);

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get supportContact;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get supportTickets;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'You have no requests yet.'**
  String get supportNoTickets;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Sign in to contact us and follow your requests.'**
  String get supportSignIn;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to contact us for you.'**
  String get supportAskGuardian;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get supportSubject;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get supportMessage;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Write a subject and a message.'**
  String get supportFillBoth;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'It was not sent. Try again.'**
  String get supportNotSent;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get supportReply;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Support team'**
  String get supportTeam;

  /// COPY-PENDING (USYD-763): help and support copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supportYou;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Today’s revision'**
  String get revisionTitle;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ayahs {from} to {to}'**
  String revisionRange(int from, int to);

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, weak{needs strengthening} other{due today}}'**
  String revisionWhy(String reason);

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String revisionMinutes(int minutes);

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Task {current} of {total}'**
  String revisionProgress(int current, int total);

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get revisionHowDidItGo;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{rating, select, strong{Strong} ok{OK} other{Weak}}'**
  String revisionRating(String rating);

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get revisionDone;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Try again.'**
  String get revisionNotSaved;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Today’s revision is done'**
  String get revisionAllDone;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Your memory map updates from this. Your teacher’s checks come first.'**
  String get revisionMapNote;

  /// COPY-PENDING (USYD-762): revision copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'See my memory map'**
  String get revisionToMap;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get compWhoCanJoin;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get compRules;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get compSchedule;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Judging'**
  String get compJudging;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get compRegister;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'You are registered'**
  String get compRegistered;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Registration is closed'**
  String get compClosed;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to register you.'**
  String get compAskGuardian;

  /// COPY-PENDING (USYD-762): competition copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'You were not registered. Try again.'**
  String get compNotRegistered;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'What should be looked at again?'**
  String get appealReasonTitle;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, scoring{The score} technical{A technical problem} rules{How a rule was applied} other{Something else}}'**
  String appealReason(String reason);

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get appealDetails;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Send the request'**
  String get appealSend;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Send this review request?'**
  String get appealConfirm;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason and write the details.'**
  String get appealFill;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'It was not sent. Try again.'**
  String get appealNotSent;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, received{Received} inReview{In review} other{Decided}}'**
  String appealStage(String stage);

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get appealReached;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get appealWaiting;

  /// COPY-PENDING (USYD-762): appeal copy, not in the design exports.
  ///
  /// In en, this message translates to:
  /// **'Ask your guardian to request a review for you.'**
  String get appealAskGuardian;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
