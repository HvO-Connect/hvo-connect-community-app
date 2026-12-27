// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'HvO-Connect';

  @override
  String get navBarItemHome => 'Protocols';

  @override
  String get navBarItemSettings => 'Settings';

  @override
  String get navBarItemCreate => 'Create Protocol';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginButton => 'Login';

  @override
  String get loginUsername => 'Username';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get backendServiceTitle => 'HvO-Connect Backend-Service';

  @override
  String get backendServiceUrl => 'Customer code';

  @override
  String get backendServiceButton => 'Save and Login';

  @override
  String get backendServiceRecentCodes => 'Recently used';

  @override
  String get backendServiceError => 'Server error';

  @override
  String get backendServiceUrlEmpty => 'Server url is empty';

  @override
  String get backendServiceUrlInvalid => 'Server url is invalid';

  @override
  String get backendServiceUrlNotReachable => 'Server url is not reachable';

  @override
  String get logoutError => 'Logout failed';

  @override
  String get errorRefreshToken => 'Authentication token refreshing error';

  @override
  String get logoutTitle => 'Logout';

  @override
  String get profileTitle => 'Profile';

  @override
  String get errorFetchingUserInfo => 'Failed to load userinfo, logged in?';

  @override
  String get notEnoughPermissions =>
      'Error while loading page, you have no permission.';

  @override
  String get verifiedHint => 'Verified';

  @override
  String get profileGroupAndRoleTitle => 'Group(s)';

  @override
  String get profileEmailTitle => 'Email';

  @override
  String get profileNameTitle => 'Name';

  @override
  String get profileHeaderTitle => 'User';

  @override
  String get profileAdditionalFunctions => 'Additional features';

  @override
  String get profileCreateProtocolTemplateButton => 'Protocol templates';

  @override
  String get protocolTemplatePageTitle => 'Protocol templates';

  @override
  String get createProtocolTemplatePageTitle => 'Create protocol template';

  @override
  String get protocolTemplates => 'Existing templates';

  @override
  String get protocolTemplateNameAndDescription => 'Designations';

  @override
  String get protocolTemplateNameLabel => 'Protocol name';

  @override
  String get protocolTemplateDescriptionLabel => 'Protocol description';

  @override
  String get protocolTemplateCategories => 'Created categories';

  @override
  String get addCategoryButton => 'Add category';

  @override
  String get copyCategoryButton => 'Duplicate';

  @override
  String get copyCategoryConfirmContent =>
      'Do you really want to duplicate this category? A 1:1 copy will be added.';

  @override
  String get copyCategorySuccess => 'Category was successfully duplicated.';

  @override
  String get copied => 'Copied';

  @override
  String get addProtocolTemplateButton => 'Add template';

  @override
  String get discardButton => 'Discard';

  @override
  String get saveButton => 'Save';

  @override
  String get discardConfirmationTitle =>
      'Are you sure, you want to discard everything?';

  @override
  String get discardConfirmationContent => 'Cannot be undone!';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveConfirmationTitle => 'Save permanently?';

  @override
  String get saveConfirmationContent => 'You can edit this later.';

  @override
  String get confirm => 'Yes';

  @override
  String get protocolTemplateSavedSuccessfully => 'Protocol template saved.';

  @override
  String get protocolTemplateSaveError =>
      'Protocol template could not be saved. All settings per field made?';

  @override
  String get protocolTemplateDiscarded => 'Protocol template was discarded.';

  @override
  String get protocolTemplateCategoriesCategoryName => 'Category name';

  @override
  String get protocolTemplateCategoriesCreateCategory => 'Create category';

  @override
  String get protocolTemplateCategoriesAddFieldButton => 'Add field';

  @override
  String get protocolTemplateFieldWidgetName => 'Name';

  @override
  String get protocolTemplateFieldWidgetMandatory => 'Mandatory';

  @override
  String get protocolTemplateFieldWidgetDeactivateMandatory =>
      'Mandatory deactivatable';

  @override
  String get notAbleToDeactivateMandatory => 'Must be mandatory at first.';

  @override
  String get databaseInitError =>
      'Error. Restrictions may occur when saving locally.';

  @override
  String get deleteTemplateConfirmationTitle => 'Delete permanently?';

  @override
  String get deleteTemplateConfirmationContent =>
      'CARE, nobody will have access to this template after this action. If you are not authorized to delete this protocol template for all groups, only those groups for which there are sufficient deletion permission will be removed.';

  @override
  String get unnamedTemplateTag => '#';

  @override
  String get noTemplatesMessage => 'No templates yet.';

  @override
  String get templateDeletedSuccessfully => 'Template deleted.';

  @override
  String get deleteTemplateError => 'Error while deleting template.';

  @override
  String get templatesFetchError => 'Error while loading templates.';

  @override
  String get templateCategoryLoadError =>
      'Error while loading categories, nothing existing yet?';

  @override
  String get templateFieldLoadError =>
      'Error while loading fields, nothing existing yet?';

  @override
  String get deleteCategoryTitle => 'Remove category?';

  @override
  String get deleteCategoryContent =>
      'Category is getting removed, but can be recreated at any time.';

  @override
  String get deleteFieldTitle => 'Remove field?';

  @override
  String get deleteFieldContent =>
      'Field is getting removed, but can be recreated at any time.';

  @override
  String get categoryDeletedSuccessfully => 'Category was removed.';

  @override
  String get templateNewName => 'New template';

  @override
  String get templateNewDescription => 'Description...';

  @override
  String get localAuthReason => 'Confirm your identity to open HvO-Connect.';

  @override
  String get localAuthPromptTitle => 'Unlock HvO-Connect';

  @override
  String get localAuthPromptHint => 'Confirm your identity';

  @override
  String get localAuthUnlocking => 'Unlocking HvO-Connect…';

  @override
  String get localAuthNoLockTitle => 'Screen lock required';

  @override
  String get localAuthNoLockBody =>
      'To protect sensitive data, HvO-Connect can only be used on devices with a screen lock. Please set up a PIN, pattern, password or biometrics in your device settings.';

  @override
  String get localAuthCheckAgain => 'Check again';

  @override
  String get localAuthCanceledTitle => 'App locked';

  @override
  String get localAuthCanceledBody =>
      'Unlocking was canceled. Please confirm your identity to continue.';

  @override
  String get localAuthUnlockButton => 'Unlock';

  @override
  String get localAuthLockedOutTitle => 'Too many failed attempts';

  @override
  String get localAuthLockedOutBody =>
      'Unlocking is temporarily blocked. Please try again shortly.';

  @override
  String get localAuthFailedTitle => 'Unlocking not possible';

  @override
  String get localAuthFailedBody =>
      'The screen lock could not be checked. Please try again.';

  @override
  String get localAuthTryAgain => 'Try again';

  @override
  String get goToBackendService => 'Go to Backend Service';

  @override
  String get systemOfflineMessage =>
      'Server connection lost, problems may occur.';

  @override
  String get titleSaveToBackendAndLocalDbFailed => 'Connection lost...';

  @override
  String get contentSaveToBackendAndLocalDbFailed =>
      'We will redirect you back to the profile page.';

  @override
  String get confirmTextSaveToBackendAndLocalDbFailed => 'Got it';

  @override
  String get cancleTextSaveToBackendAndLocalDbFailed => 'I want to stay';

  @override
  String get language => 'Language';

  @override
  String get appTheme => 'Theme mode';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystemDefault => 'System default';

  @override
  String get themeDark => 'Dark';

  @override
  String get protocolTemplateEditFieldInCategoryHeader => 'Edit field';

  @override
  String get protocolTemplateChooseFieldType => 'Choose field type';

  @override
  String get search => 'Search';

  @override
  String get protocolTemplateFieldsBasic => 'Basic:';

  @override
  String get protocolTemplateFieldsAdvanced => 'Field specific settings:';

  @override
  String get protocolTemplateFieldsOption => 'Option';

  @override
  String get protocolTemplateFieldsAddOptions => 'Add option';

  @override
  String get protocolTemplateFieldsOptions => 'Options';

  @override
  String get protocolTemplateFieldsAddress => 'Adress';

  @override
  String get protocolTemplateFieldsStreet => 'Street';

  @override
  String get protocolTemplateFieldsNumber => 'Number';

  @override
  String get protocolTemplateFieldsCity => 'City';

  @override
  String get protocolTemplateFieldsZipCode => 'ZipCode';

  @override
  String get protocolTemplateFieldsCountry => 'Country';

  @override
  String get protocolTemplateFieldsProcessNumber => 'Process number';

  @override
  String get protocolTemplateFieldRegexLable => 'Field limitations';

  @override
  String get regexCustomLabel => 'Own limitation';

  @override
  String get regexOnlyLetters => 'Only letters';

  @override
  String get regexOnlyNumbers => 'Only numbers';

  @override
  String get regexLettersAndNumbers => 'Only letters & numbers';

  @override
  String get protocolTemplateFieldsFirstname => 'Name';

  @override
  String get protocolTemplateFieldsLastname => 'Surname';

  @override
  String get protocolTemplateFieldsBirthday => 'Born at';

  @override
  String get protocolTemplateFieldsPersonalData => 'Personal specific data';

  @override
  String get protocolTemplateFieldOwnText => 'Allow own option';

  @override
  String get protocolTemplateSingleUserSelectInfoMessage =>
      'This field is used to select employees in the same group. Only one selection can be made.';

  @override
  String get protocolTemplateMultipleUserSelectInfoMessage =>
      'This field is used to select employees in the same group. Any number of selections can be made.';

  @override
  String get textFieldLabel => 'Text';

  @override
  String get singleSelectFieldLabel => 'Single selection';

  @override
  String get multiSelectFieldLabel => 'Multiple selection';

  @override
  String get addressFieldLabel => 'Address field';

  @override
  String get processNumberFieldLabel => 'Process number (unique)';

  @override
  String get personalDataFieldLabel => 'Personal data field';

  @override
  String get singleUserSelectFieldLabel => 'Single employee selection';

  @override
  String get multipleUserSelectFieldLabel => 'Multiple employee selection';

  @override
  String get timeFieldLabel => 'Time';

  @override
  String get dateFieldLabel => 'Date';

  @override
  String get timestampFieldLabel => 'Timestamp (current)';

  @override
  String get signatureFieldLabel => 'Signature';

  @override
  String get alarmAutofillFieldLabel => 'Alarm (Autofill)';

  @override
  String get measurementsFieldLabel => 'Measurements (medical)';

  @override
  String get checkboxFieldLabel => 'Checkbox';

  @override
  String get multipleCheckboxFieldLabel => 'Multiple Checkboxes';

  @override
  String get protocolTemplateFieldMultipleCheckboxInfo =>
      'This field allows checking multiple predefined options.';

  @override
  String get odometerFieldLabel => 'Odometer';

  @override
  String get protocolTemplateFieldOdometerInfo =>
      'This field records the mileage of a vehicle. Multiple vehicle identifiers (e.g. call signs) can be added as options in the template. ATTENTION: This field is always a mandatory field.';

  @override
  String get odometerVehicleLabel => 'Vehicle';

  @override
  String get odometerVehiclePlaceholder => 'Select vehicle';

  @override
  String get odometerStartLabel => 'Start mileage';

  @override
  String get odometerEndLabel => 'End mileage';

  @override
  String get odometerDistance => 'Distance driven';

  @override
  String get odometerEndBeforeStart =>
      'End mileage must be greater than start mileage.';

  @override
  String get yesNoFieldLabel => 'Yes/No';

  @override
  String get protocolTemplateFieldTextInfo =>
      'This field is used to enter text.';

  @override
  String get protocolTemplateFieldSingleSelectInfo =>
      'This field offers selectable options. Only one option can be selected.';

  @override
  String get protocolTemplateFieldMultipleSelectInfo =>
      'This field offers multiple selectable options. Several options can be selected.';

  @override
  String get protocolTemplateFieldAdressInfo =>
      'This field is used to enter address data.';

  @override
  String get protocolTemplateFieldProcessNumberInfo =>
      'This field is used to enter process/operation numbers. These are usually unique and are not duplicated.';

  @override
  String get protocolTemplateFieldTimeInfo =>
      'This field is used to record time values. A time can be selected.';

  @override
  String get protocolTemplateFieldDateInfo =>
      'This field is used to record date values. A date can be selected.';

  @override
  String get protocolTemplateFieldTimestampInfo =>
      'This field is used to enter the current time. The current time can be selected with one click.';

  @override
  String get protocolTemplateFieldSignatureInfo =>
      'This field is used to enter a signature.';

  @override
  String get protocolTemplateFieldMeasurementsInfo =>
      'This field is used to record various measurement data (medical). Several measured values can be selected.';

  @override
  String get protocolTemplateFieldYesNoInfo =>
      'This field allows you to select YES or NO. The field name can be used as a question.';

  @override
  String get protocolTemplateFieldCheckboxInfo =>
      'This field is used to enter information or, for example, to accept certain conditions using a checkbox []. Please write the question/info in the name field.';

  @override
  String get protocolTemplateFieldMeasurementFieldsLabel =>
      'Select measurement fields';

  @override
  String get measurementFieldHeartRate => 'Heart Rate';

  @override
  String get measurementFieldPulse => 'Pulse';

  @override
  String get measurementFieldSpo2 => 'Oxygen Saturation (SPO2)';

  @override
  String get measurementFieldTemperature => 'Temperature';

  @override
  String get measurementFieldNIBP => 'Non-invasive Blood Pressure (NIBP)';

  @override
  String get measurementFieldIBP => 'Invasive Blood Pressure (IBP)';

  @override
  String get measurementFieldSPCO => 'Carbon Monoxide (SPCO)';

  @override
  String get measurementFieldETCO2 => 'End-Tidal CO2 (etCO2)';

  @override
  String get measurementFieldBZ => 'Blood Sugar (BZ)';

  @override
  String get measurementFieldAF => 'Respiratory Rate (AF)';

  @override
  String get fillTemplateOverviewTitle => 'All templates';

  @override
  String get fillTemplateOverviewHeader => 'Choose template';

  @override
  String get protocolTemplateIndividualNameField => 'Individual term';

  @override
  String get protocolTemplateFieldExtraInfo =>
      'CARE! Individual terms must be adjusted! If this is not done, a predefined value is selected for this.';

  @override
  String get mandatoryFieldsLabel => 'Mandatory fields remaining';

  @override
  String get protocolSuccessfullySaved => 'Protocol sent.';

  @override
  String get protocolSaveFailed =>
      'Sending protocol failed. Missing mandatory fields (try to deactivate) or all fields are empty.';

  @override
  String get protocolSaveFailedDueToNotFilledMandatoryFields =>
      'Failed, not all mandatory fields are filled, only temporary saved!';

  @override
  String get saveProtocol => 'Save';

  @override
  String get protocolLoadError => 'Error loading protocols, offline?';

  @override
  String get noProtocolsAvailable => 'There are no protocols yet.';

  @override
  String get protocolListHeader => 'Protocols';

  @override
  String get loadMore => 'Load more';

  @override
  String get noCategoriesMessage =>
      'There are no categories existing in this protocol.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesOverviewHeader => 'Categories';

  @override
  String get fillableFieldsHeader => 'Fields';

  @override
  String get noFieldsMessage =>
      'There are no fields existing in this category...this cannot be corrent.';

  @override
  String get mandatoryFieldIconTooltip => 'Mandatory field';

  @override
  String get activateMandatory => 'Activate mandatory field again.';

  @override
  String get deactivateMandatory => 'Deactivate mandatory field.';

  @override
  String get yesOption => 'Yes';

  @override
  String get noOption => 'No';

  @override
  String get protocolFillableFieldTimestampPlaceholder =>
      'No timestamp selected';

  @override
  String get protocolFillableFieldTimestampSetButton => 'Capture time';

  @override
  String get protocolFillableFieldTimeNoSelection => 'No time selected';

  @override
  String get protocolFillableFieldTimeSetButton => 'Set time';

  @override
  String get protocolFillableFieldSingleSelectPlaceholder => 'Make a selection';

  @override
  String get protocolFillableFieldSingleSelectCustom => 'Other';

  @override
  String get protocolFillableFieldSingleSelectCustomInput => 'Own option';

  @override
  String get protocolFillableFieldMultiSelectAddCustom => 'Add own option';

  @override
  String get protocolFillableFieldSingleSelectClearSelection => 'Deselect';

  @override
  String get protocolFillableFieldInput => 'Fill here';

  @override
  String get protocolFillableFieldDatePlaceholder => 'No date selected';

  @override
  String get protocolFillableFieldDateSetButton => 'Set date';

  @override
  String get protocolFillableFieldBirthdatePlaceholder => 'not selected yet';

  @override
  String get protocolFillableFieldSetButton => 'Set now';

  @override
  String get protocolFillableFieldCountryPlaceholder => 'not selected yet';

  @override
  String get protocolRegexNotMatchedError =>
      'Wrong format or impossible value!';

  @override
  String get protocolFillableFieldSingleUserDialogTitle => 'User selection';

  @override
  String get protocolFillableFieldNoUsersAvailableOrError =>
      'An error has occurred or there are no users in the same group.';

  @override
  String get protocolFillableEmployeeSetButton => 'Select employees';

  @override
  String get protocolFillableFieldPlaceholder =>
      'Bisher kein Mitarbeiter gewählt';

  @override
  String get protocolFillableFieldClearSelection => 'Auswahl entfernen';

  @override
  String get status => 'Status';

  @override
  String get version => 'Version';

  @override
  String get mandatory => 'Mandatory';

  @override
  String get ableToDeactivateMandatory => 'Mandatory deactivatable';

  @override
  String get previousCategory => 'Previous';

  @override
  String get nextCategory => 'Next';

  @override
  String get protocolNotAllMandatoryFilledTitle => 'Save as draft?';

  @override
  String get protocolNotAllMandatoryFilledContent =>
      'The protocol is saved as a draft and can be edited again later.';

  @override
  String get protocolMultipleAidServicesTitle => 'Really submit protocol?';

  @override
  String get protocolMultipleAidServicesContent =>
      'This protocol includes multiple aid services. Save it as a draft instead to add further patients later?';

  @override
  String get protocolMultipleAidServicesSendButton => 'Save and submit';

  @override
  String get isDraft => 'Draft';

  @override
  String get metadataLoadingInWebError =>
      'Metadata could not be received correctly. Please contact you admin or provider!';

  @override
  String get defineProtocolNameTitle => 'Set protocol name';

  @override
  String get defineProtocolNameInfo =>
      'These fields can be used to determine the addition to the protocol name that will be used for a protocol (in the filled state). Only mandatory fields can be selected and it is limited to a maximum of 3! If nothing is selected, only the protocol name will be shown. The order can be changed! One example would be to select a type of process number (always the filled content of a field is shown later), which is then always appended to the protocol name.';

  @override
  String get defineProtocolNameButton => 'Set protocol name';

  @override
  String get profileEvaluateProtocolTemplateButton => 'Evaluate protocols';

  @override
  String get approveProtocol => 'Approve';

  @override
  String get declineProtocol => 'Decline';

  @override
  String get enterComment => 'Add comment';

  @override
  String get commentInfo => 'Notes/instructions for the user...';

  @override
  String get approved => 'Approved';

  @override
  String get notApproved => 'Declined';

  @override
  String get mandatoryFieldDeactivatedTooltip =>
      'Mandatory field has been deactivated.';

  @override
  String get noValuePlaceholder => ' ';

  @override
  String get sentToEvaluate => 'Sent';

  @override
  String get fieldCount => 'Number of fields';

  @override
  String get profileBackendUrl => 'Connected server';

  @override
  String get backToOverview => 'Overview';

  @override
  String get protocolDeletionTitleQuestion => 'Delete protocol?';

  @override
  String get protocolDeletionContentQuestion =>
      'This cannot be undone. The protocol cannot be evaluated either.';

  @override
  String get saveAsDraft => 'Save as draft';

  @override
  String get protocolSavedOffline =>
      'No server connection, protocol stored locally.';

  @override
  String get offlineNoticeTitle => 'Attention, no server connection!';

  @override
  String get offlineNoticeMessage =>
      'Protocols are now saved locally, you can continue as normal. You can find your local protocols under Home -> Fill Protocols -> Local Protocols';

  @override
  String get okOption => 'Ok';

  @override
  String get localProtocolsPage => 'Local Protocols';

  @override
  String get offlineProtocolSyncTitleQuestion =>
      'Synchronize protocol with server?';

  @override
  String get offlineProtocolSyncContentQuestion =>
      'If not all mandatory fields are filled in, the protocol is sent as a draft.';

  @override
  String get downloadProtocol => 'Download protocol';

  @override
  String get downloadProtocolName => 'Protocol';

  @override
  String get settingsButton => 'Settings';

  @override
  String get groupHierarchySettingsButton => 'Inheritance settings';

  @override
  String get backToCategoryOverview => 'Back to category overview';

  @override
  String get protocolTemplateApprovalProcessLabel =>
      'Disable/enable evaluation';

  @override
  String get templateSettingsLanguageInfo =>
      'The language setting here refers exclusively to the language on the PDF at the end. Field names and entries are NOT translated.';

  @override
  String get templateSettingsApprovalProcessInfo =>
      'The approval setting refers to whether a protocol must go through an approval process (acceptance/rejection of a leading position) or is directly considered approved.';

  @override
  String get watchComment => 'Comment';

  @override
  String get profileConfigureGroupsAndRolesButton => 'Configure permissions';

  @override
  String get errorPushingNewGroup => 'Group could not be created';

  @override
  String get configureGroupsAndRolesPostNewGroupPlaceholder => 'Group name';

  @override
  String get configureGroupsAndRolesPostNewGroupButton => 'Create group';

  @override
  String get configureGroupsAndRolesGroupHeader => 'Groups';

  @override
  String get configureGroupsAndRolesUserHeader => 'User';

  @override
  String get configureGroupsAndRolesErrorLoadingGroup =>
      'Group could not be loaded.';

  @override
  String get configureGroupsAndRolesErrorNoGroups => 'No Groups available.';

  @override
  String get configureGroupsAndRolesAddMember => 'Edit user';

  @override
  String get configureGroupsAndRolesRemoveMember => 'Remove user';

  @override
  String get configureGroupsAndRolesAddRole => 'Add role';

  @override
  String get configureGroupsAndRolesEditRoles => 'Edit permissions';

  @override
  String get configureGroupsAndRolesUserHeaderSpecific =>
      'Member specific actions';

  @override
  String get configureGroupsAndRolesGroupHeaderSpecific =>
      'Permission specific actions';

  @override
  String get errorPushingNewPermissionToGroup =>
      'Permission could not be changed.';

  @override
  String get configureGroupsAndRolesFirstColumn => 'Permission';

  @override
  String get configureGroupsAndRolesSecondColumn => 'Description';

  @override
  String get configureGroupsAndRolesThirdColumn => 'Action';

  @override
  String get configureGroupsAndRolesRemove => 'Remove';

  @override
  String get configureGroupsAndRolesAdd => 'Add';

  @override
  String get permissionReadProtocolsDescription => 'Allows reading protocols';

  @override
  String get permissionWriteProtocolsDescription =>
      'Allows editing and creating new protocols';

  @override
  String get permissionFullAccessProtocolsDescription =>
      'Grants full access to protocols (read and write)';

  @override
  String get permissionReadGroupProtocolsDescription =>
      'Allows reading protocols of group members';

  @override
  String get permissionWriteGroupProtocolsDescription =>
      'Allows editing protocols of group members';

  @override
  String get permissionFullAccessGroupProtocolsDescription =>
      'Grants full access to group protocols (read and write)';

  @override
  String get permissionReadChildGroupProtocolsDescription =>
      'Allows reading protocols from all subgroups';

  @override
  String get permissionManageProtocolsDescription =>
      'Allows access to the approval system';

  @override
  String get permissionManageChildGroupProtocolsDescription =>
      'Allows access to the approval system for subgroups';

  @override
  String get permissionWriteTemplatesDescription =>
      'Allows editing and creating protocol templates';

  @override
  String get permissionReadTemplatesDescription =>
      'Allows reading of protocol templates (required for each user!)';

  @override
  String get permissionFullAccessTemplatesDescription =>
      'Grants full access to templates (read and write)';

  @override
  String get permissionManageTemplatesDescription =>
      'Allows deleting templates';

  @override
  String get permissionDeleteRoleDescription =>
      'Allows roles in a group to be deleted';

  @override
  String get permissionCreateRoleDescription =>
      'Allows creating roles and assign permissions';

  @override
  String get permissionManageGroupDescription =>
      'Allows general adjustments to be made to the group, e.g., adding/removing members';

  @override
  String get permissionDeleteGroupDescription => 'Allows groups to be archived';

  @override
  String get permissionCreateGroupDescription => 'Allows creating new groups';

  @override
  String get permissionReadStatisticsDescription =>
      'Allows statistics to be viewed';

  @override
  String get permissionReadChildGroupStatisticsDescription =>
      'Allows viewing statistics of all subgroups (in addition to read_statistics)';

  @override
  String get permissionManageVehiclesDescription =>
      'Allows creating, editing and archiving vehicles of a group.';

  @override
  String get permissionDownloadOwnProtocolsDescription =>
      'Allows downloading own protocols';

  @override
  String get errorFetchingPermissionsForGroup =>
      'No permissions found, there may be none.';

  @override
  String get errorFetchingUserSearch => 'No users found, internet connected?';

  @override
  String get configureGroupsAndRolesEditUser => 'Edit member';

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get memberInfoForGroupEditor =>
      'To add a user to this group, they must first be selected using the search field. The roles available to this group can then be selected. ATTENTION: This user will then have exactly the permissions assigned to the role.';

  @override
  String get permissionInfoForGroupEditor =>
      'The roles that will be available to a group later can be created here. Permissions can be added to each role. ATTENTION: The users in the group do not automatically receive every role that is added to the group.';

  @override
  String get searchUserForGroup => 'Search new user (id, Name)';

  @override
  String get configureGroupsAndRolesAvailableRoles => 'Adjust permissions';

  @override
  String get selectedUserFromSystem => 'Choosen user';

  @override
  String get changeSelectedUserFromSystem => 'Change user';

  @override
  String get configureGroupsAndRolesPostNewRolePlaceholder => 'Role name';

  @override
  String get configureGroupsAndRolesPostNewRoleButton => 'Add role';

  @override
  String get configureGroupsAndRolesRemoveSpecificRole => 'Remove';

  @override
  String get configureGroupsAndRolesAddSpecificRole => 'Add';

  @override
  String get applicationRolesTitle => 'System-wide roles';

  @override
  String get applicationRolesInfo =>
      'PLEASE NOTE! System-wide roles overwrite group roles and their permissions, which means that if a user is assigned to a system-wide role with permission X, he has this permission for ALL existing groups. We therefore recommend creating an ADMIN role at the beginning and removing all permissions from the Default_ApplicationRole (a newly created user is automatically in this default role).';

  @override
  String get errorLoggingOut =>
      'Unfortunately, this did not work. Not allowed without an active server connection!';

  @override
  String get systemBackOnlineMessage => 'Connected.';

  @override
  String get offlineAccessExpiresIn => 'Offline access expires in ';

  @override
  String get offlineAccessExpiresInSuffix => ' days.';

  @override
  String get protocolTemplateSettingsGroups =>
      'The groups selected here can also edit the protocol template and will be set as owners!';

  @override
  String get templateSettingsReminder =>
      'Please check the settings before saving.';

  @override
  String get measurementsMlPipelineError => 'Error processing the image.';

  @override
  String get measurementsMlPipeline => 'Fill automatically';

  @override
  String get measurementsMlPipelineLoading => '...';

  @override
  String get pickFromGallery => 'Choose from galerie';

  @override
  String get takePhoto => 'Take picture';

  @override
  String get measurementsMlPipelineInfo =>
      'Please note that this function is currently only possible with our own block.\n\nTo achieve better results, the picture should be taken as straight as possible and with good exposure.';

  @override
  String get pickVitalString =>
      'Several values recognized, which one should be adopted?';

  @override
  String get pickString => 'Adopt';

  @override
  String get forcedLogoutTitle => 'Force logout?';

  @override
  String get forcedLogoutContent =>
      'This action cannot be revoked. ALL local data will be irretrievably deleted! Only do this if there is no other option.';

  @override
  String get localDataCleared =>
      'Local data deleted. You can log in again now.';

  @override
  String get loginWaitTitle => 'Login in progress...';

  @override
  String get protocolFillableMultiSelectButton => 'Make selection';

  @override
  String get protocolFillableMultiSelectPlaceholder => 'Nothing selected yet';

  @override
  String get navBarItemStats => 'Statistics';

  @override
  String get dialogTitleAbortProtocol => 'Please note!';

  @override
  String get dialogTextAbortProtocol =>
      'All unsaved entries are going to be lost. Do you still want to head back?';

  @override
  String get selectTemplate => 'Choose protocol';

  @override
  String get protocolTemplateStatsInfo =>
      'To display statistics for a specific protocol, please select.';

  @override
  String get protocolGroupSelector => 'Choose group';

  @override
  String get selectGroupExplanation =>
      'The protocol is going to be configured for the selected group.';

  @override
  String get selectStartDate => 'Select start date';

  @override
  String get selectEndDate => 'Select end date';

  @override
  String get statsBasic => 'Basic statistics';

  @override
  String get statsBasicSum => 'Number of filled protocols';

  @override
  String get statsBasicAvg => 'Average per day';

  @override
  String get statsBasicBestWeekday => 'Most frequent weekdays';

  @override
  String get statsBasicAllWeekdays => 'All weekdays';

  @override
  String get statsBasicAvgWeekdayHour => 'Average per hour by weekday';

  @override
  String get statsBasicHour => 'Hour';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get mondayShort => 'Mon';

  @override
  String get tuesdayShort => 'Tue';

  @override
  String get wednesdayShort => 'Wed';

  @override
  String get thursdayShort => 'Thu';

  @override
  String get fridayShort => 'Fri';

  @override
  String get saturdayShort => 'Sat';

  @override
  String get sundayShort => 'Sun';

  @override
  String get statsExecute => 'Load statistics';

  @override
  String get protocolDeletionFailed => 'Deletion failed';

  @override
  String get protocolSubgroupInfoShort => 'Subgroup-Protocol';

  @override
  String get dashboardTab => 'Dashboard';

  @override
  String get dashboardSubtitle =>
      'Up-to-date overview of all groups whose statistics you can see.';

  @override
  String get dashboardInfo =>
      'Shows, for today, the last week or the last month, the number of filled protocols compared to the previous period, the groups with the most protocols and the most frequently filled templates. You also see how many protocols are waiting for your approval.';

  @override
  String get dashboardRangeToday => 'Today';

  @override
  String get dashboardRangeWeek => 'Week';

  @override
  String get dashboardRangeMonth => 'Month';

  @override
  String get dashboardProtocolCount => 'Filled protocols';

  @override
  String dashboardCompareToday(String delta) {
    return '$delta compared to yesterday until the same time';
  }

  @override
  String dashboardComparePrevious(String delta) {
    return '$delta compared to the previous period';
  }

  @override
  String get dashboardOpenApprovals => 'Open approvals';

  @override
  String get dashboardOpenApprovalsHint => 'Tap to evaluate';

  @override
  String get dashboardTopGroups => 'Groups with the most protocols';

  @override
  String get dashboardTopTemplates => 'Most filled templates';

  @override
  String dashboardMoreGroups(int count, int protocols) {
    return '+ $count more groups ($protocols protocols)';
  }

  @override
  String dashboardMoreTemplates(int count, int protocols) {
    return '+ $count more templates ($protocols protocols)';
  }

  @override
  String get dashboardEmptyToday => 'No protocols have been filled today yet.';

  @override
  String get dashboardEmptyRange => 'No protocols were filled in this period.';

  @override
  String get dashboardLoadError => 'The dashboard could not be loaded.';

  @override
  String protocolSubgroupInfoNamed(String groupName) {
    return 'Subgroup: $groupName';
  }

  @override
  String get protocolSubgroupInfo => 'This protocol belongs to a subgroup';

  @override
  String get settingsSaveError =>
      'Protocol could not be saved, all fields filled? Do you have sufficient group permissions? Note that a protocol can be copied for your own group.';

  @override
  String get copyTemplateToMyGroups => 'Copy protocol template';

  @override
  String get errorcopyingGroup =>
      'Protocol template could not be copied, please contact the responsible admin.';

  @override
  String get copyTemplateConfirmationContent =>
      'The protocol template is copied to those groups in which sufficient editing authorizations are available.';

  @override
  String get exportTemplateButton => 'Export';

  @override
  String get exportTemplateConfirmationContent =>
      'The protocol template will be downloaded and can later be imported as a new template.';

  @override
  String get errorExportingTemplate =>
      'Protocol template could not be exported.';

  @override
  String get successExportingTemplate => 'Protocol template exported.';

  @override
  String get importTemplateButton => 'Import';

  @override
  String get errorImportingTemplate =>
      'Protocol template could not be imported.';

  @override
  String get templateVersionUnavailableError =>
      'The template in this protocol\'s version could not be loaded. Please check your internet connection and open the protocol again.';

  @override
  String get templateUnavailablePdfHint =>
      'The template of this protocol is not available, so it can\'t be displayed here. The protocol can be downloaded as a PDF.';

  @override
  String get oldTemplateError =>
      'There is no longer a protocol template available for this protocol.';

  @override
  String get statisticsFetchError =>
      'No statistics could be loaded for this protocol, possibly no completed protocols available.';

  @override
  String get statsFieldAnalysis => 'Field Analysis';

  @override
  String get statsSelectField => 'Select Field';

  @override
  String get statsFieldActiveTag => 'Current';

  @override
  String get statsFieldHistoricalTag => 'Historical';

  @override
  String get statsFieldOwnTextOption => 'Custom text (not in the list)';

  @override
  String get statsFieldValues => 'Field Values';

  @override
  String get statsUniqueValues => 'Unique Values';

  @override
  String get statsProtocolsWithField => 'Protocols with this field';

  @override
  String get statsValueDistribution => 'Value Distribution';

  @override
  String get statsMonthlyDistribution => 'Monthly Distribution';

  @override
  String get statsWeeklyDistribution => 'Weekly Distribution';

  @override
  String get statsCompareTimePeriods => 'Compare Time Periods';

  @override
  String get statsFindFieldValue => 'Find protocols with field value';

  @override
  String get optional => '(Optional)';

  @override
  String get statsPeriod1 => 'Period 1';

  @override
  String get statsPeriod2 => 'Period 2';

  @override
  String get statsComparison => 'Comparison';

  @override
  String get statsCountDifference => 'Count Difference';

  @override
  String get statsPercentageChange => 'Percentage Change';

  @override
  String get statsChartWeekday => 'Weekday Chart';

  @override
  String get statsChartHourly => 'Hourly Chart';

  @override
  String get statsNoData => 'No data available';

  @override
  String get statsShowProtocols => 'Show Protocols';

  @override
  String get statsEmptyValue => 'Empty';

  @override
  String get statsLoadMore => 'Load More';

  @override
  String get statsProtocolCount => 'Protocols';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsTrendUp => 'Rising';

  @override
  String get statsTrendDown => 'Falling';

  @override
  String get statsTrendStable => 'Stable';

  @override
  String get deleteRoleFromGroupTitle => 'Delete role?';

  @override
  String get deleteRoleFromGroupContent =>
      'The role will be permanently deleted. All members will be removed.';

  @override
  String get deleteRoleFromGroupError => 'The role could not be deleted.';

  @override
  String get backendServiceInfoTitle => 'Welcome!';

  @override
  String backendServiceInfoBody(String serverExample) {
    return 'You need a valid license to use the app. Then enter your customer code in the field below (e.g., musterverein) or the full server address (e.g., $serverExample). Don\'t have a license or customer code? For more information, click on the link to the manufacturer\'s website below.';
  }

  @override
  String get manufacturerWebsite => 'About us';

  @override
  String get groupsHirarchieButton => 'Hierarchy';

  @override
  String get addChildGroupFirst => 'New sub-group in ';

  @override
  String get hierarchyTemplatesViewTitle => 'Visible protocol templates';

  @override
  String get hierarchyTemplatesViewContent =>
      'The added protocol templates are inherited by the subgroup and can be filled.';

  @override
  String get hierarchyTemplatesEvaluateTitle => 'Evaluable protocol templates';

  @override
  String get hierarchyTemplatesEvaluateContent =>
      'Der Untergruppe ist es möglich ausgefüllte Protokolle dieser hinzugefügten Protokollvorlagen zu bewerten (nur im Kontext dieser und allen folgenden Untergruppen).';

  @override
  String get groupIsArchived => 'Archived';

  @override
  String get hideArchivedGroupsLabel => 'Hide archived groups';

  @override
  String get hideHierarchyGroupsLabel =>
      'Hide groups only visible via hierarchy';

  @override
  String get hierarchyTemplateVisibleText => 'Shared template';

  @override
  String get hierarchyTemplatesApplyToBranchTooltip => 'Apply to entire branch';

  @override
  String get hierarchyTemplatesRemoveBranchConfirmTitle =>
      'Remove template from entire branch?';

  @override
  String hierarchyTemplatesRemoveBranchConfirmContent(int count) {
    return 'This will also remove the template from $count subgroups. Continue?';
  }

  @override
  String get hierarchyTemplateAddButton => 'Add';

  @override
  String get hierarchyTemplateRemoveButton => 'Remove';

  @override
  String get hierarchyTemplatesNoneAvailable => 'No templates available';

  @override
  String get archiveGroupError =>
      'A group that has subgroups cannot be removed!';

  @override
  String get archiveGroupConfirmationTitle => 'Remove group?';

  @override
  String archiveGroupConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other':
          ' If you encounter any issues, please fill out the web form at $contact.',
    });
    return 'The group will remain visible as archived to authorized users but can no longer be used.$_temp0';
  }

  @override
  String get appUpdateNeeded => 'Update required';

  @override
  String get appUpdateMessage => 'Please update the app to continue.';

  @override
  String get appUpdateButton => 'Update now';

  @override
  String get earlyAccessUpdateTitle => 'New version available';

  @override
  String get earlyAccessUpdateMessage =>
      'Your organisation takes part in the HvO-Connect early access program and gets new features before everyone else. A new version is ready for you, please download it here.';

  @override
  String get earlyAccessUpdateHintIos => 'This requires the TestFlight app.';

  @override
  String get earlyAccessUpdateHintAndroid =>
      'Please sign in with the Google account you also use in the Play Store.';

  @override
  String get earlyAccessUpdateButton => 'Download new version';

  @override
  String get earlyAccessShowGuide => 'Show guide';

  @override
  String get earlyAccessBadgeLabel => 'Early Access';

  @override
  String get earlyAccessSheetTitle => 'Early access program';

  @override
  String get earlyAccessSheetMessage =>
      'Your organisation tests new versions of HvO-Connect before they are officially released, so you get new features earlier. Occasionally something may not work perfectly yet. Your feedback helps us a lot.';

  @override
  String get earlyAccessGuideButton => 'Guide for your device';

  @override
  String get earlyAccessMoreInfo => 'More about the program';

  @override
  String get earlyAccessDownloadLatest => 'Download latest version';

  @override
  String get copy => 'Copy';

  @override
  String get urlCopiedNotification => 'URL copied to clipboard';

  @override
  String get urlCopiedNotificationFailed => 'URL could not be copied';

  @override
  String get existingGroupsTitle => 'Define existing group as a subgroup';

  @override
  String get noExistingGroupsFailureInfo =>
      'No groups exist yet. Please create a new group first.';

  @override
  String get successAddingExistingGroupToAnother =>
      'Group successfully added as a subgroup.';

  @override
  String get errorAddingExistingGroupToAnother =>
      'Could not add group as a subgroup. This group might already have a parent group.';

  @override
  String get addExistingChildGroupToAnotherButton =>
      'Define selected group as a subgroup';

  @override
  String get saveNewGroupButton => 'Create new group';

  @override
  String get statisticsInfoDialog =>
      'The statistics shown here are based on the filled protocols for the selected template. Only protocols in groups you have access to are displayed. If you have the read_child_group_statistics permission, protocols from subgroups are included as well. However, you can prevent this by selecting the optional checkbox.';

  @override
  String get selectStartDateShort => 'Start date';

  @override
  String get selectEndDateShort => 'End date';

  @override
  String get selectStatus => 'Status';

  @override
  String get selectGroupFilter => 'Group';

  @override
  String get selectProtocolFilter => 'Protocol';

  @override
  String get filterButtonLabel => 'Filter';

  @override
  String get filterSheetTitle => 'Filter protocols';

  @override
  String get resetFiltersButtonLabel => 'Reset';

  @override
  String get applyFiltersButtonLabel => 'Apply';

  @override
  String get onlyShowOwnGroups => 'Only show protocols from own groups';

  @override
  String get errorShowingNotifications =>
      'Notification settings could not be loaded.';

  @override
  String get noAccountEmailFound => 'No email address found for this account.';

  @override
  String get errorSavingNotificationSettings =>
      'Notification settings could not be saved.';

  @override
  String get notificationTitle => 'Notifications';

  @override
  String get notifyIfDeclinedText =>
      'Notify me if one of my protocols was declined';

  @override
  String get notifyIfApprovedText =>
      'Notify me if one of my protocols was approved';

  @override
  String get notifyIfTooLongDraftText =>
      'Notify me if one of my protocols stays in draft status for too long';

  @override
  String get notificationInfoAgreement =>
      'By enabling notifications, you agree that emails will be sent for the selected events.';

  @override
  String get diveraKeyLabel => 'Divera 24/7 Accesskey';

  @override
  String get diveraKeyHelperText =>
      'This key allows alarm data to be automatically transferred into protocols. You can find it in the Divera 24/7 app under Administration -> Settings -> API.';

  @override
  String get diveraImportButton => 'Import from Divera 24/7';

  @override
  String get diveraImportNoIdError => 'Please enter an alarm ID first.';

  @override
  String get diveraImportSuccess => 'Data successfully imported from Divera.';

  @override
  String get diveraImportError => 'Error importing data from Divera.';

  @override
  String get signatureEmptyError => 'No signatures present.';

  @override
  String get errorDecodingSignature => 'Error decoding the signature.';

  @override
  String get signatureTooLarge =>
      'The signature is too large and uses too much memory. Please draw it smaller.';

  @override
  String get alarmAutofillOptionId => 'Alarmkey';

  @override
  String get alarmWithIdNotFound =>
      'No alarm found with this key. Imported data from the last alarm.';

  @override
  String get alarmAutofillOptionMessageText => 'Alarm text';

  @override
  String get alarmAutofillOptionKeyword => 'Keyword';

  @override
  String get alarmAutofillOptionAlarmTime => 'Alarm time';

  @override
  String get alarmAutofillOptionAddress => 'Address';

  @override
  String get alarmAutofillOptionPatientName => 'Patient name';

  @override
  String get alarmAutofillOptionVehicles => 'Vehicles';

  @override
  String get protocolTemplateFieldAlarmAutofillInfo =>
      'This field can automatically import data from Divera and Alamos.';

  @override
  String get protocolTemplateFieldExtraInfoAlarmAutofill =>
      'Note: Only the fields selected here will be filled automatically later.';

  @override
  String get autoimportNoAlarmDataFound => 'No data found for import.';

  @override
  String get autoimportNotLoggedIn =>
      'Data import not possible, no user is logged in.';

  @override
  String get autoimportNoProtocolWritePermissions =>
      'Data import not possible, insufficient permission to create protocols.';

  @override
  String get autoimportNoGroupsAvailableForTemplate =>
      'Data import not possible, no groups with permission to create protocols available.';

  @override
  String get autoimportGroupSelectionError =>
      'Error selecting the group for data import.';

  @override
  String get autoimportAlarmDataImportedSuccessfully =>
      'Data imported successfully.';

  @override
  String get autoimportAlarmDataImportError => 'Error during data import.';

  @override
  String get autoimportRecievedDataFromService => 'Data import from';

  @override
  String get autoimportNoTemplatesWithAlarmAutofillField =>
      'Data import not possible, there is no protocol template with an auto-fill field available.';

  @override
  String get autoimportTitleSelectTempateForImport =>
      'Select template for data import';

  @override
  String get autoimportContentChooseTemplate =>
      'Please select a protocol template for which the data should be imported:';

  @override
  String get hiorgSetupTitle => 'HiOrg has not yet been configured!';

  @override
  String hiorgSetupMessage(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '.',
      'other': ' or support at $contact.',
    });
    return 'To log in via HiOrg, you must first configure it. Ideally, this should be done via a HiOrg login with a service account and a sufficiently long token validity period. If you have any questions, please contact your administrator$_temp0';
  }

  @override
  String get hiorgSetupSuccess => 'HiOrg successfully configured';

  @override
  String get hiorgSetupFailed => 'HiOrg configuration failed';

  @override
  String get continueButton => 'Continue';

  @override
  String get hiOrgConfigTitle => 'Configure HiOrg groups';

  @override
  String get hiOrgConfigInfo =>
      'This setting can be used to replicate HiOrg\'s group permission logic. As in HiOrg, under System -> Settings -> Groups/Employee list you can select which members of a group are not allowed to see the others. Please note that these settings must be configured separately. It is not possible to import them from HiOrg! Please note: If a member is also assigned to another group for which this restriction does not apply, the entire member list can also be viewed.';

  @override
  String get hiOrgCannotSeeOtherGroups =>
      'Members cannot see users from other groups';

  @override
  String get hiOrgCannotSeeOtherGroupsLabel => 'Cannot see other groups';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel =>
      'Cannot see other groups even with advanced permissions';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Members cannot see users from other groups even with advanced permissions';

  @override
  String get hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Members can see users from other groups with advanced permissions';

  @override
  String get hiOrgCanSeeOtherGroups =>
      'Members can see users from other groups';

  @override
  String get savedHiOrgDataSuccessfully => 'HiOrg settings saved successfully';

  @override
  String get errorSavingHiOrgData => 'Error saving data';

  @override
  String get hiOrgConfigInfoLinkText => 'HiOrg documentation';

  @override
  String get noHiOrgDataAvailable =>
      'No data available from HiOrg, possibly missing group assignments of users in HiOrg?';

  @override
  String get protocolFillableFieldSingleUserDialogHiOrgInfoMessage =>
      'The users shown here are based on HiOrg’s group visibility rules. Only users who are visible to you according to HiOrg are displayed. If you expect more users to be shown here, please check the group visibility settings in HiOrg and HvO-Connect.';

  @override
  String get hiOrgReconfigureTitle => 'Reconfigure HiOrg';

  @override
  String get hiOrgReconfigureAcceptButton => 'Reconfigure';

  @override
  String get hiOrgReconfigureContent =>
      'We offer the option to reconfigure HiOrg in case of an error. This mainly reloads all groups and users as well as their HiOrg permissions. WARNING: This can only be executed by an admin with the appropriate permissions. We recommend using the same service account as at the beginning. Reconfiguring HiOrg is not necessary if only the group assignments of users have changed. This is only necessary if there are problems with the current HiOrg configuration.';

  @override
  String get hiOrgReconfigureContentButton =>
      'Before continuing, please read the information about reconfiguring HiOrg (info icon). A logout will follow afterwards. Make sure that no local protocols are still open, otherwise they will be lost!';

  @override
  String get hiOrgReconfigurationFailed => 'HiOrg reconfiguration failed';

  @override
  String get odometerStatisticsTab => 'Odometer';

  @override
  String get odometerSelectVehicle => 'Select vehicle';

  @override
  String get odometerNoVehicles => 'No odometer field found in this template.';

  @override
  String get odometerResultTitle => 'Odometer Statistics';

  @override
  String get odometerVehicle => 'Vehicle';

  @override
  String get odometerPeriod => 'Period';

  @override
  String get odometerTotalKm => 'Total distance';

  @override
  String get odometerMonths => 'Months';

  @override
  String get odometerAvgPerMonth => 'Avg. per month';

  @override
  String get odometerCurrentKm => 'Current mileage';

  @override
  String get loadingMessage => 'Just a little more patience';

  @override
  String get perfusorFieldDrug => 'Drug';

  @override
  String get perfusorFieldRate => 'Rate';

  @override
  String get perfusorFieldRateUnit => 'Rate unit';

  @override
  String get perfusorFieldConcentration => 'Concentration';

  @override
  String get perfusorFieldConcentrationUnit => 'Concentration unit';

  @override
  String get perfusorFieldVolume => 'Total volume';

  @override
  String get perfusorFieldStart => 'Start';

  @override
  String get perfusorFieldStop => 'Stop';

  @override
  String get perfusorFieldLabel => 'Perfusor';

  @override
  String get protocolTemplateFieldPerfusorInfo =>
      'You can enter data for a perfusor here.';

  @override
  String get aidServicesFieldPatientName => 'Patient name';

  @override
  String get aidServicesFieldTime => 'Time';

  @override
  String get aidServicesFieldAidDescription => 'Assistance';

  @override
  String get multipleAidServicesFieldLabel => 'Various types of assistance';

  @override
  String get protocolTemplateFieldAidServicesInfo =>
      'Data for multiple types of assistance can be entered here. For example, for medical services at events.';

  @override
  String get permissionSystemExportDescription =>
      'Allows export and import of system data (encrypted).';

  @override
  String get systemExportPageTitle => 'System Export / Import';

  @override
  String get systemExportBetaWarning =>
      'Beta feature: This feature is still under development. Do not use it in production without creating a backup first.';

  @override
  String get systemExportStartButton => 'Start Export';

  @override
  String get systemExportImportButton => 'Import';

  @override
  String get systemExportStartDialogTitle => 'Create New Export';

  @override
  String get systemExportKeyBannerInfo =>
      'The decryption key is only transferred via the app. After the export, open this app on an authorized device to start the download.';

  @override
  String get systemExportScopeLabel => 'Scope';

  @override
  String get systemExportScopeAll => 'Everything';

  @override
  String get systemExportScopeGroups => 'Groups only';

  @override
  String get systemExportDateRangeLabel => 'Date range (optional)';

  @override
  String get systemExportDateFrom => 'From';

  @override
  String get systemExportDateTo => 'To';

  @override
  String get systemExportDateRangeError =>
      'The end date must be after the start date.';

  @override
  String get systemExportContentLabel => 'Contents';

  @override
  String get systemExportIncludeTemplates => 'Include templates';

  @override
  String get systemExportIncludeProtocols => 'Include protocols';

  @override
  String get systemExportStatusPending => 'In progress';

  @override
  String get systemExportStatusCompleted => 'Completed';

  @override
  String get systemExportStatusFailed => 'Failed';

  @override
  String get systemExportDownloadButton => 'Download & decrypt';

  @override
  String get systemExportDownloadSuccess => 'Export downloaded successfully';

  @override
  String get systemExportSaveDialogTitle => 'Save export as …';

  @override
  String get systemExportDeleteTitle => 'Delete export';

  @override
  String systemExportDeleteConfirmation(String name) {
    return 'Do you want to permanently delete the export \"$name\"?';
  }

  @override
  String get systemExportDeletedSuccess => 'Export deleted successfully';

  @override
  String get systemExportStartedSuccess =>
      'Export started – you will receive an e-mail when it is ready.';

  @override
  String get systemExportEmpty => 'No exports available';

  @override
  String get systemExportLoadError => 'Exports could not be loaded';

  @override
  String get systemExportErrorGeneric => 'An error occurred. Please try again.';

  @override
  String get systemImportDialogTitle => 'System Import';

  @override
  String get systemImportUseFileUpload => 'Upload file';

  @override
  String get systemImportObjectNameLabel => 'Export file name (object name)';

  @override
  String get systemImportObjectNameRequired => 'Please enter the file name.';

  @override
  String get systemImportKeyLabel => 'AES key (hex)';

  @override
  String get systemImportKeyRequired => 'Please enter the AES key.';

  @override
  String get systemImportKeyLengthError =>
      'The key must be exactly 64 hex characters long.';

  @override
  String get systemImportKeyFormatError =>
      'The key may only contain hex characters (0–9, a–f).';

  @override
  String get systemImportKeyHint =>
      'The key is only held in memory on this device and is never stored.';

  @override
  String get systemImportDropzoneHint => 'Tap to select a .zip file';

  @override
  String get systemImportDropzoneSubHint => 'Only .zip files are accepted';

  @override
  String get systemImportStartButton => 'Start import';

  @override
  String get systemImportInProgress => 'Import in progress…';

  @override
  String get systemImportSuccess => 'Import completed successfully';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get retryButton => 'Try again';

  @override
  String get templatesStillLoadingMessage =>
      'The protocol templates are still loading. Please wait a moment.';

  @override
  String get dateTimeFieldLabel => 'Date & Time';

  @override
  String get measurementTimeSeriesFieldLabel => 'Measurement Time Series';

  @override
  String get protocolTemplateFieldDateTimeInfo =>
      'This field captures a date and time in one combined step.';

  @override
  String get protocolTemplateFieldMeasurementTimeSeriesInfo =>
      'This field captures a series of measurements with timestamps. Any number of entries can be added. If NIBP or IBP is present as an option, standalone Sys and Dia fields are automatically hidden during entry, since blood pressure is already captured combined there.';

  @override
  String get protocolFillableFieldDateTimePlaceholder =>
      'Date & time not yet selected';

  @override
  String get protocolFillableFieldDateTimeSetButton => 'Set date & time';

  @override
  String get measurementTimeSeriesAddEntry => 'Add entry';

  @override
  String get measurementTimeSeriesTimestamp => 'Timestamp';

  @override
  String get measurementTimeSeriesType => 'Type';

  @override
  String get measurementTimeSeriesValue => 'Value';

  @override
  String get measurementTimeSeriesNoEntries => 'No entries';

  @override
  String get measurementFieldSys => 'Systolic (Sys)';

  @override
  String get measurementFieldDia => 'Diastolic (Dia)';

  @override
  String get backendQrScanButton => 'Scan QR code';

  @override
  String get backendQrScannerTitle => 'Scan QR code';

  @override
  String get backendQrScannerClose => 'Close scanner';

  @override
  String get backendQrScannerTorch => 'Torch';

  @override
  String get backendQrScannerSwitchCamera => 'Switch camera';

  @override
  String get backendQrScannerError => 'Camera error';

  @override
  String get backendQrPermissionDenied => 'No camera access';

  @override
  String get backendQrPermissionDeniedBody =>
      'Please grant camera access in your device settings.';

  @override
  String get backendQrResultTitle => 'QR code detected';

  @override
  String get backendQrResultUse => 'Use';

  @override
  String get backendQrResultCopy => 'Copy';

  @override
  String get backendQrResultShare => 'Share';

  @override
  String get backendQrResultOpen => 'Open';

  @override
  String get backendQrResultRescan => 'Scan again';

  @override
  String get serverQrShowTooltip => 'Show QR code';

  @override
  String get serverQrDialogCopyButton => 'Copy';

  @override
  String get serverQrDialogShareButton => 'Share';

  @override
  String get serverQrDialogCloseButton => 'Close';

  @override
  String get licensesPageTitle => 'Open Source Licenses';

  @override
  String get licensesProfileTileSubtitle => 'Used libraries and their licenses';

  @override
  String get licensesPageFallbackTooltip => 'Open standard license page';

  @override
  String get licensesPageLoading => 'Loading licenses …';

  @override
  String get licensesPageEmpty => 'No packages found.';

  @override
  String get licensesPageSearchHint => 'Search package …';

  @override
  String get licensesPageSearchClear => 'Clear search';

  @override
  String get licensesPageRetry => 'Try again';

  @override
  String licensesPageErrorLoading(Object error) {
    return 'Failed to load licenses:\n$error';
  }

  @override
  String get licensesCopyButton => 'Copy';

  @override
  String get licensesShareButton => 'Share';

  @override
  String licensesCopiedSnackbar(Object packageName) {
    return 'License of \"$packageName\" copied.';
  }

  @override
  String licensesShareSubject(Object packageName) {
    return 'Open-Source License: $packageName';
  }

  @override
  String get injuryMapFieldLabel => 'Injury Map';

  @override
  String get protocolTemplateFieldInjuryMapInfo =>
      'This field allows capturing injuries on a body map with an optional photo and description.';

  @override
  String get injuryMapAddInjury => 'Add Injury';

  @override
  String get injuryMapFrontView => 'Front';

  @override
  String get injuryMapBackView => 'Back';

  @override
  String get injuryMapDescriptionLabel => 'Description';

  @override
  String get injuryMapPickCamera => 'Take Photo';

  @override
  String get injuryMapPickGallery => 'From Gallery';

  @override
  String get injuryMapNoEntries => 'No injuries recorded';

  @override
  String get injuryMapTapToAdd =>
      'Tap on the body to add an injury. Tap a marker to delete it.';

  @override
  String get injuryMapDeleteTooltip => 'Delete injury';

  @override
  String get injuryMapDeleteConfirm =>
      'Do you really want to delete this injury?';

  @override
  String get injuryMapDeleteConfirmButton => 'Delete';

  @override
  String get mandatoryFieldDeactivatedByRuleset =>
      'Mandatory field deactivated by rule';

  @override
  String get ruleset => 'Ruleset';

  @override
  String get addRule => 'Add rule';

  @override
  String get createNewRuleset => 'Create new ruleset';

  @override
  String get rulesetSelectionMissing =>
      'Please select a field and an action for a target field';

  @override
  String get rulesetAddedSaveReminder =>
      'Ruleset added. Do not forget to save!';

  @override
  String get activeRulesets => 'Active rulesets';

  @override
  String get noRulesetsCreated => 'No rulesets have been created yet.';

  @override
  String get rulesetRemovedSaveReminder =>
      'Ruleset removed. Do not forget to save!';

  @override
  String get noSupportedFieldsForRuleset =>
      'There seem to be no fields that support this function. Currently supported fields: checkboxes.';

  @override
  String get triggerField => 'Trigger field';

  @override
  String get condition => 'Condition';

  @override
  String get checkboxIsActive => 'Checkbox is active';

  @override
  String get checkboxIsInactive => 'Checkbox is inactive';

  @override
  String get yesNoIsYes => 'Value is set to Yes';

  @override
  String get yesNoIsNo => 'Value is set to No';

  @override
  String get deactivateMandatoryFieldsWhenConditionMatches =>
      'If the condition is met, the following mandatory fields should be deactivated:';

  @override
  String get doNotShowFieldsWhenConditionMatches =>
      'If the condition is met, the following fields should be hidden:';

  @override
  String get showFieldsWhenConditionMatches =>
      'If the condition is met, the following fields should be displayed:';

  @override
  String get noTargetFieldsForRuleset =>
      'There are no fields that can be selected as the target for this rule.';

  @override
  String get deactivateMandatoryFields => 'Deactivate mandatory fields';

  @override
  String get hideFields => 'Hide fields';

  @override
  String get showFields => 'Show fields';

  @override
  String get volumeInFieldLabel => 'Fluid Intake';

  @override
  String get volumeOutFieldLabel => 'Fluid Output';

  @override
  String get protocolTemplateFieldVolumeInInfo =>
      'This field captures fluid intake entries such as infusions, boluses, or oral intake. Multiple entries can be added.';

  @override
  String get protocolTemplateFieldVolumeOutInfo =>
      'This field captures fluid output entries such as urine, drainage, or vomiting. Multiple entries can be added.';

  @override
  String get entryType => 'Type of liquid';

  @override
  String get substanceLabel => 'Substance';

  @override
  String get volumeLabel => 'Volume';

  @override
  String get rateLabel => 'Rate';

  @override
  String get concentrationLabel => 'Concentration';

  @override
  String get unitLabel => 'Unit';

  @override
  String get noSelectionLabel => 'No selection';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get validationErrorMessage =>
      'Invalid entry. Please check all fields.';

  @override
  String get volumeEntryTypeOralIntake => 'Oral intake';

  @override
  String get volumeEntryTypeInfusion => 'Infusion';

  @override
  String get volumeEntryTypePerfusor => 'Syringe pump';

  @override
  String get volumeEntryTypeBolus => 'Bolus';

  @override
  String get volumeEntryTypeInjection => 'Injection';

  @override
  String get volumeEntryTypeTransfusion => 'Transfusion';

  @override
  String get volumeEntryTypeFlush => 'Flush';

  @override
  String get volumeEntryTypeUrine => 'Urine';

  @override
  String get volumeEntryTypeBloodLoss => 'Blood loss';

  @override
  String get volumeEntryTypeVomiting => 'Vomiting';

  @override
  String get volumeEntryTypeDrainage => 'Drainage';

  @override
  String get volumeEntryTypeStool => 'Stool';

  @override
  String get volumeEntryTypeOther => 'Other';

  @override
  String get templateMustHaveAtLeastOneGroup =>
      'The template must be assigned to at least one group. It will not be saved as long as no group is selected.';

  @override
  String get sendTestEmailButton => 'Send test email';

  @override
  String get testEmailSentSuccess => 'Test email sent successfully.';

  @override
  String get testEmailNoEmail =>
      'No email address configured. Please save settings first.';

  @override
  String get testEmailSmtpError =>
      'Test email could not be sent (SMTP error). Please inform the server administrator.';

  @override
  String get testEmailUnknownError =>
      'Test email could not be sent. Please try again.';

  @override
  String get mandatoryFieldsTitle => 'Required fields';

  @override
  String get allMandatoryFieldsCompleted =>
      'All required fields in this category have been completed.';

  @override
  String get oneMandatoryFieldMissing => 'One required field is still missing.';

  @override
  String get multipleMandatoryFieldsMissing =>
      'Several required fields are still missing.';

  @override
  String get categoryComplete => 'Category complete';

  @override
  String get nextMandatoryField => 'Go to next required field';

  @override
  String get csvIsBeingGenerated => 'CSV is being generated …';

  @override
  String get downloadCsvButton => 'Download CSV';

  @override
  String get safeCsvButton => 'Save CSV';

  @override
  String get csvGenerationFailed =>
      'The CSV could not be generated. Please try again.';

  @override
  String get basisStatisticsTitle => 'Basic statistics';

  @override
  String get statisticsCsvSimplifiedHint =>
      'The values shown here are simplified due to their complexity. For a more detailed and extended analysis, use the CSV export. For now, it is only available in German.';

  @override
  String get statisticsCsvExtendedComingSoon =>
      'Extended CSV statistics for this section are in development.';

  @override
  String get importChooserTitle => 'Import template';

  @override
  String get importFromFileOption => 'From file';

  @override
  String get importFromFileOptionSubtitle =>
      'Select a JSON file from your device';

  @override
  String get importFromLibraryOption => 'From template library';

  @override
  String get importFromLibraryOptionSubtitle =>
      'Choose from predefined protocol templates';

  @override
  String get predefinedTemplateLibraryTitle => 'Template library';

  @override
  String get predefinedTemplatesFetchError =>
      'Predefined templates could not be loaded.';

  @override
  String get noPredefinedTemplatesMessage =>
      'No predefined templates available.';

  @override
  String get categoryCount => 'Number of categories';

  @override
  String get predefinedTemplateDetailTitle => 'Template preview';

  @override
  String get noSchemaCategoriesMessage =>
      'This template does not contain any categories.';

  @override
  String get useThisTemplateButton => 'Use template';

  @override
  String get importPredefinedTemplateDialogTitle => 'Import template';

  @override
  String get importTemplateGroupsHint =>
      'Select the group(s) the new template should belong to.';

  @override
  String get templateImportedSuccessfully => 'Template imported successfully.';

  @override
  String get errorImportingPredefinedTemplate =>
      'Template could not be imported from the library.';

  @override
  String predefinedTemplateBadgeShort(String version) {
    return 'System template · Version: $version';
  }

  @override
  String get predefinedTemplateGenericBadge => 'Based on a library template';

  @override
  String get expertModeLabel => 'Expert mode';

  @override
  String get expertModeWarningTitle => 'Activate expert mode?';

  @override
  String get expertModeWarningContent =>
      'In expert mode you can edit the schema, language, approval process, actions, protocol name fields and groups. Changes to the schema cannot be undone.';

  @override
  String get predefinedSettingsLockedInfo =>
      'These settings are locked because this template is based on a library template. Activate expert mode in the edit screen to change them.';

  @override
  String get categoryViewOnlyInfo =>
      'View only: activate expert mode to edit this category.';

  @override
  String get vehicleManagementButton => 'Manage vehicles';

  @override
  String get vehicleManagementInfo =>
      'Here you can create, edit and archive the vehicles belonging to this group.';

  @override
  String get vehicleFahrzeugkennungLabel => 'Vehicle ID';

  @override
  String get vehicleKennzeichenLabel => 'License plate';

  @override
  String get vehicleResponsibleUserLabel => 'Responsible person';

  @override
  String get vehicleResponsibleUserNone => 'No responsible person';

  @override
  String get vehicleInitialOdometerLabel => 'Initial odometer reading (km)';

  @override
  String get vehicleCurrentOdometerLabel => 'Current odometer reading';

  @override
  String get vehicleNextMonthEndCheckLabel => 'Month-end check due date';

  @override
  String get vehicleLastMonthEndCheckLabel => 'Last month-end check';

  @override
  String get vehicleAddButton => 'Add vehicle';

  @override
  String get vehicleArchiveTooltip => 'Remove vehicle';

  @override
  String get vehicleCreateError => 'The vehicle could not be created.';

  @override
  String get vehicleSaveError => 'The vehicle could not be saved.';

  @override
  String get vehicleArchiveError => 'The vehicle could not be removed.';

  @override
  String get vehicleLoadError => 'The vehicles could not be loaded.';

  @override
  String get vehicleEmptyState => 'No vehicles in this group.';

  @override
  String get vehicleArchiveConfirmationTitle => 'Remove vehicle?';

  @override
  String vehicleArchiveConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other':
          ' If you run into issues, please use the contact form at $contact.',
    });
    return 'This action cannot be undone on your own.$_temp0';
  }

  @override
  String get vehicleSetDueDateButton => 'Set date';

  @override
  String get vehicleClearDueDateButton => 'Clear';

  @override
  String get vehicleNoDueDateSet => 'Not set';

  @override
  String get vehicleFahrzeugkennungRequired => 'Vehicle ID is required.';

  @override
  String get vehicleKennzeichenRequired => 'License plate is required.';

  @override
  String get vehicleMarkUnavailableTooltip => 'Mark vehicle as unavailable';

  @override
  String get vehicleMarkAvailableTooltip => 'Mark vehicle as available again';

  @override
  String get vehicleUnavailableReasonDialogTitle =>
      'Mark vehicle as unavailable';

  @override
  String get vehicleUnavailableReasonDialogContent =>
      'Please provide a reason, e.g. \"In the workshop\".';

  @override
  String get vehicleUnavailableReasonHint => 'Reason';

  @override
  String get vehicleUnavailableReasonRequired => 'A reason is required.';

  @override
  String get vehicleMarkAvailableConfirmationTitle =>
      'Mark vehicle as available again?';

  @override
  String get vehicleMarkAvailableConfirmationContent =>
      'The vehicle will be marked as available again.';

  @override
  String get vehicleMarkUnavailableError =>
      'The vehicle could not be marked as unavailable.';

  @override
  String get vehicleMarkAvailableError =>
      'The vehicle could not be marked as available.';

  @override
  String get vehicleStatusAvailable => 'Available';

  @override
  String get vehicleStatusUnavailable => 'Unavailable';

  @override
  String get vehicleSharedWithSubgroupsLabel => 'Share with subgroups';

  @override
  String get vehicleSharedWithSubgroupsHint =>
      'The vehicle will also be visible in all subgroups and usable in the logbook.';

  @override
  String get vehicleInheritedBadge => 'Inherited';

  @override
  String get vehicleInheritedTooltip => 'Vehicle of a parent group';

  @override
  String get vehicleUnavailableSinceLabel => 'Unavailable since';

  @override
  String get vehicleUnavailableReasonLabel => 'Reason';

  @override
  String get vehicleTripFieldLabel => 'Logbook entry';

  @override
  String get protocolTemplateFieldVehicleTripInfo =>
      'This field records a trip with a vehicle of the group: vehicle, odometer reading, usage period, purpose, and driver/co-driver. NOTE: this field is always mandatory.';

  @override
  String get vehicleTripVehicleLabel => 'Vehicle';

  @override
  String get vehicleTripSelectVehicleButton => 'Select vehicle';

  @override
  String get vehicleTripChangeVehicleButton => 'Change vehicle';

  @override
  String get vehicleTripNoVehicleSelected => 'No vehicle selected';

  @override
  String get vehicleTripNoVehiclesAvailable => 'No vehicles in this group.';

  @override
  String get vehicleTripOdometerRefreshError =>
      'Could not load the current odometer reading, using the last known value instead.';

  @override
  String get vehicleTripOdometerMayBeStaleWarning =>
      'Taken from offline cache - may be outdated, please check the odometer reading.';

  @override
  String get vehicleTripSelectVehicleDialogTitle => 'Select vehicle';

  @override
  String get vehicleTripStartLabel => 'Odometer start';

  @override
  String get vehicleTripEndLabel => 'Odometer end';

  @override
  String get vehicleTripUsageStartLabel => 'In use from';

  @override
  String get vehicleTripUsageEndLabel => 'In use until';

  @override
  String get vehicleTripUsagePeriodInvalid =>
      'The end of use must be after the start of use.';

  @override
  String get vehicleTripPurposeLabel => 'Purpose of the trip';

  @override
  String get vehicleTripPresetPurposes => 'Preset purposes';

  @override
  String get vehicleTripPresetPurposesInfo =>
      'When filling in, only one of these purposes can be chosen, no free text.';

  @override
  String vehicleTripPurposeNoLongerAvailable(String purpose) {
    return 'The previous purpose \"$purpose\" is no longer offered. Please choose a purpose.';
  }

  @override
  String get protocolTemplateFieldsOptionEmptyError =>
      'Option must not be empty';

  @override
  String get protocolTemplateFieldsOptionDuplicateError =>
      'This option already exists';

  @override
  String get vehicleTripDriverLabel => 'Driver';

  @override
  String get vehicleTripCoDriverLabel => 'Co-driver (optional)';

  @override
  String get vehicleTripSelectDriverButton => 'Select driver';

  @override
  String get vehicleTripSelectCoDriverButton => 'Add co-driver';

  @override
  String get vehicleTripSelectDriverDialogTitle => 'Select driver';

  @override
  String get vehicleTripSelectCoDriverDialogTitle => 'Select co-driver';

  @override
  String get vehicleTripPersonPickerInfo =>
      'Pick a group member from the list, or enter a name below instead, e.g. for people without an account.';

  @override
  String get vehicleTripPersonPickerFreeTextLabel => 'Enter name manually';

  @override
  String get vehicleTripUseFreeTextNameButton => 'Use';

  @override
  String get vehicleTripNotSpecified => 'Not specified';

  @override
  String get deprecatedFieldBadge => 'Deprecated';

  @override
  String get deprecatedOdometerTooltip =>
      'This field is deprecated. Please use the logbook field instead.';

  @override
  String get newFieldBadge => 'New';

  @override
  String get vehicleTripCsvExportTab => 'Vehicle Trip Export';

  @override
  String get vehicleTripCsvExportInfo =>
      'Export the vehicle logbook as CSV – choose a group and a time period.';

  @override
  String get vehicleTripSelectGroupInfo =>
      'Select a group to configure the export.';

  @override
  String get vehicleTripCsvExportDialogInfo =>
      'The export contains a ZIP archive with one folder per group. Inside, each vehicle gets its own CSV file with the current odometer reading, total kilometers driven in the period, number of trips and the average per month, followed by one row per trip (period, driver, co-driver, purpose, start/end odometer, kilometers driven). Vehicles without any trips in the period still get a CSV file, showing that there was no activity.';

  @override
  String get selectGroupButton => 'Choose group';

  @override
  String get newVehicleTripCsvExportTooltip =>
      'New: export the vehicle logbook as CSV.';

  @override
  String get helperHoursCsvExportTab => 'Helper Hours';

  @override
  String get helperHoursCsvExportInfo =>
      'Adds up the hours from a helper hours field across all protocols.';

  @override
  String get newHelperHoursCsvExportTooltip => 'New: helper hours as CSV.';

  @override
  String get helperHoursInfo =>
      'For every helper entry (from - until) of the helper hours field, the duration is added up across all protocols. The CSV export contains one file per filling group with the total helper hours, the number of different helpers, the hours per helper and a list of all entries. Incomplete entries are not counted and are marked there.';

  @override
  String get helperHoursNoField => 'This template has no helper hours field.';

  @override
  String get helperHoursFieldLabel => 'Evaluated field';

  @override
  String get fieldSumCsvExportTab => 'Sum Statistics';

  @override
  String get fieldSumCsvExportInfo =>
      'Adds up numbers from a text field across all protocols.';

  @override
  String get fieldSumFieldHint =>
      'Only works for text fields that contain numbers. Values that are not a number are not counted and are marked in the CSV.';

  @override
  String get newFieldSumCsvExportTooltip =>
      'New: add up numbers from text fields as CSV.';

  @override
  String get fieldSumInfo =>
      'Adds up the number entered in the selected text field of each protocol – for example helper hours. The CSV export contains one file per filling group with total, minimum, maximum, average and median, plus a list of all protocols. Values that are not a number are not counted and are marked there.';

  @override
  String get statsBasicSubtitle =>
      'How many protocols of a template were filled in during the period.';

  @override
  String get statsBasicInfo =>
      'Counts the protocols of the selected template in the period and shows the total, the average, the busiest weekday and the distribution across the week.';

  @override
  String get statsFieldAnalysisSubtitle =>
      'Which values were entered in a field, and how often.';

  @override
  String get statsFieldAnalysisInfo =>
      'Analyses one field of the selected template: how often each value was entered and how the protocols are spread across the months. Fields from earlier versions of the template can be selected as well.';

  @override
  String get statsComparisonSubtitle => 'Compares two periods of a template.';

  @override
  String get statsComparisonInfo =>
      'Choose two periods to compare the number and distribution of the selected template\'s protocols side by side.';

  @override
  String get statsFieldValuesSubtitle =>
      'Finds protocols in which a field has a specific value.';

  @override
  String get statsFieldValuesInfo =>
      'Choose a field and a value to find all protocols of the selected template in which this value was entered. The period is optional.';

  @override
  String get statsFieldCardTitle => 'Field';

  @override
  String get statisticsCsvGermanOnly =>
      'For now, the CSV export is only available in German.';

  @override
  String get statisticsCsvComingSoonChip => 'CSV coming soon';

  @override
  String get durationCsvExportTab => 'Duration Statistics';

  @override
  String get durationCsvExportInfo =>
      'Calculates the duration between two points in time from the protocol fields, e.g. from status 3 to status 4.';

  @override
  String get durationInfo =>
      'For both begin and end, choose which field provides the time and which field provides the date. The CSV export contains one file per filling group with total, minimum, maximum, average and median, plus a list of all protocols. Protocols with missing values are not counted and are marked there.';

  @override
  String get durationMidnightInfo =>
      'If begin and end take their date from the same field and the end time is earlier than the begin time, the end is on the following day (mission across midnight) – for example, begin at 23:55 and end at 02:10 gives 2:15 h. With different date fields the values are used as entered; if the end is then before the begin, the protocol is not counted.';

  @override
  String get durationDifferentDateFieldsHint =>
      'Begin and end take their date from different fields. If the end is then before the begin – for example alarm at 23:50 and status 4 at 00:10, but with the previous day\'s date – the protocol is not counted. Choose the same date field for begin and end so that missions across midnight are calculated correctly automatically.';

  @override
  String get newDurationCsvExportTooltip =>
      'New: evaluate the duration between two points in time as CSV.';

  @override
  String get durationBeginTitle => 'Begin';

  @override
  String get durationEndTitle => 'End';

  @override
  String get durationTimeFromLabel => 'Time from';

  @override
  String get durationStatusLabel => 'Status';

  @override
  String get durationDateFromLabel => 'Date from';

  @override
  String get durationSelectFieldHint => 'Choose field';

  @override
  String get durationSelectStatusHint => 'Choose status';

  @override
  String durationDateOfStatusTimes(String field) {
    return '$field (date)';
  }

  @override
  String durationDateOfAlarm(String field) {
    return '$field (date of alarm time)';
  }

  @override
  String get durationNoTimeFields =>
      'This template has no fields a time can be read from.';

  @override
  String get fieldAnalysisNoFields =>
      'This template has no fields that can be analyzed.';

  @override
  String get fieldSumNoFields => 'This template has no text fields.';

  @override
  String get valueSearchNoFields => 'This template has no searchable fields.';

  @override
  String get multipleHelperHoursFieldLabel => 'Helper hours';

  @override
  String get protocolTemplateFieldMultipleHelperHoursInfo =>
      'Track helper hours here: for each helper a name (optionally picked from the system), plus start and end of their shift. The structure is fixed and cannot be customized.';

  @override
  String get helperHoursHelperNameLabel => 'Helper';

  @override
  String get helperHoursSelectPersonButton => 'Select helper';

  @override
  String get helperHoursSelectPersonDialogTitle => 'Select helper';

  @override
  String get helperHoursStartLabel => 'Start';

  @override
  String get helperHoursEndLabel => 'End';

  @override
  String get helperHoursEntryDialogTitle => 'Helper hours entry';

  @override
  String get helperHoursIncompleteEntryError =>
      'Please fill in helper, start and end completely.';

  @override
  String get statusTimesFieldLabel => 'Status times';

  @override
  String get protocolTemplateFieldStatusTimesInfo =>
      'This field records the status times of the mission. The following 5 times are always included and cannot be deactivated:';

  @override
  String get statusTimesOptionAlarmzeit => 'Alarm time';

  @override
  String get statusTimesOptionDatum => 'Date';

  @override
  String get statusTimesLabelStatus3 => 'Handover';

  @override
  String get statusTimesLabelStatus4 => 'Scene';

  @override
  String get statusTimesLabelStatus7 => 'Transport';

  @override
  String get statusTimesLabelStatus8 => 'Destination';

  @override
  String get statusTimesLabelEinsatzende => 'End of mission';

  @override
  String get statusTimesReducedMandatoryNotice =>
      'Handover, scene, transport, destination and end of mission are optional';

  @override
  String get statusTimesOverlapWarning =>
      'This time matches another status time - please check.';

  @override
  String get statusTimesClearEntryTooltip => 'Clear entry';

  @override
  String get statusTimesManualEntryTooltip => 'Enter manually';

  @override
  String get statusTimesConfirmEntryTooltip => 'Confirm';

  @override
  String get statusTimesExtraStaysMandatoryNotice =>
      'Note: if alarm time and/or date are activated, they remain mandatory even when the requirement is deactivated (e.g. for a mission abort).';

  @override
  String get helperHoursEndBeforeStartError => 'End must be after start.';

  @override
  String get templateSettingsAllowSharingLabel => 'Allow sharing';

  @override
  String get templateSettingsAllowSharingInfo =>
      'Approved protocols of this template may be shared with third parties, e.g. hospitals, via a time-limited link with an access code.';

  @override
  String get shareProtocol => 'Share protocol';

  @override
  String shareIntro(int minutes, int downloads) {
    return 'Creates an identifier and an access code. The protocol can then be downloaded as a PDF for $minutes minutes, at most $downloads times.';
  }

  @override
  String get shareCreate => 'Create share';

  @override
  String get shareCreateAnother => 'Create another share';

  @override
  String get shareIdentifierLabel => 'Identifier';

  @override
  String get shareCodeLabel => 'Access code';

  @override
  String get shareLinkLabel => 'Retrieval address';

  @override
  String get shareCopy => 'Copy';

  @override
  String get shareCopied => 'Copied';

  @override
  String get shareCodeSeparateHint =>
      'Pass on the access code separately from the address, e.g. by phone.';

  @override
  String get shareCodeUnavailable =>
      'The access code is only shown on the device that created the share. Revoke this share and create a new one if needed.';

  @override
  String get shareShowQr => 'Show QR code';

  @override
  String get shareHideQr => 'Hide QR code';

  @override
  String get shareQrHint =>
      'The QR code contains only the address. The access code is still required.';

  @override
  String shareExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String shareRemainingDownloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retrievals left',
      one: '1 retrieval left',
      zero: 'No retrievals left',
    );
    return '$_temp0';
  }

  @override
  String get shareRevoke => 'Revoke';

  @override
  String get shareRevoked => 'Share revoked';

  @override
  String get shareClose => 'Close';

  @override
  String get shareErrorDisabled => 'Sharing is not enabled on this system.';

  @override
  String get shareErrorNotAllowed =>
      'Sharing is not allowed for this protocol\'s template.';

  @override
  String get shareErrorNotApproved => 'Only approved protocols can be shared.';

  @override
  String get shareErrorTooMany =>
      'There are already too many active shares for this protocol. Revoke one to create a new one.';

  @override
  String get shareErrorPdfUnavailable =>
      'The signed PDF of this protocol is not available.';

  @override
  String get shareErrorForbidden =>
      'You are not allowed to share this protocol.';

  @override
  String get shareErrorNetwork =>
      'No connection to the server. Please try again later.';

  @override
  String get shareErrorUnknown => 'The share could not be created.';

  @override
  String get glasgowComaScaleFieldLabel => 'Glasgow Coma Scale (GCS)';

  @override
  String get protocolTemplateFieldGlasgowComaScaleInfo =>
      'This field records a series of GCS assessments at different points in time. Each assessment consists of eyes, verbal and motor; the total is calculated automatically. In the PDF the series appears as a chart and table. The structure is fixed and cannot be customised.';

  @override
  String get gcsAddAssessment => 'Add assessment';

  @override
  String get gcsAssessmentDialogTitle => 'GCS assessment';

  @override
  String get gcsNoAssessments => 'No assessments yet';

  @override
  String get gcsTimestamp => 'Time';

  @override
  String get gcsSum => 'Total';

  @override
  String get gcsShowPediatric => 'Show PGCS';

  @override
  String get gcsShowPediatricHint =>
      'Pediatric Glasgow Coma Scale for children up to 3 years. Only changes the description texts; scores and total stay the same.';

  @override
  String get gcsEyeTitle => 'Eye opening';

  @override
  String get gcsEyeTitlePediatric => 'Eye opening';

  @override
  String get gcsVerbalTitle => 'Best verbal response';

  @override
  String get gcsMotorTitle => 'Best motor response';

  @override
  String get gcsInvalidEntry =>
      'Incomplete or invalid assessment – please edit or delete it.';

  @override
  String get gcsEye4 => 'Spontaneous';

  @override
  String get gcsEye3 => 'To speech';

  @override
  String get gcsEye2 => 'To pain';

  @override
  String get gcsEye1 => 'No eye opening';

  @override
  String get gcsEyeC =>
      'not assessable (eyes closed, e.g. due to swelling or dressing)';

  @override
  String get gcsVerbal5 => 'converses, oriented';

  @override
  String get gcsVerbal4 => 'converses, disoriented';

  @override
  String get gcsVerbal3 => 'inappropriate words';

  @override
  String get gcsVerbal2 => 'incomprehensible sounds';

  @override
  String get gcsVerbal1 => 'no verbal response';

  @override
  String get gcsVerbalT => 'not assessable (intubated or tracheostomy)';

  @override
  String get gcsMotor6 => 'Obeys commands';

  @override
  String get gcsMotor5 => 'localises pain';

  @override
  String get gcsMotor4 => 'withdraws from pain (non-targeted)';

  @override
  String get gcsMotor3 => 'flexion synergies';

  @override
  String get gcsMotor2 => 'extension synergies';

  @override
  String get gcsMotor1 => 'no motor response';

  @override
  String get gcsPedEye3 => 'To loud speech';

  @override
  String get gcsPedEye1 => 'Eyes do not open';

  @override
  String get gcsPedVerbal5 => 'converses, coordinated conversation';

  @override
  String get gcsPedVerbal4 => 'babbles, prattles';

  @override
  String get gcsPedVerbal3 => 'cries, but consolable';

  @override
  String get gcsPedVerbal2 => 'cries, inconsolable';

  @override
  String get gcsPedVerbal1 => 'no verbal response';

  @override
  String get gcsPedMotor6 => 'Spontaneous movement';

  @override
  String get gcsIncompleteEntryError => 'Please select eyes, verbal and motor.';

  @override
  String get ventilationFieldLabel => 'Ventilation';

  @override
  String get protocolTemplateFieldVentilationInfo =>
      'This field records the course of the ventilator settings. Create the modes as they are named on your devices and select the parameters recorded for each mode. Units and limits are fixed. In the PDF, the course appears as a table.';

  @override
  String get ventilationPinspHint =>
      'Pinsp absolute and ΔPinsp above PEEP are mutually exclusive per mode, depending on how the device sets the inspiratory pressure.';

  @override
  String get ventilationGroupTiming => 'Rate & times';

  @override
  String get ventilationGroupVolume => 'Volume & flow';

  @override
  String get ventilationGroupPressure => 'Pressures';

  @override
  String get ventilationGroupOxygen => 'Oxygen';

  @override
  String get ventilationGroupHfo => 'High frequency (HFO)';

  @override
  String get ventilationModeName => 'Mode name (as on the device)';

  @override
  String get ventilationAddMode => 'Add mode';

  @override
  String get ventilationApplyDevicePreset => 'Apply modes from device';

  @override
  String get ventilationDevicePresetTitle => 'Choose device template';

  @override
  String get ventilationDevicePresetInfo =>
      'The modes are added and can be adjusted freely afterwards. Mode names that already exist are skipped.';

  @override
  String get ventilationDeleteModeTitle => 'Remove mode?';

  @override
  String get ventilationDeleteModeContent =>
      'The mode and its parameter selection will be removed from the template.';

  @override
  String get ventilationNoModesError => 'At least one mode is required.';

  @override
  String get ventilationModeEmptyNameError => 'Please enter a mode name.';

  @override
  String get ventilationModeDuplicateNameError =>
      'This mode name is already in use.';

  @override
  String get ventilationModeNoParametersError =>
      'Please select at least one parameter.';

  @override
  String get ventilationModeInvalidParametersError =>
      'Invalid parameter selection, please check.';

  @override
  String get ventilationAddSetting => 'Add setting';

  @override
  String get ventilationSettingDialogTitle => 'Ventilator setting';

  @override
  String get ventilationNoSettings => 'No settings recorded yet';

  @override
  String get ventilationTimestamp => 'Time';

  @override
  String get ventilationMode => 'Mode';

  @override
  String get ventilationSelectModeHint => 'Please select the mode first.';

  @override
  String get ventilationUseLastSetting => 'Use last setting';

  @override
  String get ventilationApply => 'Apply';

  @override
  String get ventilationInvalidEntry =>
      'Invalid entry (e.g. mode no longer in the template) – please edit or delete.';

  @override
  String get ventilationModeRequiredError => 'Please select a mode.';

  @override
  String get ventilationInvalidValuesError =>
      'Please correct the highlighted values.';

  @override
  String get ventilationIeFormatHint => 'Format a:b, e.g. 1:2 or 1:1.5';

  @override
  String ventilationModeMissingFromTemplate(String mode) {
    return 'The previous mode \"$mode\" no longer exists in the template. Please select a mode.';
  }

  @override
  String get ventilationVtConfirmTitle => 'Vt below 1 ml';

  @override
  String ventilationVtConfirmContent(String value) {
    return 'Is $value really in ml? Some devices display Vt in litres (then enter e.g. 450 instead of 0.45). Values below 1 ml are possible in premature infants.';
  }

  @override
  String get ventilationVtConfirmKeep => 'Yes, value in ml';

  @override
  String get ventilationVtConfirmCorrect => 'Correct';

  @override
  String get ventParamAf => 'AF (respiratory rate)';

  @override
  String get ventParamVt => 'Vt';

  @override
  String get ventParamTi => 'Ti (T high)';

  @override
  String get ventParamTe => 'Te (T low)';

  @override
  String get ventParamIe => 'I:E';

  @override
  String get ventParamFio2 => 'FiO2';

  @override
  String get ventParamPeep => 'PEEP (P low)';

  @override
  String get ventParamPinsp => 'Pinsp absolute (P high, IPAP)';

  @override
  String get ventParamDeltaPinsp => 'ΔPinsp above PEEP (ΔPcontrol)';

  @override
  String get ventParamDeltaPsupp => 'ΔPsupp above PEEP (ASB, PS)';

  @override
  String get ventParamPmax => 'Pmax (Plimit, Paw high)';

  @override
  String get ventParamFlow => 'Flow';

  @override
  String get ventParamFhf => 'fHF (HFO frequency)';

  @override
  String get ventParamAmplitude => 'Amplitude (HFO)';

  @override
  String get ventParamMap => 'MAP (mean airway pressure)';

  @override
  String get vascularAccessFieldLabel => 'Vascular access';

  @override
  String get protocolTemplateFieldVascularAccessInfo =>
      'This field records all vascular accesses in place, one entry per access. Access types, sites and limits come from a fixed catalog. In the PDF, the accesses appear as a table.';

  @override
  String get vascularAccessAllowedTypesTitle => 'Offered access types';

  @override
  String get vascularAccessAllowedTypesHint =>
      'Without a selection, all access types are offered.';

  @override
  String get vascularAccessCatalogMissing =>
      'The vascular access catalog has not been loaded on this device yet. It is loaded automatically once the protocol overview has been opened online.';

  @override
  String get vascularAccessAdd => 'Add access';

  @override
  String get vascularAccessDialogTitle => 'Vascular access';

  @override
  String get vascularAccessNone => 'No accesses documented yet';

  @override
  String get vascularAccessInvalidEntry =>
      'Invalid entry – please edit or delete.';

  @override
  String get vascularAccessUnknownType => 'Unknown access type';

  @override
  String get vascularAccessUnknownLocation => 'Unknown site';

  @override
  String get vascularAccessSide => 'Side';

  @override
  String get vascularAccessFunctioningLumens => 'of which functioning';

  @override
  String get vascularAccessNow => 'Now';

  @override
  String get vascularAccessPlacedNotSet => 'not specified';

  @override
  String get vascularAccessApply => 'Apply';

  @override
  String get vascularAccessTypeLocationRequired =>
      'Please select access type and site.';

  @override
  String get vascularAccessInvalidValues =>
      'Please correct the highlighted values.';

  @override
  String get vascularAccessFunctioningTooHigh =>
      'Must not exceed the number of lumens.';

  @override
  String get vascularAccessSelectTypeHint =>
      'Please select the access type first.';

  @override
  String get vascularAccessChange => 'Change';

  @override
  String get vascularAccessAllowAllTypes => 'Allow all access types';

  @override
  String get vascularAccessGroupVenous => 'Venous';

  @override
  String get vascularAccessGroupArterial => 'Arterial';

  @override
  String get vascularAccessGroupOther => 'Other';

  @override
  String get vascularAccessTypePvc => 'Peripheral venous catheter';

  @override
  String get vascularAccessTypeMidline => 'Midline catheter';

  @override
  String get vascularAccessTypeIo => 'Intraosseous access';

  @override
  String get vascularAccessTypeArterial => 'Arterial line';

  @override
  String get vascularAccessTypeCvc => 'Central venous catheter';

  @override
  String get vascularAccessTypePicc => 'PICC';

  @override
  String get vascularAccessTypeDialysis => 'Dialysis catheter';

  @override
  String get vascularAccessTypePort => 'Implanted port';

  @override
  String get vascularAccessTypeVenousSheath =>
      'Venous sheath / rapid infusion catheter';

  @override
  String get vascularAccessTypeArterialSheath => 'Arterial sheath';

  @override
  String get vascularAccessTypeUvc => 'Umbilical venous catheter';

  @override
  String get vascularAccessTypeUac => 'Umbilical arterial catheter';

  @override
  String get vascularAccessLocationDorsalHand => 'Dorsum of hand';

  @override
  String get vascularAccessLocationForearm => 'Forearm';

  @override
  String get vascularAccessLocationAntecubital => 'Antecubital fossa';

  @override
  String get vascularAccessLocationUpperArm => 'Upper arm';

  @override
  String get vascularAccessLocationDorsalFoot => 'Dorsum of foot';

  @override
  String get vascularAccessLocationGreatSaphenousVein => 'Great saphenous vein';

  @override
  String get vascularAccessLocationExternalJugularVein =>
      'External jugular vein';

  @override
  String get vascularAccessLocationScalpVein => 'Scalp vein';

  @override
  String get vascularAccessLocationBasilicVein => 'Basilic vein';

  @override
  String get vascularAccessLocationCephalicVein => 'Cephalic vein';

  @override
  String get vascularAccessLocationBrachialVein => 'Brachial vein';

  @override
  String get vascularAccessLocationAxillaryVein => 'Axillary vein';

  @override
  String get vascularAccessLocationPoplitealVein => 'Popliteal vein';

  @override
  String get vascularAccessLocationInternalJugularVein =>
      'Internal jugular vein';

  @override
  String get vascularAccessLocationSubclavianVein => 'Subclavian vein';

  @override
  String get vascularAccessLocationFemoralVein => 'Femoral vein';

  @override
  String get vascularAccessLocationBrachiocephalicVein =>
      'Brachiocephalic vein';

  @override
  String get vascularAccessLocationProximalTibia => 'Proximal tibia';

  @override
  String get vascularAccessLocationDistalTibia => 'Distal tibia';

  @override
  String get vascularAccessLocationProximalHumerus => 'Proximal humerus';

  @override
  String get vascularAccessLocationDistalFemur => 'Distal femur';

  @override
  String get vascularAccessLocationIliacCrest => 'Iliac crest';

  @override
  String get vascularAccessLocationSternum => 'Sternum';

  @override
  String get vascularAccessLocationRadialArtery => 'Radial artery';

  @override
  String get vascularAccessLocationUlnarArtery => 'Ulnar artery';

  @override
  String get vascularAccessLocationBrachialArtery => 'Brachial artery';

  @override
  String get vascularAccessLocationAxillaryArtery => 'Axillary artery';

  @override
  String get vascularAccessLocationFemoralArtery => 'Femoral artery';

  @override
  String get vascularAccessLocationDorsalisPedisArtery =>
      'Dorsalis pedis artery';

  @override
  String get vascularAccessLocationPosteriorTibialArtery =>
      'Posterior tibial artery';

  @override
  String get vascularAccessLocationSuperficialTemporalArtery =>
      'Superficial temporal artery';

  @override
  String get vascularAccessLocationChestWall => 'Chest wall';

  @override
  String get vascularAccessLocationUmbilicus => 'Umbilicus';

  @override
  String get vascularAccessSideLeft => 'left';

  @override
  String get vascularAccessSideRight => 'right';

  @override
  String get vascularAccessColumnType => 'Access';

  @override
  String get vascularAccessColumnLocation => 'Site';

  @override
  String get vascularAccessColumnSize => 'Size';

  @override
  String get vascularAccessColumnLumens => 'Lumens';

  @override
  String get vascularAccessColumnDepth => 'Insertion depth';

  @override
  String get vascularAccessColumnPlaced => 'Placed';

  @override
  String get vascularAccessColumnNotes => 'Notes';

  @override
  String get vascularAccessFunctioning => 'functioning';

  @override
  String get vascularAccessNoteCatecholamines => 'Catecholamines';

  @override
  String get vascularAccessNoteIbp => 'Invasive blood pressure';

  @override
  String get vascularAccessNotePortNeedle => 'Port needle in place';

  @override
  String get vascularAccessNotePositionVerified => 'Position verified';

  @override
  String get vascularAccessNoteLimitedAsepsis => 'Limited asepsis';

  @override
  String get vascularAccessNoteMalfunction => 'Not functioning';

  @override
  String get vascularAccessNoteRemoved => 'Removed/dislodged';

  @override
  String get vascularAccessHintAdultsOnly => 'Adults only';

  @override
  String get bloodGasFieldLabel => 'Blood gas analysis';

  @override
  String get protocolTemplateFieldBloodGasInfo =>
      'This field records blood gas analyses, one entry per sample. Parameters, units and limits come from a fixed catalog. In the PDF, the samples appear as a table.';

  @override
  String get bloodGasParametersTitle => 'Offered parameters';

  @override
  String get bloodGasParametersHint =>
      'Without a selection, all parameters are offered.';

  @override
  String get bloodGasAllowAllParameters => 'Offer all parameters';

  @override
  String get bloodGasChange => 'Change';

  @override
  String get bloodGasClearSelection => 'Clear selection';

  @override
  String get bloodGasUnitPreselection => 'Preselected unit';

  @override
  String get bloodGasUnitDefault => 'Default';

  @override
  String get bloodGasUnitTooltip => 'Choose unit (the value is not converted)';

  @override
  String get bloodGasUnknownParametersTitle => 'Unknown parameters';

  @override
  String get bloodGasCatalogMissing =>
      'The blood gas catalog has not been loaded on this device yet. It is loaded automatically once the protocol overview has been opened online.';

  @override
  String get bloodGasAdd => 'Add sample';

  @override
  String get bloodGasDialogTitle => 'Blood gas analysis';

  @override
  String get bloodGasNone => 'No samples documented yet';

  @override
  String get bloodGasInvalidEntry => 'Invalid entry – please edit or delete.';

  @override
  String get bloodGasTemperatureCorrected => 'Values temperature-corrected';

  @override
  String get bloodGasTemperatureCorrectedHint =>
      'Only possible with patient temperature.';

  @override
  String get bloodGasMeasuredValueRequired =>
      'At least one measured value required';

  @override
  String get bloodGasSampleTypeRequired => 'Please select the sample type.';

  @override
  String get bloodGasInvalidValues => 'Please correct the highlighted values.';

  @override
  String get bloodGasComparatorTooltip =>
      'Value outside the measuring range: tap for < or >';

  @override
  String get bloodGasUnknownValuesHint =>
      'Values unknown to the catalog, they are kept unchanged:';

  @override
  String get bloodGasNow => 'Now';

  @override
  String get bloodGasApply => 'Apply';

  @override
  String get bloodGasParameterTemperature => 'Patient temperature';

  @override
  String get bloodGasParameterFio2 => 'FiO2';

  @override
  String get bloodGasParameterO2Flow => 'O2 flow';

  @override
  String get bloodGasParameterPh => 'pH';

  @override
  String get bloodGasParameterPco2 => 'pCO2';

  @override
  String get bloodGasParameterPo2 => 'pO2';

  @override
  String get bloodGasParameterHco3 => 'HCO3- (actual)';

  @override
  String get bloodGasParameterHco3Std => 'HCO3- (standard)';

  @override
  String get bloodGasParameterTco2 => 'TCO2';

  @override
  String get bloodGasParameterBeB => 'BE (blood)';

  @override
  String get bloodGasParameterBeEcf => 'BE (ecf)';

  @override
  String get bloodGasParameterAnionGap => 'Anion gap';

  @override
  String get bloodGasParameterSo2 => 'sO2';

  @override
  String get bloodGasParameterO2hb => 'O2Hb';

  @override
  String get bloodGasParameterHhb => 'HHb';

  @override
  String get bloodGasParameterCohb => 'COHb';

  @override
  String get bloodGasParameterMethb => 'MetHb';

  @override
  String get bloodGasParameterHbf => 'HbF';

  @override
  String get bloodGasParameterHb => 'Hb';

  @override
  String get bloodGasParameterHct => 'Hct';

  @override
  String get bloodGasParameterNa => 'Na+';

  @override
  String get bloodGasParameterK => 'K+';

  @override
  String get bloodGasParameterCl => 'Cl-';

  @override
  String get bloodGasParameterIca => 'Ca2+ (ionized)';

  @override
  String get bloodGasParameterGlucose => 'Glucose';

  @override
  String get bloodGasParameterLactate => 'Lactate';

  @override
  String get bloodGasParameterBilirubin => 'Bilirubin';

  @override
  String get bloodGasParameterCreatinine => 'Creatinine';

  @override
  String get bloodGasParameterUrea => 'Urea';

  @override
  String get bloodGasParameterBun => 'BUN';

  @override
  String get bloodGasGroupContext => 'Sampling conditions';

  @override
  String get bloodGasGroupAcidBase => 'Acid-base';

  @override
  String get bloodGasGroupOximetry => 'Oximetry';

  @override
  String get bloodGasGroupElectrolytes => 'Electrolytes';

  @override
  String get bloodGasGroupMetabolites => 'Metabolites';

  @override
  String get bloodGasGroupRenal => 'Renal function';

  @override
  String get bloodGasSampleArterial => 'Arterial';

  @override
  String get bloodGasSampleVenous => 'Venous';

  @override
  String get bloodGasSampleCapillary => 'Capillary';

  @override
  String get bloodGasSampleCentralVenous => 'Central venous';

  @override
  String get bloodGasSampleMixedVenous => 'Mixed venous';

  @override
  String get bloodGasSampleUmbilicalArterial => 'Umbilical cord, arterial';

  @override
  String get bloodGasSampleUmbilicalVenous => 'Umbilical cord, venous';

  @override
  String get bloodGasSampleEcmoPreOxygenator => 'ECMO pre-oxygenator';

  @override
  String get bloodGasSampleEcmoPostOxygenator => 'ECMO post-oxygenator';

  @override
  String get bloodGasO2RoomAir => 'Room air';

  @override
  String get bloodGasO2NasalCannula => 'Nasal cannula';

  @override
  String get bloodGasO2Mask => 'Mask';

  @override
  String get bloodGasO2NonRebreather => 'Non-rebreather mask';

  @override
  String get bloodGasO2HighFlow => 'High flow';

  @override
  String get bloodGasO2Niv => 'NIV/CPAP';

  @override
  String get bloodGasO2Invasive => 'Invasive ventilation';

  @override
  String get bloodGasColumnTime => 'Time';

  @override
  String get bloodGasColumnSampleType => 'Sample';

  @override
  String get bloodGasColumnOxygenDelivery => 'O2 delivery';

  @override
  String get bloodGasCorrectedShort => '(corr.)';

  @override
  String get bloodGasLegendCorrected =>
      '(corr.) = values corrected to patient temperature';

  @override
  String get helpLinksDialogTitle => 'Help & information';

  @override
  String get helpLinksTooltip => 'Help, known issues and version log';

  @override
  String get helpKnownIssues => 'Known issues';

  @override
  String get helpKnownIssuesSubtitle => 'Current issues and possible solutions';

  @override
  String get helpLoginProblems => 'Trouble logging in?';

  @override
  String get webLoginProblemsContent =>
      'Unfortunately this is a known issue of web browsers that we cannot influence: after an update of HvO-Connect, the login data stored in the browser sometimes no longer matches, so logging in stops working.\n\nHow to fix it:\n1. Delete the cookies and site data for this page.\n   • Chrome / Edge: click the icon to the left of the address → \"Site settings\" → \"Delete data\".\n   • Firefox: click the lock icon → \"Clear cookies and site data\".\n   • Safari: Settings → Privacy → \"Manage Website Data\" → remove this site.\n2. Reload the page.\n3. Log in again.';

  @override
  String get webLoginProblemsMoreLink => 'More known issues';

  @override
  String get helpVersionLog => 'Version log';

  @override
  String get helpVersionLogSubtitle => 'Changes in each app version';

  @override
  String get helpWiki => 'Wiki';

  @override
  String get helpWikiSubtitle => 'Guides and documentation (in German)';

  @override
  String get helpBugReport => 'Report a bug';

  @override
  String get helpBugReportSubtitle =>
      'Report a bug or problem via the contact form';

  @override
  String get helpLinkOpenFailed => 'The link could not be opened.';

  @override
  String get protocolCompleteTitle => 'Submit protocol?';

  @override
  String get protocolCompleteContent =>
      'All mandatory fields are filled in. Please confirm that the protocol is complete. It can then be submitted.';

  @override
  String get protocolCompleteSwitch => 'Protocol complete';

  @override
  String get protocolCompleteSend => 'Submit';

  @override
  String get addressBookCategoryOther => 'Other';

  @override
  String get addressTakeOver => 'Copy address';

  @override
  String get addressTakeOverProtocolGroup => 'This protocol';

  @override
  String get addressTakeOverEmptyHint =>
      'Filled-in addresses from address fields and patient data of this protocol and entries of the address list appear here. Tip: in the patient data, the address can be read automatically from the eGK with the card reader.';

  @override
  String get addressBookAdmin => 'Address book';

  @override
  String get addressBookDownload => 'Download current list';

  @override
  String get addressBookUpload => 'Upload list';

  @override
  String get addressBookReplaceWarning =>
      'The current list will be replaced completely. Download it first if you only want to add entries.';

  @override
  String addressBookImported(int count) {
    return '$count addresses imported';
  }

  @override
  String get addressBookUnchanged => 'The list is unchanged';

  @override
  String get addressBookErrorEmptyFile => 'The file is empty';

  @override
  String get addressBookErrorFileTooLarge =>
      'The file is too large (max. 1 MB)';

  @override
  String get addressBookErrorMissingColumn => 'Column missing';

  @override
  String get addressBookErrorUnknownColumn => 'Unknown column';

  @override
  String get addressBookErrorDuplicateColumn => 'Duplicate column';

  @override
  String get addressBookErrorUnterminatedQuote => 'Unclosed quotation mark';

  @override
  String get addressBookErrorTooManyColumns => 'Value outside the columns';

  @override
  String get addressBookErrorRequired => 'Required value missing';

  @override
  String addressBookErrorTooLong(String maxLength) {
    return 'Too long (max. $maxLength characters)';
  }

  @override
  String get addressBookErrorFormula => 'Must not start with =, + or @';

  @override
  String addressBookErrorTooManyRows(String maxLength) {
    return 'Too many addresses (max. $maxLength)';
  }

  @override
  String addressBookErrorLine(int line) {
    return 'Line $line';
  }

  @override
  String get addressBookNameLabel => 'Name';

  @override
  String get addressBookListTitle => 'Addresses in the list';

  @override
  String addressBookEntryCount(int count) {
    return '$count addresses';
  }

  @override
  String get addressBookAllCategories => 'All';

  @override
  String get addressBookEmpty => 'No address list has been uploaded yet.';

  @override
  String get addressBookNoMatches => 'No addresses found.';

  @override
  String get addressBookHelp =>
      'Here you can create an address book, e.g. with hospitals or nursing homes. All users receive it and can pick its addresses in address fields, even offline.\n\nTo change the list, download the current list, edit it e.g. in Excel and upload it again. The uploaded file replaces the previous list completely.';

  @override
  String get permissionManageAddressBookDescription =>
      'Allows downloading and replacing the address book.';

  @override
  String get permissionManageBrandingDescription =>
      'Allows uploading and removing the logo used in PDFs.';

  @override
  String get pdfLogoAdmin => 'PDF logo';

  @override
  String get pdfLogoHelp =>
      'The logo stored here appears in the top right corner of every page of all PDFs, e.g. protocols and the vehicle log. Without a logo, PDFs are created without one, as before.\n\nA PNG with a transparent background in landscape format works best, e.g. 600 × 200 pixels. The logo is scaled down automatically and keeps its aspect ratio. Wide logos are shown wider, square ones taller.\n\nThe change applies to all PDFs created from now on.';

  @override
  String get pdfLogoNone => 'No logo is set.\nPDFs are created without a logo.';

  @override
  String get pdfLogoPreviewCaption =>
      'Preview on a white background, as in the PDF';

  @override
  String get pdfLogoRequirements =>
      'PNG or JPEG, max. 2 MB. Recommended: transparent background, landscape format.';

  @override
  String get pdfLogoUpload => 'Upload logo';

  @override
  String get pdfLogoReplace => 'Replace logo';

  @override
  String get pdfLogoRemove => 'Remove logo';

  @override
  String get pdfLogoRemoveConfirm =>
      'The logo will be removed. PDFs will then be created without a logo.';

  @override
  String get pdfLogoUploaded => 'Logo saved';

  @override
  String get pdfLogoRemoved => 'Logo removed';

  @override
  String get pdfLogoLoadFailed => 'The logo could not be loaded.';

  @override
  String get pdfLogoRetry => 'Try again';

  @override
  String get pdfLogoErrorEmptyFile => 'The file is empty';

  @override
  String get pdfLogoErrorFileTooLarge => 'The file is too large (max. 2 MB)';

  @override
  String get pdfLogoErrorUnsupportedFormat =>
      'Only PNG and JPEG images are allowed';

  @override
  String pdfLogoErrorDimensionsTooLarge(String maxPixels) {
    return 'The image is too large (max. $maxPixels pixels per side)';
  }

  @override
  String get conditionsTitle => 'Conditions';

  @override
  String get conditionsVisibility => 'Visibility';

  @override
  String get conditionsAlwaysVisible => 'Always visible';

  @override
  String get conditionsShowIf => 'Show if …';

  @override
  String get conditionsHideIf => 'Hide if …';

  @override
  String get conditionsMatchAll => 'all conditions are met';

  @override
  String get conditionsMatchAny => 'one of them is met';

  @override
  String get conditionsMandatoryOff => 'Remove mandatory if …';

  @override
  String get conditionsMandatoryOffOnlyMandatory =>
      'Only possible for mandatory fields.';

  @override
  String get conditionsAdd => 'Add condition';

  @override
  String get conditionsTrigger => 'Trigger';

  @override
  String get conditionsChecked => 'checked';

  @override
  String get conditionsUnchecked => 'unchecked';

  @override
  String get conditionsYes => 'Yes';

  @override
  String get conditionsNo => 'No';

  @override
  String get conditionsIs => 'is';

  @override
  String get conditionsNoTriggers =>
      'No suitable Yes/No or checkbox fields available.';

  @override
  String get conditionsCategoryHint =>
      'Fields of this category cannot be triggers. If the category is hidden, all of its fields are hidden.';

  @override
  String conditionsUsedWarning(int count) {
    return 'Used in $count conditions. They will be removed as well.';
  }

  @override
  String get conditionsOverview => 'All conditions';

  @override
  String get conditionsOverviewEmpty => 'This template has no conditions.';

  @override
  String get conditionsDeletedField => '(deleted field)';

  @override
  String get conditionsShowShort => 'Show';

  @override
  String get conditionsHideShort => 'Hide';

  @override
  String get conditionsMandatoryOffShort => 'Remove mandatory';

  @override
  String get conditionsMatchAllShort => 'all';

  @override
  String get conditionsMatchAnyShort => 'one of them';

  @override
  String get conditionsCheckHint => 'Please check';

  @override
  String get conditionsWarningsTitle => 'Check converted rules';

  @override
  String get conditionsWarningsHint =>
      'These conditions were converted from old rules and may behave differently than before. Please check them and mark them as done.';

  @override
  String get conditionsWarningDone => 'Done';

  @override
  String get conditionsWarningsAllDone => 'All done';

  @override
  String get conditionWarningYesNoUnansweredChanged =>
      '\"= No\" no longer applies while unanswered';

  @override
  String get conditionWarningMixedShowHide =>
      'Show and hide on the same field, last rule kept';

  @override
  String get conditionWarningCycleRemoved =>
      'Condition was part of a cycle and was removed';

  @override
  String get conditionWarningTriggerMissing =>
      'Trigger no longer exists, rule removed';

  @override
  String get conditionWarningUnsupportedRule =>
      'Rule could not be converted, removed';

  @override
  String get protocolTemplateFieldsGender => 'Gender';

  @override
  String get protocolTemplateFieldsInsuranceName => 'Health insurance';

  @override
  String get protocolTemplateFieldsInsuranceIk => 'IK';

  @override
  String get protocolTemplateFieldsInsuranceNumber => 'Insurance number';

  @override
  String get protocolTemplateFieldsSelfPayer => 'Self-payer';

  @override
  String get protocolTemplateFieldsInsuranceSwitch =>
      'Record health insurance data';

  @override
  String get protocolTemplateFieldsAddressSwitch => 'Record address';

  @override
  String get personalDataGenderMale => 'male';

  @override
  String get personalDataGenderFemale => 'female';

  @override
  String get personalDataGenderMaleShort => 'M';

  @override
  String get personalDataGenderFemaleShort => 'F';

  @override
  String get insuranceCardScanButton => 'Scan card';

  @override
  String get insuranceCardSourceTitle => 'Read health insurance card';

  @override
  String get insuranceCardSourceCamera => 'Camera';

  @override
  String get insuranceCardSourceCameraHint =>
      'Take a picture of the printed card';

  @override
  String get insuranceCardSourceReader => 'Card reader';

  @override
  String get insuranceCardSourceReaderHint =>
      'Read the chip with a USB reader, including the address';

  @override
  String get egkChipTitle => 'Card reader';

  @override
  String get egkChipNoReader => 'Please connect the USB card reader.';

  @override
  String get egkChipInsertCard =>
      'Please insert the health insurance card into the reader.';

  @override
  String get egkChipReading => 'Reading card …';

  @override
  String get egkChipPermissionDenied =>
      'Access to the card reader was not allowed.';

  @override
  String get egkChipNotEgk =>
      'This card is not an electronic health insurance card.';

  @override
  String get egkChipUnsupportedReader => 'This card reader is not supported.';

  @override
  String get egkChipAuthRequired =>
      'This card only releases its data after an authorisation (e.g. with a practice or health professional card). Please use the camera.';

  @override
  String get egkChipFailed =>
      'The card could not be read. Please reinsert it and try again.';

  @override
  String get egkChipRetry => 'Try again';

  @override
  String get insuranceCardScanTitle => 'Scan health insurance card';

  @override
  String get insuranceCardScanBeta => 'BETA';

  @override
  String get insuranceCardScanHint =>
      'Hold the back of the health insurance card inside the frame';

  @override
  String get insuranceCardScanDarkHint => 'Too dark – turn on the light';

  @override
  String get insuranceCardScanTimeoutTitle => 'Card not fully recognized';

  @override
  String insuranceCardScanTimeoutPartial(String fields) {
    return 'Reliably recognized: $fields. Please enter the remaining details by hand.';
  }

  @override
  String get insuranceCardScanTimeoutNothing =>
      'Nothing was reliably recognized. Cards without the European Health Insurance Card on the back cannot be scanned; please enter the details by hand.';

  @override
  String get insuranceCardScanApplyPartial => 'Use recognized';

  @override
  String get insuranceCardScanContinue => 'Keep scanning';

  @override
  String get insuranceCardOverwriteTitle => 'Overwrite existing details?';

  @override
  String insuranceCardOverwriteBody(String fields) {
    return 'These fields are already filled: $fields';
  }

  @override
  String get insuranceCardOverwriteAll => 'Overwrite';

  @override
  String get insuranceCardOverwriteOnlyEmpty => 'Only empty fields';

  @override
  String get webStorageUnreachable =>
      'No connection to the server. Local data in the browser is only available after connecting. Please try again later.';

  @override
  String get webStorageServerError => 'Server problem, please try again later.';

  @override
  String webStorageUnsyncedDiscarded(int count) {
    return 'The storage key of this browser has changed. $count unsynchronised entries can no longer be read and will be removed.';
  }

  @override
  String get startupLoadingTitle => 'Loading your data, just a moment please';

  @override
  String startupStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get startupStepUserData => 'Sign-in';

  @override
  String get startupStepTemplates => 'Protocol templates';

  @override
  String get startupStepVehicles => 'Vehicles';

  @override
  String get startupStepGroupMembers => 'Selection lists';

  @override
  String get startupStepAddressBook => 'Address book';

  @override
  String get startupStepGroupNames => 'Master data';

  @override
  String get errorReportSendTitle => 'Send error report';

  @override
  String get errorReportSendSubtitle =>
      'Send stored technical errors to the operator';

  @override
  String get errorReportDialogTitle => 'Send error report?';

  @override
  String errorReportDialogIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count technical errors stored',
      one: '1 technical error stored',
    );
    return '$_temp0';
  }

  @override
  String get errorReportDialogDataApp =>
      'Sent: error codes with time, app and device info, the backend address and your user ID. No patient data.';

  @override
  String get errorReportDialogDataLogin =>
      'Sent: error codes with time, app and device info and the backend address. No user ID, no patient data.';

  @override
  String get errorReportDialogConsent =>
      'By sending, you agree to the processing of this data. It is deleted automatically after 90 days.';

  @override
  String get errorReportPhoneLabel => 'Phone number (optional)';

  @override
  String get errorReportPhoneHint =>
      'Only enter it if we may call you with questions.';

  @override
  String get errorReportPhoneInvalid =>
      'Please only use digits, spaces and + ( ) / -.';

  @override
  String get errorReportCommentLabel => 'What were you doing? (optional)';

  @override
  String get errorReportLater => 'Not now';

  @override
  String get errorReportSend => 'Send';

  @override
  String get errorReportSent => 'Error report sent. Thank you!';

  @override
  String get errorReportSendFailed =>
      'The error report could not be sent. Please try again later.';

  @override
  String get errorReportNothingToSend => 'No errors are stored.';

  @override
  String get foreignServerTitle => 'Connect to this server?';

  @override
  String foreignServerMessage(String host) {
    return '$host is not an HvO-Connect server. Only continue if you trust this address, otherwise your login data and protocols could go to third parties.';
  }
}
