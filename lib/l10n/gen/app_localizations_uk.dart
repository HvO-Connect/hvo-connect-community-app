// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get title => 'HvO-Connect';

  @override
  String get navBarItemHome => 'Протоколи';

  @override
  String get navBarItemSettings => 'Налаштування';

  @override
  String get navBarItemCreate => 'Створити протокол';

  @override
  String get loginTitle => 'Увійти';

  @override
  String get loginButton => 'Увійти';

  @override
  String get loginUsername => 'Ім\'я користувача';

  @override
  String get loginPassword => 'Пароль';

  @override
  String get loginFailed => 'Помилка входу';

  @override
  String get backendServiceTitle => 'HvO-Connect Backend-Service';

  @override
  String get backendServiceUrl => 'Код клієнта';

  @override
  String get backendServiceButton => 'Зберегти та увійти';

  @override
  String get backendServiceRecentCodes => 'Останні використані';

  @override
  String get backendServiceError => 'Помилка сервера';

  @override
  String get backendServiceUrlEmpty => 'URL не може бути порожнім.';

  @override
  String get backendServiceUrlInvalid => 'Недійсний URL.';

  @override
  String get backendServiceUrlNotReachable => 'URL недоступний.';

  @override
  String get logoutError => 'Помилка виходу';

  @override
  String get errorRefreshToken => 'Помилка оновлення токена аутентифікації';

  @override
  String get logoutTitle => 'Вийти';

  @override
  String get profileTitle => 'Перегляд профілю';

  @override
  String get errorFetchingUserInfo =>
      'Помилка завантаження інформації про користувача, увійдіть?';

  @override
  String get notEnoughPermissions =>
      'Помилка при завантаженні сторінки, у вас немає дозволу.';

  @override
  String get verifiedHint => 'Підтверджено';

  @override
  String get profileGroupAndRoleTitle => 'Група';

  @override
  String get profileEmailTitle => 'Електронна пошта';

  @override
  String get profileNameTitle => 'Ім\'я';

  @override
  String get profileHeaderTitle => 'Користувач';

  @override
  String get profileAdditionalFunctions => 'Розширені функції';

  @override
  String get profileCreateProtocolTemplateButton => 'Шаблони протоколів';

  @override
  String get protocolTemplatePageTitle => 'Шаблони протоколів';

  @override
  String get createProtocolTemplatePageTitle => 'Створити шаблон протоколу';

  @override
  String get protocolTemplates => 'Існуючі шаблони';

  @override
  String get protocolTemplateNameAndDescription => 'Назви';

  @override
  String get protocolTemplateNameLabel => 'Назва протоколу';

  @override
  String get protocolTemplateDescriptionLabel => 'Опис протоколу';

  @override
  String get protocolTemplateCategories => 'Створені категорії';

  @override
  String get addCategoryButton => 'Додати категорію';

  @override
  String get copyCategoryButton => 'Дублювати';

  @override
  String get copyCategoryConfirmContent => 'Справді дублювати цю категорію?';

  @override
  String get copyCategorySuccess => 'Категорію успішно дубльовано.';

  @override
  String get copied => 'Скопійовано';

  @override
  String get addProtocolTemplateButton => 'Додати шаблон';

  @override
  String get discardButton => 'Скасувати';

  @override
  String get saveButton => 'Зберегти';

  @override
  String get discardConfirmationTitle =>
      'Ви впевнені, що хочете все скасувати?';

  @override
  String get discardConfirmationContent => 'Це не можна скасувати!';

  @override
  String get cancel => 'Скасувати';

  @override
  String get saveConfirmationTitle => 'Зберегти остаточно?';

  @override
  String get saveConfirmationContent => 'Можна буде змінити пізніше.';

  @override
  String get confirm => 'Так';

  @override
  String get protocolTemplateSavedSuccessfully => 'Шаблон протоколу збережено.';

  @override
  String get protocolTemplateSaveError =>
      'Не вдалося зберегти шаблон протоколу. Всі налаштування для полів зроблені?';

  @override
  String get protocolTemplateDiscarded => 'Шаблон протоколу було відхилено.';

  @override
  String get protocolTemplateCategoriesCategoryName => 'Назва категорії';

  @override
  String get protocolTemplateCategoriesCreateCategory => 'Створити категорію';

  @override
  String get protocolTemplateCategoriesAddFieldButton => 'Додати поле';

  @override
  String get protocolTemplateFieldWidgetName => 'Назва';

  @override
  String get protocolTemplateFieldWidgetMandatory => 'Обов\'язкове поле';

  @override
  String get protocolTemplateFieldWidgetDeactivateMandatory =>
      'Обов\'язкове поле можна вимкнути';

  @override
  String get notAbleToDeactivateMandatory =>
      'Спочатку потрібно активувати обов\'язкове поле.';

  @override
  String get databaseInitError =>
      'Помилка. Можливі обмеження при локальному збереженні.';

  @override
  String get deleteTemplateConfirmationTitle => 'Видалити назавжди?';

  @override
  String get deleteTemplateConfirmationContent =>
      'УВАГА, після цієї дії доступ до цього шаблону буде втрачено. Якщо ви не маєте права видаляти всі групи, будуть видалені лише ті групи, для яких ви маєте достатні права на видалення.';

  @override
  String get unnamedTemplateTag => '#';

  @override
  String get noTemplatesMessage => 'Поки немає шаблонів.';

  @override
  String get templateDeletedSuccessfully => 'Шаблон видалено.';

  @override
  String get deleteTemplateError => 'Помилка під час видалення шаблону.';

  @override
  String get templatesFetchError => 'Помилка завантаження шаблонів.';

  @override
  String get templateCategoryLoadError =>
      'Помилка завантаження категорій, можливо їх немає?';

  @override
  String get templateFieldLoadError =>
      'Помилка завантаження полів, можливо їх немає?';

  @override
  String get deleteCategoryTitle => 'Видалити категорію?';

  @override
  String get deleteCategoryContent =>
      'Категорію буде видалено, але її можна створити знову в будь-який час.';

  @override
  String get deleteFieldTitle => 'Видалити поле?';

  @override
  String get deleteFieldContent =>
      'Поле буде видалено, але його можна створити знову в будь-який час.';

  @override
  String get categoryDeletedSuccessfully => 'Категорію було видалено.';

  @override
  String get templateNewName => 'Новий шаблон';

  @override
  String get templateNewDescription => 'Опис...';

  @override
  String get localAuthReason =>
      'Підтвердьте свою особу, щоб відкрити HvO-Connect.';

  @override
  String get localAuthPromptTitle => 'Розблокувати HvO-Connect';

  @override
  String get localAuthPromptHint => 'Підтвердьте свою особу';

  @override
  String get localAuthUnlocking => 'Розблокування HvO-Connect…';

  @override
  String get localAuthNoLockTitle => 'Потрібне блокування екрана';

  @override
  String get localAuthNoLockBody =>
      'Для захисту конфіденційних даних HvO-Connect можна використовувати лише на пристроях із блокуванням екрана. Налаштуйте PIN-код, графічний ключ, пароль або біометрію в налаштуваннях пристрою.';

  @override
  String get localAuthCheckAgain => 'Перевірити ще раз';

  @override
  String get localAuthCanceledTitle => 'Застосунок заблоковано';

  @override
  String get localAuthCanceledBody =>
      'Розблокування скасовано. Підтвердьте свою особу, щоб продовжити.';

  @override
  String get localAuthUnlockButton => 'Розблокувати';

  @override
  String get localAuthLockedOutTitle => 'Забагато невдалих спроб';

  @override
  String get localAuthLockedOutBody =>
      'Розблокування тимчасово заборонено. Спробуйте ще раз трохи згодом.';

  @override
  String get localAuthFailedTitle => 'Не вдалося розблокувати';

  @override
  String get localAuthFailedBody =>
      'Не вдалося перевірити блокування екрана. Спробуйте ще раз.';

  @override
  String get localAuthTryAgain => 'Спробувати ще раз';

  @override
  String get goToBackendService => 'Перейти до бекенд-сервісу';

  @override
  String get systemOfflineMessage =>
      'Інтернет-з\'єднання втрачено, можуть виникнути проблеми.';

  @override
  String get titleSaveToBackendAndLocalDbFailed => 'З\'єднання втрачено...';

  @override
  String get contentSaveToBackendAndLocalDbFailed =>
      'Ми повернемо вас на сторінку профілю.';

  @override
  String get confirmTextSaveToBackendAndLocalDbFailed => 'Зрозуміло';

  @override
  String get cancleTextSaveToBackendAndLocalDbFailed => 'Я хочу залишитися тут';

  @override
  String get language => 'Мова';

  @override
  String get appTheme => 'Режим відображення';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeSystemDefault => 'Стандартна для пристрою';

  @override
  String get themeDark => 'Темна';

  @override
  String get protocolTemplateEditFieldInCategoryHeader => 'Редагувати поле';

  @override
  String get protocolTemplateChooseFieldType => 'Вибрати тип поля';

  @override
  String get search => 'Пошук';

  @override
  String get protocolTemplateFieldsBasic => 'Стандарт:';

  @override
  String get protocolTemplateFieldsAdvanced => 'Налаштування поля:';

  @override
  String get protocolTemplateFieldsOption => 'Опція';

  @override
  String get protocolTemplateFieldsAddOptions => 'Додати опцію';

  @override
  String get protocolTemplateFieldsOptions => 'Опції';

  @override
  String get protocolTemplateFieldsAddress => 'Адреса';

  @override
  String get protocolTemplateFieldsStreet => 'Вулиця';

  @override
  String get protocolTemplateFieldsNumber => 'Номер будинку';

  @override
  String get protocolTemplateFieldsCity => 'Місто';

  @override
  String get protocolTemplateFieldsZipCode => 'Поштовий індекс';

  @override
  String get protocolTemplateFieldsCountry => 'Країна';

  @override
  String get protocolTemplateFieldsProcessNumber => 'Номер процесу';

  @override
  String get protocolTemplateFieldRegexLable => 'Обмеження поля';

  @override
  String get regexCustomLabel => 'Власне обмеження';

  @override
  String get regexOnlyLetters => 'Тільки літери';

  @override
  String get regexOnlyNumbers => 'Тільки цифри';

  @override
  String get regexLettersAndNumbers => 'Тільки літери та цифри';

  @override
  String get protocolTemplateFieldsFirstname => 'Ім\'я';

  @override
  String get protocolTemplateFieldsLastname => 'Прізвище';

  @override
  String get protocolTemplateFieldsBirthday => 'Дата народження';

  @override
  String get protocolTemplateFieldsPersonalData => 'Персональні дані';

  @override
  String get protocolTemplateFieldOwnText => 'Дозволити власну опцію';

  @override
  String get protocolTemplateSingleUserSelectInfoMessage =>
      'Це поле дозволяє вибрати одного співробітника з тієї ж групи.';

  @override
  String get protocolTemplateMultipleUserSelectInfoMessage =>
      'Це поле дозволяє вибрати кількох співробітників з тієї ж групи.';

  @override
  String get textFieldLabel => 'Текст';

  @override
  String get singleSelectFieldLabel => 'Один вибір';

  @override
  String get multiSelectFieldLabel => 'Множинний вибір';

  @override
  String get addressFieldLabel => 'Адресне поле';

  @override
  String get processNumberFieldLabel => 'Номер процесу (унікальний)';

  @override
  String get personalDataFieldLabel => 'Персональні дані';

  @override
  String get singleUserSelectFieldLabel => 'Вибір одного користувача';

  @override
  String get multipleUserSelectFieldLabel => 'Вибір кількох користувачів';

  @override
  String get timeFieldLabel => 'Час';

  @override
  String get dateFieldLabel => 'Дата';

  @override
  String get timestampFieldLabel => 'Мітка часу (поточна)';

  @override
  String get signatureFieldLabel => 'Підпис';

  @override
  String get alarmAutofillFieldLabel => 'Тривога (автозаповнення)';

  @override
  String get measurementsFieldLabel => 'Медичні дані';

  @override
  String get checkboxFieldLabel => 'Прапорець';

  @override
  String get multipleCheckboxFieldLabel => 'Кілька прапорців';

  @override
  String get protocolTemplateFieldMultipleCheckboxInfo =>
      'Це поле дозволяє вибрати кілька заздалегідь визначених варіантів.';

  @override
  String get odometerFieldLabel => 'Одометр';

  @override
  String get protocolTemplateFieldOdometerInfo =>
      'Це поле фіксує показники одометра транспортного засобу. У шаблоні можна додати кілька ідентифікаторів транспортних засобів (наприклад, позивні) як варіанти. УВАГА: Це поле завжди є обов\'язковим для заповнення.';

  @override
  String get odometerVehicleLabel => 'Транспортний засіб';

  @override
  String get odometerVehiclePlaceholder => 'Оберіть транспортний засіб';

  @override
  String get odometerStartLabel => 'Початковий пробіг';

  @override
  String get odometerEndLabel => 'Кінцевий пробіг';

  @override
  String get odometerDistance => 'Пройдена відстань';

  @override
  String get odometerEndBeforeStart =>
      'Кінцевий пробіг повинен бути більшим за початковий.';

  @override
  String get yesNoFieldLabel => 'Так/Ні';

  @override
  String get protocolTemplateFieldTextInfo =>
      'Це поле використовується для введення довільного тексту.';

  @override
  String get protocolTemplateFieldSingleSelectInfo =>
      'Це поле дозволяє вибрати одну опцію.';

  @override
  String get protocolTemplateFieldMultipleSelectInfo =>
      'Це поле дозволяє вибрати кілька опцій.';

  @override
  String get protocolTemplateFieldAdressInfo =>
      'Це поле використовується для введення адресних даних.';

  @override
  String get protocolTemplateFieldProcessNumberInfo =>
      'Це поле використовується для введення номерів процесу/операції, які зазвичай є унікальними.';

  @override
  String get protocolTemplateFieldTimeInfo =>
      'Це поле використовується для введення часу. Можна вибрати один час.';

  @override
  String get protocolTemplateFieldDateInfo =>
      'Це поле використовується для введення дати. Можна вибрати одну дату.';

  @override
  String get protocolTemplateFieldTimestampInfo =>
      'Це поле використовується для введення поточного часу одним натисканням.';

  @override
  String get protocolTemplateFieldSignatureInfo =>
      'Це поле використовується для введення підпису.';

  @override
  String get protocolTemplateFieldMeasurementsInfo =>
      'Це поле використовується для введення різних медичних даних. Можна вибрати кілька значень.';

  @override
  String get protocolTemplateFieldYesNoInfo =>
      'Це поле дозволяє вибрати відповідь ТАК або НІ. Назва поля може бути запитанням.';

  @override
  String get protocolTemplateFieldCheckboxInfo =>
      'Це поле використовується для збору інформації або прийняття умов за допомогою прапорця []. Будь ласка, напишіть питання або інформацію у полі назви.';

  @override
  String get protocolTemplateFieldMeasurementFieldsLabel =>
      'Вибрати параметри вимірювання';

  @override
  String get measurementFieldHeartRate => 'Частота серцевих скорочень';

  @override
  String get measurementFieldPulse => 'Пульс';

  @override
  String get measurementFieldSpo2 => 'Насичення киснем (SPO2)';

  @override
  String get measurementFieldTemperature => 'Температура';

  @override
  String get measurementFieldNIBP => 'Неінвазивний артеріальний тиск (NIBP)';

  @override
  String get measurementFieldIBP => 'Інвазивний артеріальний тиск (IBP)';

  @override
  String get measurementFieldSPCO => 'Чадний газ (SPCO)';

  @override
  String get measurementFieldETCO2 => 'Ендтидальний CO2 (etCO2)';

  @override
  String get measurementFieldBZ => 'Рівень цукру в крові (BZ)';

  @override
  String get measurementFieldAF => 'Частота дихання (AF)';

  @override
  String get fillTemplateOverviewTitle => 'Усі шаблони';

  @override
  String get fillTemplateOverviewHeader => 'Вибрати шаблон';

  @override
  String get protocolTemplateIndividualNameField => 'Індивідуальний термін';

  @override
  String get protocolTemplateFieldExtraInfo =>
      'УВАГА! Індивідуальні терміни повинні бути налаштовані! Якщо цього не зробити, буде вибране стандартне значення.';

  @override
  String get mandatoryFieldsLabel => 'Залишилось обов\'язкових полів';

  @override
  String get protocolSuccessfullySaved => 'Протокол відправлено.';

  @override
  String get protocolSaveFailed =>
      'Не вдалося надіслати протокол. Відсутні обов’язкові поля (спробуйте вимкнути обов’язковість) або всі поля порожні.';

  @override
  String get protocolSaveFailedDueToNotFilledMandatoryFields =>
      'Не всі обов\'язкові поля заповнені. Протокол збережено тимчасово!';

  @override
  String get saveProtocol => 'Зберегти';

  @override
  String get protocolLoadError => 'Помилка завантаження протоколів, офлайн?';

  @override
  String get noProtocolsAvailable => 'Протоколи відсутні.';

  @override
  String get protocolListHeader => 'Протоколи';

  @override
  String get loadMore => 'Завантажити більше';

  @override
  String get noCategoriesMessage => 'У цьому протоколі немає категорій.';

  @override
  String get categoriesTitle => 'Категорії';

  @override
  String get categoriesOverviewHeader => 'Статус категорій';

  @override
  String get fillableFieldsHeader => 'Поля';

  @override
  String get noFieldsMessage => 'У цій категорії немає полів... дивно, правда?';

  @override
  String get mandatoryFieldIconTooltip => 'Обов\'язкове поле';

  @override
  String get activateMandatory => 'Активувати обов\'язкове поле.';

  @override
  String get deactivateMandatory => 'Деактивувати обов\'язкове поле.';

  @override
  String get yesOption => 'Так';

  @override
  String get noOption => 'Ні';

  @override
  String get protocolFillableFieldTimestampPlaceholder =>
      'Часова позначка ще не вибрана';

  @override
  String get protocolFillableFieldTimestampSetButton => 'Записати час';

  @override
  String get protocolFillableFieldTimeNoSelection => 'Час ще не вибрано';

  @override
  String get protocolFillableFieldTimeSetButton => 'Встановити час';

  @override
  String get protocolFillableFieldSingleSelectPlaceholder => 'Зробити вибір';

  @override
  String get protocolFillableFieldSingleSelectCustom => 'Інше';

  @override
  String get protocolFillableFieldSingleSelectCustomInput => 'Власний варіант';

  @override
  String get protocolFillableFieldMultiSelectAddCustom =>
      'Додати власний варіант';

  @override
  String get protocolFillableFieldSingleSelectClearSelection =>
      'Очистити вибір';

  @override
  String get protocolFillableFieldInput => 'Ввести тут';

  @override
  String get protocolFillableFieldDatePlaceholder => 'Дата ще не вибрана';

  @override
  String get protocolFillableFieldDateSetButton => 'Встановити дату';

  @override
  String get protocolFillableFieldBirthdatePlaceholder => 'ще не вибрано';

  @override
  String get protocolFillableFieldSetButton => 'Встановити зараз';

  @override
  String get protocolFillableFieldCountryPlaceholder => 'ще не вибрано';

  @override
  String get protocolRegexNotMatchedError =>
      'Неправильний формат або неможливе значення!';

  @override
  String get protocolFillableFieldSingleUserDialogTitle => 'Вибір користувача';

  @override
  String get protocolFillableFieldNoUsersAvailableOrError =>
      'Сталася помилка, або в цій групі немає користувачів.';

  @override
  String get protocolFillableEmployeeSetButton => 'Вибрати співробітника';

  @override
  String get protocolFillableFieldPlaceholder =>
      'Ще не вибрано жодного співробітника';

  @override
  String get protocolFillableFieldClearSelection => 'Очистити вибір';

  @override
  String get status => 'Статус';

  @override
  String get version => 'Версія';

  @override
  String get mandatory => 'Обов\'язкове поле';

  @override
  String get ableToDeactivateMandatory =>
      'Можна деактивувати обов\'язкове поле';

  @override
  String get previousCategory => 'Назад';

  @override
  String get nextCategory => 'Далі';

  @override
  String get protocolNotAllMandatoryFilledTitle => 'Зберегти як чернетку?';

  @override
  String get protocolNotAllMandatoryFilledContent =>
      'Протокол буде збережено як чернетку і може бути змінено пізніше.';

  @override
  String get protocolMultipleAidServicesTitle => 'Дійсно надіслати протокол?';

  @override
  String get protocolMultipleAidServicesContent =>
      'Цей протокол містить декілька видів допомоги. Зберегти замість цього як чернетку, щоб пізніше додати нових пацієнтів?';

  @override
  String get protocolMultipleAidServicesSendButton => 'Зберегти та надіслати';

  @override
  String get isDraft => 'Чернетка';

  @override
  String get metadataLoadingInWebError =>
      'Не вдалося отримати метадані. Будь ласка, зверніться до адміністратора або постачальника!';

  @override
  String get defineProtocolNameTitle => 'Назва протоколу';

  @override
  String get defineProtocolNameInfo =>
      'За допомогою цих полів можна визначити доповнення до назви протоколу, яке буде відображатися у заповненій формі. Можна вибрати лише обов\'язкові поля, максимум 3! Якщо нічого не вибрано, використовується лише назва протоколу. Порядок можна змінювати! Наприклад, можна вибрати номер процесу (введене значення буде показано пізніше), який буде додано до назви протоколу.';

  @override
  String get defineProtocolNameButton => 'Встановити назву протоколу';

  @override
  String get profileEvaluateProtocolTemplateButton => 'Оцінити протоколи';

  @override
  String get approveProtocol => 'Схвалити';

  @override
  String get declineProtocol => 'Відхилити';

  @override
  String get enterComment => 'Додати коментар';

  @override
  String get commentInfo => 'Примітки/інструкції для користувача...';

  @override
  String get approved => 'Схвалено';

  @override
  String get notApproved => 'Відхилено';

  @override
  String get mandatoryFieldDeactivatedTooltip =>
      'Обов\'язкове поле було деактивовано.';

  @override
  String get noValuePlaceholder => ' ';

  @override
  String get sentToEvaluate => 'Надіслано';

  @override
  String get fieldCount => 'Кількість полів';

  @override
  String get profileBackendUrl => 'Підключений сервер';

  @override
  String get backToOverview => 'Огляд';

  @override
  String get protocolDeletionTitleQuestion => 'Видалити протокол?';

  @override
  String get protocolDeletionContentQuestion =>
      'Цю дію не можна скасувати. Протокол також не можна буде оцінити.';

  @override
  String get saveAsDraft => 'Зберегти як чернетку';

  @override
  String get protocolSavedOffline =>
      'Без інтернету, протокол зберігається локально.';

  @override
  String get offlineNoticeTitle => 'Увага, немає підключення до Інтернету!';

  @override
  String get offlineNoticeMessage =>
      'Протоколи зараз збережено локально, ви можете продовжити роботу як зазвичай. Ви можете знайти свої локальні протоколи в розділі Головна -> Заповнити протоколи -> Локальні протоколи';

  @override
  String get okOption => 'Ок';

  @override
  String get localProtocolsPage => 'Локальні протоколи';

  @override
  String get offlineProtocolSyncTitleQuestion =>
      'Синхронізувати протокол із сервером?';

  @override
  String get offlineProtocolSyncContentQuestion =>
      'Якщо не всі обов\'язкові поля заповнені, протокол буде відправлено як чернетку.';

  @override
  String get downloadProtocol => 'Завантажити протокол';

  @override
  String get downloadProtocolName => 'Протокол';

  @override
  String get settingsButton => 'Настройки';

  @override
  String get groupHierarchySettingsButton => 'Налаштування успадкування';

  @override
  String get backToCategoryOverview => 'Повернутися до огляду категорії';

  @override
  String get protocolTemplateApprovalProcessLabel =>
      'Вимкнути/ввімкнути оцінку';

  @override
  String get templateSettingsLanguageInfo =>
      'Налаштування мови тут відноситься виключно до мови, вказаної в кінці PDF-файлу. Назви полів та записи НЕ перекладаються.';

  @override
  String get templateSettingsApprovalProcessInfo =>
      'Параметр затвердження стосується того, чи повинен протокол проходити процес затвердження (прийняття/відхилення провідної позиції), чи він вважається затвердженим безпосередньо.';

  @override
  String get watchComment => 'Коментар';

  @override
  String get profileConfigureGroupsAndRolesButton => 'Налаштуйте дозволи';

  @override
  String get errorPushingNewGroup => 'Не вдалося створити групу';

  @override
  String get configureGroupsAndRolesPostNewGroupPlaceholder =>
      'Позначення групи';

  @override
  String get configureGroupsAndRolesPostNewGroupButton => 'Створити групу';

  @override
  String get configureGroupsAndRolesGroupHeader => 'Групи';

  @override
  String get configureGroupsAndRolesUserHeader => 'Користувачі';

  @override
  String get configureGroupsAndRolesErrorLoadingGroup =>
      'Групу не вдалося завантажити.';

  @override
  String get configureGroupsAndRolesErrorNoGroups => 'Немає вільних груп.';

  @override
  String get configureGroupsAndRolesAddMember => 'Редагувати користувача';

  @override
  String get configureGroupsAndRolesRemoveMember => 'Видалити користувача';

  @override
  String get configureGroupsAndRolesAddRole => 'Додати дозвіл';

  @override
  String get configureGroupsAndRolesEditRoles => 'Дозволи на редагування';

  @override
  String get configureGroupsAndRolesUserHeaderSpecific =>
      'Конкретні дії користувача';

  @override
  String get configureGroupsAndRolesGroupHeaderSpecific =>
      'Дозволити певні дії';

  @override
  String get errorPushingNewPermissionToGroup =>
      'Дозвіл не можна було змінити.';

  @override
  String get configureGroupsAndRolesFirstColumn => 'Дозвольте';

  @override
  String get configureGroupsAndRolesSecondColumn => 'Опис';

  @override
  String get configureGroupsAndRolesThirdColumn => 'Дія';

  @override
  String get configureGroupsAndRolesRemove => 'Видалити';

  @override
  String get configureGroupsAndRolesAdd => 'Додати';

  @override
  String get permissionReadProtocolsDescription => 'Дозволяє читати протоколи';

  @override
  String get permissionWriteProtocolsDescription =>
      'Дозволяє редагувати та створювати нові протоколи';

  @override
  String get permissionFullAccessProtocolsDescription =>
      'Надає повний доступ до протоколів (читання та запис)';

  @override
  String get permissionReadGroupProtocolsDescription =>
      'Дозволяє читати протоколи учасників групи';

  @override
  String get permissionWriteGroupProtocolsDescription =>
      'Дозволяє редагувати протоколи учасників групи';

  @override
  String get permissionFullAccessGroupProtocolsDescription =>
      'Надає повний доступ до групових протоколів (читання та запис)';

  @override
  String get permissionReadChildGroupProtocolsDescription =>
      'Дозволяє читати протоколи всіх підгруп';

  @override
  String get permissionManageProtocolsDescription =>
      'Дозволяє доступ до системи затвердження';

  @override
  String get permissionManageChildGroupProtocolsDescription =>
      'Дозволяє доступ до системи затвердження для підгруп';

  @override
  String get permissionWriteTemplatesDescription =>
      'Дозволяє редагувати та створювати шаблони протоколів';

  @override
  String get permissionReadTemplatesDescription =>
      'Дозволяє читати шаблони протоколів (обов’язково для кожного користувача!)';

  @override
  String get permissionFullAccessTemplatesDescription =>
      'Надає повний доступ до шаблонів (читання та запис)';

  @override
  String get permissionManageTemplatesDescription =>
      'Дозволяє видаляти шаблони';

  @override
  String get permissionDeleteRoleDescription =>
      'Дозволяє видаляти ролі в групі';

  @override
  String get permissionCreateRoleDescription =>
      'Дозволяє створювати ролі та призначати дозволи';

  @override
  String get permissionManageGroupDescription =>
      'Дозволяє здійснювати загальні налаштування групи, наприклад, додавати/видаляти учасників';

  @override
  String get permissionDeleteGroupDescription => 'Дозволяє архівувати групи';

  @override
  String get permissionCreateGroupDescription =>
      'Дозволяє створювати нові групи';

  @override
  String get permissionReadStatisticsDescription =>
      'Дозволяє переглядати статистику';

  @override
  String get permissionReadChildGroupStatisticsDescription =>
      'Дозволяє переглядати статистику всіх підгруп (додатково до read_statistics)';

  @override
  String get permissionManageVehiclesDescription =>
      'Дозволяє створювати, редагувати та архівувати транспортні засоби групи.';

  @override
  String get permissionDownloadOwnProtocolsDescription =>
      'Дозволяє завантажувати власні протоколи';

  @override
  String get errorFetchingPermissionsForGroup =>
      'Дозволів не знайдено, їх може не бути.';

  @override
  String get errorFetchingUserSearch =>
      'Користувачів не знайдено, інтернет підключено?';

  @override
  String get configureGroupsAndRolesEditUser => 'Редагувати користувача';

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get deselectAll => 'Зніміть усі позначки';

  @override
  String get memberInfoForGroupEditor =>
      'Щоб додати користувача до цієї групи, спочатку потрібно вибрати його за допомогою поля пошуку. Після цього можна вибрати ролі, доступні для цієї групи. УВАГА: Цей користувач матиме саме ті повноваження, які призначені цій ролі.';

  @override
  String get permissionInfoForGroupEditor =>
      'Тут можна створити ролі, які згодом будуть доступні групі. До кожної ролі можна додати повноваження. УВАГА: Користувачі в групі не отримують автоматично всі ролі, які додаються до групи.';

  @override
  String get searchUserForGroup =>
      'Пошук нового користувача (ідентифікатор, ім\'я)';

  @override
  String get configureGroupsAndRolesAvailableRoles => 'Налаштуйте дозволи';

  @override
  String get selectedUserFromSystem => 'Обраний користувач';

  @override
  String get changeSelectedUserFromSystem => 'Змінити користувача';

  @override
  String get configureGroupsAndRolesPostNewRolePlaceholder =>
      'Позначення рулону';

  @override
  String get configureGroupsAndRolesPostNewRoleButton => 'Створити роль';

  @override
  String get configureGroupsAndRolesRemoveSpecificRole => 'Видалити';

  @override
  String get configureGroupsAndRolesAddSpecificRole => 'Додати';

  @override
  String get applicationRolesTitle => 'Загальносистемні ролі';

  @override
  String get applicationRolesInfo =>
      'ЗВЕРНІТЬ УВАГУ! Міжсистемні ролі перезаписують ролі груп та їхні повноваження, тобто якщо користувачеві призначено міжсистемну роль з повноваженнями X, він матиме ці повноваження для ВСІХ існуючих груп. Тому ми рекомендуємо спочатку створити роль ADMIN і видалити всі повноваження з ролі Default_ApplicationRole (новостворений користувач автоматично отримує цю роль за замовчуванням).';

  @override
  String get errorLoggingOut =>
      'На жаль, це не спрацювало. Без активного інтернет-з\'єднання заборонено!';

  @override
  String get systemBackOnlineMessage => 'Підключено.';

  @override
  String get offlineAccessExpiresIn => 'Офлайн-доступ закінчується через ';

  @override
  String get offlineAccessExpiresInSuffix => ' днів.';

  @override
  String get protocolTemplateSettingsGroups =>
      'Вибрані тут групи також можуть редагувати шаблон протоколу та будуть призначені власниками!';

  @override
  String get templateSettingsReminder =>
      'Будь ласка, перевірте налаштування перед збереженням.';

  @override
  String get measurementsMlPipelineError => 'Помилка обробки зображення.';

  @override
  String get measurementsMlPipeline => 'Заповнити автоматично';

  @override
  String get measurementsMlPipelineLoading => '...';

  @override
  String get pickFromGallery => 'Виберіть з галереї';

  @override
  String get takePhoto => 'Сфотографуйте';

  @override
  String get measurementsMlPipelineInfo =>
      'Зверніть увагу, що наразі ця функція можлива лише з нашим власним блоком.\n\nЩоб досягти кращих результатів, знімок повинен бути зроблений максимально прямо і з хорошою експозицією.';

  @override
  String get pickVitalString =>
      'Визнано кілька цінностей, яку з них слід прийняти?';

  @override
  String get pickString => 'Візьми на себе.';

  @override
  String get forcedLogoutTitle => 'Примусовий вихід?';

  @override
  String get forcedLogoutContent =>
      'Ця дія не може бути скасована. Всі локальні дані будуть безповоротно видалені! Робіть це тільки в тому випадку, якщо немає іншого виходу.';

  @override
  String get localDataCleared =>
      'Локальні дані видалено. Тепер ви можете увійти знову.';

  @override
  String get loginWaitTitle => 'Йде вхід в систему...';

  @override
  String get protocolFillableMultiSelectButton => 'Зробіть вибір';

  @override
  String get protocolFillableMultiSelectPlaceholder =>
      'Поки що нічого не вибрано';

  @override
  String get navBarItemStats => 'Статистика';

  @override
  String get dialogTitleAbortProtocol => 'Струнко!';

  @override
  String get dialogTextAbortProtocol =>
      'Усі незбережені записи втрачено, але ви все одно повернулися?';

  @override
  String get selectTemplate => 'Виберіть протокол';

  @override
  String get protocolTemplateStatsInfo =>
      'Для відображення статистики за певним протоколом, будь ласка, виберіть його.';

  @override
  String get protocolGroupSelector => 'Виберіть групу';

  @override
  String get selectGroupExplanation =>
      'Протокол налаштовується для обраної групи.';

  @override
  String get selectStartDate => 'Виберіть дату початку';

  @override
  String get selectEndDate => 'Виберіть дату закінчення';

  @override
  String get statsBasic => 'Основна статистика';

  @override
  String get statsBasicSum => 'Кількість заповнених протоколів';

  @override
  String get statsBasicAvg => 'Середнє на день';

  @override
  String get statsBasicBestWeekday => 'Найчастіші дні тижня';

  @override
  String get statsBasicAllWeekdays => 'Усі дні тижня';

  @override
  String get statsBasicAvgWeekdayHour =>
      'Середнє по годинах у кожен день тижня';

  @override
  String get statsBasicHour => 'Година';

  @override
  String get monday => 'Понеділок';

  @override
  String get tuesday => 'Вівторок';

  @override
  String get wednesday => 'Середа';

  @override
  String get thursday => 'Четвер';

  @override
  String get friday => 'П’ятниця';

  @override
  String get saturday => 'Субота';

  @override
  String get sunday => 'Неділя';

  @override
  String get mondayShort => 'Пн';

  @override
  String get tuesdayShort => 'Вт';

  @override
  String get wednesdayShort => 'Ср';

  @override
  String get thursdayShort => 'Чт';

  @override
  String get fridayShort => 'Пт';

  @override
  String get saturdayShort => 'Сб';

  @override
  String get sundayShort => 'Нд';

  @override
  String get statsExecute => 'показати статистику';

  @override
  String get protocolDeletionFailed => 'Видалення не вдалося';

  @override
  String get protocolSubgroupInfoShort => 'З підгрупи';

  @override
  String get dashboardTab => 'Дашборд';

  @override
  String get dashboardSubtitle =>
      'Актуальний огляд усіх груп, статистику яких ти можеш бачити.';

  @override
  String get dashboardInfo =>
      'Показує за сьогодні, останній тиждень або останній місяць кількість заповнених протоколів порівняно з попереднім періодом, групи з найбільшою кількістю протоколів і найчастіше заповнювані шаблони. Також ти бачиш, скільки протоколів чекають на твоє погодження.';

  @override
  String get dashboardRangeToday => 'Сьогодні';

  @override
  String get dashboardRangeWeek => 'Тиждень';

  @override
  String get dashboardRangeMonth => 'Місяць';

  @override
  String get dashboardProtocolCount => 'Заповнені протоколи';

  @override
  String dashboardCompareToday(String delta) {
    return '$delta порівняно з учора до тієї ж години';
  }

  @override
  String dashboardComparePrevious(String delta) {
    return '$delta порівняно з попереднім періодом';
  }

  @override
  String get dashboardOpenApprovals => 'Відкриті погодження';

  @override
  String get dashboardOpenApprovalsHint => 'Натисни, щоб оцінити';

  @override
  String get dashboardTopGroups => 'Групи з найбільшою кількістю протоколів';

  @override
  String get dashboardTopTemplates => 'Найчастіше заповнювані шаблони';

  @override
  String dashboardMoreGroups(int count, int protocols) {
    return '+ ще $count груп ($protocols протоколів)';
  }

  @override
  String dashboardMoreTemplates(int count, int protocols) {
    return '+ ще $count шаблонів ($protocols протоколів)';
  }

  @override
  String get dashboardEmptyToday =>
      'Сьогодні ще не заповнено жодного протоколу.';

  @override
  String get dashboardEmptyRange =>
      'За цей період не заповнено жодного протоколу.';

  @override
  String get dashboardLoadError => 'Не вдалося завантажити дашборд.';

  @override
  String protocolSubgroupInfoNamed(String groupName) {
    return 'Підгрупа: $groupName';
  }

  @override
  String get protocolSubgroupInfo => 'Цей протокол належить до підгрупи';

  @override
  String get settingsSaveError =>
      'Журнал не вдалося зберегти, всі поля заповнені? Достатньо дозволів групи? Примітка: Журнали можна скопіювати для власної групи.';

  @override
  String get copyTemplateToMyGroups => 'Скопіювати шаблон протоколу';

  @override
  String get errorcopyingGroup =>
      'Шаблон протоколу не вдалося скопіювати, будь ласка, зв\'яжіться з відповідальним адміністратором.';

  @override
  String get copyTemplateConfirmationContent =>
      'Шаблон журналу копіюється в ті групи, в яких є достатньо прав на редагування.';

  @override
  String get exportTemplateButton => 'Eкспорт';

  @override
  String get exportTemplateConfirmationContent =>
      'Шаблон журналу завантажується і може бути пізніше імпортований як новий шаблон.';

  @override
  String get errorExportingTemplate =>
      'Не вдалося експортувати шаблон протоколу.';

  @override
  String get successExportingTemplate => 'Шаблон протоколу експортовано.';

  @override
  String get importTemplateButton => 'Імпорт';

  @override
  String get errorImportingTemplate => 'Не вдалося імпортувати шаблон журналу.';

  @override
  String get templateVersionUnavailableError =>
      'Не вдалося завантажити шаблон у версії цього протоколу. Перевірте підключення до інтернету та відкрийте протокол ще раз.';

  @override
  String get templateUnavailablePdfHint =>
      'Шаблон цього протоколу недоступний, тому його неможливо тут показати. Протокол можна завантажити як PDF.';

  @override
  String get oldTemplateError => 'Для цього протоколу більше не існує шаблону.';

  @override
  String get statisticsFetchError =>
      'Для цього протоколу не вдалося завантажити статистику, можливо, відсутні завершені протоколи.';

  @override
  String get statsFieldAnalysis => 'Аналіз полів';

  @override
  String get statsSelectField => 'Вибрати поле';

  @override
  String get statsFieldActiveTag => 'Актуальне';

  @override
  String get statsFieldHistoricalTag => 'Історичне';

  @override
  String get statsFieldOwnTextOption => 'Власний текст (немає в списку)';

  @override
  String get statsFieldValues => 'Значення полів';

  @override
  String get statsUniqueValues => 'Унікальні значення';

  @override
  String get statsProtocolsWithField => 'Протоколи з цим полем';

  @override
  String get statsValueDistribution => 'Розподіл значень';

  @override
  String get statsMonthlyDistribution => 'Щомісячний розподіл';

  @override
  String get statsWeeklyDistribution => 'Щотижневий розподіл';

  @override
  String get statsCompareTimePeriods => 'Порівняти періоди';

  @override
  String get statsFindFieldValue => 'Знайти протоколи з польовим значенням';

  @override
  String get optional => '(Необов\'язковий)';

  @override
  String get statsPeriod1 => 'Період 1';

  @override
  String get statsPeriod2 => 'Період 2';

  @override
  String get statsComparison => 'Порівняння';

  @override
  String get statsCountDifference => 'Різниця кількості';

  @override
  String get statsPercentageChange => 'Відсоткова зміна';

  @override
  String get statsChartWeekday => 'Діаграма днів тижня';

  @override
  String get statsChartHourly => 'Погодинна діаграма';

  @override
  String get statsNoData => 'Дані відсутні';

  @override
  String get statsShowProtocols => 'Показати протоколи';

  @override
  String get statsEmptyValue => 'Порожньо';

  @override
  String get statsLoadMore => 'Завантажити більше';

  @override
  String get statsProtocolCount => 'Протоколи';

  @override
  String get statsAverage => 'Середнє';

  @override
  String get statsTotal => 'Всього';

  @override
  String get statsTrendUp => 'Зростає';

  @override
  String get statsTrendDown => 'Падає';

  @override
  String get statsTrendStable => 'Стабільно';

  @override
  String get deleteRoleFromGroupTitle => 'Видалити роль?';

  @override
  String get deleteRoleFromGroupContent =>
      'Роль буде остаточно видалена. Всі учасники будуть видалені.';

  @override
  String get deleteRoleFromGroupError => 'Роль не вдалося видалити.';

  @override
  String get backendServiceInfoTitle => 'Ласкаво просимо!';

  @override
  String backendServiceInfoBody(String serverExample) {
    return 'Для використання програми необхідна дійсна ліцензія. Потім введіть код клієнта в поле нижче (наприклад, musterverein) або повну адресу сервера (наприклад, $serverExample). Не маєте ліцензії або коду клієнта? Для отримання додаткової інформації натисніть на посилання на веб-сайт виробника нижче.';
  }

  @override
  String get manufacturerWebsite => 'Über uns';

  @override
  String get groupsHirarchieButton => 'Ієрархія';

  @override
  String get addChildGroupFirst => 'Нова підгрупа в ';

  @override
  String get hierarchyTemplatesViewTitle => 'Видимі шаблони протоколів';

  @override
  String get hierarchyTemplatesViewContent =>
      'Додані шаблони протоколів успадковуються підгрупою і, відповідно, можуть бути заповнені.';

  @override
  String get hierarchyTemplatesEvaluateTitle => 'Шаблони протоколів для оцінки';

  @override
  String get hierarchyTemplatesEvaluateContent =>
      'Підгрупа може оцінювати заповнені протоколи цих доданих шаблонів протоколів (лише в контексті цієї та всіх наступних підгруп).';

  @override
  String get groupIsArchived => 'Архівується';

  @override
  String get hideArchivedGroupsLabel => 'Приховати архівовані групи';

  @override
  String get hideHierarchyGroupsLabel =>
      'Приховати групи, видимі лише через ієрархію';

  @override
  String get hierarchyTemplateVisibleText => 'Спільний шаблон';

  @override
  String get hierarchyTemplatesApplyToBranchTooltip =>
      'Застосувати до всієї гілки';

  @override
  String get hierarchyTemplatesRemoveBranchConfirmTitle =>
      'Видалити шаблон з усієї гілки?';

  @override
  String hierarchyTemplatesRemoveBranchConfirmContent(int count) {
    return 'Це також видалить шаблон із $count підгруп. Продовжити?';
  }

  @override
  String get hierarchyTemplateAddButton => 'Додати';

  @override
  String get hierarchyTemplateRemoveButton => 'Видалити';

  @override
  String get hierarchyTemplatesNoneAvailable => 'Немає доступних шаблонів';

  @override
  String get archiveGroupError =>
      'Групу, яка має підгрупи, неможливо видалити!';

  @override
  String get archiveGroupConfirmationTitle => 'Видалити групу?';

  @override
  String archiveGroupConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other':
          ' У разі проблем, будь ласка, заповніть вебформу на сторінці $contact.',
    });
    return 'Група й надалі буде видимою як заархівована для користувачів з відповідними правами, але її більше не можна буде використовувати.$_temp0';
  }

  @override
  String get appUpdateNeeded => 'Потрібне оновлення';

  @override
  String get appUpdateMessage =>
      'Будь ласка, оновіть застосунок, щоб продовжити.';

  @override
  String get appUpdateButton => 'Оновити зараз';

  @override
  String get earlyAccessUpdateTitle => 'Доступна нова версія';

  @override
  String get earlyAccessUpdateMessage =>
      'Ваша організація бере участь у програмі раннього доступу HvO-Connect і отримує нові функції раніше за інших. Для вас уже готова нова версія, будь ласка, завантажте її тут.';

  @override
  String get earlyAccessUpdateHintIos =>
      'Для цього потрібен застосунок TestFlight.';

  @override
  String get earlyAccessUpdateHintAndroid =>
      'Будь ласка, увійдіть з тим обліковим записом Google, який ви використовуєте в Play Store.';

  @override
  String get earlyAccessUpdateButton => 'Завантажити нову версію';

  @override
  String get earlyAccessShowGuide => 'Показати інструкцію';

  @override
  String get earlyAccessBadgeLabel => 'Early Access';

  @override
  String get earlyAccessSheetTitle => 'Програма раннього доступу';

  @override
  String get earlyAccessSheetMessage =>
      'Ваша організація тестує нові версії HvO-Connect до їх офіційного випуску. Так ви отримуєте нові функції раніше. Іноді щось може ще працювати не ідеально. Ваші відгуки дуже нам допомагають.';

  @override
  String get earlyAccessGuideButton => 'Інструкція для вашого пристрою';

  @override
  String get earlyAccessMoreInfo => 'Більше про програму';

  @override
  String get earlyAccessDownloadLatest => 'Завантажити найновішу версію';

  @override
  String get copy => 'Копіювати';

  @override
  String get urlCopiedNotification => 'URL скопійовано в буфер обміну';

  @override
  String get urlCopiedNotificationFailed => 'Не вдалося скопіювати URL';

  @override
  String get existingGroupsTitle => 'Визначити існуючу групу як підгрупу';

  @override
  String get noExistingGroupsFailureInfo =>
      'Груп ще немає. Будь ласка, спочатку створіть нову групу.';

  @override
  String get successAddingExistingGroupToAnother =>
      'Групу успішно додано як підгрупу.';

  @override
  String get errorAddingExistingGroupToAnother =>
      'Не вдалося додати групу як підгрупу. Можливо, ця група вже має батьківську групу?';

  @override
  String get addExistingChildGroupToAnotherButton =>
      'Визначити вибрану групу як підгрупу';

  @override
  String get saveNewGroupButton => 'Створити нову групу';

  @override
  String get statisticsInfoDialog =>
      'Показана тут статистика базується на заповнених протоколах для вибраного шаблону. Відображаються лише протоколи в групах, до яких ти маєш доступ. Якщо в тебе є дозвіл read_child_group_statistics, також враховуються протоколи з підгруп. Проте цього можна уникнути, якщо позначити додатковий прапорець.';

  @override
  String get selectStartDateShort => 'Дата початку';

  @override
  String get selectEndDateShort => 'Дата завершення';

  @override
  String get selectStatus => 'Статус';

  @override
  String get selectGroupFilter => 'Група';

  @override
  String get selectProtocolFilter => 'Протокол';

  @override
  String get filterButtonLabel => 'Фільтр';

  @override
  String get filterSheetTitle => 'Фільтрувати протоколи';

  @override
  String get resetFiltersButtonLabel => 'Скинути';

  @override
  String get applyFiltersButtonLabel => 'Застосувати';

  @override
  String get onlyShowOwnGroups => 'Показувати лише журнали з моїх власних груп';

  @override
  String get errorShowingNotifications =>
      'Не вдалося завантажити налаштування сповіщень.';

  @override
  String get noAccountEmailFound =>
      'Для цього облікового запису не знайдено адресу електронної пошти.';

  @override
  String get errorSavingNotificationSettings =>
      'Не вдалося зберегти налаштування сповіщень.';

  @override
  String get notificationTitle => 'Сповіщення';

  @override
  String get notifyIfDeclinedText =>
      'Сповіщати мене, якщо один із моїх протоколів було відхилено';

  @override
  String get notifyIfApprovedText =>
      'Сповіщати мене, якщо один із моїх протоколів було схвалено';

  @override
  String get notifyIfTooLongDraftText =>
      'Сповіщати мене, якщо один із моїх протоколів занадто довго залишається у статусі чернетки';

  @override
  String get notificationInfoAgreement =>
      'Увімкнувши сповіщення, ви погоджуєтеся на надсилання електронних листів щодо вибраних подій.';

  @override
  String get diveraKeyLabel => 'Ключ доступу Divera 24/7';

  @override
  String get diveraKeyHelperText =>
      'Цей ключ дозволяє автоматично передавати дані тривоги до журналів. Його можна знайти в додатку Divera 24/7 у Адміністрування -> Налаштування -> API.';

  @override
  String get diveraImportButton => 'Імпортувати з Divera 24/7';

  @override
  String get diveraImportNoIdError =>
      'Будь ласка, спочатку введіть ID тривоги.';

  @override
  String get diveraImportSuccess => 'Дані успішно імпортовано з Divera.';

  @override
  String get diveraImportError => 'Помилка імпорту даних з Divera.';

  @override
  String get signatureEmptyError => 'Немає жодного підпису.';

  @override
  String get errorDecodingSignature => 'Помилка під час декодування підпису.';

  @override
  String get signatureTooLarge =>
      'Підпис занадто великий і займає надто багато пам’яті. Будь ласка, намалюйте його меншим.';

  @override
  String get alarmAutofillOptionId => 'ID тривоги';

  @override
  String get alarmWithIdNotFound =>
      'Не знайдено тривогу з цим ключем. Імпортовано дані останньої тривоги.';

  @override
  String get alarmAutofillOptionMessageText => 'Текст повідомлення';

  @override
  String get alarmAutofillOptionKeyword => 'Ключове слово';

  @override
  String get alarmAutofillOptionAlarmTime => 'Час тривоги';

  @override
  String get alarmAutofillOptionAddress => 'Адреса';

  @override
  String get alarmAutofillOptionPatientName => 'Ім’я пацієнта';

  @override
  String get alarmAutofillOptionVehicles => 'Транспорт';

  @override
  String get protocolTemplateFieldAlarmAutofillInfo =>
      'Це поле може автоматично імпортувати дані з Divera та Alamos.';

  @override
  String get protocolTemplateFieldExtraInfoAlarmAutofill =>
      'Примітка: автоматично заповнюватимуться лише поля, вибрані тут.';

  @override
  String get autoimportNoAlarmDataFound => 'Даних для імпорту не знайдено.';

  @override
  String get autoimportNotLoggedIn =>
      'Імпорт даних неможливий, жоден користувач не увійшов у систему.';

  @override
  String get autoimportNoProtocolWritePermissions =>
      'Імпорт даних неможливий, недостатньо прав для створення протоколів.';

  @override
  String get autoimportNoGroupsAvailableForTemplate =>
      'Імпорт даних неможливий, немає груп із правами на створення протоколів.';

  @override
  String get autoimportGroupSelectionError =>
      'Помилка під час вибору групи для імпорту даних.';

  @override
  String get autoimportAlarmDataImportedSuccessfully =>
      'Дані успішно імпортовано.';

  @override
  String get autoimportAlarmDataImportError => 'Помилка під час імпорту даних.';

  @override
  String get autoimportRecievedDataFromService => 'Імпорт даних з';

  @override
  String get autoimportNoTemplatesWithAlarmAutofillField =>
      'Імпорт даних неможливий, відсутній шаблон протоколу з полем для автоматичного заповнення.';

  @override
  String get autoimportTitleSelectTempateForImport =>
      'Виберіть шаблон для імпорту даних';

  @override
  String get autoimportContentChooseTemplate =>
      'Будь ласка, виберіть шаблон протоколу, для якого потрібно імпортувати дані:';

  @override
  String get hiorgSetupTitle => 'HiOrg ще не налаштований!';

  @override
  String hiorgSetupMessage(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '.',
      'other': ' або служби підтримки за адресою $contact.',
    });
    return 'Щоб зареєструватися через HiOrg, спочатку необхідно виконати налаштування. В ідеальному випадку це робиться через HiOrg-логін із сервісним обліковим записом і відповідним терміном дії токена. У разі виникнення питань звертайтеся до адміністратора$_temp0';
  }

  @override
  String get hiorgSetupSuccess => 'HiOrg успішно налаштовано';

  @override
  String get hiorgSetupFailed => 'Помилка конфігурації HiOrg';

  @override
  String get continueButton => 'Продовжити';

  @override
  String get hiOrgConfigTitle => 'Налаштувати групи HiOrg';

  @override
  String get hiOrgConfigInfo =>
      'За допомогою цього параметра можна відтворити логіку групових прав доступу HiOrg. Як і в HiOrg, у System -> Settings -> Groups/Employee list можна вибрати, які учасники групи не повинні бачити інших. Будь ласка, зверніть увагу, що ці налаштування потрібно виконати окремо. Імпортувати їх з HiOrg неможливо! Увага: якщо член належить до іншої групи, на яку це обмеження не поширюється, можна переглянути весь список членів.';

  @override
  String get hiOrgCannotSeeOtherGroups =>
      'Члени можуть бачити користувачів інших груп';

  @override
  String get hiOrgCannotSeeOtherGroupsLabel => 'Не може бачити інші групи';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel =>
      'Не може бачити інші групи навіть із розширеними правами доступу';

  @override
  String get hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Учасники не можуть бачити користувачів інших груп навіть із розширеними правами доступу';

  @override
  String get hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions =>
      'Учасники можуть бачити користувачів інших груп із розширеними правами доступу';

  @override
  String get hiOrgCanSeeOtherGroups =>
      'Члени можуть бачити користувачів інших груп';

  @override
  String get savedHiOrgDataSuccessfully => 'HiOrg успішно налаштовано';

  @override
  String get errorSavingHiOrgData => 'Помилка збереження даних';

  @override
  String get hiOrgConfigInfoLinkText => 'Документація HiOrg';

  @override
  String get noHiOrgDataAvailable =>
      'Відсутні дані з HiOrg, можливо, відсутні групові призначення користувачів у HiOrg?';

  @override
  String get protocolFillableFieldSingleUserDialogHiOrgInfoMessage =>
      'Користувачі, показані тут, визначаються правилами видимості груп HiOrg. Відображаються лише ті користувачі, які, згідно з HiOrg, видимі для вас. Якщо ви очікуєте, що тут буде показано більше користувачів, будь ласка, перевірте налаштування видимості груп у HiOrg та HvO-Connect.';

  @override
  String get hiOrgReconfigureTitle => 'Повторно налаштувати HiOrg';

  @override
  String get hiOrgReconfigureAcceptButton => 'Переналаштувати';

  @override
  String get hiOrgReconfigureContent =>
      'Ми надаємо можливість повторно налаштувати HiOrg у разі помилки. При цьому переважно повторно завантажуються всі групи та користувачі, а також їхні права доступу HiOrg. УВАГА: Це може виконати лише адміністратор із відповідними правами. Ми рекомендуємо використовувати той самий сервісний обліковий запис, що й на початку. Повторне налаштування HiOrg не потрібне, якщо змінилися лише призначення користувачів до груп. Це потрібно лише у разі проблем із поточною конфігурацією HiOrg.';

  @override
  String get hiOrgReconfigureContentButton =>
      'Перед продовженням, будь ласка, прочитай інформацію про повторне налаштування HiOrg (значок інформації). Після цього буде виконано вихід із системи. Переконайся, що жодні локальні протоколи не залишилися відкритими, інакше вони будуть втрачені!';

  @override
  String get hiOrgReconfigurationFailed =>
      'Повторне налаштування HiOrg не вдалося';

  @override
  String get odometerStatisticsTab => 'Одометр';

  @override
  String get odometerSelectVehicle => 'Вибрати транспортний засіб';

  @override
  String get odometerNoVehicles => 'У цьому шаблоні немає поля одометра.';

  @override
  String get odometerResultTitle => 'Статистика одометра';

  @override
  String get odometerVehicle => 'Транспортний засіб';

  @override
  String get odometerPeriod => 'Період';

  @override
  String get odometerTotalKm => 'Загальна відстань';

  @override
  String get odometerMonths => 'Місяці';

  @override
  String get odometerAvgPerMonth => 'Сер. за місяць';

  @override
  String get odometerCurrentKm => 'Поточний пробіг';

  @override
  String get loadingMessage => 'Ще трохи терпіння, це вже недовго';

  @override
  String get perfusorFieldDrug => 'Препарат';

  @override
  String get perfusorFieldRate => 'Швидкість';

  @override
  String get perfusorFieldRateUnit => 'Одиниця швидкості';

  @override
  String get perfusorFieldConcentration => 'Концентрація';

  @override
  String get perfusorFieldConcentrationUnit => 'Одиниця концентрації';

  @override
  String get perfusorFieldVolume => 'Загальний обсяг';

  @override
  String get perfusorFieldStart => 'Початок';

  @override
  String get perfusorFieldStop => 'Зупинка';

  @override
  String get perfusorFieldLabel => 'Перфузор';

  @override
  String get protocolTemplateFieldPerfusorInfo =>
      'Тут можна ввести дані для перфузора.';

  @override
  String get aidServicesFieldPatientName => 'Ім\'я пацієнта';

  @override
  String get aidServicesFieldTime => 'Час';

  @override
  String get aidServicesFieldAidDescription => 'Допомога';

  @override
  String get multipleAidServicesFieldLabel => 'Різні види допомоги';

  @override
  String get protocolTemplateFieldAidServicesInfo =>
      'Тут можна ввести дані щодо різних видів допомоги. Наприклад, щодо медичного обслуговування під час заходів.';

  @override
  String get permissionSystemExportDescription =>
      'Дозволяє експорт та імпорт системних даних (зашифровано).';

  @override
  String get systemExportPageTitle => 'Системний Експорт / Імпорт';

  @override
  String get systemExportBetaWarning =>
      'Бета-функція: ця функція ще знаходиться в розробці. Не використовуй її в робочому середовищі без попереднього резервного копіювання.';

  @override
  String get systemExportStartButton => 'Почати експорт';

  @override
  String get systemExportImportButton => 'Імпорт';

  @override
  String get systemExportStartDialogTitle => 'Створити новий експорт';

  @override
  String get systemExportKeyBannerInfo =>
      'Ключ шифрування передається виключно через додаток. Після завершення експорту відкрийте цей додаток на авторизованому пристрої, щоб розпочати завантаження.';

  @override
  String get systemExportScopeLabel => 'Обсяг';

  @override
  String get systemExportScopeAll => 'Все';

  @override
  String get systemExportScopeGroups => 'Тільки групи';

  @override
  String get systemExportDateRangeLabel => 'Діапазон дат (необов\'язково)';

  @override
  String get systemExportDateFrom => 'Від';

  @override
  String get systemExportDateTo => 'До';

  @override
  String get systemExportDateRangeError =>
      'Кінцева дата повинна бути пізніше початкової.';

  @override
  String get systemExportContentLabel => 'Вміст';

  @override
  String get systemExportIncludeTemplates => 'Включити шаблони';

  @override
  String get systemExportIncludeProtocols => 'Включити протоколи';

  @override
  String get systemExportStatusPending => 'Обробляється';

  @override
  String get systemExportStatusCompleted => 'Завершено';

  @override
  String get systemExportStatusFailed => 'Помилка';

  @override
  String get systemExportDownloadButton => 'Завантажити та розшифрувати';

  @override
  String get systemExportDownloadSuccess => 'Експорт успішно завантажено';

  @override
  String get systemExportSaveDialogTitle => 'Зберегти експорт як …';

  @override
  String get systemExportDeleteTitle => 'Видалити експорт';

  @override
  String systemExportDeleteConfirmation(String name) {
    return 'Ви хочете остаточно видалити експорт \"$name\"?';
  }

  @override
  String get systemExportDeletedSuccess => 'Експорт успішно видалено';

  @override
  String get systemExportStartedSuccess =>
      'Експорт розпочато – ви отримаєте електронний лист, коли він буде готовий.';

  @override
  String get systemExportEmpty => 'Немає доступних експортів';

  @override
  String get systemExportLoadError => 'Не вдалося завантажити експорти';

  @override
  String get systemExportErrorGeneric =>
      'Сталася помилка. Будь ласка, спробуйте ще раз.';

  @override
  String get systemImportDialogTitle => 'Системний імпорт';

  @override
  String get systemImportUseFileUpload => 'Завантажити файл';

  @override
  String get systemImportObjectNameLabel => 'Назва файлу експорту (objectName)';

  @override
  String get systemImportObjectNameRequired =>
      'Будь ласка, введіть назву файлу.';

  @override
  String get systemImportKeyLabel => 'AES-ключ (hex)';

  @override
  String get systemImportKeyRequired => 'Будь ласка, введіть AES-ключ.';

  @override
  String get systemImportKeyLengthError =>
      'Ключ повинен містити рівно 64 hex-символи.';

  @override
  String get systemImportKeyFormatError =>
      'Ключ може містити лише hex-символи (0–9, a–f).';

  @override
  String get systemImportKeyHint =>
      'Ключ зберігається лише в оперативній пам\'яті цього пристрою і ніколи не записується.';

  @override
  String get systemImportDropzoneHint => 'Натисніть, щоб вибрати файл .zip';

  @override
  String get systemImportDropzoneSubHint => 'Приймаються лише файли .zip';

  @override
  String get systemImportStartButton => 'Розпочати імпорт';

  @override
  String get systemImportInProgress => 'Імпорт виконується…';

  @override
  String get systemImportSuccess => 'Імпорт успішно завершено';

  @override
  String get cancelButton => 'Скасувати';

  @override
  String get deleteButton => 'Видалити';

  @override
  String get retryButton => 'Спробувати знову';

  @override
  String get templatesStillLoadingMessage =>
      'Шаблони протоколів ще завантажуються. Будь ласка, зачекайте трохи.';

  @override
  String get dateTimeFieldLabel => 'Дата та час';

  @override
  String get measurementTimeSeriesFieldLabel => 'Часові ряди вимірів';

  @override
  String get protocolTemplateFieldDateTimeInfo =>
      'Це поле використовується для запису дати і часу в один крок.';

  @override
  String get protocolTemplateFieldMeasurementTimeSeriesInfo =>
      'Це поле призначено для запису серії вимірів із часовими мітками. Можна додавати будь-яку кількість записів. Якщо доступна опція NIBP або IBP, окремі поля Sys і Dia автоматично приховуються під час введення, оскільки артеріальний тиск там уже фіксується в комбінованому вигляді.';

  @override
  String get protocolFillableFieldDateTimePlaceholder =>
      'Дата та час ще не вибрані';

  @override
  String get protocolFillableFieldDateTimeSetButton => 'Встановити дату та час';

  @override
  String get measurementTimeSeriesAddEntry => 'Додати запис';

  @override
  String get measurementTimeSeriesTimestamp => 'Часова мітка';

  @override
  String get measurementTimeSeriesType => 'Тип';

  @override
  String get measurementTimeSeriesValue => 'Значення';

  @override
  String get measurementTimeSeriesNoEntries => 'Немає записів';

  @override
  String get measurementFieldSys => 'Систолічний тиск (Sys)';

  @override
  String get measurementFieldDia => 'Діастолічний тиск (Dia)';

  @override
  String get backendQrScanButton => 'Сканувати QR-код';

  @override
  String get backendQrScannerTitle => 'Сканувати QR-код';

  @override
  String get backendQrScannerClose => 'Закрити сканер';

  @override
  String get backendQrScannerTorch => 'Ліхтарик';

  @override
  String get backendQrScannerSwitchCamera => 'Переключити камеру';

  @override
  String get backendQrScannerError => 'Помилка камери';

  @override
  String get backendQrPermissionDenied => 'Немає доступу до камери';

  @override
  String get backendQrPermissionDeniedBody =>
      'Будь ласка, надайте додатку доступ до камери в налаштуваннях пристрою.';

  @override
  String get backendQrResultTitle => 'QR-код розпізнано';

  @override
  String get backendQrResultUse => 'Застосувати';

  @override
  String get backendQrResultCopy => 'Копіювати';

  @override
  String get backendQrResultShare => 'Поділитися';

  @override
  String get backendQrResultOpen => 'Відкрити';

  @override
  String get backendQrResultRescan => 'Сканувати знову';

  @override
  String get serverQrShowTooltip => 'Показати QR-код';

  @override
  String get serverQrDialogCopyButton => 'Копіювати';

  @override
  String get serverQrDialogShareButton => 'Поділитися';

  @override
  String get serverQrDialogCloseButton => 'Закрити';

  @override
  String get licensesPageTitle => 'Ліцензії відкритого ПЗ';

  @override
  String get licensesProfileTileSubtitle =>
      'Використані бібліотеки та їхні ліцензії';

  @override
  String get licensesPageFallbackTooltip =>
      'Відкрити стандартну сторінку ліцензій';

  @override
  String get licensesPageLoading => 'Завантаження ліцензій …';

  @override
  String get licensesPageEmpty => 'Пакети не знайдено.';

  @override
  String get licensesPageSearchHint => 'Пошук пакету …';

  @override
  String get licensesPageSearchClear => 'Очистити пошук';

  @override
  String get licensesPageRetry => 'Спробувати ще раз';

  @override
  String licensesPageErrorLoading(Object error) {
    return 'Не вдалося завантажити ліцензії:\n$error';
  }

  @override
  String get licensesCopyButton => 'Копіювати';

  @override
  String get licensesShareButton => 'Поділитися';

  @override
  String licensesCopiedSnackbar(Object packageName) {
    return 'Ліцензію «$packageName» скопійовано.';
  }

  @override
  String licensesShareSubject(Object packageName) {
    return 'Ліцензія з відкритим кодом: $packageName';
  }

  @override
  String get injuryMapFieldLabel => 'Карта травм';

  @override
  String get protocolTemplateFieldInjuryMapInfo =>
      'Це поле дозволяє відмічати травми на карті тіла з необов\'язковим фото та описом.';

  @override
  String get injuryMapAddInjury => 'Додати травму';

  @override
  String get injuryMapFrontView => 'Спереду';

  @override
  String get injuryMapBackView => 'Ззаду';

  @override
  String get injuryMapDescriptionLabel => 'Опис';

  @override
  String get injuryMapPickCamera => 'Зробити фото';

  @override
  String get injuryMapPickGallery => 'З галереї';

  @override
  String get injuryMapNoEntries => 'Травм не зафіксовано';

  @override
  String get injuryMapTapToAdd =>
      'Натисніть на тіло, щоб додати травму. Натисніть маркер для видалення.';

  @override
  String get injuryMapDeleteTooltip => 'Видалити травму';

  @override
  String get injuryMapDeleteConfirm => 'Справді видалити цю травму?';

  @override
  String get injuryMapDeleteConfirmButton => 'Видалити';

  @override
  String get mandatoryFieldDeactivatedByRuleset =>
      'Обов’язкове поле деактивовано правилом';

  @override
  String get ruleset => 'Набір правил';

  @override
  String get addRule => 'Додати правило';

  @override
  String get createNewRuleset => 'Створити новий набір правил';

  @override
  String get rulesetSelectionMissing =>
      'Будь ласка, виберіть поле та дію для цільового поля';

  @override
  String get rulesetAddedSaveReminder =>
      'Набір правил додано. Не забудьте зберегти!';

  @override
  String get activeRulesets => 'Активні набори правил';

  @override
  String get noRulesetsCreated => 'Ще не створено жодного набору правил.';

  @override
  String get rulesetRemovedSaveReminder =>
      'Набір правил видалено. Не забудьте зберегти!';

  @override
  String get noSupportedFieldsForRuleset =>
      'Здається, немає полів, які підтримують цю функцію. Наразі підтримуються такі поля: прапорці.';

  @override
  String get triggerField => 'Поле-тригер';

  @override
  String get condition => 'Умова';

  @override
  String get checkboxIsActive => 'Прапорець активний';

  @override
  String get checkboxIsInactive => 'Прапорець неактивний';

  @override
  String get yesNoIsYes => 'Значення встановлено як Так';

  @override
  String get yesNoIsNo => 'Значення встановлено як Ні';

  @override
  String get deactivateMandatoryFieldsWhenConditionMatches =>
      'Якщо умову виконано, такі обов’язкові поля мають бути деактивовані:';

  @override
  String get doNotShowFieldsWhenConditionMatches =>
      'Якщо умова виконується, слід приховати такі поля:';

  @override
  String get showFieldsWhenConditionMatches =>
      'Якщо умова виконується, слід відобразити такі поля:';

  @override
  String get noTargetFieldsForRuleset =>
      'Для цього правила немає полів, які можна вибрати як цільові.';

  @override
  String get deactivateMandatoryFields => 'Вимкнути обов\'язкові поля';

  @override
  String get hideFields => 'Приховати поля';

  @override
  String get showFields => 'Показати поля';

  @override
  String get volumeInFieldLabel => 'Надходження рідини';

  @override
  String get volumeOutFieldLabel => 'Втрата рідини';

  @override
  String get protocolTemplateFieldVolumeInInfo =>
      'Це поле фіксує надходження рідини, такі як інфузії, болюси або оральне надходження. Можна додавати кілька записів.';

  @override
  String get protocolTemplateFieldVolumeOutInfo =>
      'Це поле фіксує втрату рідини, таку як сеча, дренаж або блювання. Можна додавати кілька записів.';

  @override
  String get entryType => 'Тип рідини';

  @override
  String get substanceLabel => 'Речовина';

  @override
  String get volumeLabel => 'Обсяг';

  @override
  String get rateLabel => 'Швидкість';

  @override
  String get concentrationLabel => 'Концентрація';

  @override
  String get unitLabel => 'Одиниця';

  @override
  String get noSelectionLabel => 'Не вибрано';

  @override
  String get editEntry => 'Редагувати запис';

  @override
  String get validationErrorMessage =>
      'Невалідний запис. Будь ласка, перевірте всі поля.';

  @override
  String get volumeEntryTypeOralIntake => 'Пероральне надходження';

  @override
  String get volumeEntryTypeInfusion => 'Інфузія';

  @override
  String get volumeEntryTypePerfusor => 'Шприцевий насос';

  @override
  String get volumeEntryTypeBolus => 'Болюс';

  @override
  String get volumeEntryTypeInjection => 'Інʼєкція';

  @override
  String get volumeEntryTypeTransfusion => 'Трансфузія';

  @override
  String get volumeEntryTypeFlush => 'Промивання';

  @override
  String get volumeEntryTypeUrine => 'Сеча';

  @override
  String get volumeEntryTypeBloodLoss => 'Крововтрата';

  @override
  String get volumeEntryTypeVomiting => 'Блювання';

  @override
  String get volumeEntryTypeDrainage => 'Дренаж';

  @override
  String get volumeEntryTypeStool => 'Стілець';

  @override
  String get volumeEntryTypeOther => 'Інше';

  @override
  String get templateMustHaveAtLeastOneGroup =>
      'Шаблон має бути призначений щонайменше до однієї групи. Він не буде збережений, доки не вибрано жодної групи.';

  @override
  String get sendTestEmailButton => 'Надіслати тестовий лист';

  @override
  String get testEmailSentSuccess => 'Тестовий лист успішно надіслано.';

  @override
  String get testEmailNoEmail =>
      'Електронна пошта не вказана. Будь ласка, спочатку збережіть налаштування.';

  @override
  String get testEmailSmtpError =>
      'Тестовий лист не вдалося надіслати (SMTP-помилка). Будь ласка, повідомте адміністратора сервера.';

  @override
  String get testEmailUnknownError =>
      'Тестовий лист не вдалося надіслати. Будь ласка, спробуйте ще раз.';

  @override
  String get mandatoryFieldsTitle => 'Обов’язкові поля';

  @override
  String get allMandatoryFieldsCompleted =>
      'Усі обов’язкові поля цієї категорії заповнено.';

  @override
  String get oneMandatoryFieldMissing =>
      'Ще не заповнено одне обов’язкове поле.';

  @override
  String get multipleMandatoryFieldsMissing =>
      'Ще не заповнено кілька обов’язкових полів.';

  @override
  String get categoryComplete => 'Категорію заповнено';

  @override
  String get nextMandatoryField => 'До наступного обов’язкового поля';

  @override
  String get csvIsBeingGenerated => 'CSV створюється …';

  @override
  String get downloadCsvButton => 'Завантажити CSV';

  @override
  String get safeCsvButton => 'Зберегти CSV';

  @override
  String get csvGenerationFailed =>
      'Не вдалося створити CSV. Спробуйте ще раз.';

  @override
  String get basisStatisticsTitle => 'Базова статистика';

  @override
  String get statisticsCsvSimplifiedHint =>
      'Показані тут значення спрощені через їхню складність. Для більш детального та розширеного аналізу скористайтеся експортом CSV. Наразі він доступний лише німецькою мовою.';

  @override
  String get statisticsCsvExtendedComingSoon =>
      'Розширена CSV-статистика для цього розділу перебуває в розробці.';

  @override
  String get importChooserTitle => 'Імпортувати шаблон';

  @override
  String get importFromFileOption => 'З файлу';

  @override
  String get importFromFileOptionSubtitle => 'Вибрати файл JSON з пристрою';

  @override
  String get importFromLibraryOption => 'З бібліотеки шаблонів';

  @override
  String get importFromLibraryOptionSubtitle =>
      'Вибрати з попередньо визначених шаблонів протоколів';

  @override
  String get predefinedTemplateLibraryTitle => 'Бібліотека шаблонів';

  @override
  String get predefinedTemplatesFetchError =>
      'Не вдалося завантажити попередньо визначені шаблони.';

  @override
  String get noPredefinedTemplatesMessage =>
      'Немає доступних попередньо визначених шаблонів.';

  @override
  String get categoryCount => 'Кількість категорій';

  @override
  String get predefinedTemplateDetailTitle => 'Попередній перегляд шаблону';

  @override
  String get noSchemaCategoriesMessage => 'Цей шаблон не містить категорій.';

  @override
  String get useThisTemplateButton => 'Використати шаблон';

  @override
  String get importPredefinedTemplateDialogTitle => 'Імпортувати шаблон';

  @override
  String get importTemplateGroupsHint =>
      'Виберіть групу(и), до якої буде належати новий шаблон.';

  @override
  String get templateImportedSuccessfully => 'Шаблон успішно імпортовано.';

  @override
  String get errorImportingPredefinedTemplate =>
      'Не вдалося імпортувати шаблон з бібліотеки.';

  @override
  String predefinedTemplateBadgeShort(String version) {
    return 'Системний шаблон · Версія: $version';
  }

  @override
  String get predefinedTemplateGenericBadge => 'На основі шаблону з бібліотеки';

  @override
  String get expertModeLabel => 'Режим експерта';

  @override
  String get expertModeWarningTitle => 'Увімкнути режим експерта?';

  @override
  String get expertModeWarningContent =>
      'У режимі експерта можна редагувати схему, мову, процес затвердження, дії, поля назви протоколу та групи. Зміни в схемі неможливо скасувати.';

  @override
  String get predefinedSettingsLockedInfo =>
      'Ці налаштування заблоковані, оскільки цей шаблон базується на шаблоні з бібліотеки. Увімкніть режим експерта на екрані редагування, щоб змінити їх.';

  @override
  String get categoryViewOnlyInfo =>
      'Тільки перегляд: увімкніть режим експерта, щоб редагувати цю категорію.';

  @override
  String get vehicleManagementButton => 'Керувати транспортом';

  @override
  String get vehicleManagementInfo =>
      'Тут можна створювати, редагувати та архівувати транспортні засоби цієї групи.';

  @override
  String get vehicleFahrzeugkennungLabel => 'Позначення транспортного засобу';

  @override
  String get vehicleKennzeichenLabel => 'Номерний знак';

  @override
  String get vehicleResponsibleUserLabel => 'Відповідальна особа';

  @override
  String get vehicleResponsibleUserNone => 'Без відповідальної особи';

  @override
  String get vehicleInitialOdometerLabel => 'Початковий пробіг (км)';

  @override
  String get vehicleCurrentOdometerLabel => 'Поточний пробіг';

  @override
  String get vehicleNextMonthEndCheckLabel => 'Термін щомісячної перевірки';

  @override
  String get vehicleLastMonthEndCheckLabel => 'Остання щомісячна перевірка';

  @override
  String get vehicleAddButton => 'Додати транспортний засіб';

  @override
  String get vehicleArchiveTooltip => 'Видалити транспортний засіб';

  @override
  String get vehicleCreateError => 'Не вдалося створити транспортний засіб.';

  @override
  String get vehicleSaveError => 'Не вдалося зберегти транспортний засіб.';

  @override
  String get vehicleArchiveError => 'Не вдалося видалити транспортний засіб.';

  @override
  String get vehicleLoadError => 'Не вдалося завантажити транспортні засоби.';

  @override
  String get vehicleEmptyState => 'У цій групі немає транспортних засобів.';

  @override
  String get vehicleArchiveConfirmationTitle => 'Видалити транспортний засіб?';

  @override
  String vehicleArchiveConfirmationContent(String contact) {
    String _temp0 = intl.Intl.selectLogic(contact, {
      'none': '',
      'other':
          ' Якщо виникнуть проблеми, скористайтеся контактною формою на $contact.',
    });
    return 'Цю дію неможливо скасувати самостійно.$_temp0';
  }

  @override
  String get vehicleSetDueDateButton => 'Встановити дату';

  @override
  String get vehicleClearDueDateButton => 'Очистити';

  @override
  String get vehicleNoDueDateSet => 'Не встановлено';

  @override
  String get vehicleFahrzeugkennungRequired =>
      'Позначення транспортного засобу обов\'язкове.';

  @override
  String get vehicleKennzeichenRequired => 'Номерний знак обов\'язковий.';

  @override
  String get vehicleMarkUnavailableTooltip =>
      'Позначити транспортний засіб як недоступний';

  @override
  String get vehicleMarkAvailableTooltip =>
      'Позначити транспортний засіб як знову доступний';

  @override
  String get vehicleUnavailableReasonDialogTitle =>
      'Позначити транспортний засіб як недоступний';

  @override
  String get vehicleUnavailableReasonDialogContent =>
      'Будь ласка, вкажіть причину, напр. \"У майстерні\".';

  @override
  String get vehicleUnavailableReasonHint => 'Причина';

  @override
  String get vehicleUnavailableReasonRequired => 'Причина обов\'язкова.';

  @override
  String get vehicleMarkAvailableConfirmationTitle =>
      'Знову зробити транспортний засіб доступним?';

  @override
  String get vehicleMarkAvailableConfirmationContent =>
      'Транспортний засіб буде знову позначено як доступний.';

  @override
  String get vehicleMarkUnavailableError =>
      'Не вдалося позначити транспортний засіб як недоступний.';

  @override
  String get vehicleMarkAvailableError =>
      'Не вдалося позначити транспортний засіб як доступний.';

  @override
  String get vehicleStatusAvailable => 'Доступний';

  @override
  String get vehicleStatusUnavailable => 'Недоступний';

  @override
  String get vehicleSharedWithSubgroupsLabel => 'Надати доступ підгрупам';

  @override
  String get vehicleSharedWithSubgroupsHint =>
      'Транспортний засіб також буде видимий у всіх підгрупах і доступний у журналі поїздок.';

  @override
  String get vehicleInheritedBadge => 'Успадковано';

  @override
  String get vehicleInheritedTooltip => 'Транспортний засіб батьківської групи';

  @override
  String get vehicleUnavailableSinceLabel => 'Недоступний з';

  @override
  String get vehicleUnavailableReasonLabel => 'Причина';

  @override
  String get vehicleTripFieldLabel => 'Запис у дорожньому журналі';

  @override
  String get protocolTemplateFieldVehicleTripInfo =>
      'Це поле фіксує поїздку на транспортному засобі групи: транспортний засіб, пробіг, період використання, мету, а також водія/пасажира. УВАГА: це поле завжди обов\'язкове.';

  @override
  String get vehicleTripVehicleLabel => 'Транспортний засіб';

  @override
  String get vehicleTripSelectVehicleButton => 'Вибрати транспортний засіб';

  @override
  String get vehicleTripChangeVehicleButton => 'Змінити транспортний засіб';

  @override
  String get vehicleTripNoVehicleSelected => 'Транспортний засіб не вибрано';

  @override
  String get vehicleTripNoVehiclesAvailable =>
      'У цій групі немає транспортних засобів.';

  @override
  String get vehicleTripOdometerRefreshError =>
      'Не вдалося завантажити поточний показник одометра, використано останнє відоме значення.';

  @override
  String get vehicleTripOdometerMayBeStaleWarning =>
      'Взято з офлайн-кешу - можливо застаріле, перевірте показник одометра.';

  @override
  String get vehicleTripSelectVehicleDialogTitle =>
      'Вибрати транспортний засіб';

  @override
  String get vehicleTripStartLabel => 'Пробіг на початку';

  @override
  String get vehicleTripEndLabel => 'Пробіг наприкінці';

  @override
  String get vehicleTripUsageStartLabel => 'Використання з';

  @override
  String get vehicleTripUsageEndLabel => 'Використання до';

  @override
  String get vehicleTripUsagePeriodInvalid =>
      'Закінчення використання повинно бути пізніше за початок використання.';

  @override
  String get vehicleTripPurposeLabel => 'Мета поїздки';

  @override
  String get vehicleTripPresetPurposes => 'Задати цілі';

  @override
  String get vehicleTripPresetPurposesInfo =>
      'Під час заповнення можна вибрати лише одну з цих цілей, без вільного тексту.';

  @override
  String vehicleTripPurposeNoLongerAvailable(String purpose) {
    return 'Попередня мета «$purpose» більше не передбачена. Будь ласка, виберіть мету.';
  }

  @override
  String get protocolTemplateFieldsOptionEmptyError =>
      'Опція не може бути порожньою';

  @override
  String get protocolTemplateFieldsOptionDuplicateError =>
      'Така опція вже існує';

  @override
  String get vehicleTripDriverLabel => 'Водій';

  @override
  String get vehicleTripCoDriverLabel => 'Пасажир (необов\'язково)';

  @override
  String get vehicleTripSelectDriverButton => 'Вибрати водія';

  @override
  String get vehicleTripSelectCoDriverButton => 'Додати пасажира';

  @override
  String get vehicleTripSelectDriverDialogTitle => 'Вибрати водія';

  @override
  String get vehicleTripSelectCoDriverDialogTitle => 'Вибрати пасажира';

  @override
  String get vehicleTripPersonPickerInfo =>
      'Виберіть учасника групи зі списку або введіть ім\'я нижче, наприклад для осіб без облікового запису.';

  @override
  String get vehicleTripPersonPickerFreeTextLabel => 'Ввести ім\'я вручну';

  @override
  String get vehicleTripUseFreeTextNameButton => 'Застосувати';

  @override
  String get vehicleTripNotSpecified => 'Не вказано';

  @override
  String get deprecatedFieldBadge => 'Застаріле';

  @override
  String get deprecatedOdometerTooltip =>
      'Це поле застаріле. Будь ласка, використовуйте замість нього поле дорожнього журналу.';

  @override
  String get newFieldBadge => 'Новий';

  @override
  String get vehicleTripCsvExportTab => 'Експорт дорожнього журналу';

  @override
  String get vehicleTripCsvExportInfo =>
      'Експортувати дорожній журнал у форматі CSV – виберіть групу та період.';

  @override
  String get vehicleTripSelectGroupInfo =>
      'Виберіть групу, щоб налаштувати експорт.';

  @override
  String get vehicleTripCsvExportDialogInfo =>
      'Експорт містить ZIP-архів з окремою папкою для кожної групи. У кожній папці для кожного транспортного засобу створюється окремий CSV-файл із поточним пробігом, загальним пробігом за період, кількістю поїздок та середнім показником за місяць, а також рядок для кожної поїздки (період, водій, пасажир, мета, пробіг на початку/в кінці, пройдені кілометри). Транспортні засоби без поїздок за період також отримують CSV-файл, який показує відсутність активності.';

  @override
  String get selectGroupButton => 'Вибрати групу';

  @override
  String get newVehicleTripCsvExportTooltip =>
      'Нове: експорт дорожнього журналу у форматі CSV.';

  @override
  String get helperHoursCsvExportTab => 'Години помічників';

  @override
  String get helperHoursCsvExportInfo =>
      'Підсумовує години з поля годин помічників за всіма протоколами.';

  @override
  String get newHelperHoursCsvExportTooltip =>
      'Нове: години помічників як CSV.';

  @override
  String get helperHoursInfo =>
      'Для кожного запису помічника (з – до) поля годин помічників тривалість підсумовується за всіма протоколами. CSV-експорт містить для кожної групи, що заповнює, файл із загальною кількістю годин помічників, кількістю різних помічників, годинами на помічника та списком усіх записів. Неповні записи не враховуються та позначаються там.';

  @override
  String get helperHoursNoField =>
      'Цей шаблон не містить поля годин помічників.';

  @override
  String get helperHoursFieldLabel => 'Поле для оцінки';

  @override
  String get fieldSumCsvExportTab => 'Статистика сум';

  @override
  String get fieldSumCsvExportInfo =>
      'Підсумовує числа з текстового поля в усіх протоколах.';

  @override
  String get fieldSumFieldHint =>
      'Працює лише для текстових полів, у які вводяться числа. Значення, які не є числом, не враховуються та позначаються в CSV.';

  @override
  String get newFieldSumCsvExportTooltip =>
      'Нове: підсумовування чисел із текстових полів у форматі CSV.';

  @override
  String get fieldSumInfo =>
      'Підсумовує число, внесене у вибране текстове поле кожного протоколу, – наприклад, години допомоги. Експорт CSV містить для кожної групи, що заповнює, окремий файл із сумою, мінімумом, максимумом, середнім значенням і медіаною, а також список усіх протоколів. Значення, які не є числом, не враховуються та позначаються там.';

  @override
  String get statsBasicSubtitle =>
      'Скільки протоколів шаблону було заповнено за період.';

  @override
  String get statsBasicInfo =>
      'Підраховує протоколи вибраного шаблону за період і показує загальну кількість, середнє значення, найактивніший день тижня та розподіл за тиждень.';

  @override
  String get statsFieldAnalysisSubtitle =>
      'Які значення і як часто вносилися в поле.';

  @override
  String get statsFieldAnalysisInfo =>
      'Аналізує одне поле вибраного шаблону: як часто вносилося кожне значення та як протоколи розподіляються за місяцями. Можна вибрати також поля з попередніх версій шаблону.';

  @override
  String get statsComparisonSubtitle => 'Порівнює два періоди шаблону.';

  @override
  String get statsComparisonInfo =>
      'Виберіть два періоди, щоб порівняти кількість і розподіл протоколів вибраного шаблону.';

  @override
  String get statsFieldValuesSubtitle =>
      'Знаходить протоколи, у яких поле має певне значення.';

  @override
  String get statsFieldValuesInfo =>
      'Виберіть поле та значення, щоб знайти всі протоколи вибраного шаблону, у яких внесено це значення. Період необов\'язковий.';

  @override
  String get statsFieldCardTitle => 'Поле';

  @override
  String get statisticsCsvGermanOnly =>
      'Наразі експорт CSV доступний лише німецькою мовою.';

  @override
  String get statisticsCsvComingSoonChip => 'CSV незабаром';

  @override
  String get durationCsvExportTab => 'Статистика тривалості';

  @override
  String get durationCsvExportInfo =>
      'Обчислює тривалість між двома моментами часу з полів протоколу, напр. від статусу 3 до статусу 4.';

  @override
  String get durationInfo =>
      'Для початку і кінця виберіть, з якого поля береться час і з якого поля – дата. Експорт CSV містить для кожної групи, що заповнює, окремий файл із сумою, мінімумом, максимумом, середнім значенням і медіаною, а також список усіх протоколів. Протоколи з відсутніми значеннями не враховуються та позначаються там.';

  @override
  String get durationMidnightInfo =>
      'Якщо початок і кінець беруть дату з одного й того самого поля, а час кінця раніший за час початку, кінець припадає на наступний день (виклик через північ) – наприклад, початок о 23:55 і кінець о 02:10 дає 2:15 год. Для різних полів дати значення використовуються так, як їх внесено; якщо кінець тоді раніше за початок, протокол не враховується.';

  @override
  String get durationDifferentDateFieldsHint =>
      'Початок і кінець беруть дату з різних полів. Якщо кінець тоді раніше за початок – наприклад, тривога о 23:50 і статус 4 о 00:10, але з датою попереднього дня, – протокол не враховується. Виберіть для початку і кінця одне й те саме поле дати, щоб виклики через північ автоматично обчислювалися правильно.';

  @override
  String get newDurationCsvExportTooltip =>
      'Нове: оцінити тривалість між двома моментами часу у форматі CSV.';

  @override
  String get durationBeginTitle => 'Початок';

  @override
  String get durationEndTitle => 'Кінець';

  @override
  String get durationTimeFromLabel => 'Час із';

  @override
  String get durationStatusLabel => 'Статус';

  @override
  String get durationDateFromLabel => 'Дата з';

  @override
  String get durationSelectFieldHint => 'Вибрати поле';

  @override
  String get durationSelectStatusHint => 'Вибрати статус';

  @override
  String durationDateOfStatusTimes(String field) {
    return '$field (дата)';
  }

  @override
  String durationDateOfAlarm(String field) {
    return '$field (дата часу тривоги)';
  }

  @override
  String get durationNoTimeFields =>
      'Цей шаблон не містить полів, з яких можна прочитати час.';

  @override
  String get fieldAnalysisNoFields =>
      'Цей шаблон не містить полів, які можна проаналізувати.';

  @override
  String get fieldSumNoFields => 'Цей шаблон не містить текстових полів.';

  @override
  String get valueSearchNoFields => 'Цей шаблон не містить полів для пошуку.';

  @override
  String get multipleHelperHoursFieldLabel => 'Години допомоги';

  @override
  String get protocolTemplateFieldMultipleHelperHoursInfo =>
      'Тут можна фіксувати години допомоги: для кожного помічника ім\'я (за бажанням обране із системи), а також початок і кінець зміни. Структура фіксована і не може бути змінена.';

  @override
  String get helperHoursHelperNameLabel => 'Помічник';

  @override
  String get helperHoursSelectPersonButton => 'Вибрати помічника';

  @override
  String get helperHoursSelectPersonDialogTitle => 'Вибрати помічника';

  @override
  String get helperHoursStartLabel => 'Початок';

  @override
  String get helperHoursEndLabel => 'Кінець';

  @override
  String get helperHoursEntryDialogTitle => 'Запис годин допомоги';

  @override
  String get helperHoursIncompleteEntryError =>
      'Будь ласка, заповніть помічника, початок і кінець повністю.';

  @override
  String get statusTimesFieldLabel => 'Часи статусів';

  @override
  String get protocolTemplateFieldStatusTimesInfo =>
      'Це поле фіксує часи статусів виклику. Наступні 5 часів завжди присутні і не можуть бути вимкнені:';

  @override
  String get statusTimesOptionAlarmzeit => 'Час тривоги';

  @override
  String get statusTimesOptionDatum => 'Дата';

  @override
  String get statusTimesLabelStatus3 => 'Передача';

  @override
  String get statusTimesLabelStatus4 => 'Місце виклику';

  @override
  String get statusTimesLabelStatus7 => 'Транспортування';

  @override
  String get statusTimesLabelStatus8 => 'Місце призначення';

  @override
  String get statusTimesLabelEinsatzende => 'Завершення виклику';

  @override
  String get statusTimesReducedMandatoryNotice =>
      'Передача, місце виклику, транспортування, місце призначення та завершення виклику є необов\'язковими';

  @override
  String get statusTimesOverlapWarning =>
      'Цей час збігається з іншим часом статусу - будь ласка, перевірте.';

  @override
  String get statusTimesClearEntryTooltip => 'Очистити запис';

  @override
  String get statusTimesManualEntryTooltip => 'Ввести вручну';

  @override
  String get statusTimesConfirmEntryTooltip => 'Підтвердити';

  @override
  String get statusTimesExtraStaysMandatoryNotice =>
      'Увага: якщо активовано час тривоги та/або дату, вони залишаються обов\'язковими навіть при вимкненій обов\'язковості (наприклад, у разі скасування виклику).';

  @override
  String get helperHoursEndBeforeStartError =>
      'Кінець має бути пізніше початку.';

  @override
  String get templateSettingsAllowSharingLabel => 'Дозволити поширення';

  @override
  String get templateSettingsAllowSharingInfo =>
      'Затверджені протоколи цього шаблону можна передавати третім особам, наприклад лікарням, за допомогою обмеженого в часі посилання з кодом доступу.';

  @override
  String get shareProtocol => 'Поділитися протоколом';

  @override
  String shareIntro(int minutes, int downloads) {
    return 'Створює ідентифікатор і код доступу. Протокол можна завантажити як PDF протягом $minutes хв, щонайбільше $downloads разів.';
  }

  @override
  String get shareCreate => 'Створити доступ';

  @override
  String get shareCreateAnother => 'Створити ще один доступ';

  @override
  String get shareIdentifierLabel => 'Ідентифікатор';

  @override
  String get shareCodeLabel => 'Код доступу';

  @override
  String get shareLinkLabel => 'Адреса для отримання';

  @override
  String get shareCopy => 'Копіювати';

  @override
  String get shareCopied => 'Скопійовано';

  @override
  String get shareCodeSeparateHint =>
      'Передайте код доступу окремо від адреси, наприклад телефоном.';

  @override
  String get shareCodeUnavailable =>
      'Код доступу відображається лише на пристрої, який створив доступ. Скасуйте цей доступ і за потреби створіть новий.';

  @override
  String get shareShowQr => 'Показати QR-код';

  @override
  String get shareHideQr => 'Сховати QR-код';

  @override
  String get shareQrHint =>
      'QR-код містить лише адресу. Код доступу все одно потрібен.';

  @override
  String shareExpiresIn(String time) {
    return 'Спливає через $time';
  }

  @override
  String shareRemainingDownloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Залишилось $count завантажень',
      one: 'Залишилось 1 завантаження',
      zero: 'Завантажень не залишилось',
    );
    return '$_temp0';
  }

  @override
  String get shareRevoke => 'Скасувати';

  @override
  String get shareRevoked => 'Доступ скасовано';

  @override
  String get shareClose => 'Закрити';

  @override
  String get shareErrorDisabled => 'Поширення не ввімкнено в цій системі.';

  @override
  String get shareErrorNotAllowed =>
      'Для шаблону цього протоколу поширення не дозволено.';

  @override
  String get shareErrorNotApproved =>
      'Ділитися можна лише затвердженими протоколами.';

  @override
  String get shareErrorTooMany =>
      'Для цього протоколу вже забагато активних доступів. Скасуйте один, щоб створити новий.';

  @override
  String get shareErrorPdfUnavailable =>
      'Підписаний PDF цього протоколу недоступний.';

  @override
  String get shareErrorForbidden => 'Вам не дозволено ділитися цим протоколом.';

  @override
  String get shareErrorNetwork =>
      'Немає зв\'язку із сервером. Спробуйте пізніше.';

  @override
  String get shareErrorUnknown => 'Не вдалося створити доступ.';

  @override
  String get glasgowComaScaleFieldLabel => 'Шкала коми Глазго (GCS)';

  @override
  String get protocolTemplateFieldGlasgowComaScaleInfo =>
      'Це поле фіксує динаміку оцінок за GCS у різні моменти часу. Кожна оцінка складається з очей, мовної та рухової відповіді, сума обчислюється автоматично. У PDF динаміка відображається як діаграма й таблиця. Структура фіксована і не може бути змінена.';

  @override
  String get gcsAddAssessment => 'Додати оцінку';

  @override
  String get gcsAssessmentDialogTitle => 'Оцінка за GCS';

  @override
  String get gcsNoAssessments => 'Оцінок ще немає';

  @override
  String get gcsTimestamp => 'Час';

  @override
  String get gcsSum => 'Сума';

  @override
  String get gcsShowPediatric => 'Показати PGCS';

  @override
  String get gcsShowPediatricHint =>
      'Педіатрична шкала коми Глазго для дітей до 3 років. Змінює лише тексти описів, бали та сума залишаються незмінними.';

  @override
  String get gcsEyeTitle => 'Відкривання очей';

  @override
  String get gcsEyeTitlePediatric => 'Відкривання очей';

  @override
  String get gcsVerbalTitle => 'Найкраща мовна відповідь';

  @override
  String get gcsMotorTitle => 'Найкраща рухова відповідь';

  @override
  String get gcsInvalidEntry =>
      'Неповна або недійсна оцінка – будь ласка, відредагуйте або видаліть її.';

  @override
  String get gcsEye4 => 'Спонтанно';

  @override
  String get gcsEye3 => 'На звернення';

  @override
  String get gcsEye2 => 'На больовий подразник';

  @override
  String get gcsEye1 => 'Не відкриває очі';

  @override
  String get gcsEyeC =>
      'неможливо оцінити (очі закриті, напр. через набряк або пов\'язку)';

  @override
  String get gcsVerbal5 => 'підтримує розмову, орієнтований';

  @override
  String get gcsVerbal4 => 'підтримує розмову, дезорієнтований';

  @override
  String get gcsVerbal3 => 'окремі слова («словесна окрошка»)';

  @override
  String get gcsVerbal2 => 'незрозумілі звуки';

  @override
  String get gcsVerbal1 => 'відсутня мовна відповідь';

  @override
  String get gcsVerbalT =>
      'неможливо оцінити (інтубований або трахеостомований)';

  @override
  String get gcsMotor6 => 'Виконує команди';

  @override
  String get gcsMotor5 => 'цілеспрямований рух на больовий подразник';

  @override
  String get gcsMotor4 => 'нецілеспрямований рух на больовий подразник';

  @override
  String get gcsMotor3 => 'згинальні синергії';

  @override
  String get gcsMotor2 => 'розгинальні синергії';

  @override
  String get gcsMotor1 => 'відсутня рухова реакція';

  @override
  String get gcsPedEye3 => 'На гучне звернення';

  @override
  String get gcsPedEye1 => 'Очі не відкриває';

  @override
  String get gcsPedVerbal5 => 'підтримує розмову, скоординована розмова';

  @override
  String get gcsPedVerbal4 => 'белькотіння, лепет';

  @override
  String get gcsPedVerbal3 => 'плач, але можна заспокоїти';

  @override
  String get gcsPedVerbal2 => 'плач, неможливо заспокоїти';

  @override
  String get gcsPedVerbal1 => 'відсутня мовна реакція';

  @override
  String get gcsPedMotor6 => 'Спонтанні рухи';

  @override
  String get gcsIncompleteEntryError =>
      'Будь ласка, оберіть очі, мовну та рухову відповідь.';

  @override
  String get ventilationFieldLabel => 'Штучна вентиляція легень (ШВЛ)';

  @override
  String get protocolTemplateFieldVentilationInfo =>
      'Це поле фіксує хід налаштувань апарата ШВЛ. Створіть режими так, як вони називаються на ваших апаратах, і виберіть для кожного режиму параметри, що фіксуються. Одиниці та межі задані фіксовано. У PDF хід відображається як таблиця.';

  @override
  String get ventilationPinspHint =>
      'Pinsp абсолютний і ΔPinsp понад PEEP взаємовиключні в межах режиму – залежно від того, як апарат задає тиск вдиху.';

  @override
  String get ventilationGroupTiming => 'Частота та час';

  @override
  String get ventilationGroupVolume => 'Об\'єм та потік';

  @override
  String get ventilationGroupPressure => 'Тиск';

  @override
  String get ventilationGroupOxygen => 'Кисень';

  @override
  String get ventilationGroupHfo => 'Високочастотна (HFO)';

  @override
  String get ventilationModeName => 'Назва режиму (як на апараті)';

  @override
  String get ventilationAddMode => 'Додати режим';

  @override
  String get ventilationApplyDevicePreset => 'Перенести режими з апарата';

  @override
  String get ventilationDevicePresetTitle => 'Виберіть шаблон апарата';

  @override
  String get ventilationDevicePresetInfo =>
      'Режими буде додано, після цього їх можна довільно змінювати. Уже наявні назви режимів пропускаються.';

  @override
  String get ventilationDeleteModeTitle => 'Видалити режим?';

  @override
  String get ventilationDeleteModeContent =>
      'Режим і вибрані для нього параметри буде видалено з шаблону.';

  @override
  String get ventilationNoModesError => 'Потрібен щонайменше один режим.';

  @override
  String get ventilationModeEmptyNameError =>
      'Будь ласка, введіть назву режиму.';

  @override
  String get ventilationModeDuplicateNameError =>
      'Ця назва режиму вже використовується.';

  @override
  String get ventilationModeNoParametersError =>
      'Будь ласка, виберіть щонайменше один параметр.';

  @override
  String get ventilationModeInvalidParametersError =>
      'Недійсний вибір параметрів, будь ласка, перевірте.';

  @override
  String get ventilationAddSetting => 'Додати налаштування';

  @override
  String get ventilationSettingDialogTitle => 'Налаштування ШВЛ';

  @override
  String get ventilationNoSettings => 'Налаштувань ще немає';

  @override
  String get ventilationTimestamp => 'Час';

  @override
  String get ventilationMode => 'Режим';

  @override
  String get ventilationSelectModeHint => 'Спочатку виберіть режим.';

  @override
  String get ventilationUseLastSetting => 'Перенести останнє налаштування';

  @override
  String get ventilationApply => 'Застосувати';

  @override
  String get ventilationInvalidEntry =>
      'Недійсний запис (напр. режиму більше немає в шаблоні) – будь ласка, відредагуйте або видаліть.';

  @override
  String get ventilationModeRequiredError => 'Будь ласка, виберіть режим.';

  @override
  String get ventilationInvalidValuesError =>
      'Будь ласка, виправте позначені значення.';

  @override
  String get ventilationIeFormatHint => 'Формат a:b, напр. 1:2 або 1:1,5';

  @override
  String ventilationModeMissingFromTemplate(String mode) {
    return 'Попереднього режиму «$mode» більше немає в шаблоні. Будь ласка, виберіть режим.';
  }

  @override
  String get ventilationVtConfirmTitle => 'Vt менше 1 мл';

  @override
  String ventilationVtConfirmContent(String value) {
    return 'Чи справді $value у мл? Деякі апарати показують Vt у літрах (тоді вводьте, напр., 450 замість 0,45). У недоношених немовлят значення менше 1 мл можливі.';
  }

  @override
  String get ventilationVtConfirmKeep => 'Так, значення в мл';

  @override
  String get ventilationVtConfirmCorrect => 'Виправити';

  @override
  String get ventParamAf => 'AF (частота дихання)';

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
  String get ventParamPinsp => 'Pinsp абсолютний (P high, IPAP)';

  @override
  String get ventParamDeltaPinsp => 'ΔPinsp понад PEEP (ΔPcontrol)';

  @override
  String get ventParamDeltaPsupp => 'ΔPsupp понад PEEP (ASB, PS)';

  @override
  String get ventParamPmax => 'Pmax (Plimit, Paw high)';

  @override
  String get ventParamFlow => 'Потік (Flow)';

  @override
  String get ventParamFhf => 'fHF (частота HFO)';

  @override
  String get ventParamAmplitude => 'Амплітуда (HFO)';

  @override
  String get ventParamMap => 'MAP (середній тиск)';

  @override
  String get vascularAccessFieldLabel => 'Судинні доступи';

  @override
  String get protocolTemplateFieldVascularAccessInfo =>
      'Це поле фіксує всі встановлені судинні доступи, один запис на доступ. Типи доступів, локалізації та межі беруться з фіксованого каталогу. У PDF доступи відображаються як таблиця.';

  @override
  String get vascularAccessAllowedTypesTitle => 'Доступні типи доступів';

  @override
  String get vascularAccessAllowedTypesHint =>
      'Без вибору пропонуються всі типи доступів.';

  @override
  String get vascularAccessCatalogMissing =>
      'Каталог судинних доступів ще не завантажено на цей пристрій. Він завантажиться автоматично, щойно огляд протоколів буде відкрито онлайн.';

  @override
  String get vascularAccessAdd => 'Додати доступ';

  @override
  String get vascularAccessDialogTitle => 'Судинний доступ';

  @override
  String get vascularAccessNone => 'Доступи ще не задокументовано';

  @override
  String get vascularAccessInvalidEntry =>
      'Недійсний запис – будь ласка, відредагуйте або видаліть.';

  @override
  String get vascularAccessUnknownType => 'Невідомий тип доступу';

  @override
  String get vascularAccessUnknownLocation => 'Невідома локалізація';

  @override
  String get vascularAccessSide => 'Сторона';

  @override
  String get vascularAccessFunctioningLumens => 'з них робочих';

  @override
  String get vascularAccessNow => 'Зараз';

  @override
  String get vascularAccessPlacedNotSet => 'не вказано';

  @override
  String get vascularAccessApply => 'Застосувати';

  @override
  String get vascularAccessTypeLocationRequired =>
      'Будь ласка, виберіть тип доступу та локалізацію.';

  @override
  String get vascularAccessInvalidValues =>
      'Будь ласка, виправте позначені значення.';

  @override
  String get vascularAccessFunctioningTooHigh =>
      'Не може перевищувати кількість просвітів.';

  @override
  String get vascularAccessSelectTypeHint => 'Спочатку виберіть тип доступу.';

  @override
  String get vascularAccessChange => 'Змінити';

  @override
  String get vascularAccessAllowAllTypes => 'Дозволити всі типи доступу';

  @override
  String get vascularAccessGroupVenous => 'Венозні';

  @override
  String get vascularAccessGroupArterial => 'Артеріальні';

  @override
  String get vascularAccessGroupOther => 'Інші';

  @override
  String get vascularAccessTypePvc => 'Периферичний венозний катетер';

  @override
  String get vascularAccessTypeMidline => 'Мідлайн-катетер';

  @override
  String get vascularAccessTypeIo => 'Внутрішньокістковий доступ';

  @override
  String get vascularAccessTypeArterial => 'Артеріальний катетер';

  @override
  String get vascularAccessTypeCvc => 'Центральний венозний катетер';

  @override
  String get vascularAccessTypePicc => 'PICC';

  @override
  String get vascularAccessTypeDialysis => 'Катетер для діалізу';

  @override
  String get vascularAccessTypePort => 'Імплантований порт';

  @override
  String get vascularAccessTypeVenousSheath =>
      'Венозний інтродʼюсер / катетер для швидкої інфузії';

  @override
  String get vascularAccessTypeArterialSheath => 'Артеріальний інтродʼюсер';

  @override
  String get vascularAccessTypeUvc => 'Пупковий венозний катетер';

  @override
  String get vascularAccessTypeUac => 'Пупковий артеріальний катетер';

  @override
  String get vascularAccessLocationDorsalHand => 'Тильна поверхня кисті';

  @override
  String get vascularAccessLocationForearm => 'Передпліччя';

  @override
  String get vascularAccessLocationAntecubital => 'Ліктьова ямка';

  @override
  String get vascularAccessLocationUpperArm => 'Плече';

  @override
  String get vascularAccessLocationDorsalFoot => 'Тильна поверхня стопи';

  @override
  String get vascularAccessLocationGreatSaphenousVein =>
      'Велика підшкірна вена';

  @override
  String get vascularAccessLocationExternalJugularVein =>
      'Зовнішня яремна вена';

  @override
  String get vascularAccessLocationScalpVein =>
      'Вена волосистої частини голови';

  @override
  String get vascularAccessLocationBasilicVein =>
      'Медіальна підшкірна вена руки';

  @override
  String get vascularAccessLocationCephalicVein =>
      'Латеральна підшкірна вена руки';

  @override
  String get vascularAccessLocationBrachialVein => 'Плечова вена';

  @override
  String get vascularAccessLocationAxillaryVein => 'Пахвова вена';

  @override
  String get vascularAccessLocationPoplitealVein => 'Підколінна вена';

  @override
  String get vascularAccessLocationInternalJugularVein =>
      'Внутрішня яремна вена';

  @override
  String get vascularAccessLocationSubclavianVein => 'Підключична вена';

  @override
  String get vascularAccessLocationFemoralVein => 'Стегнова вена';

  @override
  String get vascularAccessLocationBrachiocephalicVein => 'Плечоголовна вена';

  @override
  String get vascularAccessLocationProximalTibia =>
      'Проксимальний відділ великогомілкової кістки';

  @override
  String get vascularAccessLocationDistalTibia =>
      'Дистальний відділ великогомілкової кістки';

  @override
  String get vascularAccessLocationProximalHumerus =>
      'Проксимальний відділ плечової кістки';

  @override
  String get vascularAccessLocationDistalFemur =>
      'Дистальний відділ стегнової кістки';

  @override
  String get vascularAccessLocationIliacCrest => 'Клубовий гребінь';

  @override
  String get vascularAccessLocationSternum => 'Груднина';

  @override
  String get vascularAccessLocationRadialArtery => 'Променева артерія';

  @override
  String get vascularAccessLocationUlnarArtery => 'Ліктьова артерія';

  @override
  String get vascularAccessLocationBrachialArtery => 'Плечова артерія';

  @override
  String get vascularAccessLocationAxillaryArtery => 'Пахвова артерія';

  @override
  String get vascularAccessLocationFemoralArtery => 'Стегнова артерія';

  @override
  String get vascularAccessLocationDorsalisPedisArtery =>
      'Тильна артерія стопи';

  @override
  String get vascularAccessLocationPosteriorTibialArtery =>
      'Задня великогомілкова артерія';

  @override
  String get vascularAccessLocationSuperficialTemporalArtery =>
      'Поверхнева скронева артерія';

  @override
  String get vascularAccessLocationChestWall => 'Грудна стінка';

  @override
  String get vascularAccessLocationUmbilicus => 'Пупок';

  @override
  String get vascularAccessSideLeft => 'ліворуч';

  @override
  String get vascularAccessSideRight => 'праворуч';

  @override
  String get vascularAccessColumnType => 'Доступ';

  @override
  String get vascularAccessColumnLocation => 'Локалізація';

  @override
  String get vascularAccessColumnSize => 'Розмір';

  @override
  String get vascularAccessColumnLumens => 'Просвіти';

  @override
  String get vascularAccessColumnDepth => 'Глибина введення';

  @override
  String get vascularAccessColumnPlaced => 'Встановлено';

  @override
  String get vascularAccessColumnNotes => 'Примітки';

  @override
  String get vascularAccessFunctioning => 'робочих';

  @override
  String get vascularAccessNoteCatecholamines => 'Катехоламіни';

  @override
  String get vascularAccessNoteIbp => 'Інвазивний АТ';

  @override
  String get vascularAccessNotePortNeedle => 'Голку порту встановлено';

  @override
  String get vascularAccessNotePositionVerified => 'Положення перевірено';

  @override
  String get vascularAccessNoteLimitedAsepsis => 'Обмежена асептика';

  @override
  String get vascularAccessNoteMalfunction => 'Не функціонує';

  @override
  String get vascularAccessNoteRemoved => 'Видалено/зміщено';

  @override
  String get vascularAccessHintAdultsOnly => 'Лише у дорослих';

  @override
  String get bloodGasFieldLabel => 'Аналіз газів крові';

  @override
  String get protocolTemplateFieldBloodGasInfo =>
      'Це поле фіксує аналізи газів крові, один запис на пробу. Параметри, одиниці та межі беруться з фіксованого каталогу. У PDF проби відображаються як таблиця.';

  @override
  String get bloodGasParametersTitle => 'Доступні параметри';

  @override
  String get bloodGasParametersHint => 'Без вибору доступні всі параметри.';

  @override
  String get bloodGasAllowAllParameters => 'Пропонувати всі параметри';

  @override
  String get bloodGasChange => 'Змінити';

  @override
  String get bloodGasClearSelection => 'Скасувати вибір';

  @override
  String get bloodGasUnitPreselection => 'Попередньо вибрана одиниця';

  @override
  String get bloodGasUnitDefault => 'Стандартна';

  @override
  String get bloodGasUnitTooltip =>
      'Вибрати одиницю (значення не перераховується)';

  @override
  String get bloodGasUnknownParametersTitle => 'Невідомі параметри';

  @override
  String get bloodGasCatalogMissing =>
      'Каталог аналізу газів крові ще не завантажено на цей пристрій. Він завантажиться автоматично, щойно огляд протоколів буде відкрито онлайн.';

  @override
  String get bloodGasAdd => 'Додати пробу';

  @override
  String get bloodGasDialogTitle => 'Аналіз газів крові';

  @override
  String get bloodGasNone => 'Ще не задокументовано жодної проби';

  @override
  String get bloodGasInvalidEntry =>
      'Недійсний запис – відредагуйте або видаліть.';

  @override
  String get bloodGasTemperatureCorrected =>
      'Значення скориговані на температуру';

  @override
  String get bloodGasTemperatureCorrectedHint =>
      'Можливо лише з температурою пацієнта.';

  @override
  String get bloodGasMeasuredValueRequired =>
      'Потрібне принаймні одне виміряне значення';

  @override
  String get bloodGasSampleTypeRequired => 'Будь ласка, виберіть тип проби.';

  @override
  String get bloodGasInvalidValues =>
      'Будь ласка, виправте позначені значення.';

  @override
  String get bloodGasComparatorTooltip =>
      'Значення поза діапазоном вимірювання: торкніться для < або >';

  @override
  String get bloodGasUnknownValuesHint =>
      'Значення, невідомі каталогу, зберігаються без змін:';

  @override
  String get bloodGasNow => 'Зараз';

  @override
  String get bloodGasApply => 'Застосувати';

  @override
  String get bloodGasParameterTemperature => 'Температура пацієнта';

  @override
  String get bloodGasParameterFio2 => 'FiO2';

  @override
  String get bloodGasParameterO2Flow => 'Потік O2';

  @override
  String get bloodGasParameterPh => 'pH';

  @override
  String get bloodGasParameterPco2 => 'pCO2';

  @override
  String get bloodGasParameterPo2 => 'pO2';

  @override
  String get bloodGasParameterHco3 => 'HCO3- (актуальний)';

  @override
  String get bloodGasParameterHco3Std => 'HCO3- (стандартний)';

  @override
  String get bloodGasParameterTco2 => 'TCO2';

  @override
  String get bloodGasParameterBeB => 'BE (кров)';

  @override
  String get bloodGasParameterBeEcf => 'BE (ecf)';

  @override
  String get bloodGasParameterAnionGap => 'Аніонний проміжок';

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
  String get bloodGasParameterHct => 'Ht';

  @override
  String get bloodGasParameterNa => 'Na+';

  @override
  String get bloodGasParameterK => 'K+';

  @override
  String get bloodGasParameterCl => 'Cl-';

  @override
  String get bloodGasParameterIca => 'Ca2+ (іонізований)';

  @override
  String get bloodGasParameterGlucose => 'Глюкоза';

  @override
  String get bloodGasParameterLactate => 'Лактат';

  @override
  String get bloodGasParameterBilirubin => 'Білірубін';

  @override
  String get bloodGasParameterCreatinine => 'Креатинін';

  @override
  String get bloodGasParameterUrea => 'Сечовина';

  @override
  String get bloodGasParameterBun => 'BUN (азот сечовини)';

  @override
  String get bloodGasGroupContext => 'Умови взяття проби';

  @override
  String get bloodGasGroupAcidBase => 'Кислотно-лужний стан';

  @override
  String get bloodGasGroupOximetry => 'Оксиметрія';

  @override
  String get bloodGasGroupElectrolytes => 'Електроліти';

  @override
  String get bloodGasGroupMetabolites => 'Метаболіти';

  @override
  String get bloodGasGroupRenal => 'Функція нирок';

  @override
  String get bloodGasSampleArterial => 'Артеріальна';

  @override
  String get bloodGasSampleVenous => 'Венозна';

  @override
  String get bloodGasSampleCapillary => 'Капілярна';

  @override
  String get bloodGasSampleCentralVenous => 'Центральна венозна';

  @override
  String get bloodGasSampleMixedVenous => 'Змішана венозна';

  @override
  String get bloodGasSampleUmbilicalArterial => 'Пуповина, артеріальна';

  @override
  String get bloodGasSampleUmbilicalVenous => 'Пуповина, венозна';

  @override
  String get bloodGasSampleEcmoPreOxygenator => 'ЕКМО до оксигенатора';

  @override
  String get bloodGasSampleEcmoPostOxygenator => 'ЕКМО після оксигенатора';

  @override
  String get bloodGasO2RoomAir => 'Кімнатне повітря';

  @override
  String get bloodGasO2NasalCannula => 'Носова канюля';

  @override
  String get bloodGasO2Mask => 'Маска';

  @override
  String get bloodGasO2NonRebreather => 'Маска з резервуаром';

  @override
  String get bloodGasO2HighFlow => 'Високопотокова оксигенація';

  @override
  String get bloodGasO2Niv => 'НІВЛ/CPAP';

  @override
  String get bloodGasO2Invasive => 'Інвазивна ШВЛ';

  @override
  String get bloodGasColumnTime => 'Час';

  @override
  String get bloodGasColumnSampleType => 'Проба';

  @override
  String get bloodGasColumnOxygenDelivery => 'Подача O2';

  @override
  String get bloodGasCorrectedShort => '(кор.)';

  @override
  String get bloodGasLegendCorrected =>
      '(кор.) = значення скориговані на температуру пацієнта';

  @override
  String get helpLinksDialogTitle => 'Довідка та інформація';

  @override
  String get helpLinksTooltip => 'Довідка, відомі проблеми та журнал версій';

  @override
  String get helpKnownIssues => 'Відомі проблеми';

  @override
  String get helpKnownIssuesSubtitle => 'Поточні проблеми та можливі рішення';

  @override
  String get helpLoginProblems => 'Проблеми зі входом?';

  @override
  String get webLoginProblemsContent =>
      'На жаль, це відома проблема веббраузерів, на яку ми не можемо вплинути: після оновлення HvO-Connect збережені в браузері дані входу іноді більше не збігаються, і вхід перестає працювати.\n\nЯк це виправити:\n1. Видали файли cookie та дані сайту для цієї сторінки.\n   • Chrome / Edge: натисни значок ліворуч від адреси → «Налаштування сайту» → «Видалити дані».\n   • Firefox: натисни значок замка → «Видалити файли cookie та дані сайту».\n   • Safari: Налаштування → Конфіденційність → «Керувати даними вебсайтів» → видали цей сайт.\n2. Перезавантаж сторінку.\n3. Увійди знову.';

  @override
  String get webLoginProblemsMoreLink => 'Інші відомі проблеми';

  @override
  String get helpVersionLog => 'Журнал версій';

  @override
  String get helpVersionLogSubtitle => 'Зміни в кожній версії застосунку';

  @override
  String get helpWiki => 'Вікі';

  @override
  String get helpWikiSubtitle => 'Інструкції та документація (німецькою)';

  @override
  String get helpBugReport => 'Повідомити про помилку';

  @override
  String get helpBugReportSubtitle =>
      'Повідомити про помилку чи проблему через контактну форму';

  @override
  String get helpLinkOpenFailed => 'Не вдалося відкрити посилання.';

  @override
  String get protocolCompleteTitle => 'Надіслати протокол?';

  @override
  String get protocolCompleteContent =>
      'Усі обов’язкові поля заповнено. Підтвердьте, що протокол повний. Після цього його можна надіслати.';

  @override
  String get protocolCompleteSwitch => 'Протокол повний';

  @override
  String get protocolCompleteSend => 'Надіслати';

  @override
  String get addressBookCategoryOther => 'Інше';

  @override
  String get addressTakeOver => 'Перенести адресу';

  @override
  String get addressTakeOverProtocolGroup => 'Цей протокол';

  @override
  String get addressTakeOverEmptyHint =>
      'Тут з’являються заповнені адреси з адресних полів і даних пацієнта цього протоколу, а також записи зі списку адрес. Порада: у даних пацієнта адресу можна автоматично зчитати з картки eGK за допомогою зчитувача.';

  @override
  String get addressBookAdmin => 'Адресна книга';

  @override
  String get addressBookDownload => 'Завантажити поточний список';

  @override
  String get addressBookUpload => 'Завантажити список';

  @override
  String get addressBookReplaceWarning =>
      'Поточний список буде повністю замінено. Спочатку завантажте його, якщо хочете лише додати записи.';

  @override
  String addressBookImported(int count) {
    return 'Імпортовано адрес: $count';
  }

  @override
  String get addressBookUnchanged => 'Список не змінився';

  @override
  String get addressBookErrorEmptyFile => 'Файл порожній';

  @override
  String get addressBookErrorFileTooLarge => 'Файл завеликий (макс. 1 МБ)';

  @override
  String get addressBookErrorMissingColumn => 'Відсутній стовпець';

  @override
  String get addressBookErrorUnknownColumn => 'Невідомий стовпець';

  @override
  String get addressBookErrorDuplicateColumn => 'Стовпець повторюється';

  @override
  String get addressBookErrorUnterminatedQuote => 'Незакриті лапки';

  @override
  String get addressBookErrorTooManyColumns => 'Значення поза стовпцями';

  @override
  String get addressBookErrorRequired => 'Відсутнє обов\'язкове значення';

  @override
  String addressBookErrorTooLong(String maxLength) {
    return 'Задовге (макс. $maxLength символів)';
  }

  @override
  String get addressBookErrorFormula => 'Не може починатися з =, + або @';

  @override
  String addressBookErrorTooManyRows(String maxLength) {
    return 'Забагато адрес (макс. $maxLength)';
  }

  @override
  String addressBookErrorLine(int line) {
    return 'Рядок $line';
  }

  @override
  String get addressBookNameLabel => 'Назва';

  @override
  String get addressBookListTitle => 'Адреси у списку';

  @override
  String addressBookEntryCount(int count) {
    return '$count адрес(и)';
  }

  @override
  String get addressBookAllCategories => 'Усі';

  @override
  String get addressBookEmpty => 'Список адрес ще не завантажено.';

  @override
  String get addressBookNoMatches => 'Адрес не знайдено.';

  @override
  String get addressBookHelp =>
      'Тут можна створити адресну книгу, наприклад із лікарнями або будинками догляду. Усі користувачі отримують її та можуть вибирати адреси в полях адреси, навіть офлайн.\n\nЩоб змінити список, завантажте поточний список, відредагуйте його, наприклад, в Excel і завантажте знову. Завантажений файл повністю замінює попередній список.';

  @override
  String get permissionManageAddressBookDescription =>
      'Дозволяє завантажувати та замінювати адресну книгу.';

  @override
  String get permissionManageBrandingDescription =>
      'Дозволяє завантажувати та видаляти логотип для PDF.';

  @override
  String get pdfLogoAdmin => 'Логотип PDF';

  @override
  String get pdfLogoHelp =>
      'Збережений тут логотип з\'являється у верхньому правому куті кожної сторінки всіх PDF, наприклад протоколів і журналу поїздок. Без логотипа PDF створюються, як і раніше, без нього.\n\nНайкраще підходить PNG із прозорим фоном у горизонтальному форматі, наприклад 600 × 200 пікселів. Логотип автоматично зменшується, пропорції зберігаються. Широкі логотипи відображаються ширшими, квадратні — вищими.\n\nЗміна діє для всіх PDF, створених відтепер.';

  @override
  String get pdfLogoNone =>
      'Логотип не встановлено.\nPDF створюються без логотипа.';

  @override
  String get pdfLogoPreviewCaption =>
      'Попередній перегляд на білому фоні, як у PDF';

  @override
  String get pdfLogoRequirements =>
      'PNG або JPEG, макс. 2 МБ. Рекомендовано: прозорий фон, горизонтальний формат.';

  @override
  String get pdfLogoUpload => 'Завантажити логотип';

  @override
  String get pdfLogoReplace => 'Замінити логотип';

  @override
  String get pdfLogoRemove => 'Видалити логотип';

  @override
  String get pdfLogoRemoveConfirm =>
      'Логотип буде видалено. Після цього PDF створюватимуться без логотипа.';

  @override
  String get pdfLogoUploaded => 'Логотип збережено';

  @override
  String get pdfLogoRemoved => 'Логотип видалено';

  @override
  String get pdfLogoLoadFailed => 'Не вдалося завантажити логотип.';

  @override
  String get pdfLogoRetry => 'Спробувати ще раз';

  @override
  String get pdfLogoErrorEmptyFile => 'Файл порожній';

  @override
  String get pdfLogoErrorFileTooLarge => 'Файл завеликий (макс. 2 МБ)';

  @override
  String get pdfLogoErrorUnsupportedFormat =>
      'Дозволено лише зображення PNG і JPEG';

  @override
  String pdfLogoErrorDimensionsTooLarge(String maxPixels) {
    return 'Зображення завелике (макс. $maxPixels пікселів по стороні)';
  }

  @override
  String get conditionsTitle => 'Умови';

  @override
  String get conditionsVisibility => 'Видимість';

  @override
  String get conditionsAlwaysVisible => 'Завжди видиме';

  @override
  String get conditionsShowIf => 'Показувати, якщо …';

  @override
  String get conditionsHideIf => 'Приховати, якщо …';

  @override
  String get conditionsMatchAll => 'виконано всі умови';

  @override
  String get conditionsMatchAny => 'виконано одну з них';

  @override
  String get conditionsMandatoryOff => 'Скасувати обов\'язковість, якщо …';

  @override
  String get conditionsMandatoryOffOnlyMandatory =>
      'Можливо лише для обов\'язкових полів.';

  @override
  String get conditionsAdd => 'Додати умову';

  @override
  String get conditionsTrigger => 'Тригер';

  @override
  String get conditionsChecked => 'увімкнено';

  @override
  String get conditionsUnchecked => 'вимкнено';

  @override
  String get conditionsYes => 'Так';

  @override
  String get conditionsNo => 'Ні';

  @override
  String get conditionsIs => '=';

  @override
  String get conditionsNoTriggers =>
      'Немає відповідних полів «Так/Ні» або прапорців.';

  @override
  String get conditionsCategoryHint =>
      'Поля цієї категорії не можуть бути тригерами. Якщо категорію приховано, приховано всі її поля.';

  @override
  String conditionsUsedWarning(int count) {
    return 'Використовується в умовах: $count. Їх також буде видалено.';
  }

  @override
  String get conditionsOverview => 'Усі умови';

  @override
  String get conditionsOverviewEmpty => 'Цей шаблон не має умов.';

  @override
  String get conditionsDeletedField => '(видалене поле)';

  @override
  String get conditionsShowShort => 'Показувати';

  @override
  String get conditionsHideShort => 'Приховати';

  @override
  String get conditionsMandatoryOffShort => 'Скасувати обов\'язковість';

  @override
  String get conditionsMatchAllShort => 'усі';

  @override
  String get conditionsMatchAnyShort => 'одна з них';

  @override
  String get conditionsCheckHint => 'Будь ласка, перевірте';

  @override
  String get conditionsWarningsTitle => 'Перевірте перенесені правила';

  @override
  String get conditionsWarningsHint =>
      'Ці умови перенесено зі старих правил, і вони можуть працювати інакше, ніж раніше. Перевірте їх і позначте як виконані.';

  @override
  String get conditionsWarningDone => 'Виконано';

  @override
  String get conditionsWarningsAllDone => 'Усе виконано';

  @override
  String get conditionWarningYesNoUnansweredChanged =>
      '«= Ні» більше не спрацьовує, поки немає відповіді';

  @override
  String get conditionWarningMixedShowHide =>
      'Показ і приховування того самого поля, збережено останнє правило';

  @override
  String get conditionWarningCycleRemoved =>
      'Умова була частиною циклу, її видалено';

  @override
  String get conditionWarningTriggerMissing =>
      'Тригер більше не існує, правило видалено';

  @override
  String get conditionWarningUnsupportedRule =>
      'Правило неможливо перенести, видалено';

  @override
  String get protocolTemplateFieldsGender => 'Стать';

  @override
  String get protocolTemplateFieldsInsuranceName => 'Медична страхова компанія';

  @override
  String get protocolTemplateFieldsInsuranceIk => 'IK';

  @override
  String get protocolTemplateFieldsInsuranceNumber =>
      'Номер застрахованої особи';

  @override
  String get protocolTemplateFieldsSelfPayer => 'Самоплатник';

  @override
  String get protocolTemplateFieldsInsuranceSwitch =>
      'Записувати дані медичного страхування';

  @override
  String get protocolTemplateFieldsAddressSwitch => 'Записувати адресу';

  @override
  String get personalDataGenderMale => 'чоловіча';

  @override
  String get personalDataGenderFemale => 'жіноча';

  @override
  String get personalDataGenderMaleShort => 'Ч';

  @override
  String get personalDataGenderFemaleShort => 'Ж';

  @override
  String get insuranceCardScanButton => 'Сканувати картку';

  @override
  String get insuranceCardSourceTitle => 'Зчитати картку медичного страхування';

  @override
  String get insuranceCardSourceCamera => 'Камера';

  @override
  String get insuranceCardSourceCameraHint =>
      'Сфотографувати надруковані дані картки';

  @override
  String get insuranceCardSourceReader => 'Зчитувач карток';

  @override
  String get insuranceCardSourceReaderHint =>
      'Зчитати чип через USB-зчитувач, разом з адресою';

  @override
  String get egkChipTitle => 'Зчитувач карток';

  @override
  String get egkChipNoReader => 'Підключіть USB-зчитувач карток.';

  @override
  String get egkChipInsertCard =>
      'Вставте картку медичного страхування у зчитувач.';

  @override
  String get egkChipReading => 'Зчитування картки …';

  @override
  String get egkChipPermissionDenied => 'Доступ до зчитувача не дозволено.';

  @override
  String get egkChipNotEgk =>
      'Ця картка не є електронною карткою медичного страхування.';

  @override
  String get egkChipUnsupportedReader =>
      'Цей зчитувач карток не підтримується.';

  @override
  String get egkChipAuthRequired =>
      'Ця картка видає дані лише після авторизації (напр. карткою лікаря чи практики). Скористайтеся камерою.';

  @override
  String get egkChipFailed =>
      'Не вдалося зчитати картку. Вставте її знову та повторіть спробу.';

  @override
  String get egkChipRetry => 'Спробувати ще раз';

  @override
  String get insuranceCardScanTitle => 'Сканування медичної картки';

  @override
  String get insuranceCardScanBeta => 'БЕТА';

  @override
  String get insuranceCardScanHint =>
      'Тримайте зворотний бік медичної картки в рамці';

  @override
  String get insuranceCardScanDarkHint => 'Занадто темно – увімкніть світло';

  @override
  String get insuranceCardScanTimeoutTitle => 'Картку розпізнано не повністю';

  @override
  String insuranceCardScanTimeoutPartial(String fields) {
    return 'Надійно розпізнано: $fields. Решту даних введіть вручну.';
  }

  @override
  String get insuranceCardScanTimeoutNothing =>
      'Нічого не вдалося надійно розпізнати. Картки без Європейської картки медичного страхування на звороті не скануються, введіть дані вручну.';

  @override
  String get insuranceCardScanApplyPartial => 'Застосувати розпізнане';

  @override
  String get insuranceCardScanContinue => 'Продовжити сканування';

  @override
  String get insuranceCardOverwriteTitle => 'Перезаписати наявні дані?';

  @override
  String insuranceCardOverwriteBody(String fields) {
    return 'Ці поля вже заповнені: $fields';
  }

  @override
  String get insuranceCardOverwriteAll => 'Перезаписати';

  @override
  String get insuranceCardOverwriteOnlyEmpty => 'Лише порожні поля';

  @override
  String get webStorageUnreachable =>
      'Немає з\'єднання з сервером. Локальні дані в браузері доступні лише після підключення. Спробуйте пізніше.';

  @override
  String get webStorageServerError => 'Проблема з сервером, спробуйте пізніше.';

  @override
  String webStorageUnsyncedDiscarded(int count) {
    return 'Ключ сховища цього браузера змінився. Несинхронізовані записи ($count) більше не можна прочитати, їх буде видалено.';
  }

  @override
  String get startupLoadingTitle =>
      'Завантажуємо ваші дані, ще хвилинку терпіння';

  @override
  String startupStepProgress(int current, int total) {
    return 'Крок $current з $total';
  }

  @override
  String get startupStepUserData => 'Вхід';

  @override
  String get startupStepTemplates => 'Шаблони протоколів';

  @override
  String get startupStepVehicles => 'Транспортні засоби';

  @override
  String get startupStepGroupMembers => 'Списки вибору';

  @override
  String get startupStepAddressBook => 'Адресна книга';

  @override
  String get startupStepGroupNames => 'Довідкові дані';

  @override
  String get errorReportSendTitle => 'Надіслати звіт про помилки';

  @override
  String get errorReportSendSubtitle =>
      'Надіслати збережені технічні помилки оператору';

  @override
  String get errorReportDialogTitle => 'Надіслати звіт про помилки?';

  @override
  String errorReportDialogIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Збережено $count технічної помилки',
      many: 'Збережено $count технічних помилок',
      few: 'Збережено $count технічні помилки',
      one: 'Збережено $count технічну помилку',
    );
    return '$_temp0';
  }

  @override
  String get errorReportDialogDataApp =>
      'Надсилаються коди помилок із часом, дані застосунку й пристрою, адреса бекенду та ваш ідентифікатор користувача. Без даних пацієнтів.';

  @override
  String get errorReportDialogDataLogin =>
      'Надсилаються коди помилок із часом, дані застосунку й пристрою та адреса бекенду. Без ідентифікатора користувача й даних пацієнтів.';

  @override
  String get errorReportDialogConsent =>
      'Надсилаючи, ви погоджуєтеся на обробку цих даних. Вони автоматично видаляються через 90 днів.';

  @override
  String get errorReportPhoneLabel => 'Номер телефону (необов\'язково)';

  @override
  String get errorReportPhoneHint =>
      'Вкажіть лише, якщо ми можемо зателефонувати вам з питаннями.';

  @override
  String get errorReportPhoneInvalid =>
      'Використовуйте лише цифри, пробіли та + ( ) / -.';

  @override
  String get errorReportCommentLabel => 'Що ви саме робили? (необов\'язково)';

  @override
  String get errorReportLater => 'Не зараз';

  @override
  String get errorReportSend => 'Надіслати';

  @override
  String get errorReportSent => 'Звіт про помилки надіслано. Дякуємо!';

  @override
  String get errorReportSendFailed =>
      'Не вдалося надіслати звіт про помилки. Спробуйте пізніше.';

  @override
  String get errorReportNothingToSend => 'Збережених помилок немає.';

  @override
  String get foreignServerTitle => 'Підключитися до цього сервера?';

  @override
  String foreignServerMessage(String host) {
    return '$host не є сервером HvO-Connect. Продовжуйте, лише якщо довіряєте цій адресі, інакше ваші дані для входу та протоколи можуть потрапити до третіх осіб.';
  }
}
