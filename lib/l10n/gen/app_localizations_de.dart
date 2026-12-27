// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get title => 'HvO-Connect';

  @override
  String get navBarItemHome => 'Protokolle';

  @override
  String get navBarItemSettings => 'Settings';

  @override
  String get navBarItemCreate => 'Create Protocol';

  @override
  String get loginTitle => 'Einloggen';

  @override
  String get loginButton => 'Einloggen';

  @override
  String get loginUsername => 'Nutzername';

  @override
  String get loginPassword => 'Passwort';

  @override
  String get loginFailed => 'Einloggen fehlgeschlagen';

  @override
  String get backendServiceTitle => 'HvO-Connect Backend-Service';

  @override
  String get backendServiceUrl => 'Kundenkürzel';

  @override
  String get backendServiceButton => 'Speichern und einloggen';

  @override
  String get backendServiceRecentCodes => 'Zuletzt verwendet';

  @override
  String get backendServiceError => 'Server fehler';

  @override
  String get backendServiceUrlEmpty => 'Die URL darf nicht leer sein.';

  @override
  String get backendServiceUrlInvalid => 'Die URL ist ungültig.';

  @override
  String get backendServiceUrlNotReachable => 'Die URL ist nicht erreichbar.';

  @override
  String get logoutError => 'Logout fehlgeschlagen';

  @override
  String get errorRefreshToken =>
      'Fehler beim Aktualisieren des Authentifizierungstokens';

  @override
  String get logoutTitle => 'Ausloggen';

  @override
  String get profileTitle => 'Profilansicht';

  @override
  String get errorFetchingUserInfo =>
      'Fehler beim laden der Nutzerinfos, eingeloggt?';

  @override
  String get notEnoughPermissions =>
      'Fehler beim laden der Seite, es fehlen Berechtigungen.';

  @override
  String get verifiedHint => 'Verifiziert';

  @override
  String get profileGroupAndRoleTitle => 'Gruppe(n)';

  @override
  String get profileEmailTitle => 'Email';

  @override
  String get profileNameTitle => 'Name';

  @override
  String get profileHeaderTitle => 'Benutzer';

  @override
  String get profileAdditionalFunctions => 'Erweiterte Funktionen';

  @override
  String get profileCreateProtocolTemplateButton => 'Protokollvorlagen';

  @override
  String get protocolTemplatePageTitle => 'Protokollvorlagen';

  @override
  String get createProtocolTemplatePageTitle => 'Protokollvorlage erstellen';

  @override
  String get protocolTemplates => 'Bisherige Vorlagen';

  @override
  String get protocolTemplateNameAndDescription => 'Bezeichnungen';

  @override
  String get protocolTemplateNameLabel => 'Protokollbezeichnung';

  @override
  String get protocolTemplateDescriptionLabel => 'Protokollbeschreibung';

  @override
  String get protocolTemplateCategories => 'Angelegte Kategorien';

  @override
  String get addCategoryButton => 'Kategorie hinzufügen';

  @override
  String get copyCategoryButton => 'Duplizieren';

  @override
  String get copyCategoryConfirmContent =>
      'Soll diese Kategorie wirklich dupliziert werden? Eine 1:1-Kopie wird hinzugefügt.';

  @override
  String get copyCategorySuccess => 'Kategorie wurde erfolgreich dupliziert.';

  @override
  String get copied => 'Kopie';

  @override
  String get addProtocolTemplateButton => 'Vorlage hinzufügen';

  @override
  String get discardButton => 'Verwerfen';

  @override
  String get saveButton => 'Speichern';

  @override
  String get discardConfirmationTitle =>
      'Bist du sicher, dass du alles verwerfen möchtest?';

  @override
  String get discardConfirmationContent =>
      'Kann nicht rückgängig gemacht werden!';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get saveConfirmationTitle => 'Final speichern?';

  @override
  String get saveConfirmationContent =>
      'Kann im nachhinein nochmals bearbeitet werden.';

  @override
  String get confirm => 'Ja';

  @override
  String get protocolTemplateSavedSuccessfully =>
      'Protokollvorlage wurde gespeichert.';

  @override
  String get protocolTemplateSaveError =>
      'Protokollvorlage konnte nicht gespeichert werden. Alle Einstellungen pro Feld getroffen?';

  @override
  String get protocolTemplateDiscarded => 'Protokollvorlage wurde verworfen.';

  @override
  String get protocolTemplateCategoriesCategoryName => 'Kategoriename';

  @override
  String get protocolTemplateCategoriesCreateCategory => 'Kategorie erstellen';

  @override
  String get protocolTemplateCategoriesAddFieldButton => 'Feld hinzufügen';

  @override
  String get protocolTemplateFieldWidgetName => 'Name';

  @override
  String get protocolTemplateFieldWidgetMandatory => 'Pflichtfeld';

  @override
  String get protocolTemplateFieldWidgetDeactivateMandatory =>
      'Pflichtfeld deaktivierbar';

  @override
  String get notAbleToDeactivateMandatory =>
      'Dafür muss erst das Pflichtfeld aktiviert sein.';

  @override
  String get databaseInitError =>
      'Fehler. Es können Einschränkungen beim lokalen speichern auftreten.';

  @override
  String get deleteTemplateConfirmationTitle => 'Permanent löschen?';

  @override
  String get deleteTemplateConfirmationContent =>
      'ACHTUNG, niemand wird nach dieser Aktion zugriff zu dieser Vorlage mehr haben. Wenn du nicht für alle Gruppen löschberechtigt bist, werden nur diejenigen Gruppen entfernt, für die genügend Löschberechtigungen vorhanden sind.';

  @override
  String get unnamedTemplateTag => '#';

  @override
  String get noTemplatesMessage => 'Noch keine Vorlagen vorhanden.';

  @override
  String get templateDeletedSuccessfully => 'Vorlage gelöscht.';

  @override
  String get deleteTemplateError => 'Fehler beim löschen der Vorlage.';

  @override
  String get templatesFetchError => 'Fehler beim laden der Vorlagen.';

  @override
  String get templateCategoryLoadError =>
      'Fehler beim laden der Kategorien, keine vorhanden?';

  @override
  String get templateFieldLoadError =>
      'Fehler beim laden der Felder, keine vorhanden?';

  @override
  String get deleteCategoryTitle => 'Kategorie entfernen?';

  @override
  String get deleteCategoryContent =>
      'Kategorie wird entfernt, kann aber jeder Zeit neu erstellt werden.';

  @override
  String get deleteFieldTitle => 'Feld entfernen?';

  @override
  String get deleteFieldContent =>
      'Feld wird entfernt, kann aber jeder Zeit neu erstellt werden.';

  @override
  String get categoryDeletedSuccessfully => 'Kategorie wurde entfernt.';

  @override
  String get templateNewName => 'Neue Vorlage';

  @override
  String get templateNewDescription => 'Beschreibung...';

  @override
  String get localAuthReason =>
      'Bestätigen Sie Ihre Identität, um HvO-Connect zu öffnen.';

  @override
  String get localAuthPromptTitle => 'HvO-Connect entsperren';

  @override
  String get localAuthPromptHint => 'Identität bestätigen';

  @override
  String get localAuthUnlocking => 'HvO-Connect wird entsperrt …';

  @override
  String get localAuthNoLockTitle => 'Displaysperre erforderlich';

  @override
  String get localAuthNoLockBody =>
      'Zum Schutz sensibler Daten kann HvO-Connect nur auf Geräten mit Displaysperre genutzt werden. Bitte richten Sie in den Geräteeinstellungen eine PIN, ein Muster, ein Passwort oder Biometrie ein.';

  @override
  String get localAuthCheckAgain => 'Erneut prüfen';

  @override
  String get localAuthCanceledTitle => 'App gesperrt';

  @override
  String get localAuthCanceledBody =>
      'Das Entsperren wurde abgebrochen. Bitte bestätigen Sie Ihre Identität, um fortzufahren.';

  @override
  String get localAuthUnlockButton => 'Entsperren';

  @override
  String get localAuthLockedOutTitle => 'Zu viele Fehlversuche';

  @override
  String get localAuthLockedOutBody =>
      'Das Entsperren ist vorübergehend blockiert. Bitte versuchen Sie es gleich noch einmal.';

  @override
  String get localAuthFailedTitle => 'Entsperren nicht möglich';

  @override
  String get localAuthFailedBody =>
      'Die Displaysperre konnte nicht geprüft werden. Bitte versuchen Sie es erneut.';

  @override
  String get localAuthTryAgain => 'Erneut versuchen';

  @override
  String get goToBackendService => 'Zum Backend-Dienst wechseln';

  @override
  String get systemOfflineMessage =>
      'Serververbindung verloren, evtl. treten Probleme auf.';

  @override
  String get titleSaveToBackendAndLocalDbFailed => 'Verbindung verloren...';

  @override
  String get contentSaveToBackendAndLocalDbFailed =>
      'Wir leiten dich zurück zur Profil-Seite.';

  @override
  String get confirmTextSaveToBackendAndLocalDbFailed => 'Verstanden';

  @override
  String get cancleTextSaveToBackendAndLocalDbFailed => 'Ich will hier bleiben';

  @override
  String get language => 'Sprache';

  @override
  String get appTheme => 'Anzeigemodus';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSystemDefault => 'Gerätestandard';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get protocolTemplateEditFieldInCategoryHeader => 'Feld bearbeiten';

  @override
  String get protocolTemplateChooseFieldType => 'Feld-Typ wählen';

  @override
  String get search => 'Suchen';

  @override
  String get protocolTemplateFieldsBasic => 'Standard:';

  @override
  String get protocolTemplateFieldsAdvanced => 'Feldspezifische Einstellungen:';

  @override
  String get protocolTemplateFieldsOption => 'Option';

  @override
  String get protocolTemplateFieldsAddOptions => 'Option hinzufügen';

  @override
  String get protocolTemplateFieldsOptions => 'Optionen';

  @override
  String get protocolTemplateFieldsAddress => 'Adresse';

  @override
  String get protocolTemplateFieldsStreet => 'Straße';

  @override
  String get protocolTemplateFieldsNumber => 'Hausnummer';

  @override
  String get protocolTemplateFieldsCity => 'Stadt';

  @override
  String get protocolTemplateFieldsZipCode => 'Postleitzahl';

  @override
  String get protocolTemplateFieldsCountry => 'Land';

  @override
  String get protocolTemplateFieldsProcessNumber => 'Vorgangsnummer';

  @override
  String get protocolTemplateFieldRegexLable => 'Feld Beschränkungen';

  @override
  String get regexCustomLabel => 'Eigene Beschränkung';

  @override
  String get regexOnlyLetters => 'Nur Buchstaben';

  @override
  String get regexOnlyNumbers => 'Nur Zahlen';

  @override
  String get regexLettersAndNumbers => 'Nur Buchstaben & Zahlen';

  @override
  String get protocolTemplateFieldsFirstname => 'Name';

  @override
  String get protocolTemplateFieldsLastname => 'Nachname';

  @override
  String get protocolTemplateFieldsBirthday => 'Geboren am';

  @override
  String get protocolTemplateFieldsPersonalData => 'Personenbezogene Daten';

  @override
  String get protocolTemplateFieldOwnText => 'Eigene Option zulassen';

  @override
  String get protocolTemplateSingleUserSelectInfoMessage =>
      'Dieses Feld dient zur Auswahl von Mitarbeitenden in der selben Gruppe. Es kann jeweils nur eine Auswahl getroffen werden.';

  @override
  String get protocolTemplateMultipleUserSelectInfoMessage =>
      'Dieses Feld dient zur Auswahl von Mitarbeitenden in der selben Gruppe. Es können beliebig viele Auswahlen getroffen werden.';

  @override
  String get textFieldLabel => 'Text';

  @override
  String get singleSelectFieldLabel => 'Einfachauswahl';

  @override
  String get multiSelectFieldLabel => 'Mehrfachauswahl';

  @override
  String get addressFieldLabel => 'Adressfeld';

  @override
  String get processNumberFieldLabel => 'Vorgangs/Prozess Nummer (eindeutig)';

  @override
  String get personalDataFieldLabel => 'Persönliche Daten';

  @override
  String get singleUserSelectFieldLabel => 'Einzelnutzerauswahl';

  @override
  String get multipleUserSelectFieldLabel => 'Mehrfachnutzerauswahl';

  @override
  String get timeFieldLabel => 'Uhrzeit';

  @override
  String get dateFieldLabel => 'Datum';

  @override
  String get timestampFieldLabel => 'Zeitstempel (aktuell)';

  @override
  String get signatureFieldLabel => 'Unterschrift';

  @override
  String get alarmAutofillFieldLabel => 'Alarmierung (Autofill)';

  @override
  String get measurementsFieldLabel => 'Messdaten (Medizinisch)';

  @override
  String get checkboxFieldLabel => 'Checkbox';

  @override
  String get multipleCheckboxFieldLabel => 'Multiple Checkboxen';

  @override
  String get protocolTemplateFieldMultipleCheckboxInfo =>
      'Dieses Feld erlaubt das Ankreuzen mehrerer vorgegebener Optionen.';

  @override
  String get odometerFieldLabel => 'Kilometerstand';

  @override
  String get protocolTemplateFieldOdometerInfo =>
      'Dieses Feld erfasst den Kilometerstand eines Fahrzeugs. Im Template können mehrere Fahrzeugkennungen (z.B. Funkrufnamen) als Optionen hinterlegt werden. ACHTUNG: Dieses Feld ist immer ein Pflichtfeld.';

  @override
  String get odometerVehicleLabel => 'Fahrzeug';

  @override
  String get odometerVehiclePlaceholder => 'Fahrzeug auswählen';

  @override
  String get odometerStartLabel => 'Kilometerstand Start';

  @override
  String get odometerEndLabel => 'Kilometerstand Ende';

  @override
  String get odometerDistance => 'Gefahrene Kilometer';

  @override
  String get odometerEndBeforeStart =>
      'Endkilometerstand muss größer als der Startkilometerstand sein.';

  @override
  String get yesNoFieldLabel => 'Ja/Nein';

  @override
  String get protocolTemplateFieldTextInfo =>
      'Dieses Feld dient zur Erfassung von Freitext.';

  @override
  String get protocolTemplateFieldSingleSelectInfo =>
      'Dieses Feld bietet frei wählbare Optionen. Es kann nur eine Option gewählt werden.';

  @override
  String get protocolTemplateFieldMultipleSelectInfo =>
      'Dieses Feld bietet frei wählbare Optionen. Es können mehrere Option gewählt werden.';

  @override
  String get protocolTemplateFieldAdressInfo =>
      'Dieses Feld dient zur Erfassung von Adress-Daten.';

  @override
  String get protocolTemplateFieldProcessNumberInfo =>
      'Dieses Feld dient zur Erfassung von Prozess/Vorgangs Nummern. Diese sind meistens eindeutig und doppeln sich nicht.';

  @override
  String get protocolTemplateFieldTimeInfo =>
      'Dieses Feld dient zur Erfassung von Uhrzeiten. Es kann eine Uhrzeit gewählt werden.';

  @override
  String get protocolTemplateFieldDateInfo =>
      'Dieses Feld dient zur Erfassung vom Datum. Es kann ein Datum gewählt werden.';

  @override
  String get protocolTemplateFieldTimestampInfo =>
      'Dieses Feld dient zur Erfassung von der aktuellen Zeit. Es kann die aktuelle Zeit mit einem Klick gewählt werden.';

  @override
  String get protocolTemplateFieldSignatureInfo =>
      'Dieses Feld dient zur Erfassung vom einer Unterschrift.';

  @override
  String get protocolTemplateFieldMeasurementsInfo =>
      'Dieses Feld dient zur Erfassung von verschiedenen Messdaten (Medizinisch). Es können mehrere Messwerte gewählt werden.';

  @override
  String get protocolTemplateFieldYesNoInfo =>
      'Dieses Feld ermöglicht es eine Auswahl von JA, oder NEIN zu treffen. Der Feld-Name kann hierbei als Frage fungieren.';

  @override
  String get protocolTemplateFieldCheckboxInfo =>
      'Dieses Feld dient zur Erfassung von Information, oder bspw. das akzeptieren von bestimmten Bedingungen, mithilfe einer checkbox []. Bitte die Frage/Info in das Name feld schreiben.';

  @override
  String get protocolTemplateFieldMeasurementFieldsLabel => 'Messfelder wählen';

  @override
  String get measurementFieldHeartRate => 'Herzfrequenz';

  @override
  String get measurementFieldPulse => 'Puls';

  @override
  String get measurementFieldSpo2 => 'Sauerstoffsättigung (SPO2)';

  @override
  String get measurementFieldTemperature => 'Temperatur';

  @override
  String get measurementFieldNIBP => 'Nichtinvasiver Blutdruck (NIBP)';

  @override
  String get measurementFieldIBP => 'Invasiver Blutdruck (IBP)';

  @override
  String get measurementFieldSPCO => 'Kohlenmonoxid (SPCO)';

  @override
  String get measurementFieldETCO2 => 'Endtidal CO2 (etCO2)';

  @override
  String get measurementFieldBZ => 'Blutzucker (BZ)';

  @override
  String get measurementFieldAF => 'Atemfrequenz (AF)';

  @override
  String get fillTemplateOverviewTitle => 'Alle Vorlagen';

  @override
  String get fillTemplateOverviewHeader => 'Vorlage wählen';

  @override
  String get protocolTemplateIndividualNameField => 'Individueller Begriff';

  @override
  String get protocolTemplateFieldExtraInfo =>
      'ACHTUNG! Individuelle Begriffe müssen angepasst werden! Wenn dies nicht geschieht, wird hierfür ein vordefiniert Wert gewählt.';

  @override
  String get mandatoryFieldsLabel => 'Pflichtfelder verbleibend';

  @override
  String get protocolSuccessfullySaved => 'Protokoll abgesendet.';

  @override
  String get protocolSaveFailed =>
      'Senden des Protokolls fehlgeschlagen. Pflichtfelder fehlen (ggf. Pflichtfelder deaktivieren) oder alle Felder sind leer.';

  @override
  String get protocolSaveFailedDueToNotFilledMandatoryFields =>
      'Nicht alle Pflichtfelder sind befüllt. Protokoll ist nur temporär gespeichert!';

  @override
  String get saveProtocol => 'Speichern';

  @override
  String get protocolLoadError => 'Fehler beim laden der Protkolle, offline?';

  @override
  String get noProtocolsAvailable => 'Bisher keine Protokolle vorhanden.';

  @override
  String get protocolListHeader => 'Protokolle';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get noCategoriesMessage =>
      'In diesem Protokoll gibt es anscheinend keine Kategorien.';

  @override
  String get categoriesTitle => 'Kategorien';

  @override
  String get categoriesOverviewHeader => 'Kategorien';

  @override
  String get fillableFieldsHeader => 'Felder';

  @override
  String get noFieldsMessage =>
      'In dieser Kategorie gibt es keine Felder...komisch oder?';

  @override
  String get mandatoryFieldIconTooltip => 'Pflichtfeld';

  @override
  String get activateMandatory => 'Pflichtfeld wieder aktivieren.';

  @override
  String get deactivateMandatory => 'Pflichtfeld deaktivieren.';

  @override
  String get yesOption => 'Ja';

  @override
  String get noOption => 'Nein';

  @override
  String get protocolFillableFieldTimestampPlaceholder =>
      'Zeitstempel noch nicht gewählt';

  @override
  String get protocolFillableFieldTimestampSetButton => 'Zeit erfassen';

  @override
  String get protocolFillableFieldTimeNoSelection => 'Zeit noch nicht gewählt';

  @override
  String get protocolFillableFieldTimeSetButton => 'Zeit setzen';

  @override
  String get protocolFillableFieldSingleSelectPlaceholder => 'Auswahl treffen';

  @override
  String get protocolFillableFieldSingleSelectCustom => 'Sonstiges';

  @override
  String get protocolFillableFieldSingleSelectCustomInput => 'Eigene Option';

  @override
  String get protocolFillableFieldMultiSelectAddCustom =>
      'Eigene Option hinzufügen';

  @override
  String get protocolFillableFieldSingleSelectClearSelection =>
      'Auswahl entfernen';

  @override
  String get protocolFillableFieldInput => 'Hier eintragen';

  @override
  String get protocolFillableFieldDatePlaceholder => 'Datum noch nicht gewählt';

  @override
  String get protocolFillableFieldDateSetButton => 'Datum setzen';

  @override
  String get protocolFillableFieldBirthdatePlaceholder => 'noch nicht gewählt';

  @override
  String get protocolFillableFieldSetButton => 'Jetzt setzen';

  @override
  String get protocolFillableFieldCountryPlaceholder => 'noch nicht gewählt';

  @override
  String get protocolRegexNotMatchedError =>
      'Falsches Format oder unmöglicher Wert!';

  @override
  String get protocolFillableFieldSingleUserDialogTitle => 'Nutzerauswahl';

  @override
  String get protocolFillableFieldNoUsersAvailableOrError =>
      'Ein Fehler ist aufgetreten, oder keine Nutzer in der selben Gruppe vorhanden.';

  @override
  String get protocolFillableEmployeeSetButton => 'Mitarbeiter wählen';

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
  String get mandatory => 'Pflichtfeld';

  @override
  String get ableToDeactivateMandatory => 'Pflichtfeld deaktivierbar';

  @override
  String get previousCategory => 'Zurück';

  @override
  String get nextCategory => 'Weiter';

  @override
  String get protocolNotAllMandatoryFilledTitle => 'Als entwurf speichern?';

  @override
  String get protocolNotAllMandatoryFilledContent =>
      'Das Protokoll wird als Entwurf gesichert und lässt sich später erneut bearbeiten.';

  @override
  String get protocolMultipleAidServicesTitle => 'Protokoll wirklich absenden?';

  @override
  String get protocolMultipleAidServicesContent =>
      'Dieses Protokoll beinhaltet mehrere Hilfeleistungen. Stattdessen lieber als Entwurf speichern, um später neue Patienten hinzuzufügen?';

  @override
  String get protocolMultipleAidServicesSendButton => 'Speichern und absenden';

  @override
  String get isDraft => 'Entwurf';

  @override
  String get metadataLoadingInWebError =>
      'Metadaten konnten nicht korrekt empfangen werden. Bitte Admin oder Anbieter kontaktieren!';

  @override
  String get defineProtocolNameTitle => 'Protokollbezeichnung';

  @override
  String get defineProtocolNameInfo =>
      'Mit diesen Feldern, lässt sich der Zusatz zum Protkollname bestimmen, welcher ein Protokoll später in der ausgefüllten Form trägt. Es sind nur Pflichtfelder auswählbar und es ist auf maximal 3 beschränkt! Wird nichts ausgewählt, wird nur der Protokollname verwendet. Die Reihenfolge ist änderbar! Ein Beispiel wäre eine Art Vorgangsnummer zu wählen (es wird immer der ausgefüllte Inhalt später gezeigt), welche dann immer an den Protokollnamen angehängt wird.';

  @override
  String get defineProtocolNameButton => 'Protokollname setzen';

  @override
  String get profileEvaluateProtocolTemplateButton => 'Protokolle bewerten';

  @override
  String get approveProtocol => 'Genehmigen';

  @override
  String get declineProtocol => 'Ablehnen';

  @override
  String get enterComment => 'Kommentar hinzufügen';

  @override
  String get commentInfo => 'Hinweise/Anweisungen für den Benutzer...';

  @override
  String get approved => 'Genehmigt';

  @override
  String get notApproved => 'Abgelehnt';

  @override
  String get mandatoryFieldDeactivatedTooltip =>
      'Pflichtfeld wurde deaktiviert.';

  @override
  String get noValuePlaceholder => ' ';

  @override
  String get sentToEvaluate => 'Gesendet';

  @override
  String get fieldCount => 'Anzahl Felder';

  @override
  String get profileBackendUrl => 'Verbundener Server';

  @override
  String get backToOverview => 'Übersicht';

  @override
  String get protocolDeletionTitleQuestion => 'Protokoll löschen?';

  @override
  String get protocolDeletionContentQuestion =>
      'Dies kann nicht rückgängig gemacht werden. Das Protkoll wird ebenfalls nicht bewertet werden können.';

  @override
  String get saveAsDraft => 'Als Entwurf speichern';

  @override
  String get protocolSavedOffline =>
      'Keine Serververbindung, Protokoll lokal gespeichert.';

  @override
  String get offlineNoticeTitle => 'Achtung, keine Serververbindung!';

  @override
  String get offlineNoticeMessage =>
      'Protokolle werden nun lokal gespeichert, du kannst normal weitermachen. Zu finden sind deine lokalen Protokolle unter: Startseite -> Protokoll ausfüllen -> Lokale Protokolle';

  @override
  String get okOption => 'Ok';

  @override
  String get localProtocolsPage => 'Lokale Protokolle';

  @override
  String get offlineProtocolSyncTitleQuestion =>
      'Protokoll mit Server synchronisieren?';

  @override
  String get offlineProtocolSyncContentQuestion =>
      'Wenn nicht alle Pflichtfelder ausgefüllt sind, wird das Protokoll als Entwurf gesendet.';

  @override
  String get downloadProtocol => 'Protokoll herunterladen';

  @override
  String get downloadProtocolName => 'Protokoll';

  @override
  String get settingsButton => 'Einstellungen';

  @override
  String get groupHierarchySettingsButton => 'Vererbungseinstellungen';

  @override
  String get backToCategoryOverview => 'Zurück zur Kategorieübersicht';

  @override
  String get protocolTemplateApprovalProcessLabel =>
      'Genehmigung aus/einschalten';

  @override
  String get templateSettingsLanguageInfo =>
      'Die Spracheinstellung bezieht sich hier ausschließlich auf die Sprache auf dem PDF am ende. Feldbezeichnungen und Einträge werden NICHT übersetzt.';

  @override
  String get templateSettingsApprovalProcessInfo =>
      'Die Genehmigungseinstellung bezieht darauf, ob ein Protokoll einen Genehmigungsprozess (Annehmen/Ablehnen einer Führungsposition) durchlaufen muss, oder direkt als genehmigt gilt.';

  @override
  String get watchComment => 'Kommentar';

  @override
  String get profileConfigureGroupsAndRolesButton =>
      'Berechtigungen konfigurieren';

  @override
  String get errorPushingNewGroup => 'Gruppe konnte nicht angelegt werden';

  @override
  String get configureGroupsAndRolesPostNewGroupPlaceholder =>
      'Gruppenbezeichnung';

  @override
  String get configureGroupsAndRolesPostNewGroupButton => 'Gruppe anlegen';

  @override
  String get configureGroupsAndRolesGroupHeader => 'Gruppen';

  @override
  String get configureGroupsAndRolesUserHeader => 'Nutzer';

  @override
  String get configureGroupsAndRolesErrorLoadingGroup =>
      'Gruppe konnte nicht geladen werden.';

  @override
  String get configureGroupsAndRolesErrorNoGroups => 'Keine Gruppen vorhanden.';

  @override
  String get configureGroupsAndRolesAddMember => 'Mitglieder bearbeiten';

  @override
  String get configureGroupsAndRolesRemoveMember => 'Nutzer entfernen';

  @override
  String get configureGroupsAndRolesAddRole => 'Rolle hinzufügen';

  @override
  String get configureGroupsAndRolesEditRoles => 'Berechtigungen bearbeiten';

  @override
  String get configureGroupsAndRolesUserHeaderSpecific =>
      'Mitgliederspezifische Aktionen';

  @override
  String get configureGroupsAndRolesGroupHeaderSpecific =>
      'Rollenspezifische Aktionen';

  @override
  String get errorPushingNewPermissionToGroup =>
      'Berechtigung konnte nicht verändert werden.';

  @override
  String get configureGroupsAndRolesFirstColumn => 'Rolle';

  @override
  String get configureGroupsAndRolesSecondColumn => 'Beschreibung';

  @override
  String get configureGroupsAndRolesThirdColumn => 'Aktion';

  @override
  String get configureGroupsAndRolesRemove => 'Entfernen';

  @override
  String get configureGroupsAndRolesAdd => 'Hinzufügen';

  @override
  String get permissionReadProtocolsDescription =>
      'Erlaubt das Auslesen von Protokollen';

  @override
  String get permissionWriteProtocolsDescription =>
      'Erlaubt die Bearbeitung und Erstellung von neuen Protokollen';

  @override
  String get permissionFullAccessProtocolsDescription =>
      'Gewährt vollen Zugriff auf Protokolle (Lesen und Schreiben)';

  @override
  String get permissionReadGroupProtocolsDescription =>
      'Erlaubt das Auslesen von Protokollen von Gruppenmitgliedern';

  @override
  String get permissionWriteGroupProtocolsDescription =>
      'Erlaubt das Bearbeiten von Protokollen von Gruppenmitgliedern';

  @override
  String get permissionFullAccessGroupProtocolsDescription =>
      'Gewährt vollen Zugriff auf Gruppenprotokolle (Lesen und Schreiben)';

  @override
  String get permissionReadChildGroupProtocolsDescription =>
      'Erlaubt das Auslesen von Protokollen aller Subgruppen';

  @override
  String get permissionManageProtocolsDescription =>
      'Erlaubt Zugriff auf das Approval-System';

  @override
  String get permissionManageChildGroupProtocolsDescription =>
      'Erlaubt Zugriff auf das Approval-System für Subgruppen';

  @override
  String get permissionWriteTemplatesDescription =>
      'Erlaubt die Bearbeitung und Erstellung von Protokollvorlagen';

  @override
  String get permissionReadTemplatesDescription =>
      'Erlaubt das Auslesen von Protokollvorlagen (für jeden Nutzer notwendig!)';

  @override
  String get permissionFullAccessTemplatesDescription =>
      'Gewährt vollen Zugriff auf Vorlagen (Lesen und Schreiben)';

  @override
  String get permissionManageTemplatesDescription =>
      'Erlaubt das Löschen von Vorlagen';

  @override
  String get permissionDeleteRoleDescription =>
      'Erlaubt es Rollen einer Gruppe zu löschen';

  @override
  String get permissionCreateRoleDescription =>
      'Erlaubt es Rollen zu erstellen und Berechtigungen zuzuweisen';

  @override
  String get permissionManageGroupDescription =>
      'Erlaubt es allgemeine Anpassung an der Gruppe vorzunehmen, bspw. das hinzufügen/entfernen von Mitgliedern';

  @override
  String get permissionDeleteGroupDescription =>
      'Erlaubt es Gruppen zu archivieren';

  @override
  String get permissionCreateGroupDescription =>
      'Erlaubt es Gruppen zu erstellen';

  @override
  String get permissionReadStatisticsDescription =>
      'Erlaubt es Statistiken einzusehen';

  @override
  String get permissionReadChildGroupStatisticsDescription =>
      'Erlaubt es, Statistiken aller Subgruppen einzusehen (zusätzlich zu read_statistics)';

  @override
  String get permissionManageVehiclesDescription =>
      'Erlaubt es Fahrzeuge einer Gruppe anzulegen, zu bearbeiten und zu archivieren.';

  @override
  String get permissionDownloadOwnProtocolsDescription =>
      'Erlaubt es eigenen Protokolle herunterzuladen';

  @override
  String get errorFetchingPermissionsForGroup =>
      'Keine Berechtigungen gefunden, evtl. sind keine vorhanden.';

  @override
  String get errorFetchingUserSearch =>
      'Keine Nutzer gefunden, Internetprobleme?';

  @override
  String get configureGroupsAndRolesEditUser => 'Mitglieder bearbeiten';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get deselectAll => 'Alle entfernen';

  @override
  String get memberInfoForGroupEditor =>
      'Um einen Nutzer zu dieser Gruppe hinzuzufügen muss er zuerst über das Suchfeld ausgewählt werden. Anschließend können die Rollen, welche dieser Gruppe zur Verfügung stehen ausgewählt werden. ACHTUNG: Dieser Nutzer hat am ende dann genau die der Rolle zugewiesenen Berechtigungen.';

  @override
  String get permissionInfoForGroupEditor =>
      'Hier können die Rollen erstellt werden, welche eine Gruppe später zur verfügung stehen. Jeder Rolle können Berechtigungen hinzugefügt werden. ACHTUNG: Die Nutzer in der Gruppe erhalten nicht automatisch jede Rolle, welche der Gruppe hinzugefügt wird.';

  @override
  String get searchUserForGroup => 'Neue Nutzer suchen (id, Name)';

  @override
  String get configureGroupsAndRolesAvailableRoles => 'Berechtigungen anpassen';

  @override
  String get selectedUserFromSystem => 'Gewählter Nutzer';

  @override
  String get changeSelectedUserFromSystem => 'Nutzer wechseln';

  @override
  String get configureGroupsAndRolesPostNewRolePlaceholder =>
      'Rollenbezeichnung';

  @override
  String get configureGroupsAndRolesPostNewRoleButton => 'Rolle anlegen';

  @override
  String get configureGroupsAndRolesRemoveSpecificRole => 'Entfernen';

  @override
  String get configureGroupsAndRolesAddSpecificRole => 'Hinzufügen';

  @override
  String get applicationRolesTitle => 'Systemübergreifende Rollen';

  @override
  String get applicationRolesInfo =>
      'BITTE BEACHTEN! Systemübergreifende Rollen überschreiben Gruppen-Rollen und deren Berechtigungen, das bedeutet, ist ein Nutzer zu einer Systemübergreifenden Rolle zugewiesen mit Berechtigung X, hat er diese für ALLE existierenden Gruppen. Daher empfehlen wir zu beginn eine ADMIN Rolle anzulegen und der Default_ApplicationRole alle Berechtigungen zu entziehen (Ein neu angelegter Nutzer befindet sich automatisch in dieser Default-Rolle).';

  @override
  String get errorLoggingOut =>
      'Das hat leider nicht gekappt. Ohne aktive Serververbindung nicht erlaubt!';

  @override
  String get systemBackOnlineMessage => 'Verbunden.';

  @override
  String get offlineAccessExpiresIn => 'Offline‐Zugriff läuft in ';

  @override
  String get offlineAccessExpiresInSuffix => ' Tagen ab.';

  @override
  String get protocolTemplateSettingsGroups =>
      'Die hier ausgewählten Gruppen sind ebenfalls in der Lage die Protokollvorlage zu bearbeiten und als Besitzer eingetragen!';

  @override
  String get templateSettingsReminder =>
      'Einstellungen vor dem Speichern bitte prüfen.';

  @override
  String get measurementsMlPipelineError =>
      'Fehler bei der Verarbeitung des Bildes.';

  @override
  String get measurementsMlPipeline => 'Automatisch befüllen';

  @override
  String get measurementsMlPipelineLoading => '...';

  @override
  String get pickFromGallery => 'Aus Galerie wählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get measurementsMlPipelineInfo =>
      'Bitte beachte, dass diese Funktion aktuell nur mit unserem eigenen Hosenblock möglich ist.\n\nUm bessere Ergebnisse zu erzielen, sollte das Bild möglichst gerade und bei guter Belichtung aufgenommen werden.';

  @override
  String get pickVitalString =>
      'Mehrere Werte erkannt, welcher soll übernommen werden?';

  @override
  String get pickString => 'Übernehmen';

  @override
  String get forcedLogoutTitle => 'Ausloggen erzwingen?';

  @override
  String get forcedLogoutContent =>
      'Diese Aktion ist nicht widerrufbar. ALLE lokalen Daten werden unwiederbringlich gelöscht! Mache dies nur, wenn es keine andere Möglichkeit mehr gibt.';

  @override
  String get localDataCleared =>
      'Lokale Daten gelöscht. Du kannst dich jetzt neu einloggen.';

  @override
  String get loginWaitTitle => 'Login läuft...';

  @override
  String get protocolFillableMultiSelectButton => 'Auswahl treffen';

  @override
  String get protocolFillableMultiSelectPlaceholder =>
      'Bisher nichts ausgewählt';

  @override
  String get navBarItemStats => 'Statistiken';

  @override
  String get dialogTitleAbortProtocol => 'Achtung!';

  @override
  String get dialogTextAbortProtocol =>
      'Alle nicht gespeicherten Einträge gehen verloren, trotzdem zurück?';

  @override
  String get selectTemplate => 'Protokoll wählen';

  @override
  String get protocolTemplateStatsInfo =>
      'Um Statistiken für ein bestimmtes Protokoll anzuzeigen, bitte wählen.';

  @override
  String get protocolGroupSelector => 'Gruppe wählen';

  @override
  String get selectGroupExplanation =>
      'Das Protokoll wird für die gewählte Gruppe konfiguriert.';

  @override
  String get selectStartDate => 'Startdatum wählen';

  @override
  String get selectEndDate => 'Enddatum wählen';

  @override
  String get statsBasic => 'Basisstatistiken';

  @override
  String get statsBasicSum => 'Anzahl ausgefüllter Protokolle';

  @override
  String get statsBasicAvg => 'Durchschnitt pro Tag';

  @override
  String get statsBasicBestWeekday => 'Häufigste Wochentage';

  @override
  String get statsBasicAllWeekdays => 'Alle Wochentage';

  @override
  String get statsBasicAvgWeekdayHour => 'Durchschnitt pro Stunde je Wochentag';

  @override
  String get statsBasicHour => 'Uhr';

  @override
  String get monday => 'Montag';

  @override
  String get tuesday => 'Dienstag';

  @override
  String get wednesday => 'Mittwoch';

  @override
  String get thursday => 'Donnerstag';

  @override
  String get friday => 'Freitag';

  @override
  String get saturday => 'Samstag';

  @override
  String get sunday => 'Sonntag';

  @override
  String get mondayShort => 'Mo';

  @override
  String get tuesdayShort => 'Di';

  @override
  String get wednesdayShort => 'Mi';

  @override
  String get thursdayShort => 'Do';

  @override
  String get fridayShort => 'Fr';

  @override
  String get saturdayShort => 'Sa';

  @override
  String get sundayShort => 'So';

  @override
  String get statsExecute => 'Statistiken laden';

  @override
  String get protocolDeletionFailed => 'Löschen fehlgeschlagen';

  @override
  String get protocolSubgroupInfoShort => 'Protokoll einer Untergruppe';

  @override
  String get dashboardTab => 'Dashboard';

  @override
  String get dashboardSubtitle =>
      'Tagesaktueller Überblick über alle Gruppen, deren Statistiken du sehen darfst.';

  @override
  String get dashboardInfo =>
      'Zeigt für heute, die letzte Woche oder den letzten Monat die Anzahl ausgefüllter Protokolle im Vergleich zum Vorzeitraum, die Gruppen mit den meisten Protokollen und die meistausgefüllten Vorlagen. Außerdem siehst du, wie viele Protokolle auf deine Genehmigung warten.';

  @override
  String get dashboardRangeToday => 'Heute';

  @override
  String get dashboardRangeWeek => 'Woche';

  @override
  String get dashboardRangeMonth => 'Monat';

  @override
  String get dashboardProtocolCount => 'Ausgefüllte Protokolle';

  @override
  String dashboardCompareToday(String delta) {
    return '$delta gegenüber gestern bis zur selben Uhrzeit';
  }

  @override
  String dashboardComparePrevious(String delta) {
    return '$delta gegenüber dem Vorzeitraum';
  }

  @override
  String get dashboardOpenApprovals => 'Offene Genehmigungen';

  @override
  String get dashboardOpenApprovalsHint => 'Antippen, um zu bewerten';

  @override
  String get dashboardTopGroups => 'Gruppen mit den meisten Protokollen';

  @override
  String get dashboardTopTemplates => 'Meistausgefüllte Vorlagen';

  @override
  String dashboardMoreGroups(int count, int protocols) {
    return '+ $count weitere Gruppen ($protocols Protokolle)';
  }

  @override
  String dashboardMoreTemplates(int count, int protocols) {
    return '+ $count weitere Vorlagen ($protocols Protokolle)';
  }

  @override
  String get dashboardEmptyToday =>
      'Heute wurden noch keine Protokolle ausgefüllt.';

  @override
  String get dashboardEmptyRange =>
      'In diesem Zeitraum wurden keine Protokolle ausgefüllt.';

  @override
  String get dashboardLoadError => 'Das Dashboard konnte nicht geladen werden.';

  @override
  String protocolSubgroupInfoNamed(String groupName) {
    return 'Untergruppe: $groupName';
  }

  @override
  String get protocolSubgroupInfo =>
      'Dieses Protokoll gehört zu einer Untergruppe';

  @override
  String get settingsSaveError =>
      'Protokoll konnten nicht gespeichert werden, alle Felder befüllt? Genug Gruppenberechtigungen? Hinweis: Protokolle können für die eigene Gruppe kopiert werden.';

  @override
  String get copyTemplateToMyGroups => 'Protokollvorlage kopieren';

  @override
  String get errorcopyingGroup =>
      'Protokollvorlage konnte nicht kopiert werden, bitte an zuständigen Admin wenden.';

  @override
  String get copyTemplateConfirmationContent =>
      'Die Protokollvorlage wird in diejenigen Gruppen kopiert, in denen ausreichend Berechtigungen zur Bearbeitung vorhanden sind.';

  @override
  String get exportTemplateButton => 'Exportieren';

  @override
  String get exportTemplateConfirmationContent =>
      'Die Protokollvorlage wird heruntergeladen und kann später als neue Vorlage importiert werden.';

  @override
  String get errorExportingTemplate =>
      'Protokollvorlage konnte nicht exportiert werden.';

  @override
  String get successExportingTemplate => 'Protokollvorlage exportiert.';

  @override
  String get importTemplateButton => 'Importieren';

  @override
  String get errorImportingTemplate =>
      'Protokollvorlage konnte nicht importiert werden.';

  @override
  String get templateVersionUnavailableError =>
      'Die Vorlage in der Version dieses Protokolls konnte nicht geladen werden. Bitte die Internetverbindung prüfen und das Protokoll erneut öffnen.';

  @override
  String get templateUnavailablePdfHint =>
      'Die Vorlage dieses Protokolls ist nicht verfügbar, daher kann es hier nicht angezeigt werden. Das Protokoll kann als PDF heruntergeladen werden.';

  @override
  String get oldTemplateError =>
      'Für dieses Protokoll ist keine Vorlage mehr verfügbar.';

  @override
  String get statisticsFetchError =>
      'Für dieses Protokoll konnten keine Statistiken geladen werden, evtl. keine ausgefüllten Protokolle vorhanden.';

  @override
  String get statsFieldAnalysis => 'Feldanalyse';

  @override
  String get statsSelectField => 'Feld auswählen';

  @override
  String get statsFieldActiveTag => 'Aktuell';

  @override
  String get statsFieldHistoricalTag => 'Historisch';

  @override
  String get statsFieldOwnTextOption => 'Eigener Text (nicht in der Liste)';

  @override
  String get statsFieldValues => 'Feldwerte';

  @override
  String get statsUniqueValues => 'Eindeutige Werte';

  @override
  String get statsProtocolsWithField => 'Protokolle mit diesem Feld';

  @override
  String get statsValueDistribution => 'Wertverteilung';

  @override
  String get statsMonthlyDistribution => 'Monatliche Verteilung';

  @override
  String get statsWeeklyDistribution => 'Wöchentliche Verteilung';

  @override
  String get statsCompareTimePeriods => 'Zeiträume vergleichen';

  @override
  String get statsFindFieldValue => 'Protokolle mit Feldwert finden';

  @override
  String get optional => '(Optional)';

  @override
  String get statsPeriod1 => 'Zeitraum 1';

  @override
  String get statsPeriod2 => 'Zeitraum 2';

  @override
  String get statsComparison => 'Vergleich';

  @override
  String get statsCountDifference => 'Differenz Anzahl';

  @override
  String get statsPercentageChange => 'Prozentuale Änderung';

  @override
  String get statsChartWeekday => 'Wochentag-Chart';

  @override
  String get statsChartHourly => 'Stunden-Chart';

  @override
  String get statsNoData => 'Keine Daten verfügbar';

  @override
  String get statsShowProtocols => 'Protokolle anzeigen';

  @override
  String get statsEmptyValue => 'Leer';

  @override
  String get statsLoadMore => 'Mehr laden';

  @override
  String get statsProtocolCount => 'Protokolle';

  @override
  String get statsAverage => 'Durchschnitt';

  @override
  String get statsTotal => 'Gesamt';

  @override
  String get statsTrendUp => 'Steigend';

  @override
  String get statsTrendDown => 'Fallend';

  @override
  String get statsTrendStable => 'Stabil';

  @override
  String get deleteRoleFromGroupTitle => 'Rolle löschen?';

  @override
  String get deleteRoleFromGroupContent =>
      'Die Rolle wird unwiederbringlich gelöscht. Alle Mitglieder werden entfernt.';

  @override
  String get deleteRoleFromGroupError =>
      'Die Rolle konnte nicht gelöscht werden.';

  @override
  String get backendServiceInfoTitle => 'Willkommen!';

  @override
  String backendServiceInfoBody(String serverExample) {
    return 'Zum Verwenden der App benötigen Sie eine gültige Lizenz. Tragen Sie anschließend Ihr Kundenkürzel in das Feld unten ein (z.B. musterverein) oder die vollständige Serveradresse (z.B. $serverExample). Keine Lizenz oder kein Kundenkürzel zur Hand? Weitere Informationen finden Sie über den Link zur Hersteller-Website unten.';
  }

  @override
  String get manufacturerWebsite => 'Über uns';

  @override
  String get groupsHirarchieButton => 'Hierarchie';

  @override
  String get addChildGroupFirst => 'Neue Untergruppe in ';

  @override
  String get hierarchyTemplatesViewTitle => 'Sichtbare Protokollvorlagen';

  @override
  String get hierarchyTemplatesViewContent =>
      'Die hinzugefügten Protokollvorlagen werden an die Untergruppe vererbt und sind somit ausfüllbar.';

  @override
  String get hierarchyTemplatesEvaluateTitle => 'Bewertbare Protokollvorlagen';

  @override
  String get hierarchyTemplatesEvaluateContent =>
      'Der Untergruppe ist es möglich ausgefüllte Protokolle dieser hinzugefügten Protokollvorlagen zu bewerten (nur im Kontext dieser und allen folgenden Untergruppen).';

  @override
  String get groupIsArchived => 'Archiviert';

  @override
  String get hideArchivedGroupsLabel => 'Archivierte Gruppen ausblenden';

  @override
  String get hideHierarchyGroupsLabel =>
      'Nur über Hierarchie sichtbare Gruppen ausblenden';

  @override
  String get hierarchyTemplateVisibleText => 'Freigegebene Vorlage';

  @override
  String get hierarchyTemplatesApplyToBranchTooltip =>
      'Für ganzen Ast übernehmen';

  @override
  String get hierarchyTemplatesRemoveBranchConfirmTitle =>
      'Vorlage aus ganzem Ast entfernen?';

  @override
  String hierarchyTemplatesRemoveBranchConfirmContent(int count) {
    return 'Dies entfernt die Vorlage auch aus $count Untergruppen. Fortfahren?';
  }

  @override
  String get hierarchyTemplateAddButton => 'Hinzufügen';

  @override
  String get hierarchyTemplateRemoveButton => 'Entfernen';

  @override
  String get hierarchyTemplatesNoneAvailable => 'Keine Vorlagen verfügbar';

  @override
  String get archiveGroupError =>
      'Eine Gruppe mit Subgruppen kann nicht entfernt werden!';

  @override
  String get archiveGroupConfirmationTitle => 'Gruppe entfernen?';

  @override
  String archiveGroupConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other': ' Bei Problemen bitte das Webformular unter $contact ausfüllen.',
    });
    return 'Die Gruppe bleibt für berechtigte Personen als archiviert sichtbar, kann jedoch nicht mehr genutzt werden.$_temp0';
  }

  @override
  String get appUpdateNeeded => 'Update erforderlich';

  @override
  String get appUpdateMessage => 'Bitte aktualisiere die App, um fortzufahren.';

  @override
  String get appUpdateButton => 'Jetzt aktualisieren';

  @override
  String get earlyAccessUpdateTitle => 'Neue Version verfügbar';

  @override
  String get earlyAccessUpdateMessage =>
      'Deine Organisation nimmt am Early-Access-Programm von HvO-Connect teil und erhält neue Funktionen vor allen anderen. Eine neue Version steht für dich bereit, bitte lade sie hier herunter.';

  @override
  String get earlyAccessUpdateHintIos =>
      'Dafür wird die App TestFlight benötigt.';

  @override
  String get earlyAccessUpdateHintAndroid =>
      'Bitte melde dich dabei mit dem Google-Konto an, das du auch im Play Store nutzt.';

  @override
  String get earlyAccessUpdateButton => 'Neue Version herunterladen';

  @override
  String get earlyAccessShowGuide => 'Anleitung anzeigen';

  @override
  String get earlyAccessBadgeLabel => 'Early Access';

  @override
  String get earlyAccessSheetTitle => 'Early-Access-Programm';

  @override
  String get earlyAccessSheetMessage =>
      'Deine Organisation testet neue Versionen von HvO-Connect, bevor sie offiziell erscheinen. So bekommst du neue Funktionen früher. Gelegentlich kann noch etwas haken. Rückmeldungen helfen uns sehr.';

  @override
  String get earlyAccessGuideButton => 'Anleitung für dein Gerät';

  @override
  String get earlyAccessMoreInfo => 'Mehr zum Programm';

  @override
  String get earlyAccessDownloadLatest => 'Neueste Version herunterladen';

  @override
  String get copy => 'Kopieren';

  @override
  String get urlCopiedNotification => 'URL in die Zwischenablage kopiert';

  @override
  String get urlCopiedNotificationFailed => 'URL konnte nicht kopiert werden';

  @override
  String get existingGroupsTitle =>
      'Bestehende Gruppe als Untergruppe definieren';

  @override
  String get noExistingGroupsFailureInfo =>
      'Es sind keine Gruppen vorhanden, bitte erstelle eine neue Gruppe.';

  @override
  String get successAddingExistingGroupToAnother =>
      'Gruppe erfolgreich als Untergruppe hinzugefügt.';

  @override
  String get errorAddingExistingGroupToAnother =>
      'Gruppe konnte nicht als Untergruppe hinzugefügt werden. Evtl. hat diese Gruppe bereits eine übergeordnete Gruppe?';

  @override
  String get addExistingChildGroupToAnotherButton =>
      'Ausgewählte Gruppe als Untergruppe definieren';

  @override
  String get saveNewGroupButton => 'Neue Gruppe erstellen';

  @override
  String get statisticsInfoDialog =>
      'Die hier angezeigten Statistiken basieren auf den ausgefüllten Protokollen für die ausgewählte Vorlage. Angezeigt werden NUR Protokolle in Gruppen, auf die du Zugriff hast. Mit der Berechtigung read_child_group_statistics werden auch Protokolle von Untergruppen berücksichtigt! Dies kann mit Auswahl der optionalen Checkbox jedoch verhindert werden.';

  @override
  String get selectStartDateShort => 'Startdatum';

  @override
  String get selectEndDateShort => 'Enddatum';

  @override
  String get selectStatus => 'Status';

  @override
  String get selectGroupFilter => 'Gruppe';

  @override
  String get selectProtocolFilter => 'Protokoll';

  @override
  String get filterButtonLabel => 'Filter';

  @override
  String get filterSheetTitle => 'Protokolle filtern';

  @override
  String get resetFiltersButtonLabel => 'Zurücksetzen';

  @override
  String get applyFiltersButtonLabel => 'Anwenden';

  @override
  String get onlyShowOwnGroups =>
      'Nur Protokolle aus eigenen Gruppen berücksichtigen';

  @override
  String get errorShowingNotifications =>
      'Benachrichtigungseinstellungen konnten nicht geladen werden.';

  @override
  String get noAccountEmailFound => 'Keine E-Mail für dieses Konto gefunden.';

  @override
  String get errorSavingNotificationSettings =>
      'Benachrichtigungseinstellungen konnten nicht gespeichert werden.';

  @override
  String get notificationTitle => 'Benachrichtigungen';

  @override
  String get notifyIfDeclinedText =>
      'Benachrichtige mich, wenn eines meiner Protokolle abgelehnt wurde';

  @override
  String get notifyIfApprovedText =>
      'Benachrichtige mich, wenn eines meiner Protokolle genehmigt wurde';

  @override
  String get notifyIfTooLongDraftText =>
      'Benachrichtige mich, wenn eines meiner Protokolle zu lange im Entwurfsstatus ist';

  @override
  String get notificationInfoAgreement =>
      'Durch Aktivieren der Benachrichtigungen wird zugestimmt, dass E-Mails zu den ausgewählten Ereignissen gesendet werden.';

  @override
  String get diveraKeyLabel => 'Divera 24/7 Accesskey';

  @override
  String get diveraKeyHelperText =>
      'Dieser Key eraubt es Alarmdaten automatisch in Protokolle zu übertragen. Zu finden ist dieser in der Divera 24/7 App unter: Verwaltung -> Einstellungen -> API.';

  @override
  String get diveraImportButton => 'Aus Divera 24/7 importieren';

  @override
  String get diveraImportNoIdError => 'Bitte zuerst eine Alarm-ID eintragen.';

  @override
  String get diveraImportSuccess => 'Daten erfolgreich aus Divera importiert.';

  @override
  String get diveraImportError =>
      'Fehler beim Importieren der Daten aus Divera.';

  @override
  String get signatureEmptyError => 'Keine Unterschriften vorhanden.';

  @override
  String get errorDecodingSignature =>
      'Fehler beim Dekodieren der Unterschrift.';

  @override
  String get signatureTooLarge =>
      'Die Unterschrift ist zu groß und verursacht zu viel Speicherplatz. Bitte kleiner zeichnen.';

  @override
  String get alarmAutofillOptionId => 'Alarmschlüssel';

  @override
  String get alarmWithIdNotFound =>
      'Kein Alarm mit diesem Schlüssel gefunden. Daten des letzten Alarms importiert.';

  @override
  String get alarmAutofillOptionMessageText => 'Meldetext';

  @override
  String get alarmAutofillOptionKeyword => 'Stichwort';

  @override
  String get alarmAutofillOptionAlarmTime => 'Alarmzeit';

  @override
  String get alarmAutofillOptionAddress => 'Adresse';

  @override
  String get alarmAutofillOptionPatientName => 'Patientenname';

  @override
  String get alarmAutofillOptionVehicles => 'Fahrzeuge';

  @override
  String get protocolTemplateFieldAlarmAutofillInfo =>
      'Dieses Feld kann automatisch Daten aus Divera und Alamos übernehmen.';

  @override
  String get protocolTemplateFieldExtraInfoAlarmAutofill =>
      'Hinweis: Nur die hier ausgewählten Felder werden später automatisch befüllt.';

  @override
  String get autoimportNoAlarmDataFound =>
      'Keine Daten zur übernahme gefunden.';

  @override
  String get autoimportNotLoggedIn =>
      'Datenübernahme nicht möglich, kein Nutzer ist eingeloggt.';

  @override
  String get autoimportNoProtocolWritePermissions =>
      'Datenübernahme nicht möglich, nicht genug Berechtigung zum Erstellen von Protokollen.';

  @override
  String get autoimportNoGroupsAvailableForTemplate =>
      'Datenübernahme nicht möglich, keine Gruppen mit Berechtigung zum Erstellen von Protokollen vorhanden.';

  @override
  String get autoimportGroupSelectionError =>
      'Fehler bei der Auswahl der Gruppe für die Datenübernahme.';

  @override
  String get autoimportAlarmDataImportedSuccessfully =>
      'Daten erfolgreich übernommen.';

  @override
  String get autoimportAlarmDataImportError => 'Fehler bei Datenübernahme.';

  @override
  String get autoimportRecievedDataFromService => 'Datenübernahme von';

  @override
  String get autoimportNoTemplatesWithAlarmAutofillField =>
      'Datenübernahme nicht möglich, es ist keine Protokollvorlage mit einem Feld für automatisches Befüllen vorhanden.';

  @override
  String get autoimportTitleSelectTempateForImport =>
      'Vorlage für Datenübernahme auswählen';

  @override
  String get autoimportContentChooseTemplate =>
      'Bitte wähle eine Protokollvorlage aus, für die die Daten übernommen werden sollen:';

  @override
  String get hiorgSetupTitle => 'HiOrg wurde noch nicht Konfiguriert!';

  @override
  String hiorgSetupMessage(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '.',
      'other': ' oder den Support über $contact.',
    });
    return 'Um sich über HiOrg anzumelden, muss dies zunächst konfiguriert werden. Im Optimalfall erfolgt dies über einen HiOrg-Login mit einem Service-Account und entsprechend langer Tokengültigkeit. Bei Fragen wenden Sie sich an Ihren Administrator$_temp0';
  }

  @override
  String get hiorgSetupSuccess => 'HiOrg erfolgreich konfiguriert';

  @override
  String get hiorgSetupFailed => 'HiOrg-Konfiguration fehlgeschlagen';

  @override
  String get continueButton => 'Fortfahren';

  @override
  String get hiOrgConfigTitle => 'HiOrg-Gruppen konfigurieren';

  @override
  String get hiOrgConfigInfo =>
      'Mit dieser Einstellung kann die Gruppenberechtigungslogik von HiOrg nachgebildet werden. Wie in HiOrg kann unter System -> Einstellungen -> Gruppen/Mitarbeiterliste ausgewählt werden, welche Mitglieder einer Gruppe die jeweils anderen nicht sehen dürfen. Bitte beachte, dass diese Einstellungen separat durchgeführt werden müssen. Es ist nicht möglich, sie aus HiOrg zu importieren! Achtung: Ist ein Mitglied noch einer weiteren Gruppe zugeordnet, für die diese Einschränkung nicht gilt, so kann auch die gesamte Mitgliederliste eingesehen werden.';

  @override
  String get hiOrgCannotSeeOtherGroups =>
      'Mitglieder können Nutzer anderer Gruppen nicht sehen';

  @override
  String get hiOrgCannotSeeOtherGroupsLabel =>
      'Kann andere Gruppen nicht sehen';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel =>
      'Kann andere Gruppen auch mit erweiterten Berechtigungen nicht sehen';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Mitglieder können Nutzer anderer Gruppen auch mit erweiterten Berechtigungen nicht sehen';

  @override
  String get hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Mitglieder können Nutzer anderer Gruppen mit erweiterten Berechtigungen sehen';

  @override
  String get hiOrgCanSeeOtherGroups =>
      'Mitglieder können Nutzer anderer Gruppen sehen';

  @override
  String get savedHiOrgDataSuccessfully =>
      'HiOrg Gruppensichtbarkeit erfolgreich gespeichert';

  @override
  String get errorSavingHiOrgData =>
      'Fehler beim Speichern der HiOrg Gruppensichtbarkeit';

  @override
  String get hiOrgConfigInfoLinkText => 'HiOrg Doku';

  @override
  String get noHiOrgDataAvailable =>
      'Keine Daten aus HiOrg vorhanden, evtl. fehlende Gruppenzuweisungen von Nutzern in HiOrg?';

  @override
  String get protocolFillableFieldSingleUserDialogHiOrgInfoMessage =>
      'Die hier angezeigten Nutzer basieren auf den Gruppensichtbarkeitsregeln von HiOrg. Es werden nur Nutzer angezeigt, die laut HiOrg für dich sichtbar sind. Wenn du erwartest, dass hier mehr Nutzer angezeigt werden, überprüfe bitte die Gruppensichtbarkeitseinstellungen in HiOrg und HvO-Connect.';

  @override
  String get hiOrgReconfigureTitle => 'HiOrg neu konfigurieren';

  @override
  String get hiOrgReconfigureAcceptButton => 'Neu konfigurieren';

  @override
  String get hiOrgReconfigureContent =>
      'Wir bieten die Möglichkeit, HiOrg im Fehlerfall neu zu konfigurieren. Dabei werden hauptsächlich alle Gruppen und Nutzer sowie deren HiOrg-Berechtigungen neu geladen. ACHTUNG: Dies kann nur von einem Admin mit entsprechenden Berechtigungen ausgeführt werden. Wir empfehlen, den gleichen Service-Account wie zu Beginn zu verwenden. Eine Neukonfiguration von HiOrg ist nicht notwendig, wenn sich nur die Gruppenzuweisungen von Nutzern geändert haben. Dies ist nur bei Problemen mit der aktuellen HiOrg-Konfiguration notwendig.';

  @override
  String get hiOrgReconfigureContentButton =>
      'Vor dem Fortfahren bitte die Infos zur erneuten HiOrg-Konfiguration (Info-Icon) lesen. Danach erfolgt ein Logout. Stelle sicher, dass keine lokalen Protokolle mehr offen sind, da diese sonst verloren gehen!';

  @override
  String get hiOrgReconfigurationFailed =>
      'Erneute HiOrg-Konfiguration fehlgeschlagen';

  @override
  String get odometerStatisticsTab => 'Kilometerstand';

  @override
  String get odometerSelectVehicle => 'Fahrzeug auswählen';

  @override
  String get odometerNoVehicles => 'Keine Fahrzeuge definiert';

  @override
  String get odometerResultTitle => 'Kilometer-Statistik';

  @override
  String get odometerVehicle => 'Fahrzeug';

  @override
  String get odometerPeriod => 'Zeitraum';

  @override
  String get odometerTotalKm => 'Gesamtstrecke';

  @override
  String get odometerMonths => 'Monate';

  @override
  String get odometerAvgPerMonth => 'Ø pro Monat';

  @override
  String get odometerCurrentKm => 'Aktueller Kilometerstand';

  @override
  String get loadingMessage => 'Noch etwas Geduld, es dauert nicht mehr lange';

  @override
  String get perfusorFieldDrug => 'Medikament';

  @override
  String get perfusorFieldRate => 'Laufrate';

  @override
  String get perfusorFieldRateUnit => 'Einheit der Laufrate';

  @override
  String get perfusorFieldConcentration => 'Konzentration';

  @override
  String get perfusorFieldConcentrationUnit => 'Konzentrationseinheit';

  @override
  String get perfusorFieldVolume => 'Gesamtvolumen';

  @override
  String get perfusorFieldStart => 'Start';

  @override
  String get perfusorFieldStop => 'Stopp';

  @override
  String get perfusorFieldLabel => 'Perfusor';

  @override
  String get protocolTemplateFieldPerfusorInfo =>
      'Hier können Daten für einen Perfusor eingetragen werden.';

  @override
  String get aidServicesFieldPatientName => 'Patientenname';

  @override
  String get aidServicesFieldTime => 'Zeitpunkt';

  @override
  String get aidServicesFieldAidDescription => 'Hilfeleistung';

  @override
  String get multipleAidServicesFieldLabel => 'Mehrere Hilfeleistungen';

  @override
  String get protocolTemplateFieldAidServicesInfo =>
      'Hier können Daten für mehrere Hilfeleistungen eingetragen werden. Bspw. bei Sanitätsdiensten.';

  @override
  String get permissionSystemExportDescription =>
      'Erlaubt den Export und Import von Systemdaten (verschlüsselt).';

  @override
  String get systemExportPageTitle => 'System Export / Import';

  @override
  String get systemExportBetaWarning =>
      'Beta-Funktion: Diese Funktion befindet sich noch in der Entwicklung. Nutze sie nicht produktiv, ohne vorher ein Backup erstellt zu haben.';

  @override
  String get systemExportStartButton => 'Export starten';

  @override
  String get systemExportImportButton => 'Import';

  @override
  String get systemExportStartDialogTitle => 'Neuen Export erstellen';

  @override
  String get systemExportKeyBannerInfo =>
      'Der Entschlüsselungsschlüssel wird ausschließlich über die App übertragen. Öffne nach dem Export diese App auf einem autorisierten Gerät, um den Download zu starten.';

  @override
  String get systemExportScopeLabel => 'Umfang';

  @override
  String get systemExportScopeAll => 'Alles';

  @override
  String get systemExportScopeGroups => 'Nur Gruppen';

  @override
  String get systemExportDateRangeLabel => 'Zeitraum (optional)';

  @override
  String get systemExportDateFrom => 'Von';

  @override
  String get systemExportDateTo => 'Bis';

  @override
  String get systemExportDateRangeError =>
      'Das Enddatum muss nach dem Startdatum liegen.';

  @override
  String get systemExportContentLabel => 'Inhalte';

  @override
  String get systemExportIncludeTemplates => 'Vorlagen einschließen';

  @override
  String get systemExportIncludeProtocols => 'Protokolle einschließen';

  @override
  String get systemExportStatusPending => 'In Bearbeitung';

  @override
  String get systemExportStatusCompleted => 'Abgeschlossen';

  @override
  String get systemExportStatusFailed => 'Fehlgeschlagen';

  @override
  String get systemExportDownloadButton => 'Herunterladen & entschlüsseln';

  @override
  String get systemExportDownloadSuccess =>
      'Export erfolgreich heruntergeladen';

  @override
  String get systemExportSaveDialogTitle => 'Export speichern als …';

  @override
  String get systemExportDeleteTitle => 'Export löschen';

  @override
  String systemExportDeleteConfirmation(String name) {
    return 'Möchtest du den Export \"$name\" unwiderruflich löschen?';
  }

  @override
  String get systemExportDeletedSuccess => 'Export erfolgreich gelöscht';

  @override
  String get systemExportStartedSuccess =>
      'Export gestartet – du erhältst eine E-Mail wenn er fertig ist.';

  @override
  String get systemExportEmpty => 'Keine Exporte vorhanden';

  @override
  String get systemExportLoadError => 'Exporte konnten nicht geladen werden';

  @override
  String get systemExportErrorGeneric =>
      'Es ist ein Fehler aufgetreten. Bitte versuche es erneut.';

  @override
  String get systemImportDialogTitle => 'System-Import';

  @override
  String get systemImportUseFileUpload => 'Datei hochladen';

  @override
  String get systemImportObjectNameLabel => 'Export-Dateiname (ObjectName)';

  @override
  String get systemImportObjectNameRequired => 'Bitte den Dateinamen eingeben.';

  @override
  String get systemImportKeyLabel => 'AES-Schlüssel (Hex)';

  @override
  String get systemImportKeyRequired => 'Bitte den AES-Schlüssel eingeben.';

  @override
  String get systemImportKeyLengthError =>
      'Der Schlüssel muss genau 64 Hex-Zeichen lang sein.';

  @override
  String get systemImportKeyFormatError =>
      'Der Schlüssel darf nur Hex-Zeichen enthalten (0–9, a–f).';

  @override
  String get systemImportKeyHint =>
      'Der Schlüssel wird nur in diesem Gerät im Arbeitsspeicher gehalten und nie gespeichert.';

  @override
  String get systemImportDropzoneHint => 'Tippe zum Auswählen einer .zip-Datei';

  @override
  String get systemImportDropzoneSubHint =>
      'Nur .zip-Dateien werden akzeptiert';

  @override
  String get systemImportStartButton => 'Import starten';

  @override
  String get systemImportInProgress => 'Import wird durchgeführt…';

  @override
  String get systemImportSuccess => 'Import erfolgreich abgeschlossen';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get deleteButton => 'Löschen';

  @override
  String get retryButton => 'Erneut versuchen';

  @override
  String get templatesStillLoadingMessage =>
      'Die Protokollvorlagen werden noch geladen, bitte einen Moment Geduld.';

  @override
  String get dateTimeFieldLabel => 'Datum & Uhrzeit';

  @override
  String get measurementTimeSeriesFieldLabel => 'Messdaten-Verlauf';

  @override
  String get protocolTemplateFieldDateTimeInfo =>
      'Dieses Feld dient zur Erfassung von Datum und Uhrzeit in einem kombinierten Schritt.';

  @override
  String get protocolTemplateFieldMeasurementTimeSeriesInfo =>
      'Dieses Feld dient zur Erfassung von Messwert-Verläufen mit Zeitstempel. Es können beliebig viele Einträge hinzugefügt werden. Ist NIBP oder IBP als Option vorhanden, werden eigenständige Sys- und Dia-Felder bei der Eingabe automatisch ausgeblendet, da der Blutdruck dort bereits kombiniert erfasst wird.';

  @override
  String get protocolFillableFieldDateTimePlaceholder =>
      'Datum & Uhrzeit noch nicht gewählt';

  @override
  String get protocolFillableFieldDateTimeSetButton => 'Datum & Uhrzeit setzen';

  @override
  String get measurementTimeSeriesAddEntry => 'Eintrag hinzufügen';

  @override
  String get measurementTimeSeriesTimestamp => 'Zeitstempel';

  @override
  String get measurementTimeSeriesType => 'Typ';

  @override
  String get measurementTimeSeriesValue => 'Wert';

  @override
  String get measurementTimeSeriesNoEntries => 'Keine Einträge vorhanden';

  @override
  String get measurementFieldSys => 'Systolischer Druck (Sys)';

  @override
  String get measurementFieldDia => 'Diastolischer Druck (Dia)';

  @override
  String get backendQrScanButton => 'QR-Code scannen';

  @override
  String get backendQrScannerTitle => 'QR-Code scannen';

  @override
  String get backendQrScannerClose => 'Scanner schließen';

  @override
  String get backendQrScannerTorch => 'Taschenlampe';

  @override
  String get backendQrScannerSwitchCamera => 'Kamera wechseln';

  @override
  String get backendQrScannerError => 'Kamerafehler';

  @override
  String get backendQrPermissionDenied => 'Kein Kamerazugriff';

  @override
  String get backendQrPermissionDeniedBody =>
      'Bitte erteile der App Kamerazugriff in den Geräteeinstellungen.';

  @override
  String get backendQrResultTitle => 'QR-Code erkannt';

  @override
  String get backendQrResultUse => 'Übernehmen';

  @override
  String get backendQrResultCopy => 'Kopieren';

  @override
  String get backendQrResultShare => 'Teilen';

  @override
  String get backendQrResultOpen => 'Öffnen';

  @override
  String get backendQrResultRescan => 'Erneut scannen';

  @override
  String get serverQrShowTooltip => 'QR-Code anzeigen';

  @override
  String get serverQrDialogCopyButton => 'Kopieren';

  @override
  String get serverQrDialogShareButton => 'Teilen';

  @override
  String get serverQrDialogCloseButton => 'Schließen';

  @override
  String get licensesPageTitle => 'Open-Source-Lizenzen';

  @override
  String get licensesProfileTileSubtitle =>
      'Verwendete Bibliotheken und deren Lizenzen';

  @override
  String get licensesPageFallbackTooltip => 'Standard-Lizenzseite öffnen';

  @override
  String get licensesPageLoading => 'Lizenzen werden geladen …';

  @override
  String get licensesPageEmpty => 'Keine Pakete gefunden.';

  @override
  String get licensesPageSearchHint => 'Paket suchen …';

  @override
  String get licensesPageSearchClear => 'Suche löschen';

  @override
  String get licensesPageRetry => 'Erneut versuchen';

  @override
  String licensesPageErrorLoading(Object error) {
    return 'Lizenzen konnten nicht geladen werden:\n$error';
  }

  @override
  String get licensesCopyButton => 'Kopieren';

  @override
  String get licensesShareButton => 'Teilen';

  @override
  String licensesCopiedSnackbar(Object packageName) {
    return 'Lizenz von „$packageName“ kopiert.';
  }

  @override
  String licensesShareSubject(Object packageName) {
    return 'Open-Source-Lizenz: $packageName';
  }

  @override
  String get injuryMapFieldLabel => 'Verletzungsbild';

  @override
  String get protocolTemplateFieldInjuryMapInfo =>
      'Dieses Feld ermöglicht die Erfassung von Verletzungen auf einer Körperkarte mit optionalem Foto und Beschreibung.';

  @override
  String get injuryMapAddInjury => 'Verletzung hinzufügen';

  @override
  String get injuryMapFrontView => 'Vorderseite';

  @override
  String get injuryMapBackView => 'Rückseite';

  @override
  String get injuryMapDescriptionLabel => 'Beschreibung';

  @override
  String get injuryMapPickCamera => 'Foto aufnehmen';

  @override
  String get injuryMapPickGallery => 'Aus Galerie';

  @override
  String get injuryMapNoEntries => 'Keine Verletzungen eingetragen';

  @override
  String get injuryMapTapToAdd =>
      'Auf den Körper tippen, um eine Verletzung hinzuzufügen. Marker antippen zum Löschen.';

  @override
  String get injuryMapDeleteTooltip => 'Verletzung löschen';

  @override
  String get injuryMapDeleteConfirm =>
      'Soll diese Verletzung wirklich gelöscht werden?';

  @override
  String get injuryMapDeleteConfirmButton => 'Löschen';

  @override
  String get mandatoryFieldDeactivatedByRuleset =>
      'Pflichtfeld durch Regel deaktiviert';

  @override
  String get ruleset => 'Ruleset';

  @override
  String get addRule => 'Regel hinzufügen';

  @override
  String get createNewRuleset => 'Neues Ruleset erstellen';

  @override
  String get rulesetSelectionMissing =>
      'Bitte Feld und Aktion auf ein Zielfeld auswählen';

  @override
  String get rulesetAddedSaveReminder =>
      'Ruleset hinzugefügt. Speichern nicht vergessen!';

  @override
  String get activeRulesets => 'Aktive Rulesets';

  @override
  String get noRulesetsCreated => 'Es wurden noch keine Rulesets angelegt.';

  @override
  String get rulesetRemovedSaveReminder =>
      'Ruleset wurde entfernt. Speichern nicht vergessen!';

  @override
  String get noSupportedFieldsForRuleset =>
      'Es scheint keine Felder zu geben, welche diese Funktion unterstützen. Aktuell unterstützte Felder: Checkboxen.';

  @override
  String get triggerField => 'Trigger-Feld';

  @override
  String get condition => 'Bedingung';

  @override
  String get checkboxIsActive => 'Checkbox ist aktiv';

  @override
  String get checkboxIsInactive => 'Checkbox ist nicht aktiv';

  @override
  String get yesNoIsYes => 'Wert steht auf Ja';

  @override
  String get yesNoIsNo => 'Wert steht auf Nein';

  @override
  String get deactivateMandatoryFieldsWhenConditionMatches =>
      'Wenn die Bedingung erfüllt ist, sollen folgende Pflichtfelder deaktiviert werden:';

  @override
  String get doNotShowFieldsWhenConditionMatches =>
      'Wenn die Bedingung erfüllt ist, sollen folgende Felder ausgeblendet werden:';

  @override
  String get showFieldsWhenConditionMatches =>
      'Wenn die Bedingung erfüllt ist, sollen folgende Felder eingeblendet werden:';

  @override
  String get noTargetFieldsForRuleset =>
      'Es gibt keine Felder, welche als Ziel für diese Regel ausgewählt werden können.';

  @override
  String get deactivateMandatoryFields => 'Pflichtfelder deaktivieren';

  @override
  String get hideFields => 'Felder ausblenden';

  @override
  String get showFields => 'Felder einblenden';

  @override
  String get volumeInFieldLabel => 'Flüssigkeitsaufnahme';

  @override
  String get volumeOutFieldLabel => 'Flüssigkeitsverlust';

  @override
  String get protocolTemplateFieldVolumeInInfo =>
      'Dieses Feld erfasst Flüssigkeitsaufnahmen wie Infusionen, Boli oder orale Aufnahmen. Es können mehrere Einträge hinzugefügt werden.';

  @override
  String get protocolTemplateFieldVolumeOutInfo =>
      'Dieses Feld erfasst Flüssigkeitsverluste wie Urin, Drainage oder Erbrechen. Es können mehrere Einträge hinzugefügt werden.';

  @override
  String get entryType => 'Flüssigkeitstyp';

  @override
  String get substanceLabel => 'Substanz';

  @override
  String get volumeLabel => 'Volumen';

  @override
  String get rateLabel => 'Rate';

  @override
  String get concentrationLabel => 'Konzentration';

  @override
  String get unitLabel => 'Einheit';

  @override
  String get noSelectionLabel => 'Keine Auswahl';

  @override
  String get editEntry => 'Eintrag bearbeiten';

  @override
  String get validationErrorMessage =>
      'Ungültiger Eintrag. Bitte überprüfen Sie alle Felder.';

  @override
  String get volumeEntryTypeOralIntake => 'Orale Zufuhr';

  @override
  String get volumeEntryTypeInfusion => 'Infusion';

  @override
  String get volumeEntryTypePerfusor => 'Perfusor';

  @override
  String get volumeEntryTypeBolus => 'Bolus';

  @override
  String get volumeEntryTypeInjection => 'Injektion';

  @override
  String get volumeEntryTypeTransfusion => 'Transfusion';

  @override
  String get volumeEntryTypeFlush => 'Spülung';

  @override
  String get volumeEntryTypeUrine => 'Urin';

  @override
  String get volumeEntryTypeBloodLoss => 'Blutverlust';

  @override
  String get volumeEntryTypeVomiting => 'Erbrechen';

  @override
  String get volumeEntryTypeDrainage => 'Drainage';

  @override
  String get volumeEntryTypeStool => 'Stuhl';

  @override
  String get volumeEntryTypeOther => 'Sonstiges';

  @override
  String get templateMustHaveAtLeastOneGroup =>
      'Die Vorlage muss mindestens einer Gruppe zugeordnet sein, damit sie verwendet werden kann.';

  @override
  String get sendTestEmailButton => 'Test-E-Mail senden';

  @override
  String get testEmailSentSuccess => 'Test-E-Mail wurde erfolgreich gesendet.';

  @override
  String get testEmailNoEmail =>
      'Keine E-Mail-Adresse hinterlegt. Bitte zuerst Einstellungen speichern.';

  @override
  String get testEmailSmtpError =>
      'Test-E-Mail konnte nicht gesendet werden (SMTP-Fehler). Bitte den Server-Administrator informieren.';

  @override
  String get testEmailUnknownError =>
      'Test-E-Mail konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String get mandatoryFieldsTitle => 'Pflichtfelder';

  @override
  String get allMandatoryFieldsCompleted =>
      'Alle Pflichtfelder dieser Kategorie sind ausgefüllt.';

  @override
  String get oneMandatoryFieldMissing => 'Ein Pflichtfeld fehlt noch.';

  @override
  String get multipleMandatoryFieldsMissing =>
      'Mehrere Pflichtfelder fehlen noch.';

  @override
  String get categoryComplete => 'Kategorie vollständig';

  @override
  String get nextMandatoryField => 'Zum nächsten Pflichtfeld';

  @override
  String get csvIsBeingGenerated => 'CSV wird erstellt …';

  @override
  String get downloadCsvButton => 'CSV herunterladen';

  @override
  String get safeCsvButton => 'CSV speichern';

  @override
  String get csvGenerationFailed =>
      'CSV konnte nicht erstellt werden. Bitte versuche es erneut.';

  @override
  String get basisStatisticsTitle => 'Basis-Statistiken';

  @override
  String get statisticsCsvSimplifiedHint =>
      'Die hier angezeigten Werte sind aufgrund der Komplexität vereinfacht dargestellt. Für eine detailliertere und erweiterte Auswertung nutze den CSV-Export. Dieser ist vorerst nur auf Deutsch verfügbar.';

  @override
  String get statisticsCsvExtendedComingSoon =>
      'Erweiterte CSV-Statistik für diesen Bereich ist in Entwicklung.';

  @override
  String get importChooserTitle => 'Vorlage importieren';

  @override
  String get importFromFileOption => 'Aus Datei';

  @override
  String get importFromFileOptionSubtitle => 'JSON-Datei vom Gerät auswählen';

  @override
  String get importFromLibraryOption => 'Aus Vorlagen-Bibliothek';

  @override
  String get importFromLibraryOptionSubtitle =>
      'Aus vordefinierten Protokollvorlagen wählen';

  @override
  String get predefinedTemplateLibraryTitle => 'Vorlagen-Bibliothek';

  @override
  String get predefinedTemplatesFetchError =>
      'Vordefinierte Vorlagen konnten nicht geladen werden.';

  @override
  String get noPredefinedTemplatesMessage =>
      'Keine vordefinierten Vorlagen verfügbar.';

  @override
  String get categoryCount => 'Anzahl Kategorien';

  @override
  String get predefinedTemplateDetailTitle => 'Vorlagenvorschau';

  @override
  String get noSchemaCategoriesMessage =>
      'Diese Vorlage enthält keine Kategorien.';

  @override
  String get useThisTemplateButton => 'Übernehmen';

  @override
  String get importPredefinedTemplateDialogTitle => 'Vorlage übernehmen';

  @override
  String get importTemplateGroupsHint =>
      'Wähle die Gruppe(n), denen die neue Vorlage zugeordnet werden soll.';

  @override
  String get templateImportedSuccessfully => 'Vorlage erfolgreich übernommen.';

  @override
  String get errorImportingPredefinedTemplate =>
      'Vorlage konnte nicht aus der Bibliothek übernommen werden.';

  @override
  String predefinedTemplateBadgeShort(String version) {
    return 'Systemvorlage · Version: $version';
  }

  @override
  String get predefinedTemplateGenericBadge =>
      'Basiert auf einer Bibliotheksvorlage';

  @override
  String get expertModeLabel => 'Expertenmodus';

  @override
  String get expertModeWarningTitle => 'Expertenmodus aktivieren?';

  @override
  String get expertModeWarningContent =>
      'Im Expertenmodus können Schema, Sprache, Freigabeprozess, Aktionen, Protokollname-Felder und Gruppen bearbeitet werden. Änderungen am Schema können nicht rückgängig gemacht werden.';

  @override
  String get predefinedSettingsLockedInfo =>
      'Diese Einstellungen sind gesperrt, da diese Vorlage auf einer Bibliotheksvorlage basiert. Aktiviere den Expertenmodus im Bearbeitungsformular, um sie zu ändern.';

  @override
  String get categoryViewOnlyInfo =>
      'Nur Ansicht: Aktiviere den Expertenmodus, um diese Kategorie zu bearbeiten.';

  @override
  String get vehicleManagementButton => 'Fahrzeuge verwalten';

  @override
  String get vehicleManagementInfo =>
      'Hier können die Fahrzeuge dieser Gruppe angelegt, bearbeitet und archiviert werden.';

  @override
  String get vehicleFahrzeugkennungLabel => 'Fahrzeugkennung';

  @override
  String get vehicleKennzeichenLabel => 'Kennzeichen';

  @override
  String get vehicleResponsibleUserLabel => 'Verantwortlicher';

  @override
  String get vehicleResponsibleUserNone => 'Kein Verantwortlicher';

  @override
  String get vehicleInitialOdometerLabel => 'Anfangskilometerstand (km)';

  @override
  String get vehicleCurrentOdometerLabel => 'Aktueller Kilometerstand';

  @override
  String get vehicleNextMonthEndCheckLabel => 'Fälligkeit Monatsendcheck';

  @override
  String get vehicleLastMonthEndCheckLabel => 'Letzter Monatsendcheck';

  @override
  String get vehicleAddButton => 'Fahrzeug anlegen';

  @override
  String get vehicleArchiveTooltip => 'Fahrzeug entfernen';

  @override
  String get vehicleCreateError => 'Fahrzeug konnte nicht angelegt werden.';

  @override
  String get vehicleSaveError => 'Fahrzeug konnte nicht gespeichert werden.';

  @override
  String get vehicleArchiveError => 'Fahrzeug konnte nicht entfernt werden.';

  @override
  String get vehicleLoadError => 'Fahrzeuge konnten nicht geladen werden.';

  @override
  String get vehicleEmptyState => 'Keine Fahrzeuge in dieser Gruppe vorhanden.';

  @override
  String get vehicleArchiveConfirmationTitle => 'Fahrzeug entfernen?';

  @override
  String vehicleArchiveConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other': ' Bei Problemen bitte das Webformular unter $contact ausfüllen.',
    });
    return 'Diese Aktion ist nicht eigenständig rückgängig zu machen.$_temp0';
  }

  @override
  String get vehicleSetDueDateButton => 'Datum festlegen';

  @override
  String get vehicleClearDueDateButton => 'Entfernen';

  @override
  String get vehicleNoDueDateSet => 'Nicht gesetzt';

  @override
  String get vehicleFahrzeugkennungRequired =>
      'Fahrzeugkennung ist erforderlich.';

  @override
  String get vehicleKennzeichenRequired => 'Kennzeichen ist erforderlich.';

  @override
  String get vehicleMarkUnavailableTooltip =>
      'Fahrzeug als nicht verfügbar markieren';

  @override
  String get vehicleMarkAvailableTooltip => 'Fahrzeug wieder verfügbar machen';

  @override
  String get vehicleUnavailableReasonDialogTitle =>
      'Fahrzeug als nicht verfügbar markieren';

  @override
  String get vehicleUnavailableReasonDialogContent =>
      'Bitte gib einen Grund an, z.B. \"Werkstatt\".';

  @override
  String get vehicleUnavailableReasonHint => 'Grund';

  @override
  String get vehicleUnavailableReasonRequired => 'Ein Grund ist erforderlich.';

  @override
  String get vehicleMarkAvailableConfirmationTitle =>
      'Fahrzeug wieder verfügbar machen?';

  @override
  String get vehicleMarkAvailableConfirmationContent =>
      'Das Fahrzeug wird wieder als verfügbar markiert.';

  @override
  String get vehicleMarkUnavailableError =>
      'Fahrzeug konnte nicht als nicht verfügbar markiert werden.';

  @override
  String get vehicleMarkAvailableError =>
      'Fahrzeug konnte nicht wieder verfügbar gemacht werden.';

  @override
  String get vehicleStatusAvailable => 'Verfügbar';

  @override
  String get vehicleStatusUnavailable => 'Nicht verfügbar';

  @override
  String get vehicleSharedWithSubgroupsLabel => 'Für Untergruppen freigeben';

  @override
  String get vehicleSharedWithSubgroupsHint =>
      'Das Fahrzeug ist dann auch in allen Untergruppen sichtbar und im Fahrtenbuch nutzbar.';

  @override
  String get vehicleInheritedBadge => 'Geerbt';

  @override
  String get vehicleInheritedTooltip => 'Fahrzeug einer übergeordneten Gruppe';

  @override
  String get vehicleUnavailableSinceLabel => 'Nicht verfügbar seit';

  @override
  String get vehicleUnavailableReasonLabel => 'Grund';

  @override
  String get vehicleTripFieldLabel => 'Fahrtenbuch-Eintrag';

  @override
  String get protocolTemplateFieldVehicleTripInfo =>
      'Dieses Feld erfasst eine Fahrt mit einem Fahrzeug der Gruppe: Fahrzeug, Kilometerstand, Nutzungszeitraum, Zweck sowie Fahrer/Beifahrer. ACHTUNG: Dieses Feld ist immer ein Pflichtfeld.';

  @override
  String get vehicleTripVehicleLabel => 'Fahrzeug';

  @override
  String get vehicleTripSelectVehicleButton => 'Fahrzeug auswählen';

  @override
  String get vehicleTripChangeVehicleButton => 'Fahrzeug ändern';

  @override
  String get vehicleTripNoVehicleSelected => 'Kein Fahrzeug ausgewählt';

  @override
  String get vehicleTripNoVehiclesAvailable =>
      'Keine Fahrzeuge in dieser Gruppe vorhanden.';

  @override
  String get vehicleTripOdometerRefreshError =>
      'Aktueller Kilometerstand konnte nicht geladen werden, es wird der zuletzt bekannte Stand verwendet.';

  @override
  String get vehicleTripOdometerMayBeStaleWarning =>
      'Offline übernommen - evtl. veraltet, bitte Kilometerstand prüfen.';

  @override
  String get vehicleTripSelectVehicleDialogTitle => 'Fahrzeug auswählen';

  @override
  String get vehicleTripStartLabel => 'Kilometerstand Start';

  @override
  String get vehicleTripEndLabel => 'Kilometerstand Ende';

  @override
  String get vehicleTripUsageStartLabel => 'Nutzung von';

  @override
  String get vehicleTripUsageEndLabel => 'Nutzung bis';

  @override
  String get vehicleTripUsagePeriodInvalid =>
      'Nutzungsende muss nach Nutzungsbeginn liegen.';

  @override
  String get vehicleTripPurposeLabel => 'Zweck der Fahrt';

  @override
  String get vehicleTripPresetPurposes => 'Zwecke vorgeben';

  @override
  String get vehicleTripPresetPurposesInfo =>
      'Beim Ausfüllen kann nur einer dieser Zwecke gewählt werden, kein Freitext.';

  @override
  String vehicleTripPurposeNoLongerAvailable(String purpose) {
    return 'Der bisherige Zweck „$purpose“ ist nicht mehr vorgesehen. Bitte einen Zweck auswählen.';
  }

  @override
  String get protocolTemplateFieldsOptionEmptyError =>
      'Option darf nicht leer sein';

  @override
  String get protocolTemplateFieldsOptionDuplicateError =>
      'Diese Option gibt es schon';

  @override
  String get vehicleTripDriverLabel => 'Fahrer';

  @override
  String get vehicleTripCoDriverLabel => 'Beifahrer (optional)';

  @override
  String get vehicleTripSelectDriverButton => 'Fahrer auswählen';

  @override
  String get vehicleTripSelectCoDriverButton => 'Beifahrer hinzufügen';

  @override
  String get vehicleTripSelectDriverDialogTitle => 'Fahrer auswählen';

  @override
  String get vehicleTripSelectCoDriverDialogTitle => 'Beifahrer auswählen';

  @override
  String get vehicleTripPersonPickerInfo =>
      'Wähle ein Mitglied der Gruppe aus oder trage unten stattdessen einen Namen ein, z.B. für Personen ohne Account.';

  @override
  String get vehicleTripPersonPickerFreeTextLabel => 'Name manuell eingeben';

  @override
  String get vehicleTripUseFreeTextNameButton => 'Übernehmen';

  @override
  String get vehicleTripNotSpecified => 'Nicht angegeben';

  @override
  String get deprecatedFieldBadge => 'Veraltet';

  @override
  String get deprecatedOdometerTooltip =>
      'Dieses Feld ist veraltet. Bitte stattdessen das Fahrtenbuch-Feld verwenden.';

  @override
  String get newFieldBadge => 'Neu';

  @override
  String get vehicleTripCsvExportTab => 'Fahrtenbuch-Export';

  @override
  String get vehicleTripCsvExportInfo =>
      'Fahrtenbuch als CSV exportieren – Gruppe und Zeitraum wählen.';

  @override
  String get vehicleTripSelectGroupInfo =>
      'Zum Konfigurieren des Exports bitte eine Gruppe auswählen.';

  @override
  String get vehicleTripCsvExportDialogInfo =>
      'Der Export enthält ein ZIP-Archiv mit einem Ordner pro Gruppe. Darin liegt je Fahrzeug eine CSV-Datei mit aktuellem Kilometerstand, gefahrenen Kilometern im Zeitraum, Anzahl der Fahrten und dem Durchschnitt pro Monat, gefolgt von einer Zeile je Fahrt (Zeitraum, Fahrer, Beifahrer, Zweck, km Start/Ende, gefahrene km). Fahrzeuge ohne Fahrten im Zeitraum erhalten trotzdem eine CSV-Datei, die anzeigt, dass keine Aktivität vorlag.';

  @override
  String get selectGroupButton => 'Gruppe wählen';

  @override
  String get newVehicleTripCsvExportTooltip =>
      'Neu: Fahrtenbuch als CSV exportieren.';

  @override
  String get helperHoursCsvExportTab => 'Helferstunden';

  @override
  String get helperHoursCsvExportInfo =>
      'Addiert die Stunden aus einem Helferstunden-Feld über alle Protokolle.';

  @override
  String get newHelperHoursCsvExportTooltip => 'Neu: Helferstunden als CSV.';

  @override
  String get helperHoursInfo =>
      'Für jeden Helfer-Eintrag (von – bis) des Helferstunden-Feldes wird die Dauer über alle Protokolle addiert. Der CSV-Export enthält je ausfüllender Gruppe eine Datei mit den Helferstunden gesamt, der Anzahl verschiedener Helfer, den Stunden je Helfer und einer Liste aller Einträge. Unvollständige Einträge werden nicht mitgezählt und dort gekennzeichnet.';

  @override
  String get helperHoursNoField =>
      'Diese Vorlage enthält kein Helferstunden-Feld.';

  @override
  String get helperHoursFieldLabel => 'Ausgewertetes Feld';

  @override
  String get fieldSumCsvExportTab => 'Summenstatistik';

  @override
  String get fieldSumCsvExportInfo =>
      'Addiert Zahlen aus einem Textfeld über alle Protokolle.';

  @override
  String get fieldSumFieldHint =>
      'Funktioniert nur für Textfelder, in die Zahlen eingetragen werden. Werte, die keine Zahl sind, werden nicht mitgezählt und in der CSV gekennzeichnet.';

  @override
  String get newFieldSumCsvExportTooltip =>
      'Neu: Zahlen aus Textfeldern als CSV aufsummieren.';

  @override
  String get fieldSumInfo =>
      'Addiert pro Protokoll die Zahl, die in das gewählte Textfeld eingetragen wurde – zum Beispiel Helferstunden. Der CSV-Export enthält je ausfüllender Gruppe eine Datei mit Summe, Minimum, Maximum, Durchschnitt und Median sowie einer Liste aller Protokolle. Werte, die keine Zahl sind, werden nicht mitgezählt und dort gekennzeichnet.';

  @override
  String get statsBasicSubtitle =>
      'Wie viele Protokolle einer Vorlage im Zeitraum ausgefüllt wurden.';

  @override
  String get statsBasicInfo =>
      'Zählt die Protokolle der gewählten Vorlage im Zeitraum und zeigt Summe, Durchschnitt, den stärksten Wochentag sowie die Verteilung über die Woche.';

  @override
  String get statsFieldAnalysisSubtitle =>
      'Welche Werte in einem Feld wie oft eingetragen wurden.';

  @override
  String get statsFieldAnalysisInfo =>
      'Wertet ein Feld der gewählten Vorlage aus: wie oft welcher Wert eingetragen wurde und wie sich die Protokolle über die Monate verteilen. Zur Auswahl stehen auch Felder aus früheren Versionen der Vorlage.';

  @override
  String get statsComparisonSubtitle =>
      'Stellt zwei Zeiträume einer Vorlage gegenüber.';

  @override
  String get statsComparisonInfo =>
      'Wähle zwei Zeiträume, um Anzahl und Verteilung der Protokolle der gewählten Vorlage direkt miteinander zu vergleichen.';

  @override
  String get statsFieldValuesSubtitle =>
      'Findet Protokolle, in denen ein Feld einen bestimmten Wert hat.';

  @override
  String get statsFieldValuesInfo =>
      'Wähle ein Feld und einen Wert, um alle Protokolle der gewählten Vorlage zu finden, in denen dieser Wert eingetragen wurde. Der Zeitraum ist optional.';

  @override
  String get statsFieldCardTitle => 'Feld';

  @override
  String get statisticsCsvGermanOnly =>
      'Der CSV-Export ist vorerst nur auf Deutsch verfügbar.';

  @override
  String get statisticsCsvComingSoonChip => 'CSV folgt';

  @override
  String get durationCsvExportTab => 'Zeitspannenstatistik';

  @override
  String get durationCsvExportInfo =>
      'Berechnet die Dauer zwischen zwei Zeitpunkten aus den Protokollfeldern, z. B. von Status 3 bis Status 4.';

  @override
  String get durationInfo =>
      'Wähle für Beginn und Ende jeweils, aus welchem Feld die Uhrzeit und aus welchem Feld das Datum kommt. Der CSV-Export enthält je ausfüllender Gruppe eine Datei mit Summe, Minimum, Maximum, Durchschnitt und Median sowie einer Liste aller Protokolle. Protokolle mit fehlenden Werten werden nicht mitgezählt und dort gekennzeichnet.';

  @override
  String get durationMidnightInfo =>
      'Nehmen Beginn und Ende ihr Datum aus demselben Feld und liegt die Uhrzeit des Endes vor der des Beginns, liegt das Ende am Folgetag (Einsatz über Mitternacht) – zum Beispiel Beginn um 23:55 und Ende um 02:10 ergibt 2:15 h. Bei verschiedenen Datumsfeldern gelten die Werte wie eingetragen; liegt das Ende dann vor dem Beginn, wird das Protokoll nicht mitgezählt.';

  @override
  String get durationDifferentDateFieldsHint =>
      'Beginn und Ende nehmen ihr Datum aus verschiedenen Feldern. Liegt das Ende dann vor dem Beginn – zum Beispiel Alarm um 23:50 und Status 4 um 00:10, aber mit dem Datum vom Vortag –, wird das Protokoll nicht mitgezählt. Wähle für Beginn und Ende dasselbe Datumsfeld, damit Einsätze über Mitternacht automatisch richtig berechnet werden.';

  @override
  String get newDurationCsvExportTooltip =>
      'Neu: Dauer zwischen zwei Zeitpunkten als CSV auswerten.';

  @override
  String get durationBeginTitle => 'Beginn';

  @override
  String get durationEndTitle => 'Ende';

  @override
  String get durationTimeFromLabel => 'Uhrzeit aus';

  @override
  String get durationStatusLabel => 'Status';

  @override
  String get durationDateFromLabel => 'Datum aus';

  @override
  String get durationSelectFieldHint => 'Feld wählen';

  @override
  String get durationSelectStatusHint => 'Status wählen';

  @override
  String durationDateOfStatusTimes(String field) {
    return '$field (Datum)';
  }

  @override
  String durationDateOfAlarm(String field) {
    return '$field (Datum der Alarmzeit)';
  }

  @override
  String get durationNoTimeFields =>
      'Diese Vorlage enthält keine Felder, aus denen eine Uhrzeit gelesen werden kann.';

  @override
  String get fieldAnalysisNoFields =>
      'Diese Vorlage enthält keine auswertbaren Felder.';

  @override
  String get fieldSumNoFields => 'Diese Vorlage enthält keine Textfelder.';

  @override
  String get valueSearchNoFields =>
      'Diese Vorlage enthält keine durchsuchbaren Felder.';

  @override
  String get multipleHelperHoursFieldLabel => 'Helferstunden';

  @override
  String get protocolTemplateFieldMultipleHelperHoursInfo =>
      'Hier können Helferstunden erfasst werden: für jeden Helfer Name (optional aus dem System ausgewählt) sowie Beginn und Ende des Einsatzes. Die Struktur ist fest vorgegeben und kann nicht angepasst werden.';

  @override
  String get helperHoursHelperNameLabel => 'Helfer';

  @override
  String get helperHoursSelectPersonButton => 'Helfer auswählen';

  @override
  String get helperHoursSelectPersonDialogTitle => 'Helfer auswählen';

  @override
  String get helperHoursStartLabel => 'Beginn';

  @override
  String get helperHoursEndLabel => 'Ende';

  @override
  String get helperHoursEntryDialogTitle => 'Helferstunden-Eintrag';

  @override
  String get helperHoursIncompleteEntryError =>
      'Bitte Helfer, Beginn und Ende vollständig ausfüllen.';

  @override
  String get statusTimesFieldLabel => 'Statuszeiten';

  @override
  String get protocolTemplateFieldStatusTimesInfo =>
      'Dieses Feld erfasst die Statuszeiten des Einsatzes. Die folgenden 5 Zeiten sind immer enthalten und können nicht deaktiviert werden:';

  @override
  String get statusTimesOptionAlarmzeit => 'Alarmzeit';

  @override
  String get statusTimesOptionDatum => 'Datum';

  @override
  String get statusTimesLabelStatus3 => 'Übernahme';

  @override
  String get statusTimesLabelStatus4 => 'Einsatzort';

  @override
  String get statusTimesLabelStatus7 => 'Transport';

  @override
  String get statusTimesLabelStatus8 => 'Zielort';

  @override
  String get statusTimesLabelEinsatzende => 'Einsatzende';

  @override
  String get statusTimesReducedMandatoryNotice =>
      'Übernahme, Einsatzort, Transport, Zielort und Einsatzende sind optional';

  @override
  String get statusTimesOverlapWarning =>
      'Diese Uhrzeit stimmt mit einer anderen Statuszeit überein - bitte prüfen.';

  @override
  String get statusTimesClearEntryTooltip => 'Eintrag leeren';

  @override
  String get statusTimesManualEntryTooltip => 'Manuell eingeben';

  @override
  String get statusTimesConfirmEntryTooltip => 'Bestätigen';

  @override
  String get statusTimesExtraStaysMandatoryNotice =>
      'Achtung: Werden Alarmzeit und/oder Datum aktiviert, bleiben diese auch bei deaktivierter Pflicht (z. B. bei einem Einsatzabbruch) weiterhin Pflichtfelder.';

  @override
  String get helperHoursEndBeforeStartError => 'Ende muss nach Beginn liegen.';

  @override
  String get templateSettingsAllowSharingLabel => 'Teilen erlauben';

  @override
  String get templateSettingsAllowSharingInfo =>
      'Genehmigte Protokolle dieser Vorlage dürfen über einen zeitlich begrenzten Link mit Zugangscode an Dritte, z. B. Krankenhäuser, weitergegeben werden.';

  @override
  String get shareProtocol => 'Protokoll teilen';

  @override
  String shareIntro(int minutes, int downloads) {
    return 'Erzeugt eine Kennung und einen Zugangscode. Damit kann das Protokoll $minutes Minuten lang und höchstens $downloads-mal als PDF heruntergeladen werden.';
  }

  @override
  String get shareCreate => 'Freigabe erstellen';

  @override
  String get shareCreateAnother => 'Weitere Freigabe erstellen';

  @override
  String get shareIdentifierLabel => 'Kennung';

  @override
  String get shareCodeLabel => 'Zugangscode';

  @override
  String get shareLinkLabel => 'Abruf-Adresse';

  @override
  String get shareCopy => 'Kopieren';

  @override
  String get shareCopied => 'Kopiert';

  @override
  String get shareCodeSeparateHint =>
      'Geben Sie den Zugangscode getrennt von der Adresse weiter, z. B. telefonisch.';

  @override
  String get shareCodeUnavailable =>
      'Der Zugangscode wird nur auf dem Gerät angezeigt, auf dem die Freigabe erstellt wurde. Widerrufen Sie diese Freigabe und erstellen Sie bei Bedarf eine neue.';

  @override
  String get shareShowQr => 'QR-Code anzeigen';

  @override
  String get shareHideQr => 'QR-Code ausblenden';

  @override
  String get shareQrHint =>
      'Der QR-Code enthält nur die Adresse. Der Zugangscode wird weiterhin benötigt.';

  @override
  String shareExpiresIn(String time) {
    return 'Läuft ab in $time';
  }

  @override
  String shareRemainingDownloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Abrufe',
      one: 'Noch 1 Abruf',
      zero: 'Keine Abrufe mehr',
    );
    return '$_temp0';
  }

  @override
  String get shareRevoke => 'Widerrufen';

  @override
  String get shareRevoked => 'Freigabe widerrufen';

  @override
  String get shareClose => 'Schließen';

  @override
  String get shareErrorDisabled =>
      'Teilen ist auf diesem System nicht aktiviert.';

  @override
  String get shareErrorNotAllowed =>
      'Für die Vorlage dieses Protokolls ist das Teilen nicht erlaubt.';

  @override
  String get shareErrorNotApproved =>
      'Nur genehmigte Protokolle können geteilt werden.';

  @override
  String get shareErrorTooMany =>
      'Es gibt bereits zu viele aktive Freigaben für dieses Protokoll. Widerrufen Sie eine, um eine neue zu erstellen.';

  @override
  String get shareErrorPdfUnavailable =>
      'Die signierte PDF dieses Protokolls ist nicht verfügbar.';

  @override
  String get shareErrorForbidden => 'Sie dürfen dieses Protokoll nicht teilen.';

  @override
  String get shareErrorNetwork =>
      'Keine Verbindung zum Server. Bitte später erneut versuchen.';

  @override
  String get shareErrorUnknown => 'Die Freigabe konnte nicht erstellt werden.';

  @override
  String get glasgowComaScaleFieldLabel => 'Glasgow Coma Scale (GCS)';

  @override
  String get protocolTemplateFieldGlasgowComaScaleInfo =>
      'Dieses Feld erfasst einen Verlauf von GCS-Beurteilungen zu verschiedenen Zeitpunkten. Jede Beurteilung besteht aus Augen, Verbal und Motorik, die Summe wird automatisch berechnet. Im PDF erscheint der Verlauf als Diagramm und Tabelle. Die Struktur ist fest vorgegeben und kann nicht angepasst werden.';

  @override
  String get gcsAddAssessment => 'Beurteilung hinzufügen';

  @override
  String get gcsAssessmentDialogTitle => 'GCS-Beurteilung';

  @override
  String get gcsNoAssessments => 'Noch keine Beurteilungen vorhanden';

  @override
  String get gcsTimestamp => 'Zeitpunkt';

  @override
  String get gcsSum => 'Summe';

  @override
  String get gcsShowPediatric => 'PGCS anzeigen';

  @override
  String get gcsShowPediatricHint =>
      'Pediatric Glasgow Coma Scale für Kinder bis 3 Jahre. Ändert nur die Beschreibungstexte, Punktwerte und Summe bleiben gleich.';

  @override
  String get gcsEyeTitle => 'Öffnen der Augen';

  @override
  String get gcsEyeTitlePediatric => 'Augen öffnen';

  @override
  String get gcsVerbalTitle => 'Beste verbale Antwort';

  @override
  String get gcsMotorTitle => 'Beste motorische Antwort';

  @override
  String get gcsInvalidEntry =>
      'Unvollständige oder ungültige Beurteilung – bitte bearbeiten oder löschen.';

  @override
  String get gcsEye4 => 'Spontan';

  @override
  String get gcsEye3 => 'Bei Ansprache';

  @override
  String get gcsEye2 => 'Bei Schmerzreiz';

  @override
  String get gcsEye1 => 'Kein Öffnen der Augen';

  @override
  String get gcsEyeC =>
      'nicht beurteilbar (Augen geschlossen, z.B. durch Schwellung oder Verband)';

  @override
  String get gcsVerbal5 => 'konversationsfähig, orientiert';

  @override
  String get gcsVerbal4 => 'konversationsfähig, desorientiert';

  @override
  String get gcsVerbal3 => 'Einzelworte („Wortsalat“)';

  @override
  String get gcsVerbal2 => 'sinnlose Laute';

  @override
  String get gcsVerbal1 => 'keine verbale Antwort';

  @override
  String get gcsVerbalT => 'nicht beurteilbar (intubiert oder tracheotomiert)';

  @override
  String get gcsMotor6 => 'Bei Aufforderung';

  @override
  String get gcsMotor5 => 'gezielte Bewegung bei Schmerzreiz';

  @override
  String get gcsMotor4 => 'ungezielte Bewegung auf Schmerzreiz';

  @override
  String get gcsMotor3 => 'Beugesynergismen';

  @override
  String get gcsMotor2 => 'Strecksynergismen';

  @override
  String get gcsMotor1 => 'keine motorische Reaktion';

  @override
  String get gcsPedEye3 => 'Auf laute Ansprache';

  @override
  String get gcsPedEye1 => 'Augen werden nicht geöffnet';

  @override
  String get gcsPedVerbal5 => 'konversationsfähig, koordiniertes Gespräch';

  @override
  String get gcsPedVerbal4 => 'Brabbeln, Plappern';

  @override
  String get gcsPedVerbal3 => 'Schreien, aber tröstbar';

  @override
  String get gcsPedVerbal2 => 'Schreien, nicht zu trösten';

  @override
  String get gcsPedVerbal1 => 'keine verbale Reaktion';

  @override
  String get gcsPedMotor6 => 'Spontane Bewegung';

  @override
  String get gcsIncompleteEntryError =>
      'Bitte Augen, Verbal und Motorik vollständig auswählen.';

  @override
  String get ventilationFieldLabel => 'Beatmung';

  @override
  String get protocolTemplateFieldVentilationInfo =>
      'Dieses Feld erfasst den Verlauf der Einstellungen am Beatmungsgerät. Legen Sie die Modi so an, wie sie auf Ihren Geräten heißen, und wählen Sie pro Modus die Parameter, die erfasst werden. Einheiten und Grenzen sind fest vorgegeben. Im PDF erscheint der Verlauf als Tabelle.';

  @override
  String get ventilationPinspHint =>
      'Pinsp absolut und ΔPinsp über PEEP schließen sich pro Modus aus – je nachdem, wie das Gerät den Inspirationsdruck einstellt.';

  @override
  String get ventilationGroupTiming => 'Frequenz & Zeiten';

  @override
  String get ventilationGroupVolume => 'Volumen & Flow';

  @override
  String get ventilationGroupPressure => 'Drücke';

  @override
  String get ventilationGroupOxygen => 'Sauerstoff';

  @override
  String get ventilationGroupHfo => 'Hochfrequenz (HFO)';

  @override
  String get ventilationModeName => 'Modusname (wie am Gerät)';

  @override
  String get ventilationAddMode => 'Modus hinzufügen';

  @override
  String get ventilationApplyDevicePreset => 'Modi von Gerät übernehmen';

  @override
  String get ventilationDevicePresetTitle => 'Gerätevorlage wählen';

  @override
  String get ventilationDevicePresetInfo =>
      'Die Modi werden ergänzt und können danach frei angepasst werden. Bereits vorhandene Modusnamen werden übersprungen.';

  @override
  String get ventilationDeleteModeTitle => 'Modus entfernen?';

  @override
  String get ventilationDeleteModeContent =>
      'Der Modus und seine Parameterauswahl werden aus dem Template entfernt.';

  @override
  String get ventilationNoModesError =>
      'Mindestens ein Modus ist erforderlich.';

  @override
  String get ventilationModeEmptyNameError =>
      'Bitte einen Modusnamen eingeben.';

  @override
  String get ventilationModeDuplicateNameError =>
      'Dieser Modusname ist bereits vergeben.';

  @override
  String get ventilationModeNoParametersError =>
      'Bitte mindestens einen Parameter auswählen.';

  @override
  String get ventilationModeInvalidParametersError =>
      'Ungültige Parameterauswahl, bitte prüfen.';

  @override
  String get ventilationAddSetting => 'Einstellung hinzufügen';

  @override
  String get ventilationSettingDialogTitle => 'Beatmungseinstellung';

  @override
  String get ventilationNoSettings => 'Noch keine Einstellungen vorhanden';

  @override
  String get ventilationTimestamp => 'Zeitpunkt';

  @override
  String get ventilationMode => 'Modus';

  @override
  String get ventilationSelectModeHint => 'Bitte zuerst den Modus wählen.';

  @override
  String get ventilationUseLastSetting => 'Letzte Einstellung übernehmen';

  @override
  String get ventilationApply => 'Übernehmen';

  @override
  String get ventilationInvalidEntry =>
      'Ungültiger Eintrag (z.B. Modus nicht mehr im Template) – bitte bearbeiten oder löschen.';

  @override
  String get ventilationModeRequiredError => 'Bitte einen Modus wählen.';

  @override
  String get ventilationInvalidValuesError =>
      'Bitte die markierten Werte korrigieren.';

  @override
  String get ventilationIeFormatHint => 'Format a:b, z.B. 1:2 oder 1:1,5';

  @override
  String ventilationModeMissingFromTemplate(String mode) {
    return 'Der bisherige Modus „$mode“ ist im Template nicht mehr vorhanden. Bitte einen Modus wählen.';
  }

  @override
  String get ventilationVtConfirmTitle => 'Vt unter 1 ml';

  @override
  String ventilationVtConfirmContent(String value) {
    return 'Ist $value wirklich in ml? Manche Geräte zeigen Vt in Litern an (dann z.B. 450 statt 0,45 eintragen). Bei Frühgeborenen sind Werte unter 1 ml möglich.';
  }

  @override
  String get ventilationVtConfirmKeep => 'Ja, Wert in ml';

  @override
  String get ventilationVtConfirmCorrect => 'Korrigieren';

  @override
  String get ventParamAf => 'AF';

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
  String get ventParamPinsp => 'Pinsp absolut (P high, IPAP)';

  @override
  String get ventParamDeltaPinsp => 'ΔPinsp über PEEP (ΔPcontrol)';

  @override
  String get ventParamDeltaPsupp => 'ΔPsupp über PEEP (ASB, PS)';

  @override
  String get ventParamPmax => 'Pmax (Plimit, Paw high)';

  @override
  String get ventParamFlow => 'Flow';

  @override
  String get ventParamFhf => 'fHF (HFO-Frequenz)';

  @override
  String get ventParamAmplitude => 'Amplitude (HFO)';

  @override
  String get ventParamMap => 'MAP (Mitteldruck)';

  @override
  String get vascularAccessFieldLabel => 'Gefäßzugänge';

  @override
  String get protocolTemplateFieldVascularAccessInfo =>
      'Dieses Feld erfasst alle liegenden Gefäßzugänge, ein Eintrag pro Zugang. Zugangsarten, Lagen und Grenzwerte kommen aus einem festen Katalog. Im PDF erscheinen die Zugänge als Tabelle.';

  @override
  String get vascularAccessAllowedTypesTitle => 'Angebotene Zugangsarten';

  @override
  String get vascularAccessAllowedTypesHint =>
      'Ohne Auswahl werden alle Zugangsarten angeboten.';

  @override
  String get vascularAccessCatalogMissing =>
      'Der Katalog der Gefäßzugänge ist auf diesem Gerät noch nicht geladen. Er wird automatisch geladen, sobald die Protokollübersicht einmal online geöffnet wurde.';

  @override
  String get vascularAccessAdd => 'Zugang hinzufügen';

  @override
  String get vascularAccessDialogTitle => 'Gefäßzugang';

  @override
  String get vascularAccessNone => 'Noch keine Zugänge dokumentiert';

  @override
  String get vascularAccessInvalidEntry =>
      'Ungültiger Eintrag – bitte bearbeiten oder löschen.';

  @override
  String get vascularAccessUnknownType => 'Unbekannte Zugangsart';

  @override
  String get vascularAccessUnknownLocation => 'Unbekannte Lage';

  @override
  String get vascularAccessSide => 'Seite';

  @override
  String get vascularAccessFunctioningLumens => 'davon funktionsfähig';

  @override
  String get vascularAccessNow => 'Jetzt';

  @override
  String get vascularAccessPlacedNotSet => 'nicht angegeben';

  @override
  String get vascularAccessApply => 'Übernehmen';

  @override
  String get vascularAccessTypeLocationRequired =>
      'Bitte Zugangsart und Lage wählen.';

  @override
  String get vascularAccessInvalidValues =>
      'Bitte die markierten Werte korrigieren.';

  @override
  String get vascularAccessFunctioningTooHigh =>
      'Darf nicht größer als die Lumenanzahl sein.';

  @override
  String get vascularAccessSelectTypeHint =>
      'Bitte zuerst die Zugangsart wählen.';

  @override
  String get vascularAccessChange => 'Ändern';

  @override
  String get vascularAccessAllowAllTypes => 'Alle Zugangsarten erlauben';

  @override
  String get vascularAccessGroupVenous => 'Venös';

  @override
  String get vascularAccessGroupArterial => 'Arteriell';

  @override
  String get vascularAccessGroupOther => 'Sonstige';

  @override
  String get vascularAccessTypePvc => 'Periphervenöser Zugang (PVK)';

  @override
  String get vascularAccessTypeMidline => 'Midline-Katheter';

  @override
  String get vascularAccessTypeIo => 'Intraossärer Zugang';

  @override
  String get vascularAccessTypeArterial => 'Arterieller Zugang';

  @override
  String get vascularAccessTypeCvc => 'Zentralvenöser Katheter (ZVK)';

  @override
  String get vascularAccessTypePicc => 'PICC';

  @override
  String get vascularAccessTypeDialysis => 'Shaldon-/Dialysekatheter';

  @override
  String get vascularAccessTypePort => 'Port';

  @override
  String get vascularAccessTypeVenousSheath =>
      'Schleuse venös / Rapid-Infusion-Katheter';

  @override
  String get vascularAccessTypeArterialSheath => 'Schleuse arteriell';

  @override
  String get vascularAccessTypeUvc => 'Nabelvenenkatheter (UVC)';

  @override
  String get vascularAccessTypeUac => 'Nabelarterienkatheter (UAC)';

  @override
  String get vascularAccessLocationDorsalHand => 'Handrücken';

  @override
  String get vascularAccessLocationForearm => 'Unterarm';

  @override
  String get vascularAccessLocationAntecubital => 'Ellenbeuge';

  @override
  String get vascularAccessLocationUpperArm => 'Oberarm';

  @override
  String get vascularAccessLocationDorsalFoot => 'Fußrücken';

  @override
  String get vascularAccessLocationGreatSaphenousVein => 'V. saphena magna';

  @override
  String get vascularAccessLocationExternalJugularVein =>
      'V. jugularis externa';

  @override
  String get vascularAccessLocationScalpVein => 'Kopfvene';

  @override
  String get vascularAccessLocationBasilicVein => 'V. basilica';

  @override
  String get vascularAccessLocationCephalicVein => 'V. cephalica';

  @override
  String get vascularAccessLocationBrachialVein => 'V. brachialis';

  @override
  String get vascularAccessLocationAxillaryVein => 'V. axillaris';

  @override
  String get vascularAccessLocationPoplitealVein => 'V. poplitea';

  @override
  String get vascularAccessLocationInternalJugularVein =>
      'V. jugularis interna';

  @override
  String get vascularAccessLocationSubclavianVein => 'V. subclavia';

  @override
  String get vascularAccessLocationFemoralVein => 'V. femoralis';

  @override
  String get vascularAccessLocationBrachiocephalicVein => 'V. brachiocephalica';

  @override
  String get vascularAccessLocationProximalTibia => 'Proximale Tibia';

  @override
  String get vascularAccessLocationDistalTibia => 'Distale Tibia';

  @override
  String get vascularAccessLocationProximalHumerus => 'Proximaler Humerus';

  @override
  String get vascularAccessLocationDistalFemur => 'Distaler Femur';

  @override
  String get vascularAccessLocationIliacCrest => 'Beckenkamm';

  @override
  String get vascularAccessLocationSternum => 'Sternum';

  @override
  String get vascularAccessLocationRadialArtery => 'A. radialis';

  @override
  String get vascularAccessLocationUlnarArtery => 'A. ulnaris';

  @override
  String get vascularAccessLocationBrachialArtery => 'A. brachialis';

  @override
  String get vascularAccessLocationAxillaryArtery => 'A. axillaris';

  @override
  String get vascularAccessLocationFemoralArtery => 'A. femoralis';

  @override
  String get vascularAccessLocationDorsalisPedisArtery => 'A. dorsalis pedis';

  @override
  String get vascularAccessLocationPosteriorTibialArtery =>
      'A. tibialis posterior';

  @override
  String get vascularAccessLocationSuperficialTemporalArtery =>
      'A. temporalis superficialis';

  @override
  String get vascularAccessLocationChestWall => 'Thoraxwand';

  @override
  String get vascularAccessLocationUmbilicus => 'Nabel';

  @override
  String get vascularAccessSideLeft => 'links';

  @override
  String get vascularAccessSideRight => 'rechts';

  @override
  String get vascularAccessColumnType => 'Zugang';

  @override
  String get vascularAccessColumnLocation => 'Lage';

  @override
  String get vascularAccessColumnSize => 'Größe';

  @override
  String get vascularAccessColumnLumens => 'Lumen';

  @override
  String get vascularAccessColumnDepth => 'Einführtiefe';

  @override
  String get vascularAccessColumnPlaced => 'Anlage';

  @override
  String get vascularAccessColumnNotes => 'Hinweise';

  @override
  String get vascularAccessFunctioning => 'funktionsfähig';

  @override
  String get vascularAccessNoteCatecholamines => 'Katecholamine';

  @override
  String get vascularAccessNoteIbp => 'Invasive Blutdruckmessung';

  @override
  String get vascularAccessNotePortNeedle => 'Portnadel liegt';

  @override
  String get vascularAccessNotePositionVerified => 'Lage kontrolliert';

  @override
  String get vascularAccessNoteLimitedAsepsis => 'Eingeschränkte Asepsis';

  @override
  String get vascularAccessNoteMalfunction => 'Funktioniert nicht';

  @override
  String get vascularAccessNoteRemoved => 'Entfernt/disloziert';

  @override
  String get vascularAccessHintAdultsOnly => 'Nur bei Erwachsenen';

  @override
  String get bloodGasFieldLabel => 'Blutgasanalyse (BGA)';

  @override
  String get protocolTemplateFieldBloodGasInfo =>
      'Dieses Feld erfasst Blutgasanalysen, ein Eintrag pro Abnahme. Parameter, Einheiten und Grenzwerte kommen aus einem festen Katalog. Im PDF erscheinen die Abnahmen als Tabelle.';

  @override
  String get bloodGasParametersTitle => 'Angebotene Parameter';

  @override
  String get bloodGasParametersHint =>
      'Ohne Auswahl werden alle Parameter angeboten.';

  @override
  String get bloodGasAllowAllParameters => 'Alle Parameter anbieten';

  @override
  String get bloodGasChange => 'Ändern';

  @override
  String get bloodGasClearSelection => 'Auswahl aufheben';

  @override
  String get bloodGasUnitPreselection => 'Vorauswahl Einheit';

  @override
  String get bloodGasUnitDefault => 'Standard';

  @override
  String get bloodGasUnitTooltip =>
      'Einheit wählen (der Wert wird nicht umgerechnet)';

  @override
  String get bloodGasUnknownParametersTitle => 'Unbekannte Parameter';

  @override
  String get bloodGasCatalogMissing =>
      'Der BGA-Katalog ist auf diesem Gerät noch nicht geladen. Er wird automatisch geladen, sobald die Protokollübersicht einmal online geöffnet wurde.';

  @override
  String get bloodGasAdd => 'Abnahme hinzufügen';

  @override
  String get bloodGasDialogTitle => 'Blutgasanalyse';

  @override
  String get bloodGasNone => 'Noch keine Abnahmen dokumentiert';

  @override
  String get bloodGasInvalidEntry =>
      'Ungültiger Eintrag – bitte bearbeiten oder löschen.';

  @override
  String get bloodGasTemperatureCorrected => 'Werte temperaturkorrigiert';

  @override
  String get bloodGasTemperatureCorrectedHint =>
      'Nur mit Patiententemperatur möglich.';

  @override
  String get bloodGasMeasuredValueRequired =>
      'Mindestens ein Messwert erforderlich';

  @override
  String get bloodGasSampleTypeRequired => 'Bitte die Probenart wählen.';

  @override
  String get bloodGasInvalidValues => 'Bitte die markierten Werte korrigieren.';

  @override
  String get bloodGasComparatorTooltip =>
      'Wert außerhalb des Messbereichs: tippen für < oder >';

  @override
  String get bloodGasUnknownValuesHint =>
      'Im Katalog unbekannte Werte, sie bleiben unverändert erhalten:';

  @override
  String get bloodGasNow => 'Jetzt';

  @override
  String get bloodGasApply => 'Übernehmen';

  @override
  String get bloodGasParameterTemperature => 'Patiententemperatur';

  @override
  String get bloodGasParameterFio2 => 'FiO2';

  @override
  String get bloodGasParameterO2Flow => 'O2-Flow';

  @override
  String get bloodGasParameterPh => 'pH';

  @override
  String get bloodGasParameterPco2 => 'pCO2';

  @override
  String get bloodGasParameterPo2 => 'pO2';

  @override
  String get bloodGasParameterHco3 => 'HCO3- (aktuell)';

  @override
  String get bloodGasParameterHco3Std => 'HCO3- (Standard)';

  @override
  String get bloodGasParameterTco2 => 'TCO2';

  @override
  String get bloodGasParameterBeB => 'BE (Blut)';

  @override
  String get bloodGasParameterBeEcf => 'BE (ecf)';

  @override
  String get bloodGasParameterAnionGap => 'Anionenlücke';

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
  String get bloodGasParameterHct => 'Hkt';

  @override
  String get bloodGasParameterNa => 'Na+';

  @override
  String get bloodGasParameterK => 'K+';

  @override
  String get bloodGasParameterCl => 'Cl-';

  @override
  String get bloodGasParameterIca => 'Ca2+ (ionisiert)';

  @override
  String get bloodGasParameterGlucose => 'Glukose';

  @override
  String get bloodGasParameterLactate => 'Laktat';

  @override
  String get bloodGasParameterBilirubin => 'Bilirubin';

  @override
  String get bloodGasParameterCreatinine => 'Kreatinin';

  @override
  String get bloodGasParameterUrea => 'Harnstoff';

  @override
  String get bloodGasParameterBun => 'BUN (Harnstoff-N)';

  @override
  String get bloodGasGroupContext => 'Abnahmebedingungen';

  @override
  String get bloodGasGroupAcidBase => 'Säure-Basen';

  @override
  String get bloodGasGroupOximetry => 'Oxymetrie';

  @override
  String get bloodGasGroupElectrolytes => 'Elektrolyte';

  @override
  String get bloodGasGroupMetabolites => 'Stoffwechsel';

  @override
  String get bloodGasGroupRenal => 'Niere';

  @override
  String get bloodGasSampleArterial => 'Arteriell';

  @override
  String get bloodGasSampleVenous => 'Venös';

  @override
  String get bloodGasSampleCapillary => 'Kapillär';

  @override
  String get bloodGasSampleCentralVenous => 'Zentralvenös';

  @override
  String get bloodGasSampleMixedVenous => 'Gemischtvenös';

  @override
  String get bloodGasSampleUmbilicalArterial => 'Nabelschnur arteriell';

  @override
  String get bloodGasSampleUmbilicalVenous => 'Nabelschnur venös';

  @override
  String get bloodGasSampleEcmoPreOxygenator => 'ECMO vor Oxygenator';

  @override
  String get bloodGasSampleEcmoPostOxygenator => 'ECMO nach Oxygenator';

  @override
  String get bloodGasO2RoomAir => 'Raumluft';

  @override
  String get bloodGasO2NasalCannula => 'Nasenbrille';

  @override
  String get bloodGasO2Mask => 'Maske';

  @override
  String get bloodGasO2NonRebreather => 'Reservoirmaske';

  @override
  String get bloodGasO2HighFlow => 'High-Flow';

  @override
  String get bloodGasO2Niv => 'NIV/CPAP';

  @override
  String get bloodGasO2Invasive => 'Invasive Beatmung';

  @override
  String get bloodGasColumnTime => 'Zeitpunkt';

  @override
  String get bloodGasColumnSampleType => 'Probenart';

  @override
  String get bloodGasColumnOxygenDelivery => 'O2-Gabe';

  @override
  String get bloodGasCorrectedShort => '(korr.)';

  @override
  String get bloodGasLegendCorrected =>
      '(korr.) = Werte auf Patiententemperatur korrigiert';

  @override
  String get helpLinksDialogTitle => 'Hilfe & Informationen';

  @override
  String get helpLinksTooltip => 'Hilfe, bekannte Probleme und Versionslog';

  @override
  String get helpKnownIssues => 'Bekannte Probleme';

  @override
  String get helpKnownIssuesSubtitle =>
      'Aktuelle Probleme und mögliche Lösungen';

  @override
  String get helpLoginProblems => 'Probleme beim Einloggen?';

  @override
  String get webLoginProblemsContent =>
      'Leider ist das ein bekanntes Problem von Webbrowsern, auf das wir keinen Einfluss haben: Nach einem Update von HvO-Connect passen die im Browser gespeicherten Anmeldedaten manchmal nicht mehr zusammen, sodass der Login nicht mehr funktioniert.\n\nSo behebst du es:\n1. Lösche die Cookies und Websitedaten für diese Seite.\n   • Chrome / Edge: Auf das Symbol links neben der Adresse klicken → „Website-Einstellungen“ → „Daten löschen“.\n   • Firefox: Auf das Schloss-Symbol klicken → „Cookies und Website-Daten löschen“.\n   • Safari: Einstellungen → Datenschutz → „Websitedaten verwalten“ → diese Seite entfernen.\n2. Lade die Seite neu.\n3. Melde dich erneut an.';

  @override
  String get webLoginProblemsMoreLink => 'Weitere bekannte Probleme';

  @override
  String get helpVersionLog => 'Versionslog';

  @override
  String get helpVersionLogSubtitle => 'Änderungen der einzelnen App-Versionen';

  @override
  String get helpWiki => 'Wiki';

  @override
  String get helpWikiSubtitle => 'Anleitungen und Dokumentation (auf Deutsch)';

  @override
  String get helpBugReport => 'Fehler melden';

  @override
  String get helpBugReportSubtitle =>
      'Bug oder Problem über das Kontaktformular melden';

  @override
  String get helpLinkOpenFailed => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get protocolCompleteTitle => 'Protokoll absenden?';

  @override
  String get protocolCompleteContent =>
      'Alle Pflichtfelder sind ausgefüllt. Bitte bestätige, dass das Protokoll vollständig ist. Danach kann es abgesendet werden.';

  @override
  String get protocolCompleteSwitch => 'Protokoll vollständig';

  @override
  String get protocolCompleteSend => 'Absenden';

  @override
  String get addressBookCategoryOther => 'Sonstiges';

  @override
  String get addressTakeOver => 'Adresse übernehmen';

  @override
  String get addressTakeOverProtocolGroup => 'Dieses Protokoll';

  @override
  String get addressTakeOverEmptyHint =>
      'Hier erscheinen ausgefüllte Adressen aus Adressfeldern und Patientendaten dieses Protokolls sowie Einträge der Adressliste. Tipp: In den Patientendaten kann die Adresse mit dem Kartenlesegerät automatisch von der eGK eingelesen werden.';

  @override
  String get addressBookAdmin => 'Adressliste';

  @override
  String get addressBookDownload => 'Aktuelle Liste herunterladen';

  @override
  String get addressBookUpload => 'Liste hochladen';

  @override
  String get addressBookReplaceWarning =>
      'Die bisherige Liste wird vollständig ersetzt. Lade zuerst die aktuelle Liste herunter, wenn du sie nur ergänzen willst.';

  @override
  String addressBookImported(int count) {
    return '$count Adressen übernommen';
  }

  @override
  String get addressBookUnchanged => 'Die Liste ist unverändert';

  @override
  String get addressBookErrorEmptyFile => 'Die Datei ist leer';

  @override
  String get addressBookErrorFileTooLarge =>
      'Die Datei ist zu groß (max. 1 MB)';

  @override
  String get addressBookErrorMissingColumn => 'Spalte fehlt';

  @override
  String get addressBookErrorUnknownColumn => 'Unbekannte Spalte';

  @override
  String get addressBookErrorDuplicateColumn => 'Spalte doppelt vorhanden';

  @override
  String get addressBookErrorUnterminatedQuote =>
      'Anführungszeichen nicht geschlossen';

  @override
  String get addressBookErrorTooManyColumns => 'Wert außerhalb der Spalten';

  @override
  String get addressBookErrorRequired => 'Pflichtfeld fehlt';

  @override
  String addressBookErrorTooLong(String maxLength) {
    return 'Zu lang (max. $maxLength Zeichen)';
  }

  @override
  String get addressBookErrorFormula => 'Darf nicht mit =, + oder @ beginnen';

  @override
  String addressBookErrorTooManyRows(String maxLength) {
    return 'Zu viele Adressen (max. $maxLength)';
  }

  @override
  String addressBookErrorLine(int line) {
    return 'Zeile $line';
  }

  @override
  String get addressBookNameLabel => 'Name';

  @override
  String get addressBookListTitle => 'Adressen in der Liste';

  @override
  String addressBookEntryCount(int count) {
    return '$count Adressen';
  }

  @override
  String get addressBookAllCategories => 'Alle';

  @override
  String get addressBookEmpty => 'Es wurde noch keine Adressliste hochgeladen.';

  @override
  String get addressBookNoMatches => 'Keine Adressen gefunden.';

  @override
  String get addressBookHelp =>
      'Hierüber kann eine Adressliste, z. B. mit Krankenhäusern oder Pflegeheimen erstellt werden. Alle Nutzer erhalten diese und können die Adressen in Adressfeldern auswählen, auch offline.\n\nUm die Liste zu ändern, lade die aktuelle Liste herunter, bearbeite sie z. B. in Excel und lade sie wieder hoch. Die hochgeladene Datei ersetzt die bisherige Liste vollständig.';

  @override
  String get permissionManageAddressBookDescription =>
      'Erlaubt es, die Adressliste herunterzuladen und zu ersetzen.';

  @override
  String get permissionManageBrandingDescription =>
      'Erlaubt es, das Logo für PDFs hochzuladen und zu entfernen.';

  @override
  String get pdfLogoAdmin => 'PDF-Logo';

  @override
  String get pdfLogoHelp =>
      'Das hier hinterlegte Logo erscheint oben rechts auf jeder Seite aller PDFs, z. B. bei Protokollen und im Fahrtenbuch. Ohne Logo werden die PDFs wie bisher ohne Logo erstellt.\n\nAm besten eignet sich ein PNG mit transparentem Hintergrund im Querformat, z. B. 600 × 200 Pixel. Das Logo wird automatisch passend verkleinert, das Seitenverhältnis bleibt erhalten. Breite Logos werden breiter, quadratische höher dargestellt.\n\nDie Änderung gilt für alle PDFs, die ab jetzt erstellt werden.';

  @override
  String get pdfLogoNone =>
      'Es ist kein Logo hinterlegt.\nPDFs werden ohne Logo erstellt.';

  @override
  String get pdfLogoPreviewCaption =>
      'Vorschau auf weißem Hintergrund, wie im PDF';

  @override
  String get pdfLogoRequirements =>
      'PNG oder JPEG, max. 2 MB. Empfohlen: transparenter Hintergrund, Querformat.';

  @override
  String get pdfLogoUpload => 'Logo hochladen';

  @override
  String get pdfLogoReplace => 'Logo ersetzen';

  @override
  String get pdfLogoRemove => 'Logo entfernen';

  @override
  String get pdfLogoRemoveConfirm =>
      'Das Logo wird entfernt. PDFs werden danach ohne Logo erstellt.';

  @override
  String get pdfLogoUploaded => 'Logo gespeichert';

  @override
  String get pdfLogoRemoved => 'Logo entfernt';

  @override
  String get pdfLogoLoadFailed => 'Das Logo konnte nicht geladen werden.';

  @override
  String get pdfLogoRetry => 'Erneut versuchen';

  @override
  String get pdfLogoErrorEmptyFile => 'Die Datei ist leer';

  @override
  String get pdfLogoErrorFileTooLarge => 'Die Datei ist zu groß (max. 2 MB)';

  @override
  String get pdfLogoErrorUnsupportedFormat =>
      'Nur PNG- und JPEG-Bilder sind erlaubt';

  @override
  String pdfLogoErrorDimensionsTooLarge(String maxPixels) {
    return 'Das Bild ist zu groß (max. $maxPixels Pixel Kantenlänge)';
  }

  @override
  String get conditionsTitle => 'Bedingungen';

  @override
  String get conditionsVisibility => 'Sichtbarkeit';

  @override
  String get conditionsAlwaysVisible => 'Immer sichtbar';

  @override
  String get conditionsShowIf => 'Einblenden, wenn …';

  @override
  String get conditionsHideIf => 'Ausblenden, wenn …';

  @override
  String get conditionsMatchAll => 'alle Bedingungen erfüllt sind';

  @override
  String get conditionsMatchAny => 'eine davon erfüllt ist';

  @override
  String get conditionsMandatoryOff => 'Pflicht aufheben, wenn …';

  @override
  String get conditionsMandatoryOffOnlyMandatory =>
      'Nur bei Pflichtfeldern möglich.';

  @override
  String get conditionsAdd => 'Bedingung hinzufügen';

  @override
  String get conditionsTrigger => 'Auslöser';

  @override
  String get conditionsChecked => 'an';

  @override
  String get conditionsUnchecked => 'aus';

  @override
  String get conditionsYes => 'Ja';

  @override
  String get conditionsNo => 'Nein';

  @override
  String get conditionsIs => 'ist';

  @override
  String get conditionsNoTriggers =>
      'Keine passenden Ja/Nein- oder Checkbox-Felder vorhanden.';

  @override
  String get conditionsCategoryHint =>
      'Felder dieser Kategorie können nicht Auslöser sein. Ist die Kategorie ausgeblendet, sind alle ihre Felder ausgeblendet.';

  @override
  String conditionsUsedWarning(int count) {
    return 'Wird in $count Bedingungen verwendet. Diese werden ebenfalls entfernt.';
  }

  @override
  String get conditionsOverview => 'Alle Bedingungen';

  @override
  String get conditionsOverviewEmpty =>
      'Dieses Template hat keine Bedingungen.';

  @override
  String get conditionsDeletedField => '(gelöschtes Feld)';

  @override
  String get conditionsShowShort => 'Einblenden';

  @override
  String get conditionsHideShort => 'Ausblenden';

  @override
  String get conditionsMandatoryOffShort => 'Pflicht aufheben';

  @override
  String get conditionsMatchAllShort => 'alle';

  @override
  String get conditionsMatchAnyShort => 'eine davon';

  @override
  String get conditionsCheckHint => 'Bitte prüfen';

  @override
  String get conditionsWarningsTitle => 'Übernommene Regeln prüfen';

  @override
  String get conditionsWarningsHint =>
      'Diese Bedingungen wurden aus alten Regeln übernommen und verhalten sich eventuell anders als vorher. Bitte prüfen und als erledigt markieren.';

  @override
  String get conditionsWarningDone => 'Erledigt';

  @override
  String get conditionsWarningsAllDone => 'Alle erledigt';

  @override
  String get conditionWarningYesNoUnansweredChanged =>
      '„= Nein“ greift nicht mehr bei unbeantwortet';

  @override
  String get conditionWarningMixedShowHide =>
      'Ein- und Ausblenden auf dasselbe Feld, letzte Regel übernommen';

  @override
  String get conditionWarningCycleRemoved =>
      'Bedingung war Teil eines Kreises und wurde entfernt';

  @override
  String get conditionWarningTriggerMissing =>
      'Auslöser existiert nicht mehr, Regel entfernt';

  @override
  String get conditionWarningUnsupportedRule =>
      'Regel nicht übertragbar, entfernt';

  @override
  String get protocolTemplateFieldsGender => 'Geschlecht';

  @override
  String get protocolTemplateFieldsInsuranceName => 'Krankenkasse';

  @override
  String get protocolTemplateFieldsInsuranceIk => 'IK';

  @override
  String get protocolTemplateFieldsInsuranceNumber => 'Versichertennummer';

  @override
  String get protocolTemplateFieldsSelfPayer => 'Selbstzahler';

  @override
  String get protocolTemplateFieldsInsuranceSwitch =>
      'Krankenkassendaten erfassen';

  @override
  String get protocolTemplateFieldsAddressSwitch => 'Adresse erfassen';

  @override
  String get personalDataGenderMale => 'männlich';

  @override
  String get personalDataGenderFemale => 'weiblich';

  @override
  String get personalDataGenderMaleShort => 'M';

  @override
  String get personalDataGenderFemaleShort => 'W';

  @override
  String get insuranceCardScanButton => 'Karte einscannen';

  @override
  String get insuranceCardSourceTitle => 'Gesundheitskarte einlesen';

  @override
  String get insuranceCardSourceCamera => 'Kamera';

  @override
  String get insuranceCardSourceCameraHint =>
      'Aufdruck der Karte abfotografieren';

  @override
  String get insuranceCardSourceReader => 'Kartenlesegerät';

  @override
  String get insuranceCardSourceReaderHint =>
      'Chip über ein USB-Lesegerät auslesen, mit Adresse';

  @override
  String get egkChipTitle => 'Kartenlesegerät';

  @override
  String get egkChipNoReader => 'Bitte das USB-Kartenlesegerät anschließen.';

  @override
  String get egkChipInsertCard =>
      'Bitte die Gesundheitskarte in das Lesegerät stecken.';

  @override
  String get egkChipReading => 'Karte wird gelesen …';

  @override
  String get egkChipPermissionDenied =>
      'Der Zugriff auf das Lesegerät wurde nicht erlaubt.';

  @override
  String get egkChipNotEgk =>
      'Die Karte ist keine elektronische Gesundheitskarte.';

  @override
  String get egkChipUnsupportedReader =>
      'Dieses Kartenlesegerät wird nicht unterstützt.';

  @override
  String get egkChipAuthRequired =>
      'Diese Karte gibt ihre Daten nur nach einer Freischaltung (z. B. mit Praxis- oder Heilberufsausweis) heraus. Bitte die Kamera verwenden.';

  @override
  String get egkChipFailed =>
      'Die Karte konnte nicht gelesen werden. Bitte neu einstecken und erneut versuchen.';

  @override
  String get egkChipRetry => 'Erneut versuchen';

  @override
  String get insuranceCardScanTitle => 'Gesundheitskarte scannen';

  @override
  String get insuranceCardScanBeta => 'BETA';

  @override
  String get insuranceCardScanHint =>
      'Rückseite der Gesundheitskarte in den Rahmen halten';

  @override
  String get insuranceCardScanDarkHint => 'Zu dunkel – Licht einschalten';

  @override
  String get insuranceCardScanTimeoutTitle => 'Karte nicht vollständig erkannt';

  @override
  String insuranceCardScanTimeoutPartial(String fields) {
    return 'Sicher erkannt: $fields. Die übrigen Angaben bitte von Hand eintragen.';
  }

  @override
  String get insuranceCardScanTimeoutNothing =>
      'Es wurde nichts sicher erkannt. Karten ohne Europäische Krankenversicherungskarte auf der Rückseite lassen sich nicht scannen, bitte die Angaben von Hand eintragen.';

  @override
  String get insuranceCardScanApplyPartial => 'Erkanntes übernehmen';

  @override
  String get insuranceCardScanContinue => 'Weiter scannen';

  @override
  String get insuranceCardOverwriteTitle => 'Vorhandene Angaben überschreiben?';

  @override
  String insuranceCardOverwriteBody(String fields) {
    return 'Diese Felder sind schon ausgefüllt: $fields';
  }

  @override
  String get insuranceCardOverwriteAll => 'Überschreiben';

  @override
  String get insuranceCardOverwriteOnlyEmpty => 'Nur leere Felder';

  @override
  String get webStorageUnreachable =>
      'Keine Verbindung zum Server. Lokale Daten im Browser sind erst nach einer Verbindung verfügbar. Bitte später erneut versuchen.';

  @override
  String get webStorageServerError =>
      'Server-Problem, bitte später erneut versuchen.';

  @override
  String webStorageUnsyncedDiscarded(int count) {
    return 'Der Speicherschlüssel dieses Browsers hat sich geändert. $count nicht synchronisierte Einträge können nicht mehr gelesen werden und werden entfernt.';
  }

  @override
  String get startupLoadingTitle =>
      'Wir laden deine Daten, nur noch einen Moment Geduld';

  @override
  String startupStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get startupStepUserData => 'Anmeldung';

  @override
  String get startupStepTemplates => 'Protokollvorlagen';

  @override
  String get startupStepVehicles => 'Fahrzeuge';

  @override
  String get startupStepGroupMembers => 'Auswahllisten';

  @override
  String get startupStepAddressBook => 'Adressbuch';

  @override
  String get startupStepGroupNames => 'Stammdaten';

  @override
  String get errorReportSendTitle => 'Fehlerbericht senden';

  @override
  String get errorReportSendSubtitle =>
      'Gespeicherte technische Fehler an den Betreiber senden';

  @override
  String get errorReportDialogTitle => 'Fehlerbericht senden?';

  @override
  String errorReportDialogIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count technische Fehler gespeichert',
      one: '1 technischer Fehler gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get errorReportDialogDataApp =>
      'Gesendet werden Fehlercodes mit Zeitpunkt, App- und Geräteinfos, die Backend-Adresse und deine Nutzer-ID. Keine Patientendaten.';

  @override
  String get errorReportDialogDataLogin =>
      'Gesendet werden Fehlercodes mit Zeitpunkt, App- und Geräteinfos und die Backend-Adresse. Keine Nutzer-ID, keine Patientendaten.';

  @override
  String get errorReportDialogConsent =>
      'Mit dem Senden stimmst du der Verarbeitung dieser Daten zu. Sie werden nach 90 Tagen automatisch gelöscht.';

  @override
  String get errorReportPhoneLabel => 'Telefonnummer (optional)';

  @override
  String get errorReportPhoneHint =>
      'Nur angeben, wenn wir dich bei Rückfragen anrufen dürfen.';

  @override
  String get errorReportPhoneInvalid =>
      'Bitte nur Ziffern, Leerzeichen und + ( ) / - verwenden.';

  @override
  String get errorReportCommentLabel =>
      'Was hast du gerade gemacht? (optional)';

  @override
  String get errorReportLater => 'Nicht jetzt';

  @override
  String get errorReportSend => 'Senden';

  @override
  String get errorReportSent => 'Fehlerbericht gesendet. Danke!';

  @override
  String get errorReportSendFailed =>
      'Der Fehlerbericht konnte nicht gesendet werden. Versuche es später erneut.';

  @override
  String get errorReportNothingToSend => 'Es sind keine Fehler gespeichert.';

  @override
  String get foreignServerTitle => 'Mit diesem Server verbinden?';

  @override
  String foreignServerMessage(String host) {
    return '$host ist kein HvO-Connect-Server. Fahre nur fort, wenn du dieser Adresse vertraust, sonst könnten deine Zugangsdaten und Protokolle an Dritte gehen.';
  }
}
