import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('de'),
    Locale('uk'),
  ];

  /// The title of the app
  ///
  /// In en, this message translates to:
  /// **'HvO-Connect'**
  String get title;

  /// The title of the home page
  ///
  /// In en, this message translates to:
  /// **'Protocols'**
  String get navBarItemHome;

  /// The title of the settings page
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navBarItemSettings;

  /// The title of the create page
  ///
  /// In en, this message translates to:
  /// **'Create Protocol'**
  String get navBarItemCreate;

  /// The title of the login page
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// The title of the login button
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// The title of the username field
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginUsername;

  /// The title of the password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// Error message when the login fails
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// Der Titel des Backend Service Page
  ///
  /// In en, this message translates to:
  /// **'HvO-Connect Backend-Service'**
  String get backendServiceTitle;

  /// The customer code (or, for developers, a full http(s) URL) used to determine the backend service
  ///
  /// In en, this message translates to:
  /// **'Customer code'**
  String get backendServiceUrl;

  /// Der Titel des Speichern-Buttons
  ///
  /// In en, this message translates to:
  /// **'Save and Login'**
  String get backendServiceButton;

  /// Beschriftung über den Schnellauswahl-Buttons für zuletzt verwendete Kundenkürzel
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get backendServiceRecentCodes;

  /// Error message when the server returns an error
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get backendServiceError;

  /// Error message when the server url is empty
  ///
  /// In en, this message translates to:
  /// **'Server url is empty'**
  String get backendServiceUrlEmpty;

  /// Error message when the server url is invalid
  ///
  /// In en, this message translates to:
  /// **'Server url is invalid'**
  String get backendServiceUrlInvalid;

  /// Error message when the server url is not reachable
  ///
  /// In en, this message translates to:
  /// **'Server url is not reachable'**
  String get backendServiceUrlNotReachable;

  /// Error message when the logout fails
  ///
  /// In en, this message translates to:
  /// **'Logout failed'**
  String get logoutError;

  /// Error message when the authentication token refresh fails
  ///
  /// In en, this message translates to:
  /// **'Authentication token refreshing error'**
  String get errorRefreshToken;

  /// Logout
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// Profile view of logged in user
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Error message when userinfo isn't available from backend
  ///
  /// In en, this message translates to:
  /// **'Failed to load userinfo, logged in?'**
  String get errorFetchingUserInfo;

  /// Error message when role "Leiter" is needed
  ///
  /// In en, this message translates to:
  /// **'Error while loading page, you have no permission.'**
  String get notEnoughPermissions;

  /// shows verified hint with icon
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedHint;

  /// No description provided for @profileGroupAndRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Group(s)'**
  String get profileGroupAndRoleTitle;

  /// No description provided for @profileEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailTitle;

  /// No description provided for @profileNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameTitle;

  /// shows header Userinfo in profile
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get profileHeaderTitle;

  /// shows header Additional features in profile (only visible for Leiter role)
  ///
  /// In en, this message translates to:
  /// **'Additional features'**
  String get profileAdditionalFunctions;

  /// to create a new protocol template
  ///
  /// In en, this message translates to:
  /// **'Protocol templates'**
  String get profileCreateProtocolTemplateButton;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Protocol templates'**
  String get protocolTemplatePageTitle;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Create protocol template'**
  String get createProtocolTemplatePageTitle;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Existing templates'**
  String get protocolTemplates;

  /// Designations for example Name,...
  ///
  /// In en, this message translates to:
  /// **'Designations'**
  String get protocolTemplateNameAndDescription;

  /// Protocol name
  ///
  /// In en, this message translates to:
  /// **'Protocol name'**
  String get protocolTemplateNameLabel;

  /// Protocol description
  ///
  /// In en, this message translates to:
  /// **'Protocol description'**
  String get protocolTemplateDescriptionLabel;

  /// shoues already created categories (header)
  ///
  /// In en, this message translates to:
  /// **'Created categories'**
  String get protocolTemplateCategories;

  /// Add category button
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategoryButton;

  /// Button to duplicate a category
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get copyCategoryButton;

  /// Confirmation text when duplicating a category
  ///
  /// In en, this message translates to:
  /// **'Do you really want to duplicate this category? A 1:1 copy will be added.'**
  String get copyCategoryConfirmContent;

  /// Success message after duplicating a category
  ///
  /// In en, this message translates to:
  /// **'Category was successfully duplicated.'**
  String get copyCategorySuccess;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// Add template button
  ///
  /// In en, this message translates to:
  /// **'Add template'**
  String get addProtocolTemplateButton;

  /// button (discard)
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardButton;

  /// button (save)
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// Titel (discard)
  ///
  /// In en, this message translates to:
  /// **'Are you sure, you want to discard everything?'**
  String get discardConfirmationTitle;

  /// Content (discard)
  ///
  /// In en, this message translates to:
  /// **'Cannot be undone!'**
  String get discardConfirmationContent;

  /// discard
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Titel (save)
  ///
  /// In en, this message translates to:
  /// **'Save permanently?'**
  String get saveConfirmationTitle;

  /// Content (save)
  ///
  /// In en, this message translates to:
  /// **'You can edit this later.'**
  String get saveConfirmationContent;

  /// save
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get confirm;

  /// Message for successfully safed protocol template
  ///
  /// In en, this message translates to:
  /// **'Protocol template saved.'**
  String get protocolTemplateSavedSuccessfully;

  /// Message for failed protocol template save action
  ///
  /// In en, this message translates to:
  /// **'Protocol template could not be saved. All settings per field made?'**
  String get protocolTemplateSaveError;

  /// Message for sucessfully discarded protocol template action
  ///
  /// In en, this message translates to:
  /// **'Protocol template was discarded.'**
  String get protocolTemplateDiscarded;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get protocolTemplateCategoriesCategoryName;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get protocolTemplateCategoriesCreateCategory;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get protocolTemplateCategoriesAddFieldButton;

  /// Input field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get protocolTemplateFieldWidgetName;

  /// button
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get protocolTemplateFieldWidgetMandatory;

  /// button
  ///
  /// In en, this message translates to:
  /// **'Mandatory deactivatable'**
  String get protocolTemplateFieldWidgetDeactivateMandatory;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'Must be mandatory at first.'**
  String get notAbleToDeactivateMandatory;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'Error. Restrictions may occur when saving locally.'**
  String get databaseInitError;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Delete permanently?'**
  String get deleteTemplateConfirmationTitle;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'CARE, nobody will have access to this template after this action. If you are not authorized to delete this protocol template for all groups, only those groups for which there are sufficient deletion permission will be removed.'**
  String get deleteTemplateConfirmationContent;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get unnamedTemplateTag;

  /// Message
  ///
  /// In en, this message translates to:
  /// **'No templates yet.'**
  String get noTemplatesMessage;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Template deleted.'**
  String get templateDeletedSuccessfully;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Error while deleting template.'**
  String get deleteTemplateError;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Error while loading templates.'**
  String get templatesFetchError;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Error while loading categories, nothing existing yet?'**
  String get templateCategoryLoadError;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Error while loading fields, nothing existing yet?'**
  String get templateFieldLoadError;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Remove category?'**
  String get deleteCategoryTitle;

  /// Content
  ///
  /// In en, this message translates to:
  /// **'Category is getting removed, but can be recreated at any time.'**
  String get deleteCategoryContent;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Remove field?'**
  String get deleteFieldTitle;

  /// Content
  ///
  /// In en, this message translates to:
  /// **'Field is getting removed, but can be recreated at any time.'**
  String get deleteFieldContent;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Category was removed.'**
  String get categoryDeletedSuccessfully;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get templateNewName;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Description...'**
  String get templateNewDescription;

  /// No description provided for @localAuthReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to open HvO-Connect.'**
  String get localAuthReason;

  /// No description provided for @localAuthPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock HvO-Connect'**
  String get localAuthPromptTitle;

  /// No description provided for @localAuthPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity'**
  String get localAuthPromptHint;

  /// No description provided for @localAuthUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking HvO-Connect…'**
  String get localAuthUnlocking;

  /// No description provided for @localAuthNoLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen lock required'**
  String get localAuthNoLockTitle;

  /// No description provided for @localAuthNoLockBody.
  ///
  /// In en, this message translates to:
  /// **'To protect sensitive data, HvO-Connect can only be used on devices with a screen lock. Please set up a PIN, pattern, password or biometrics in your device settings.'**
  String get localAuthNoLockBody;

  /// No description provided for @localAuthCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get localAuthCheckAgain;

  /// No description provided for @localAuthCanceledTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get localAuthCanceledTitle;

  /// No description provided for @localAuthCanceledBody.
  ///
  /// In en, this message translates to:
  /// **'Unlocking was canceled. Please confirm your identity to continue.'**
  String get localAuthCanceledBody;

  /// No description provided for @localAuthUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get localAuthUnlockButton;

  /// No description provided for @localAuthLockedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts'**
  String get localAuthLockedOutTitle;

  /// No description provided for @localAuthLockedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Unlocking is temporarily blocked. Please try again shortly.'**
  String get localAuthLockedOutBody;

  /// No description provided for @localAuthFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlocking not possible'**
  String get localAuthFailedTitle;

  /// No description provided for @localAuthFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The screen lock could not be checked. Please try again.'**
  String get localAuthFailedBody;

  /// No description provided for @localAuthTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get localAuthTryAgain;

  /// Button to navigate to the Backend Service page
  ///
  /// In en, this message translates to:
  /// **'Go to Backend Service'**
  String get goToBackendService;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'Server connection lost, problems may occur.'**
  String get systemOfflineMessage;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'Connection lost...'**
  String get titleSaveToBackendAndLocalDbFailed;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'We will redirect you back to the profile page.'**
  String get contentSaveToBackendAndLocalDbFailed;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get confirmTextSaveToBackendAndLocalDbFailed;

  /// Info
  ///
  /// In en, this message translates to:
  /// **'I want to stay'**
  String get cancleTextSaveToBackendAndLocalDbFailed;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get appTheme;

  /// Button text
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Button text
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystemDefault;

  /// Button text
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get protocolTemplateEditFieldInCategoryHeader;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Choose field type'**
  String get protocolTemplateChooseFieldType;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Basic:'**
  String get protocolTemplateFieldsBasic;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Field specific settings:'**
  String get protocolTemplateFieldsAdvanced;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get protocolTemplateFieldsOption;

  /// Text button
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get protocolTemplateFieldsAddOptions;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get protocolTemplateFieldsOptions;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Adress'**
  String get protocolTemplateFieldsAddress;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get protocolTemplateFieldsStreet;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get protocolTemplateFieldsNumber;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get protocolTemplateFieldsCity;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'ZipCode'**
  String get protocolTemplateFieldsZipCode;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get protocolTemplateFieldsCountry;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Process number'**
  String get protocolTemplateFieldsProcessNumber;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Field limitations'**
  String get protocolTemplateFieldRegexLable;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Own limitation'**
  String get regexCustomLabel;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Only letters'**
  String get regexOnlyLetters;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Only numbers'**
  String get regexOnlyNumbers;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Only letters & numbers'**
  String get regexLettersAndNumbers;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get protocolTemplateFieldsFirstname;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Surname'**
  String get protocolTemplateFieldsLastname;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Born at'**
  String get protocolTemplateFieldsBirthday;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Personal specific data'**
  String get protocolTemplateFieldsPersonalData;

  /// labeltext
  ///
  /// In en, this message translates to:
  /// **'Allow own option'**
  String get protocolTemplateFieldOwnText;

  /// infotext
  ///
  /// In en, this message translates to:
  /// **'This field is used to select employees in the same group. Only one selection can be made.'**
  String get protocolTemplateSingleUserSelectInfoMessage;

  /// infotext
  ///
  /// In en, this message translates to:
  /// **'This field is used to select employees in the same group. Any number of selections can be made.'**
  String get protocolTemplateMultipleUserSelectInfoMessage;

  /// Label for the text field
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textFieldLabel;

  /// Label for the single select field
  ///
  /// In en, this message translates to:
  /// **'Single selection'**
  String get singleSelectFieldLabel;

  /// Label for the multi select field
  ///
  /// In en, this message translates to:
  /// **'Multiple selection'**
  String get multiSelectFieldLabel;

  /// Label for the address field
  ///
  /// In en, this message translates to:
  /// **'Address field'**
  String get addressFieldLabel;

  /// Label for the process number field
  ///
  /// In en, this message translates to:
  /// **'Process number (unique)'**
  String get processNumberFieldLabel;

  /// Label for the personal data field
  ///
  /// In en, this message translates to:
  /// **'Personal data field'**
  String get personalDataFieldLabel;

  /// Label for the single user select field
  ///
  /// In en, this message translates to:
  /// **'Single employee selection'**
  String get singleUserSelectFieldLabel;

  /// Label for the multiple user select field
  ///
  /// In en, this message translates to:
  /// **'Multiple employee selection'**
  String get multipleUserSelectFieldLabel;

  /// Label for the time field
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeFieldLabel;

  /// Label for the date field
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateFieldLabel;

  /// Label for the timestamp
  ///
  /// In en, this message translates to:
  /// **'Timestamp (current)'**
  String get timestampFieldLabel;

  /// Label for the signature
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signatureFieldLabel;

  /// No description provided for @alarmAutofillFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Alarm (Autofill)'**
  String get alarmAutofillFieldLabel;

  /// Label for the measurements
  ///
  /// In en, this message translates to:
  /// **'Measurements (medical)'**
  String get measurementsFieldLabel;

  /// Label for the Checkbox field
  ///
  /// In en, this message translates to:
  /// **'Checkbox'**
  String get checkboxFieldLabel;

  /// Label for the Multiple Checkbox field
  ///
  /// In en, this message translates to:
  /// **'Multiple Checkboxes'**
  String get multipleCheckboxFieldLabel;

  /// Info text for the Multiple Checkbox field
  ///
  /// In en, this message translates to:
  /// **'This field allows checking multiple predefined options.'**
  String get protocolTemplateFieldMultipleCheckboxInfo;

  /// Label for the odometer field (vehicle identifier + start/end mileage)
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get odometerFieldLabel;

  /// Info text for the odometer field
  ///
  /// In en, this message translates to:
  /// **'This field records the mileage of a vehicle. Multiple vehicle identifiers (e.g. call signs) can be added as options in the template. ATTENTION: This field is always a mandatory field.'**
  String get protocolTemplateFieldOdometerInfo;

  /// Label for the vehicle selector in the odometer field
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get odometerVehicleLabel;

  /// Placeholder for the vehicle selector in the odometer field
  ///
  /// In en, this message translates to:
  /// **'Select vehicle'**
  String get odometerVehiclePlaceholder;

  /// Label for the start mileage
  ///
  /// In en, this message translates to:
  /// **'Start mileage'**
  String get odometerStartLabel;

  /// Label for the end mileage
  ///
  /// In en, this message translates to:
  /// **'End mileage'**
  String get odometerEndLabel;

  /// Label for the calculated distance (end - start)
  ///
  /// In en, this message translates to:
  /// **'Distance driven'**
  String get odometerDistance;

  /// Error message when end mileage is less than start mileage
  ///
  /// In en, this message translates to:
  /// **'End mileage must be greater than start mileage.'**
  String get odometerEndBeforeStart;

  /// Label for the Yes/No field
  ///
  /// In en, this message translates to:
  /// **'Yes/No'**
  String get yesNoFieldLabel;

  /// Label for the Text field
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter text.'**
  String get protocolTemplateFieldTextInfo;

  /// Label for the SingleSelect
  ///
  /// In en, this message translates to:
  /// **'This field offers selectable options. Only one option can be selected.'**
  String get protocolTemplateFieldSingleSelectInfo;

  /// Label for the MultipleSelect
  ///
  /// In en, this message translates to:
  /// **'This field offers multiple selectable options. Several options can be selected.'**
  String get protocolTemplateFieldMultipleSelectInfo;

  /// Label for the address
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter address data.'**
  String get protocolTemplateFieldAdressInfo;

  /// Label for the process number
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter process/operation numbers. These are usually unique and are not duplicated.'**
  String get protocolTemplateFieldProcessNumberInfo;

  /// Info text for the time field
  ///
  /// In en, this message translates to:
  /// **'This field is used to record time values. A time can be selected.'**
  String get protocolTemplateFieldTimeInfo;

  /// Info text for the time field
  ///
  /// In en, this message translates to:
  /// **'This field is used to record date values. A date can be selected.'**
  String get protocolTemplateFieldDateInfo;

  /// Label für die aktuelle Zeit
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter the current time. The current time can be selected with one click.'**
  String get protocolTemplateFieldTimestampInfo;

  /// Label für eine Unterschrift
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter a signature.'**
  String get protocolTemplateFieldSignatureInfo;

  /// Label für Messdaten (Medizinisch)
  ///
  /// In en, this message translates to:
  /// **'This field is used to record various measurement data (medical). Several measured values can be selected.'**
  String get protocolTemplateFieldMeasurementsInfo;

  /// Label for YesNo
  ///
  /// In en, this message translates to:
  /// **'This field allows you to select YES or NO. The field name can be used as a question.'**
  String get protocolTemplateFieldYesNoInfo;

  /// Label for Checkbox
  ///
  /// In en, this message translates to:
  /// **'This field is used to enter information or, for example, to accept certain conditions using a checkbox []. Please write the question/info in the name field.'**
  String get protocolTemplateFieldCheckboxInfo;

  /// No description provided for @protocolTemplateFieldMeasurementFieldsLabel.
  ///
  /// In en, this message translates to:
  /// **'Select measurement fields'**
  String get protocolTemplateFieldMeasurementFieldsLabel;

  /// No description provided for @measurementFieldHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get measurementFieldHeartRate;

  /// No description provided for @measurementFieldPulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get measurementFieldPulse;

  /// No description provided for @measurementFieldSpo2.
  ///
  /// In en, this message translates to:
  /// **'Oxygen Saturation (SPO2)'**
  String get measurementFieldSpo2;

  /// No description provided for @measurementFieldTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get measurementFieldTemperature;

  /// No description provided for @measurementFieldNIBP.
  ///
  /// In en, this message translates to:
  /// **'Non-invasive Blood Pressure (NIBP)'**
  String get measurementFieldNIBP;

  /// No description provided for @measurementFieldIBP.
  ///
  /// In en, this message translates to:
  /// **'Invasive Blood Pressure (IBP)'**
  String get measurementFieldIBP;

  /// No description provided for @measurementFieldSPCO.
  ///
  /// In en, this message translates to:
  /// **'Carbon Monoxide (SPCO)'**
  String get measurementFieldSPCO;

  /// No description provided for @measurementFieldETCO2.
  ///
  /// In en, this message translates to:
  /// **'End-Tidal CO2 (etCO2)'**
  String get measurementFieldETCO2;

  /// No description provided for @measurementFieldBZ.
  ///
  /// In en, this message translates to:
  /// **'Blood Sugar (BZ)'**
  String get measurementFieldBZ;

  /// No description provided for @measurementFieldAF.
  ///
  /// In en, this message translates to:
  /// **'Respiratory Rate (AF)'**
  String get measurementFieldAF;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'All templates'**
  String get fillTemplateOverviewTitle;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Choose template'**
  String get fillTemplateOverviewHeader;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Individual term'**
  String get protocolTemplateIndividualNameField;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'CARE! Individual terms must be adjusted! If this is not done, a predefined value is selected for this.'**
  String get protocolTemplateFieldExtraInfo;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Mandatory fields remaining'**
  String get mandatoryFieldsLabel;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Protocol sent.'**
  String get protocolSuccessfullySaved;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Sending protocol failed. Missing mandatory fields (try to deactivate) or all fields are empty.'**
  String get protocolSaveFailed;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Failed, not all mandatory fields are filled, only temporary saved!'**
  String get protocolSaveFailedDueToNotFilledMandatoryFields;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProtocol;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'Error loading protocols, offline?'**
  String get protocolLoadError;

  /// Notification
  ///
  /// In en, this message translates to:
  /// **'There are no protocols yet.'**
  String get noProtocolsAvailable;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Protocols'**
  String get protocolListHeader;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// Message
  ///
  /// In en, this message translates to:
  /// **'There are no categories existing in this protocol.'**
  String get noCategoriesMessage;

  /// Title
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesOverviewHeader;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get fillableFieldsHeader;

  /// Header
  ///
  /// In en, this message translates to:
  /// **'There are no fields existing in this category...this cannot be corrent.'**
  String get noFieldsMessage;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Mandatory field'**
  String get mandatoryFieldIconTooltip;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Activate mandatory field again.'**
  String get activateMandatory;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Deactivate mandatory field.'**
  String get deactivateMandatory;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesOption;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noOption;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'No timestamp selected'**
  String get protocolFillableFieldTimestampPlaceholder;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Capture time'**
  String get protocolFillableFieldTimestampSetButton;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'No time selected'**
  String get protocolFillableFieldTimeNoSelection;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get protocolFillableFieldTimeSetButton;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Make a selection'**
  String get protocolFillableFieldSingleSelectPlaceholder;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get protocolFillableFieldSingleSelectCustom;

  /// Placeholder
  ///
  /// In en, this message translates to:
  /// **'Own option'**
  String get protocolFillableFieldSingleSelectCustomInput;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add own option'**
  String get protocolFillableFieldMultiSelectAddCustom;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get protocolFillableFieldSingleSelectClearSelection;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Fill here'**
  String get protocolFillableFieldInput;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No date selected'**
  String get protocolFillableFieldDatePlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get protocolFillableFieldDateSetButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'not selected yet'**
  String get protocolFillableFieldBirthdatePlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Set now'**
  String get protocolFillableFieldSetButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'not selected yet'**
  String get protocolFillableFieldCountryPlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Wrong format or impossible value!'**
  String get protocolRegexNotMatchedError;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'User selection'**
  String get protocolFillableFieldSingleUserDialogTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'An error has occurred or there are no users in the same group.'**
  String get protocolFillableFieldNoUsersAvailableOrError;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Select employees'**
  String get protocolFillableEmployeeSetButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Bisher kein Mitarbeiter gewählt'**
  String get protocolFillableFieldPlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Auswahl entfernen'**
  String get protocolFillableFieldClearSelection;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get mandatory;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Mandatory deactivatable'**
  String get ableToDeactivateMandatory;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousCategory;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextCategory;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Save as draft?'**
  String get protocolNotAllMandatoryFilledTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The protocol is saved as a draft and can be edited again later.'**
  String get protocolNotAllMandatoryFilledContent;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Really submit protocol?'**
  String get protocolMultipleAidServicesTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'This protocol includes multiple aid services. Save it as a draft instead to add further patients later?'**
  String get protocolMultipleAidServicesContent;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Save and submit'**
  String get protocolMultipleAidServicesSendButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get isDraft;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Metadata could not be received correctly. Please contact you admin or provider!'**
  String get metadataLoadingInWebError;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Set protocol name'**
  String get defineProtocolNameTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'These fields can be used to determine the addition to the protocol name that will be used for a protocol (in the filled state). Only mandatory fields can be selected and it is limited to a maximum of 3! If nothing is selected, only the protocol name will be shown. The order can be changed! One example would be to select a type of process number (always the filled content of a field is shown later), which is then always appended to the protocol name.'**
  String get defineProtocolNameInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Set protocol name'**
  String get defineProtocolNameButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Evaluate protocols'**
  String get profileEvaluateProtocolTemplateButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveProtocol;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineProtocol;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get enterComment;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Notes/instructions for the user...'**
  String get commentInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get notApproved;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Mandatory field has been deactivated.'**
  String get mandatoryFieldDeactivatedTooltip;

  /// Text
  ///
  /// In en, this message translates to:
  /// **' '**
  String get noValuePlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentToEvaluate;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Number of fields'**
  String get fieldCount;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Connected server'**
  String get profileBackendUrl;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get backToOverview;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Delete protocol?'**
  String get protocolDeletionTitleQuestion;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The protocol cannot be evaluated either.'**
  String get protocolDeletionContentQuestion;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveAsDraft;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No server connection, protocol stored locally.'**
  String get protocolSavedOffline;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Attention, no server connection!'**
  String get offlineNoticeTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Protocols are now saved locally, you can continue as normal. You can find your local protocols under Home -> Fill Protocols -> Local Protocols'**
  String get offlineNoticeMessage;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get okOption;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Local Protocols'**
  String get localProtocolsPage;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Synchronize protocol with server?'**
  String get offlineProtocolSyncTitleQuestion;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'If not all mandatory fields are filled in, the protocol is sent as a draft.'**
  String get offlineProtocolSyncContentQuestion;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Download protocol'**
  String get downloadProtocol;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get downloadProtocolName;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Inheritance settings'**
  String get groupHierarchySettingsButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Back to category overview'**
  String get backToCategoryOverview;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Disable/enable evaluation'**
  String get protocolTemplateApprovalProcessLabel;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The language setting here refers exclusively to the language on the PDF at the end. Field names and entries are NOT translated.'**
  String get templateSettingsLanguageInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The approval setting refers to whether a protocol must go through an approval process (acceptance/rejection of a leading position) or is directly considered approved.'**
  String get templateSettingsApprovalProcessInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get watchComment;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Configure permissions'**
  String get profileConfigureGroupsAndRolesButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Group could not be created'**
  String get errorPushingNewGroup;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get configureGroupsAndRolesPostNewGroupPlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get configureGroupsAndRolesPostNewGroupButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get configureGroupsAndRolesGroupHeader;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get configureGroupsAndRolesUserHeader;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Group could not be loaded.'**
  String get configureGroupsAndRolesErrorLoadingGroup;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No Groups available.'**
  String get configureGroupsAndRolesErrorNoGroups;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get configureGroupsAndRolesAddMember;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Remove user'**
  String get configureGroupsAndRolesRemoveMember;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get configureGroupsAndRolesAddRole;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Edit permissions'**
  String get configureGroupsAndRolesEditRoles;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Member specific actions'**
  String get configureGroupsAndRolesUserHeaderSpecific;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Permission specific actions'**
  String get configureGroupsAndRolesGroupHeaderSpecific;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Permission could not be changed.'**
  String get errorPushingNewPermissionToGroup;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get configureGroupsAndRolesFirstColumn;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get configureGroupsAndRolesSecondColumn;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get configureGroupsAndRolesThirdColumn;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get configureGroupsAndRolesRemove;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get configureGroupsAndRolesAdd;

  /// No description provided for @permissionReadProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows reading protocols'**
  String get permissionReadProtocolsDescription;

  /// No description provided for @permissionWriteProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows editing and creating new protocols'**
  String get permissionWriteProtocolsDescription;

  /// No description provided for @permissionFullAccessProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Grants full access to protocols (read and write)'**
  String get permissionFullAccessProtocolsDescription;

  /// No description provided for @permissionReadGroupProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows reading protocols of group members'**
  String get permissionReadGroupProtocolsDescription;

  /// No description provided for @permissionWriteGroupProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows editing protocols of group members'**
  String get permissionWriteGroupProtocolsDescription;

  /// No description provided for @permissionFullAccessGroupProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Grants full access to group protocols (read and write)'**
  String get permissionFullAccessGroupProtocolsDescription;

  /// No description provided for @permissionReadChildGroupProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows reading protocols from all subgroups'**
  String get permissionReadChildGroupProtocolsDescription;

  /// No description provided for @permissionManageProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows access to the approval system'**
  String get permissionManageProtocolsDescription;

  /// No description provided for @permissionManageChildGroupProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows access to the approval system for subgroups'**
  String get permissionManageChildGroupProtocolsDescription;

  /// No description provided for @permissionWriteTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows editing and creating protocol templates'**
  String get permissionWriteTemplatesDescription;

  /// No description provided for @permissionReadTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows reading of protocol templates (required for each user!)'**
  String get permissionReadTemplatesDescription;

  /// No description provided for @permissionFullAccessTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Grants full access to templates (read and write)'**
  String get permissionFullAccessTemplatesDescription;

  /// No description provided for @permissionManageTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows deleting templates'**
  String get permissionManageTemplatesDescription;

  /// No description provided for @permissionDeleteRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows roles in a group to be deleted'**
  String get permissionDeleteRoleDescription;

  /// No description provided for @permissionCreateRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows creating roles and assign permissions'**
  String get permissionCreateRoleDescription;

  /// No description provided for @permissionManageGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows general adjustments to be made to the group, e.g., adding/removing members'**
  String get permissionManageGroupDescription;

  /// No description provided for @permissionDeleteGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows groups to be archived'**
  String get permissionDeleteGroupDescription;

  /// No description provided for @permissionCreateGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows creating new groups'**
  String get permissionCreateGroupDescription;

  /// No description provided for @permissionReadStatisticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows statistics to be viewed'**
  String get permissionReadStatisticsDescription;

  /// No description provided for @permissionReadChildGroupStatisticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows viewing statistics of all subgroups (in addition to read_statistics)'**
  String get permissionReadChildGroupStatisticsDescription;

  /// No description provided for @permissionManageVehiclesDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows creating, editing and archiving vehicles of a group.'**
  String get permissionManageVehiclesDescription;

  /// No description provided for @permissionDownloadOwnProtocolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows downloading own protocols'**
  String get permissionDownloadOwnProtocolsDescription;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No permissions found, there may be none.'**
  String get errorFetchingPermissionsForGroup;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'No users found, internet connected?'**
  String get errorFetchingUserSearch;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get configureGroupsAndRolesEditUser;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'To add a user to this group, they must first be selected using the search field. The roles available to this group can then be selected. ATTENTION: This user will then have exactly the permissions assigned to the role.'**
  String get memberInfoForGroupEditor;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The roles that will be available to a group later can be created here. Permissions can be added to each role. ATTENTION: The users in the group do not automatically receive every role that is added to the group.'**
  String get permissionInfoForGroupEditor;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Search new user (id, Name)'**
  String get searchUserForGroup;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Adjust permissions'**
  String get configureGroupsAndRolesAvailableRoles;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Choosen user'**
  String get selectedUserFromSystem;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Change user'**
  String get changeSelectedUserFromSystem;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get configureGroupsAndRolesPostNewRolePlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get configureGroupsAndRolesPostNewRoleButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get configureGroupsAndRolesRemoveSpecificRole;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get configureGroupsAndRolesAddSpecificRole;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'System-wide roles'**
  String get applicationRolesTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'PLEASE NOTE! System-wide roles overwrite group roles and their permissions, which means that if a user is assigned to a system-wide role with permission X, he has this permission for ALL existing groups. We therefore recommend creating an ADMIN role at the beginning and removing all permissions from the Default_ApplicationRole (a newly created user is automatically in this default role).'**
  String get applicationRolesInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Unfortunately, this did not work. Not allowed without an active server connection!'**
  String get errorLoggingOut;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Connected.'**
  String get systemBackOnlineMessage;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Offline access expires in '**
  String get offlineAccessExpiresIn;

  /// Text
  ///
  /// In en, this message translates to:
  /// **' days.'**
  String get offlineAccessExpiresInSuffix;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The groups selected here can also edit the protocol template and will be set as owners!'**
  String get protocolTemplateSettingsGroups;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Please check the settings before saving.'**
  String get templateSettingsReminder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Error processing the image.'**
  String get measurementsMlPipelineError;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Fill automatically'**
  String get measurementsMlPipeline;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'...'**
  String get measurementsMlPipelineLoading;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Choose from galerie'**
  String get pickFromGallery;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get takePhoto;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Please note that this function is currently only possible with our own block.\n\nTo achieve better results, the picture should be taken as straight as possible and with good exposure.'**
  String get measurementsMlPipelineInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Several values recognized, which one should be adopted?'**
  String get pickVitalString;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Adopt'**
  String get pickString;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Force logout?'**
  String get forcedLogoutTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'This action cannot be revoked. ALL local data will be irretrievably deleted! Only do this if there is no other option.'**
  String get forcedLogoutContent;

  /// Shown after the hidden manual reset on the login page
  ///
  /// In en, this message translates to:
  /// **'Local data deleted. You can log in again now.'**
  String get localDataCleared;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Login in progress...'**
  String get loginWaitTitle;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Make selection'**
  String get protocolFillableMultiSelectButton;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Nothing selected yet'**
  String get protocolFillableMultiSelectPlaceholder;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navBarItemStats;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Please note!'**
  String get dialogTitleAbortProtocol;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'All unsaved entries are going to be lost. Do you still want to head back?'**
  String get dialogTextAbortProtocol;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Choose protocol'**
  String get selectTemplate;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'To display statistics for a specific protocol, please select.'**
  String get protocolTemplateStatsInfo;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Choose group'**
  String get protocolGroupSelector;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'The protocol is going to be configured for the selected group.'**
  String get selectGroupExplanation;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get selectStartDate;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Select end date'**
  String get selectEndDate;

  /// Text
  ///
  /// In en, this message translates to:
  /// **'Basic statistics'**
  String get statsBasic;

  /// Basic statistics - total filled
  ///
  /// In en, this message translates to:
  /// **'Number of filled protocols'**
  String get statsBasicSum;

  /// Basic statistics - average per day
  ///
  /// In en, this message translates to:
  /// **'Average per day'**
  String get statsBasicAvg;

  /// Basic statistics - best weekdays
  ///
  /// In en, this message translates to:
  /// **'Most frequent weekdays'**
  String get statsBasicBestWeekday;

  /// Basic statistics - all weekdays
  ///
  /// In en, this message translates to:
  /// **'All weekdays'**
  String get statsBasicAllWeekdays;

  /// Basic statistics - hourly weekday average
  ///
  /// In en, this message translates to:
  /// **'Average per hour by weekday'**
  String get statsBasicAvgWeekdayHour;

  /// Unit hour
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get statsBasicHour;

  /// Weekday Monday
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// Weekday Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// Weekday Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// Weekday Thursday
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// Weekday Friday
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// Weekday Saturday
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// Weekday Sunday
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @mondayShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mondayShort;

  /// No description provided for @tuesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tuesdayShort;

  /// No description provided for @wednesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wednesdayShort;

  /// No description provided for @thursdayShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thursdayShort;

  /// No description provided for @fridayShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fridayShort;

  /// No description provided for @saturdayShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get saturdayShort;

  /// No description provided for @sundayShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sundayShort;

  ///
  ///
  /// In en, this message translates to:
  /// **'Load statistics'**
  String get statsExecute;

  ///
  ///
  /// In en, this message translates to:
  /// **'Deletion failed'**
  String get protocolDeletionFailed;

  /// No description provided for @protocolSubgroupInfoShort.
  ///
  /// In en, this message translates to:
  /// **'Subgroup-Protocol'**
  String get protocolSubgroupInfoShort;

  /// No description provided for @dashboardTab.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTab;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Up-to-date overview of all groups whose statistics you can see.'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardInfo.
  ///
  /// In en, this message translates to:
  /// **'Shows, for today, the last week or the last month, the number of filled protocols compared to the previous period, the groups with the most protocols and the most frequently filled templates. You also see how many protocols are waiting for your approval.'**
  String get dashboardInfo;

  /// No description provided for @dashboardRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardRangeToday;

  /// No description provided for @dashboardRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get dashboardRangeWeek;

  /// No description provided for @dashboardRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get dashboardRangeMonth;

  /// No description provided for @dashboardProtocolCount.
  ///
  /// In en, this message translates to:
  /// **'Filled protocols'**
  String get dashboardProtocolCount;

  /// Change of the protocol count against yesterday until the same time of day
  ///
  /// In en, this message translates to:
  /// **'{delta} compared to yesterday until the same time'**
  String dashboardCompareToday(String delta);

  /// Change of the protocol count against the period of the same length right before
  ///
  /// In en, this message translates to:
  /// **'{delta} compared to the previous period'**
  String dashboardComparePrevious(String delta);

  /// No description provided for @dashboardOpenApprovals.
  ///
  /// In en, this message translates to:
  /// **'Open approvals'**
  String get dashboardOpenApprovals;

  /// No description provided for @dashboardOpenApprovalsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to evaluate'**
  String get dashboardOpenApprovalsHint;

  /// No description provided for @dashboardTopGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups with the most protocols'**
  String get dashboardTopGroups;

  /// No description provided for @dashboardTopTemplates.
  ///
  /// In en, this message translates to:
  /// **'Most filled templates'**
  String get dashboardTopTemplates;

  /// Groups beyond the top five on the dashboard
  ///
  /// In en, this message translates to:
  /// **'+ {count} more groups ({protocols} protocols)'**
  String dashboardMoreGroups(int count, int protocols);

  /// Templates beyond the top five on the dashboard
  ///
  /// In en, this message translates to:
  /// **'+ {count} more templates ({protocols} protocols)'**
  String dashboardMoreTemplates(int count, int protocols);

  /// No description provided for @dashboardEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No protocols have been filled today yet.'**
  String get dashboardEmptyToday;

  /// No description provided for @dashboardEmptyRange.
  ///
  /// In en, this message translates to:
  /// **'No protocols were filled in this period.'**
  String get dashboardEmptyRange;

  /// No description provided for @dashboardLoadError.
  ///
  /// In en, this message translates to:
  /// **'The dashboard could not be loaded.'**
  String get dashboardLoadError;

  /// Filling subgroup of a protocol, shown instead of the generic subgroup hint when its name is known
  ///
  /// In en, this message translates to:
  /// **'Subgroup: {groupName}'**
  String protocolSubgroupInfoNamed(String groupName);

  ///
  ///
  /// In en, this message translates to:
  /// **'This protocol belongs to a subgroup'**
  String get protocolSubgroupInfo;

  ///
  ///
  /// In en, this message translates to:
  /// **'Protocol could not be saved, all fields filled? Do you have sufficient group permissions? Note that a protocol can be copied for your own group.'**
  String get settingsSaveError;

  ///
  ///
  /// In en, this message translates to:
  /// **'Copy protocol template'**
  String get copyTemplateToMyGroups;

  ///
  ///
  /// In en, this message translates to:
  /// **'Protocol template could not be copied, please contact the responsible admin.'**
  String get errorcopyingGroup;

  ///
  ///
  /// In en, this message translates to:
  /// **'The protocol template is copied to those groups in which sufficient editing authorizations are available.'**
  String get copyTemplateConfirmationContent;

  ///
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTemplateButton;

  ///
  ///
  /// In en, this message translates to:
  /// **'The protocol template will be downloaded and can later be imported as a new template.'**
  String get exportTemplateConfirmationContent;

  ///
  ///
  /// In en, this message translates to:
  /// **'Protocol template could not be exported.'**
  String get errorExportingTemplate;

  ///
  ///
  /// In en, this message translates to:
  /// **'Protocol template exported.'**
  String get successExportingTemplate;

  ///
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importTemplateButton;

  ///
  ///
  /// In en, this message translates to:
  /// **'Protocol template could not be imported.'**
  String get errorImportingTemplate;

  /// Protocol from the backend: the template in the protocol's version could not be loaded
  ///
  /// In en, this message translates to:
  /// **'The template in this protocol\'s version could not be loaded. Please check your internet connection and open the protocol again.'**
  String get templateVersionUnavailableError;

  /// Protocol page: template could not be loaded, but the user may download the protocol as PDF
  ///
  /// In en, this message translates to:
  /// **'The template of this protocol is not available, so it can\'t be displayed here. The protocol can be downloaded as a PDF.'**
  String get templateUnavailablePdfHint;

  ///
  ///
  /// In en, this message translates to:
  /// **'There is no longer a protocol template available for this protocol.'**
  String get oldTemplateError;

  ///
  ///
  /// In en, this message translates to:
  /// **'No statistics could be loaded for this protocol, possibly no completed protocols available.'**
  String get statisticsFetchError;

  /// Title for field statistics section
  ///
  /// In en, this message translates to:
  /// **'Field Analysis'**
  String get statsFieldAnalysis;

  /// Button to select a field for analysis
  ///
  /// In en, this message translates to:
  /// **'Select Field'**
  String get statsSelectField;

  /// Short tag in the field selection for fields that exist in the current template version
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get statsFieldActiveTag;

  /// Short tag in the field selection for fields from older, no longer active template versions
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get statsFieldHistoricalTag;

  /// Option in the value picker of the value search to search for free text instead of a fixed option
  ///
  /// In en, this message translates to:
  /// **'Custom text (not in the list)'**
  String get statsFieldOwnTextOption;

  /// Header for field values
  ///
  /// In en, this message translates to:
  /// **'Field Values'**
  String get statsFieldValues;

  /// Number of unique values
  ///
  /// In en, this message translates to:
  /// **'Unique Values'**
  String get statsUniqueValues;

  /// Number of protocols that have this field
  ///
  /// In en, this message translates to:
  /// **'Protocols with this field'**
  String get statsProtocolsWithField;

  /// Distribution of field values
  ///
  /// In en, this message translates to:
  /// **'Value Distribution'**
  String get statsValueDistribution;

  /// Distribution by months
  ///
  /// In en, this message translates to:
  /// **'Monthly Distribution'**
  String get statsMonthlyDistribution;

  /// Distribution by weeks
  ///
  /// In en, this message translates to:
  /// **'Weekly Distribution'**
  String get statsWeeklyDistribution;

  ///
  ///
  /// In en, this message translates to:
  /// **'Compare Time Periods'**
  String get statsCompareTimePeriods;

  /// No description provided for @statsFindFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Find protocols with field value'**
  String get statsFindFieldValue;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get optional;

  /// First comparison period
  ///
  /// In en, this message translates to:
  /// **'Period 1'**
  String get statsPeriod1;

  /// Second comparison period
  ///
  /// In en, this message translates to:
  /// **'Period 2'**
  String get statsPeriod2;

  /// Comparison of time periods
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get statsComparison;

  /// Difference in count
  ///
  /// In en, this message translates to:
  /// **'Count Difference'**
  String get statsCountDifference;

  /// Percentage change
  ///
  /// In en, this message translates to:
  /// **'Percentage Change'**
  String get statsPercentageChange;

  /// Chart for weekdays
  ///
  /// In en, this message translates to:
  /// **'Weekday Chart'**
  String get statsChartWeekday;

  /// Chart for hours
  ///
  /// In en, this message translates to:
  /// **'Hourly Chart'**
  String get statsChartHourly;

  /// No statistics data available
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get statsNoData;

  /// Button to show protocols
  ///
  /// In en, this message translates to:
  /// **'Show Protocols'**
  String get statsShowProtocols;

  /// Empty field value
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get statsEmptyValue;

  /// Button to load more data
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get statsLoadMore;

  /// Number of protocols
  ///
  /// In en, this message translates to:
  /// **'Protocols'**
  String get statsProtocolCount;

  /// Average value
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// Total value
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsTotal;

  /// Upward trend
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get statsTrendUp;

  /// Downward trend
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get statsTrendDown;

  /// Stable trend
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get statsTrendStable;

  ///
  ///
  /// In en, this message translates to:
  /// **'Delete role?'**
  String get deleteRoleFromGroupTitle;

  ///
  ///
  /// In en, this message translates to:
  /// **'The role will be permanently deleted. All members will be removed.'**
  String get deleteRoleFromGroupContent;

  /// No description provided for @deleteRoleFromGroupError.
  ///
  /// In en, this message translates to:
  /// **'The role could not be deleted.'**
  String get deleteRoleFromGroupError;

  ///
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get backendServiceInfoTitle;

  ///
  ///
  /// In en, this message translates to:
  /// **'You need a valid license to use the app. Then enter your customer code in the field below (e.g., musterverein) or the full server address (e.g., {serverExample}). Don\'t have a license or customer code? For more information, click on the link to the manufacturer\'s website below.'**
  String backendServiceInfoBody(String serverExample);

  ///
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get manufacturerWebsite;

  ///
  ///
  /// In en, this message translates to:
  /// **'Hierarchy'**
  String get groupsHirarchieButton;

  ///
  ///
  /// In en, this message translates to:
  /// **'New sub-group in '**
  String get addChildGroupFirst;

  /// No description provided for @hierarchyTemplatesViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Visible protocol templates'**
  String get hierarchyTemplatesViewTitle;

  /// No description provided for @hierarchyTemplatesViewContent.
  ///
  /// In en, this message translates to:
  /// **'The added protocol templates are inherited by the subgroup and can be filled.'**
  String get hierarchyTemplatesViewContent;

  /// No description provided for @hierarchyTemplatesEvaluateTitle.
  ///
  /// In en, this message translates to:
  /// **'Evaluable protocol templates'**
  String get hierarchyTemplatesEvaluateTitle;

  /// No description provided for @hierarchyTemplatesEvaluateContent.
  ///
  /// In en, this message translates to:
  /// **'Der Untergruppe ist es möglich ausgefüllte Protokolle dieser hinzugefügten Protokollvorlagen zu bewerten (nur im Kontext dieser und allen folgenden Untergruppen).'**
  String get hierarchyTemplatesEvaluateContent;

  /// No description provided for @groupIsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get groupIsArchived;

  /// No description provided for @hideArchivedGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide archived groups'**
  String get hideArchivedGroupsLabel;

  /// No description provided for @hideHierarchyGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide groups only visible via hierarchy'**
  String get hideHierarchyGroupsLabel;

  /// No description provided for @hierarchyTemplateVisibleText.
  ///
  /// In en, this message translates to:
  /// **'Shared template'**
  String get hierarchyTemplateVisibleText;

  /// Tooltip for the button that applies a template grant/removal to the whole subgroup hierarchy
  ///
  /// In en, this message translates to:
  /// **'Apply to entire branch'**
  String get hierarchyTemplatesApplyToBranchTooltip;

  /// Title of the confirmation when removing a template for a group including all subgroups
  ///
  /// In en, this message translates to:
  /// **'Remove template from entire branch?'**
  String get hierarchyTemplatesRemoveBranchConfirmTitle;

  /// Content of the confirmation when removing a template for a group including all subgroups
  ///
  /// In en, this message translates to:
  /// **'This will also remove the template from {count} subgroups. Continue?'**
  String hierarchyTemplatesRemoveBranchConfirmContent(int count);

  /// Tooltip for the button that grants a template to the current group
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get hierarchyTemplateAddButton;

  /// Tooltip for the button that revokes a template from the current group
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get hierarchyTemplateRemoveButton;

  /// Hint shown when a section (view/evaluate) has no templates
  ///
  /// In en, this message translates to:
  /// **'No templates available'**
  String get hierarchyTemplatesNoneAvailable;

  /// No description provided for @archiveGroupError.
  ///
  /// In en, this message translates to:
  /// **'A group that has subgroups cannot be removed!'**
  String get archiveGroupError;

  /// No description provided for @archiveGroupConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove group?'**
  String get archiveGroupConfirmationTitle;

  /// No description provided for @archiveGroupConfirmationContent.
  ///
  /// In en, this message translates to:
  /// **'The group will remain visible as archived to authorized users but can no longer be used.{contact, select, none{} other{ If you encounter any issues, please fill out the web form at {contact}.}}'**
  String archiveGroupConfirmationContent(String contact);

  /// No description provided for @appUpdateNeeded.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get appUpdateNeeded;

  /// No description provided for @appUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'Please update the app to continue.'**
  String get appUpdateMessage;

  /// No description provided for @appUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get appUpdateButton;

  /// No description provided for @earlyAccessUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get earlyAccessUpdateTitle;

  /// No description provided for @earlyAccessUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'Your organisation takes part in the HvO-Connect early access program and gets new features before everyone else. A new version is ready for you, please download it here.'**
  String get earlyAccessUpdateMessage;

  /// No description provided for @earlyAccessUpdateHintIos.
  ///
  /// In en, this message translates to:
  /// **'This requires the TestFlight app.'**
  String get earlyAccessUpdateHintIos;

  /// No description provided for @earlyAccessUpdateHintAndroid.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with the Google account you also use in the Play Store.'**
  String get earlyAccessUpdateHintAndroid;

  /// No description provided for @earlyAccessUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Download new version'**
  String get earlyAccessUpdateButton;

  /// No description provided for @earlyAccessShowGuide.
  ///
  /// In en, this message translates to:
  /// **'Show guide'**
  String get earlyAccessShowGuide;

  /// No description provided for @earlyAccessBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Early Access'**
  String get earlyAccessBadgeLabel;

  /// No description provided for @earlyAccessSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Early access program'**
  String get earlyAccessSheetTitle;

  /// No description provided for @earlyAccessSheetMessage.
  ///
  /// In en, this message translates to:
  /// **'Your organisation tests new versions of HvO-Connect before they are officially released, so you get new features earlier. Occasionally something may not work perfectly yet. Your feedback helps us a lot.'**
  String get earlyAccessSheetMessage;

  /// No description provided for @earlyAccessGuideButton.
  ///
  /// In en, this message translates to:
  /// **'Guide for your device'**
  String get earlyAccessGuideButton;

  /// No description provided for @earlyAccessMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'More about the program'**
  String get earlyAccessMoreInfo;

  /// No description provided for @earlyAccessDownloadLatest.
  ///
  /// In en, this message translates to:
  /// **'Download latest version'**
  String get earlyAccessDownloadLatest;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @urlCopiedNotification.
  ///
  /// In en, this message translates to:
  /// **'URL copied to clipboard'**
  String get urlCopiedNotification;

  /// No description provided for @urlCopiedNotificationFailed.
  ///
  /// In en, this message translates to:
  /// **'URL could not be copied'**
  String get urlCopiedNotificationFailed;

  /// No description provided for @existingGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Define existing group as a subgroup'**
  String get existingGroupsTitle;

  /// No description provided for @noExistingGroupsFailureInfo.
  ///
  /// In en, this message translates to:
  /// **'No groups exist yet. Please create a new group first.'**
  String get noExistingGroupsFailureInfo;

  /// No description provided for @successAddingExistingGroupToAnother.
  ///
  /// In en, this message translates to:
  /// **'Group successfully added as a subgroup.'**
  String get successAddingExistingGroupToAnother;

  /// No description provided for @errorAddingExistingGroupToAnother.
  ///
  /// In en, this message translates to:
  /// **'Could not add group as a subgroup. This group might already have a parent group.'**
  String get errorAddingExistingGroupToAnother;

  /// No description provided for @addExistingChildGroupToAnotherButton.
  ///
  /// In en, this message translates to:
  /// **'Define selected group as a subgroup'**
  String get addExistingChildGroupToAnotherButton;

  /// No description provided for @saveNewGroupButton.
  ///
  /// In en, this message translates to:
  /// **'Create new group'**
  String get saveNewGroupButton;

  /// No description provided for @statisticsInfoDialog.
  ///
  /// In en, this message translates to:
  /// **'The statistics shown here are based on the filled protocols for the selected template. Only protocols in groups you have access to are displayed. If you have the read_child_group_statistics permission, protocols from subgroups are included as well. However, you can prevent this by selecting the optional checkbox.'**
  String get statisticsInfoDialog;

  /// No description provided for @selectStartDateShort.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get selectStartDateShort;

  /// No description provided for @selectEndDateShort.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get selectEndDateShort;

  /// No description provided for @selectStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get selectStatus;

  /// No description provided for @selectGroupFilter.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get selectGroupFilter;

  /// No description provided for @selectProtocolFilter.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get selectProtocolFilter;

  /// No description provided for @filterButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterButtonLabel;

  /// No description provided for @filterSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter protocols'**
  String get filterSheetTitle;

  /// No description provided for @resetFiltersButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFiltersButtonLabel;

  /// No description provided for @applyFiltersButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFiltersButtonLabel;

  /// No description provided for @onlyShowOwnGroups.
  ///
  /// In en, this message translates to:
  /// **'Only show protocols from own groups'**
  String get onlyShowOwnGroups;

  /// No description provided for @errorShowingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification settings could not be loaded.'**
  String get errorShowingNotifications;

  /// No description provided for @noAccountEmailFound.
  ///
  /// In en, this message translates to:
  /// **'No email address found for this account.'**
  String get noAccountEmailFound;

  /// No description provided for @errorSavingNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings could not be saved.'**
  String get errorSavingNotificationSettings;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTitle;

  /// No description provided for @notifyIfDeclinedText.
  ///
  /// In en, this message translates to:
  /// **'Notify me if one of my protocols was declined'**
  String get notifyIfDeclinedText;

  /// No description provided for @notifyIfApprovedText.
  ///
  /// In en, this message translates to:
  /// **'Notify me if one of my protocols was approved'**
  String get notifyIfApprovedText;

  /// No description provided for @notifyIfTooLongDraftText.
  ///
  /// In en, this message translates to:
  /// **'Notify me if one of my protocols stays in draft status for too long'**
  String get notifyIfTooLongDraftText;

  /// No description provided for @notificationInfoAgreement.
  ///
  /// In en, this message translates to:
  /// **'By enabling notifications, you agree that emails will be sent for the selected events.'**
  String get notificationInfoAgreement;

  /// No description provided for @diveraKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Divera 24/7 Accesskey'**
  String get diveraKeyLabel;

  /// No description provided for @diveraKeyHelperText.
  ///
  /// In en, this message translates to:
  /// **'This key allows alarm data to be automatically transferred into protocols. You can find it in the Divera 24/7 app under Administration -> Settings -> API.'**
  String get diveraKeyHelperText;

  /// No description provided for @diveraImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import from Divera 24/7'**
  String get diveraImportButton;

  /// No description provided for @diveraImportNoIdError.
  ///
  /// In en, this message translates to:
  /// **'Please enter an alarm ID first.'**
  String get diveraImportNoIdError;

  /// No description provided for @diveraImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data successfully imported from Divera.'**
  String get diveraImportSuccess;

  /// No description provided for @diveraImportError.
  ///
  /// In en, this message translates to:
  /// **'Error importing data from Divera.'**
  String get diveraImportError;

  /// No description provided for @signatureEmptyError.
  ///
  /// In en, this message translates to:
  /// **'No signatures present.'**
  String get signatureEmptyError;

  /// No description provided for @errorDecodingSignature.
  ///
  /// In en, this message translates to:
  /// **'Error decoding the signature.'**
  String get errorDecodingSignature;

  /// No description provided for @signatureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The signature is too large and uses too much memory. Please draw it smaller.'**
  String get signatureTooLarge;

  /// No description provided for @alarmAutofillOptionId.
  ///
  /// In en, this message translates to:
  /// **'Alarmkey'**
  String get alarmAutofillOptionId;

  /// No description provided for @alarmWithIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'No alarm found with this key. Imported data from the last alarm.'**
  String get alarmWithIdNotFound;

  /// No description provided for @alarmAutofillOptionMessageText.
  ///
  /// In en, this message translates to:
  /// **'Alarm text'**
  String get alarmAutofillOptionMessageText;

  /// No description provided for @alarmAutofillOptionKeyword.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get alarmAutofillOptionKeyword;

  /// No description provided for @alarmAutofillOptionAlarmTime.
  ///
  /// In en, this message translates to:
  /// **'Alarm time'**
  String get alarmAutofillOptionAlarmTime;

  /// No description provided for @alarmAutofillOptionAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get alarmAutofillOptionAddress;

  /// No description provided for @alarmAutofillOptionPatientName.
  ///
  /// In en, this message translates to:
  /// **'Patient name'**
  String get alarmAutofillOptionPatientName;

  /// No description provided for @alarmAutofillOptionVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get alarmAutofillOptionVehicles;

  /// No description provided for @protocolTemplateFieldAlarmAutofillInfo.
  ///
  /// In en, this message translates to:
  /// **'This field can automatically import data from Divera and Alamos.'**
  String get protocolTemplateFieldAlarmAutofillInfo;

  /// No description provided for @protocolTemplateFieldExtraInfoAlarmAutofill.
  ///
  /// In en, this message translates to:
  /// **'Note: Only the fields selected here will be filled automatically later.'**
  String get protocolTemplateFieldExtraInfoAlarmAutofill;

  /// No description provided for @autoimportNoAlarmDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found for import.'**
  String get autoimportNoAlarmDataFound;

  /// No description provided for @autoimportNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Data import not possible, no user is logged in.'**
  String get autoimportNotLoggedIn;

  /// No description provided for @autoimportNoProtocolWritePermissions.
  ///
  /// In en, this message translates to:
  /// **'Data import not possible, insufficient permission to create protocols.'**
  String get autoimportNoProtocolWritePermissions;

  /// No description provided for @autoimportNoGroupsAvailableForTemplate.
  ///
  /// In en, this message translates to:
  /// **'Data import not possible, no groups with permission to create protocols available.'**
  String get autoimportNoGroupsAvailableForTemplate;

  /// No description provided for @autoimportGroupSelectionError.
  ///
  /// In en, this message translates to:
  /// **'Error selecting the group for data import.'**
  String get autoimportGroupSelectionError;

  /// No description provided for @autoimportAlarmDataImportedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully.'**
  String get autoimportAlarmDataImportedSuccessfully;

  /// No description provided for @autoimportAlarmDataImportError.
  ///
  /// In en, this message translates to:
  /// **'Error during data import.'**
  String get autoimportAlarmDataImportError;

  /// No description provided for @autoimportRecievedDataFromService.
  ///
  /// In en, this message translates to:
  /// **'Data import from'**
  String get autoimportRecievedDataFromService;

  /// No description provided for @autoimportNoTemplatesWithAlarmAutofillField.
  ///
  /// In en, this message translates to:
  /// **'Data import not possible, there is no protocol template with an auto-fill field available.'**
  String get autoimportNoTemplatesWithAlarmAutofillField;

  /// No description provided for @autoimportTitleSelectTempateForImport.
  ///
  /// In en, this message translates to:
  /// **'Select template for data import'**
  String get autoimportTitleSelectTempateForImport;

  /// No description provided for @autoimportContentChooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Please select a protocol template for which the data should be imported:'**
  String get autoimportContentChooseTemplate;

  /// No description provided for @hiorgSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'HiOrg has not yet been configured!'**
  String get hiorgSetupTitle;

  /// No description provided for @hiorgSetupMessage.
  ///
  /// In en, this message translates to:
  /// **'To log in via HiOrg, you must first configure it. Ideally, this should be done via a HiOrg login with a service account and a sufficiently long token validity period. If you have any questions, please contact your administrator{contact, select, none{.} other{ or support at {contact}.}}'**
  String hiorgSetupMessage(String contact);

  /// No description provided for @hiorgSetupSuccess.
  ///
  /// In en, this message translates to:
  /// **'HiOrg successfully configured'**
  String get hiorgSetupSuccess;

  /// No description provided for @hiorgSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'HiOrg configuration failed'**
  String get hiorgSetupFailed;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @hiOrgConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure HiOrg groups'**
  String get hiOrgConfigTitle;

  /// No description provided for @hiOrgConfigInfo.
  ///
  /// In en, this message translates to:
  /// **'This setting can be used to replicate HiOrg\'s group permission logic. As in HiOrg, under System -> Settings -> Groups/Employee list you can select which members of a group are not allowed to see the others. Please note that these settings must be configured separately. It is not possible to import them from HiOrg! Please note: If a member is also assigned to another group for which this restriction does not apply, the entire member list can also be viewed.'**
  String get hiOrgConfigInfo;

  /// No description provided for @hiOrgCannotSeeOtherGroups.
  ///
  /// In en, this message translates to:
  /// **'Members cannot see users from other groups'**
  String get hiOrgCannotSeeOtherGroups;

  /// No description provided for @hiOrgCannotSeeOtherGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cannot see other groups'**
  String get hiOrgCannotSeeOtherGroupsLabel;

  /// No description provided for @hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cannot see other groups even with advanced permissions'**
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel;

  /// No description provided for @hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions.
  ///
  /// In en, this message translates to:
  /// **'Members cannot see users from other groups even with advanced permissions'**
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions;

  /// No description provided for @hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions.
  ///
  /// In en, this message translates to:
  /// **'Members can see users from other groups with advanced permissions'**
  String get hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions;

  /// No description provided for @hiOrgCanSeeOtherGroups.
  ///
  /// In en, this message translates to:
  /// **'Members can see users from other groups'**
  String get hiOrgCanSeeOtherGroups;

  /// No description provided for @savedHiOrgDataSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'HiOrg settings saved successfully'**
  String get savedHiOrgDataSuccessfully;

  /// No description provided for @errorSavingHiOrgData.
  ///
  /// In en, this message translates to:
  /// **'Error saving data'**
  String get errorSavingHiOrgData;

  /// No description provided for @hiOrgConfigInfoLinkText.
  ///
  /// In en, this message translates to:
  /// **'HiOrg documentation'**
  String get hiOrgConfigInfoLinkText;

  /// No description provided for @noHiOrgDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available from HiOrg, possibly missing group assignments of users in HiOrg?'**
  String get noHiOrgDataAvailable;

  /// No description provided for @protocolFillableFieldSingleUserDialogHiOrgInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'The users shown here are based on HiOrg’s group visibility rules. Only users who are visible to you according to HiOrg are displayed. If you expect more users to be shown here, please check the group visibility settings in HiOrg and HvO-Connect.'**
  String get protocolFillableFieldSingleUserDialogHiOrgInfoMessage;

  /// No description provided for @hiOrgReconfigureTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconfigure HiOrg'**
  String get hiOrgReconfigureTitle;

  /// No description provided for @hiOrgReconfigureAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Reconfigure'**
  String get hiOrgReconfigureAcceptButton;

  /// No description provided for @hiOrgReconfigureContent.
  ///
  /// In en, this message translates to:
  /// **'We offer the option to reconfigure HiOrg in case of an error. This mainly reloads all groups and users as well as their HiOrg permissions. WARNING: This can only be executed by an admin with the appropriate permissions. We recommend using the same service account as at the beginning. Reconfiguring HiOrg is not necessary if only the group assignments of users have changed. This is only necessary if there are problems with the current HiOrg configuration.'**
  String get hiOrgReconfigureContent;

  /// No description provided for @hiOrgReconfigureContentButton.
  ///
  /// In en, this message translates to:
  /// **'Before continuing, please read the information about reconfiguring HiOrg (info icon). A logout will follow afterwards. Make sure that no local protocols are still open, otherwise they will be lost!'**
  String get hiOrgReconfigureContentButton;

  /// No description provided for @hiOrgReconfigurationFailed.
  ///
  /// In en, this message translates to:
  /// **'HiOrg reconfiguration failed'**
  String get hiOrgReconfigurationFailed;

  /// No description provided for @odometerStatisticsTab.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get odometerStatisticsTab;

  /// No description provided for @odometerSelectVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle'**
  String get odometerSelectVehicle;

  /// No description provided for @odometerNoVehicles.
  ///
  /// In en, this message translates to:
  /// **'No odometer field found in this template.'**
  String get odometerNoVehicles;

  /// No description provided for @odometerResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Odometer Statistics'**
  String get odometerResultTitle;

  /// No description provided for @odometerVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get odometerVehicle;

  /// No description provided for @odometerPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get odometerPeriod;

  /// No description provided for @odometerTotalKm.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get odometerTotalKm;

  /// No description provided for @odometerMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get odometerMonths;

  /// No description provided for @odometerAvgPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Avg. per month'**
  String get odometerAvgPerMonth;

  /// No description provided for @odometerCurrentKm.
  ///
  /// In en, this message translates to:
  /// **'Current mileage'**
  String get odometerCurrentKm;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Just a little more patience'**
  String get loadingMessage;

  /// No description provided for @perfusorFieldDrug.
  ///
  /// In en, this message translates to:
  /// **'Drug'**
  String get perfusorFieldDrug;

  /// No description provided for @perfusorFieldRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get perfusorFieldRate;

  /// No description provided for @perfusorFieldRateUnit.
  ///
  /// In en, this message translates to:
  /// **'Rate unit'**
  String get perfusorFieldRateUnit;

  /// No description provided for @perfusorFieldConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get perfusorFieldConcentration;

  /// No description provided for @perfusorFieldConcentrationUnit.
  ///
  /// In en, this message translates to:
  /// **'Concentration unit'**
  String get perfusorFieldConcentrationUnit;

  /// No description provided for @perfusorFieldVolume.
  ///
  /// In en, this message translates to:
  /// **'Total volume'**
  String get perfusorFieldVolume;

  /// No description provided for @perfusorFieldStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get perfusorFieldStart;

  /// No description provided for @perfusorFieldStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get perfusorFieldStop;

  /// No description provided for @perfusorFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Perfusor'**
  String get perfusorFieldLabel;

  /// No description provided for @protocolTemplateFieldPerfusorInfo.
  ///
  /// In en, this message translates to:
  /// **'You can enter data for a perfusor here.'**
  String get protocolTemplateFieldPerfusorInfo;

  /// No description provided for @aidServicesFieldPatientName.
  ///
  /// In en, this message translates to:
  /// **'Patient name'**
  String get aidServicesFieldPatientName;

  /// No description provided for @aidServicesFieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get aidServicesFieldTime;

  /// No description provided for @aidServicesFieldAidDescription.
  ///
  /// In en, this message translates to:
  /// **'Assistance'**
  String get aidServicesFieldAidDescription;

  /// No description provided for @multipleAidServicesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Various types of assistance'**
  String get multipleAidServicesFieldLabel;

  /// No description provided for @protocolTemplateFieldAidServicesInfo.
  ///
  /// In en, this message translates to:
  /// **'Data for multiple types of assistance can be entered here. For example, for medical services at events.'**
  String get protocolTemplateFieldAidServicesInfo;

  /// No description provided for @permissionSystemExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows export and import of system data (encrypted).'**
  String get permissionSystemExportDescription;

  /// No description provided for @systemExportPageTitle.
  ///
  /// In en, this message translates to:
  /// **'System Export / Import'**
  String get systemExportPageTitle;

  /// No description provided for @systemExportBetaWarning.
  ///
  /// In en, this message translates to:
  /// **'Beta feature: This feature is still under development. Do not use it in production without creating a backup first.'**
  String get systemExportBetaWarning;

  /// No description provided for @systemExportStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Export'**
  String get systemExportStartButton;

  /// No description provided for @systemExportImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get systemExportImportButton;

  /// No description provided for @systemExportStartDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Export'**
  String get systemExportStartDialogTitle;

  /// No description provided for @systemExportKeyBannerInfo.
  ///
  /// In en, this message translates to:
  /// **'The decryption key is only transferred via the app. After the export, open this app on an authorized device to start the download.'**
  String get systemExportKeyBannerInfo;

  /// No description provided for @systemExportScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get systemExportScopeLabel;

  /// No description provided for @systemExportScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get systemExportScopeAll;

  /// No description provided for @systemExportScopeGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups only'**
  String get systemExportScopeGroups;

  /// No description provided for @systemExportDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range (optional)'**
  String get systemExportDateRangeLabel;

  /// No description provided for @systemExportDateFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get systemExportDateFrom;

  /// No description provided for @systemExportDateTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get systemExportDateTo;

  /// No description provided for @systemExportDateRangeError.
  ///
  /// In en, this message translates to:
  /// **'The end date must be after the start date.'**
  String get systemExportDateRangeError;

  /// No description provided for @systemExportContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get systemExportContentLabel;

  /// No description provided for @systemExportIncludeTemplates.
  ///
  /// In en, this message translates to:
  /// **'Include templates'**
  String get systemExportIncludeTemplates;

  /// No description provided for @systemExportIncludeProtocols.
  ///
  /// In en, this message translates to:
  /// **'Include protocols'**
  String get systemExportIncludeProtocols;

  /// No description provided for @systemExportStatusPending.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get systemExportStatusPending;

  /// No description provided for @systemExportStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get systemExportStatusCompleted;

  /// No description provided for @systemExportStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get systemExportStatusFailed;

  /// No description provided for @systemExportDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download & decrypt'**
  String get systemExportDownloadButton;

  /// No description provided for @systemExportDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export downloaded successfully'**
  String get systemExportDownloadSuccess;

  /// No description provided for @systemExportSaveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save export as …'**
  String get systemExportSaveDialogTitle;

  /// No description provided for @systemExportDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete export'**
  String get systemExportDeleteTitle;

  /// Confirmation text for delete dialog
  ///
  /// In en, this message translates to:
  /// **'Do you want to permanently delete the export \"{name}\"?'**
  String systemExportDeleteConfirmation(String name);

  /// No description provided for @systemExportDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export deleted successfully'**
  String get systemExportDeletedSuccess;

  /// No description provided for @systemExportStartedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export started – you will receive an e-mail when it is ready.'**
  String get systemExportStartedSuccess;

  /// No description provided for @systemExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exports available'**
  String get systemExportEmpty;

  /// No description provided for @systemExportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Exports could not be loaded'**
  String get systemExportLoadError;

  /// No description provided for @systemExportErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get systemExportErrorGeneric;

  /// No description provided for @systemImportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'System Import'**
  String get systemImportDialogTitle;

  /// No description provided for @systemImportUseFileUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get systemImportUseFileUpload;

  /// No description provided for @systemImportObjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Export file name (object name)'**
  String get systemImportObjectNameLabel;

  /// No description provided for @systemImportObjectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the file name.'**
  String get systemImportObjectNameRequired;

  /// No description provided for @systemImportKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'AES key (hex)'**
  String get systemImportKeyLabel;

  /// No description provided for @systemImportKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the AES key.'**
  String get systemImportKeyRequired;

  /// No description provided for @systemImportKeyLengthError.
  ///
  /// In en, this message translates to:
  /// **'The key must be exactly 64 hex characters long.'**
  String get systemImportKeyLengthError;

  /// No description provided for @systemImportKeyFormatError.
  ///
  /// In en, this message translates to:
  /// **'The key may only contain hex characters (0–9, a–f).'**
  String get systemImportKeyFormatError;

  /// No description provided for @systemImportKeyHint.
  ///
  /// In en, this message translates to:
  /// **'The key is only held in memory on this device and is never stored.'**
  String get systemImportKeyHint;

  /// No description provided for @systemImportDropzoneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select a .zip file'**
  String get systemImportDropzoneHint;

  /// No description provided for @systemImportDropzoneSubHint.
  ///
  /// In en, this message translates to:
  /// **'Only .zip files are accepted'**
  String get systemImportDropzoneSubHint;

  /// No description provided for @systemImportStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start import'**
  String get systemImportStartButton;

  /// No description provided for @systemImportInProgress.
  ///
  /// In en, this message translates to:
  /// **'Import in progress…'**
  String get systemImportInProgress;

  /// No description provided for @systemImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import completed successfully'**
  String get systemImportSuccess;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryButton;

  /// No description provided for @templatesStillLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'The protocol templates are still loading. Please wait a moment.'**
  String get templatesStillLoadingMessage;

  /// No description provided for @dateTimeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTimeFieldLabel;

  /// No description provided for @measurementTimeSeriesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Measurement Time Series'**
  String get measurementTimeSeriesFieldLabel;

  /// No description provided for @protocolTemplateFieldDateTimeInfo.
  ///
  /// In en, this message translates to:
  /// **'This field captures a date and time in one combined step.'**
  String get protocolTemplateFieldDateTimeInfo;

  /// No description provided for @protocolTemplateFieldMeasurementTimeSeriesInfo.
  ///
  /// In en, this message translates to:
  /// **'This field captures a series of measurements with timestamps. Any number of entries can be added. If NIBP or IBP is present as an option, standalone Sys and Dia fields are automatically hidden during entry, since blood pressure is already captured combined there.'**
  String get protocolTemplateFieldMeasurementTimeSeriesInfo;

  /// No description provided for @protocolFillableFieldDateTimePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Date & time not yet selected'**
  String get protocolFillableFieldDateTimePlaceholder;

  /// No description provided for @protocolFillableFieldDateTimeSetButton.
  ///
  /// In en, this message translates to:
  /// **'Set date & time'**
  String get protocolFillableFieldDateTimeSetButton;

  /// No description provided for @measurementTimeSeriesAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get measurementTimeSeriesAddEntry;

  /// No description provided for @measurementTimeSeriesTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get measurementTimeSeriesTimestamp;

  /// No description provided for @measurementTimeSeriesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get measurementTimeSeriesType;

  /// No description provided for @measurementTimeSeriesValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get measurementTimeSeriesValue;

  /// No description provided for @measurementTimeSeriesNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get measurementTimeSeriesNoEntries;

  /// No description provided for @measurementFieldSys.
  ///
  /// In en, this message translates to:
  /// **'Systolic (Sys)'**
  String get measurementFieldSys;

  /// No description provided for @measurementFieldDia.
  ///
  /// In en, this message translates to:
  /// **'Diastolic (Dia)'**
  String get measurementFieldDia;

  /// No description provided for @backendQrScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get backendQrScanButton;

  /// No description provided for @backendQrScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get backendQrScannerTitle;

  /// No description provided for @backendQrScannerClose.
  ///
  /// In en, this message translates to:
  /// **'Close scanner'**
  String get backendQrScannerClose;

  /// No description provided for @backendQrScannerTorch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get backendQrScannerTorch;

  /// No description provided for @backendQrScannerSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get backendQrScannerSwitchCamera;

  /// No description provided for @backendQrScannerError.
  ///
  /// In en, this message translates to:
  /// **'Camera error'**
  String get backendQrScannerError;

  /// No description provided for @backendQrPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'No camera access'**
  String get backendQrPermissionDenied;

  /// No description provided for @backendQrPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Please grant camera access in your device settings.'**
  String get backendQrPermissionDeniedBody;

  /// No description provided for @backendQrResultTitle.
  ///
  /// In en, this message translates to:
  /// **'QR code detected'**
  String get backendQrResultTitle;

  /// No description provided for @backendQrResultUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get backendQrResultUse;

  /// No description provided for @backendQrResultCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get backendQrResultCopy;

  /// No description provided for @backendQrResultShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get backendQrResultShare;

  /// No description provided for @backendQrResultOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get backendQrResultOpen;

  /// No description provided for @backendQrResultRescan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get backendQrResultRescan;

  /// No description provided for @serverQrShowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get serverQrShowTooltip;

  /// No description provided for @serverQrDialogCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get serverQrDialogCopyButton;

  /// No description provided for @serverQrDialogShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get serverQrDialogShareButton;

  /// No description provided for @serverQrDialogCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get serverQrDialogCloseButton;

  /// No description provided for @licensesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licensesPageTitle;

  /// No description provided for @licensesProfileTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used libraries and their licenses'**
  String get licensesProfileTileSubtitle;

  /// No description provided for @licensesPageFallbackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open standard license page'**
  String get licensesPageFallbackTooltip;

  /// No description provided for @licensesPageLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading licenses …'**
  String get licensesPageLoading;

  /// No description provided for @licensesPageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No packages found.'**
  String get licensesPageEmpty;

  /// No description provided for @licensesPageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search package …'**
  String get licensesPageSearchHint;

  /// No description provided for @licensesPageSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get licensesPageSearchClear;

  /// No description provided for @licensesPageRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get licensesPageRetry;

  /// No description provided for @licensesPageErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Failed to load licenses:\n{error}'**
  String licensesPageErrorLoading(Object error);

  /// No description provided for @licensesCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get licensesCopyButton;

  /// No description provided for @licensesShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get licensesShareButton;

  /// No description provided for @licensesCopiedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'License of \"{packageName}\" copied.'**
  String licensesCopiedSnackbar(Object packageName);

  /// No description provided for @licensesShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Open-Source License: {packageName}'**
  String licensesShareSubject(Object packageName);

  /// No description provided for @injuryMapFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Injury Map'**
  String get injuryMapFieldLabel;

  /// No description provided for @protocolTemplateFieldInjuryMapInfo.
  ///
  /// In en, this message translates to:
  /// **'This field allows capturing injuries on a body map with an optional photo and description.'**
  String get protocolTemplateFieldInjuryMapInfo;

  /// No description provided for @injuryMapAddInjury.
  ///
  /// In en, this message translates to:
  /// **'Add Injury'**
  String get injuryMapAddInjury;

  /// No description provided for @injuryMapFrontView.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get injuryMapFrontView;

  /// No description provided for @injuryMapBackView.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get injuryMapBackView;

  /// No description provided for @injuryMapDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get injuryMapDescriptionLabel;

  /// No description provided for @injuryMapPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get injuryMapPickCamera;

  /// No description provided for @injuryMapPickGallery.
  ///
  /// In en, this message translates to:
  /// **'From Gallery'**
  String get injuryMapPickGallery;

  /// No description provided for @injuryMapNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No injuries recorded'**
  String get injuryMapNoEntries;

  /// No description provided for @injuryMapTapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap on the body to add an injury. Tap a marker to delete it.'**
  String get injuryMapTapToAdd;

  /// No description provided for @injuryMapDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete injury'**
  String get injuryMapDeleteTooltip;

  /// No description provided for @injuryMapDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete this injury?'**
  String get injuryMapDeleteConfirm;

  /// No description provided for @injuryMapDeleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get injuryMapDeleteConfirmButton;

  /// No description provided for @mandatoryFieldDeactivatedByRuleset.
  ///
  /// In en, this message translates to:
  /// **'Mandatory field deactivated by rule'**
  String get mandatoryFieldDeactivatedByRuleset;

  /// No description provided for @ruleset.
  ///
  /// In en, this message translates to:
  /// **'Ruleset'**
  String get ruleset;

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @createNewRuleset.
  ///
  /// In en, this message translates to:
  /// **'Create new ruleset'**
  String get createNewRuleset;

  /// No description provided for @rulesetSelectionMissing.
  ///
  /// In en, this message translates to:
  /// **'Please select a field and an action for a target field'**
  String get rulesetSelectionMissing;

  /// No description provided for @rulesetAddedSaveReminder.
  ///
  /// In en, this message translates to:
  /// **'Ruleset added. Do not forget to save!'**
  String get rulesetAddedSaveReminder;

  /// No description provided for @activeRulesets.
  ///
  /// In en, this message translates to:
  /// **'Active rulesets'**
  String get activeRulesets;

  /// No description provided for @noRulesetsCreated.
  ///
  /// In en, this message translates to:
  /// **'No rulesets have been created yet.'**
  String get noRulesetsCreated;

  /// No description provided for @rulesetRemovedSaveReminder.
  ///
  /// In en, this message translates to:
  /// **'Ruleset removed. Do not forget to save!'**
  String get rulesetRemovedSaveReminder;

  /// No description provided for @noSupportedFieldsForRuleset.
  ///
  /// In en, this message translates to:
  /// **'There seem to be no fields that support this function. Currently supported fields: checkboxes.'**
  String get noSupportedFieldsForRuleset;

  /// No description provided for @triggerField.
  ///
  /// In en, this message translates to:
  /// **'Trigger field'**
  String get triggerField;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @checkboxIsActive.
  ///
  /// In en, this message translates to:
  /// **'Checkbox is active'**
  String get checkboxIsActive;

  /// No description provided for @checkboxIsInactive.
  ///
  /// In en, this message translates to:
  /// **'Checkbox is inactive'**
  String get checkboxIsInactive;

  /// No description provided for @yesNoIsYes.
  ///
  /// In en, this message translates to:
  /// **'Value is set to Yes'**
  String get yesNoIsYes;

  /// No description provided for @yesNoIsNo.
  ///
  /// In en, this message translates to:
  /// **'Value is set to No'**
  String get yesNoIsNo;

  /// No description provided for @deactivateMandatoryFieldsWhenConditionMatches.
  ///
  /// In en, this message translates to:
  /// **'If the condition is met, the following mandatory fields should be deactivated:'**
  String get deactivateMandatoryFieldsWhenConditionMatches;

  /// No description provided for @doNotShowFieldsWhenConditionMatches.
  ///
  /// In en, this message translates to:
  /// **'If the condition is met, the following fields should be hidden:'**
  String get doNotShowFieldsWhenConditionMatches;

  /// No description provided for @showFieldsWhenConditionMatches.
  ///
  /// In en, this message translates to:
  /// **'If the condition is met, the following fields should be displayed:'**
  String get showFieldsWhenConditionMatches;

  /// No description provided for @noTargetFieldsForRuleset.
  ///
  /// In en, this message translates to:
  /// **'There are no fields that can be selected as the target for this rule.'**
  String get noTargetFieldsForRuleset;

  /// No description provided for @deactivateMandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Deactivate mandatory fields'**
  String get deactivateMandatoryFields;

  /// No description provided for @hideFields.
  ///
  /// In en, this message translates to:
  /// **'Hide fields'**
  String get hideFields;

  /// No description provided for @showFields.
  ///
  /// In en, this message translates to:
  /// **'Show fields'**
  String get showFields;

  /// No description provided for @volumeInFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Fluid Intake'**
  String get volumeInFieldLabel;

  /// No description provided for @volumeOutFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Fluid Output'**
  String get volumeOutFieldLabel;

  /// No description provided for @protocolTemplateFieldVolumeInInfo.
  ///
  /// In en, this message translates to:
  /// **'This field captures fluid intake entries such as infusions, boluses, or oral intake. Multiple entries can be added.'**
  String get protocolTemplateFieldVolumeInInfo;

  /// No description provided for @protocolTemplateFieldVolumeOutInfo.
  ///
  /// In en, this message translates to:
  /// **'This field captures fluid output entries such as urine, drainage, or vomiting. Multiple entries can be added.'**
  String get protocolTemplateFieldVolumeOutInfo;

  /// No description provided for @entryType.
  ///
  /// In en, this message translates to:
  /// **'Type of liquid'**
  String get entryType;

  /// No description provided for @substanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Substance'**
  String get substanceLabel;

  /// No description provided for @volumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volumeLabel;

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateLabel;

  /// No description provided for @concentrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get concentrationLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @noSelectionLabel.
  ///
  /// In en, this message translates to:
  /// **'No selection'**
  String get noSelectionLabel;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntry;

  /// No description provided for @validationErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Invalid entry. Please check all fields.'**
  String get validationErrorMessage;

  /// No description provided for @volumeEntryTypeOralIntake.
  ///
  /// In en, this message translates to:
  /// **'Oral intake'**
  String get volumeEntryTypeOralIntake;

  /// No description provided for @volumeEntryTypeInfusion.
  ///
  /// In en, this message translates to:
  /// **'Infusion'**
  String get volumeEntryTypeInfusion;

  /// No description provided for @volumeEntryTypePerfusor.
  ///
  /// In en, this message translates to:
  /// **'Syringe pump'**
  String get volumeEntryTypePerfusor;

  /// No description provided for @volumeEntryTypeBolus.
  ///
  /// In en, this message translates to:
  /// **'Bolus'**
  String get volumeEntryTypeBolus;

  /// No description provided for @volumeEntryTypeInjection.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get volumeEntryTypeInjection;

  /// No description provided for @volumeEntryTypeTransfusion.
  ///
  /// In en, this message translates to:
  /// **'Transfusion'**
  String get volumeEntryTypeTransfusion;

  /// No description provided for @volumeEntryTypeFlush.
  ///
  /// In en, this message translates to:
  /// **'Flush'**
  String get volumeEntryTypeFlush;

  /// No description provided for @volumeEntryTypeUrine.
  ///
  /// In en, this message translates to:
  /// **'Urine'**
  String get volumeEntryTypeUrine;

  /// No description provided for @volumeEntryTypeBloodLoss.
  ///
  /// In en, this message translates to:
  /// **'Blood loss'**
  String get volumeEntryTypeBloodLoss;

  /// No description provided for @volumeEntryTypeVomiting.
  ///
  /// In en, this message translates to:
  /// **'Vomiting'**
  String get volumeEntryTypeVomiting;

  /// No description provided for @volumeEntryTypeDrainage.
  ///
  /// In en, this message translates to:
  /// **'Drainage'**
  String get volumeEntryTypeDrainage;

  /// No description provided for @volumeEntryTypeStool.
  ///
  /// In en, this message translates to:
  /// **'Stool'**
  String get volumeEntryTypeStool;

  /// No description provided for @volumeEntryTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get volumeEntryTypeOther;

  /// No description provided for @templateMustHaveAtLeastOneGroup.
  ///
  /// In en, this message translates to:
  /// **'The template must be assigned to at least one group. It will not be saved as long as no group is selected.'**
  String get templateMustHaveAtLeastOneGroup;

  /// No description provided for @sendTestEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Send test email'**
  String get sendTestEmailButton;

  /// No description provided for @testEmailSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Test email sent successfully.'**
  String get testEmailSentSuccess;

  /// No description provided for @testEmailNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email address configured. Please save settings first.'**
  String get testEmailNoEmail;

  /// No description provided for @testEmailSmtpError.
  ///
  /// In en, this message translates to:
  /// **'Test email could not be sent (SMTP error). Please inform the server administrator.'**
  String get testEmailSmtpError;

  /// No description provided for @testEmailUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Test email could not be sent. Please try again.'**
  String get testEmailUnknownError;

  /// No description provided for @mandatoryFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Required fields'**
  String get mandatoryFieldsTitle;

  /// No description provided for @allMandatoryFieldsCompleted.
  ///
  /// In en, this message translates to:
  /// **'All required fields in this category have been completed.'**
  String get allMandatoryFieldsCompleted;

  /// No description provided for @oneMandatoryFieldMissing.
  ///
  /// In en, this message translates to:
  /// **'One required field is still missing.'**
  String get oneMandatoryFieldMissing;

  /// No description provided for @multipleMandatoryFieldsMissing.
  ///
  /// In en, this message translates to:
  /// **'Several required fields are still missing.'**
  String get multipleMandatoryFieldsMissing;

  /// No description provided for @categoryComplete.
  ///
  /// In en, this message translates to:
  /// **'Category complete'**
  String get categoryComplete;

  /// No description provided for @nextMandatoryField.
  ///
  /// In en, this message translates to:
  /// **'Go to next required field'**
  String get nextMandatoryField;

  /// No description provided for @csvIsBeingGenerated.
  ///
  /// In en, this message translates to:
  /// **'CSV is being generated …'**
  String get csvIsBeingGenerated;

  /// No description provided for @downloadCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Download CSV'**
  String get downloadCsvButton;

  /// No description provided for @safeCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Save CSV'**
  String get safeCsvButton;

  /// No description provided for @csvGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'The CSV could not be generated. Please try again.'**
  String get csvGenerationFailed;

  /// No description provided for @basisStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic statistics'**
  String get basisStatisticsTitle;

  /// No description provided for @statisticsCsvSimplifiedHint.
  ///
  /// In en, this message translates to:
  /// **'The values shown here are simplified due to their complexity. For a more detailed and extended analysis, use the CSV export. For now, it is only available in German.'**
  String get statisticsCsvSimplifiedHint;

  /// No description provided for @statisticsCsvExtendedComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Extended CSV statistics for this section are in development.'**
  String get statisticsCsvExtendedComingSoon;

  /// No description provided for @importChooserTitle.
  ///
  /// In en, this message translates to:
  /// **'Import template'**
  String get importChooserTitle;

  /// No description provided for @importFromFileOption.
  ///
  /// In en, this message translates to:
  /// **'From file'**
  String get importFromFileOption;

  /// No description provided for @importFromFileOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a JSON file from your device'**
  String get importFromFileOptionSubtitle;

  /// No description provided for @importFromLibraryOption.
  ///
  /// In en, this message translates to:
  /// **'From template library'**
  String get importFromLibraryOption;

  /// No description provided for @importFromLibraryOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from predefined protocol templates'**
  String get importFromLibraryOptionSubtitle;

  /// No description provided for @predefinedTemplateLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Template library'**
  String get predefinedTemplateLibraryTitle;

  /// No description provided for @predefinedTemplatesFetchError.
  ///
  /// In en, this message translates to:
  /// **'Predefined templates could not be loaded.'**
  String get predefinedTemplatesFetchError;

  /// No description provided for @noPredefinedTemplatesMessage.
  ///
  /// In en, this message translates to:
  /// **'No predefined templates available.'**
  String get noPredefinedTemplatesMessage;

  /// No description provided for @categoryCount.
  ///
  /// In en, this message translates to:
  /// **'Number of categories'**
  String get categoryCount;

  /// No description provided for @predefinedTemplateDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Template preview'**
  String get predefinedTemplateDetailTitle;

  /// No description provided for @noSchemaCategoriesMessage.
  ///
  /// In en, this message translates to:
  /// **'This template does not contain any categories.'**
  String get noSchemaCategoriesMessage;

  /// No description provided for @useThisTemplateButton.
  ///
  /// In en, this message translates to:
  /// **'Use template'**
  String get useThisTemplateButton;

  /// No description provided for @importPredefinedTemplateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Import template'**
  String get importPredefinedTemplateDialogTitle;

  /// No description provided for @importTemplateGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'Select the group(s) the new template should belong to.'**
  String get importTemplateGroupsHint;

  /// No description provided for @templateImportedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Template imported successfully.'**
  String get templateImportedSuccessfully;

  /// No description provided for @errorImportingPredefinedTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template could not be imported from the library.'**
  String get errorImportingPredefinedTemplate;

  /// Compact badge on a predefined-based template showing just its library version
  ///
  /// In en, this message translates to:
  /// **'System template · Version: {version}'**
  String predefinedTemplateBadgeShort(String version);

  /// No description provided for @predefinedTemplateGenericBadge.
  ///
  /// In en, this message translates to:
  /// **'Based on a library template'**
  String get predefinedTemplateGenericBadge;

  /// No description provided for @expertModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Expert mode'**
  String get expertModeLabel;

  /// No description provided for @expertModeWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Activate expert mode?'**
  String get expertModeWarningTitle;

  /// No description provided for @expertModeWarningContent.
  ///
  /// In en, this message translates to:
  /// **'In expert mode you can edit the schema, language, approval process, actions, protocol name fields and groups. Changes to the schema cannot be undone.'**
  String get expertModeWarningContent;

  /// No description provided for @predefinedSettingsLockedInfo.
  ///
  /// In en, this message translates to:
  /// **'These settings are locked because this template is based on a library template. Activate expert mode in the edit screen to change them.'**
  String get predefinedSettingsLockedInfo;

  /// No description provided for @categoryViewOnlyInfo.
  ///
  /// In en, this message translates to:
  /// **'View only: activate expert mode to edit this category.'**
  String get categoryViewOnlyInfo;

  /// No description provided for @vehicleManagementButton.
  ///
  /// In en, this message translates to:
  /// **'Manage vehicles'**
  String get vehicleManagementButton;

  /// No description provided for @vehicleManagementInfo.
  ///
  /// In en, this message translates to:
  /// **'Here you can create, edit and archive the vehicles belonging to this group.'**
  String get vehicleManagementInfo;

  /// No description provided for @vehicleFahrzeugkennungLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle ID'**
  String get vehicleFahrzeugkennungLabel;

  /// No description provided for @vehicleKennzeichenLabel.
  ///
  /// In en, this message translates to:
  /// **'License plate'**
  String get vehicleKennzeichenLabel;

  /// No description provided for @vehicleResponsibleUserLabel.
  ///
  /// In en, this message translates to:
  /// **'Responsible person'**
  String get vehicleResponsibleUserLabel;

  /// No description provided for @vehicleResponsibleUserNone.
  ///
  /// In en, this message translates to:
  /// **'No responsible person'**
  String get vehicleResponsibleUserNone;

  /// No description provided for @vehicleInitialOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial odometer reading (km)'**
  String get vehicleInitialOdometerLabel;

  /// No description provided for @vehicleCurrentOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Current odometer reading'**
  String get vehicleCurrentOdometerLabel;

  /// No description provided for @vehicleNextMonthEndCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Month-end check due date'**
  String get vehicleNextMonthEndCheckLabel;

  /// No description provided for @vehicleLastMonthEndCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Last month-end check'**
  String get vehicleLastMonthEndCheckLabel;

  /// No description provided for @vehicleAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get vehicleAddButton;

  /// No description provided for @vehicleArchiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove vehicle'**
  String get vehicleArchiveTooltip;

  /// No description provided for @vehicleCreateError.
  ///
  /// In en, this message translates to:
  /// **'The vehicle could not be created.'**
  String get vehicleCreateError;

  /// No description provided for @vehicleSaveError.
  ///
  /// In en, this message translates to:
  /// **'The vehicle could not be saved.'**
  String get vehicleSaveError;

  /// No description provided for @vehicleArchiveError.
  ///
  /// In en, this message translates to:
  /// **'The vehicle could not be removed.'**
  String get vehicleArchiveError;

  /// No description provided for @vehicleLoadError.
  ///
  /// In en, this message translates to:
  /// **'The vehicles could not be loaded.'**
  String get vehicleLoadError;

  /// No description provided for @vehicleEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No vehicles in this group.'**
  String get vehicleEmptyState;

  /// No description provided for @vehicleArchiveConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove vehicle?'**
  String get vehicleArchiveConfirmationTitle;

  /// No description provided for @vehicleArchiveConfirmationContent.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone on your own.{contact, select, none{} other{ If you run into issues, please use the contact form at {contact}.}}'**
  String vehicleArchiveConfirmationContent(String contact);

  /// No description provided for @vehicleSetDueDateButton.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get vehicleSetDueDateButton;

  /// No description provided for @vehicleClearDueDateButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get vehicleClearDueDateButton;

  /// No description provided for @vehicleNoDueDateSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get vehicleNoDueDateSet;

  /// No description provided for @vehicleFahrzeugkennungRequired.
  ///
  /// In en, this message translates to:
  /// **'Vehicle ID is required.'**
  String get vehicleFahrzeugkennungRequired;

  /// No description provided for @vehicleKennzeichenRequired.
  ///
  /// In en, this message translates to:
  /// **'License plate is required.'**
  String get vehicleKennzeichenRequired;

  /// No description provided for @vehicleMarkUnavailableTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark vehicle as unavailable'**
  String get vehicleMarkUnavailableTooltip;

  /// No description provided for @vehicleMarkAvailableTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark vehicle as available again'**
  String get vehicleMarkAvailableTooltip;

  /// No description provided for @vehicleUnavailableReasonDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark vehicle as unavailable'**
  String get vehicleUnavailableReasonDialogTitle;

  /// No description provided for @vehicleUnavailableReasonDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Please provide a reason, e.g. \"In the workshop\".'**
  String get vehicleUnavailableReasonDialogContent;

  /// No description provided for @vehicleUnavailableReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get vehicleUnavailableReasonHint;

  /// No description provided for @vehicleUnavailableReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'A reason is required.'**
  String get vehicleUnavailableReasonRequired;

  /// No description provided for @vehicleMarkAvailableConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark vehicle as available again?'**
  String get vehicleMarkAvailableConfirmationTitle;

  /// No description provided for @vehicleMarkAvailableConfirmationContent.
  ///
  /// In en, this message translates to:
  /// **'The vehicle will be marked as available again.'**
  String get vehicleMarkAvailableConfirmationContent;

  /// No description provided for @vehicleMarkUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'The vehicle could not be marked as unavailable.'**
  String get vehicleMarkUnavailableError;

  /// No description provided for @vehicleMarkAvailableError.
  ///
  /// In en, this message translates to:
  /// **'The vehicle could not be marked as available.'**
  String get vehicleMarkAvailableError;

  /// No description provided for @vehicleStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get vehicleStatusAvailable;

  /// No description provided for @vehicleStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get vehicleStatusUnavailable;

  /// No description provided for @vehicleSharedWithSubgroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Share with subgroups'**
  String get vehicleSharedWithSubgroupsLabel;

  /// No description provided for @vehicleSharedWithSubgroupsHint.
  ///
  /// In en, this message translates to:
  /// **'The vehicle will also be visible in all subgroups and usable in the logbook.'**
  String get vehicleSharedWithSubgroupsHint;

  /// No description provided for @vehicleInheritedBadge.
  ///
  /// In en, this message translates to:
  /// **'Inherited'**
  String get vehicleInheritedBadge;

  /// No description provided for @vehicleInheritedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Vehicle of a parent group'**
  String get vehicleInheritedTooltip;

  /// No description provided for @vehicleUnavailableSinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unavailable since'**
  String get vehicleUnavailableSinceLabel;

  /// No description provided for @vehicleUnavailableReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get vehicleUnavailableReasonLabel;

  /// No description provided for @vehicleTripFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Logbook entry'**
  String get vehicleTripFieldLabel;

  /// No description provided for @protocolTemplateFieldVehicleTripInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records a trip with a vehicle of the group: vehicle, odometer reading, usage period, purpose, and driver/co-driver. NOTE: this field is always mandatory.'**
  String get protocolTemplateFieldVehicleTripInfo;

  /// No description provided for @vehicleTripVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleTripVehicleLabel;

  /// No description provided for @vehicleTripSelectVehicleButton.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle'**
  String get vehicleTripSelectVehicleButton;

  /// No description provided for @vehicleTripChangeVehicleButton.
  ///
  /// In en, this message translates to:
  /// **'Change vehicle'**
  String get vehicleTripChangeVehicleButton;

  /// No description provided for @vehicleTripNoVehicleSelected.
  ///
  /// In en, this message translates to:
  /// **'No vehicle selected'**
  String get vehicleTripNoVehicleSelected;

  /// No description provided for @vehicleTripNoVehiclesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No vehicles in this group.'**
  String get vehicleTripNoVehiclesAvailable;

  /// No description provided for @vehicleTripOdometerRefreshError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the current odometer reading, using the last known value instead.'**
  String get vehicleTripOdometerRefreshError;

  /// No description provided for @vehicleTripOdometerMayBeStaleWarning.
  ///
  /// In en, this message translates to:
  /// **'Taken from offline cache - may be outdated, please check the odometer reading.'**
  String get vehicleTripOdometerMayBeStaleWarning;

  /// No description provided for @vehicleTripSelectVehicleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle'**
  String get vehicleTripSelectVehicleDialogTitle;

  /// No description provided for @vehicleTripStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer start'**
  String get vehicleTripStartLabel;

  /// No description provided for @vehicleTripEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer end'**
  String get vehicleTripEndLabel;

  /// No description provided for @vehicleTripUsageStartLabel.
  ///
  /// In en, this message translates to:
  /// **'In use from'**
  String get vehicleTripUsageStartLabel;

  /// No description provided for @vehicleTripUsageEndLabel.
  ///
  /// In en, this message translates to:
  /// **'In use until'**
  String get vehicleTripUsageEndLabel;

  /// No description provided for @vehicleTripUsagePeriodInvalid.
  ///
  /// In en, this message translates to:
  /// **'The end of use must be after the start of use.'**
  String get vehicleTripUsagePeriodInvalid;

  /// No description provided for @vehicleTripPurposeLabel.
  ///
  /// In en, this message translates to:
  /// **'Purpose of the trip'**
  String get vehicleTripPurposeLabel;

  /// Switch in the template editor of the VehicleTrip field: purposes come from the Options list instead of free text
  ///
  /// In en, this message translates to:
  /// **'Preset purposes'**
  String get vehicleTripPresetPurposes;

  /// No description provided for @vehicleTripPresetPurposesInfo.
  ///
  /// In en, this message translates to:
  /// **'When filling in, only one of these purposes can be chosen, no free text.'**
  String get vehicleTripPresetPurposesInfo;

  /// Hint below the purpose dropdown when a draft contains a free-text purpose that is not one of the template purposes
  ///
  /// In en, this message translates to:
  /// **'The previous purpose \"{purpose}\" is no longer offered. Please choose a purpose.'**
  String vehicleTripPurposeNoLongerAvailable(String purpose);

  /// No description provided for @protocolTemplateFieldsOptionEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Option must not be empty'**
  String get protocolTemplateFieldsOptionEmptyError;

  /// No description provided for @protocolTemplateFieldsOptionDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'This option already exists'**
  String get protocolTemplateFieldsOptionDuplicateError;

  /// No description provided for @vehicleTripDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get vehicleTripDriverLabel;

  /// No description provided for @vehicleTripCoDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Co-driver (optional)'**
  String get vehicleTripCoDriverLabel;

  /// No description provided for @vehicleTripSelectDriverButton.
  ///
  /// In en, this message translates to:
  /// **'Select driver'**
  String get vehicleTripSelectDriverButton;

  /// No description provided for @vehicleTripSelectCoDriverButton.
  ///
  /// In en, this message translates to:
  /// **'Add co-driver'**
  String get vehicleTripSelectCoDriverButton;

  /// No description provided for @vehicleTripSelectDriverDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select driver'**
  String get vehicleTripSelectDriverDialogTitle;

  /// No description provided for @vehicleTripSelectCoDriverDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select co-driver'**
  String get vehicleTripSelectCoDriverDialogTitle;

  /// No description provided for @vehicleTripPersonPickerInfo.
  ///
  /// In en, this message translates to:
  /// **'Pick a group member from the list, or enter a name below instead, e.g. for people without an account.'**
  String get vehicleTripPersonPickerInfo;

  /// No description provided for @vehicleTripPersonPickerFreeTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter name manually'**
  String get vehicleTripPersonPickerFreeTextLabel;

  /// No description provided for @vehicleTripUseFreeTextNameButton.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get vehicleTripUseFreeTextNameButton;

  /// No description provided for @vehicleTripNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get vehicleTripNotSpecified;

  /// No description provided for @deprecatedFieldBadge.
  ///
  /// In en, this message translates to:
  /// **'Deprecated'**
  String get deprecatedFieldBadge;

  /// No description provided for @deprecatedOdometerTooltip.
  ///
  /// In en, this message translates to:
  /// **'This field is deprecated. Please use the logbook field instead.'**
  String get deprecatedOdometerTooltip;

  /// No description provided for @newFieldBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newFieldBadge;

  /// No description provided for @vehicleTripCsvExportTab.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Trip Export'**
  String get vehicleTripCsvExportTab;

  /// No description provided for @vehicleTripCsvExportInfo.
  ///
  /// In en, this message translates to:
  /// **'Export the vehicle logbook as CSV – choose a group and a time period.'**
  String get vehicleTripCsvExportInfo;

  /// No description provided for @vehicleTripSelectGroupInfo.
  ///
  /// In en, this message translates to:
  /// **'Select a group to configure the export.'**
  String get vehicleTripSelectGroupInfo;

  /// No description provided for @vehicleTripCsvExportDialogInfo.
  ///
  /// In en, this message translates to:
  /// **'The export contains a ZIP archive with one folder per group. Inside, each vehicle gets its own CSV file with the current odometer reading, total kilometers driven in the period, number of trips and the average per month, followed by one row per trip (period, driver, co-driver, purpose, start/end odometer, kilometers driven). Vehicles without any trips in the period still get a CSV file, showing that there was no activity.'**
  String get vehicleTripCsvExportDialogInfo;

  /// No description provided for @selectGroupButton.
  ///
  /// In en, this message translates to:
  /// **'Choose group'**
  String get selectGroupButton;

  /// No description provided for @newVehicleTripCsvExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'New: export the vehicle logbook as CSV.'**
  String get newVehicleTripCsvExportTooltip;

  /// No description provided for @helperHoursCsvExportTab.
  ///
  /// In en, this message translates to:
  /// **'Helper Hours'**
  String get helperHoursCsvExportTab;

  /// No description provided for @helperHoursCsvExportInfo.
  ///
  /// In en, this message translates to:
  /// **'Adds up the hours from a helper hours field across all protocols.'**
  String get helperHoursCsvExportInfo;

  /// No description provided for @newHelperHoursCsvExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'New: helper hours as CSV.'**
  String get newHelperHoursCsvExportTooltip;

  /// No description provided for @helperHoursInfo.
  ///
  /// In en, this message translates to:
  /// **'For every helper entry (from - until) of the helper hours field, the duration is added up across all protocols. The CSV export contains one file per filling group with the total helper hours, the number of different helpers, the hours per helper and a list of all entries. Incomplete entries are not counted and are marked there.'**
  String get helperHoursInfo;

  /// No description provided for @helperHoursNoField.
  ///
  /// In en, this message translates to:
  /// **'This template has no helper hours field.'**
  String get helperHoursNoField;

  /// No description provided for @helperHoursFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Evaluated field'**
  String get helperHoursFieldLabel;

  /// No description provided for @fieldSumCsvExportTab.
  ///
  /// In en, this message translates to:
  /// **'Sum Statistics'**
  String get fieldSumCsvExportTab;

  /// No description provided for @fieldSumCsvExportInfo.
  ///
  /// In en, this message translates to:
  /// **'Adds up numbers from a text field across all protocols.'**
  String get fieldSumCsvExportInfo;

  /// No description provided for @fieldSumFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Only works for text fields that contain numbers. Values that are not a number are not counted and are marked in the CSV.'**
  String get fieldSumFieldHint;

  /// No description provided for @newFieldSumCsvExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'New: add up numbers from text fields as CSV.'**
  String get newFieldSumCsvExportTooltip;

  /// No description provided for @fieldSumInfo.
  ///
  /// In en, this message translates to:
  /// **'Adds up the number entered in the selected text field of each protocol – for example helper hours. The CSV export contains one file per filling group with total, minimum, maximum, average and median, plus a list of all protocols. Values that are not a number are not counted and are marked there.'**
  String get fieldSumInfo;

  /// No description provided for @statsBasicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How many protocols of a template were filled in during the period.'**
  String get statsBasicSubtitle;

  /// No description provided for @statsBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Counts the protocols of the selected template in the period and shows the total, the average, the busiest weekday and the distribution across the week.'**
  String get statsBasicInfo;

  /// No description provided for @statsFieldAnalysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which values were entered in a field, and how often.'**
  String get statsFieldAnalysisSubtitle;

  /// No description provided for @statsFieldAnalysisInfo.
  ///
  /// In en, this message translates to:
  /// **'Analyses one field of the selected template: how often each value was entered and how the protocols are spread across the months. Fields from earlier versions of the template can be selected as well.'**
  String get statsFieldAnalysisInfo;

  /// No description provided for @statsComparisonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compares two periods of a template.'**
  String get statsComparisonSubtitle;

  /// No description provided for @statsComparisonInfo.
  ///
  /// In en, this message translates to:
  /// **'Choose two periods to compare the number and distribution of the selected template\'s protocols side by side.'**
  String get statsComparisonInfo;

  /// No description provided for @statsFieldValuesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finds protocols in which a field has a specific value.'**
  String get statsFieldValuesSubtitle;

  /// No description provided for @statsFieldValuesInfo.
  ///
  /// In en, this message translates to:
  /// **'Choose a field and a value to find all protocols of the selected template in which this value was entered. The period is optional.'**
  String get statsFieldValuesInfo;

  /// No description provided for @statsFieldCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get statsFieldCardTitle;

  /// No description provided for @statisticsCsvGermanOnly.
  ///
  /// In en, this message translates to:
  /// **'For now, the CSV export is only available in German.'**
  String get statisticsCsvGermanOnly;

  /// No description provided for @statisticsCsvComingSoonChip.
  ///
  /// In en, this message translates to:
  /// **'CSV coming soon'**
  String get statisticsCsvComingSoonChip;

  /// No description provided for @durationCsvExportTab.
  ///
  /// In en, this message translates to:
  /// **'Duration Statistics'**
  String get durationCsvExportTab;

  /// No description provided for @durationCsvExportInfo.
  ///
  /// In en, this message translates to:
  /// **'Calculates the duration between two points in time from the protocol fields, e.g. from status 3 to status 4.'**
  String get durationCsvExportInfo;

  /// No description provided for @durationInfo.
  ///
  /// In en, this message translates to:
  /// **'For both begin and end, choose which field provides the time and which field provides the date. The CSV export contains one file per filling group with total, minimum, maximum, average and median, plus a list of all protocols. Protocols with missing values are not counted and are marked there.'**
  String get durationInfo;

  /// No description provided for @durationMidnightInfo.
  ///
  /// In en, this message translates to:
  /// **'If begin and end take their date from the same field and the end time is earlier than the begin time, the end is on the following day (mission across midnight) – for example, begin at 23:55 and end at 02:10 gives 2:15 h. With different date fields the values are used as entered; if the end is then before the begin, the protocol is not counted.'**
  String get durationMidnightInfo;

  /// No description provided for @durationDifferentDateFieldsHint.
  ///
  /// In en, this message translates to:
  /// **'Begin and end take their date from different fields. If the end is then before the begin – for example alarm at 23:50 and status 4 at 00:10, but with the previous day\'s date – the protocol is not counted. Choose the same date field for begin and end so that missions across midnight are calculated correctly automatically.'**
  String get durationDifferentDateFieldsHint;

  /// No description provided for @newDurationCsvExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'New: evaluate the duration between two points in time as CSV.'**
  String get newDurationCsvExportTooltip;

  /// No description provided for @durationBeginTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get durationBeginTitle;

  /// No description provided for @durationEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get durationEndTitle;

  /// No description provided for @durationTimeFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Time from'**
  String get durationTimeFromLabel;

  /// No description provided for @durationStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get durationStatusLabel;

  /// No description provided for @durationDateFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Date from'**
  String get durationDateFromLabel;

  /// No description provided for @durationSelectFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Choose field'**
  String get durationSelectFieldHint;

  /// No description provided for @durationSelectStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Choose status'**
  String get durationSelectStatusHint;

  /// No description provided for @durationDateOfStatusTimes.
  ///
  /// In en, this message translates to:
  /// **'{field} (date)'**
  String durationDateOfStatusTimes(String field);

  /// No description provided for @durationDateOfAlarm.
  ///
  /// In en, this message translates to:
  /// **'{field} (date of alarm time)'**
  String durationDateOfAlarm(String field);

  /// No description provided for @durationNoTimeFields.
  ///
  /// In en, this message translates to:
  /// **'This template has no fields a time can be read from.'**
  String get durationNoTimeFields;

  /// No description provided for @fieldAnalysisNoFields.
  ///
  /// In en, this message translates to:
  /// **'This template has no fields that can be analyzed.'**
  String get fieldAnalysisNoFields;

  /// No description provided for @fieldSumNoFields.
  ///
  /// In en, this message translates to:
  /// **'This template has no text fields.'**
  String get fieldSumNoFields;

  /// No description provided for @valueSearchNoFields.
  ///
  /// In en, this message translates to:
  /// **'This template has no searchable fields.'**
  String get valueSearchNoFields;

  /// No description provided for @multipleHelperHoursFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Helper hours'**
  String get multipleHelperHoursFieldLabel;

  /// No description provided for @protocolTemplateFieldMultipleHelperHoursInfo.
  ///
  /// In en, this message translates to:
  /// **'Track helper hours here: for each helper a name (optionally picked from the system), plus start and end of their shift. The structure is fixed and cannot be customized.'**
  String get protocolTemplateFieldMultipleHelperHoursInfo;

  /// No description provided for @helperHoursHelperNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get helperHoursHelperNameLabel;

  /// No description provided for @helperHoursSelectPersonButton.
  ///
  /// In en, this message translates to:
  /// **'Select helper'**
  String get helperHoursSelectPersonButton;

  /// No description provided for @helperHoursSelectPersonDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select helper'**
  String get helperHoursSelectPersonDialogTitle;

  /// No description provided for @helperHoursStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get helperHoursStartLabel;

  /// No description provided for @helperHoursEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get helperHoursEndLabel;

  /// No description provided for @helperHoursEntryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Helper hours entry'**
  String get helperHoursEntryDialogTitle;

  /// No description provided for @helperHoursIncompleteEntryError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in helper, start and end completely.'**
  String get helperHoursIncompleteEntryError;

  /// No description provided for @statusTimesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Status times'**
  String get statusTimesFieldLabel;

  /// No description provided for @protocolTemplateFieldStatusTimesInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records the status times of the mission. The following 5 times are always included and cannot be deactivated:'**
  String get protocolTemplateFieldStatusTimesInfo;

  /// No description provided for @statusTimesOptionAlarmzeit.
  ///
  /// In en, this message translates to:
  /// **'Alarm time'**
  String get statusTimesOptionAlarmzeit;

  /// No description provided for @statusTimesOptionDatum.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get statusTimesOptionDatum;

  /// No description provided for @statusTimesLabelStatus3.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get statusTimesLabelStatus3;

  /// No description provided for @statusTimesLabelStatus4.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get statusTimesLabelStatus4;

  /// No description provided for @statusTimesLabelStatus7.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get statusTimesLabelStatus7;

  /// No description provided for @statusTimesLabelStatus8.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get statusTimesLabelStatus8;

  /// No description provided for @statusTimesLabelEinsatzende.
  ///
  /// In en, this message translates to:
  /// **'End of mission'**
  String get statusTimesLabelEinsatzende;

  /// No description provided for @statusTimesReducedMandatoryNotice.
  ///
  /// In en, this message translates to:
  /// **'Handover, scene, transport, destination and end of mission are optional'**
  String get statusTimesReducedMandatoryNotice;

  /// No description provided for @statusTimesOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'This time matches another status time - please check.'**
  String get statusTimesOverlapWarning;

  /// No description provided for @statusTimesClearEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear entry'**
  String get statusTimesClearEntryTooltip;

  /// No description provided for @statusTimesManualEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get statusTimesManualEntryTooltip;

  /// No description provided for @statusTimesConfirmEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get statusTimesConfirmEntryTooltip;

  /// No description provided for @statusTimesExtraStaysMandatoryNotice.
  ///
  /// In en, this message translates to:
  /// **'Note: if alarm time and/or date are activated, they remain mandatory even when the requirement is deactivated (e.g. for a mission abort).'**
  String get statusTimesExtraStaysMandatoryNotice;

  /// No description provided for @helperHoursEndBeforeStartError.
  ///
  /// In en, this message translates to:
  /// **'End must be after start.'**
  String get helperHoursEndBeforeStartError;

  /// No description provided for @templateSettingsAllowSharingLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing'**
  String get templateSettingsAllowSharingLabel;

  /// No description provided for @templateSettingsAllowSharingInfo.
  ///
  /// In en, this message translates to:
  /// **'Approved protocols of this template may be shared with third parties, e.g. hospitals, via a time-limited link with an access code.'**
  String get templateSettingsAllowSharingInfo;

  /// No description provided for @shareProtocol.
  ///
  /// In en, this message translates to:
  /// **'Share protocol'**
  String get shareProtocol;

  /// Explains what a share does
  ///
  /// In en, this message translates to:
  /// **'Creates an identifier and an access code. The protocol can then be downloaded as a PDF for {minutes} minutes, at most {downloads} times.'**
  String shareIntro(int minutes, int downloads);

  /// No description provided for @shareCreate.
  ///
  /// In en, this message translates to:
  /// **'Create share'**
  String get shareCreate;

  /// No description provided for @shareCreateAnother.
  ///
  /// In en, this message translates to:
  /// **'Create another share'**
  String get shareCreateAnother;

  /// No description provided for @shareIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Identifier'**
  String get shareIdentifierLabel;

  /// No description provided for @shareCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Access code'**
  String get shareCodeLabel;

  /// No description provided for @shareLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Retrieval address'**
  String get shareLinkLabel;

  /// No description provided for @shareCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shareCopy;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get shareCopied;

  /// No description provided for @shareCodeSeparateHint.
  ///
  /// In en, this message translates to:
  /// **'Pass on the access code separately from the address, e.g. by phone.'**
  String get shareCodeSeparateHint;

  /// No description provided for @shareCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The access code is only shown on the device that created the share. Revoke this share and create a new one if needed.'**
  String get shareCodeUnavailable;

  /// No description provided for @shareShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get shareShowQr;

  /// No description provided for @shareHideQr.
  ///
  /// In en, this message translates to:
  /// **'Hide QR code'**
  String get shareHideQr;

  /// No description provided for @shareQrHint.
  ///
  /// In en, this message translates to:
  /// **'The QR code contains only the address. The access code is still required.'**
  String get shareQrHint;

  /// Countdown until a share expires
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String shareExpiresIn(String time);

  /// Retrievals left for a share
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No retrievals left} =1{1 retrieval left} other{{count} retrievals left}}'**
  String shareRemainingDownloads(int count);

  /// No description provided for @shareRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get shareRevoke;

  /// No description provided for @shareRevoked.
  ///
  /// In en, this message translates to:
  /// **'Share revoked'**
  String get shareRevoked;

  /// No description provided for @shareClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shareClose;

  /// No description provided for @shareErrorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not enabled on this system.'**
  String get shareErrorDisabled;

  /// No description provided for @shareErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not allowed for this protocol\'s template.'**
  String get shareErrorNotAllowed;

  /// No description provided for @shareErrorNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Only approved protocols can be shared.'**
  String get shareErrorNotApproved;

  /// No description provided for @shareErrorTooMany.
  ///
  /// In en, this message translates to:
  /// **'There are already too many active shares for this protocol. Revoke one to create a new one.'**
  String get shareErrorTooMany;

  /// No description provided for @shareErrorPdfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The signed PDF of this protocol is not available.'**
  String get shareErrorPdfUnavailable;

  /// No description provided for @shareErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to share this protocol.'**
  String get shareErrorForbidden;

  /// No description provided for @shareErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Please try again later.'**
  String get shareErrorNetwork;

  /// No description provided for @shareErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'The share could not be created.'**
  String get shareErrorUnknown;

  /// No description provided for @glasgowComaScaleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Glasgow Coma Scale (GCS)'**
  String get glasgowComaScaleFieldLabel;

  /// No description provided for @protocolTemplateFieldGlasgowComaScaleInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records a series of GCS assessments at different points in time. Each assessment consists of eyes, verbal and motor; the total is calculated automatically. In the PDF the series appears as a chart and table. The structure is fixed and cannot be customised.'**
  String get protocolTemplateFieldGlasgowComaScaleInfo;

  /// No description provided for @gcsAddAssessment.
  ///
  /// In en, this message translates to:
  /// **'Add assessment'**
  String get gcsAddAssessment;

  /// No description provided for @gcsAssessmentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'GCS assessment'**
  String get gcsAssessmentDialogTitle;

  /// No description provided for @gcsNoAssessments.
  ///
  /// In en, this message translates to:
  /// **'No assessments yet'**
  String get gcsNoAssessments;

  /// No description provided for @gcsTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get gcsTimestamp;

  /// No description provided for @gcsSum.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get gcsSum;

  /// No description provided for @gcsShowPediatric.
  ///
  /// In en, this message translates to:
  /// **'Show PGCS'**
  String get gcsShowPediatric;

  /// No description provided for @gcsShowPediatricHint.
  ///
  /// In en, this message translates to:
  /// **'Pediatric Glasgow Coma Scale for children up to 3 years. Only changes the description texts; scores and total stay the same.'**
  String get gcsShowPediatricHint;

  /// No description provided for @gcsEyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Eye opening'**
  String get gcsEyeTitle;

  /// No description provided for @gcsEyeTitlePediatric.
  ///
  /// In en, this message translates to:
  /// **'Eye opening'**
  String get gcsEyeTitlePediatric;

  /// No description provided for @gcsVerbalTitle.
  ///
  /// In en, this message translates to:
  /// **'Best verbal response'**
  String get gcsVerbalTitle;

  /// No description provided for @gcsMotorTitle.
  ///
  /// In en, this message translates to:
  /// **'Best motor response'**
  String get gcsMotorTitle;

  /// No description provided for @gcsInvalidEntry.
  ///
  /// In en, this message translates to:
  /// **'Incomplete or invalid assessment – please edit or delete it.'**
  String get gcsInvalidEntry;

  /// No description provided for @gcsEye4.
  ///
  /// In en, this message translates to:
  /// **'Spontaneous'**
  String get gcsEye4;

  /// No description provided for @gcsEye3.
  ///
  /// In en, this message translates to:
  /// **'To speech'**
  String get gcsEye3;

  /// No description provided for @gcsEye2.
  ///
  /// In en, this message translates to:
  /// **'To pain'**
  String get gcsEye2;

  /// No description provided for @gcsEye1.
  ///
  /// In en, this message translates to:
  /// **'No eye opening'**
  String get gcsEye1;

  /// No description provided for @gcsEyeC.
  ///
  /// In en, this message translates to:
  /// **'not assessable (eyes closed, e.g. due to swelling or dressing)'**
  String get gcsEyeC;

  /// No description provided for @gcsVerbal5.
  ///
  /// In en, this message translates to:
  /// **'converses, oriented'**
  String get gcsVerbal5;

  /// No description provided for @gcsVerbal4.
  ///
  /// In en, this message translates to:
  /// **'converses, disoriented'**
  String get gcsVerbal4;

  /// No description provided for @gcsVerbal3.
  ///
  /// In en, this message translates to:
  /// **'inappropriate words'**
  String get gcsVerbal3;

  /// No description provided for @gcsVerbal2.
  ///
  /// In en, this message translates to:
  /// **'incomprehensible sounds'**
  String get gcsVerbal2;

  /// No description provided for @gcsVerbal1.
  ///
  /// In en, this message translates to:
  /// **'no verbal response'**
  String get gcsVerbal1;

  /// No description provided for @gcsVerbalT.
  ///
  /// In en, this message translates to:
  /// **'not assessable (intubated or tracheostomy)'**
  String get gcsVerbalT;

  /// No description provided for @gcsMotor6.
  ///
  /// In en, this message translates to:
  /// **'Obeys commands'**
  String get gcsMotor6;

  /// No description provided for @gcsMotor5.
  ///
  /// In en, this message translates to:
  /// **'localises pain'**
  String get gcsMotor5;

  /// No description provided for @gcsMotor4.
  ///
  /// In en, this message translates to:
  /// **'withdraws from pain (non-targeted)'**
  String get gcsMotor4;

  /// No description provided for @gcsMotor3.
  ///
  /// In en, this message translates to:
  /// **'flexion synergies'**
  String get gcsMotor3;

  /// No description provided for @gcsMotor2.
  ///
  /// In en, this message translates to:
  /// **'extension synergies'**
  String get gcsMotor2;

  /// No description provided for @gcsMotor1.
  ///
  /// In en, this message translates to:
  /// **'no motor response'**
  String get gcsMotor1;

  /// No description provided for @gcsPedEye3.
  ///
  /// In en, this message translates to:
  /// **'To loud speech'**
  String get gcsPedEye3;

  /// No description provided for @gcsPedEye1.
  ///
  /// In en, this message translates to:
  /// **'Eyes do not open'**
  String get gcsPedEye1;

  /// No description provided for @gcsPedVerbal5.
  ///
  /// In en, this message translates to:
  /// **'converses, coordinated conversation'**
  String get gcsPedVerbal5;

  /// No description provided for @gcsPedVerbal4.
  ///
  /// In en, this message translates to:
  /// **'babbles, prattles'**
  String get gcsPedVerbal4;

  /// No description provided for @gcsPedVerbal3.
  ///
  /// In en, this message translates to:
  /// **'cries, but consolable'**
  String get gcsPedVerbal3;

  /// No description provided for @gcsPedVerbal2.
  ///
  /// In en, this message translates to:
  /// **'cries, inconsolable'**
  String get gcsPedVerbal2;

  /// No description provided for @gcsPedVerbal1.
  ///
  /// In en, this message translates to:
  /// **'no verbal response'**
  String get gcsPedVerbal1;

  /// No description provided for @gcsPedMotor6.
  ///
  /// In en, this message translates to:
  /// **'Spontaneous movement'**
  String get gcsPedMotor6;

  /// No description provided for @gcsIncompleteEntryError.
  ///
  /// In en, this message translates to:
  /// **'Please select eyes, verbal and motor.'**
  String get gcsIncompleteEntryError;

  /// No description provided for @ventilationFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Ventilation'**
  String get ventilationFieldLabel;

  /// No description provided for @protocolTemplateFieldVentilationInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records the course of the ventilator settings. Create the modes as they are named on your devices and select the parameters recorded for each mode. Units and limits are fixed. In the PDF, the course appears as a table.'**
  String get protocolTemplateFieldVentilationInfo;

  /// No description provided for @ventilationPinspHint.
  ///
  /// In en, this message translates to:
  /// **'Pinsp absolute and ΔPinsp above PEEP are mutually exclusive per mode, depending on how the device sets the inspiratory pressure.'**
  String get ventilationPinspHint;

  /// No description provided for @ventilationGroupTiming.
  ///
  /// In en, this message translates to:
  /// **'Rate & times'**
  String get ventilationGroupTiming;

  /// No description provided for @ventilationGroupVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume & flow'**
  String get ventilationGroupVolume;

  /// No description provided for @ventilationGroupPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressures'**
  String get ventilationGroupPressure;

  /// No description provided for @ventilationGroupOxygen.
  ///
  /// In en, this message translates to:
  /// **'Oxygen'**
  String get ventilationGroupOxygen;

  /// No description provided for @ventilationGroupHfo.
  ///
  /// In en, this message translates to:
  /// **'High frequency (HFO)'**
  String get ventilationGroupHfo;

  /// No description provided for @ventilationModeName.
  ///
  /// In en, this message translates to:
  /// **'Mode name (as on the device)'**
  String get ventilationModeName;

  /// No description provided for @ventilationAddMode.
  ///
  /// In en, this message translates to:
  /// **'Add mode'**
  String get ventilationAddMode;

  /// No description provided for @ventilationApplyDevicePreset.
  ///
  /// In en, this message translates to:
  /// **'Apply modes from device'**
  String get ventilationApplyDevicePreset;

  /// No description provided for @ventilationDevicePresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose device template'**
  String get ventilationDevicePresetTitle;

  /// No description provided for @ventilationDevicePresetInfo.
  ///
  /// In en, this message translates to:
  /// **'The modes are added and can be adjusted freely afterwards. Mode names that already exist are skipped.'**
  String get ventilationDevicePresetInfo;

  /// No description provided for @ventilationDeleteModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove mode?'**
  String get ventilationDeleteModeTitle;

  /// No description provided for @ventilationDeleteModeContent.
  ///
  /// In en, this message translates to:
  /// **'The mode and its parameter selection will be removed from the template.'**
  String get ventilationDeleteModeContent;

  /// No description provided for @ventilationNoModesError.
  ///
  /// In en, this message translates to:
  /// **'At least one mode is required.'**
  String get ventilationNoModesError;

  /// No description provided for @ventilationModeEmptyNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a mode name.'**
  String get ventilationModeEmptyNameError;

  /// No description provided for @ventilationModeDuplicateNameError.
  ///
  /// In en, this message translates to:
  /// **'This mode name is already in use.'**
  String get ventilationModeDuplicateNameError;

  /// No description provided for @ventilationModeNoParametersError.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one parameter.'**
  String get ventilationModeNoParametersError;

  /// No description provided for @ventilationModeInvalidParametersError.
  ///
  /// In en, this message translates to:
  /// **'Invalid parameter selection, please check.'**
  String get ventilationModeInvalidParametersError;

  /// No description provided for @ventilationAddSetting.
  ///
  /// In en, this message translates to:
  /// **'Add setting'**
  String get ventilationAddSetting;

  /// No description provided for @ventilationSettingDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Ventilator setting'**
  String get ventilationSettingDialogTitle;

  /// No description provided for @ventilationNoSettings.
  ///
  /// In en, this message translates to:
  /// **'No settings recorded yet'**
  String get ventilationNoSettings;

  /// No description provided for @ventilationTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get ventilationTimestamp;

  /// No description provided for @ventilationMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get ventilationMode;

  /// No description provided for @ventilationSelectModeHint.
  ///
  /// In en, this message translates to:
  /// **'Please select the mode first.'**
  String get ventilationSelectModeHint;

  /// No description provided for @ventilationUseLastSetting.
  ///
  /// In en, this message translates to:
  /// **'Use last setting'**
  String get ventilationUseLastSetting;

  /// No description provided for @ventilationApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get ventilationApply;

  /// No description provided for @ventilationInvalidEntry.
  ///
  /// In en, this message translates to:
  /// **'Invalid entry (e.g. mode no longer in the template) – please edit or delete.'**
  String get ventilationInvalidEntry;

  /// No description provided for @ventilationModeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please select a mode.'**
  String get ventilationModeRequiredError;

  /// No description provided for @ventilationInvalidValuesError.
  ///
  /// In en, this message translates to:
  /// **'Please correct the highlighted values.'**
  String get ventilationInvalidValuesError;

  /// No description provided for @ventilationIeFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Format a:b, e.g. 1:2 or 1:1.5'**
  String get ventilationIeFormatHint;

  /// Shown in the ventilation dialog when an entry's mode was removed from the template
  ///
  /// In en, this message translates to:
  /// **'The previous mode \"{mode}\" no longer exists in the template. Please select a mode.'**
  String ventilationModeMissingFromTemplate(String mode);

  /// No description provided for @ventilationVtConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Vt below 1 ml'**
  String get ventilationVtConfirmTitle;

  /// Confirmation when a tidal volume below 1 ml is entered
  ///
  /// In en, this message translates to:
  /// **'Is {value} really in ml? Some devices display Vt in litres (then enter e.g. 450 instead of 0.45). Values below 1 ml are possible in premature infants.'**
  String ventilationVtConfirmContent(String value);

  /// No description provided for @ventilationVtConfirmKeep.
  ///
  /// In en, this message translates to:
  /// **'Yes, value in ml'**
  String get ventilationVtConfirmKeep;

  /// No description provided for @ventilationVtConfirmCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get ventilationVtConfirmCorrect;

  /// No description provided for @ventParamAf.
  ///
  /// In en, this message translates to:
  /// **'AF (respiratory rate)'**
  String get ventParamAf;

  /// No description provided for @ventParamVt.
  ///
  /// In en, this message translates to:
  /// **'Vt'**
  String get ventParamVt;

  /// No description provided for @ventParamTi.
  ///
  /// In en, this message translates to:
  /// **'Ti (T high)'**
  String get ventParamTi;

  /// No description provided for @ventParamTe.
  ///
  /// In en, this message translates to:
  /// **'Te (T low)'**
  String get ventParamTe;

  /// No description provided for @ventParamIe.
  ///
  /// In en, this message translates to:
  /// **'I:E'**
  String get ventParamIe;

  /// No description provided for @ventParamFio2.
  ///
  /// In en, this message translates to:
  /// **'FiO2'**
  String get ventParamFio2;

  /// No description provided for @ventParamPeep.
  ///
  /// In en, this message translates to:
  /// **'PEEP (P low)'**
  String get ventParamPeep;

  /// No description provided for @ventParamPinsp.
  ///
  /// In en, this message translates to:
  /// **'Pinsp absolute (P high, IPAP)'**
  String get ventParamPinsp;

  /// No description provided for @ventParamDeltaPinsp.
  ///
  /// In en, this message translates to:
  /// **'ΔPinsp above PEEP (ΔPcontrol)'**
  String get ventParamDeltaPinsp;

  /// No description provided for @ventParamDeltaPsupp.
  ///
  /// In en, this message translates to:
  /// **'ΔPsupp above PEEP (ASB, PS)'**
  String get ventParamDeltaPsupp;

  /// No description provided for @ventParamPmax.
  ///
  /// In en, this message translates to:
  /// **'Pmax (Plimit, Paw high)'**
  String get ventParamPmax;

  /// No description provided for @ventParamFlow.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get ventParamFlow;

  /// No description provided for @ventParamFhf.
  ///
  /// In en, this message translates to:
  /// **'fHF (HFO frequency)'**
  String get ventParamFhf;

  /// No description provided for @ventParamAmplitude.
  ///
  /// In en, this message translates to:
  /// **'Amplitude (HFO)'**
  String get ventParamAmplitude;

  /// No description provided for @ventParamMap.
  ///
  /// In en, this message translates to:
  /// **'MAP (mean airway pressure)'**
  String get ventParamMap;

  /// No description provided for @vascularAccessFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Vascular access'**
  String get vascularAccessFieldLabel;

  /// No description provided for @protocolTemplateFieldVascularAccessInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records all vascular accesses in place, one entry per access. Access types, sites and limits come from a fixed catalog. In the PDF, the accesses appear as a table.'**
  String get protocolTemplateFieldVascularAccessInfo;

  /// No description provided for @vascularAccessAllowedTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Offered access types'**
  String get vascularAccessAllowedTypesTitle;

  /// No description provided for @vascularAccessAllowedTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Without a selection, all access types are offered.'**
  String get vascularAccessAllowedTypesHint;

  /// No description provided for @vascularAccessCatalogMissing.
  ///
  /// In en, this message translates to:
  /// **'The vascular access catalog has not been loaded on this device yet. It is loaded automatically once the protocol overview has been opened online.'**
  String get vascularAccessCatalogMissing;

  /// No description provided for @vascularAccessAdd.
  ///
  /// In en, this message translates to:
  /// **'Add access'**
  String get vascularAccessAdd;

  /// No description provided for @vascularAccessDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Vascular access'**
  String get vascularAccessDialogTitle;

  /// No description provided for @vascularAccessNone.
  ///
  /// In en, this message translates to:
  /// **'No accesses documented yet'**
  String get vascularAccessNone;

  /// No description provided for @vascularAccessInvalidEntry.
  ///
  /// In en, this message translates to:
  /// **'Invalid entry – please edit or delete.'**
  String get vascularAccessInvalidEntry;

  /// No description provided for @vascularAccessUnknownType.
  ///
  /// In en, this message translates to:
  /// **'Unknown access type'**
  String get vascularAccessUnknownType;

  /// No description provided for @vascularAccessUnknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown site'**
  String get vascularAccessUnknownLocation;

  /// No description provided for @vascularAccessSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get vascularAccessSide;

  /// No description provided for @vascularAccessFunctioningLumens.
  ///
  /// In en, this message translates to:
  /// **'of which functioning'**
  String get vascularAccessFunctioningLumens;

  /// No description provided for @vascularAccessNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get vascularAccessNow;

  /// No description provided for @vascularAccessPlacedNotSet.
  ///
  /// In en, this message translates to:
  /// **'not specified'**
  String get vascularAccessPlacedNotSet;

  /// No description provided for @vascularAccessApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get vascularAccessApply;

  /// No description provided for @vascularAccessTypeLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select access type and site.'**
  String get vascularAccessTypeLocationRequired;

  /// No description provided for @vascularAccessInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Please correct the highlighted values.'**
  String get vascularAccessInvalidValues;

  /// No description provided for @vascularAccessFunctioningTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Must not exceed the number of lumens.'**
  String get vascularAccessFunctioningTooHigh;

  /// No description provided for @vascularAccessSelectTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Please select the access type first.'**
  String get vascularAccessSelectTypeHint;

  /// No description provided for @vascularAccessChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get vascularAccessChange;

  /// No description provided for @vascularAccessAllowAllTypes.
  ///
  /// In en, this message translates to:
  /// **'Allow all access types'**
  String get vascularAccessAllowAllTypes;

  /// No description provided for @vascularAccessGroupVenous.
  ///
  /// In en, this message translates to:
  /// **'Venous'**
  String get vascularAccessGroupVenous;

  /// No description provided for @vascularAccessGroupArterial.
  ///
  /// In en, this message translates to:
  /// **'Arterial'**
  String get vascularAccessGroupArterial;

  /// No description provided for @vascularAccessGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vascularAccessGroupOther;

  /// No description provided for @vascularAccessTypePvc.
  ///
  /// In en, this message translates to:
  /// **'Peripheral venous catheter'**
  String get vascularAccessTypePvc;

  /// No description provided for @vascularAccessTypeMidline.
  ///
  /// In en, this message translates to:
  /// **'Midline catheter'**
  String get vascularAccessTypeMidline;

  /// No description provided for @vascularAccessTypeIo.
  ///
  /// In en, this message translates to:
  /// **'Intraosseous access'**
  String get vascularAccessTypeIo;

  /// No description provided for @vascularAccessTypeArterial.
  ///
  /// In en, this message translates to:
  /// **'Arterial line'**
  String get vascularAccessTypeArterial;

  /// No description provided for @vascularAccessTypeCvc.
  ///
  /// In en, this message translates to:
  /// **'Central venous catheter'**
  String get vascularAccessTypeCvc;

  /// No description provided for @vascularAccessTypePicc.
  ///
  /// In en, this message translates to:
  /// **'PICC'**
  String get vascularAccessTypePicc;

  /// No description provided for @vascularAccessTypeDialysis.
  ///
  /// In en, this message translates to:
  /// **'Dialysis catheter'**
  String get vascularAccessTypeDialysis;

  /// No description provided for @vascularAccessTypePort.
  ///
  /// In en, this message translates to:
  /// **'Implanted port'**
  String get vascularAccessTypePort;

  /// No description provided for @vascularAccessTypeVenousSheath.
  ///
  /// In en, this message translates to:
  /// **'Venous sheath / rapid infusion catheter'**
  String get vascularAccessTypeVenousSheath;

  /// No description provided for @vascularAccessTypeArterialSheath.
  ///
  /// In en, this message translates to:
  /// **'Arterial sheath'**
  String get vascularAccessTypeArterialSheath;

  /// No description provided for @vascularAccessTypeUvc.
  ///
  /// In en, this message translates to:
  /// **'Umbilical venous catheter'**
  String get vascularAccessTypeUvc;

  /// No description provided for @vascularAccessTypeUac.
  ///
  /// In en, this message translates to:
  /// **'Umbilical arterial catheter'**
  String get vascularAccessTypeUac;

  /// No description provided for @vascularAccessLocationDorsalHand.
  ///
  /// In en, this message translates to:
  /// **'Dorsum of hand'**
  String get vascularAccessLocationDorsalHand;

  /// No description provided for @vascularAccessLocationForearm.
  ///
  /// In en, this message translates to:
  /// **'Forearm'**
  String get vascularAccessLocationForearm;

  /// No description provided for @vascularAccessLocationAntecubital.
  ///
  /// In en, this message translates to:
  /// **'Antecubital fossa'**
  String get vascularAccessLocationAntecubital;

  /// No description provided for @vascularAccessLocationUpperArm.
  ///
  /// In en, this message translates to:
  /// **'Upper arm'**
  String get vascularAccessLocationUpperArm;

  /// No description provided for @vascularAccessLocationDorsalFoot.
  ///
  /// In en, this message translates to:
  /// **'Dorsum of foot'**
  String get vascularAccessLocationDorsalFoot;

  /// No description provided for @vascularAccessLocationGreatSaphenousVein.
  ///
  /// In en, this message translates to:
  /// **'Great saphenous vein'**
  String get vascularAccessLocationGreatSaphenousVein;

  /// No description provided for @vascularAccessLocationExternalJugularVein.
  ///
  /// In en, this message translates to:
  /// **'External jugular vein'**
  String get vascularAccessLocationExternalJugularVein;

  /// No description provided for @vascularAccessLocationScalpVein.
  ///
  /// In en, this message translates to:
  /// **'Scalp vein'**
  String get vascularAccessLocationScalpVein;

  /// No description provided for @vascularAccessLocationBasilicVein.
  ///
  /// In en, this message translates to:
  /// **'Basilic vein'**
  String get vascularAccessLocationBasilicVein;

  /// No description provided for @vascularAccessLocationCephalicVein.
  ///
  /// In en, this message translates to:
  /// **'Cephalic vein'**
  String get vascularAccessLocationCephalicVein;

  /// No description provided for @vascularAccessLocationBrachialVein.
  ///
  /// In en, this message translates to:
  /// **'Brachial vein'**
  String get vascularAccessLocationBrachialVein;

  /// No description provided for @vascularAccessLocationAxillaryVein.
  ///
  /// In en, this message translates to:
  /// **'Axillary vein'**
  String get vascularAccessLocationAxillaryVein;

  /// No description provided for @vascularAccessLocationPoplitealVein.
  ///
  /// In en, this message translates to:
  /// **'Popliteal vein'**
  String get vascularAccessLocationPoplitealVein;

  /// No description provided for @vascularAccessLocationInternalJugularVein.
  ///
  /// In en, this message translates to:
  /// **'Internal jugular vein'**
  String get vascularAccessLocationInternalJugularVein;

  /// No description provided for @vascularAccessLocationSubclavianVein.
  ///
  /// In en, this message translates to:
  /// **'Subclavian vein'**
  String get vascularAccessLocationSubclavianVein;

  /// No description provided for @vascularAccessLocationFemoralVein.
  ///
  /// In en, this message translates to:
  /// **'Femoral vein'**
  String get vascularAccessLocationFemoralVein;

  /// No description provided for @vascularAccessLocationBrachiocephalicVein.
  ///
  /// In en, this message translates to:
  /// **'Brachiocephalic vein'**
  String get vascularAccessLocationBrachiocephalicVein;

  /// No description provided for @vascularAccessLocationProximalTibia.
  ///
  /// In en, this message translates to:
  /// **'Proximal tibia'**
  String get vascularAccessLocationProximalTibia;

  /// No description provided for @vascularAccessLocationDistalTibia.
  ///
  /// In en, this message translates to:
  /// **'Distal tibia'**
  String get vascularAccessLocationDistalTibia;

  /// No description provided for @vascularAccessLocationProximalHumerus.
  ///
  /// In en, this message translates to:
  /// **'Proximal humerus'**
  String get vascularAccessLocationProximalHumerus;

  /// No description provided for @vascularAccessLocationDistalFemur.
  ///
  /// In en, this message translates to:
  /// **'Distal femur'**
  String get vascularAccessLocationDistalFemur;

  /// No description provided for @vascularAccessLocationIliacCrest.
  ///
  /// In en, this message translates to:
  /// **'Iliac crest'**
  String get vascularAccessLocationIliacCrest;

  /// No description provided for @vascularAccessLocationSternum.
  ///
  /// In en, this message translates to:
  /// **'Sternum'**
  String get vascularAccessLocationSternum;

  /// No description provided for @vascularAccessLocationRadialArtery.
  ///
  /// In en, this message translates to:
  /// **'Radial artery'**
  String get vascularAccessLocationRadialArtery;

  /// No description provided for @vascularAccessLocationUlnarArtery.
  ///
  /// In en, this message translates to:
  /// **'Ulnar artery'**
  String get vascularAccessLocationUlnarArtery;

  /// No description provided for @vascularAccessLocationBrachialArtery.
  ///
  /// In en, this message translates to:
  /// **'Brachial artery'**
  String get vascularAccessLocationBrachialArtery;

  /// No description provided for @vascularAccessLocationAxillaryArtery.
  ///
  /// In en, this message translates to:
  /// **'Axillary artery'**
  String get vascularAccessLocationAxillaryArtery;

  /// No description provided for @vascularAccessLocationFemoralArtery.
  ///
  /// In en, this message translates to:
  /// **'Femoral artery'**
  String get vascularAccessLocationFemoralArtery;

  /// No description provided for @vascularAccessLocationDorsalisPedisArtery.
  ///
  /// In en, this message translates to:
  /// **'Dorsalis pedis artery'**
  String get vascularAccessLocationDorsalisPedisArtery;

  /// No description provided for @vascularAccessLocationPosteriorTibialArtery.
  ///
  /// In en, this message translates to:
  /// **'Posterior tibial artery'**
  String get vascularAccessLocationPosteriorTibialArtery;

  /// No description provided for @vascularAccessLocationSuperficialTemporalArtery.
  ///
  /// In en, this message translates to:
  /// **'Superficial temporal artery'**
  String get vascularAccessLocationSuperficialTemporalArtery;

  /// No description provided for @vascularAccessLocationChestWall.
  ///
  /// In en, this message translates to:
  /// **'Chest wall'**
  String get vascularAccessLocationChestWall;

  /// No description provided for @vascularAccessLocationUmbilicus.
  ///
  /// In en, this message translates to:
  /// **'Umbilicus'**
  String get vascularAccessLocationUmbilicus;

  /// No description provided for @vascularAccessSideLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get vascularAccessSideLeft;

  /// No description provided for @vascularAccessSideRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get vascularAccessSideRight;

  /// No description provided for @vascularAccessColumnType.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get vascularAccessColumnType;

  /// No description provided for @vascularAccessColumnLocation.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get vascularAccessColumnLocation;

  /// No description provided for @vascularAccessColumnSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get vascularAccessColumnSize;

  /// No description provided for @vascularAccessColumnLumens.
  ///
  /// In en, this message translates to:
  /// **'Lumens'**
  String get vascularAccessColumnLumens;

  /// No description provided for @vascularAccessColumnDepth.
  ///
  /// In en, this message translates to:
  /// **'Insertion depth'**
  String get vascularAccessColumnDepth;

  /// No description provided for @vascularAccessColumnPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get vascularAccessColumnPlaced;

  /// No description provided for @vascularAccessColumnNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vascularAccessColumnNotes;

  /// No description provided for @vascularAccessFunctioning.
  ///
  /// In en, this message translates to:
  /// **'functioning'**
  String get vascularAccessFunctioning;

  /// No description provided for @vascularAccessNoteCatecholamines.
  ///
  /// In en, this message translates to:
  /// **'Catecholamines'**
  String get vascularAccessNoteCatecholamines;

  /// No description provided for @vascularAccessNoteIbp.
  ///
  /// In en, this message translates to:
  /// **'Invasive blood pressure'**
  String get vascularAccessNoteIbp;

  /// No description provided for @vascularAccessNotePortNeedle.
  ///
  /// In en, this message translates to:
  /// **'Port needle in place'**
  String get vascularAccessNotePortNeedle;

  /// No description provided for @vascularAccessNotePositionVerified.
  ///
  /// In en, this message translates to:
  /// **'Position verified'**
  String get vascularAccessNotePositionVerified;

  /// No description provided for @vascularAccessNoteLimitedAsepsis.
  ///
  /// In en, this message translates to:
  /// **'Limited asepsis'**
  String get vascularAccessNoteLimitedAsepsis;

  /// No description provided for @vascularAccessNoteMalfunction.
  ///
  /// In en, this message translates to:
  /// **'Not functioning'**
  String get vascularAccessNoteMalfunction;

  /// No description provided for @vascularAccessNoteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed/dislodged'**
  String get vascularAccessNoteRemoved;

  /// No description provided for @vascularAccessHintAdultsOnly.
  ///
  /// In en, this message translates to:
  /// **'Adults only'**
  String get vascularAccessHintAdultsOnly;

  /// No description provided for @bloodGasFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood gas analysis'**
  String get bloodGasFieldLabel;

  /// No description provided for @protocolTemplateFieldBloodGasInfo.
  ///
  /// In en, this message translates to:
  /// **'This field records blood gas analyses, one entry per sample. Parameters, units and limits come from a fixed catalog. In the PDF, the samples appear as a table.'**
  String get protocolTemplateFieldBloodGasInfo;

  /// No description provided for @bloodGasParametersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offered parameters'**
  String get bloodGasParametersTitle;

  /// No description provided for @bloodGasParametersHint.
  ///
  /// In en, this message translates to:
  /// **'Without a selection, all parameters are offered.'**
  String get bloodGasParametersHint;

  /// No description provided for @bloodGasAllowAllParameters.
  ///
  /// In en, this message translates to:
  /// **'Offer all parameters'**
  String get bloodGasAllowAllParameters;

  /// No description provided for @bloodGasChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get bloodGasChange;

  /// No description provided for @bloodGasClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get bloodGasClearSelection;

  /// No description provided for @bloodGasUnitPreselection.
  ///
  /// In en, this message translates to:
  /// **'Preselected unit'**
  String get bloodGasUnitPreselection;

  /// No description provided for @bloodGasUnitDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get bloodGasUnitDefault;

  /// No description provided for @bloodGasUnitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose unit (the value is not converted)'**
  String get bloodGasUnitTooltip;

  /// No description provided for @bloodGasUnknownParametersTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown parameters'**
  String get bloodGasUnknownParametersTitle;

  /// No description provided for @bloodGasCatalogMissing.
  ///
  /// In en, this message translates to:
  /// **'The blood gas catalog has not been loaded on this device yet. It is loaded automatically once the protocol overview has been opened online.'**
  String get bloodGasCatalogMissing;

  /// No description provided for @bloodGasAdd.
  ///
  /// In en, this message translates to:
  /// **'Add sample'**
  String get bloodGasAdd;

  /// No description provided for @bloodGasDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood gas analysis'**
  String get bloodGasDialogTitle;

  /// No description provided for @bloodGasNone.
  ///
  /// In en, this message translates to:
  /// **'No samples documented yet'**
  String get bloodGasNone;

  /// No description provided for @bloodGasInvalidEntry.
  ///
  /// In en, this message translates to:
  /// **'Invalid entry – please edit or delete.'**
  String get bloodGasInvalidEntry;

  /// No description provided for @bloodGasTemperatureCorrected.
  ///
  /// In en, this message translates to:
  /// **'Values temperature-corrected'**
  String get bloodGasTemperatureCorrected;

  /// No description provided for @bloodGasTemperatureCorrectedHint.
  ///
  /// In en, this message translates to:
  /// **'Only possible with patient temperature.'**
  String get bloodGasTemperatureCorrectedHint;

  /// No description provided for @bloodGasMeasuredValueRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one measured value required'**
  String get bloodGasMeasuredValueRequired;

  /// No description provided for @bloodGasSampleTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select the sample type.'**
  String get bloodGasSampleTypeRequired;

  /// No description provided for @bloodGasInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Please correct the highlighted values.'**
  String get bloodGasInvalidValues;

  /// No description provided for @bloodGasComparatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Value outside the measuring range: tap for < or >'**
  String get bloodGasComparatorTooltip;

  /// No description provided for @bloodGasUnknownValuesHint.
  ///
  /// In en, this message translates to:
  /// **'Values unknown to the catalog, they are kept unchanged:'**
  String get bloodGasUnknownValuesHint;

  /// No description provided for @bloodGasNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get bloodGasNow;

  /// No description provided for @bloodGasApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get bloodGasApply;

  /// No description provided for @bloodGasParameterTemperature.
  ///
  /// In en, this message translates to:
  /// **'Patient temperature'**
  String get bloodGasParameterTemperature;

  /// No description provided for @bloodGasParameterFio2.
  ///
  /// In en, this message translates to:
  /// **'FiO2'**
  String get bloodGasParameterFio2;

  /// No description provided for @bloodGasParameterO2Flow.
  ///
  /// In en, this message translates to:
  /// **'O2 flow'**
  String get bloodGasParameterO2Flow;

  /// No description provided for @bloodGasParameterPh.
  ///
  /// In en, this message translates to:
  /// **'pH'**
  String get bloodGasParameterPh;

  /// No description provided for @bloodGasParameterPco2.
  ///
  /// In en, this message translates to:
  /// **'pCO2'**
  String get bloodGasParameterPco2;

  /// No description provided for @bloodGasParameterPo2.
  ///
  /// In en, this message translates to:
  /// **'pO2'**
  String get bloodGasParameterPo2;

  /// No description provided for @bloodGasParameterHco3.
  ///
  /// In en, this message translates to:
  /// **'HCO3- (actual)'**
  String get bloodGasParameterHco3;

  /// No description provided for @bloodGasParameterHco3Std.
  ///
  /// In en, this message translates to:
  /// **'HCO3- (standard)'**
  String get bloodGasParameterHco3Std;

  /// No description provided for @bloodGasParameterTco2.
  ///
  /// In en, this message translates to:
  /// **'TCO2'**
  String get bloodGasParameterTco2;

  /// No description provided for @bloodGasParameterBeB.
  ///
  /// In en, this message translates to:
  /// **'BE (blood)'**
  String get bloodGasParameterBeB;

  /// No description provided for @bloodGasParameterBeEcf.
  ///
  /// In en, this message translates to:
  /// **'BE (ecf)'**
  String get bloodGasParameterBeEcf;

  /// No description provided for @bloodGasParameterAnionGap.
  ///
  /// In en, this message translates to:
  /// **'Anion gap'**
  String get bloodGasParameterAnionGap;

  /// No description provided for @bloodGasParameterSo2.
  ///
  /// In en, this message translates to:
  /// **'sO2'**
  String get bloodGasParameterSo2;

  /// No description provided for @bloodGasParameterO2hb.
  ///
  /// In en, this message translates to:
  /// **'O2Hb'**
  String get bloodGasParameterO2hb;

  /// No description provided for @bloodGasParameterHhb.
  ///
  /// In en, this message translates to:
  /// **'HHb'**
  String get bloodGasParameterHhb;

  /// No description provided for @bloodGasParameterCohb.
  ///
  /// In en, this message translates to:
  /// **'COHb'**
  String get bloodGasParameterCohb;

  /// No description provided for @bloodGasParameterMethb.
  ///
  /// In en, this message translates to:
  /// **'MetHb'**
  String get bloodGasParameterMethb;

  /// No description provided for @bloodGasParameterHbf.
  ///
  /// In en, this message translates to:
  /// **'HbF'**
  String get bloodGasParameterHbf;

  /// No description provided for @bloodGasParameterHb.
  ///
  /// In en, this message translates to:
  /// **'Hb'**
  String get bloodGasParameterHb;

  /// No description provided for @bloodGasParameterHct.
  ///
  /// In en, this message translates to:
  /// **'Hct'**
  String get bloodGasParameterHct;

  /// No description provided for @bloodGasParameterNa.
  ///
  /// In en, this message translates to:
  /// **'Na+'**
  String get bloodGasParameterNa;

  /// No description provided for @bloodGasParameterK.
  ///
  /// In en, this message translates to:
  /// **'K+'**
  String get bloodGasParameterK;

  /// No description provided for @bloodGasParameterCl.
  ///
  /// In en, this message translates to:
  /// **'Cl-'**
  String get bloodGasParameterCl;

  /// No description provided for @bloodGasParameterIca.
  ///
  /// In en, this message translates to:
  /// **'Ca2+ (ionized)'**
  String get bloodGasParameterIca;

  /// No description provided for @bloodGasParameterGlucose.
  ///
  /// In en, this message translates to:
  /// **'Glucose'**
  String get bloodGasParameterGlucose;

  /// No description provided for @bloodGasParameterLactate.
  ///
  /// In en, this message translates to:
  /// **'Lactate'**
  String get bloodGasParameterLactate;

  /// No description provided for @bloodGasParameterBilirubin.
  ///
  /// In en, this message translates to:
  /// **'Bilirubin'**
  String get bloodGasParameterBilirubin;

  /// No description provided for @bloodGasParameterCreatinine.
  ///
  /// In en, this message translates to:
  /// **'Creatinine'**
  String get bloodGasParameterCreatinine;

  /// No description provided for @bloodGasParameterUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea'**
  String get bloodGasParameterUrea;

  /// No description provided for @bloodGasParameterBun.
  ///
  /// In en, this message translates to:
  /// **'BUN'**
  String get bloodGasParameterBun;

  /// No description provided for @bloodGasGroupContext.
  ///
  /// In en, this message translates to:
  /// **'Sampling conditions'**
  String get bloodGasGroupContext;

  /// No description provided for @bloodGasGroupAcidBase.
  ///
  /// In en, this message translates to:
  /// **'Acid-base'**
  String get bloodGasGroupAcidBase;

  /// No description provided for @bloodGasGroupOximetry.
  ///
  /// In en, this message translates to:
  /// **'Oximetry'**
  String get bloodGasGroupOximetry;

  /// No description provided for @bloodGasGroupElectrolytes.
  ///
  /// In en, this message translates to:
  /// **'Electrolytes'**
  String get bloodGasGroupElectrolytes;

  /// No description provided for @bloodGasGroupMetabolites.
  ///
  /// In en, this message translates to:
  /// **'Metabolites'**
  String get bloodGasGroupMetabolites;

  /// No description provided for @bloodGasGroupRenal.
  ///
  /// In en, this message translates to:
  /// **'Renal function'**
  String get bloodGasGroupRenal;

  /// No description provided for @bloodGasSampleArterial.
  ///
  /// In en, this message translates to:
  /// **'Arterial'**
  String get bloodGasSampleArterial;

  /// No description provided for @bloodGasSampleVenous.
  ///
  /// In en, this message translates to:
  /// **'Venous'**
  String get bloodGasSampleVenous;

  /// No description provided for @bloodGasSampleCapillary.
  ///
  /// In en, this message translates to:
  /// **'Capillary'**
  String get bloodGasSampleCapillary;

  /// No description provided for @bloodGasSampleCentralVenous.
  ///
  /// In en, this message translates to:
  /// **'Central venous'**
  String get bloodGasSampleCentralVenous;

  /// No description provided for @bloodGasSampleMixedVenous.
  ///
  /// In en, this message translates to:
  /// **'Mixed venous'**
  String get bloodGasSampleMixedVenous;

  /// No description provided for @bloodGasSampleUmbilicalArterial.
  ///
  /// In en, this message translates to:
  /// **'Umbilical cord, arterial'**
  String get bloodGasSampleUmbilicalArterial;

  /// No description provided for @bloodGasSampleUmbilicalVenous.
  ///
  /// In en, this message translates to:
  /// **'Umbilical cord, venous'**
  String get bloodGasSampleUmbilicalVenous;

  /// No description provided for @bloodGasSampleEcmoPreOxygenator.
  ///
  /// In en, this message translates to:
  /// **'ECMO pre-oxygenator'**
  String get bloodGasSampleEcmoPreOxygenator;

  /// No description provided for @bloodGasSampleEcmoPostOxygenator.
  ///
  /// In en, this message translates to:
  /// **'ECMO post-oxygenator'**
  String get bloodGasSampleEcmoPostOxygenator;

  /// No description provided for @bloodGasO2RoomAir.
  ///
  /// In en, this message translates to:
  /// **'Room air'**
  String get bloodGasO2RoomAir;

  /// No description provided for @bloodGasO2NasalCannula.
  ///
  /// In en, this message translates to:
  /// **'Nasal cannula'**
  String get bloodGasO2NasalCannula;

  /// No description provided for @bloodGasO2Mask.
  ///
  /// In en, this message translates to:
  /// **'Mask'**
  String get bloodGasO2Mask;

  /// No description provided for @bloodGasO2NonRebreather.
  ///
  /// In en, this message translates to:
  /// **'Non-rebreather mask'**
  String get bloodGasO2NonRebreather;

  /// No description provided for @bloodGasO2HighFlow.
  ///
  /// In en, this message translates to:
  /// **'High flow'**
  String get bloodGasO2HighFlow;

  /// No description provided for @bloodGasO2Niv.
  ///
  /// In en, this message translates to:
  /// **'NIV/CPAP'**
  String get bloodGasO2Niv;

  /// No description provided for @bloodGasO2Invasive.
  ///
  /// In en, this message translates to:
  /// **'Invasive ventilation'**
  String get bloodGasO2Invasive;

  /// No description provided for @bloodGasColumnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bloodGasColumnTime;

  /// No description provided for @bloodGasColumnSampleType.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get bloodGasColumnSampleType;

  /// No description provided for @bloodGasColumnOxygenDelivery.
  ///
  /// In en, this message translates to:
  /// **'O2 delivery'**
  String get bloodGasColumnOxygenDelivery;

  /// No description provided for @bloodGasCorrectedShort.
  ///
  /// In en, this message translates to:
  /// **'(corr.)'**
  String get bloodGasCorrectedShort;

  /// No description provided for @bloodGasLegendCorrected.
  ///
  /// In en, this message translates to:
  /// **'(corr.) = values corrected to patient temperature'**
  String get bloodGasLegendCorrected;

  /// No description provided for @helpLinksDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & information'**
  String get helpLinksDialogTitle;

  /// No description provided for @helpLinksTooltip.
  ///
  /// In en, this message translates to:
  /// **'Help, known issues and version log'**
  String get helpLinksTooltip;

  /// No description provided for @helpKnownIssues.
  ///
  /// In en, this message translates to:
  /// **'Known issues'**
  String get helpKnownIssues;

  /// No description provided for @helpKnownIssuesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Current issues and possible solutions'**
  String get helpKnownIssuesSubtitle;

  /// No description provided for @helpLoginProblems.
  ///
  /// In en, this message translates to:
  /// **'Trouble logging in?'**
  String get helpLoginProblems;

  /// Web only: explains how to reset cookies/site data when login fails after an update
  ///
  /// In en, this message translates to:
  /// **'Unfortunately this is a known issue of web browsers that we cannot influence: after an update of HvO-Connect, the login data stored in the browser sometimes no longer matches, so logging in stops working.\n\nHow to fix it:\n1. Delete the cookies and site data for this page.\n   • Chrome / Edge: click the icon to the left of the address → \"Site settings\" → \"Delete data\".\n   • Firefox: click the lock icon → \"Clear cookies and site data\".\n   • Safari: Settings → Privacy → \"Manage Website Data\" → remove this site.\n2. Reload the page.\n3. Log in again.'**
  String get webLoginProblemsContent;

  /// No description provided for @webLoginProblemsMoreLink.
  ///
  /// In en, this message translates to:
  /// **'More known issues'**
  String get webLoginProblemsMoreLink;

  /// No description provided for @helpVersionLog.
  ///
  /// In en, this message translates to:
  /// **'Version log'**
  String get helpVersionLog;

  /// No description provided for @helpVersionLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changes in each app version'**
  String get helpVersionLogSubtitle;

  /// No description provided for @helpWiki.
  ///
  /// In en, this message translates to:
  /// **'Wiki'**
  String get helpWiki;

  /// No description provided for @helpWikiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guides and documentation (in German)'**
  String get helpWikiSubtitle;

  /// No description provided for @helpBugReport.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get helpBugReport;

  /// No description provided for @helpBugReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or problem via the contact form'**
  String get helpBugReportSubtitle;

  /// No description provided for @helpLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get helpLinkOpenFailed;

  /// No description provided for @protocolCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit protocol?'**
  String get protocolCompleteTitle;

  /// No description provided for @protocolCompleteContent.
  ///
  /// In en, this message translates to:
  /// **'All mandatory fields are filled in. Please confirm that the protocol is complete. It can then be submitted.'**
  String get protocolCompleteContent;

  /// No description provided for @protocolCompleteSwitch.
  ///
  /// In en, this message translates to:
  /// **'Protocol complete'**
  String get protocolCompleteSwitch;

  /// No description provided for @protocolCompleteSend.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get protocolCompleteSend;

  /// No description provided for @addressBookCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get addressBookCategoryOther;

  /// No description provided for @addressTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get addressTakeOver;

  /// No description provided for @addressTakeOverProtocolGroup.
  ///
  /// In en, this message translates to:
  /// **'This protocol'**
  String get addressTakeOverProtocolGroup;

  /// No description provided for @addressTakeOverEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Filled-in addresses from address fields and patient data of this protocol and entries of the address list appear here. Tip: in the patient data, the address can be read automatically from the eGK with the card reader.'**
  String get addressTakeOverEmptyHint;

  /// No description provided for @addressBookAdmin.
  ///
  /// In en, this message translates to:
  /// **'Address book'**
  String get addressBookAdmin;

  /// No description provided for @addressBookDownload.
  ///
  /// In en, this message translates to:
  /// **'Download current list'**
  String get addressBookDownload;

  /// No description provided for @addressBookUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload list'**
  String get addressBookUpload;

  /// No description provided for @addressBookReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'The current list will be replaced completely. Download it first if you only want to add entries.'**
  String get addressBookReplaceWarning;

  /// No description provided for @addressBookImported.
  ///
  /// In en, this message translates to:
  /// **'{count} addresses imported'**
  String addressBookImported(int count);

  /// No description provided for @addressBookUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The list is unchanged'**
  String get addressBookUnchanged;

  /// No description provided for @addressBookErrorEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get addressBookErrorEmptyFile;

  /// No description provided for @addressBookErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large (max. 1 MB)'**
  String get addressBookErrorFileTooLarge;

  /// No description provided for @addressBookErrorMissingColumn.
  ///
  /// In en, this message translates to:
  /// **'Column missing'**
  String get addressBookErrorMissingColumn;

  /// No description provided for @addressBookErrorUnknownColumn.
  ///
  /// In en, this message translates to:
  /// **'Unknown column'**
  String get addressBookErrorUnknownColumn;

  /// No description provided for @addressBookErrorDuplicateColumn.
  ///
  /// In en, this message translates to:
  /// **'Duplicate column'**
  String get addressBookErrorDuplicateColumn;

  /// No description provided for @addressBookErrorUnterminatedQuote.
  ///
  /// In en, this message translates to:
  /// **'Unclosed quotation mark'**
  String get addressBookErrorUnterminatedQuote;

  /// No description provided for @addressBookErrorTooManyColumns.
  ///
  /// In en, this message translates to:
  /// **'Value outside the columns'**
  String get addressBookErrorTooManyColumns;

  /// No description provided for @addressBookErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required value missing'**
  String get addressBookErrorRequired;

  /// No description provided for @addressBookErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long (max. {maxLength} characters)'**
  String addressBookErrorTooLong(String maxLength);

  /// No description provided for @addressBookErrorFormula.
  ///
  /// In en, this message translates to:
  /// **'Must not start with =, + or @'**
  String get addressBookErrorFormula;

  /// No description provided for @addressBookErrorTooManyRows.
  ///
  /// In en, this message translates to:
  /// **'Too many addresses (max. {maxLength})'**
  String addressBookErrorTooManyRows(String maxLength);

  /// No description provided for @addressBookErrorLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String addressBookErrorLine(int line);

  /// No description provided for @addressBookNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get addressBookNameLabel;

  /// No description provided for @addressBookListTitle.
  ///
  /// In en, this message translates to:
  /// **'Addresses in the list'**
  String get addressBookListTitle;

  /// Number of addresses shown in the address book list
  ///
  /// In en, this message translates to:
  /// **'{count} addresses'**
  String addressBookEntryCount(int count);

  /// No description provided for @addressBookAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get addressBookAllCategories;

  /// No description provided for @addressBookEmpty.
  ///
  /// In en, this message translates to:
  /// **'No address list has been uploaded yet.'**
  String get addressBookEmpty;

  /// No description provided for @addressBookNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No addresses found.'**
  String get addressBookNoMatches;

  /// No description provided for @addressBookHelp.
  ///
  /// In en, this message translates to:
  /// **'Here you can create an address book, e.g. with hospitals or nursing homes. All users receive it and can pick its addresses in address fields, even offline.\n\nTo change the list, download the current list, edit it e.g. in Excel and upload it again. The uploaded file replaces the previous list completely.'**
  String get addressBookHelp;

  /// No description provided for @permissionManageAddressBookDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows downloading and replacing the address book.'**
  String get permissionManageAddressBookDescription;

  /// No description provided for @permissionManageBrandingDescription.
  ///
  /// In en, this message translates to:
  /// **'Allows uploading and removing the logo used in PDFs.'**
  String get permissionManageBrandingDescription;

  /// No description provided for @pdfLogoAdmin.
  ///
  /// In en, this message translates to:
  /// **'PDF logo'**
  String get pdfLogoAdmin;

  /// No description provided for @pdfLogoHelp.
  ///
  /// In en, this message translates to:
  /// **'The logo stored here appears in the top right corner of every page of all PDFs, e.g. protocols and the vehicle log. Without a logo, PDFs are created without one, as before.\n\nA PNG with a transparent background in landscape format works best, e.g. 600 × 200 pixels. The logo is scaled down automatically and keeps its aspect ratio. Wide logos are shown wider, square ones taller.\n\nThe change applies to all PDFs created from now on.'**
  String get pdfLogoHelp;

  /// No description provided for @pdfLogoNone.
  ///
  /// In en, this message translates to:
  /// **'No logo is set.\nPDFs are created without a logo.'**
  String get pdfLogoNone;

  /// No description provided for @pdfLogoPreviewCaption.
  ///
  /// In en, this message translates to:
  /// **'Preview on a white background, as in the PDF'**
  String get pdfLogoPreviewCaption;

  /// No description provided for @pdfLogoRequirements.
  ///
  /// In en, this message translates to:
  /// **'PNG or JPEG, max. 2 MB. Recommended: transparent background, landscape format.'**
  String get pdfLogoRequirements;

  /// No description provided for @pdfLogoUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get pdfLogoUpload;

  /// No description provided for @pdfLogoReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace logo'**
  String get pdfLogoReplace;

  /// No description provided for @pdfLogoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get pdfLogoRemove;

  /// No description provided for @pdfLogoRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'The logo will be removed. PDFs will then be created without a logo.'**
  String get pdfLogoRemoveConfirm;

  /// No description provided for @pdfLogoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Logo saved'**
  String get pdfLogoUploaded;

  /// No description provided for @pdfLogoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Logo removed'**
  String get pdfLogoRemoved;

  /// No description provided for @pdfLogoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The logo could not be loaded.'**
  String get pdfLogoLoadFailed;

  /// No description provided for @pdfLogoRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pdfLogoRetry;

  /// No description provided for @pdfLogoErrorEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get pdfLogoErrorEmptyFile;

  /// No description provided for @pdfLogoErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large (max. 2 MB)'**
  String get pdfLogoErrorFileTooLarge;

  /// No description provided for @pdfLogoErrorUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Only PNG and JPEG images are allowed'**
  String get pdfLogoErrorUnsupportedFormat;

  /// No description provided for @pdfLogoErrorDimensionsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The image is too large (max. {maxPixels} pixels per side)'**
  String pdfLogoErrorDimensionsTooLarge(String maxPixels);

  /// No description provided for @conditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get conditionsTitle;

  /// No description provided for @conditionsVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get conditionsVisibility;

  /// No description provided for @conditionsAlwaysVisible.
  ///
  /// In en, this message translates to:
  /// **'Always visible'**
  String get conditionsAlwaysVisible;

  /// No description provided for @conditionsShowIf.
  ///
  /// In en, this message translates to:
  /// **'Show if …'**
  String get conditionsShowIf;

  /// No description provided for @conditionsHideIf.
  ///
  /// In en, this message translates to:
  /// **'Hide if …'**
  String get conditionsHideIf;

  /// No description provided for @conditionsMatchAll.
  ///
  /// In en, this message translates to:
  /// **'all conditions are met'**
  String get conditionsMatchAll;

  /// No description provided for @conditionsMatchAny.
  ///
  /// In en, this message translates to:
  /// **'one of them is met'**
  String get conditionsMatchAny;

  /// No description provided for @conditionsMandatoryOff.
  ///
  /// In en, this message translates to:
  /// **'Remove mandatory if …'**
  String get conditionsMandatoryOff;

  /// No description provided for @conditionsMandatoryOffOnlyMandatory.
  ///
  /// In en, this message translates to:
  /// **'Only possible for mandatory fields.'**
  String get conditionsMandatoryOffOnlyMandatory;

  /// No description provided for @conditionsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get conditionsAdd;

  /// No description provided for @conditionsTrigger.
  ///
  /// In en, this message translates to:
  /// **'Trigger'**
  String get conditionsTrigger;

  /// No description provided for @conditionsChecked.
  ///
  /// In en, this message translates to:
  /// **'checked'**
  String get conditionsChecked;

  /// No description provided for @conditionsUnchecked.
  ///
  /// In en, this message translates to:
  /// **'unchecked'**
  String get conditionsUnchecked;

  /// No description provided for @conditionsYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get conditionsYes;

  /// No description provided for @conditionsNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get conditionsNo;

  /// No description provided for @conditionsIs.
  ///
  /// In en, this message translates to:
  /// **'is'**
  String get conditionsIs;

  /// No description provided for @conditionsNoTriggers.
  ///
  /// In en, this message translates to:
  /// **'No suitable Yes/No or checkbox fields available.'**
  String get conditionsNoTriggers;

  /// No description provided for @conditionsCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Fields of this category cannot be triggers. If the category is hidden, all of its fields are hidden.'**
  String get conditionsCategoryHint;

  /// No description provided for @conditionsUsedWarning.
  ///
  /// In en, this message translates to:
  /// **'Used in {count} conditions. They will be removed as well.'**
  String conditionsUsedWarning(int count);

  /// No description provided for @conditionsOverview.
  ///
  /// In en, this message translates to:
  /// **'All conditions'**
  String get conditionsOverview;

  /// No description provided for @conditionsOverviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'This template has no conditions.'**
  String get conditionsOverviewEmpty;

  /// No description provided for @conditionsDeletedField.
  ///
  /// In en, this message translates to:
  /// **'(deleted field)'**
  String get conditionsDeletedField;

  /// No description provided for @conditionsShowShort.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get conditionsShowShort;

  /// No description provided for @conditionsHideShort.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get conditionsHideShort;

  /// No description provided for @conditionsMandatoryOffShort.
  ///
  /// In en, this message translates to:
  /// **'Remove mandatory'**
  String get conditionsMandatoryOffShort;

  /// No description provided for @conditionsMatchAllShort.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get conditionsMatchAllShort;

  /// No description provided for @conditionsMatchAnyShort.
  ///
  /// In en, this message translates to:
  /// **'one of them'**
  String get conditionsMatchAnyShort;

  /// No description provided for @conditionsCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Please check'**
  String get conditionsCheckHint;

  /// No description provided for @conditionsWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Check converted rules'**
  String get conditionsWarningsTitle;

  /// No description provided for @conditionsWarningsHint.
  ///
  /// In en, this message translates to:
  /// **'These conditions were converted from old rules and may behave differently than before. Please check them and mark them as done.'**
  String get conditionsWarningsHint;

  /// No description provided for @conditionsWarningDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get conditionsWarningDone;

  /// No description provided for @conditionsWarningsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get conditionsWarningsAllDone;

  /// No description provided for @conditionWarningYesNoUnansweredChanged.
  ///
  /// In en, this message translates to:
  /// **'\"= No\" no longer applies while unanswered'**
  String get conditionWarningYesNoUnansweredChanged;

  /// No description provided for @conditionWarningMixedShowHide.
  ///
  /// In en, this message translates to:
  /// **'Show and hide on the same field, last rule kept'**
  String get conditionWarningMixedShowHide;

  /// No description provided for @conditionWarningCycleRemoved.
  ///
  /// In en, this message translates to:
  /// **'Condition was part of a cycle and was removed'**
  String get conditionWarningCycleRemoved;

  /// No description provided for @conditionWarningTriggerMissing.
  ///
  /// In en, this message translates to:
  /// **'Trigger no longer exists, rule removed'**
  String get conditionWarningTriggerMissing;

  /// No description provided for @conditionWarningUnsupportedRule.
  ///
  /// In en, this message translates to:
  /// **'Rule could not be converted, removed'**
  String get conditionWarningUnsupportedRule;

  /// No description provided for @protocolTemplateFieldsGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get protocolTemplateFieldsGender;

  /// No description provided for @protocolTemplateFieldsInsuranceName.
  ///
  /// In en, this message translates to:
  /// **'Health insurance'**
  String get protocolTemplateFieldsInsuranceName;

  /// No description provided for @protocolTemplateFieldsInsuranceIk.
  ///
  /// In en, this message translates to:
  /// **'IK'**
  String get protocolTemplateFieldsInsuranceIk;

  /// No description provided for @protocolTemplateFieldsInsuranceNumber.
  ///
  /// In en, this message translates to:
  /// **'Insurance number'**
  String get protocolTemplateFieldsInsuranceNumber;

  /// No description provided for @protocolTemplateFieldsSelfPayer.
  ///
  /// In en, this message translates to:
  /// **'Self-payer'**
  String get protocolTemplateFieldsSelfPayer;

  /// No description provided for @protocolTemplateFieldsInsuranceSwitch.
  ///
  /// In en, this message translates to:
  /// **'Record health insurance data'**
  String get protocolTemplateFieldsInsuranceSwitch;

  /// No description provided for @protocolTemplateFieldsAddressSwitch.
  ///
  /// In en, this message translates to:
  /// **'Record address'**
  String get protocolTemplateFieldsAddressSwitch;

  /// No description provided for @personalDataGenderMale.
  ///
  /// In en, this message translates to:
  /// **'male'**
  String get personalDataGenderMale;

  /// No description provided for @personalDataGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'female'**
  String get personalDataGenderFemale;

  /// Short label of the gender selection in the fill mode; the stored value stays M
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get personalDataGenderMaleShort;

  /// Short label of the gender selection in the fill mode; the stored value stays W
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get personalDataGenderFemaleShort;

  /// No description provided for @insuranceCardScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan card'**
  String get insuranceCardScanButton;

  /// No description provided for @insuranceCardSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Read health insurance card'**
  String get insuranceCardSourceTitle;

  /// No description provided for @insuranceCardSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get insuranceCardSourceCamera;

  /// No description provided for @insuranceCardSourceCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Take a picture of the printed card'**
  String get insuranceCardSourceCameraHint;

  /// No description provided for @insuranceCardSourceReader.
  ///
  /// In en, this message translates to:
  /// **'Card reader'**
  String get insuranceCardSourceReader;

  /// No description provided for @insuranceCardSourceReaderHint.
  ///
  /// In en, this message translates to:
  /// **'Read the chip with a USB reader, including the address'**
  String get insuranceCardSourceReaderHint;

  /// No description provided for @egkChipTitle.
  ///
  /// In en, this message translates to:
  /// **'Card reader'**
  String get egkChipTitle;

  /// No description provided for @egkChipNoReader.
  ///
  /// In en, this message translates to:
  /// **'Please connect the USB card reader.'**
  String get egkChipNoReader;

  /// No description provided for @egkChipInsertCard.
  ///
  /// In en, this message translates to:
  /// **'Please insert the health insurance card into the reader.'**
  String get egkChipInsertCard;

  /// No description provided for @egkChipReading.
  ///
  /// In en, this message translates to:
  /// **'Reading card …'**
  String get egkChipReading;

  /// No description provided for @egkChipPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Access to the card reader was not allowed.'**
  String get egkChipPermissionDenied;

  /// No description provided for @egkChipNotEgk.
  ///
  /// In en, this message translates to:
  /// **'This card is not an electronic health insurance card.'**
  String get egkChipNotEgk;

  /// No description provided for @egkChipUnsupportedReader.
  ///
  /// In en, this message translates to:
  /// **'This card reader is not supported.'**
  String get egkChipUnsupportedReader;

  /// No description provided for @egkChipAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'This card only releases its data after an authorisation (e.g. with a practice or health professional card). Please use the camera.'**
  String get egkChipAuthRequired;

  /// No description provided for @egkChipFailed.
  ///
  /// In en, this message translates to:
  /// **'The card could not be read. Please reinsert it and try again.'**
  String get egkChipFailed;

  /// No description provided for @egkChipRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get egkChipRetry;

  /// No description provided for @insuranceCardScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan health insurance card'**
  String get insuranceCardScanTitle;

  /// Small label next to the title of the card scanner
  ///
  /// In en, this message translates to:
  /// **'BETA'**
  String get insuranceCardScanBeta;

  /// No description provided for @insuranceCardScanHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the back of the health insurance card inside the frame'**
  String get insuranceCardScanHint;

  /// No description provided for @insuranceCardScanDarkHint.
  ///
  /// In en, this message translates to:
  /// **'Too dark – turn on the light'**
  String get insuranceCardScanDarkHint;

  /// No description provided for @insuranceCardScanTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Card not fully recognized'**
  String get insuranceCardScanTimeoutTitle;

  /// No description provided for @insuranceCardScanTimeoutPartial.
  ///
  /// In en, this message translates to:
  /// **'Reliably recognized: {fields}. Please enter the remaining details by hand.'**
  String insuranceCardScanTimeoutPartial(String fields);

  /// No description provided for @insuranceCardScanTimeoutNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was reliably recognized. Cards without the European Health Insurance Card on the back cannot be scanned; please enter the details by hand.'**
  String get insuranceCardScanTimeoutNothing;

  /// No description provided for @insuranceCardScanApplyPartial.
  ///
  /// In en, this message translates to:
  /// **'Use recognized'**
  String get insuranceCardScanApplyPartial;

  /// No description provided for @insuranceCardScanContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep scanning'**
  String get insuranceCardScanContinue;

  /// No description provided for @insuranceCardOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing details?'**
  String get insuranceCardOverwriteTitle;

  /// No description provided for @insuranceCardOverwriteBody.
  ///
  /// In en, this message translates to:
  /// **'These fields are already filled: {fields}'**
  String insuranceCardOverwriteBody(String fields);

  /// No description provided for @insuranceCardOverwriteAll.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get insuranceCardOverwriteAll;

  /// No description provided for @insuranceCardOverwriteOnlyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Only empty fields'**
  String get insuranceCardOverwriteOnlyEmpty;

  /// No description provided for @webStorageUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Local data in the browser is only available after connecting. Please try again later.'**
  String get webStorageUnreachable;

  /// No description provided for @webStorageServerError.
  ///
  /// In en, this message translates to:
  /// **'Server problem, please try again later.'**
  String get webStorageServerError;

  /// No description provided for @webStorageUnsyncedDiscarded.
  ///
  /// In en, this message translates to:
  /// **'The storage key of this browser has changed. {count} unsynchronised entries can no longer be read and will be removed.'**
  String webStorageUnsyncedDiscarded(int count);

  /// No description provided for @startupLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading your data, just a moment please'**
  String get startupLoadingTitle;

  /// No description provided for @startupStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String startupStepProgress(int current, int total);

  /// No description provided for @startupStepUserData.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get startupStepUserData;

  /// No description provided for @startupStepTemplates.
  ///
  /// In en, this message translates to:
  /// **'Protocol templates'**
  String get startupStepTemplates;

  /// No description provided for @startupStepVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get startupStepVehicles;

  /// No description provided for @startupStepGroupMembers.
  ///
  /// In en, this message translates to:
  /// **'Selection lists'**
  String get startupStepGroupMembers;

  /// No description provided for @startupStepAddressBook.
  ///
  /// In en, this message translates to:
  /// **'Address book'**
  String get startupStepAddressBook;

  /// No description provided for @startupStepGroupNames.
  ///
  /// In en, this message translates to:
  /// **'Master data'**
  String get startupStepGroupNames;

  /// No description provided for @errorReportSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send error report'**
  String get errorReportSendTitle;

  /// No description provided for @errorReportSendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send stored technical errors to the operator'**
  String get errorReportSendSubtitle;

  /// No description provided for @errorReportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Send error report?'**
  String get errorReportDialogTitle;

  /// No description provided for @errorReportDialogIntro.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 technical error stored} other{{count} technical errors stored}}'**
  String errorReportDialogIntro(int count);

  /// No description provided for @errorReportDialogDataApp.
  ///
  /// In en, this message translates to:
  /// **'Sent: error codes with time, app and device info, the backend address and your user ID. No patient data.'**
  String get errorReportDialogDataApp;

  /// No description provided for @errorReportDialogDataLogin.
  ///
  /// In en, this message translates to:
  /// **'Sent: error codes with time, app and device info and the backend address. No user ID, no patient data.'**
  String get errorReportDialogDataLogin;

  /// No description provided for @errorReportDialogConsent.
  ///
  /// In en, this message translates to:
  /// **'By sending, you agree to the processing of this data. It is deleted automatically after 90 days.'**
  String get errorReportDialogConsent;

  /// No description provided for @errorReportPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get errorReportPhoneLabel;

  /// No description provided for @errorReportPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Only enter it if we may call you with questions.'**
  String get errorReportPhoneHint;

  /// No description provided for @errorReportPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please only use digits, spaces and + ( ) / -.'**
  String get errorReportPhoneInvalid;

  /// No description provided for @errorReportCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'What were you doing? (optional)'**
  String get errorReportCommentLabel;

  /// No description provided for @errorReportLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get errorReportLater;

  /// No description provided for @errorReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get errorReportSend;

  /// No description provided for @errorReportSent.
  ///
  /// In en, this message translates to:
  /// **'Error report sent. Thank you!'**
  String get errorReportSent;

  /// No description provided for @errorReportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The error report could not be sent. Please try again later.'**
  String get errorReportSendFailed;

  /// No description provided for @errorReportNothingToSend.
  ///
  /// In en, this message translates to:
  /// **'No errors are stored.'**
  String get errorReportNothingToSend;

  /// No description provided for @foreignServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to this server?'**
  String get foreignServerTitle;

  /// No description provided for @foreignServerMessage.
  ///
  /// In en, this message translates to:
  /// **'{host} is not an HvO-Connect server. Only continue if you trust this address, otherwise your login data and protocols could go to third parties.'**
  String foreignServerMessage(String host);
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
      <String>['de', 'en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
