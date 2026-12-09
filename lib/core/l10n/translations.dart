import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_locale.dart';
import 'translations_en.dart';

class S {
  S._(this._locale);

  final String _locale;

  static S of(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context);
      final async = container.read(localeProvider);
      final appLocale = async.value ?? AppLocale.uz;
      return S._(_appLocaleToKey(appLocale));
    } catch (_) {
      final locale = Localizations.localeOf(context);
      return S._(_resolveLocaleKey(locale));
    }
  }

  @visibleForTesting
  static S forTest(String localeKey) => S._(localeKey);

  static String _appLocaleToKey(AppLocale app) {
    switch (app) {
      case AppLocale.uz:
        return 'uz';
      case AppLocale.uzCyrl:
        return 'uz_CYRL';
      case AppLocale.ru:
        return 'ru';
      case AppLocale.kk:
        return 'kk';
      case AppLocale.ky:
        return 'ky';
      case AppLocale.tr:
        return 'tr';
      case AppLocale.en:
        return 'en';
    }
  }

  /// Tests/debug: read-only view of all locale key maps (no mutation).
  static Map<String, Map<String, String>> get allLocaleMaps => {
    for (final entry in _all.entries)
      entry.key: Map<String, String>.from(entry.value),
  };

  /// Canonical key set from Uzbek (reference locale).
  static Set<String> get referenceKeys => _all['uz']!.keys.toSet();

  /// `ru_RU` → `ru`, `uz_CYRL` → `uz_CYRL` — faqat [\_all] kalitlari bilan ishlaydi.
  static String _resolveLocaleKey(Locale locale) {
    final raw = locale.countryCode != null && locale.countryCode!.isNotEmpty
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    if (_all.containsKey(raw)) return raw;
    final lang = locale.languageCode;
    if (_all.containsKey(lang)) return lang;
    return 'uz';
  }

  String _t(String key) => _all[_locale]?[key] ?? _all['uz']![key] ?? key;

  /// Kalit bo‘yicha matn (`s.tr('assetImagesPreview')` kabi).
  String tr(String key) => _t(key);

  // ─── Dashboard ───
  String greeting(String name) => '${_t('hello')}, $name';
  String get defaultUser => _t('defaultUser');
  String get bakery => _t('bakery');
  String get bakeries => _t('bakeries');
  String get selectBusiness => _t('selectBusiness');
  String get selectBusinessSubtitle => _t('selectBusinessSubtitle');
  String get noBusiness => _t('noBusiness');
  String get createFirstBusiness => _t('createFirstBusiness');
  String get addBusiness => _t('addBusiness');
  String get shopSettingsTitle => _t('shopSettingsTitle');
  String get shopNameLabel => _t('shopNameLabel');
  String get shopNameHint => _t('shopNameHint');
  String get shopAddressLabel => _t('shopAddressLabel');
  String get shopAddressHint => _t('shopAddressHint');
  String get shopUpdateSuccess => _t('shopUpdateSuccess');
  String get shopDeleteButton => _t('shopDeleteButton');
  String get shopDeleteTitle => _t('shopDeleteTitle');
  String shopDeleteMessage(String name) =>
      _t('shopDeleteMessage').replaceAll('{name}', name);
  String get shopDeleteSuccess => _t('shopDeleteSuccess');
  String get manage => _t('manage');
  String get todayProfit => _t('todayProfit');
  String get todayLoss => _t('todayLoss');
  String get netRevenue => _t('netRevenue');
  String get expense => _t('expense');
  String get baked => _t('baked');
  String get sack => _t('sack');
  String get sold => _t('sold');
  String get returned => _t('returned');
  String get pcs => _t('pcs');
  String get sacks => _t('sacks');
  String get noBreadToday => _t('noBreadToday');
  String get income => _t('income');
  String get profit => _t('profit');
  String get productOut => _t('productOut');
  String get productReturned => _t('productReturned');
  String get currency => _t('currency');

  /// Asosiy sahifa — KPI va bo‘lim (biznesga umumiy)
  String get dashboardKpiOutput => _t('dashboardKpiOutput');
  String get dashboardKpiBatch => _t('dashboardKpiBatch');
  String get dashboardKpiSold => _t('dashboardKpiSold');
  String get dashboardKpiReturned => _t('dashboardKpiReturned');
  String get dashboardCarouselEmptyTitle => _t('dashboardCarouselEmptyTitle');
  String get dashboardCarouselEmptySubtitle =>
      _t('dashboardCarouselEmptySubtitle');
  String get productDetailProduced => _t('productDetailProduced');
  String get productDetailReturnedQty => _t('productDetailReturnedQty');
  String get productDetailNetQty => _t('productDetailNetQty');
  String get productDetailGross => _t('productDetailGross');
  String get productDetailReturnsAmount => _t('productDetailReturnsAmount');
  String get productDetailNetAmount => _t('productDetailNetAmount');
  String get productDetailBatchesTitle => _t('productDetailBatchesTitle');
  String get productDetailReturnedSuffix => _t('productDetailReturnedSuffix');
  String get dashboardEmptyOutput => _t('dashboardEmptyOutput');
  String get dashboardSectionOutput => _t('dashboardSectionOutput');
  String get dashboardTabOutput => _t('dashboardTabOutput');
  String get dashboardTabExpense => _t('dashboardTabExpense');
  String get dashboardEmptyExpense => _t('dashboardEmptyExpense');

  /// To‘plam / partiya soni yonidagi umumiy birlik (mahsulotga xos emas)
  String get dashboardBatchUnitGeneric => _t('dashboardBatchUnitGeneric');

  // ─── Shell ───
  String get home => _t('home');
  String get cashRegister => _t('cashRegister');
  String get cashbox => _t('cashbox');
  String get cashNet => _t('cashNet');
  String get statistics => _t('statistics');
  String get orders => _t('orders');
  String get ordersComingSoon => _t('ordersComingSoon');
  String get ordersComingSoonDesc => _t('ordersComingSoonDesc');
  String get charts => _t('charts');
  String get chartsScreenTitle => _t('chartsScreenTitle');
  String get chartRevenue => _t('chartRevenue');
  String get chartProduction => _t('chartProduction');
  String get chartExpenses => _t('chartExpenses');
  String get chartProfitTrend => _t('chartProfitTrend');
  String get profileTab => _t('profileTab');
  String get navHistory => _t('navHistory');
  String get historyTitle => _t('historyTitle');
  String get historyTabCreated => _t('historyTabCreated');
  String get historyTabReturns => _t('historyTabReturns');
  String get historyTabCash => _t('historyTabCash');
  String get historyTotalReturns => _t('historyTotalReturns');
  String get historyCreatedEmpty => _t('historyCreatedEmpty');
  String get historyReturnsEmpty => _t('historyReturnsEmpty');
  String get returnDetailTitle => _t('returnDetailTitle');

  // ─── Hisobot (/report) ───
  String get reportScreenTitle => _t('reportScreenTitle');
  String get reportPickRange => _t('reportPickRange');
  String get reportPickSingleDate => _t('reportPickSingleDate');
  String get reportChipToday => _t('reportChipToday');
  String get reportChipYesterday => _t('reportChipYesterday');
  String get reportRangeLast7 => _t('reportRangeLast7');
  String get reportRangeLast30 => _t('reportRangeLast30');
  String get reportSectionSummary => _t('reportSectionSummary');
  String get reportSectionReturnsByType => _t('reportSectionReturnsByType');
  String get reportSectionProducts => _t('reportSectionProducts');
  String get reportGrossRevenue => _t('reportGrossRevenue');
  String get reportReturnsRecords => _t('reportReturnsRecords');
  String get reportProductionRecords => _t('reportProductionRecords');
  String get reportEmptyReturns => _t('reportEmptyReturns');
  String get reportEmptyProducts => _t('reportEmptyProducts');
  String get reportProductProduced => _t('reportProductProduced');

  /// Hisobot — ochiluvchi bo‘lim ichida: tur / mahsulot soni
  String reportExpandTypesCount(int n) =>
      _t('reportExpandTypesCount').replaceAll('{n}', '$n');
  String reportExpandProductsCount(int n) =>
      _t('reportExpandProductsCount').replaceAll('{n}', '$n');

  // ─── Kassa ───
  String get noExpenseToday => _t('noExpenseToday');
  String get addExpense => _t('addExpense');
  String get expenseCreateTitle => _t('expenseCreateTitle');
  String get expenseCreateSubtitle => _t('expenseCreateSubtitle');
  String get expenseCategorySearchHint => _t('expenseCategorySearchHint');
  String get expenseAddCategory => _t('expenseAddCategory');
  String get expenseAddCategoryTitle => _t('expenseAddCategoryTitle');
  String get expenseAddCategoryNameHint => _t('expenseAddCategoryNameHint');
  String get expenseAddCategorySave => _t('expenseAddCategorySave');
  String get expenseSelectCategory => _t('expenseSelectCategory');
  String get expenseAmountLabel => _t('expenseAmountLabel');
  String get expenseDescriptionLabel => _t('expenseDescriptionLabel');
  String get expenseSubmit => _t('expenseSubmit');
  String get expenseCategoriesEmpty => _t('expenseCategoriesEmpty');
  String get expenseCategoriesLoadError => _t('expenseCategoriesLoadError');

  // ─── Parolni tiklash ───
  String get forgotPassword => _t('forgotPassword');
  String get forgotPasswordTitle => _t('forgotPasswordTitle');
  String get forgotPasswordPhoneTitle => _t('forgotPasswordPhoneTitle');
  String get forgotPasswordPhoneSubtitle => _t('forgotPasswordPhoneSubtitle');
  String get forgotPasswordCodeTitle => _t('forgotPasswordCodeTitle');
  String get forgotPasswordNewTitle => _t('forgotPasswordNewTitle');
  String get forgotPasswordNewSubtitle => _t('forgotPasswordNewSubtitle');
  String get forgotPasswordSendCode => _t('forgotPasswordSendCode');
  String get forgotPasswordSave => _t('forgotPasswordSave');
  String get changePhoneTitle => _t('changePhoneTitle');
  String get changePhoneAction => _t('changePhoneAction');
  String get changePhoneCurrent => _t('changePhoneCurrent');
  String get changePhoneNewTitle => _t('changePhoneNewTitle');
  String get changePhoneNewSubtitle => _t('changePhoneNewSubtitle');
  String get changePhoneCodeTitle => _t('changePhoneCodeTitle');
  String get changePhoneSendCode => _t('changePhoneSendCode');
  String get changePhoneConfirm => _t('changePhoneConfirm');
  String get changePhoneNotice => _t('changePhoneNotice');
  String get changePhoneSuccess => _t('changePhoneSuccess');
  String get updateAvailableTitle => _t('updateAvailableTitle');
  String get updateAvailableMessage => _t('updateAvailableMessage');
  String get updateNow => _t('updateNow');
  String get updateLater => _t('updateLater');
  String updateAvailableMessageVersion(String version) =>
      _t('updateAvailableMessageVersion').replaceAll('{version}', version);
  String get newPasswordHint => _t('newPasswordHint');

  // ─── Kassa (yangi) ───
  String get dashboardProductCost => _t('dashboardProductCost');
  String get yearly => _t('yearly');
  String get cashFilterClear => _t('cashFilterClear');
  String get cashEntryDetail => _t('cashEntryDetail');
  String get cashEdit => _t('cashEdit');
  String get cashSaveChanges => _t('cashSaveChanges');
  String get cashFilterTitle => _t('cashFilterTitle');
  String get cashFilterApply => _t('cashFilterApply');
  String get cashCategoryRename => _t('cashCategoryRename');
  String get cashCategoryDeleteTitle => _t('cashCategoryDeleteTitle');
  String get cashCategoryInUse => _t('cashCategoryInUse');
  String get cashCreateIncomeSubtitle => _t('cashCreateIncomeSubtitle');
  String get cashNetResult => _t('cashNetResult');
  String get cashProfit => _t('cashProfit');
  String get cashLoss => _t('cashLoss');
  String get cashIncome => _t('cashIncome');
  String get cashExpense => _t('cashExpense');
  String get cashSettingsTitle => _t('cashSettingsTitle');
  String get cashSettingsSubtitle => _t('cashSettingsSubtitle');
  String get cashSettingTrackProduction => _t('cashSettingTrackProduction');
  String get cashSettingTrackProductionDesc =>
      _t('cashSettingTrackProductionDesc');
  String get cashSettingTrackReturns => _t('cashSettingTrackReturns');
  String get cashSettingTrackReturnsDesc => _t('cashSettingTrackReturnsDesc');
  String get cashAutoEntryHint => _t('cashAutoEntryHint');
  String get cashCreateIncomeTitle => _t('cashCreateIncomeTitle');
  String get cashCreateExpenseTitle => _t('cashCreateExpenseTitle');
  String get cashDescriptionHint => _t('cashDescriptionHint');
  String get cashEmptyTitle => _t('cashEmptyTitle');
  String get cashEmptyMessage => _t('cashEmptyMessage');
  String get cashDeleteTitle => _t('cashDeleteTitle');
  String get cashDeleteMessage => _t('cashDeleteMessage');

  // ─── Statistics ───
  String get daily => _t('daily');
  String get weekly => _t('weekly');

  /// Kassa va statistika sahifalarida butun davrni qamrovchi tanlov.
  String get periodAll => _t('periodAll');
  String get monthly => _t('monthly');
  String get loss => _t('loss');
  String get noData => _t('noData');
  String get production => _t('production');
  String get flourUsage => _t('flourUsage');
  String get bakedBread => _t('bakedBread');
  String get ingredients => _t('ingredients');
  String get salesAndReturns => _t('salesAndReturns');
  String get totalProduced => _t('totalProduced');
  String get returns => _t('returns');
  String get soldAuto => _t('soldAuto');
  String get returnAmount => _t('returnAmount');
  String get netIncome => _t('netIncome');
  String get expenses => _t('expenses');
  String get internalIngredients => _t('internalIngredients');
  String get external => _t('external');
  String get total => _t('total');

  // ─── Setup ───
  String get settings => _t('settings');
  String get breadTypes => _t('breadTypes');
  String get breadTypesDesc => _t('breadTypesDesc');
  String get products => _t('products');
  String get productsDesc => _t('productsDesc');
  String get recipes => _t('recipes');
  String get recipesDesc => _t('recipesDesc');
  String get settingsCardTypesTitle => _t('settingsCardTypesTitle');
  String get settingsCardIngredientsTitle => _t('settingsCardIngredientsTitle');
  String get settingsCardRecipesTitle => _t('settingsCardRecipesTitle');

  /// Biznes `key` bo‘yicha (bakery, shashlik, …) misollar matni.
  String settingsTypesDesc(String? businessKey) =>
      _t('settingsTypesDesc_${_settingsBizGroup(businessKey)}');
  String settingsIngredientsDesc(String? businessKey) =>
      _t('settingsIngredientsDesc_${_settingsBizGroup(businessKey)}');
  String settingsRecipesDesc(String? businessKey) =>
      _t('settingsRecipesDesc_${_settingsBizGroup(businessKey)}');

  /// Sozlamalar — boshlash tartibi (step)
  String get setupJourneyTitle => _t('setupJourneyTitle');
  String get setupJourneyHint => _t('setupJourneyHint');
  String get setupJourneyStepLabel1 => _t('setupJourneyStepLabel1');
  String get setupJourneyStepLabel2 => _t('setupJourneyStepLabel2');
  String get setupJourneyStepLabel3 => _t('setupJourneyStepLabel3');
  String get setupJourneyAllDone => _t('setupJourneyAllDone');
  String get settingsCardCompleted => _t('settingsCardCompleted');

  // ─── Retseptlar (hisoblash) ───
  String get recipeScreenTitle => _t('recipeScreenTitle');
  String get recipeEmptyTitle => _t('recipeEmptyTitle');
  String get recipeEmptySubtitle => _t('recipeEmptySubtitle');
  String get recipeAddCta => _t('recipeAddCta');
  String get backToDashboard => _t('backToDashboard');
  String get recipeDeletedSnackbar => _t('recipeDeletedSnackbar');
  String get recipeErrorSnackbar => _t('recipeErrorSnackbar');
  String get recipeCreateTitle => _t('recipeCreateTitle');
  String get recipeStepProduct => _t('recipeStepProduct');
  String get recipeStepBatch => _t('recipeStepBatch');
  String get recipeStepIngredients => _t('recipeStepIngredients');
  String get recipeSelectProductTitle => _t('recipeSelectProductTitle');
  String get recipeSelectProductSubtitle => _t('recipeSelectProductSubtitle');
  String get recipeAlreadyExists => _t('recipeAlreadyExists');
  String get recipeBatchCarouselTitle => _t('recipeBatchCarouselTitle');
  String get recipeBatchCarouselSubtitle => _t('recipeBatchCarouselSubtitle');
  String get recipeOutputLabel => _t('recipeOutputLabel');
  String get recipeOutputHint => _t('recipeOutputHint');
  String get recipeOutputSectionTitle => _t('recipeOutputSectionTitle');
  String get recipeOutputSectionHelper => _t('recipeOutputSectionHelper');
  String get recipeIngredientsSectionTitle =>
      _t('recipeIngredientsSectionTitle');
  String get recipeIngredientsSectionSubtitle =>
      _t('recipeIngredientsSectionSubtitle');

  /// Retsept 2-qadami: tanlangan partiya birligi bo'yicha mahsulot sonini
  /// so'rovchi dinamik sarlavha. `{unit}` joyiga kichik harfli birlik nomi
  /// qo'yiladi (masalan: "1 blokdan qancha mahsulot chiqadi?").
  String recipeOutputLabelDynamic(String unit) =>
      _t('recipeOutputLabelDynamic').replaceAll('{unit}', unit);

  /// Retsept 3-qadami: partiya birligiga mos xom ashyo bo'limi sarlavhasi.
  String recipeIngredientsSectionTitleDynamic(String unit) =>
      _t('recipeIngredientsSectionTitleDynamic').replaceAll('{unit}', unit);

  /// Retsept 3-qadami: partiya birligiga mos xom ashyo bo'limi tavsifi.
  String recipeIngredientsSectionSubtitleDynamic(String unit) =>
      _t('recipeIngredientsSectionSubtitleDynamic').replaceAll('{unit}', unit);
  String get recipeAddIngredient => _t('recipeAddIngredient');

  /// Retsept 3-qadam: "Yangi xom ashyo" blokining bo‘luvchi sarlavhasi.
  String get recipeCreateNewIngredientDivider =>
      _t('recipeCreateNewIngredientDivider');

  /// Retsept 3-qadam: "Yangi xom ashyo yaratish" tugmasi sarlavhasi.
  String get recipeCreateNewIngredient => _t('recipeCreateNewIngredient');

  /// Retsept 3-qadam: sarlavha yonidagi kompakt action matni (qisqa forma).
  String get recipeCreateNewIngredientShort =>
      _t('recipeCreateNewIngredientShort');

  /// Retsept 3-qadam: "Yangi xom ashyo yaratish" tugmasi tavsifi.
  String get recipeCreateNewIngredientHint =>
      _t('recipeCreateNewIngredientHint');
  String get recipeValidationSelectProduct =>
      _t('recipeValidationSelectProduct');
  String get recipeValidationBatch => _t('recipeValidationBatch');
  String get recipeValidationOutput => _t('recipeValidationOutput');
  String get recipeValidationIngredients => _t('recipeValidationIngredients');
  String get recipeValidationDuplicateIngredient =>
      _t('recipeValidationDuplicateIngredient');

  // ─── Xom ashyo sarfi va statistika grafigi ───
  String get ingredientUsageTitle => _t('ingredientUsageTitle');
  String get ingredientUsageSubtitle => _t('ingredientUsageSubtitle');
  String get ingredientUsageTotalCost => _t('ingredientUsageTotalCost');
  String ingredientUsageProductions(String n) =>
      _t('ingredientUsageProductions').replaceAll('{n}', n);
  String get ingredientUsageEmpty => _t('ingredientUsageEmpty');
  String get ingredientUsageHint => _t('ingredientUsageHint');
  String get statsPeriodTotal => _t('statsPeriodTotal');
  String get statsChartHint => _t('statsChartHint');

  // ─── Do‘konlar bo‘limi ───
  String get outletsTitle => _t('outletsTitle');
  String get sectionsDrawerTitle => _t('sectionsDrawerTitle');
  String get outletsBlockSubtitle => _t('outletsBlockSubtitle');
  String get outletsEmptyTitle => _t('outletsEmptyTitle');
  String get outletsEmptySubtitle => _t('outletsEmptySubtitle');
  String get outletAdd => _t('outletAdd');
  String get outletNew => _t('outletNew');
  String get outletEdit => _t('outletEdit');
  String get outletNameLabel => _t('outletNameLabel');
  String get outletNameHint => _t('outletNameHint');
  String get outletAddressHint => _t('outletAddressHint');
  String get outletUseLocation => _t('outletUseLocation');
  String get outletLocationSaved => _t('outletLocationSaved');
  String get outletPhones => _t('outletPhones');
  String get outletPhoneAdd => _t('outletPhoneAdd');
  String get outletNoteLabel => _t('outletNoteLabel');
  String get outletPhotoPick => _t('outletPhotoPick');
  String get outletPhotoRemove => _t('outletPhotoRemove');
  String get outletSaved => _t('outletSaved');
  String get outletDeleteTitle => _t('outletDeleteTitle');
  String outletDeleteBody(String name) =>
      _t('outletDeleteBody').replaceAll('{name}', name);
  String get outletDelivered => _t('outletDelivered');
  String get outletPaid => _t('outletPaid');
  String get outletReturned => _t('outletReturned');
  String get outletBalance => _t('outletBalance');
  String get outletBalanceOwes => _t('outletBalanceOwes');
  String get outletBalancePrepaid => _t('outletBalancePrepaid');
  String get outletBalanceSettled => _t('outletBalanceSettled');
  String get outletActionDeliver => _t('outletActionDeliver');
  String get outletActionReturn => _t('outletActionReturn');
  String get outletActionPay => _t('outletActionPay');
  String get outletEntryDelivery => _t('outletEntryDelivery');
  String get outletEntryReturn => _t('outletEntryReturn');
  String get outletEntryPayment => _t('outletEntryPayment');
  String get outletEntryCashOnDelivery => _t('outletEntryCashOnDelivery');
  String get outletLedgerEmpty => _t('outletLedgerEmpty');
  String get outletFilterAll => _t('outletFilterAll');
  String get outletDeliverTitle => _t('outletDeliverTitle');
  String get outletReturnTitle => _t('outletReturnTitle');
  String get outletPayTitle => _t('outletPayTitle');
  String get outletItemsHint => _t('outletItemsHint');
  String get outletPaidNowLabel => _t('outletPaidNowLabel');
  String get outletPaidNowHint => _t('outletPaidNowHint');
  String get outletTotalLabel => _t('outletTotalLabel');
  String get outletAmountLabel => _t('outletAmountLabel');
  String get outletEntrySaved => _t('outletEntrySaved');
  String get outletEntryDeleteBody => _t('outletEntryDeleteBody');
  String get outletValidationItems => _t('outletValidationItems');
  String get outletValidationAmount => _t('outletValidationAmount');
  String get outletPaidExceeds => _t('outletPaidExceeds');
  String get cashSettingTrackOutlets => _t('cashSettingTrackOutlets');
  String get cashSettingTrackOutletsDesc => _t('cashSettingTrackOutletsDesc');
  String get dashboardOutletCredit => _t('dashboardOutletCredit');
  String get outletEdgeHint => _t('outletEdgeHint');
  String get recipeEditTitle => _t('recipeEditTitle');
  String get recipeEditHint => _t('recipeEditHint');
  String get recipeUpdateSuccess => _t('recipeUpdateSuccess');
  String get recipeEditPreviewTitle => _t('recipeEditPreviewTitle');

  // ─── Retsept: hisob turi, maxsus birlik, tarkib qo‘riqchilari ───
  String get recipeStepMode => _t('recipeStepMode');
  String get recipeModeQuestion => _t('recipeModeQuestion');
  String get recipeModeSingleTitle => _t('recipeModeSingleTitle');
  String get recipeModeSingleSubtitle => _t('recipeModeSingleSubtitle');
  String get recipeModeSetTitle => _t('recipeModeSetTitle');
  String get recipeModeSetSubtitle => _t('recipeModeSetSubtitle');
  String get recipeSetPickTitle => _t('recipeSetPickTitle');
  String get recipeCustomUnitAdd => _t('recipeCustomUnitAdd');
  String get recipeCustomUnitTitle => _t('recipeCustomUnitTitle');
  String get recipeCustomUnitSubtitle => _t('recipeCustomUnitSubtitle');
  String get recipeCustomUnitNameHint => _t('recipeCustomUnitNameHint');
  String get recipeCustomUnitSaved => _t('recipeCustomUnitSaved');
  String get recipeCustomUnitDeleteTitle => _t('recipeCustomUnitDeleteTitle');
  String recipeCustomUnitDeleteBody(String name) =>
      _t('recipeCustomUnitDeleteBody').replaceAll('{name}', name);
  String get recipeIngredientTapHint => _t('recipeIngredientTapHint');
  String get recipeValidationQuantityMissing =>
      _t('recipeValidationQuantityMissing');
  String get recipeSingleIngredientTitle => _t('recipeSingleIngredientTitle');
  String get recipeSingleIngredientBody => _t('recipeSingleIngredientBody');
  String get recipeSingleIngredientAddMore =>
      _t('recipeSingleIngredientAddMore');
  String get recipeSingleIngredientSaveAnyway =>
      _t('recipeSingleIngredientSaveAnyway');
  String get recipeSingleUnitMissing => _t('recipeSingleUnitMissing');
  String get recipeSaveSuccess => _t('recipeSaveSuccess');
  String recipeRecipeBatchLine(String unit, String qty) => _t(
    'recipeRecipeBatchLine',
  ).replaceAll('{unit}', unit).replaceAll('{qty}', qty);
  String get recipeBack => _t('recipeBack');
  String get recipeIngredientSelectHint => _t('recipeIngredientSelectHint');

  /// Hisoblash ro‘yxagi — kartochka statistikasi
  String get recipeCardStatTitleOutput => _t('recipeCardStatTitleOutput');
  String get recipeCardStatTitleBatchCost => _t('recipeCardStatTitleBatchCost');
  String get recipeCardStatTitleUnitCost => _t('recipeCardStatTitleUnitCost');
  String get recipeCardSectionIngredients => _t('recipeCardSectionIngredients');
  String recipeCardIngredientLine(String name, String qty, String unit) =>
      _t('recipeCardIngredientLine')
          .replaceAll('{name}', name)
          .replaceAll('{qty}', qty)
          .replaceAll('{unit}', unit);
  String get recipeDeleteConfirmTitle => _t('recipeDeleteConfirmTitle');
  String recipeDeleteConfirmBody(String productName) =>
      _t('recipeDeleteConfirmBody').replaceAll('{name}', productName);
  String get recipeCardTooltipOutput => _t('recipeCardTooltipOutput');
  String get recipeCardTooltipBatchCost => _t('recipeCardTooltipBatchCost');
  String get recipeCardTooltipUnitCost => _t('recipeCardTooltipUnitCost');

  /// Partiya batafsil sahifasi
  String get productionDetailTitle => _t('productionDetailTitle');
  String get productionDetailSummary => _t('productionDetailSummary');
  String get productionDetailBatch => _t('productionDetailBatch');
  String get productionDetailOutput => _t('productionDetailOutput');
  String get productionDetailFlour => _t('productionDetailFlour');
  String get productionDetailIngredientCost =>
      _t('productionDetailIngredientCost');
  String get productionDetailSalesEstimate =>
      _t('productionDetailSalesEstimate');
  String get productionDetailBreakdown => _t('productionDetailBreakdown');
  String get productionDetailOneRecipeBatch =>
      _t('productionDetailOneRecipeBatch');
  String get productionDetailQtyTotal => _t('productionDetailQtyTotal');
  String productionDetailGrams(String grams) =>
      _t('productionDetailGrams').replaceAll('{g}', grams);
  String get productionDetailPricePerUnit => _t('productionDetailPricePerUnit');
  String get productionDetailNoIngredients =>
      _t('productionDetailNoIngredients');
  String get productionDetailReturnToday => _t('productionDetailReturnToday');
  String get productionDetailEdit => _t('productionDetailEdit');
  String get productionDetailEditSheetTitle =>
      _t('productionDetailEditSheetTitle');
  String get productionDetailEditBatchLabel =>
      _t('productionDetailEditBatchLabel');
  String get productionDetailEditReturnsTitle =>
      _t('productionDetailEditReturnsTitle');
  String get productionDetailEditNoReturns =>
      _t('productionDetailEditNoReturns');
  String get productionDetailEditSaveBatch =>
      _t('productionDetailEditSaveBatch');
  String get productionDetailBatchUpdated => _t('productionDetailBatchUpdated');
  String get productionDetailReturnDeleted =>
      _t('productionDetailReturnDeleted');
  String get productionDetailDeleteReturnTitle =>
      _t('productionDetailDeleteReturnTitle');
  String get productionDetailDeleteReturnBody =>
      _t('productionDetailDeleteReturnBody');
  String get productionDetailDeleteProductionTitle =>
      _t('productionDetailDeleteProductionTitle');
  String get productionDetailDeleteProductionBody =>
      _t('productionDetailDeleteProductionBody');
  String get productionDetailProductionDeleted =>
      _t('productionDetailProductionDeleted');

  /// Mahsulot chiqimi (chiqim qayd)
  String get productionOutTitle => _t('productionOutTitle');
  String get productionOutStep1 => _t('productionOutStep1');
  String get productionOutStep2 => _t('productionOutStep2');
  String get productionOutStep3 => _t('productionOutStep3');
  String get productionOutStep1Title => _t('productionOutStep1Title');
  String get productionOutStep1Subtitle => _t('productionOutStep1Subtitle');
  String get productionOutCategoryLabel => _t('productionOutCategoryLabel');
  String get productionOutCategoryHint => _t('productionOutCategoryHint');
  String get productionOutNoRecipeWarning => _t('productionOutNoRecipeWarning');
  String get productionOutStep2Title => _t('productionOutStep2Title');
  String productionOutStep2Subtitle(
    String unit,
    String outputQty,
    String productUnit,
  ) => _t('productionOutStep2Subtitle')
      .replaceAll('{unit}', unit)
      .replaceAll('{qty}', outputQty)
      .replaceAll('{productUnit}', productUnit);
  String productionOutBatchFieldLabel(String unit) =>
      _t('productionOutBatchFieldLabel').replaceAll('{unit}', unit);
  String get productionOutSummaryTitle => _t('productionOutSummaryTitle');
  String productionOutTotalOutput(String qty, String productUnit) => _t(
    'productionOutTotalOutput',
  ).replaceAll('{qty}', qty).replaceAll('{unit}', productUnit);
  String get productionOutCostLabel => _t('productionOutCostLabel');
  String get productionOutIngredientsPreview =>
      _t('productionOutIngredientsPreview');
  String get productionOutCta => _t('productionOutCta');
  String productionOutSuccess(String qty, String productUnit) => _t(
    'productionOutSuccess',
  ).replaceAll('{qty}', qty).replaceAll('{unit}', productUnit);
  String get productionOutValidationSelectProduct =>
      _t('productionOutValidationSelectProduct');
  String get productionOutValidationNoRecipe =>
      _t('productionOutValidationNoRecipe');
  String get productionOutValidationBatch => _t('productionOutValidationBatch');
  String get productionOutStep3Title => _t('productionOutStep3Title');
  String get productionOutStep3Subtitle => _t('productionOutStep3Subtitle');
  String get productionOutNext => _t('productionOutNext');
  String get productionOutSearchHint => _t('productionOutSearchHint');
  String get productionOutSearchEmpty => _t('productionOutSearchEmpty');

  /// Mahsulot qaytdi (vozvrat)
  String get returnCreateTitle => _t('returnCreateTitle');
  String get returnCreateSubtitle => _t('returnCreateSubtitle');
  String get returnProfitInfoTitle => _t('returnProfitInfoTitle');
  String get returnProfitInfoBody => _t('returnProfitInfoBody');
  String get returnProfitInfoShort => _t('returnProfitInfoShort');
  String get returnProductionLabel => _t('returnProductionLabel');
  String get returnNoProductionForCategory =>
      _t('returnNoProductionForCategory');
  String get returnSearchHint => _t('returnSearchHint');
  String get returnSearchEmpty => _t('returnSearchEmpty');
  String get returnCategoryLabel => _t('returnCategoryLabel');
  String get returnQuantityTitle => _t('returnQuantityTitle');
  String get returnQuantitySubtitle => _t('returnQuantitySubtitle');
  String get returnPriceLabel => _t('returnPriceLabel');
  String get returnReasonLabel => _t('returnReasonLabel');
  String get returnReasonHint => _t('returnReasonHint');
  String get returnCta => _t('returnCta');
  String get returnValidationSelectProduct =>
      _t('returnValidationSelectProduct');
  String get returnValidationQty => _t('returnValidationQty');
  String get returnValidationPrice => _t('returnValidationPrice');
  String get returnSuccess => _t('returnSuccess');
  String get returnPieceSuffix => _t('returnPieceSuffix');
  String get returnTotalLabel => _t('returnTotalLabel');
  String get returnAddReason => _t('returnAddReason');
  String get entryChange => _t('entryChange');
  String get recipeKindPickTitle => _t('recipeKindPickTitle');
  String get recipeKindSingleTitle => _t('recipeKindSingleTitle');
  String get recipeKindSingleSubtitle => _t('recipeKindSingleSubtitle');
  String get recipeKindMixTitle => _t('recipeKindMixTitle');
  String get recipeKindMixSubtitle => _t('recipeKindMixSubtitle');
  String get recipeSectionSingle => _t('recipeSectionSingle');
  String get recipeSectionMix => _t('recipeSectionMix');
  String get mixCreateTitle => _t('mixCreateTitle');
  String get mixEditTitle => _t('mixEditTitle');
  String get mixProductsTitle => _t('mixProductsTitle');
  String get mixProductsHint => _t('mixProductsHint');
  String get mixUnitTitle => _t('mixUnitTitle');
  String get mixCopyFrom => _t('mixCopyFrom');
  String get mixCopyConfirmTitle => _t('mixCopyConfirmTitle');
  String get mixCopyConfirmAction => _t('mixCopyConfirmAction');
  String get mixValidationProducts => _t('mixValidationProducts');
  String get mixNameLabel => _t('mixNameLabel');
  String get mixNameHint => _t('mixNameHint');
  String get mixUnitCostTitle => _t('mixUnitCostTitle');
  String recipeOutputsAddCount(int n) =>
      _t('recipeOutputsAddCount').replaceAll('{n}', '$n');
  String mixCopyConfirmBody(String name) =>
      _t('mixCopyConfirmBody').replaceAll('{name}', name);
  String mixBatchCost(String unit) =>
      _t('mixBatchCost').replaceAll('{unit}', unit);
  String get productionOutRecipeLabel => _t('productionOutRecipeLabel');
  String get productionOutNoRecipes => _t('productionOutNoRecipes');
  String get productionOutItemsTitle => _t('productionOutItemsTitle');
  String get productionOutItemsHint => _t('productionOutItemsHint');
  String get productionOutItemsReset => _t('productionOutItemsReset');

  // ─── Xomashyo ombori ───
  String get inventorySave => _t('inventorySave');
  String get inventoryAuto => _t('inventoryAuto');
  String get ratingYourPlace => _t('ratingYourPlace');
  String get ratingLeaderNow => _t('ratingLeaderNow');
  String ratingToNext(int place, int n) => _t(
    'ratingToNext',
  ).replaceAll('{place}', '$place').replaceAll('{n}', '$n');
  String ratingWouldBe(int place) =>
      _t('ratingWouldBe').replaceAll('{place}', '$place');
  String get ratingNotListedShort => _t('ratingNotListedShort');
  String get ratingLeaders => _t('ratingLeaders');
  String ratingBusinessesCount(int n) =>
      _t('ratingBusinessesCount').replaceAll('{n}', '$n');
  String get ratingPlaceLabel => _t('ratingPlaceLabel');
  String get ratingPointsLabel => _t('ratingPointsLabel');
  String get ratingPreviewTitle => _t('ratingPreviewTitle');
  String get ratingExtraInfo => _t('ratingExtraInfo');
  String get ratingPhoneMissingTitle => _t('ratingPhoneMissingTitle');
  String get ratingPhoneMissingBody => _t('ratingPhoneMissingBody');
  String get ratingPhoneLink => _t('ratingPhoneLink');
  String get linkPhoneAction => _t('linkPhoneAction');
  String get linkPhoneTitle => _t('linkPhoneTitle');
  String get linkPhoneNewTitle => _t('linkPhoneNewTitle');
  String get linkPhoneSubtitle => _t('linkPhoneSubtitle');
  String get linkPhoneSuccess => _t('linkPhoneSuccess');
  String get imagePick => _t('imagePick');
  String get imageChange => _t('imageChange');
  String get imageRemove => _t('imageRemove');
  String get ratingTitle => _t('ratingTitle');
  String get ratingPoints => _t('ratingPoints');
  String ratingMyRank(int rank, int total) => _t(
    'ratingMyRank',
  ).replaceAll('{rank}', '$rank').replaceAll('{total}', '$total');
  String ratingPlace(int rank) =>
      _t('ratingPlace').replaceAll('{rank}', '$rank');
  String get ratingHistory => _t('ratingHistory');
  String get ratingRules => _t('ratingRules');
  String get ratingSettings => _t('ratingSettings');
  String get ratingEmpty => _t('ratingEmpty');
  String get ratingYou => _t('ratingYou');
  String get ratingReasonProduction => _t('ratingReasonProduction');
  String get ratingReasonSetup => _t('ratingReasonSetup');
  String get ratingReasonOther => _t('ratingReasonOther');
  String get ratingAwardTitle => _t('ratingAwardTitle');
  String ratingAwardTotal(int n) =>
      _t('ratingAwardTotal').replaceAll('{n}', '$n');
  String get ratingAwardOk => _t('ratingAwardOk');
  String get ratingRulesIntro => _t('ratingRulesIntro');
  String get ratingRuleProductionTitle => _t('ratingRuleProductionTitle');
  String get ratingRuleProductionDesc => _t('ratingRuleProductionDesc');
  String get ratingRuleSetupTitle => _t('ratingRuleSetupTitle');
  String get ratingRuleSetupDesc => _t('ratingRuleSetupDesc');
  String get ratingRulesNoteTitle => _t('ratingRulesNoteTitle');
  String get ratingRulesNote3 => _t('ratingRulesNote3');
  String get ratingRulesNote4 => _t('ratingRulesNote4');
  String get ratingSettingsAuto => _t('ratingSettingsAuto');
  String get ratingBusinessPhoto => _t('ratingBusinessPhoto');
  String get ratingShowPhone => _t('ratingShowPhone');
  String get ratingShowProducts => _t('ratingShowProducts');
  String get ratingShowProductsHint => _t('ratingShowProductsHint');
  String get ratingShowLocation => _t('ratingShowLocation');
  String get ratingLocationDetect => _t('ratingLocationDetect');
  String get ratingLocationUpdate => _t('ratingLocationUpdate');
  String get ratingLocationNone => _t('ratingLocationNone');
  String get ratingSettingsSaved => _t('ratingSettingsSaved');
  String get ratingCall => _t('ratingCall');
  String get ratingOpenMap => _t('ratingOpenMap');
  String get ratingProducts => _t('ratingProducts');
  String get ratingNoExtraInfo => _t('ratingNoExtraInfo');
  String get ratingHistoryEmpty => _t('ratingHistoryEmpty');
  String get ratingNotListedTitle => _t('ratingNotListedTitle');
  String get ratingNotListedBody => _t('ratingNotListedBody');
  String get ratingEmptyHint => _t('ratingEmptyHint');
  String get ratingReasonVerified => _t('ratingReasonVerified');
  String get ratingRuleVerifiedTitle => _t('ratingRuleVerifiedTitle');
  String get ratingRuleVerifiedDesc => _t('ratingRuleVerifiedDesc');
  String get ratingRulesNote1 => _t('ratingRulesNote1');
  String get ratingRulesNote2 => _t('ratingRulesNote2');
  String get ratingTotalPoints => _t('ratingTotalPoints');
  String get inventoryTitle => _t('inventoryTitle');
  String get inventoryTotalValue => _t('inventoryTotalValue');
  String inventoryLowCount(int n) =>
      _t('inventoryLowCount').replaceAll('{n}', '$n');
  String get inventoryEmptyTitle => _t('inventoryEmptyTitle');
  String get inventoryEmptySubtitle => _t('inventoryEmptySubtitle');
  String get inventoryRestock => _t('inventoryRestock');
  String get inventoryRestockTitle => _t('inventoryRestockTitle');
  String get inventoryHistory => _t('inventoryHistory');
  String get inventoryLow => _t('inventoryLow');
  String get inventoryOut => _t('inventoryOut');
  String inventoryDaysLeft(String n) =>
      _t('inventoryDaysLeft').replaceAll('{n}', n);
  String get inventoryStock => _t('inventoryStock');
  String get inventoryUnitPrice => _t('inventoryUnitPrice');
  String get inventoryValue => _t('inventoryValue');
  String get inventoryCount => _t('inventoryCount');
  String get inventoryCountHint => _t('inventoryCountHint');
  String get inventoryCountSaved => _t('inventoryCountSaved');
  String get inventoryMinStock => _t('inventoryMinStock');
  String get inventoryMinStockAuto => _t('inventoryMinStockAuto');
  String get inventoryNewIngredient => _t('inventoryNewIngredient');
  String get inventoryQuantity => _t('inventoryQuantity');
  String get inventoryTotalAmount => _t('inventoryTotalAmount');
  String get inventoryCashNote => _t('inventoryCashNote');
  String get inventoryRestockSaved => _t('inventoryRestockSaved');
  String get inventorySearchHint => _t('inventorySearchHint');
  String get inventoryTypeAll => _t('inventoryTypeAll');
  String get inventoryTypeConsumption => _t('inventoryTypeConsumption');
  String get inventoryHistoryEmpty => _t('inventoryHistoryEmpty');
  String get inventoryDeleteTitle => _t('inventoryDeleteTitle');
  String get inventoryDeleteBody => _t('inventoryDeleteBody');
  String inventoryLowBanner(String names) =>
      _t('inventoryLowBanner').replaceAll('{names}', names);
  String inventoryRemaining(String v) =>
      _t('inventoryRemaining').replaceAll('{v}', v);
  String get inventoryDate => _t('inventoryDate');
  String get inventoryToday => _t('inventoryToday');
  String get inventoryPickIngredient => _t('inventoryPickIngredient');
  String get inventoryValidation => _t('inventoryValidation');
  String get productionSettingsTitle => _t('productionSettingsTitle');
  String get productionSettingWithoutRecipe =>
      _t('productionSettingWithoutRecipe');
  String get productionSettingWithoutRecipeDesc =>
      _t('productionSettingWithoutRecipeDesc');
  String get productionOutQtyTitle => _t('productionOutQtyTitle');
  String get productionOutEnableWithoutRecipe =>
      _t('productionOutEnableWithoutRecipe');
  String get productionOutItemsEmpty => _t('productionOutItemsEmpty');
  String get productionOutTotalPieces => _t('productionOutTotalPieces');
  String get productionOutSaveChanges => _t('productionOutSaveChanges');
  String get productionEditTitle => _t('productionEditTitle');
  String get productionDetailProducts => _t('productionDetailProducts');
  String get recipeOutputsAdd => _t('recipeOutputsAdd');
  String get recipeOutputsAddHint => _t('recipeOutputsAddHint');
  String get recipeOutputsMultiHint => _t('recipeOutputsMultiHint');
  String get recipeOutputsPickTitle => _t('recipeOutputsPickTitle');
  String get recipeOutputsPickEmpty => _t('recipeOutputsPickEmpty');

  // ─── Mahsulot turlari (bread-categories) ───
  String get productCategoriesTitle => _t('productCategoriesTitle');
  String get productCategoriesEmptyTitle => _t('productCategoriesEmptyTitle');
  String get productCategoriesEmptySubtitle =>
      _t('productCategoriesEmptySubtitle');
  String get addProductCategoryModalTitle => _t('addProductCategoryModalTitle');
  String get addProductCategoryModalSubtitle =>
      _t('addProductCategoryModalSubtitle');
  String get productCategoriesNameLabel => _t('productCategoriesNameLabel');
  String get productCategoriesNameHint => _t('productCategoriesNameHint');
  String get sellingPriceLabel => _t('sellingPriceLabel');
  String get sellingPriceHint => _t('sellingPriceHint');
  String get currencyPickerLabel => _t('currencyPickerLabel');
  String get productCategoriesAddCta => _t('productCategoriesAddCta');
  String get snackbarFillAllFields => _t('snackbarFillAllFields');
  String get snackbarErrorGeneric => _t('snackbarErrorGeneric');
  String get actionAdd => _t('actionAdd');
  String get actionSave => _t('actionSave');
  String get editProductCategoryModalTitle =>
      _t('editProductCategoryModalTitle');
  String get editIngredientModalTitle => _t('editIngredientModalTitle');
  String snackbarCategoryAdded(String name) =>
      _t('snackbarCategoryAdded').replaceAll('{name}', name);
  String snackbarCategoryDeleted(String name) =>
      _t('snackbarCategoryDeleted').replaceAll('{name}', name);
  String snackbarCategoryUpdated(String name) =>
      _t('snackbarCategoryUpdated').replaceAll('{name}', name);

  // ─── Xom ashyolar (ingredients) ───
  String get ingredientsEmptyTitle => _t('ingredientsEmptyTitle');
  String get ingredientsEmptySubtitle => _t('ingredientsEmptySubtitle');
  String get addIngredientModalTitle => _t('addIngredientModalTitle');
  String get addIngredientModalSubtitle => _t('addIngredientModalSubtitle');
  String get ingredientNameLabel => _t('ingredientNameLabel');
  String get ingredientNameHint => _t('ingredientNameHint');
  String get ingredientUnitFieldLabel => _t('ingredientUnitFieldLabel');
  String get ingredientPricePerUnitLabel => _t('ingredientPricePerUnitLabel');

  /// Dinamik narx sarlavhasi: tanlangan birlik nomi `{unit}` o'rniga qo'yiladi.
  ///
  /// Misol: tanlangan birlik `kilogram` bo'lsa → `1 kilogram narxini kiriting`.
  String ingredientPricePerUnitLabelDynamic(String unit) =>
      _t('ingredientPricePerUnitLabelDynamic').replaceAll('{unit}', unit);

  /// Mahsulot uchun dinamik sotuv narxi sarlavhasi.
  ///
  /// Misol: tanlangan birlik `dona` bo'lsa → `1 dona sotuv narxi`.
  String productSellingPriceLabelDynamic(String unit) =>
      _t('productSellingPriceLabelDynamic').replaceAll('{unit}', unit);
  String get ingredientsAddCta => _t('ingredientsAddCta');
  String get ingredientAddHeroTitle => _t('ingredientAddHeroTitle');
  String get ingredientPriceHintBanner => _t('ingredientPriceHintBanner');
  String get ingredientUnitChipsLabel => _t('ingredientUnitChipsLabel');
  String get ingredientPriceInfoTitle => _t('ingredientPriceInfoTitle');
  String get ingredientPriceInfoBody => _t('ingredientPriceInfoBody');
  String get gotIt => _t('gotIt');
  String ingredientUnitLabel(String code) {
    switch (code) {
      case 'kg':
        return _t('ingredientUnit_kg');
      case 'gram':
        return _t('ingredientUnit_gram');
      case 'litr':
        return _t('ingredientUnit_litr');
      case 'dona':
        return _t('ingredientUnit_dona');
      default:
        return code;
    }
  }

  String snackbarIngredientAdded(String name) =>
      _t('snackbarIngredientAdded').replaceAll('{name}', name);
  String snackbarIngredientDeleted(String name) =>
      _t('snackbarIngredientDeleted').replaceAll('{name}', name);
  String snackbarIngredientUpdated(String name) =>
      _t('snackbarIngredientUpdated').replaceAll('{name}', name);

  static String _settingsBizGroup(String? key) {
    if (key == null) return 'default';
    if (const {'bakery', 'samsa', 'sweets'}.contains(key)) return 'bakery';
    if (const {'shashlik', 'meat'}.contains(key)) return 'grill';
    if (const {'fastfood', 'restaurant', 'beverages'}.contains(key)) {
      return 'restaurant';
    }
    return 'default';
  }

  // ─── Profile ───
  String get general => _t('general');
  String get manageAndSwitch => _t('manageAndSwitch');
  String get staff => _t('staff');
  String get staffManagement => _t('staffManagement');
  String get darkMode => _t('darkMode');
  String get enabled => _t('enabled');
  String get disabled => _t('disabled');
  String get language => _t('language');
  String get languageSelectTitle => _t('languageSelectTitle');
  String get languageSelectSubtitle => _t('languageSelectSubtitle');
  String get onboardingContinue => _t('onboardingContinue');
  // ─── Biznes yaratish: nom va joylashuv ───
  String get shopNameQuestion => _t('shopNameQuestion');
  String get shopOptional => _t('shopOptional');
  String get shopMyLocation => _t('shopMyLocation');
  String get shopPickOnMap => _t('shopPickOnMap');
  String get shopConfirmLocation => _t('shopConfirmLocation');
  String get shopMoveMapHint => _t('shopMoveMapHint');
  String get shopAddressLoading => _t('shopAddressLoading');
  String get shopLocationChange => _t('shopLocationChange');

  // ─── Kirish oqimi (telefon → parol yoki SMS kod → ixtiyoriy parol) ───
  String get authPhoneTitle => _t('authPhoneTitle');
  String get authPasswordTitle => _t('authPasswordTitle');
  String get authLoginWithCode => _t('authLoginWithCode');
  String get authCodeTitle => _t('authCodeTitle');
  String authCodeSentTo(String phone) =>
      _t('authCodeSentTo').replaceAll('{phone}', phone);
  String get authChangeNumber => _t('authChangeNumber');
  String get authSetPasswordSubtitle => _t('authSetPasswordSubtitle');
  String get authRepeatPassword => _t('authRepeatPassword');
  String get authPasswordsMismatch => _t('authPasswordsMismatch');
  String get authSave => _t('authSave');
  String get authLater => _t('authLater');

  /// Tanishtiruv slaydidagi 3 ta qisqa band: [slide] 1..3, [point] 'a'..'c'.
  String onboardingPoint(int slide, String point) => _t('ob$slide$point');

  String get authErrorGoogleNoToken => _t('authErrorGoogleNoToken');
  String get authErrorAppleNoToken => _t('authErrorAppleNoToken');
  String get authErrorGoogleUnsupported => _t('authErrorGoogleUnsupported');
  String get verifiedAccount => _t('verifiedAccount');
  String get verifiedAccountDesc => _t('verifiedAccountDesc');
  String get aboutApp => _t('aboutApp');
  String get aboutAppDescription => _t('aboutAppDescription');
  String get developer => _t('developer');
  String get website => _t('website');
  String get support => _t('support');
  String get version => _t('version');
  String get logout => _t('logout');
  String get unknown => _t('unknown');
  // ─── Employees (Xodimlar) ───
  String get employeesTitle => _t('employeesTitle');
  String get employeesMenuDesc => _t('employeesMenuDesc');
  String get addEmployee => _t('addEmployee');
  String get employeeNameLabel => _t('employeeNameLabel');
  String get employeePhoneLabel => _t('employeePhoneLabel');
  String get employeePasswordLabel => _t('employeePasswordLabel');
  String get employeesEmptyTitle => _t('employeesEmptyTitle');
  String get employeesEmptyDesc => _t('employeesEmptyDesc');
  String get employeeSeatActive => _t('employeeSeatActive');
  String get employeeSeatPastDue => _t('employeeSeatPastDue');
  String get employeeSeatRenews => _t('employeeSeatRenews');
  String get employeeFreeSlotsLeft => _t('employeeFreeSlotsLeft');
  String get employeeNoFreeSlots => _t('employeeNoFreeSlots');
  String get employeeFridayDiscount => _t('employeeFridayDiscount');
  String get employeeConfirmTitle => _t('employeeConfirmTitle');
  String get employeeConfirmSentTo => _t('employeeConfirmSentTo');
  String get employeeCodeLabel => _t('employeeCodeLabel');
  String get employeeConfirmBtn => _t('employeeConfirmBtn');
  String get employeeCreatedMsg => _t('employeeCreatedMsg');
  String get employeeRemoveTitle => _t('employeeRemoveTitle');
  String get employeeRemoveConfirm => _t('employeeRemoveConfirm');
  String get employeeRemovedMsg => _t('employeeRemovedMsg');
  String get employeePermsTitle => _t('employeePermsTitle');
  String get employeePermsDesc => _t('employeePermsDesc');
  String get employeePermsSaved => _t('employeePermsSaved');
  String get employeeSaveBtn => _t('employeeSaveBtn');
  String get employeeContinueBtn => _t('employeeContinueBtn');
  String get permViewReports => _t('permViewReports');
  String get permManageProducts => _t('permManageProducts');
  String get permManageRecipes => _t('permManageRecipes');
  String get permManageProduction => _t('permManageProduction');
  String get permManageExpenses => _t('permManageExpenses');
  String get permManageSales => _t('permManageSales');
  // ─── Orders & Customers ───
  String get ordersNewTitle => _t('ordersNewTitle');
  String get ordersEditTitle => _t('ordersEditTitle');
  String get ordersDetailTitle => _t('ordersDetailTitle');
  String get ordersTabToday => _t('ordersTabToday');
  String get ordersTabTomorrow => _t('ordersTabTomorrow');
  String get ordersTabAll => _t('ordersTabAll');
  String get ordersFilterAll => _t('ordersFilterAll');
  String get ordersStatusActive => _t('ordersStatusActive');
  String get ordersStatusDelivered => _t('ordersStatusDelivered');
  String get ordersStatusCancelled => _t('ordersStatusCancelled');
  String get ordersEmpty => _t('ordersEmpty');
  String get ordersEmptyDesc => _t('ordersEmptyDesc');
  String get ordersPaid => _t('ordersPaid');
  String get ordersUnpaid => _t('ordersUnpaid');
  String get ordersPartiallyPaid => _t('ordersPartiallyPaid');
  String get ordersDeliverAction => _t('ordersDeliverAction');
  String get ordersDeliverTitle => _t('ordersDeliverTitle');
  String get ordersRemainingLabel => _t('ordersRemainingLabel');
  String get ordersPaymentNowLabel => _t('ordersPaymentNowLabel');
  String get ordersFillAll => _t('ordersFillAll');
  String get ordersPayLater => _t('ordersPayLater');
  String get ordersPayLaterHint => _t('ordersPayLaterHint');
  String get ordersDeliverConfirm => _t('ordersDeliverConfirm');
  String get ordersDelivered => _t('ordersDelivered');
  String get ordersPaymentAdded => _t('ordersPaymentAdded');
  String get ordersSelectCustomerRequired => _t('ordersSelectCustomerRequired');

  String get ordersDeliveredAt => _t('ordersDeliveredAt');
  String get ordersAddPayment => _t('ordersAddPayment');
  String get ordersPaymentAmountLabel => _t('ordersPaymentAmountLabel');
  String get ordersPaymentDateLabel => _t('ordersPaymentDateLabel');
  String get ordersPaymentNoteLabel => _t('ordersPaymentNoteLabel');
  String get ordersPaymentExceeds => _t('ordersPaymentExceeds');
  String get ordersPaymentsTitle => _t('ordersPaymentsTitle');
  String get ordersNoPayments => _t('ordersNoPayments');
  String get ordersItemsTitle => _t('ordersItemsTitle');
  String get ordersProductLabel => _t('ordersProductLabel');
  String get ordersAddItem => _t('ordersAddItem');
  String get ordersNoProducts => _t('ordersNoProducts');
  String get ordersUnitPriceLabel => _t('ordersUnitPriceLabel');
  String get ordersCustomerTitle => _t('ordersCustomerTitle');
  String get ordersExistingCustomer => _t('ordersExistingCustomer');
  String get ordersNewCustomer => _t('ordersNewCustomer');
  String get ordersSelectCustomer => _t('ordersSelectCustomer');
  String get ordersSearchCustomer => _t('ordersSearchCustomer');
  String get ordersNoCustomers => _t('ordersNoCustomers');
  String get ordersCustomerNameLabel => _t('ordersCustomerNameLabel');
  String get ordersDeliveryTitle => _t('ordersDeliveryTitle');
  String get ordersDeliveryDateLabel => _t('ordersDeliveryDateLabel');
  String get ordersDeliveryTimeLabel => _t('ordersDeliveryTimeLabel');
  String get ordersOtherDate => _t('ordersOtherDate');
  String get ordersAdvanceLabel => _t('ordersAdvanceLabel');
  String get ordersAdvanceExceeds => _t('ordersAdvanceExceeds');
  String get ordersRemainingAfterAdvance => _t('ordersRemainingAfterAdvance');
  String get ordersTotalBelowPaid => _t('ordersTotalBelowPaid');
  String get ordersNoteLabel => _t('ordersNoteLabel');
  String get ordersNotePlaceholder => _t('ordersNotePlaceholder');
  String get ordersCreated => _t('ordersCreated');
  String get ordersUpdated => _t('ordersUpdated');
  String get ordersCancelOrder => _t('ordersCancelOrder');
  String get ordersCancelTitle => _t('ordersCancelTitle');
  String get ordersCancelDescription => _t('ordersCancelDescription');
  String get ordersCancelledToast => _t('ordersCancelledToast');
  String get ordersDeleteDescription => _t('ordersDeleteDescription');
  String get ordersDeletedToast => _t('ordersDeletedToast');
  String get ordersNotFound => _t('ordersNotFound');
  String get ordersSummaryPaid => _t('ordersSummaryPaid');
  String get ordersNotActiveEdit => _t('ordersNotActiveEdit');
  String get ordersCreate => _t('ordersCreate');
  String get ordersTotalLabel => _t('ordersTotalLabel');
  String get ordersLoadMore => _t('ordersLoadMore');
  String get customersTitle => _t('customersTitle');
  String get customersNewTitle => _t('customersNewTitle');
  String get customersEditTitle => _t('customersEditTitle');
  String get customersDetailTitle => _t('customersDetailTitle');
  String get customersEmpty => _t('customersEmpty');
  String get customersEmptyDesc => _t('customersEmptyDesc');
  String get customersCreated => _t('customersCreated');
  String get customersUpdated => _t('customersUpdated');
  String get customersDeleted => _t('customersDeleted');
  String get customersDeleteTitle => _t('customersDeleteTitle');
  String get customersDeleteConfirm => _t('customersDeleteConfirm');
  String get customersNoteLabel => _t('customersNoteLabel');
  String get customersNameLabel => _t('customersNameLabel');
  String get customersOrdersHistory => _t('customersOrdersHistory');
  String get customersSearchHint => _t('customersSearchHint');
  String get customersCreateOrder => _t('customersCreateOrder');
  String get customersNotFound => _t('customersNotFound');
  String get permManageOrders => _t('permManageOrders');
  String get permManageOrdersDesc => _t('permManageOrdersDesc');
  String get noPermissionTitle => _t('noPermissionTitle');
  String get featureNotEnabledTitle => _t('featureNotEnabledTitle');
  String get featureNotEnabledDesc => _t('featureNotEnabledDesc');
  String get telegramLinkPromptTitle => _t('telegramLinkPromptTitle');
  String get telegramLinkPromptDesc => _t('telegramLinkPromptDesc');
  String get telegramLinkPromptAction => _t('telegramLinkPromptAction');
  String get noPermissionDesc => _t('noPermissionDesc');
  String get quantityLabel => _t('quantityLabel');

  String get profileInfo => _t('profileInfo');
  String get phoneNumber => _t('phoneNumber');
  String get email => _t('email');
  String get telegram => _t('telegram');
  String get linked => _t('linked');
  String get notLinked => _t('notLinked');
  String get link => _t('link');
  String get changePhoto => _t('changePhoto');
  String get takePhoto => _t('takePhoto');
  String get personalInfo => _t('personalInfo');
  String get pressBackAgainToExit => _t('pressBackAgainToExit');
  String get editAction => _t('editAction');
  String get deleteExpense => _t('deleteExpense');
  String get deleteExpenseConfirm => _t('deleteExpenseConfirm');
  String get expenseDeleted => _t('expenseDeleted');
  String get expenseUpdated => _t('expenseUpdated');
  String get expenseDeleteFailed => _t('expenseDeleteFailed');
  String get expenseUpdateFailed => _t('expenseUpdateFailed');
  String get undo => _t('undo');
  String get editExpense => _t('editExpense');
  String get aboutTagline => _t('aboutTagline');
  String get aboutWhyTitle => _t('aboutWhyTitle');
  String get aboutWhyBody => _t('aboutWhyBody');
  String get aboutFeaturesTitle => _t('aboutFeaturesTitle');
  String get featProductionTitle => _t('featProductionTitle');
  String get featProductionDesc => _t('featProductionDesc');
  String get featExpensesTitle => _t('featExpensesTitle');
  String get featExpensesDesc => _t('featExpensesDesc');
  String get featReturnsTitle => _t('featReturnsTitle');
  String get featReturnsDesc => _t('featReturnsDesc');
  String get featReportsTitle => _t('featReportsTitle');
  String get featReportsDesc => _t('featReportsDesc');
  String get featMultiShopTitle => _t('featMultiShopTitle');
  String get featMultiShopDesc => _t('featMultiShopDesc');
  String get featRecipesTitle => _t('featRecipesTitle');
  String get featRecipesDesc => _t('featRecipesDesc');
  String get featMultiLangTitle => _t('featMultiLangTitle');
  String get featMultiLangDesc => _t('featMultiLangDesc');
  String get featDarkModeTitle => _t('featDarkModeTitle');
  String get featDarkModeDesc => _t('featDarkModeDesc');
  String get aboutContactTitle => _t('aboutContactTitle');
  String get aboutTelegramChannel => _t('aboutTelegramChannel');
  String get aboutInstagram => _t('aboutInstagram');
  String get aboutSupport => _t('aboutSupport');
  String get aboutWebsite => _t('aboutWebsite');
  String get loginMethods => _t('loginMethods');
  String get editName => _t('editName');
  String get editEmail => _t('editEmail');
  String get profileUpdated => _t('profileUpdated');
  String get invalidEmail => _t('invalidEmail');
  String get nameRequired => _t('nameRequired');
  String get readOnly => _t('readOnly');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get removePhoto => _t('removePhoto');
  String get removePhotoConfirm => _t('removePhotoConfirm');
  String get remove => _t('remove');
  String get uploadingPhoto => _t('uploadingPhoto');
  String get photoUpdated => _t('photoUpdated');
  String get photoRemoved => _t('photoRemoved');
  String get photoUploadFailed => _t('photoUploadFailed');
  String get businessOwner => _t('businessOwner');
  String get seller => _t('seller');
  String get profileInfoDesc => _t('profileInfoDesc');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountDesc => _t('deleteAccountDesc');
  String get deleteAccountConfirm => _t('deleteAccountConfirm');
  String get deleteAccountTitle => _t('deleteAccountTitle');
  String get deleteAccountWarning => _t('deleteAccountWarning');
  String get deleteAccountContinue => _t('deleteAccountContinue');
  String get deleteAccountFinalTitle => _t('deleteAccountFinalTitle');
  String get deleteAccountFinalWarning => _t('deleteAccountFinalWarning');
  String get deleteAccountProcessing => _t('deleteAccountProcessing');
  String get deleteAccountSuccess => _t('deleteAccountSuccess');
  String get deleteAccountFailed => _t('deleteAccountFailed');
  String get signInWithApple => _t('signInWithApple');
  String get appleSignInFailed => _t('appleSignInFailed');
  String get signInWithGoogle => _t('signInWithGoogle');
  String get googleSignInFailed => _t('googleSignInFailed');
  String get cancel => _t('cancel');
  String get delete => _t('delete');
  String get privacyPolicy => _t('privacyPolicy');
  String get privacyPolicyDesc => _t('privacyPolicyDesc');
  String get termsOfService => _t('termsOfService');
  String get termsOfServiceDesc => _t('termsOfServiceDesc');

  // ─── Aloqa / Tizim havolalari (Profil pastki bo'lim) ───
  String get contactSection => _t('contactSection');
  String get socialChannels => _t('socialChannels');
  String get socialChannelsDesc => _t('socialChannelsDesc');
  String get supportContact => _t('supportContact');
  String get supportContactDesc => _t('supportContactDesc');

  String get account => _t('account');
  String get logoutDesc => _t('logoutDesc');
  String get logoutConfirm => _t('logoutConfirm');
  String get madeInUzbekistan => _t('madeInUzbekistan');
  String get goBack => _t('goBack');

  // ─── Devices (multi-device) ───
  String get notificationsTitle => _t('notificationsTitle');
  String get notificationsMenuDesc => _t('notificationsMenuDesc');
  String get notificationsEmptyTitle => _t('notificationsEmptyTitle');
  String get notificationsEmptyDesc => _t('notificationsEmptyDesc');
  String get notificationsMarkAllRead => _t('notificationsMarkAllRead');
  String get notificationsAllRead => _t('notificationsAllRead');
  String get notificationsDeleted => _t('notificationsDeleted');
  String get notificationsSettings => _t('notificationsSettings');
  String get notifPrefAll => _t('notifPrefAll');
  String get notifPrefAllDesc => _t('notifPrefAllDesc');
  String get notifPrefsNote => _t('notifPrefsNote');
  String get statsChartTitle => _t('statsChartTitle');
  String get statsIncome => _t('statsIncome');
  String get statsExpense => _t('statsExpense');
  String get statsProfit => _t('statsProfit');
  String get statsTotalsTitle => _t('statsTotalsTitle');
  String get statsIngredientCost => _t('statsIngredientCost');
  String get statsExternalExpenses => _t('statsExternalExpenses');
  String get statsEmptyDesc => _t('statsEmptyDesc');
  String get statsTrueCostTitle => _t('statsTrueCostTitle');
  String get statsTrueCostInfoTitle => _t('statsTrueCostInfoTitle');
  String get statsTrueCostInfoBody => _t('statsTrueCostInfoBody');
  String get changePasswordTitle => _t('changePasswordTitle');
  String get changePasswordMenuDesc => _t('changePasswordMenuDesc');
  String get setPasswordTitle => _t('setPasswordTitle');
  String get setPasswordHint => _t('setPasswordHint');
  String get currentPasswordHint => _t('currentPasswordHint');
  String get passwordChangedSuccess => _t('passwordChangedSuccess');
  String get passwordMinHint => _t('passwordMinHint');
  String get devicesTitle => _t('devicesTitle');
  String get devicesMenuDesc => _t('devicesMenuDesc');
  String get devicesEmptyTitle => _t('devicesEmptyTitle');
  String get devicesEmptyDesc => _t('devicesEmptyDesc');
  String get deviceCurrent => _t('deviceCurrent');
  String get deviceLastActive => _t('deviceLastActive');
  String get deviceUnknown => _t('deviceUnknown');
  String get deviceRevoke => _t('deviceRevoke');
  String get deviceRevokeTitle => _t('deviceRevokeTitle');
  String get deviceRevokeConfirm => _t('deviceRevokeConfirm');
  String get deviceRevokeCurrentConfirm => _t('deviceRevokeCurrentConfirm');
  String get deviceRevokedMsg => _t('deviceRevokedMsg');
  String get deviceRevokeFailed => _t('deviceRevokeFailed');

  String get copyAction => _t('copyAction');
  String get copiedMsg => _t('copiedMsg');

  // ─── Onboarding ───
  String get onboardingTitle1 => _t('onboardingTitle1');
  String get onboardingDesc1 => _t('onboardingDesc1');
  String get onboardingTitle2 => _t('onboardingTitle2');
  String get onboardingDesc2 => _t('onboardingDesc2');
  String get onboardingTitle3 => _t('onboardingTitle3');
  String get onboardingDesc3 => _t('onboardingDesc3');
  String get skip => _t('skip');
  String get next => _t('next');
  String get getStarted => _t('getStarted');

  // ─── Auth ───
  String get welcomeBack => _t('welcomeBack');
  String get loginSubtitle => _t('loginSubtitle');
  String get password => _t('password');
  String get enterPhone => _t('enterPhone');
  String get enterPassword => _t('enterPassword');
  String get loginButton => _t('loginButton');
  String get noAccount => _t('noAccount');
  String get registerLink => _t('registerLink');
  String get tryAgain => _t('tryAgain');
  String get noInternet => _t('noInternet');
  String get appTagline => _t('appTagline');
  String get firstTimeHint => _t('firstTimeHint');
  String get createNewAccount => _t('createNewAccount');
  String get registerTitle => _t('registerTitle');
  String get registerSubtitle => _t('registerSubtitle');
  String get fullNameHint => _t('fullNameHint');
  String get enterName => _t('enterName');
  String get confirmPasswordHint => _t('confirmPasswordHint');
  String get passwordsNotMatch => _t('passwordsNotMatch');
  String get otpTitle => _t('otpTitle');
  String otpSentTo(String phone) =>
      _t('otpSentTo').replaceAll('{phone}', phone);
  String get resendCode => _t('resendCode');
  String resendIn(String time) => _t('resendIn').replaceAll('{time}', time);
  String get codeNotReceived => _t('codeNotReceived');
  String get smsHelpTitle => _t('smsHelpTitle');
  String get smsHelpCauses => _t('smsHelpCauses');
  String get smsSpamTitle => _t('smsSpamTitle');
  String get smsSpamBody => _t('smsSpamBody');
  String get smsBalanceTitle => _t('smsBalanceTitle');
  String get smsBalanceBody => _t('smsBalanceBody');
  String get understood => _t('understood');
  String get policyLoginPrefix => _t('policyLoginPrefix');
  String get policyRegisterPrefix => _t('policyRegisterPrefix');
  String get policyAnd => _t('policyAnd');
  String get policySuffix => _t('policySuffix');
  String get policyTerms => _t('policyTerms');
  String get policyPrivacy => _t('policyPrivacy');
  String get stepForm => _t('stepForm');
  String get stepVerify => _t('stepVerify');
  String get stepEnterApp => _t('stepEnterApp');
  String get phoneExistsTitle => _t('phoneExistsTitle');
  String phoneExistsBody(String phone) =>
      _t('phoneExistsBody').replaceAll('{phone}', phone);
  String get cancelShort => _t('cancelShort');
  String socialComingSoon(String name) =>
      _t('socialComingSoon').replaceAll('{name}', name);

  // ─── Telegram Auth ───
  String get telegramConnecting => _t('telegramConnecting');
  String get telegramConnectingHint => _t('telegramConnectingHint');
  String get telegramWaitingTitle => _t('telegramWaitingTitle');
  String get telegramWaitingHint => _t('telegramWaitingHint');
  String get telegramOpenAgain => _t('telegramOpenAgain');
  String get telegramRetry => _t('telegramRetry');
  String get telegramBackToLogin => _t('telegramBackToLogin');
  String get telegramSessionExpired => _t('telegramSessionExpired');

  // ─── Telegram Connect (profilga bog'lash) ───
  String get tgConnectTitle => _t('tgConnectTitle');
  String get tgConnectSubtitle => _t('tgConnectSubtitle');
  String get tgConnectStep1 => _t('tgConnectStep1');
  String get tgConnectStep2 => _t('tgConnectStep2');
  String get tgConnectStep3 => _t('tgConnectStep3');
  String get tgConnectOpen => _t('tgConnectOpen');
  String get tgConnectWaitingTitle => _t('tgConnectWaitingTitle');
  String get tgConnectWaitingHint => _t('tgConnectWaitingHint');
  String get tgConnectSuccessTitle => _t('tgConnectSuccessTitle');
  String get tgConnectSuccessHint => _t('tgConnectSuccessHint');
  String get tgConnectErrorTitle => _t('tgConnectErrorTitle');
  String get tgConnectErrorHint => _t('tgConnectErrorHint');
  String get loginInfoPrefix => _t('loginInfoPrefix');
  String get loginInfoAction => _t('loginInfoAction');
  String get loginInfoSuffix => _t('loginInfoSuffix');
  String get tapMapToSelect => _t('tapMapToSelect');
  String get locationPermDenied => _t('locationPermDenied');
  String get locationError => _t('locationError');

  // Tutorial
  String get tutorialStep1Title => _t('tutorialStep1Title');
  String get tutorialStep1Desc => _t('tutorialStep1Desc');
  String get tutorialStep2Title => _t('tutorialStep2Title');
  String get tutorialStep2Desc => _t('tutorialStep2Desc');
  String get tutorialStep3Title => _t('tutorialStep3Title');
  String get tutorialStep3Desc => _t('tutorialStep3Desc');
  String get tutorialGoAction => _t('tutorialGoAction');
  String get tutorialSkip => _t('tutorialSkip');
  String get tutorialStep4Title => _t('tutorialStep4Title');
  String get tutorialStep4Desc => _t('tutorialStep4Desc');
  String get tutorialGoSetup => _t('tutorialGoSetup');
  String get tutorialGoSetupSub => _t('tutorialGoSetupSub');
  String get tutorialTapAdd => _t('tutorialTapAdd');
  // New tutorial keys
  String get tutorialProductIncomeTitle => _t('tutorialProductIncomeTitle');
  String get tutorialProductIncomeDesc => _t('tutorialProductIncomeDesc');
  String get tutorialOpenCardTitle => _t('tutorialOpenCardTitle');
  String get tutorialOpenCardDesc => _t('tutorialOpenCardDesc');
  String get tutorialSettingsHintTitle => _t('tutorialSettingsHintTitle');
  String get tutorialSettingsHintMessage => _t('tutorialSettingsHintMessage');

  // ─── Business Type / Shop Create ───
  String get createBusiness => _t('createBusiness');
  String get businessTypeStep => _t('businessTypeStep');
  String get businessDetailsStep => _t('businessDetailsStep');
  String get businessLocationStep => _t('businessLocationStep');
  String get selectBusinessType => _t('selectBusinessType');
  String get selectBusinessTypeDesc => _t('selectBusinessTypeDesc');
  String get businessDetailsTitle => _t('businessDetailsTitle');
  String get businessDetailsDesc => _t('businessDetailsDesc');
  String get businessName => _t('businessName');
  String get businessDescHint => _t('businessDescHint');
  String get description => _t('description');
  String get address => _t('address');
  String get businessLocationTitle => _t('businessLocationTitle');
  String get businessLocationDesc => _t('businessLocationDesc');
  String get useGpsLocation => _t('useGpsLocation');
  String get fetchingLocation => _t('fetchingLocation');
  String get locationSaved => _t('locationSaved');
  String get orManualAddress => _t('orManualAddress');
  String get addressHint => _t('addressHint');
  String get locationOptionalNote => _t('locationOptionalNote');
  String get businessCreated => _t('businessCreated');
  String get startWorking => _t('startWorking');
  String get fieldRequired => _t('fieldRequired');
  String get continueWizard => _t('continueWizard');
  String get customBusinessTypeInfo => _t('customBusinessTypeInfo');
  String get customBusinessTypeHint => _t('customBusinessTypeHint');
  String get businessNameHint => _t('businessNameHint');
  String get businessNameRequired => _t('businessNameRequired');
  String get businessNameMinLength => _t('businessNameMinLength');
  String get selectCurrency => _t('selectCurrency');
  String get selectCurrencyDesc => _t('selectCurrencyDesc');
  String get gpsAutoDetectSubtitle => _t('gpsAutoDetectSubtitle');
  String get orDivider => _t('orDivider');
  String get manualAddressLabel => _t('manualAddressLabel');
  String get createBusinessSubmit => _t('createBusinessSubmit');

  String termBatchUnit(String unit) => unit;
  String businessCreatedDesc(String name) =>
      _t('businessCreatedDesc').replaceAll('{name}', name);

  /// BuildContext bo‘lmaganda (masalan, [ApiException]) — joriy til kodi bilan.
  static String apiClientString(String localeCode, String key) {
    final direct = _all[localeCode];
    if (direct != null) {
      return direct[key] ?? _all['uz']![key] ?? key;
    }
    final lang = localeCode.split('_').first.split('-').first;
    return _all[lang]?[key] ?? _all['uz']![key] ?? key;
  }

  // ─── All translations ───
  static const _all = <String, Map<String, String>>{
    'uz': _uz,
    'uz_CYRL': _uzCyrl,
    'ru': _ru,
    'kk': _kk,
    'ky': _ky,
    'tr': _tr,
    'en': kEnTranslations,
  };

  static const _uz = {
    'inventorySave': 'Saqlash',
    'inventoryAuto': 'Avtomatik',
    'ratingYourPlace': 'Sizning o\'rningiz',
    'ratingLeaderNow': 'Siz yetakchisiz! O\'rningizni saqlab qoling',
    'ratingToNext': '{place}-o\'ringa chiqish uchun yana {n} ball',
    'ratingWouldBe':
        'Hisobingiz tasdiqlansa, hozir {place}-o\'rinda bo\'lardingiz',
    'ratingNotListedShort':
        'Reytingda faqat tasdiqlangan bizneslar ko\'rinadi. Ballaringiz yig\'ilib boryapti.',
    'ratingLeaders': 'Yetakchilar',
    'ratingBusinessesCount': '{n} ta biznes',
    'ratingPlaceLabel': 'O\'rin',
    'ratingPointsLabel': 'Ball',
    'ratingPreviewTitle': 'Reytingda shunday ko\'rinasiz',
    'ratingExtraInfo': 'Qo\'shimcha ma\'lumotlar',
    'ratingPhoneMissingTitle': 'Telefon raqam ulanmagan',
    'ratingPhoneMissingBody':
        'Siz telefon raqam bilan emas, email orqali ro\'yxatdan o\'tgansiz. Reytingda raqam ko\'rinishi uchun profilingizga telefon raqamingizni ulang.',
    'ratingPhoneLink': 'Raqam ulash',
    'linkPhoneAction': 'Ulash',
    'linkPhoneTitle': 'Telefon raqam ulash',
    'linkPhoneNewTitle': 'Telefon raqamingiz',
    'linkPhoneSubtitle':
        'Raqamingizga tasdiqlash kodi yuboriladi. Keyin shu raqam bilan ham kira olasiz.',
    'linkPhoneSuccess': 'Telefon raqam ulandi.',
    'imagePick': 'Rasm tanlash',
    'imageChange': 'Rasmni almashtirish',
    'imageRemove': 'Rasmni o\'chirish',
    'ratingTitle': 'Reyting',
    'ratingPoints': 'ball',
    'ratingMyRank': '{rank}-o\'rin · {total} ta biznes ichida',
    'ratingPlace': '{rank}-o\'rin',
    'ratingHistory': 'Ball tarixi',
    'ratingRules': 'Reyting shartlari',
    'ratingSettings': 'Reyting sozlamalari',
    'ratingEmpty': 'Hozircha reytingda bizneslar yo\'q',
    'ratingYou': 'siz',
    'ratingReasonProduction': 'Mahsulot chiqargan kun uchun',
    'ratingReasonSetup': 'Sozlamalarni to\'liq sozlagani uchun',
    'ratingReasonOther': 'Bonus ball',
    'ratingAwardTitle': 'Ball qo\'shildi!',
    'ratingAwardTotal': 'Jami: {n} ball',
    'ratingAwardOk': 'Ajoyib!',
    'ratingRulesIntro': 'Ball qanday yig\'iladi?',
    'ratingRuleProductionTitle': 'Har kuni mahsulot chiqarish',
    'ratingRuleProductionDesc':
        '"Mahsulot chiqdi" kiritgan har bir kun uchun — kuniga bir marta.',
    'ratingRuleSetupTitle': 'Sozlamalarni to\'liq sozlash',
    'ratingRuleSetupDesc':
        'Mahsulot, xom ashyo va retseptni kiritganingizda — bir marta.',
    'ratingRulesNoteTitle': 'Muhim',
    'ratingRulesNote3':
        'Ball teng bo\'lsa, oldinroq qo\'shilgan biznes yuqorida turadi.',
    'ratingRulesNote4': '1, 2 va 3-o\'rinlar alohida belgilanadi.',
    'ratingSettingsAuto':
        'Biznes nomi, rasmi va bali reytingda avtomatik ko\'rinadi. Quyida yana nimalar ko\'rinishini tanlang.',
    'ratingBusinessPhoto': 'Biznes rasmi',
    'ratingShowPhone': 'Telefon raqam ko\'rinsin',
    'ratingShowProducts': 'Mahsulotlar ko\'rinsin',
    'ratingShowProductsHint':
        'Mahsulot turlari rasmi bilan ko\'rinadi. Rasmlarni Sozlamalar → Mahsulotlar bo\'limida qo\'shing.',
    'ratingShowLocation': 'Joylashuv ko\'rinsin',
    'ratingLocationDetect': 'Aniqlash',
    'ratingLocationUpdate': 'Yangilash',
    'ratingLocationNone': 'Joylashuv hali aniqlanmagan',
    'ratingSettingsSaved': 'Sozlamalar saqlandi',
    'ratingCall': 'Qo\'ng\'iroq',
    'ratingOpenMap': 'Xaritada',
    'ratingProducts': 'Mahsulotlar',
    'ratingNoExtraInfo': 'Biznes qo\'shimcha ma\'lumot ulashmagan.',
    'ratingHistoryEmpty': 'Hozircha ball yo\'q',
    'ratingNotListedTitle': 'Hali reytingda emassiz',
    'ratingNotListedBody':
        'Reytingda faqat tasdiqlangan bizneslar ko\'rinadi. Ballaringiz baribir yig\'ilib boradi — hisobingiz tasdiqlangach, darhol o\'z o\'rningizni egallaysiz.',
    'ratingEmptyHint': 'Tasdiqlangan bizneslar shu yerda ko\'rinadi.',
    'ratingReasonVerified': 'Hisob tasdiqlangani uchun',
    'ratingRuleVerifiedTitle': 'Tasdiqlangan hisob',
    'ratingRuleVerifiedDesc':
        'Hisobingiz tasdiqlanganda — har bir muddat uchun.',
    'ratingRulesNote1': 'Reytingda faqat tasdiqlangan bizneslar ko\'rinadi.',
    'ratingRulesNote2':
        'Ball hamma bizneslarga yig\'iladi — hisobingiz tasdiqlangach, to\'plagan ballaringiz bilan reytingga chiqasiz.',
    'ratingTotalPoints': 'Jami ball',
    'inventoryTitle': 'Xomashyo ombori',
    'inventoryTotalValue': 'Ombordagi qiymat',
    'inventoryLowCount': '{n} ta kam qoldi',
    'inventoryEmptyTitle': 'Ombor hali bo‘sh',
    'inventoryEmptySubtitle':
        'Xom ashyo sotib olganda kirim qiling — qoldiq va narx o‘zi hisoblanadi',
    'inventoryRestock': 'Kirim',
    'inventoryRestockTitle': 'Xom ashyo kirimi',
    'inventoryHistory': 'Kirim tarixi',
    'inventoryLow': 'Kam qoldi',
    'inventoryOut': 'Tugagan',
    'inventoryDaysLeft': '~{n} kunga yetadi',
    'inventoryStock': 'Qoldiq',
    'inventoryUnitPrice': 'Birlik narxi',
    'inventoryValue': 'Qiymati',
    'inventoryCount': 'Sanash',
    'inventoryCountHint': 'Omborda aslida qancha bor?',
    'inventoryCountSaved': 'Qoldiq yangilandi',
    'inventoryMinStock': 'Ogohlantirish chegarasi',
    'inventoryMinStockAuto': 'Avtomatik — 2 kunga yetmasa',
    'inventoryNewIngredient': 'Yangi xom ashyo',
    'inventoryQuantity': 'Miqdori',
    'inventoryTotalAmount': 'Umumiy summa',
    'inventoryCashNote': 'Summa kassaga chiqim bo‘lib yoziladi',
    'inventoryRestockSaved': 'Kirim saqlandi',
    'inventorySearchHint': 'Xom ashyo yoki izoh',
    'inventoryTypeAll': 'Hammasi',
    'inventoryTypeConsumption': 'Sarf',
    'inventoryHistoryEmpty': 'Hech narsa topilmadi',
    'inventoryDeleteTitle': 'Kirimni o‘chirasizmi?',
    'inventoryDeleteBody':
        'Ombor qoldig‘i va kassadagi chiqim ham bekor bo‘ladi.',
    'inventoryLowBanner': 'Kam qoldi: {names}',
    'inventoryRemaining': 'Qoldiq: {v}',
    'inventoryDate': 'Sana',
    'inventoryToday': 'Bugun',
    'inventoryPickIngredient': 'Xom ashyoni tanlang',
    'inventoryValidation': 'Miqdor va summani kiriting',
    'recipeKindPickTitle': 'Qanday hisoblash yaratamiz?',
    'recipeKindSingleTitle': 'Bitta mahsulot',
    'recipeKindSingleSubtitle': '1 partiyadan faqat bitta mahsulot chiqadi',
    'recipeKindMixTitle': 'Aralash partiya',
    'recipeKindMixSubtitle': '1 partiyadan bir necha xil mahsulot chiqadi',
    'recipeSectionSingle': 'Mahsulot retseptlari',
    'recipeSectionMix': 'Aralash partiyalar',
    'mixCreateTitle': 'Aralash partiya',
    'mixEditTitle': 'Aralash partiyani tahrirlash',
    'mixProductsTitle': 'Qaysi mahsulotlar chiqadi?',
    'mixProductsHint':
        'Kamida 2 ta. O‘z retsepti bor mahsulotlarni ham qo‘shsa bo‘ladi.',
    'mixUnitTitle': 'Partiya birligi',
    'mixCopyFrom': 'Retseptdan olish:',
    'mixCopyConfirmTitle': 'Xom ashyo almashtirilsinmi?',
    'mixCopyConfirmAction': 'Almashtirish',
    'mixValidationProducts': 'Kamida 2 ta mahsulot qo‘shing',
    'mixNameLabel': 'Nomi',
    'mixNameHint': 'Masalan: Oddiy xamir',
    'mixUnitCostTitle': '1 dona tannarxi (sotuv qiymatiga qarab)',
    'recipeOutputsAddCount': 'Qo‘shish ({n})',
    'mixCopyConfirmBody':
        'Hozirgi ro‘yxat «{name}» xom ashyosi bilan almashtiriladi.',
    'mixBatchCost': '1 {unit} xarajati',
    'productionOutRecipeLabel': 'Nima tayyorlandi?',
    'productionOutNoRecipes':
        'Hali hisoblash yo‘q. Avval «Hisoblash» bo‘limida retsept yarating.',
    'productionOutItemsTitle': 'Nima chiqdi?',
    'productionOutItemsHint':
        'Odatiy taqsimotdan to‘ldirildi. Bugun boshqacha bo‘lsa — sonini o‘zgartiring.',
    'productionOutItemsReset': 'Odatiyga qaytarish',
    'productionSettingsTitle': 'Chiqim sozlamalari',
    'productionSettingWithoutRecipe': 'Retseptsiz mahsulotlar',
    'productionSettingWithoutRecipeDesc':
        'Retsepti yo‘q mahsulotni ham chiqim qilish — faqat soni kiritiladi',
    'productionOutQtyTitle': 'Nechta chiqdi?',
    'productionOutEnableWithoutRecipe': 'Retseptsiz kiritishni yoqish',
    'productionOutItemsEmpty': 'Kamida bitta mahsulot sonini kiriting',
    'productionOutTotalPieces': 'Jami chiqdi',
    'productionOutSaveChanges': 'O‘zgarishlarni saqlash',
    'productionEditTitle': 'Chiqimni tahrirlash',
    'productionDetailProducts': 'Mahsulotlar bo‘yicha',
    'recipeOutputsAdd': 'Yana mahsulot qo‘shish',
    'recipeOutputsAddHint': 'Bir partiyadan bir necha xil mahsulot chiqsa',
    'recipeOutputsMultiHint':
        'Bu odatiy taqsimot. Chiqim kiritayotganda har safar o‘zgartirsa bo‘ladi. Xarajat mahsulotlarga sotuv qiymatiga qarab bo‘linadi.',
    'recipeOutputsPickTitle': 'Yana qaysi mahsulot chiqadi?',
    'recipeOutputsPickEmpty':
        'Qo‘shish uchun bo‘sh mahsulot yo‘q. Avval «Mahsulotlar» bo‘limida yangi mahsulot yarating.',
    'shopAddressLoading': "Manzil aniqlanmoqda…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "Biznesingiz nomi qanday?",
    'shopOptional': "ixtiyoriy",
    'shopMyLocation': "Hozirgi joyim",
    'shopPickOnMap': "Xaritadan",
    'shopConfirmLocation': "Shu joyni tanlash",
    'shopMoveMapHint': "Xaritani suring — belgi aniq joyga tushsin",
    'shopLocationChange': "O'zgartirish",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Telefon raqamingiz",
    'authPasswordTitle': "Parolingizni kiriting",
    'authLoginWithCode': "Parolni unutdingizmi? SMS kod bilan kiring",
    'authCodeTitle': "SMS kodni kiriting",
    'authCodeSentTo': "{phone} raqamiga 4 xonali kod yuborildi",
    'authChangeNumber': "Raqamni o'zgartirish",
    'authSetPasswordSubtitle':
        "Keyingi safar tez kirish uchun parol qo'ying. Buni keyinroq ham qilishingiz mumkin.",
    'authRepeatPassword': "Parolni takrorlang",
    'authPasswordsMismatch': "Parollar bir xil emas",
    'authSave': "Saqlash",
    'authLater': "Keyinroq",
    'ob1a': "Nonvoyxona, somsaxona, shashlikxona va boshqalar",
    'ob1b': "Bir nechta biznes bitta ilovada",
    'ob1c': "Xodimlar bilan birga ishlash",
    'ob2a': "Retsept bo'yicha tannarx avtomatik",
    'ob2b': "Har bir mahsulot foydasi aniq",
    'ob2c': "Xom ashyo sarfi hisobi",
    'ob3a': "Kunlik ishlab chiqarish va sotuv",
    'ob3b': "Kassa: kirim va chiqim",
    'ob3c': "Zakazlar va do'konlar nazorati",
    'changePasswordTitle': "Parolni o'zgartirish",
    'changePasswordMenuDesc': "Kirish parolini yangilash",
    'setPasswordTitle': "Parol o'rnatish",
    'setPasswordHint':
        "Tizimga kirdingiz. Endi yangi parol o'rnating — keyingi safar shu parol bilan kirasiz.",
    'currentPasswordHint': "Joriy parol",
    'passwordChangedSuccess': "Parol o'zgartirildi",
    'passwordMinHint': "Kamida 8 belgi",
    'statsChartTitle': "Oxirgi 30 kun",
    'statsIncome': "Daromad",
    'statsExpense': "Xarajat",
    'statsProfit': "Foyda",
    'statsTotalsTitle': "Umumiy summalar",
    'statsIngredientCost': "Xom ashyo",
    'statsExternalExpenses': "Boshqa xarajatlar",
    'statsEmptyDesc':
        "Chiqim va xarajat kiritilgach, bu yerda grafik paydo bo'ladi",
    'statsTrueCostTitle': "Mahsulot asl tannarxi",
    'statsTrueCostInfoTitle': "Asl tannarx nima?",
    'statsTrueCostInfoBody':
        "Hisoblash sahifasidagi tannarx faqat xom ashyodan hisoblanadi. Lekin mahsulot ijara, yoqilg'i, ish haqi kabi boshqa xarajatlarni ham o'ziga oladi.\n\nAsl tannarx — xom ashyo ustiga shu xarajatlarning mahsulotga to'g'ri keladigan ulushi qo'shilgani.\n\nTaqsimlash daromad ulushi bo'yicha: ko'proq pul keltirgan mahsulot ko'proq xarajat ko'taradi. Masalan 300 000 so'm boshqa xarajat bo'lsa va somsa umumiy daromadning 2/3 qismini bergan bo'lsa, unga 200 000 so'm to'g'ri keladi.\n\nSotuv narxini shu raqamdan yuqori qo'ying — aks holda mahsulot zarar keltiradi.",
    'notificationsTitle': "Bildirishnomalar",
    'notificationsMenuDesc': "Xabarlar va eslatmalar",
    'notificationsEmptyTitle': "Bildirishnoma yo'q",
    'notificationsEmptyDesc': "Yangi xabarlar shu yerda ko'rinadi",
    'notificationsMarkAllRead': "Hammasini o'qilgan deb belgilash",
    'notificationsAllRead': "Hammasi o'qilgan deb belgilandi",
    'notificationsDeleted': "Bildirishnoma o'chirildi",
    'notificationsSettings': "Bildirishnoma sozlamalari",
    'notifPrefAll': "Barcha bildirishnomalar",
    'notifPrefAllDesc': "Kunlik tilak va zakaz eslatmalarini boshqaradi",
    'notifPrefsNote':
        "O'chirilsa kunlik tilak va zakaz eslatmalari kelmaydi. Xodim qo'shilishi va tizim xabarlari muhim — ular baribir yetkaziladi.",
    'ordersNewTitle': 'Yangi zakaz',
    'ordersEditTitle': 'Zakazni tahrirlash',
    'ordersDetailTitle': 'Zakaz',
    'ordersTabToday': 'Bugun',
    'ordersTabTomorrow': 'Ertaga',
    'ordersTabAll': 'Hammasi',
    'ordersFilterAll': 'Barchasi',
    'ordersStatusActive': 'Faol',
    'ordersStatusDelivered': 'Topshirilgan',
    'ordersStatusCancelled': 'Bekor qilingan',
    'ordersEmpty': 'Zakazlar yo\'q',
    'ordersEmptyDesc':
        'Birinchi zakazni yarating — mijoz va mahsulotlarni kiriting',
    'ordersPaid': 'To\'langan',
    'ordersUnpaid': 'To\'lanmagan',
    'ordersPartiallyPaid': 'Zaklad {paid} · Qoldiq {remaining}',
    'ordersDeliverAction': 'Topshirildi',
    'ordersDeliverTitle': 'Zakazni topshirish',
    'ordersRemainingLabel': 'Qoldiq',
    'ordersPaymentNowLabel': 'Hozir olingan to\'lov',
    'ordersFillAll': 'Hammasi',
    'ordersPayLater': 'Keyin to\'laydi',
    'ordersPayLaterHint': 'To\'lovsiz topshiriladi — qoldiq keyin to\'lanadi',
    'ordersDeliverConfirm': 'Topshirildi',
    'ordersDelivered': 'Zakaz topshirildi',
    'ordersSelectCustomerRequired': 'Mijozni tanlang',
    'ordersPaymentAdded': 'To\'lov qo\'shildi',
    'ordersDeliveredAt': 'Topshirilgan vaqti',
    'ordersAddPayment': 'To\'lov qo\'shish',
    'ordersPaymentAmountLabel': 'To\'lov summasi',
    'ordersPaymentDateLabel': 'To\'lov vaqti',
    'ordersPaymentNoteLabel': 'Izoh',
    'ordersPaymentExceeds': 'To\'lov qoldiqdan oshmasligi kerak',
    'ordersPaymentsTitle': 'To\'lovlar',
    'ordersNoPayments': 'Hali to\'lov yo\'q',
    'ordersItemsTitle': 'Mahsulotlar',
    'ordersProductLabel': 'Mahsulot',
    'ordersAddItem': 'Mahsulot qo\'shish',
    'ordersNoProducts': 'Avval Sozlash bo\'limida mahsulot qo\'shing',
    'ordersUnitPriceLabel': 'Birlik narxi',
    'ordersCustomerTitle': 'Mijoz',
    'ordersExistingCustomer': 'Mavjud mijoz',
    'ordersNewCustomer': 'Yangi mijoz',
    'ordersSelectCustomer': 'Mijozni tanlang',
    'ordersSearchCustomer': 'Ism yoki telefon...',
    'ordersNoCustomers': 'Mijoz topilmadi',
    'ordersCustomerNameLabel': 'Ismi',
    'ordersDeliveryTitle': 'Topshirish',
    'ordersDeliveryDateLabel': 'Sana',
    'ordersDeliveryTimeLabel': 'Vaqt',
    'ordersOtherDate': 'Boshqa sana',
    'ordersAdvanceLabel': 'Zaklad (oldindan to\'lov)',
    'ordersAdvanceExceeds': 'Zaklad jami summadan oshmasligi kerak',
    'ordersRemainingAfterAdvance': 'Topshirishda qoladi',
    'ordersTotalBelowPaid':
        'Jami summa to\'langan summadan ({paid}) kam bo\'lmasligi kerak',
    'ordersNoteLabel': 'Izoh',
    'ordersNotePlaceholder':
        'Masalan: to\'y uchun, ertalabgacha tayyor bo\'lsin',
    'ordersCreated': 'Zakaz yaratildi',
    'ordersUpdated': 'Zakaz yangilandi',
    'ordersCancelOrder': 'Bekor qilish',
    'ordersCancelTitle': 'Zakaz bekor qilinsinmi?',
    'ordersCancelDescription':
        'Zakaz bekor qilingan holatga o\'tadi va uni qayta faollashtirib bo\'lmaydi.',
    'ordersCancelledToast': 'Zakaz bekor qilindi',
    'ordersDeleteDescription':
        'Zakaz butunlay o\'chiriladi. Bu amalni ortga qaytarib bo\'lmaydi.',
    'ordersDeletedToast': 'Zakaz o\'chirildi',
    'ordersNotFound': 'Zakaz topilmadi',
    'ordersSummaryPaid': 'To\'langan',
    'ordersNotActiveEdit': 'Faqat faol zakazni tahrirlash mumkin',
    'ordersCreate': 'Yangi zakaz',
    'ordersTotalLabel': 'Jami',
    'ordersLoadMore': 'Ko\'proq yuklash',
    'customersTitle': 'Mijozlar',
    'customersNewTitle': 'Yangi mijoz',
    'customersEditTitle': 'Mijozni tahrirlash',
    'customersDetailTitle': 'Mijoz',
    'customersEmpty': 'Mijozlar yo\'q',
    'customersEmptyDesc': 'Birinchi mijozingizni qo\'shing',
    'customersCreated': 'Mijoz qo\'shildi',
    'customersUpdated': 'Mijoz yangilandi',
    'customersDeleted': 'Mijoz o\'chirildi',
    'customersDeleteTitle': 'Mijoz o\'chirilsinmi?',
    'customersDeleteConfirm': 'Mijoz butunlay o\'chiriladi. Davom etasizmi?',
    'customersNoteLabel': 'Izoh',
    'customersNameLabel': 'Ismi',
    'customersOrdersHistory': 'Zakazlar tarixi',
    'customersSearchHint': 'Ism yoki telefon bo\'yicha qidirish',
    'customersCreateOrder': 'Zakaz yaratish',
    'customersNotFound': 'Mijoz topilmadi',
    'permManageOrders': 'Zakazlar',
    'permManageOrdersDesc': 'Mijozlar va zakazlarni boshqarish',
    'noPermissionTitle': 'Ruxsat yo\'q',
    'featureNotEnabledTitle': 'Bo\'lim yoqilmagan',
    'featureNotEnabledDesc': 'Bu bo\'lim hisobingizda hozircha yoqilmagan.',
    'telegramLinkPromptTitle': 'Telegramni ulang',
    'telegramLinkPromptDesc':
        'Muhim xabarlarni o\'z vaqtida olishingiz va kerak bo\'lganda siz bilan bog\'lana olishimiz uchun Telegram hisobingizni ulang.',
    'telegramLinkPromptAction': 'Ulash',
    'noPermissionDesc': 'Bu bo\'limga kirish uchun ruxsatingiz yo\'q',
    'quantityLabel': 'Miqdor',

    'devicesTitle': 'Qurilmalar',
    'devicesMenuDesc': 'Aktiv sessiyalar',
    'devicesEmptyTitle': 'Qurilmalar yo‘q',
    'devicesEmptyDesc': 'Aktiv sessiyalar bu yerda ko‘rinadi',
    'deviceCurrent': 'Joriy',
    'deviceLastActive': 'Oxirgi faollik',
    'deviceUnknown': 'Noma’lum qurilma',
    'deviceRevoke': 'Chiqarish',
    'deviceRevokeTitle': 'Qurilmani chiqarish',
    'deviceRevokeConfirm': 'Bu qurilma sessiyasi tugatiladi.',
    'deviceRevokeCurrentConfirm':
        'Bu joriy qurilma. Chiqarsangiz, tizimdan chiqasiz.',
    'deviceRevokedMsg': 'Qurilma chiqarildi',
    'deviceRevokeFailed': 'Chiqarib bo‘lmadi',
    'copyAction': 'Nusxa olish',
    'copiedMsg': 'Nusxa olindi',
    'hello': 'Salom',
    'defaultUser': 'Foydalanuvchi',
    'bakery': 'Biznes',
    'bakeries': 'Bizneslar',
    'selectBusiness': 'Biznes tanlang',
    'selectBusinessSubtitle': 'Boshqarmoqchi bo\'lgan biznesingizni tanlang',
    'noBusiness': 'Hali biznes yo\'q',
    'createFirstBusiness':
        'Birinchi biznesingizni yarating\nva boshqaruvni boshlang',
    'addBusiness': 'Yangi biznes qo\'shish',
    'shopSettingsTitle': 'Biznes sozlamalari',
    'shopNameLabel': 'Biznes nomi',
    'shopNameHint': 'Masalan: Non do\'konim',
    'shopAddressLabel': 'Manzil',
    'shopAddressHint': 'Masalan: Toshkent, Chilonzor',
    'shopUpdateSuccess': 'Biznes yangilandi',
    'shopDeleteButton': 'Biznesni o\'chirish',
    'shopDeleteTitle': 'Biznesni o\'chirish',
    'shopDeleteMessage':
        '«{name}» biznesini o\'chirmoqchimisiz? Bu amalni qaytarib bo\'lmaydi.',
    'shopDeleteSuccess': 'Biznes o\'chirildi',
    'manage': 'Boshqarish',
    'todayProfit': 'Bugungi foyda',
    'todayLoss': 'Bugungi zarar',
    'netRevenue': 'Tushum',
    'expense': 'Xarajat',
    'baked': 'Yopilgan',
    'sack': 'Qop',
    'sold': 'Sotilgan',
    'returned': 'Qaytarilgan',
    'pcs': 'ta',
    'sacks': 'qop',
    'noBreadToday': 'Bugun hali non yopilmadi',
    'income': 'Daromad',
    'profit': 'Foyda',
    'productOut': 'Mahsulot chiqdi',
    'productReturned': 'Mahsulot qaytdi',
    'dashboardKpiOutput': 'Mahsulot chiqimi',
    'dashboardKpiBatch': 'To\'plam',
    'dashboardKpiSold': 'Sotilgan',
    'dashboardKpiReturned': 'Qaytarilgan',
    'dashboardCarouselEmptyTitle': 'Bugun mahsulot yopilmagan',
    'dashboardCarouselEmptySubtitle':
        'Yangi partiya yaratganingizdan so\'ng bu yerda jami chiqim ko\'rinadi',
    'productDetailProduced': 'Jami chiqarildi',
    'productDetailReturnedQty': 'Qaytarilgan miqdor',
    'productDetailNetQty': 'Sof miqdor',
    'productDetailGross': 'Yalpi summa',
    'productDetailReturnsAmount': 'Qaytarilgan summa',
    'productDetailNetAmount': 'Sof tushum',
    'productDetailBatchesTitle': 'PARTIYALAR',
    'productDetailReturnedSuffix': 'Qaytarildi:',
    'dashboardEmptyOutput': 'Chiqim qayd etilmagan',
    'dashboardSectionOutput': 'Bugungi chiqimlar',
    'dashboardTabOutput': 'Mahsulot chiqimi',
    'dashboardTabExpense': 'Tashqi xarajat',
    'dashboardEmptyExpense': 'Xarajat qayd etilmagan',
    'dashboardBatchUnitGeneric': 'partiya',
    'currency': 'so\'m',
    'home': 'Asosiy',
    'cashRegister': 'Tashqi xarajat',
    'cashbox': 'Kassa',
    'forgotPassword': 'Parolni unutdingizmi?',
    'forgotPasswordTitle': 'Parolni tiklash',
    'changePhoneTitle': 'Telefon raqamni o‘zgartirish',
    'changePhoneAction': 'O‘zgartirish',
    'changePhoneCurrent': 'Joriy raqam',
    'changePhoneNewTitle': 'Yangi raqam',
    'changePhoneNewSubtitle': 'Yangi raqamga tasdiqlash kodi yuboriladi.',
    'changePhoneCodeTitle': 'Raqamni tasdiqlang',
    'changePhoneSendCode': 'Kod yuborish',
    'changePhoneConfirm': 'Tasdiqlash va saqlash',
    'changePhoneNotice': 'Kod tasdiqlanmaguncha eski raqamingiz o‘zgarmaydi.',
    'changePhoneSuccess': 'Telefon raqam o‘zgartirildi.',
    'updateAvailableTitle': 'Yangilanish bor',
    'updateAvailableMessage':
        'Ilovaning yangi versiyasi chiqdi. Hozir yangilaysizmi?',
    'updateAvailableMessageVersion':
        'Ilovaning yangi versiyasi chiqdi — {version}. Hozir yangilaysizmi?',
    'updateNow': 'Yangilash',
    'updateLater': 'Keyinroq',
    'forgotPasswordPhoneTitle': 'Telefon raqamingiz',
    'forgotPasswordPhoneSubtitle':
        "Ro'yxatdan o'tgan raqamingizni kiriting — SMS orqali kod yuboramiz.",
    'forgotPasswordCodeTitle': 'Tasdiqlash kodi',
    'forgotPasswordNewTitle': 'Yangi parol',
    'forgotPasswordNewSubtitle':
        "Kamida 8 ta belgidan iborat yangi parol o'ylab toping.",
    'forgotPasswordSendCode': 'Kod yuborish',
    'forgotPasswordSave': 'Saqlash va kirish',
    'newPasswordHint': 'Yangi parol',
    'dashboardProductCost': 'Mahsulot xarajati',
    'yearly': 'Yillik',
    'cashFilterClear': 'Filtrni tozalash',
    'cashEntryDetail': 'Yozuv',
    'cashEdit': 'Tahrirlash',
    'cashSaveChanges': "O'zgarishlarni saqlash",
    'cashFilterTitle': 'Davrni tanlang',
    'cashFilterApply': "Qo'llash",
    'cashCategoryRename': "Nomini o'zgartirish",
    'cashCategoryDeleteTitle': "Kategoriya o'chirilsinmi?",
    'cashCategoryInUse': 'Bu kategoriya yozuvlarda ishlatilgan',
    'cashCreateIncomeSubtitle':
        'Turini tanlang, summani kiriting — tez va tushunarli.',
    'cashNetResult': 'Sof natija',
    'cashProfit': 'Foyda',
    'cashLoss': 'Zarar',
    'cashIncome': 'Kirim',
    'cashExpense': 'Chiqim',
    'cashSettingsTitle': 'Kassa sozlamalari',
    'cashSettingsSubtitle':
        "Asosiy sahifadagi amallar kassaga ko'chirilsinmi — o'zingiz tanlaysiz.",
    'cashSettingTrackProduction': 'Mahsulot chiqimi kassaga tushsin',
    'cashSettingTrackProductionDesc':
        "Kunlik tushum kirim, xom ashyo qiymati chiqim bo'lib yoziladi",
    'cashSettingTrackReturns': 'Vozvrat kassaga tushsin',
    'cashSettingTrackReturnsDesc':
        "Qaytarilgan mahsulot summasi chiqim bo'lib yoziladi",
    'cashAutoEntryHint':
        "Bu yozuv asosiy sahifadan olingan — o'sha yerdan o'zgartiring",
    'cashCreateIncomeTitle': "Kirim qo'shish",
    'cashCreateExpenseTitle': "Chiqim qo'shish",
    'cashDescriptionHint': 'Ixtiyoriy izoh',
    'cashEmptyTitle': "Bu davrda harakat yo'q",
    'cashEmptyMessage':
        "Kirim yoki chiqim qo'shing — davr foydasi shu yerda ko'rinadi",
    'cashDeleteTitle': "Yozuv o'chirilsinmi?",
    'cashDeleteMessage': "Bu amalni qaytarib bo'lmaydi.",
    'cashNet': 'Sof natija',
    'statistics': 'Statistika',
    'orders': 'Zakazlar',
    'ordersComingSoon': 'Tez kunda',
    'ordersComingSoonDesc':
        'Zakazlar bo\'limi ustida ish olib borilmoqda.\nYaqin kunlarda tayyor bo\'ladi!',
    'charts': 'Grafiklar',
    'chartsScreenTitle': 'Batafsil grafiklar',
    'chartRevenue': 'Daromad taqsimoti',
    'chartProduction': 'Ishlab chiqarish',
    'chartExpenses': 'Xarajat taqsimoti',
    'chartProfitTrend': 'Foyda tendensiyasi',
    'reportScreenTitle': 'Hisobot',
    'reportPickRange': 'Oraliq',
    'reportPickSingleDate': 'Sana',
    'reportChipToday': 'Bugun',
    'reportChipYesterday': 'Kecha',
    'reportRangeLast7': '7 kun',
    'reportRangeLast30': '30 kun',
    'reportSectionSummary': 'Umumiy ko‘rsatkichlar',
    'reportSectionReturnsByType': 'Vozvratlar (tur bo‘yicha)',
    'reportSectionProducts': 'Mahsulot bo‘yicha',
    'reportGrossRevenue': 'Tushum (vozvratdan oldin)',
    'reportReturnsRecords': 'qayd',
    'reportProductionRecords': 'Chiqim yozuvlari',
    'reportEmptyReturns': 'Bu davrda vozvrat yo‘q',
    'reportEmptyProducts': 'Mahsulot bo‘yicha ma’lumot yo‘q',
    'reportProductProduced': 'Ishlab chiqarilgan',
    'reportExpandTypesCount': '{n} tur',
    'reportExpandProductsCount': '{n} mahsulot',
    'profileTab': 'Profil',
    'navHistory': 'Tarix',
    'historyTitle': 'Tarix',
    'historyTabCreated': 'Yaratilgan',
    'historyTabReturns': 'Qaytarilgan',
    'historyTabCash': 'Xarajatlar',
    'historyTotalReturns': 'Umumiy qaytarilgan',
    'historyCreatedEmpty': 'Hali mahsulot chiqimi yo\'q',
    'historyReturnsEmpty': 'Hali vozvrat qayd etilmagan',
    'returnDetailTitle': 'Vozvrat batafsil',
    'noExpenseToday': 'Bugun xarajat yozilmagan',
    'addExpense': 'Xarajat',
    'expenseCreateTitle': 'Xarajat qo‘shish',
    'expenseCreateSubtitle':
        'Turini tanlang, summani kiriting — tez va tushunarli.',
    'expenseCategorySearchHint': 'Kategoriyalarni qidirish',
    'expenseAddCategory': 'Yangi kategoriya',
    'expenseAddCategoryTitle': 'O‘zingiz uchun kategoriya',
    'expenseAddCategoryNameHint': 'Masalan: reklama, soliq',
    'expenseAddCategorySave': 'Kategoriyani saqlash',
    'expenseSelectCategory': 'Tur',
    'expenseAmountLabel': 'Summa',
    'expenseDescriptionLabel': 'Izoh (ixtiyoriy)',
    'expenseSubmit': 'Xarajatni saqlash',
    'expenseCategoriesEmpty': 'Kategoriyalar topilmadi',
    'expenseCategoriesLoadError': 'Kategoriyalar yuklanmadi',
    'daily': 'Kunlik',
    'weekly': 'Haftalik',
    'periodAll': 'Barchasi',
    'monthly': 'Oylik',
    'loss': 'Zarar',
    'noData': 'Ma\'lumot yo\'q',
    'production': 'Ishlab chiqarish',
    'flourUsage': 'Un sarfi',
    'bakedBread': 'Yopilgan non',
    'ingredients': 'Ingredientlar',
    'salesAndReturns': 'Sotuv va vozvrat',
    'totalProduced': 'Jami ishlab chiqarilgan',
    'returns': 'Vozvrat',
    'soldAuto': 'Sotilgan (avto)',
    'returnAmount': 'Vozvrat summasi',
    'netIncome': 'Sof daromad',
    'expenses': 'Xarajatlar',
    'internalIngredients': 'Ichki xarajatlar',
    'external': 'Tashqi',
    'total': 'Jami',
    'settings': 'Sozlamalar',
    'breadTypes': 'Mahsulot turlari',
    'breadTypesDesc':
        'Sotadigan mahsulot yoki xizmat turlari — har biri uchun narx',
    'products': 'Mahsulotlar',
    'productsDesc': 'Un, suv, tuz, xamirturush, yog\'...',
    'recipes': 'Retseptlar',
    'recipesDesc': 'Non uchun tarkibiy qismlar va miqdorlar',
    'settingsCardTypesTitle': 'Mahsulotlaringiz turlari',
    'settingsCardIngredientsTitle': 'Xom ashyolar',
    'settingsCardRecipesTitle': 'Hisoblash tizimi',
    'settingsTypesDesc_default':
        'Sotadigan mahsulot va xizmat turlarini qo‘shing, narxlarni boshqaring.',
    'settingsTypesDesc_bakery':
        'Masalan: patir, somsa, lavash, tandir non... Har bir tur uchun alohida narx.',
    'settingsTypesDesc_grill':
        'Masalan: shashlik, tovuq shashlik, rulet... Har bir pozitsiya uchun alohida narx.',
    'settingsTypesDesc_restaurant':
        'Masalan: taomlar, garnirlar, ichimliklar... Menyu bo‘yicha tartiblang.',
    'settingsIngredientsDesc_default':
        'Ingredientlar va xom ashyolarni narxlari va o‘lchov bilan kiriting.',
    'settingsIngredientsDesc_bakery':
        'Un, suv, tuz, xamirturush, yog‘ — har birining narxi va o‘lchovi.',
    'settingsIngredientsDesc_grill':
        'Go‘sht, ziravorlar, yog‘ — har birining narxi va o‘lchovi.',
    'settingsIngredientsDesc_restaurant':
        'Mahsulot va ingredientlar — ombor va tannarx bilan bog‘lang.',
    'settingsRecipesDesc_default':
        'Har bir mahsulot turiga bitta retsept: partiya birligi, chiqim va tannarx — foyda aniq.',
    'settingsRecipesDesc_bakery':
        'Har bir mahsulot uchun bitta retsept: partiya (qop va h.k.), chiqim va tannarx.',
    'settingsRecipesDesc_grill':
        'Har bir pozitsiya uchun bitta retsept: partiya, miqdor va tannarx.',
    'settingsRecipesDesc_restaurant':
        'Har bir menyu pozitsiyasi uchun bitta retsept va tannarx hisobi.',
    'setupJourneyTitle': 'Sozlash tartibi',
    'setupJourneyHint':
        'Avval sotadigan mahsulot turini yarating, keyin xom ashyo va narxlarni kiriting, oxirida retsept orqali hisoblashni tizimlashtiring — shunda tannarx va foyda aniq bo‘ladi.',
    'setupJourneyStepLabel1': 'Mahsulot',
    'setupJourneyStepLabel2': 'Xom ashyo',
    'setupJourneyStepLabel3': 'Hisoblash',
    'setupJourneyAllDone': 'Barcha qadamlar bajarildi',
    'settingsCardCompleted': 'Bajarildi',
    'recipeScreenTitle': 'Retseptlar',
    'recipeEmptyTitle': 'Hali retseptlar yo‘q',
    'recipeEmptySubtitle':
        'Mahsulot turlari uchun retsept qo‘shing — ishlab chiqarish hisobi aniq bo‘ladi.',
    'recipeAddCta': 'Retsept qo‘shish',
    'backToDashboard': 'Asosiy sahifaga qaytish',
    'recipeDeletedSnackbar': 'Retsept o‘chirildi',
    'recipeErrorSnackbar': 'Xatolik yuz berdi',
    'recipeCreateTitle': 'Yangi retsept',
    'recipeStepProduct': 'Mahsulot',
    'recipeStepBatch': 'Partiya',
    'recipeStepIngredients': 'Tarkib',
    'ingredientUsageTitle': 'Xom ashyo sarfi',
    'ingredientUsageSubtitle': 'Shu kungi chiqimlarga ketgan xom ashyo',
    'ingredientUsageTotalCost': 'Jami xom ashyo qiymati',
    'ingredientUsageProductions': '{n} ta chiqim',
    'ingredientUsageEmpty': 'Bu kunda chiqim yo‘q',
    'ingredientUsageHint': 'Qatorni bosing — qaysi mahsulotga qancha ketgani',
    'statsPeriodTotal': 'Davr jami',
    'statsChartHint': 'Ustunni bosing — aniq summa',
    'outletsTitle': 'Do‘konlar',
    'sectionsDrawerTitle': 'Bo‘limlar',
    'outletsBlockSubtitle': 'Kim qancha oldi, qancha to‘ladi',
    'outletsEmptyTitle': 'Do‘konlar hali yo‘q',
    'outletsEmptySubtitle':
        'Mahsulot tarqatadigan do‘konlaringizni qo‘shing — berilgan mahsulot, to‘lov va qoldiq shu yerda yuritiladi.',
    'outletAdd': 'Do‘kon qo‘shish',
    'outletNew': 'Yangi do‘kon',
    'outletEdit': 'Do‘konni tahrirlash',
    'outletNameLabel': 'Do‘kon nomi',
    'outletNameHint': 'Masalan: Chorsu do‘koni',
    'outletAddressHint': 'Ko‘cha, mo‘ljal',
    'outletUseLocation': 'Joylashuvni olish',
    'outletLocationSaved': 'Joylashuv olindi',
    'outletPhones': 'Telefon raqamlar',
    'outletPhoneAdd': 'Raqam qo‘shish',
    'outletNoteLabel': 'Izoh',
    'outletPhotoPick': 'Rasm tanlash',
    'outletPhotoRemove': 'Rasmni olib tashlash',
    'outletSaved': 'Do‘kon saqlandi',
    'outletDeleteTitle': 'Do‘konni o‘chirish',
    'outletDeleteBody':
        '«{name}» o‘chirilsinmi? Hisob-kitob tarixi saqlanib qoladi.',
    'outletDelivered': 'Berildi',
    'outletPaid': 'To‘landi',
    'outletReturned': 'Qaytdi',
    'outletBalance': 'Qoldiq',
    'outletBalanceOwes': 'Do‘kon qarzi',
    'outletBalancePrepaid': 'Oldindan to‘langan',
    'outletBalanceSettled': 'Hisob teng',
    'outletActionDeliver': 'Berish',
    'outletActionReturn': 'Qaytarish',
    'outletActionPay': 'To‘lov',
    'outletEntryDelivery': 'Mahsulot berildi',
    'outletEntryReturn': 'Mahsulot qaytdi',
    'outletEntryPayment': 'To‘lov qabul qilindi',
    'outletEntryCashOnDelivery': 'Berishda naqd',
    'outletLedgerEmpty': 'Bu davrda yozuv yo‘q',
    'outletFilterAll': 'Butun davr',
    'outletDeliverTitle': 'Mahsulot berish',
    'outletReturnTitle': 'Mahsulot qaytarish',
    'outletPayTitle': 'To‘lov qabul qilish',
    'outletItemsHint':
        'Miqdorni kiriting — narx mahsulot narxidan olinadi, kerak bo‘lsa o‘zgartiring',
    'outletPaidNowLabel': 'Hozir naqd to‘landi',
    'outletPaidNowHint': '0 — nasiya',
    'outletTotalLabel': 'Jami',
    'outletAmountLabel': 'Summa',
    'outletEntrySaved': 'Yozildi',
    'outletEntryDeleteBody':
        'Bu yozuv o‘chirilsinmi? Qoldiq qayta hisoblanadi.',
    'outletValidationItems': 'Kamida bitta mahsulot miqdorini kiriting',
    'outletValidationAmount': 'Summani kiriting',
    'outletPaidExceeds': 'Naqd summa jamidan oshmasin',
    'cashSettingTrackOutlets': 'Do‘konlar hisob-kitobi',
    'cashSettingTrackOutletsDesc':
        'Nasiya berilgan mahsulot — kassadan chiqim, do‘kon to‘lovi — kirim bo‘lib yoziladi',
    'dashboardOutletCredit': 'Do‘kon nasiyasi',
    'outletEdgeHint': 'Bo‘limlar',
    'recipeEditTitle': 'Hisoblashni tahrirlash',
    'recipeEditHint':
        'Xom ashyo qo‘shing yoki miqdorni o‘zgartiring — tannarx qayta hisoblanadi',
    'recipeUpdateSuccess': 'Hisoblash yangilandi',
    'recipeEditPreviewTitle': 'Yangi hisob',
    'recipeStepMode': 'Hisob turi',
    'recipeModeQuestion': 'Bu mahsulot uchun hisob qanday?',
    'recipeModeSingleTitle': 'Bir dona',
    'recipeModeSingleSubtitle': '1 dona mahsulot tarkibi',
    'recipeModeSetTitle': 'To‘plam',
    'recipeModeSetSubtitle': 'Qop, blok, qozon...',
    'recipeSetPickTitle': 'Qaysi to‘plam siz uchun ma’qul?',
    'recipeCustomUnitAdd': 'O‘zim',
    'recipeCustomUnitTitle': 'O‘z partiya birligingiz',
    'recipeCustomUnitSubtitle':
        'Stiker tanlang va nom bering — faqat sizga ko‘rinadi',
    'recipeCustomUnitNameHint': 'Masalan: Laganda, Tandir',
    'recipeCustomUnitSaved': 'Birlik qo‘shildi',
    'recipeCustomUnitDeleteTitle': 'Birlikni o‘chirish',
    'recipeCustomUnitDeleteBody': '«{name}» birligi o‘chirilsinmi?',
    'recipeIngredientTapHint': 'Xom ashyoni bosing — ro‘yxatga qo‘shiladi',
    'recipeValidationQuantityMissing': 'Har bir xom ashyo miqdorini kiriting',
    'recipeSingleIngredientTitle': 'Faqat 1 ta xom ashyo',
    'recipeSingleIngredientBody':
        'Odatda mahsulot tarkibida bir nechta xom ashyo bo‘ladi. Qolganlarini ham qo‘shasizmi?',
    'recipeSingleIngredientAddMore': 'Yana qo‘shish',
    'recipeSingleIngredientSaveAnyway': 'Shunday saqlash',
    'recipeSingleUnitMissing': 'Bir dona hisobi uchun «Dona» birligi topilmadi',
    'recipeSelectProductTitle': 'Qaysi mahsulot uchun?',
    'recipeSelectProductSubtitle':
        'Bitta tur tanlang — har bir tur uchun bitta retsept bo‘ladi.',
    'recipeAlreadyExists': 'Retsept mavjud',
    'recipeBatchCarouselTitle': 'Partiya birligi',
    'recipeBatchCarouselSubtitle':
        'Ishlab chiqarishda qanday hisoblaysiz: qop, blok, to‘plam...',
    'recipeOutputLabel': 'Mahsulot soni',
    'recipeOutputHint': 'Masalan: 100',
    'recipeOutputSectionTitle': 'Mahsulot soni',
    'recipeOutputSectionHelper': '1 partiyadan nechta mahsulot chiqadi?',
    'recipeIngredientsSectionTitle': 'Bir partiya uchun xom ashyo miqdori',
    'recipeIngredientsSectionSubtitle':
        'Tanlangan birlikdagi bitta partiyaga ketadigan miqdorlarni kiriting.',
    'recipeOutputLabelDynamic': '1 {unit}dan qancha mahsulot chiqadi?',
    'recipeIngredientsSectionTitleDynamic':
        'Bir {unit} uchun xom ashyo miqdori',
    'recipeIngredientsSectionSubtitleDynamic':
        'Bir {unit}ga ketadigan har bir xom ashyo miqdorini kiriting.',
    'recipeAddIngredient': 'Mahsulot qo‘shish',
    'recipeCreateNewIngredientDivider': 'YOKI',
    'recipeCreateNewIngredient': 'Yangi xom ashyo yaratish',
    'recipeCreateNewIngredientShort': 'Yangi',
    'recipeCreateNewIngredientHint':
        'Ro‘yxatda yo‘q bo‘lsa, shu yerning o‘zidan qo‘shing',
    'recipeValidationSelectProduct': 'Mahsulot turini tanlang',
    'recipeValidationBatch': 'Partiya birligini tanlang',
    'recipeValidationOutput': 'Chiqim sonini kiriting',
    'recipeValidationIngredients': 'Kamida bitta xom ashyo qo‘shing',
    'recipeValidationDuplicateIngredient':
        'Bir xil xom ashyo ikki marta qo‘shilgan',
    'recipeSaveSuccess': 'Retsept saqlandi',
    'recipeRecipeBatchLine': '1 {unit} → {qty} ta',
    'recipeBack': 'Orqaga',
    'recipeIngredientSelectHint': 'Xom ashyo',
    'recipeCardStatTitleOutput': 'Chiqim',
    'recipeCardStatTitleBatchCost': 'Partiya tannarxi',
    'recipeCardStatTitleUnitCost': '1 ta tannarxi',
    'recipeCardSectionIngredients': 'Tarkib',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Retseptni o‘chirish?',
    'recipeDeleteConfirmBody':
        '“{name}” retsepti o‘chiriladi. Bu amalni qaytarib bo‘lmaydi.',
    'recipeCardTooltipOutput': 'Bitta partiyadan chiqadigan mahsulot soni.',
    'recipeCardTooltipBatchCost':
        'Bitta partiya uchun xom ashyo tannarxi (jami).',
    'recipeCardTooltipUnitCost':
        'Bitta mahsulot birligi tannarxi (jami ÷ chiqim).',
    'productionDetailTitle': 'Partiya batafsil',
    'productionDetailSummary': 'Bugungi yopilgan partiya',
    'productionDetailBatch': 'Partiya soni',
    'productionDetailOutput': 'Chiqim',
    'productionDetailFlour': 'Sarflangan un',
    'productionDetailIngredientCost': 'Xom ashyo tannarxi',
    'productionDetailSalesEstimate': 'Taxminiy tushum',
    'productionDetailBreakdown': 'Ingredientlar bo\'yicha',
    'productionDetailOneRecipeBatch': '1 partiya (retsept)',
    'productionDetailQtyTotal': 'Jami miqdor',
    'productionDetailGrams': '{g} g',
    'productionDetailPricePerUnit': '1 birlik narxi',
    'productionDetailNoIngredients':
        'Retsept ingredientlari mavjud emas yoki yuklanmadi.',
    'productionDetailReturnToday': 'Bugungi vozvrat (shu tur bo\'yicha)',
    'productionDetailEdit': 'Tahrirlash',
    'productionDetailEditSheetTitle': 'Partiya va vozvratlar',
    'productionDetailEditBatchLabel': 'Bugungi partiya soni',
    'productionDetailEditReturnsTitle': 'Shu tur bo\'yicha vozvratlar (bugun)',
    'productionDetailEditNoReturns':
        'Bugun bu tur uchun vozvrat qayd etilmagan',
    'productionDetailEditSaveBatch': 'Partiyani saqlash',
    'productionDetailBatchUpdated': 'Partiya yangilandi',
    'productionDetailReturnDeleted': 'Vozvrat o\'chirildi',
    'productionDetailDeleteReturnTitle': 'Vozvratni o\'chirish?',
    'productionDetailDeleteReturnBody':
        'Bu qayd o\'chiriladi. Bosh sahifa va summalar yangilanadi.',
    'productionDetailDeleteProductionTitle': 'Chiqimni o\'chirish?',
    'productionDetailDeleteProductionBody':
        'Ushbu chiqim qaydi o\'chiriladi. Shu tur va sanada boshqa partiya qolmasa, shu kunga yozilgan barcha vozvratlar ham o\'chiriladi.',
    'productionDetailProductionDeleted': 'Chiqim o\'chirildi',
    'productionOutTitle': 'Mahsulot chiqimi',
    'productionOutStep1': 'Mahsulot',
    'productionOutStep2': 'To\'plam',
    'productionOutStep3': 'Yakun',
    'productionOutStep1Title': 'Qaysi mahsulot?',
    'productionOutStep1Subtitle':
        'Hisoblashda bog\'langan mahsulot turini tanlang.',
    'productionOutCategoryLabel': 'Mahsulot turi',
    'productionOutCategoryHint': 'Tanlang',
    'productionOutNoRecipeWarning':
        'Bu tur uchun retsept yo\'q. Avval «Hisoblash» bo\'limida retsept yarating.',
    'productionOutStep2Title': 'Partiya miqdori',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Kasr sonlar mumkin (masalan: 1.5).',
    'productionOutBatchFieldLabel': '{unit} miqdori',
    'productionOutSummaryTitle': 'Hisob-kitob',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Xarajat',
    'productionOutIngredientsPreview': 'Sarflanadigan xom ashyo',
    'productionOutCta': 'Chiqimni qayd etish',
    'productionOutSuccess': '{qty} {unit} chiqim qayd etildi',
    'productionOutValidationSelectProduct': 'Mahsulot turini tanlang',
    'productionOutValidationNoRecipe': 'Bu tur uchun retsept topilmadi',
    'productionOutValidationBatch': 'Partiya miqdori 0 dan katta bo\'lsin',
    'productionOutStep3Title': 'Tekshirish va saqlash',
    'productionOutStep3Subtitle': 'Ma\'lumotlar to\'g\'ri bo\'lsa, saqlang.',
    'productionOutNext': 'Keyingi',
    'productionOutSearchHint': 'Mahsulot qidirish',
    'productionOutSearchEmpty': 'Hech narsa topilmadi',
    'returnCreateTitle': 'Mahsulot qaytdi',
    'returnCreateSubtitle':
        'Qaytarilgan tur va miqdorni kiriting. Tur tanlanganda sotuv narxi avtomatik chiqadi.',
    'returnProfitInfoTitle': 'Foyda va hisob',
    'returnProfitInfoBody':
        'Vozvrat qayd etilganda kunlik sotuv, tushum va foyda ko‘rsatkichlari (bosh sahifa va hisobotlar) shunga mos ravishda yangilanadi — bu real moliyaviy holatingizni aks ettiradi.',
    'returnProfitInfoShort':
        'Mahsulot qaytishi (vozvrat)ni kiritish foydani to‘g‘ri hisoblash uchun muhim.',
    'returnProductionLabel': 'Partiya (chiqim)',
    'returnNoProductionForCategory':
        'Bu tur uchun bugun chiqim qayd etilmagan. Avval chiqim kiriting.',
    'returnSearchHint': 'Mahsulot qidirish',
    'returnSearchEmpty': 'Hech narsa topilmadi',
    'returnCategoryLabel': 'Mahsulot turi',
    'returnQuantityTitle': 'Qaytarilgan miqdor',
    'returnQuantitySubtitle': 'Butun son (dona) kiriting.',
    'returnPriceLabel': 'Bir dona narxi',
    'returnReasonLabel': 'Sabab (ixtiyoriy)',
    'returnReasonHint': 'Masalan: mijoz, sifat',
    'returnCta': 'Vozvratni qayd etish',
    'returnValidationSelectProduct': 'Mahsulot turini tanlang',
    'returnValidationQty': 'Miqdor 0 dan katta bo‘lsin',
    'returnValidationPrice': 'Narxni to‘g‘ri kiriting',
    'returnSuccess': 'Vozvrat qayd etildi',
    'returnPieceSuffix': 'ta',
    'returnTotalLabel': 'Qaytgan summa',
    'returnAddReason': 'Sabab qo\'shish',
    'entryChange': 'O\'zgartirish',
    'productCategoriesTitle': 'Mahsulot turlari',
    'productCategoriesEmptyTitle': 'Hali mahsulot turlari yo\'q',
    'productCategoriesEmptySubtitle':
        'Biznesingizda sotiladigan mahsulot yoki xizmat turlarini qo\'shing',
    'addProductCategoryModalTitle': 'Yangi tur',
    'addProductCategoryModalSubtitle': 'Nom va sotuv narxini kiriting',
    'productCategoriesNameLabel': 'Mahsulot nomi',
    'productCategoriesNameHint': 'Masalan: lavash, somsa, set-menu',
    'sellingPriceLabel': 'Sotuv narxi',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Valyuta',
    'productCategoriesAddCta': 'Tur qo\'shish',
    'snackbarFillAllFields': 'Iltimos, barcha maydonlarni to\'ldiring',
    'snackbarErrorGeneric': 'Xatolik yuz berdi',
    'apiClientTimeout': 'Ulanish vaqti tugadi',
    'apiClientNoConnection': 'Internet aloqasi yo\'q',
    'apiClientUnexpected': 'Kutilmagan xatolik',
    'apiInvalidResponseFormat': 'Kutilmagan javob formati',
    'actionAdd': 'Qo\'shish',
    'actionSave': 'Saqlash',
    'editProductCategoryModalTitle': 'Turni tahrirlash',
    'editIngredientModalTitle': 'Xom ashyoni tahrirlash',
    'snackbarCategoryAdded': '{name} qo\'shildi',
    'snackbarCategoryDeleted': '{name} o\'chirildi',
    'snackbarCategoryUpdated': '{name} yangilandi',
    'ingredientsEmptyTitle': 'Hali xom ashyo yo\'q',
    'ingredientsEmptySubtitle':
        'Retsept va tannarx uchun nom, o\'lchov birligi va 1 birlik narxini kiriting.',
    'addIngredientModalTitle': 'Yangi xom ashyo',
    'addIngredientModalSubtitle':
        'Nom, birlik va narx. Valyutani narx yonidagi tugma orqali tanlang.',
    'ingredientNameLabel': 'Nomi',
    'ingredientNameHint': 'Masalan: un, suv, tuz',
    'ingredientUnitFieldLabel': 'O\'lchov birligi',
    'ingredientPricePerUnitLabel': '1 birlik narxi',
    'ingredientPricePerUnitLabelDynamic': '1 {unit} narxini kiriting',
    'productSellingPriceLabelDynamic': '1 {unit} sotuv narxi',
    'ingredientUnit_kg': 'Kilogramm (kg)',
    'ingredientUnit_gram': 'Gramm (g)',
    'ingredientUnit_litr': 'Litr (l)',
    'ingredientUnit_dona': 'Dona',
    'ingredientsAddCta': 'Xom ashyo qo\'shish',
    'ingredientAddHeroTitle': 'Yangi xom ashyo',
    'ingredientPriceHintBanner':
        'Narxni tanlangan birlik bo\'yicha to\'liq kiriting (masalan, 1 kg, 1 L yoki 1 dona). Retseptda g yoki ml ishlatsangiz ham, bu yerda umumiy narxni saqlaysiz.',
    'ingredientUnitChipsLabel': 'O\'lchov birligi',
    'snackbarIngredientAdded': '{name} qo\'shildi',
    'snackbarIngredientDeleted': '{name} o\'chirildi',
    'snackbarIngredientUpdated': '{name} yangilandi',
    'ingredientPriceInfoTitle': 'Narx haqida',
    'ingredientPriceInfoBody':
        'Xom ashyo narxini umumiy qilib kiriting (1 kg, 1 dona yoki 1 litr narxi). Keyin tizim o‘zi gram yoki ml bo‘yicha hisoblab beradi.',
    'gotIt': 'Tushunarli',
    'general': 'Umumiy',
    'manageAndSwitch': 'Boshqarish va almashtirish',
    'staff': 'Xodimlar',
    'staffManagement': 'Xodimlar boshqaruvi',
    'darkMode': 'Tungi rejim',
    'enabled': 'Yoqilgan',
    'disabled': 'O\'chirilgan',
    'language': 'Til',
    'verifiedAccount': 'Tasdiqlangan hisob',
    'verifiedAccountDesc':
        'Hisobingiz tasdiqlangan. TAQSEEM\'ning barcha imkoniyatlari siz uchun ochiq.',
    'aboutApp': 'Ilova haqida',
    'aboutAppDescription':
        "TAQSEEM — kichik va o'rta ishlab chiqaruvchi bizneslar uchun tannarx, foyda va xarajatlarni aniq hisoblash ilovasi.",
    'developer': 'Ishlab chiqaruvchi',
    'website': 'Veb-sayt',
    'support': 'Qo\'llab-quvvatlash',
    'assetImagesPreview': 'Rasmlar (ko‘rinish)',
    'version': 'Versiya',
    'logout': 'Tizimdan chiqish',
    'unknown': 'Noma\'lum',
    'profileInfo': 'Profil ma\'lumotlari',
    'profileInfoDesc': 'Telefon, email va Telegram sozlamalari',
    'phoneNumber': 'Telefon raqam',
    'email': 'Email',
    'telegram': 'Telegram',
    'linked': 'Ulangan',
    'notLinked': 'Ulanmagan',
    'link': 'Ulash',
    'changePhoto': 'Rasm o\'zgartirish',
    'aboutTagline': 'Biznesingizni bir qarashda boshqaring',
    'aboutWhyTitle': 'Nima uchun TAQSEEM?',
    'aboutWhyBody':
        'TAQSEEM — kichik va o\'rta ishlab chiqaruvchi bizneslar uchun yaratilgan zamonaviy boshqaruv tizimi. Kunlik ishlab chiqarish, chiqimlar, qaytarilgan tovarlar va sof foydani bir joyda, real vaqtda ko\'ring. Ortiqcha qog\'ozbozliksiz, ishonchli va oson.',
    'aboutFeaturesTitle': 'Asosiy imkoniyatlar',
    'featProductionTitle': 'Ishlab chiqarish hisobi',
    'featProductionDesc':
        'Kunlik ishlab chiqarilgan miqdor va tannarx nazorati.',
    'featExpensesTitle': 'Chiqimlar boshqaruvi',
    'featExpensesDesc': 'Kategoriyalar bo\'yicha barcha xarajatlarni kuzating.',
    'featReturnsTitle': 'Qaytarilganlar',
    'featReturnsDesc':
        'Qaytgan tovarlar va yo\'qotishlarni aniq hisobga oling.',
    'featReportsTitle': 'Statistika va hisobotlar',
    'featReportsDesc': 'Kunlik, haftalik va oylik grafiklar hamda analitika.',
    'featMultiShopTitle': 'Ko\'p filial',
    'featMultiShopDesc':
        'Bir nechta shoxobcha va filiallarni bitta akkauntdan boshqaring.',
    'featRecipesTitle': 'Retseptlar',
    'featRecipesDesc':
        'Retsept va ingredientlar tannarxini avtomatik hisoblang.',
    'featMultiLangTitle': 'Ko\'p tilli',
    'featMultiLangDesc':
        'Ilova 7 ta tilda: o\'zbek, rus, qozoq, qirg\'iz va boshqalar.',
    'featDarkModeTitle': 'Tungi / kunduzgi rejim',
    'featDarkModeDesc': 'Ko\'zingizga yoqimli tungi va kunduzgi rejimlar.',
    'aboutContactTitle': 'Biz bilan bog\'laning',
    'aboutTelegramChannel': 'Telegram kanal',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Yordam',
    'aboutWebsite': 'Veb-sayt',
    'personalInfo': 'Shaxsiy ma\'lumotlar',
    'pressBackAgainToExit': 'Chiqish uchun yana bir marta bosing',
    'editAction': 'Tahrirlash',
    'editExpense': 'Xarajatni tahrirlash',
    'deleteExpense': 'Xarajatni o\'chirish',
    'deleteExpenseConfirm': 'Bu xarajatni o\'chirishni tasdiqlaysizmi?',
    'expenseDeleted': 'Xarajat o\'chirildi',
    'expenseUpdated': 'Xarajat yangilandi',
    'expenseDeleteFailed': 'O\'chirishda xatolik',
    'expenseUpdateFailed': 'Yangilashda xatolik',
    'undo': 'Qaytarish',
    'loginMethods': 'Kirish usullari',
    'editName': 'Ismni o\'zgartirish',
    'editEmail': 'Emailni o\'zgartirish',
    'profileUpdated': 'Ma\'lumotlar yangilandi',
    'invalidEmail': 'Email noto\'g\'ri',
    'nameRequired': 'Ism kiritilishi kerak',
    'readOnly': 'O\'zgartirib bo\'lmaydi',
    'takePhoto': 'Kamera orqali olish',
    'chooseFromGallery': 'Galereyadan tanlash',
    'removePhoto': 'Rasmni olib tashlash',
    'removePhotoConfirm': 'Profil rasmini olib tashlaysizmi?',
    'remove': 'Olib tashlash',
    'uploadingPhoto': 'Yuklanmoqda...',
    'photoUpdated': 'Rasm yangilandi',
    'photoRemoved': 'Rasm olib tashlandi',
    'photoUploadFailed': 'Rasmni yuklab bo\'lmadi',
    'businessOwner': 'Biznes egasi',
    'seller': 'Sotuvchi',
    'deleteAccount': 'Hisobni o\'chirish',
    'deleteAccountDesc': 'Akkauntingizni butunlay o\'chirish',
    'deleteAccountConfirm': 'Albatta o\'chirish',
    'deleteAccountTitle': 'Hisobingizni o\'chirmoqchimisiz?',
    'deleteAccountWarning':
        'Hisobingiz o\'chirilsa, barcha do\'konlaringiz, hisobotlaringiz, retseptlaringiz va ma\'lumotlaringiz butunlay o\'chadi. Bu amalni qaytarib bo\'lmaydi.',
    'deleteAccountContinue': 'Davom etish',
    'deleteAccountFinalTitle': 'Yakuniy tasdiqlash',
    'deleteAccountFinalWarning':
        'Bu oxirgi imkoniyat. Tugmani bossangiz hisobingiz va barcha ma\'lumotlaringiz darhol o\'chiriladi.',
    'deleteAccountProcessing': 'Hisob o\'chirilmoqda...',
    'deleteAccountSuccess': 'Hisobingiz muvaffaqiyatli o\'chirildi.',
    'deleteAccountFailed': 'Hisobni o\'chirishda xatolik yuz berdi.',
    'signInWithApple': 'Apple bilan kirish',
    'appleSignInFailed': 'Apple orqali kirishda xatolik yuz berdi.',
    'signInWithGoogle': 'Google bilan kirish',
    'googleSignInFailed': 'Google orqali kirishda xatolik yuz berdi.',
    'cancel': 'Bekor qilish',
    'delete': 'O\'chirish',
    'privacyPolicy': 'Maxfiylik siyosati',
    'privacyPolicyDesc': "Shaxsiy ma'lumotlar himoyasi",
    'termsOfService': 'Foydalanish shartlari',
    'termsOfServiceDesc': "Xizmat ko'rsatish qoidalari",
    'contactSection': 'Aloqa',
    'socialChannels': 'Bizning ijtimoiy tarmoqlar',
    'socialChannelsDesc': 'Yangiliklar va e\'lonlar',
    'supportContact': 'Texnik yordam',
    'supportContactDesc': 'Telegram orqali biz bilan bog\'laning',
    'account': 'Hisob',
    'logoutDesc': 'Hisobingizdan chiqish',
    'logoutConfirm': 'Tizimdan chiqmoqchimisiz?',
    'madeInUzbekistan': "O'zbekistonda ishlab chiqilgan",
    'goBack': 'Ortga qaytish',
    'onboardingTitle1': 'Har qanday biznes uchun',
    'onboardingDesc1':
        'Nonvoyxona, shashlikxona, somsaxona, shirinliklar, fastfood — barchasini bir joydan boshqaring',
    'onboardingTitle2': 'Tannarx va foyda hisobi',
    'onboardingDesc2':
        'Har bir mahsulotning tannarxini aniq hisoblab, real foydangizni bilib oling',
    'onboardingTitle3': 'Biznesingiz nazoratda',
    'onboardingDesc3':
        'Sotuv, xarajat va ishlab chiqarishni real vaqtda kuzatib boring',
    'skip': 'O\'tkazib yuborish',
    'next': 'Keyingi',
    'getStarted': 'Boshlash',
    'welcomeBack': 'Xush kelibsiz!',
    'loginSubtitle': 'Davom etish uchun tizimga kiring',
    'password': 'Parol',
    'enterPhone': 'Telefon kiriting',
    'enterPassword': 'Parol kiriting',
    'loginButton': 'Kirish',
    'noAccount': 'Akkaunt yo\'qmi?',
    'registerLink': 'Ro\'yxatdan o\'ting',
    'tryAgain': 'Qayta urinish',
    'noInternet': 'Internet ulanishda xatolik',
    'appTagline': 'Kichik biznes uchun aqlli tizim',
    'firstTimeHint': "Birinchi marta kirayapsizmi? Avval ",
    'createNewAccount': 'yangi hisob yarating',
    'registerTitle': "Ro'yxatdan o'tish",
    'registerSubtitle': "Barcha ma'lumotlarni kiriting",
    'fullNameHint': 'Ism va familiya',
    'enterName': 'Ism kiriting',
    'confirmPasswordHint': 'Parolni tasdiqlang',
    'passwordsNotMatch': 'Parollar mos emas',
    'otpTitle': 'Kodni kiriting',
    'otpSentTo': "4 xonali tasdiqlash kodi\n{phone}\nraqamiga yuborildi.",
    'resendCode': 'Kodni qayta yuborish',
    'resendIn': 'Qayta yuborish: {time}',
    'codeNotReceived': 'Kod kelmayaptimi?',
    'smsHelpTitle': 'SMS kod kelmayaptimi?',
    'smsHelpCauses': "Quyidagi sabablar ko'pchilikda uchraydi:",
    'smsSpamTitle': 'Spam papkasi',
    'smsSpamBody':
        "SMS bo'limida \"Spam\" yoki \"Keraksiz\" papkasini tekshiring. Bizdan yuborilgan SMS 4546 raqamdan keladi.",
    'smsBalanceTitle': 'Uzmobile balansi',
    'smsBalanceBody':
        "Uzmobile operatorida balans bo'lmasa SIM karta SMS qabul qilmasligi mumkin.",
    'understood': 'Tushundim',
    'policyLoginPrefix': 'Kirish orqali ',
    'policyRegisterPrefix': "Ro'yxatdan o'tish orqali ",
    'policyAnd': ' va ',
    'policySuffix': ' siyosatini qabul qilasiz',
    'policyTerms': 'Shartlar',
    'policyPrivacy': 'Maxfiylik',
    'stepForm': "Ma'lumotlar",
    'stepVerify': 'Tasdiqlash',
    'stepEnterApp': 'Dasturga\nkiring',
    'phoneExistsTitle': "Raqam ro'yxatdan o'tgan",
    'phoneExistsBody':
        "{phone} raqami allaqachon ro'yxatdan o'tgan.\n\nUshbu raqam bilan tizimga kiring.",
    'cancelShort': 'Bekor',
    'socialComingSoon': '{name} orqali kirish tez orada ulashiladi',
    'telegramConnecting': 'Ulanmoqda...',
    'telegramConnectingHint': 'Telegram ochilmoqda',
    'telegramWaitingTitle': 'Telegram kutilmoqda',
    'telegramWaitingHint':
        'Telegramda telefon raqamingizni yuboring va ilovaga qaytish tugmasini bosing',
    'telegramOpenAgain': 'Telegramni qayta ochish',
    'telegramRetry': 'Qaytadan urinish',
    'telegramBackToLogin': 'Kirishga qaytish',
    'telegramSessionExpired': "Vaqt tugadi. Qaytadan urinib ko'ring.",
    'tgConnectTitle': 'Telegramni ulash',
    'tgConnectSubtitle':
        'Bildirishnomalarni Telegram orqali olish uchun hisobingizni ulang',
    'tgConnectStep1': 'Telegram ochiladi va botimiz topiladi',
    'tgConnectStep2': 'Telegramda «Start» tugmasini bosing',
    'tgConnectStep3': "Hisobingiz avtomatik bog'lanadi",
    'tgConnectOpen': 'Telegramni ochish',
    'tgConnectWaitingTitle': 'Telegramda tasdiqlang',
    'tgConnectWaitingHint':
        "Telegramda «Start» tugmasini bosing. Bog'langach avtomatik qaytasiz.",
    'tgConnectSuccessTitle': 'Telegram ulandi!',
    'tgConnectSuccessHint':
        'Endi muhim bildirishnomalarni Telegram orqali olasiz.',
    'tgConnectErrorTitle': "Ulab bo'lmadi",
    'tgConnectErrorHint':
        "Bu Telegram hisobi boshqa foydalanuvchiga bog'langan bo'lishi mumkin. Qaytadan urinib ko'ring.",
    'loginInfoPrefix': "Oldin hisob yaratmagan bo'lsangiz ",
    'loginInfoAction': 'Hisob Yaratish',
    'loginInfoSuffix': ' tugmasini bosing',
    'tapMapToSelect': 'Joylashuvni tanlash uchun xaritaga bosing',
    'locationPermDenied': "Joylashuvga ruxsat berilmagan. Sozlamalarga o'ting.",
    'locationError': 'Joylashuvni aniqlashda xatolik yuz berdi',
    'tutorialStep1Title': "Mahsulot qo'shing",
    'tutorialStep1Desc': 'Tayyorlaydigan mahsulot turini kiriting',
    'tutorialStep2Title': "Xom ashyo qo'shing",
    'tutorialStep2Desc': 'Retsept uchun kerakli ingredientlarni kiriting',
    'tutorialStep3Title': 'Hisoblash yarating',
    'tutorialStep3Desc': '1 ta mahsulot uchun xom ashyo miqdorini kiriting',
    'tutorialGoAction': "O'tish",
    'tutorialSkip': "O'tkazib yuborish",
    'tutorialStep4Title': 'Chiqimni qayd eting',
    'tutorialStep4Desc': 'Bugun qancha mahsulot chiqqanini kiriting',
    'tutorialGoSetup': "Sozlamalar tugmasini bosing",
    'tutorialGoSetupSub': "Mahsulot, xom ashyo va hisoblashni sozlang",
    'tutorialTapAdd': "Qo'shish tugmasini bosing",
    'tutorialProductIncomeTitle': "Mahsulot kirimi",
    'tutorialProductIncomeDesc':
        "Bugungi mahsulot chiqimini shu tugma orqali qayd eting",
    'tutorialOpenCardTitle': "Bo'limga o'ting",
    'tutorialOpenCardDesc': "Bu kartani bosib, tegishli sozlamaga kiring",
    'tutorialSettingsHintTitle': "Boshlash uchun sozlang",
    'tutorialSettingsHintMessage':
        "Mahsulot va xom ashyolarni kiriting — ilova tannarx va foydani o'zi hisoblab beradi.",
    'createBusiness': 'Biznes yaratish',
    'businessTypeStep': 'Kategoriya',
    'businessDetailsStep': "Ma'lumotlar",
    'businessLocationStep': 'Lokatsiya',
    'selectBusinessType': 'Biznes turini tanlang',
    'selectBusinessTypeDesc':
        'O\'zingizga mos kategoriyani tanlang — ilova ichida hamma narsa shunga moslashadi',
    'businessDetailsTitle': 'Biznes haqida',
    'businessDetailsDesc': 'Biznesingizning asosiy ma\'lumotlarini kiriting',
    'businessName': 'Biznes nomi',
    'businessDescHint': 'Qisqacha tavsif (ixtiyoriy)',
    'description': 'Tavsif',
    'address': 'Manzil',
    'businessLocationTitle': 'Lokatsiya',
    'businessLocationDesc':
        'GPS orqali aniq joylashuvni saqlang yoki manzilni qo\'lda kiriting',
    'useGpsLocation': 'GPS orqali joylashuv',
    'fetchingLocation': 'Joylashuv aniqlanmoqda...',
    'locationSaved': 'Joylashuv saqlandi',
    'orManualAddress': 'yoki qo\'lda kiriting',
    'addressHint': 'Masalan: Toshkent sh., Amir Temur ko\'chasi, 1',
    'locationOptionalNote':
        'Lokatsiya ixtiyoriy. Keyinchalik ham qo\'shish mumkin.',
    'businessCreated': 'Biznes yaratildi! 🎉',
    'businessCreatedDesc':
        '{name} muvaffaqiyatli yaratildi. Endi boshqaruv panelidan foydalanishingiz mumkin.',
    'startWorking': 'Ishni boshlash',
    'fieldRequired': 'Bu maydon majburiy',
    'continueWizard': 'Davom etish',
    'customBusinessTypeInfo':
        'Biznesingiz turini yozing — biz uni hisobga olamiz',
    'customBusinessTypeHint': 'Masalan: Pishiriqlar, Limon limonadi...',
    'businessNameHint': 'Masalan: Markaziy Novvoyxona',
    'businessNameRequired': 'Biznes nomini kiriting',
    'businessNameMinLength': 'Kamida 2 ta harf',
    'selectCurrency': 'Valyuta',
    'selectCurrencyDesc':
        'Hisobot va narxlarda ishlatiladigan valyutani tanlang',
    'gpsAutoDetectSubtitle': 'Hozirgi joylashuvingizni avtomatik aniqlash',
    'orDivider': 'yoki',
    'manualAddressLabel': 'Manzilni qo\'lda kiriting',
    'createBusinessSubmit': 'Biznesni yaratish',
    // ── Employees ──
    'employeesTitle': 'Xodimlar',
    'employeesMenuDesc': 'Xodimlar va ularning ruxsatlari',
    'addEmployee': 'Xodim qo\'shish',
    'employeeNameLabel': 'Xodim ismi',
    'employeePhoneLabel': 'Telefon raqam',
    'employeePasswordLabel': 'Parol',
    'employeesEmptyTitle': 'Hali xodim yo\'q',
    'employeesEmptyDesc':
        'Birinchi xodimingizni qo\'shing va ruxsatlarini sozlang',
    'employeeSeatActive': 'Faol',
    'employeeSeatPastDue': 'To\'lov kerak',
    'employeeSeatRenews': 'Yangilanadi: {date}',
    'employeeFreeSlotsLeft': 'Bepul o\'rin: {n} ta qoldi',
    'employeeNoFreeSlots': 'Bepul o\'rinlar tugadi',
    'employeeFridayDiscount': 'Juma chegirmasi −{percent}%',
    'employeeConfirmTitle': 'Kodni tasdiqlang',
    'employeeConfirmSentTo': '{phone} raqamiga 4 xonali kod yuborildi',
    'employeeCodeLabel': 'Tasdiqlash kodi',
    'employeeConfirmBtn': 'Tasdiqlash',
    'employeeCreatedMsg': 'Xodim muvaffaqiyatli qo\'shildi',
    'employeeRemoveTitle': 'Xodimni chiqarish',
    'employeeRemoveConfirm': 'Bu xodim biznesga kira olmaydi. Davom etamizmi?',
    'employeeRemovedMsg': 'Xodim chiqarildi',
    'employeePermsTitle': 'Ruxsatlar',
    'employeePermsDesc': 'Xodim qaysi bo\'limlarni boshqara olishini tanlang',
    'employeePermsSaved': 'Ruxsatlar saqlandi',
    'employeeSaveBtn': 'Saqlash',
    'employeeContinueBtn': 'Davom etish',
    'permViewReports': 'Hisobotlar',
    'permManageProducts': 'Mahsulotlar',
    'permManageRecipes': 'Retseptlar',
    'permManageProduction': 'Ishlab chiqarish',
    'permManageExpenses': 'Xarajatlar',
    'permManageSales': 'Sotuv / Qaytarish',
    'languageSelectTitle': 'Tilni tanlang',
    'languageSelectSubtitle':
        '7 ta til — o\'zbek (lotin va kirill), ingliz, rus, qozoq, qirg\'iz va turk',
    'onboardingContinue': 'Davom etish',
    'authErrorGoogleNoToken':
        'Google orqali kirish amalga oshmadi. Qayta urinib ko\'ring.',
    'authErrorAppleNoToken':
        'Apple orqali kirish amalga oshmadi. Qayta urinib ko\'ring.',
    'authErrorGoogleUnsupported':
        'Bu qurilmada Google orqali kirish qo\'llab-quvvatlanmaydi.',
  };

  static const _uzCyrl = {
    'inventorySave': 'Сақлаш',
    'inventoryAuto': 'Автоматик',
    'ratingYourPlace': 'Сизнинг ўрнингиз',
    'ratingLeaderNow': 'Сиз етакчисиз! Ўрнингизни сақлаб қолинг',
    'ratingToNext': '{place}-ўринга чиқиш учун яна {n} балл',
    'ratingWouldBe': 'Ҳисобингиз тасдиқланса, ҳозир {place}-ўринда бўлардингиз',
    'ratingNotListedShort':
        'Рейтингда фақат тасдиқланган бизнеслар кўринади. Балларингиз йиғилиб боряпти.',
    'ratingLeaders': 'Етакчилар',
    'ratingBusinessesCount': '{n} та бизнес',
    'ratingPlaceLabel': 'Ўрин',
    'ratingPointsLabel': 'Балл',
    'ratingPreviewTitle': 'Рейтингда шундай кўринасиз',
    'ratingExtraInfo': 'Қўшимча маълумотлар',
    'ratingPhoneMissingTitle': 'Телефон рақам уланмаган',
    'ratingPhoneMissingBody':
        'Сиз телефон рақам билан эмас, эмаил орқали рўйхатдан ўтгансиз. Рейтингда рақам кўриниши учун профилингизга телефон рақамингизни уланг.',
    'ratingPhoneLink': 'Рақам улаш',
    'linkPhoneAction': 'Улаш',
    'linkPhoneTitle': 'Телефон рақам улаш',
    'linkPhoneNewTitle': 'Телефон рақамингиз',
    'linkPhoneSubtitle':
        'Рақамингизга тасдиқлаш коди юборилади. Кейин шу рақам билан ҳам кира оласиз.',
    'linkPhoneSuccess': 'Телефон рақам уланди.',
    'imagePick': 'Расм танлаш',
    'imageChange': 'Расмни алмаштириш',
    'imageRemove': 'Расмни ўчириш',
    'ratingTitle': 'Рейтинг',
    'ratingPoints': 'балл',
    'ratingMyRank': '{rank}-ўрин · {total} та бизнес ичида',
    'ratingPlace': '{rank}-ўрин',
    'ratingHistory': 'Балл тарихи',
    'ratingRules': 'Рейтинг шартлари',
    'ratingSettings': 'Рейтинг созламалари',
    'ratingEmpty': 'Ҳозирча рейтингда бизнеслар ёъқ',
    'ratingYou': 'сиз',
    'ratingReasonProduction': 'Маҳсулот чиқарган кун учун',
    'ratingReasonSetup': 'Созламаларни тўлиқ созлагани учун',
    'ratingReasonOther': 'Бонус балл',
    'ratingAwardTitle': 'Балл қўшилди!',
    'ratingAwardTotal': 'Жами: {n} балл',
    'ratingAwardOk': 'Ажойиб!',
    'ratingRulesIntro': 'Балл қандай йиғилади?',
    'ratingRuleProductionTitle': 'Ҳар куни маҳсулот чиқариш',
    'ratingRuleProductionDesc':
        '"Маҳсулот чиқди" киритган ҳар бир кун учун — кунига бир марта.',
    'ratingRuleSetupTitle': 'Созламаларни тўлиқ созлаш',
    'ratingRuleSetupDesc':
        'Маҳсулот, хом ашё ва ретсептни киритганингизда — бир марта.',
    'ratingRulesNoteTitle': 'Муҳим',
    'ratingRulesNote3':
        'Балл тенг бўлса, олдинроқ қўшилган бизнес юқорида туради.',
    'ratingRulesNote4': '1, 2 ва 3-ўринлар алоҳида белгиланади.',
    'ratingSettingsAuto':
        'Бизнес номи, расми ва бали рейтингда автоматик кўринади. Қуйида яна нималар кўринишини танланг.',
    'ratingBusinessPhoto': 'Бизнес расми',
    'ratingShowPhone': 'Телефон рақам кўринсин',
    'ratingShowProducts': 'Маҳсулотлар кўринсин',
    'ratingShowProductsHint':
        'Маҳсулот турлари расми билан кўринади. Расмларни Созламалар → Маҳсулотлар бўлимида қўшинг.',
    'ratingShowLocation': 'Жойлашув кўринсин',
    'ratingLocationDetect': 'Аниқлаш',
    'ratingLocationUpdate': 'Янгилаш',
    'ratingLocationNone': 'Жойлашув ҳали аниқланмаган',
    'ratingSettingsSaved': 'Созламалар сақланди',
    'ratingCall': 'Қўнғироқ',
    'ratingOpenMap': 'Харитада',
    'ratingProducts': 'Маҳсулотлар',
    'ratingNoExtraInfo': 'Бизнес қўшимча маълумот улашмаган.',
    'ratingHistoryEmpty': 'Ҳозирча балл ёъқ',
    'ratingNotListedTitle': 'Ҳали рейтингда эмассиз',
    'ratingNotListedBody':
        'Рейтингда фақат тасдиқланган бизнеслар кўринади. Балларингиз барибир йиғилиб боради — ҳисобингиз тасдиқлангач, дарҳол ўз ўрнингизни эгаллайсиз.',
    'ratingEmptyHint': 'Тасдиқланган бизнеслар шу ерда кўринади.',
    'ratingReasonVerified': 'Ҳисоб тасдиқлангани учун',
    'ratingRuleVerifiedTitle': 'Тасдиқланган ҳисоб',
    'ratingRuleVerifiedDesc':
        'Ҳисобингиз тасдиқланганда — ҳар бир муддат учун.',
    'ratingRulesNote1': 'Рейтингда фақат тасдиқланган бизнеслар кўринади.',
    'ratingRulesNote2':
        'Балл ҳамма бизнесларга йиғилади — ҳисобингиз тасдиқлангач, тўплаган балларингиз билан рейтингга чиқасиз.',
    'ratingTotalPoints': 'Жами балл',
    'inventoryTitle': 'Хомашё омбори',
    'inventoryTotalValue': 'Омбордаги қиймат',
    'inventoryLowCount': '{n} та кам қолди',
    'inventoryEmptyTitle': 'Омбор ҳали бўш',
    'inventoryEmptySubtitle':
        'Хом ашё сотиб олганда кирим қилинг — қолдиқ ва нарх ўзи ҳисобланади',
    'inventoryRestock': 'Кирим',
    'inventoryRestockTitle': 'Хом ашё кирими',
    'inventoryHistory': 'Кирим тарихи',
    'inventoryLow': 'Кам қолди',
    'inventoryOut': 'Тугаган',
    'inventoryDaysLeft': '~{n} кунга етади',
    'inventoryStock': 'Қолдиқ',
    'inventoryUnitPrice': 'Бирлик нархи',
    'inventoryValue': 'Қиймати',
    'inventoryCount': 'Санаш',
    'inventoryCountHint': 'Омборда аслида қанча бор?',
    'inventoryCountSaved': 'Қолдиқ янгиланди',
    'inventoryMinStock': 'Огоҳлантириш чегараси',
    'inventoryMinStockAuto': 'Автоматик — 2 кунга етмаса',
    'inventoryNewIngredient': 'Янги хом ашё',
    'inventoryQuantity': 'Миқдори',
    'inventoryTotalAmount': 'Умумий сумма',
    'inventoryCashNote': 'Сумма кассага чиқим бўлиб ёзилади',
    'inventoryRestockSaved': 'Кирим сақланди',
    'inventorySearchHint': 'Хом ашё ёки изоҳ',
    'inventoryTypeAll': 'Ҳаммаси',
    'inventoryTypeConsumption': 'Сарф',
    'inventoryHistoryEmpty': 'Ҳеч нарса топилмади',
    'inventoryDeleteTitle': 'Киримни ўчирасизми?',
    'inventoryDeleteBody': 'Омбор қолдиғи ва кассадаги чиқим ҳам бекор бўлади.',
    'inventoryLowBanner': 'Кам қолди: {names}',
    'inventoryRemaining': 'Қолдиқ: {v}',
    'inventoryDate': 'Сана',
    'inventoryToday': 'Бугун',
    'inventoryPickIngredient': 'Хом ашёни танланг',
    'inventoryValidation': 'Миқдор ва суммани киритинг',
    'recipeKindPickTitle': 'Қандай ҳисоблаш яратамиз?',
    'recipeKindSingleTitle': 'Битта маҳсулот',
    'recipeKindSingleSubtitle': '1 партиядан фақат битта маҳсулот чиқади',
    'recipeKindMixTitle': 'Аралаш партия',
    'recipeKindMixSubtitle': '1 партиядан бир неча хил маҳсулот чиқади',
    'recipeSectionSingle': 'Маҳсулот рецептлари',
    'recipeSectionMix': 'Аралаш партиялар',
    'mixCreateTitle': 'Аралаш партия',
    'mixEditTitle': 'Аралаш партияни таҳрирлаш',
    'mixProductsTitle': 'Қайси маҳсулотлар чиқади?',
    'mixProductsHint':
        'Камида 2 та. Ўз рецепти бор маҳсулотларни ҳам қўшса бўлади.',
    'mixUnitTitle': 'Партия бирлиги',
    'mixCopyFrom': 'Рецептдан олиш:',
    'mixCopyConfirmTitle': 'Хом ашё алмаштирилсинми?',
    'mixCopyConfirmAction': 'Алмаштириш',
    'mixValidationProducts': 'Камида 2 та маҳсулот қўшинг',
    'mixNameLabel': 'Номи',
    'mixNameHint': 'Масалан: Оддий хамир',
    'mixUnitCostTitle': '1 дона таннархи (сотув қийматига қараб)',
    'recipeOutputsAddCount': 'Қўшиш ({n})',
    'mixCopyConfirmBody':
        'Ҳозирги рўйхат «{name}» хом ашёси билан алмаштирилади.',
    'mixBatchCost': '1 {unit} харажати',
    'productionOutRecipeLabel': 'Нима тайёрланди?',
    'productionOutNoRecipes':
        'Ҳали ҳисоблаш йўқ. Аввал «Ҳисоблаш» бўлимида рецепт яратинг.',
    'productionOutItemsTitle': 'Нима чиқди?',
    'productionOutItemsHint':
        'Одатий тақсимотдан тўлдирилди. Бугун бошқача бўлса — сонини ўзгартиринг.',
    'productionOutItemsReset': 'Одатийга қайтариш',
    'productionSettingsTitle': 'Чиқим созламалари',
    'productionSettingWithoutRecipe': 'Рецептсиз маҳсулотлар',
    'productionSettingWithoutRecipeDesc':
        'Рецепти йўқ маҳсулотни ҳам чиқим қилиш — фақат сони киритилади',
    'productionOutQtyTitle': 'Нечта чиқди?',
    'productionOutEnableWithoutRecipe': 'Рецептсиз киритишни ёқиш',
    'productionOutItemsEmpty': 'Камида битта маҳсулот сонини киритинг',
    'productionOutTotalPieces': 'Жами чиқди',
    'productionOutSaveChanges': 'Ўзгаришларни сақлаш',
    'productionEditTitle': 'Чиқимни таҳрирлаш',
    'productionDetailProducts': 'Маҳсулотлар бўйича',
    'recipeOutputsAdd': 'Яна маҳсулот қўшиш',
    'recipeOutputsAddHint': 'Бир партиядан бир неча хил маҳсулот чиқса',
    'recipeOutputsMultiHint':
        'Бу одатий тақсимот. Чиқим киритаётганда ҳар сафар ўзгартирса бўлади. Харажат маҳсулотларга сотув қийматига қараб бўлинади.',
    'recipeOutputsPickTitle': 'Яна қайси маҳсулот чиқади?',
    'recipeOutputsPickEmpty':
        'Қўшиш учун бўш маҳсулот йўқ. Аввал «Маҳсулотлар» бўлимида янги маҳсулот яратинг.',
    'shopAddressLoading': "Манзил аниқланмоқда…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "Бизнесингиз номи қандай?",
    'shopOptional': "ихтиёрий",
    'shopMyLocation': "Ҳозирги жойим",
    'shopPickOnMap': "Харитадан",
    'shopConfirmLocation': "Шу жойни танлаш",
    'shopMoveMapHint': "Харитани суринг — белги аниқ жойга тушсин",
    'shopLocationChange': "Ўзгартириш",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Телефон рақамингиз",
    'authPasswordTitle': "Паролингизни киритинг",
    'authLoginWithCode': "Паролни унутдингизми? SMS код билан киринг",
    'authCodeTitle': "SMS кодни киритинг",
    'authCodeSentTo': "{phone} рақамига 4 хонали код юборилди",
    'authChangeNumber': "Рақамни ўзгартириш",
    'authSetPasswordSubtitle':
        "Кейинги сафар тез кириш учун парол қўйинг. Буни кейинроқ ҳам қилишингиз мумкин.",
    'authRepeatPassword': "Паролни такрорланг",
    'authPasswordsMismatch': "Пароллар бир хил эмас",
    'authSave': "Сақлаш",
    'authLater': "Кейинроқ",
    'ob1a': "Нонвойхона, сомсахона, шашликхона ва бошқалар",
    'ob1b': "Бир нечта бизнес битта иловада",
    'ob1c': "Ходимлар билан бирга ишлаш",
    'ob2a': "Рецепт бўйича таннарх автоматик",
    'ob2b': "Ҳар бир маҳсулот фойдаси аниқ",
    'ob2c': "Хом ашё сарфи ҳисоби",
    'ob3a': "Кунлик ишлаб чиқариш ва сотув",
    'ob3b': "Касса: кирим ва чиқим",
    'ob3c': "Заказлар ва дўконлар назорати",
    'changePasswordTitle': "Паролни ўзгартириш",
    'changePasswordMenuDesc': "Кириш паролини янгилаш",
    'setPasswordTitle': "Парол ўрнатиш",
    'setPasswordHint':
        "Тизимга кирдингиз. Энди янги парол ўрнатинг — кейинги сафар шу парол билан кирасиз.",
    'currentPasswordHint': "Жорий парол",
    'passwordChangedSuccess': "Парол ўзгартирилди",
    'passwordMinHint': "Камида 8 белги",
    'statsChartTitle': "Охирги 30 кун",
    'statsIncome': "Даромад",
    'statsExpense': "Харажат",
    'statsProfit': "Фойда",
    'statsTotalsTitle': "Умумий суммалар",
    'statsIngredientCost': "Хом ашё",
    'statsExternalExpenses': "Бошқа харажатлар",
    'statsEmptyDesc':
        "Чиқим ва харажат киритилгач, бу ерда график пайдо бўлади",
    'statsTrueCostTitle': "Маҳсулот асл таннархи",
    'statsTrueCostInfoTitle': "Асл таннарх нима?",
    'statsTrueCostInfoBody':
        "Ҳисоблаш саҳифасидаги таннарх фақат хом ашёдан ҳисобланади. Лекин маҳсулот ижара, ёқилғи, иш ҳақи каби бошқа харажатларни ҳам ўзига олади.\n\nАсл таннарх — хом ашё устига шу харажатларнинг маҳсулотга тўғри келадиган улуши қўшилгани.\n\nТақсимлаш даромад улуши бўйича: кўпроқ пул келтирган маҳсулот кўпроқ харажат кўтаради. Масалан 300 000 сўм бошқа харажат бўлса ва сомса умумий даромаднинг 2/3 қисмини берган бўлса, унга 200 000 сўм тўғри келади.\n\nСотув нархини шу рақамдан юқори қўйинг — акс ҳолда маҳсулот зарар келтиради.",
    'notificationsTitle': "Билдиришномалар",
    'notificationsMenuDesc': "Хабарлар ва эслатмалар",
    'notificationsEmptyTitle': "Билдиришнома йўқ",
    'notificationsEmptyDesc': "Янги хабарлар шу ерда кўринади",
    'notificationsMarkAllRead': "Ҳаммасини ўқилган деб белгилаш",
    'notificationsAllRead': "Ҳаммаси ўқилган деб белгиланди",
    'notificationsDeleted': "Билдиришнома ўчирилди",
    'notificationsSettings': "Билдиришнома созламалари",
    'notifPrefAll': "Барча билдиришномалар",
    'notifPrefAllDesc': "Кунлик тилак ва заказ эслатмаларини бошқаради",
    'notifPrefsNote':
        "Ўчирилса кунлик тилак ва заказ эслатмалари келмайди. Ходим қўшилиши ва тизим хабарлари муҳим — улар барибир етказилади.",
    'ordersNewTitle': 'Янги заказ',
    'ordersEditTitle': 'Заказни таҳрирлаш',
    'ordersDetailTitle': 'Заказ',
    'ordersTabToday': 'Бугун',
    'ordersTabTomorrow': 'Эртага',
    'ordersTabAll': 'Ҳаммаси',
    'ordersFilterAll': 'Барчаси',
    'ordersStatusActive': 'Фаол',
    'ordersStatusDelivered': 'Топширилган',
    'ordersStatusCancelled': 'Бекор қилинган',
    'ordersEmpty': 'Заказлар йўқ',
    'ordersEmptyDesc':
        'Биринчи заказни яратинг — мижоз ва маҳсулотларни киритинг',
    'ordersPaid': 'Тўланган',
    'ordersUnpaid': 'Тўланмаган',
    'ordersPartiallyPaid': 'Заклад {paid} · Қолдиқ {remaining}',
    'ordersDeliverAction': 'Топширилди',
    'ordersDeliverTitle': 'Заказни топшириш',
    'ordersRemainingLabel': 'Қолдиқ',
    'ordersPaymentNowLabel': 'Ҳозир олинган тўлов',
    'ordersFillAll': 'Ҳаммаси',
    'ordersPayLater': 'Кейин тўлайди',
    'ordersPayLaterHint': 'Тўловсиз топширилади — қолдиқ кейин тўланади',
    'ordersDeliverConfirm': 'Топширилди',
    'ordersDelivered': 'Заказ топширилди',
    'ordersSelectCustomerRequired': 'Мижозни танланг',
    'ordersPaymentAdded': 'Тўлов қўшилди',
    'ordersDeliveredAt': 'Топширилган вақти',
    'ordersAddPayment': 'Тўлов қўшиш',
    'ordersPaymentAmountLabel': 'Тўлов суммаси',
    'ordersPaymentDateLabel': 'Тўлов вақти',
    'ordersPaymentNoteLabel': 'Изоҳ',
    'ordersPaymentExceeds': 'Тўлов қолдиқдан ошмаслиги керак',
    'ordersPaymentsTitle': 'Тўловлар',
    'ordersNoPayments': 'Ҳали тўлов йўқ',
    'ordersItemsTitle': 'Маҳсулотлар',
    'ordersProductLabel': 'Маҳсулот',
    'ordersAddItem': 'Маҳсулот қўшиш',
    'ordersNoProducts': 'Аввал Созлаш бўлимида маҳсулот қўшинг',
    'ordersUnitPriceLabel': 'Бирлик нархи',
    'ordersCustomerTitle': 'Мижоз',
    'ordersExistingCustomer': 'Мавжуд мижоз',
    'ordersNewCustomer': 'Янги мижоз',
    'ordersSelectCustomer': 'Мижозни танланг',
    'ordersSearchCustomer': 'Исм ёки телефон...',
    'ordersNoCustomers': 'Мижоз топилмади',
    'ordersCustomerNameLabel': 'Исми',
    'ordersDeliveryTitle': 'Топшириш',
    'ordersDeliveryDateLabel': 'Сана',
    'ordersDeliveryTimeLabel': 'Вақт',
    'ordersOtherDate': 'Бошқа сана',
    'ordersAdvanceLabel': 'Заклад (олдиндан тўлов)',
    'ordersAdvanceExceeds': 'Заклад жами суммадан ошмаслиги керак',
    'ordersRemainingAfterAdvance': 'Топширишда қолади',
    'ordersTotalBelowPaid':
        'Жами сумма тўланган суммадан ({paid}) кам бўлмаслиги керак',
    'ordersNoteLabel': 'Изоҳ',
    'ordersNotePlaceholder': 'Масалан: тўй учун, эрталабгача тайёр бўлсин',
    'ordersCreated': 'Заказ яратилди',
    'ordersUpdated': 'Заказ янгиланди',
    'ordersCancelOrder': 'Бекор қилиш',
    'ordersCancelTitle': 'Заказ бекор қилинсинми?',
    'ordersCancelDescription':
        'Заказ бекор қилинган ҳолатга ўтади ва уни қайта фаоллаштириб бўлмайди.',
    'ordersCancelledToast': 'Заказ бекор қилинди',
    'ordersDeleteDescription':
        'Заказ бутунлай ўчирилади. Бу амални ортга қайтариб бўлмайди.',
    'ordersDeletedToast': 'Заказ ўчирилди',
    'ordersNotFound': 'Заказ топилмади',
    'ordersSummaryPaid': 'Тўланган',
    'ordersNotActiveEdit': 'Фақат фаол заказни таҳрирлаш мумкин',
    'ordersCreate': 'Янги заказ',
    'ordersTotalLabel': 'Жами',
    'ordersLoadMore': 'Яна юклаш',
    'customersTitle': 'Мижозлар',
    'customersNewTitle': 'Янги мижоз',
    'customersEditTitle': 'Мижозни таҳрирлаш',
    'customersDetailTitle': 'Мижоз',
    'customersEmpty': 'Мижозлар йўқ',
    'customersEmptyDesc': 'Биринчи мижозингизни қўшинг',
    'customersCreated': 'Мижоз қўшилди',
    'customersUpdated': 'Мижоз янгиланди',
    'customersDeleted': 'Мижоз ўчирилди',
    'customersDeleteTitle': 'Мижоз ўчирилсинми?',
    'customersDeleteConfirm': 'Мижоз бутунлай ўчирилади. Давом этасизми?',
    'customersNoteLabel': 'Изоҳ',
    'customersNameLabel': 'Исми',
    'customersOrdersHistory': 'Заказлар тарихи',
    'customersSearchHint': 'Исм ёки телефон бўйича қидириш',
    'customersCreateOrder': 'Заказ яратиш',
    'customersNotFound': 'Мижоз топилмади',
    'permManageOrders': 'Заказлар',
    'permManageOrdersDesc': 'Мижозлар ва Заказлар бошқаруви',
    'noPermissionTitle': 'Рухсат йўқ',
    'featureNotEnabledTitle': 'Бўлим ёқилмаган',
    'featureNotEnabledDesc': 'Бу бўлим ҳисобингизда ҳозирча ёқилмаган.',
    'telegramLinkPromptTitle': 'Телеграмни уланг',
    'telegramLinkPromptDesc':
        'Муҳим хабарларни ўз вақтида олишингиз ва керак бўлганда сиз билан боғлана олишимиз учун Телеграм ҳисобингизни уланг.',
    'telegramLinkPromptAction': 'Улаш',
    'noPermissionDesc': 'Бу бўлимга рухсат берилмаган',
    'quantityLabel': 'Miqdor',

    'devicesTitle': 'Қурилмалар',
    'devicesMenuDesc': 'Актив сессиялар',
    'devicesEmptyTitle': 'Қурилмалар йўқ',
    'devicesEmptyDesc': 'Актив сессиялар бу ерда кўринади',
    'deviceCurrent': 'Жорий',
    'deviceLastActive': 'Охирги фаоллик',
    'deviceUnknown': 'Номаълум қурилма',
    'deviceRevoke': 'Чиқариш',
    'deviceRevokeTitle': 'Қурилмани чиқариш',
    'deviceRevokeConfirm': 'Бу қурилма сессияси тугатилади.',
    'deviceRevokeCurrentConfirm':
        'Бу жорий қурилма. Чиқарсангиз, тизимдан чиқасиз.',
    'deviceRevokedMsg': 'Қурилма чиқарилди',
    'deviceRevokeFailed': 'Чиқариб бўлмади',
    'copyAction': 'Нусха олиш',
    'copiedMsg': 'Нусха олинди',
    'hello': 'Салом',
    'defaultUser': 'Фойдаланувчи',
    'bakery': 'Бизнес',
    'bakeries': 'Бизнеслар',
    'selectBusiness': 'Бизнес танланг',
    'selectBusinessSubtitle': 'Бошқармоқчи бўлган бизнесингизни танланг',
    'noBusiness': 'Ҳали бизнес йўқ',
    'createFirstBusiness':
        'Биринчи бизнесингизни яратинг\nва бошқарувни бошланг',
    'addBusiness': 'Янги бизнес қўшиш',
    'shopSettingsTitle': 'Бизнес созламалари',
    'shopNameLabel': 'Бизнес номи',
    'shopNameHint': 'Масалан: Нон дўконим',
    'shopAddressLabel': 'Манзил',
    'shopAddressHint': 'Масалан: Тошкент, Чилонзор',
    'shopUpdateSuccess': 'Бизнес янгиланди',
    'shopDeleteButton': 'Бизнесни ўчириш',
    'shopDeleteTitle': 'Бизнесни ўчириш',
    'shopDeleteMessage':
        '«{name}» бизнесини ўчирмоқчимисиз? Бу амални қайтариб бўлмайди.',
    'shopDeleteSuccess': 'Бизнес ўчирилди',
    'manage': 'Бошқариш',
    'todayProfit': 'Бугунги фойда',
    'todayLoss': 'Бугунги зарар',
    'netRevenue': 'Тушум',
    'expense': 'Харажат',
    'baked': 'Ёпилган',
    'sack': 'Қоп',
    'sold': 'Сотилган',
    'returned': 'Қайтарилган',
    'pcs': 'та',
    'sacks': 'қоп',
    'noBreadToday': 'Бугун ҳали нон ёпилмади',
    'income': 'Даромад',
    'profit': 'Фойда',
    'productOut': 'Маҳсулот чиқди',
    'productReturned': 'Маҳсулот қайтди',
    'dashboardKpiOutput': 'Маҳсулот чиқими',
    'dashboardKpiBatch': 'Тўплам',
    'dashboardKpiSold': 'Сотилган',
    'dashboardKpiReturned': 'Қайтарилган',
    'dashboardCarouselEmptyTitle': 'Бугун маҳсулот ёпилмаган',
    'dashboardCarouselEmptySubtitle':
        'Янги партия яратганингиздан сўнг бу ерда жами чиқим кўринади',
    'productDetailProduced': 'Жами чиқарилди',
    'productDetailReturnedQty': 'Қайтарилган миқдор',
    'productDetailNetQty': 'Соф миқдор',
    'productDetailGross': 'Ялпи сумма',
    'productDetailReturnsAmount': 'Қайтарилган сумма',
    'productDetailNetAmount': 'Соф тушум',
    'productDetailBatchesTitle': 'ПАРТИЯЛАР',
    'productDetailReturnedSuffix': 'Қайтарилди:',
    'dashboardEmptyOutput': 'Чиқим қайд этилмаган',
    'dashboardSectionOutput': 'Бугунги чиқимлар',
    'dashboardTabOutput': 'Маҳсулот чиқим',
    'dashboardTabExpense': 'Ташқи харажат',
    'dashboardEmptyExpense': 'Харажат қайд этилмаган',
    'dashboardBatchUnitGeneric': 'партия',
    'currency': 'сўм',
    'home': 'Асосий',
    'cashRegister': 'Ташқи харажат',
    'cashbox': 'Касса',
    'forgotPassword': 'Паролни унутдингизми?',
    'forgotPasswordTitle': 'Паролни тиклаш',
    'changePhoneTitle': 'Телефон рақамни ўзгартириш',
    'changePhoneAction': 'Ўзгартириш',
    'changePhoneCurrent': 'Жорий рақам',
    'changePhoneNewTitle': 'Янги рақам',
    'changePhoneNewSubtitle': 'Янги рақамга тасдиқлаш коди юборилади.',
    'changePhoneCodeTitle': 'Рақамни тасдиқланг',
    'changePhoneSendCode': 'Код юбориш',
    'changePhoneConfirm': 'Тасдиқлаш ва сақлаш',
    'changePhoneNotice': 'Код тасдиқланмагунча эски рақамингиз ўзгармайди.',
    'changePhoneSuccess': 'Телефон рақам ўзгартирилди.',
    'updateAvailableTitle': 'Янгиланиш бор',
    'updateAvailableMessage':
        'Илованинг янги версияси чиқди. Ҳозир янгилайсизми?',
    'updateAvailableMessageVersion':
        'Илованинг янги версияси чиқди — {version}. Ҳозир янгилайсизми?',
    'updateNow': 'Янгилаш',
    'updateLater': 'Кейинроқ',
    'forgotPasswordPhoneTitle': 'Телефон рақамингиз',
    'forgotPasswordPhoneSubtitle':
        'Рўйхатдан ўтган рақамингизни киритинг — SMS орқали код юборамиз.',
    'forgotPasswordCodeTitle': 'Тасдиқлаш коди',
    'forgotPasswordNewTitle': 'Янги парол',
    'forgotPasswordNewSubtitle':
        'Камида 8 та белгидан иборат янги парол ўйлаб топинг.',
    'forgotPasswordSendCode': 'Код юбориш',
    'forgotPasswordSave': 'Сақлаш ва кириш',
    'newPasswordHint': 'Янги парол',
    'dashboardProductCost': 'Маҳсулот харажати',
    'yearly': 'Йиллик',
    'cashFilterClear': 'Фильтрни тозалаш',
    'cashEntryDetail': 'Ёзув',
    'cashEdit': 'Таҳрирлаш',
    'cashSaveChanges': 'Ўзгаришларни сақлаш',
    'cashFilterTitle': 'Даврни танланг',
    'cashFilterApply': 'Қўллаш',
    'cashCategoryRename': 'Номини ўзгартириш',
    'cashCategoryDeleteTitle': 'Категория ўчирилсинми?',
    'cashCategoryInUse': 'Бу категория ёзувларда ишлатилган',
    'cashCreateIncomeSubtitle':
        'Турини танланг, суммани киритинг — тез ва тушунарли.',
    'cashNetResult': 'Соф натижа',
    'cashProfit': 'Фойда',
    'cashLoss': 'Зарар',
    'cashIncome': 'Кирим',
    'cashExpense': 'Чиқим',
    'cashSettingsTitle': 'Касса созламалари',
    'cashSettingsSubtitle':
        'Асосий саҳифадаги амаллар кассага кўчирилсинми — ўзингиз танлайсиз.',
    'cashSettingTrackProduction': 'Маҳсулот чиқими кассага тушсин',
    'cashSettingTrackProductionDesc':
        'Кунлик тушум кирим, хом ашё қиймати чиқим бўлиб ёзилади',
    'cashSettingTrackReturns': 'Возврат кассага тушсин',
    'cashSettingTrackReturnsDesc':
        'Қайтарилган маҳсулот суммаси чиқим бўлиб ёзилади',
    'cashAutoEntryHint':
        'Бу ёзув асосий саҳифадан олинган — ўша ердан ўзгартиринг',
    'cashCreateIncomeTitle': 'Кирим қўшиш',
    'cashCreateExpenseTitle': 'Чиқим қўшиш',
    'cashDescriptionHint': 'Ихтиёрий изоҳ',
    'cashEmptyTitle': 'Бу даврда ҳаракат йўқ',
    'cashEmptyMessage':
        'Кирим ёки чиқим қўшинг — давр фойдаси шу ерда кўринади',
    'cashDeleteTitle': 'Ёзув ўчирилсинми?',
    'cashDeleteMessage': 'Бу амални қайтариб бўлмайди.',
    'cashNet': 'Соф натижа',
    'statistics': 'Статистика',
    'orders': 'Заказлар',
    'ordersComingSoon': 'Тез кунда',
    'ordersComingSoonDesc':
        'Заказлар бўлими устида иш олиб борилмоқда.\nЯқин кунларда тайёр бўлади!',
    'charts': 'Графиклар',
    'chartsScreenTitle': 'Батафсил графиклар',
    'chartRevenue': 'Даромад тақсимоти',
    'chartProduction': 'Ишлаб чиқариш',
    'chartExpenses': 'Ҳаражат тақсимоти',
    'chartProfitTrend': 'Фойда тенденцияси',
    'reportScreenTitle': 'Ҳисобот',
    'reportPickRange': 'Оралиқ',
    'reportPickSingleDate': 'Сана',
    'reportChipToday': 'Бугун',
    'reportChipYesterday': 'Кеча',
    'reportRangeLast7': '7 кун',
    'reportRangeLast30': '30 кун',
    'reportSectionSummary': 'Умумий кўрсаткичлар',
    'reportSectionReturnsByType': 'Возвратлар (тур бўйича)',
    'reportSectionProducts': 'Маҳсулот бўйича',
    'reportGrossRevenue': 'Тушум (возвратдан олдин)',
    'reportReturnsRecords': 'қайд',
    'reportProductionRecords': 'Чиқим ёзувлари',
    'reportEmptyReturns': 'Бу даврда возврат йўқ',
    'reportEmptyProducts': 'Маҳсулот бўйича маълумот йўқ',
    'reportProductProduced': 'Ишлаб чиқарилган',
    'reportExpandTypesCount': '{n} тур',
    'reportExpandProductsCount': '{n} маҳсулот',
    'profileTab': 'Профил',
    'navHistory': 'Тарих',
    'historyTitle': 'Тарих',
    'historyTabCreated': 'Яратилган',
    'historyTabReturns': 'Қайтарилган',
    'historyTabCash': 'Харажатлар',
    'historyTotalReturns': 'Умумий қайтарилган',
    'historyCreatedEmpty': 'Ҳали маҳсулот чиқими йўқ',
    'historyReturnsEmpty': 'Ҳали возврат ёзилмаган',
    'returnDetailTitle': 'Возврат батафсил',
    'noExpenseToday': 'Бугун харажат ёзилмаган',
    'addExpense': 'Харажат',
    'expenseCreateTitle': 'Харажат қўшиш',
    'expenseCreateSubtitle': 'Турини танланг, суммани киритинг.',
    'expenseCategorySearchHint': 'Категорияларни қидириш',
    'expenseAddCategory': 'Янги категория',
    'expenseAddCategoryTitle': 'Ўзингиз учун категория',
    'expenseAddCategoryNameHint': 'Масалан: реклама',
    'expenseAddCategorySave': 'Сақлаш',
    'expenseSelectCategory': 'Тур',
    'expenseAmountLabel': 'Сумма',
    'expenseDescriptionLabel': 'Изоҳ (ихтиёрий)',
    'expenseSubmit': 'Сақлаш',
    'expenseCategoriesEmpty': 'Топилмади',
    'expenseCategoriesLoadError': 'Юкланмади',
    'daily': 'Кунлик',
    'weekly': 'Ҳафталик',
    'periodAll': 'Барчаси',
    'monthly': 'Ойлик',
    'loss': 'Зарар',
    'noData': 'Маълумот йўқ',
    'production': 'Ишлаб чиқариш',
    'flourUsage': 'Ун сарфи',
    'bakedBread': 'Ёпилган нон',
    'ingredients': 'Ингредиентлар',
    'salesAndReturns': 'Сотув ва возврат',
    'totalProduced': 'Жами ишлаб чиқарилган',
    'returns': 'Возврат',
    'soldAuto': 'Сотилган (авто)',
    'returnAmount': 'Возврат суммаси',
    'netIncome': 'Соф даромад',
    'expenses': 'Харажатлар',
    'internalIngredients': 'Ички харажатлар',
    'external': 'Ташқи',
    'total': 'Жами',
    'settings': 'Созламалар',
    'breadTypes': 'Маҳсулот турлари',
    'breadTypesDesc':
        'Сотадиган маҳсулот ёки хизмат турлари — ҳар бири учун нарх',
    'products': 'Маҳсулотлар',
    'productsDesc': 'Ун, сув, туз, хамиртуруш, ёғ...',
    'recipes': 'Рецептлар',
    'recipesDesc': 'Нон учун таркибий қисмлар ва миқдорлар',
    'settingsCardTypesTitle': 'Маҳсулотларингиз турлари',
    'settingsCardIngredientsTitle': 'Хом ашёлар',
    'settingsCardRecipesTitle': 'Ҳисоблаш тизими',
    'settingsTypesDesc_default':
        'Сотадиган маҳсулот ва хизмат турларини қўшинг, нархларни бошқаринг.',
    'settingsTypesDesc_bakery':
        'Масалан: патир, самса, лаваш, тандир нон... Ҳар бир тур учун алоҳида нарх.',
    'settingsTypesDesc_grill':
        'Масалан: шашлик, товуқ шашлик, рулет... Ҳар бир позиция учун алоҳида нарх.',
    'settingsTypesDesc_restaurant':
        'Масалан: таомлар, гарнирлар, ичимликлар... Меню бўйича тартибланг.',
    'settingsIngredientsDesc_default':
        'Ингредиентлар ва хом ашёларни нархлари ва ўлчов билан киритинг.',
    'settingsIngredientsDesc_bakery':
        'Ун, сув, туз, хамиртуруш, ёғ — ҳар бирининг нархи ва ўлчови.',
    'settingsIngredientsDesc_grill':
        'Гўшт, зираворлар, ёғ — ҳар бирининг нархи ва ўлчови.',
    'settingsIngredientsDesc_restaurant':
        'Маҳсулот ва ингредиентлар — омбор ва таннарх билан боғланг.',
    'settingsRecipesDesc_default':
        'Рецептлар ва таннарх — ҳар бир маҳсулот учун маржа ва фойда ҳисоби.',
    'settingsRecipesDesc_bakery':
        'Ҳар бир маҳсулот учун ингредиентлар нисбати ва таннарх — фойда аниқ.',
    'settingsRecipesDesc_grill':
        'Ҳар бир таом учун грамм ва таннарх — нарх ва фойда ҳисоби.',
    'settingsRecipesDesc_restaurant':
        'Таом ва ичимликлар учун таннарх ва сотувлар — ҳисоботлар автоматик.',
    'setupJourneyTitle': 'Созлаш тартиби',
    'setupJourneyHint':
        'Аввал сотилаётган маҳсулот турини яратинг, кейин хом ашё ва нархларни киритинг, охирида рецепт орқали ҳисоблашни тизимлаштиринг — шунда таннарх ва фойда аниқ бўлади.',
    'setupJourneyStepLabel1': 'Маҳсулот',
    'setupJourneyStepLabel2': 'Хом ашё',
    'setupJourneyStepLabel3': 'Ҳисоблаш',
    'setupJourneyAllDone': 'Барча қадамлар бажарилди',
    'settingsCardCompleted': 'Бажарилди',
    'recipeScreenTitle': 'Рецептлар',
    'recipeEmptyTitle': 'Ҳали рецептлар йўқ',
    'recipeEmptySubtitle':
        'Маҳсулот турлари учун рецепт қўшинг — ишлаб чиқариш ҳисоби аниқ бўлади.',
    'recipeAddCta': 'Рецепт қўшиш',
    'backToDashboard': 'Асосий саҳифага қайтиш',
    'recipeDeletedSnackbar': 'Рецепт ўчирилди',
    'recipeErrorSnackbar': 'Хатолик юз берди',
    'recipeCreateTitle': 'Янги рецепт',
    'recipeStepProduct': 'Маҳсулот',
    'recipeStepBatch': 'Партия',
    'recipeStepIngredients': 'Таркиб',
    'ingredientUsageTitle': 'Хом ашё сарфи',
    'ingredientUsageSubtitle': 'Шу кунги чиқимларга кетган хом ашё',
    'ingredientUsageTotalCost': 'Жами хом ашё қиймати',
    'ingredientUsageProductions': '{n} та чиқим',
    'ingredientUsageEmpty': 'Бу кунда чиқим йўқ',
    'ingredientUsageHint': 'Қаторни босинг — қайси маҳсулотга қанча кетгани',
    'statsPeriodTotal': 'Давр жами',
    'statsChartHint': 'Устунни босинг — аниқ сумма',
    'outletsTitle': 'Дўконлар',
    'sectionsDrawerTitle': 'Бўлимлар',
    'outletsBlockSubtitle': 'Ким қанча олди, қанча тўлади',
    'outletsEmptyTitle': 'Дўконлар ҳали йўқ',
    'outletsEmptySubtitle':
        'Маҳсулот тарқатадиган дўконларингизни қўшинг — берилган маҳсулот, тўлов ва қолдиқ шу ерда юритилади.',
    'outletAdd': 'Дўкон қўшиш',
    'outletNew': 'Янги дўкон',
    'outletEdit': 'Дўконни таҳрирлаш',
    'outletNameLabel': 'Дўкон номи',
    'outletNameHint': 'Масалан: Чорсу дўкони',
    'outletAddressHint': 'Кўча, мўлжал',
    'outletUseLocation': 'Жойлашувни олиш',
    'outletLocationSaved': 'Жойлашув олинди',
    'outletPhones': 'Телефон рақамлар',
    'outletPhoneAdd': 'Рақам қўшиш',
    'outletNoteLabel': 'Изоҳ',
    'outletPhotoPick': 'Расм танлаш',
    'outletPhotoRemove': 'Расмни олиб ташлаш',
    'outletSaved': 'Дўкон сақланди',
    'outletDeleteTitle': 'Дўконни ўчириш',
    'outletDeleteBody':
        '«{name}» ўчирилсинми? Ҳисоб-китоб тарихи сақланиб қолади.',
    'outletDelivered': 'Берилди',
    'outletPaid': 'Тўланди',
    'outletReturned': 'Қайтди',
    'outletBalance': 'Қолдиқ',
    'outletBalanceOwes': 'Дўкон қарзи',
    'outletBalancePrepaid': 'Олдиндан тўланган',
    'outletBalanceSettled': 'Ҳисоб тенг',
    'outletActionDeliver': 'Бериш',
    'outletActionReturn': 'Қайтариш',
    'outletActionPay': 'Тўлов',
    'outletEntryDelivery': 'Маҳсулот берилди',
    'outletEntryReturn': 'Маҳсулот қайтди',
    'outletEntryPayment': 'Тўлов қабул қилинди',
    'outletEntryCashOnDelivery': 'Беришда нақд',
    'outletLedgerEmpty': 'Бу даврда ёзув йўқ',
    'outletFilterAll': 'Бутун давр',
    'outletDeliverTitle': 'Маҳсулот бериш',
    'outletReturnTitle': 'Маҳсулот қайтариш',
    'outletPayTitle': 'Тўлов қабул қилиш',
    'outletItemsHint':
        'Миқдорни киритинг — нарх маҳсулот нархидан олинади, керак бўлса ўзгартиринг',
    'outletPaidNowLabel': 'Ҳозир нақд тўланди',
    'outletPaidNowHint': '0 — насия',
    'outletTotalLabel': 'Жами',
    'outletAmountLabel': 'Сумма',
    'outletEntrySaved': 'Ёзилди',
    'outletEntryDeleteBody': 'Бу ёзув ўчирилсинми? Қолдиқ қайта ҳисобланади.',
    'outletValidationItems': 'Камида битта маҳсулот миқдорини киритинг',
    'outletValidationAmount': 'Суммани киритинг',
    'outletPaidExceeds': 'Нақд сумма жамидан ошмасин',
    'cashSettingTrackOutlets': 'Дўконлар ҳисоб-китоби',
    'cashSettingTrackOutletsDesc':
        'Насия берилган маҳсулот — кассадан чиқим, дўкон тўлови — кирим бўлиб ёзилади',
    'dashboardOutletCredit': 'Дўкон насияси',
    'outletEdgeHint': 'Бўлимлар',
    'recipeEditTitle': 'Ҳисоблашни таҳрирлаш',
    'recipeEditHint':
        'Хом ашё қўшинг ёки миқдорни ўзгартиринг — таннарх қайта ҳисобланади',
    'recipeUpdateSuccess': 'Ҳисоблаш янгиланди',
    'recipeEditPreviewTitle': 'Янги ҳисоб',
    'recipeStepMode': 'Ҳисоб тури',
    'recipeModeQuestion': 'Бу маҳсулот учун ҳисоб қандай?',
    'recipeModeSingleTitle': 'Бир дона',
    'recipeModeSingleSubtitle': '1 дона маҳсулот таркиби',
    'recipeModeSetTitle': 'Тўплам',
    'recipeModeSetSubtitle': 'Қоп, блок, қозон...',
    'recipeSetPickTitle': 'Қайси тўплам сиз учун маъқул?',
    'recipeCustomUnitAdd': 'Ўзим',
    'recipeCustomUnitTitle': 'Ўз партия бирлигингиз',
    'recipeCustomUnitSubtitle':
        'Стикер танланг ва ном беринг — фақат сизга кўринади',
    'recipeCustomUnitNameHint': 'Масалан: Лаганда, Тандир',
    'recipeCustomUnitSaved': 'Бирлик қўшилди',
    'recipeCustomUnitDeleteTitle': 'Бирликни ўчириш',
    'recipeCustomUnitDeleteBody': '«{name}» бирлиги ўчирилсинми?',
    'recipeIngredientTapHint': 'Хом ашёни босинг — рўйхатга қўшилади',
    'recipeValidationQuantityMissing': 'Ҳар бир хом ашё миқдорини киритинг',
    'recipeSingleIngredientTitle': 'Фақат 1 та хом ашё',
    'recipeSingleIngredientBody':
        'Одатда маҳсулот таркибида бир нечта хом ашё бўлади. Қолганларини ҳам қўшасизми?',
    'recipeSingleIngredientAddMore': 'Яна қўшиш',
    'recipeSingleIngredientSaveAnyway': 'Шундай сақлаш',
    'recipeSingleUnitMissing': 'Бир дона ҳисоби учун «Дона» бирлиги топилмади',
    'recipeSelectProductTitle': 'Қайси маҳсулот учун?',
    'recipeSelectProductSubtitle':
        'Битта тур танланг — ҳар бир тур учун бита рецепт бўлади.',
    'recipeAlreadyExists': 'Рецепт мавжуд',
    'recipeBatchCarouselTitle': 'Партия бирлиги',
    'recipeBatchCarouselSubtitle':
        'Ишлаб чиқаришда қандай ҳисоблайсиз: қоп, блок, тўплам...',
    'recipeOutputLabel': 'Маҳсулот сони',
    'recipeOutputHint': 'Масалан: 100',
    'recipeOutputSectionTitle': 'Маҳсулот сони',
    'recipeOutputSectionHelper': '1 партиядан нечта маҳсулот чиқади?',
    'recipeIngredientsSectionTitle': 'Бир партия учун хом ашё миқдори',
    'recipeOutputLabelDynamic': '1 {unit}дан қанча маҳсулот чиқади?',
    'recipeIngredientsSectionTitleDynamic': 'Бир {unit} учун хом ашё миқдори',
    'recipeIngredientsSectionSubtitleDynamic':
        'Бир {unit}га кетадиган ҳар бир хом ашё миқдорини киритинг.',
    'recipeIngredientsSectionSubtitle':
        'Танланган бирликдаги битта партияга кетадиган миқдорларни киритинг.',
    'recipeAddIngredient': 'Маҳсулот қўшиш',
    'recipeCreateNewIngredientDivider': 'ЁКИ',
    'recipeCreateNewIngredient': 'Янги хом ашё яратиш',
    'recipeCreateNewIngredientShort': 'Янги',
    'recipeCreateNewIngredientHint':
        'Рўйхатда йўқ бўлса, шу ернинг ўзидан қўшинг',
    'recipeValidationSelectProduct': 'Маҳсулот турини танланг',
    'recipeValidationBatch': 'Партия бирлигини танланг',
    'recipeValidationOutput': 'Чиқим сонини киритинг',
    'recipeValidationIngredients': 'Камида бита хом ашё қўшинг',
    'recipeValidationDuplicateIngredient':
        'Бир хил маҳсулот икки марта қўшилган',
    'recipeSaveSuccess': 'Рецепт сақланди',
    'recipeRecipeBatchLine': '1 {unit} → {qty} та',
    'recipeBack': 'Орқага',
    'recipeIngredientSelectHint': 'Хом ашё',
    'recipeCardStatTitleOutput': 'Чиқим',
    'recipeCardStatTitleBatchCost': 'Партия таннархи',
    'recipeCardStatTitleUnitCost': '1 та таннархи',
    'recipeCardSectionIngredients': 'Таркиб',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Рецептни ўчириш?',
    'recipeDeleteConfirmBody':
        '«{name}» рецепти ўчирилади. Бу амални қайтариб бўлмайди.',
    'recipeCardTooltipOutput': 'Битта партиядан чиқадиган маҳсулот сони.',
    'recipeCardTooltipBatchCost': 'Битта партия учун хом ашё таннархи (жами).',
    'recipeCardTooltipUnitCost':
        'Битта маҳсулот бирлиги таннархи (жами ÷ чиқим).',
    'productionDetailTitle': 'Партия батафсил',
    'productionDetailSummary': 'Бугун ёпилган партия',
    'productionDetailBatch': 'Партия сони',
    'productionDetailOutput': 'Чиқим',
    'productionDetailFlour': 'Сарфланган ун',
    'productionDetailIngredientCost': 'Хом ашё таннархи',
    'productionDetailSalesEstimate': 'Тахминий тушум',
    'productionDetailBreakdown': 'Ингредиентлар бўйича',
    'productionDetailOneRecipeBatch': '1 партия (рецепт)',
    'productionDetailQtyTotal': 'Жами миқдор',
    'productionDetailGrams': '{g} г',
    'productionDetailPricePerUnit': '1 бирлик нархи',
    'productionDetailNoIngredients':
        'Рецепт ингредиентлари мавжуд эмас ёки юкланмади.',
    'productionDetailReturnToday': 'Бугунги возврат (шу тур бўйича)',
    'productionDetailEdit': 'Таҳрирлаш',
    'productionDetailEditSheetTitle': 'Партия ва возвратлар',
    'productionDetailEditBatchLabel': 'Бугунги партия сони',
    'productionDetailEditReturnsTitle': 'Шу тур бўйича возвратлар (бугун)',
    'productionDetailEditNoReturns': 'Бугун бу тур учун возврат ёзилмаган',
    'productionDetailEditSaveBatch': 'Партияни сақлаш',
    'productionDetailBatchUpdated': 'Партия янгиланди',
    'productionDetailReturnDeleted': 'Возврат ўчирилди',
    'productionDetailDeleteReturnTitle': 'Возвратни ўчириш?',
    'productionDetailDeleteReturnBody':
        'Бу ёзув ўчирилади. Асосий саҳифа ва суммалар янгиланади.',
    'productionDetailDeleteProductionTitle': 'Чиқимни ўчириш?',
    'productionDetailDeleteProductionBody':
        'Бу чиқим ёзуви ўчирилади. Шу тур ва санада бошқа партия қолмаса, шу кунга ёзилган барча возвратлар ҳам ўчирилади.',
    'productionDetailProductionDeleted': 'Чиқим ўчирилди',
    'productionOutTitle': 'Маҳсулот чиқими',
    'productionOutStep1': 'Маҳсулот',
    'productionOutStep2': 'Тўплам',
    'productionOutStep3': 'Якун',
    'productionOutStep1Title': 'Қайси маҳсулот?',
    'productionOutStep1Subtitle':
        'Ҳисоблашда боғланган маҳсулот турини танланг.',
    'productionOutCategoryLabel': 'Маҳсулот тури',
    'productionOutCategoryHint': 'Танланг',
    'productionOutNoRecipeWarning':
        'Бу тур учун рецепт йўқ. Аввал «Ҳисоблаш» бўлимида рецепт яратинг.',
    'productionOutStep2Title': 'Партия миқдори',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Каср сонлар мумкин (масалан: 1.5).',
    'productionOutBatchFieldLabel': '{unit} миқдори',
    'productionOutSummaryTitle': 'Ҳисоб-китоб',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Харажат',
    'productionOutIngredientsPreview': 'Сарфланадиган хом ашё',
    'productionOutCta': 'Чиқимни қайд этиш',
    'productionOutSuccess': '{qty} {unit} чиқим қайд этилди',
    'productionOutValidationSelectProduct': 'Маҳсулот турини танланг',
    'productionOutValidationNoRecipe': 'Бу тур учун рецепт топилмади',
    'productionOutValidationBatch': 'Партия миқдори 0 дан катта бўлсин',
    'productionOutStep3Title': 'Текшириш ва сақлаш',
    'productionOutStep3Subtitle': 'Маълумотлар тўғри бўлса, сақланг.',
    'productionOutNext': 'Кейинги',
    'productionOutSearchHint': 'Маҳсулот қидириш',
    'productionOutSearchEmpty': 'Ҳеч нарса топилмади',
    'returnCreateTitle': 'Маҳсулот қайтди',
    'returnCreateSubtitle':
        'Қайтарилган тур ва миқдорни киритинг. Тур танланганда сотув нархи автоматик чиқади.',
    'returnProfitInfoTitle': 'Фойда ва ҳисоб',
    'returnProfitInfoBody':
        'Возврат қайд этилганда кунлик сотув, тушум ва фойда кўрсаткичлари (бош саҳифа ва ҳисоботлар) шунга мос равишда янгиланади — бу реал молиявий ҳолатни акс эттиради.',
    'returnProfitInfoShort':
        'Маҳсулот қайтиши (возврат)ни киритиш фойдани тўғри ҳисоблаш учун муҳим.',
    'returnProductionLabel': 'Партия (чиқим)',
    'returnNoProductionForCategory':
        'Бу тур учун бугун чиқим ёзилмаган. Аввал чиқим киритинг.',
    'returnSearchHint': 'Маҳсулот қидириш',
    'returnSearchEmpty': 'Ҳеч нарса топилмади',
    'returnCategoryLabel': 'Маҳсулот тури',
    'returnQuantityTitle': 'Қайтарилган миқдор',
    'returnQuantitySubtitle': 'Бутун сон (дона) киритинг.',
    'returnPriceLabel': 'Бир дона нархи',
    'returnReasonLabel': 'Сабаб (ихтиёрий)',
    'returnReasonHint': 'Масалан: мижоз, сифат',
    'returnCta': 'Возвратни қайд этиш',
    'returnValidationSelectProduct': 'Маҳсулот турини танланг',
    'returnValidationQty': 'Миқдор 0 дан катта бўлсин',
    'returnValidationPrice': 'Нархни тўғри киритинг',
    'returnSuccess': 'Возврат қайд этилди',
    'returnPieceSuffix': 'та',
    'returnTotalLabel': 'Қайтган сумма',
    'returnAddReason': 'Сабаб қўшиш',
    'entryChange': 'Ўзгартириш',
    'productCategoriesTitle': 'Маҳсулот турлари',
    'productCategoriesEmptyTitle': 'Ҳали маҳсулот турлари йўқ',
    'productCategoriesEmptySubtitle':
        'Бизнесингизда сотиладиган маҳсулот ёки хизмат турларини қўшинг',
    'addProductCategoryModalTitle': 'Янги тур',
    'addProductCategoryModalSubtitle': 'Ном ва сотув нархини киритинг',
    'productCategoriesNameLabel': 'Маҳсулот номи',
    'productCategoriesNameHint': 'Масалан: лаваш, самса, сет-меню',
    'sellingPriceLabel': 'Сотув нархи',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Валюта',
    'productCategoriesAddCta': 'Тур қўшиш',
    'snackbarFillAllFields': 'Илтимос, барча майдонларни тўлдиринг',
    'snackbarErrorGeneric': 'Хатолик юз берди',
    'apiClientTimeout': 'Уланиш вақти тугади',
    'apiClientNoConnection': 'Интернет алоқаси йўқ',
    'apiClientUnexpected': 'Кутилмаган хатолик',
    'apiInvalidResponseFormat': 'Кутилмаган жавоб формати',
    'actionAdd': 'Қўшиш',
    'actionSave': 'Сақлаш',
    'editProductCategoryModalTitle': 'Турни таҳрирлаш',
    'editIngredientModalTitle': 'Хом ашёни таҳрирлаш',
    'snackbarCategoryAdded': '{name} қўшилди',
    'snackbarCategoryDeleted': '{name} ўчирилди',
    'snackbarCategoryUpdated': '{name} янгиланди',
    'ingredientsEmptyTitle': 'Ҳали хом ашё йўқ',
    'ingredientsEmptySubtitle':
        'Рецепт ва таннарх учун ном, ўлчов бирлиги ва 1 бирлик нархини киритинг.',
    'addIngredientModalTitle': 'Янги хом ашё',
    'addIngredientModalSubtitle':
        'Ном, бирлик ва нарх. Валютани нарх ёнидаги тугма орқали танланг.',
    'ingredientNameLabel': 'Номи',
    'ingredientNameHint': 'Масалан: ун, сув, туз',
    'ingredientUnitFieldLabel': 'Ўлчов бирлиги',
    'ingredientPricePerUnitLabel': '1 бирлик нархи',
    'ingredientPricePerUnitLabelDynamic': '1 {unit} нархини киритинг',
    'productSellingPriceLabelDynamic': '1 {unit} сотув нархи',
    'ingredientUnit_kg': 'Килограмм (kg)',
    'ingredientUnit_gram': 'Грамм (g)',
    'ingredientUnit_litr': 'Литр (l)',
    'ingredientUnit_dona': 'Дона',
    'ingredientsAddCta': 'Хом ашё қўшиш',
    'ingredientAddHeroTitle': 'Янги хом ашё',
    'ingredientPriceHintBanner':
        'Нархни танланган бирлик бўйича тўлиқ киритинг (масалан, 1 кг, 1 Л ёки 1 дона). Рецептда г ёки мл ишлатсангиз ҳам, бу ерда умумий нархни сақлайсиз.',
    'ingredientUnitChipsLabel': 'Ўлчов бирлиги',
    'snackbarIngredientAdded': '{name} қўшилди',
    'snackbarIngredientDeleted': '{name} ўчирилди',
    'snackbarIngredientUpdated': '{name} янгиланди',
    'ingredientPriceInfoTitle': 'Нарх ҳақида',
    'ingredientPriceInfoBody':
        'Хом ашё нархини умумий қилиб киритинг (1 кг, 1 дона ёки 1 л нархи). Кейин тизим ўзи грамм ёки мл бўйича ҳисоблаб беради.',
    'gotIt': 'Тушунарли',
    'general': 'Умумий',
    'manageAndSwitch': 'Бошқариш ва алмаштириш',
    'staff': 'Ходимлар',
    'staffManagement': 'Ходимлар бошқаруви',
    'darkMode': 'Тунги режим',
    'enabled': 'Ёқилган',
    'disabled': 'Ўчирилган',
    'language': 'Тил',
    'verifiedAccount': 'Тасдиқланган ҳисоб',
    'verifiedAccountDesc':
        'Ҳисобингиз тасдиқланган. TAQSEEM\'нинг барча имкониятлари сиз учун очиқ.',
    'aboutApp': 'Илова ҳақида',
    'aboutAppDescription':
        'ТАҚСЕЕМ — кичик ва ўрта ишлаб чиқарувчи бизнеслар учун таннарх, фойда ва харажатларни аниқ ҳисоблаш иловаси.',
    'developer': 'Ишлаб чиқарувчи',
    'website': 'Веб-сайт',
    'support': 'Қўллаб-қувватлаш',
    'assetImagesPreview': 'Расмлар (кўриниш)',
    'version': 'Версия',
    'logout': 'Тизимдан чиқиш',
    'unknown': 'Номаълум',
    'profileInfo': 'Профил маълумотлари',
    'profileInfoDesc': 'Телефон, эмайл ва Телеграм созламалари',
    'phoneNumber': 'Телефон рақам',
    'email': 'Эмайл',
    'telegram': 'Телеграм',
    'linked': 'Уланган',
    'notLinked': 'Уланмаган',
    'link': 'Улаш',
    'changePhoto': 'Расм ўзгартириш',
    'aboutTagline': 'Бизнесингизни бир қарашда бошқаринг',
    'aboutWhyTitle': 'Нима учун ТАҚСЕЕМ?',
    'aboutWhyBody':
        'ТАҚСЕЕМ — кичик ва ўрта ишлаб чиқарувчи бизнеслар учун яратилган замонавий бошқарув тизими. Кунлик ишлаб чиқариш, чиқимлар, қайтарилган товарлар ва соф фойдани бир жойда, реал вақтда кўринг.',
    'aboutFeaturesTitle': 'Асосий имкониятлар',
    'featProductionTitle': 'Ишлаб чиқариш ҳисоби',
    'featProductionDesc': 'Кунлик ишлаб чиқарилган миқдор ва таннарх назорати.',
    'featExpensesTitle': 'Чиқимлар бошқаруви',
    'featExpensesDesc': 'Категориялар бўйича барча харажатларни кузатинг.',
    'featReturnsTitle': 'Қайтарилганлар',
    'featReturnsDesc': 'Қайтган товарлар ва йўқотишларни аниқ ҳисобга олинг.',
    'featReportsTitle': 'Статистика ва ҳисоботлар',
    'featReportsDesc': 'Кунлик, ҳафталик ва ойлик графиклар ва аналитика.',
    'featMultiShopTitle': 'Кўп нонхона',
    'featMultiShopDesc':
        'Бир нечта шохобча ва филиалларни битта аккаундан бошқаринг.',
    'featRecipesTitle': 'Рецептлар',
    'featRecipesDesc':
        'Рецепт ва ингредиентлар таннархини автоматик ҳисобланг.',
    'featMultiLangTitle': 'Кўп тилли',
    'featMultiLangDesc':
        'Илова 7 та тилда: ўзбек, рус, қозоқ, қирғиз ва бошқалар.',
    'featDarkModeTitle': 'Dark / Light режими',
    'featDarkModeDesc': 'Кўзингизга ёқимли тунги ва кундузги режимлар.',
    'aboutContactTitle': 'Биз билан боғланинг',
    'aboutTelegramChannel': 'Telegram канал',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Ёрдам',
    'aboutWebsite': 'Веб-сайт',
    'personalInfo': 'Шахсий маълумотлар',
    'pressBackAgainToExit': 'Чиқиш учун яна бир марта босинг',
    'editAction': 'Таҳрирлаш',
    'editExpense': 'Харажатни таҳрирлаш',
    'deleteExpense': 'Харажатни ўчириш',
    'deleteExpenseConfirm': 'Бу харажатни ўчиришни тасдиқлайсизми?',
    'expenseDeleted': 'Харажат ўчирилди',
    'expenseUpdated': 'Харажат янгиланди',
    'expenseDeleteFailed': 'Ўчиришда хатолик',
    'expenseUpdateFailed': 'Янгилашда хатолик',
    'undo': 'Қайтариш',
    'loginMethods': 'Кириш усуллари',
    'editName': 'Исмни ўзгартириш',
    'editEmail': 'Эмаилни ўзгартириш',
    'profileUpdated': 'Маълумотлар янгиланди',
    'invalidEmail': 'Эмаил нотўғри',
    'nameRequired': 'Исм киритилиши керак',
    'readOnly': 'Ўзгартириб бўлмайди',
    'takePhoto': 'Камера орқали олиш',
    'chooseFromGallery': 'Галереядан танлаш',
    'removePhoto': 'Расмни олиб ташлаш',
    'removePhotoConfirm': 'Профил расмини олиб ташлайсизми?',
    'remove': 'Олиб ташлаш',
    'uploadingPhoto': 'Юкланмоқда...',
    'photoUpdated': 'Расм янгиланди',
    'photoRemoved': 'Расм олиб ташланди',
    'photoUploadFailed': 'Расмни юклаб бўлмади',
    'businessOwner': 'Бизнес эгаси',
    'seller': 'Сотувчи',
    'deleteAccount': 'Ҳисобни ўчириш',
    'deleteAccountDesc': 'Аккаунтингизни бутунлай ўчириш',
    'deleteAccountConfirm': 'Албатта ўчириш',
    'deleteAccountTitle': 'Ҳисобингизни ўчирмоқчимисиз?',
    'deleteAccountWarning':
        'Ҳисобингиз ўчирилса, барча дўконларингиз, ҳисоботларингиз, рецептларингиз ва маълумотларингиз бутунлай ўчади. Бу амални қайтариб бўлмайди.',
    'deleteAccountContinue': 'Давом этиш',
    'deleteAccountFinalTitle': 'Якуний тасдиқлаш',
    'deleteAccountFinalWarning':
        'Бу охирги имконият. Тугмани боссангиз ҳисобингиз ва барча маълумотларингиз дарҳол ўчирилади.',
    'deleteAccountProcessing': 'Ҳисоб ўчирилмоқда...',
    'deleteAccountSuccess': 'Ҳисобингиз муваффақиятли ўчирилди.',
    'deleteAccountFailed': 'Ҳисобни ўчиришда хатолик юз берди.',
    'signInWithApple': 'Apple билан кириш',
    'appleSignInFailed': 'Apple орқали киришда хатолик юз берди.',
    'signInWithGoogle': 'Google билан кириш',
    'googleSignInFailed': 'Google орқали киришда хатолик юз берди.',
    'cancel': 'Бекор қилиш',
    'delete': 'Ўчириш',
    'privacyPolicy': 'Махфийлик сиёсати',
    'privacyPolicyDesc': "Шахсий маълумотлар ҳимояси",
    'termsOfService': 'Фойдаланиш шартлари',
    'termsOfServiceDesc': "Хизмат кўрсатиш қоидалари",
    'contactSection': 'Алоқа',
    'socialChannels': 'Бизнинг ижтимоий тармоқлар',
    'socialChannelsDesc': 'Янгиликлар ва эълонлар',
    'supportContact': 'Техник ёрдам',
    'supportContactDesc': 'Телеграм орқали биз билан боғланинг',
    'account': 'Ҳисоб',
    'logoutDesc': 'Ҳисобингиздан чиқиш',
    'logoutConfirm': 'Тизимдан чиқмоқчимисиз?',
    'madeInUzbekistan': "Ўзбекистонда ишлаб чиқилган",
    'goBack': 'Ортга қайтиш',
    'onboardingTitle1': 'Ҳар қандай бизнес учун',
    'onboardingDesc1':
        'Нонвойхона, шашликхона, сомсахона, ширинликлар, фастфуд — барчасини бир жойдан бошқаринг',
    'onboardingTitle2': 'Тан нарх ва фойда ҳисоби',
    'onboardingDesc2':
        'Ҳар бир маҳсулотнинг тан нархини аниқ ҳисоблаб, реал фойдангизни билиб олинг',
    'onboardingTitle3': 'Бизнесингиз назоратда',
    'onboardingDesc3':
        'Сотув, харажат ва ишлаб чиқаришни реал вақтда кузатиб боринг',
    'skip': 'Ўтказиб юбориш',
    'next': 'Кейинги',
    'getStarted': 'Бошлаш',
    'welcomeBack': 'Хуш келибсиз!',
    'loginSubtitle': 'Давом этиш учун тизимга киринг',
    'password': 'Парол',
    'enterPhone': 'Телефон киритинг',
    'enterPassword': 'Парол киритинг',
    'loginButton': 'Кириш',
    'noAccount': 'Аккаунт йўқми?',
    'registerLink': 'Рўйхатдан ўтинг',
    'tryAgain': 'Қайта уриниш',
    'noInternet': 'Интернет уланишда хатолик',
    'appTagline': 'Кичик бизнес учун ақлли тизим',
    'firstTimeHint': 'Биринчи марта киряпсизми? Аввал ',
    'createNewAccount': 'янги ҳисоб яратинг',
    'registerTitle': 'Рўйхатдан ўтиш',
    'registerSubtitle': 'Барча маълумотларни киритинг',
    'fullNameHint': 'Исм ва фамилия',
    'enterName': 'Исм киритинг',
    'confirmPasswordHint': 'Паролни тасдиқланг',
    'passwordsNotMatch': 'Паролlar мос эмас',
    'otpTitle': 'Кодни киритинг',
    'otpSentTo': '4 хонали тасдиқлаш коди\n{phone}\nрақамига юборилди.',
    'resendCode': 'Кодни қайта юбориш',
    'resendIn': 'Қайта юбориш: {time}',
    'codeNotReceived': 'Код келмаяптими?',
    'smsHelpTitle': 'SMS код келмаяптими?',
    'smsHelpCauses': 'Қуйидаги сабаблар кўпчиликда учрайди:',
    'smsSpamTitle': 'Spam папкаси',
    'smsSpamBody':
        'SMS бўлимида "Spam" ёки "Кераксиз" папкасини текширинг. Биздан юборилган SMS 4546 рақамдан келади.',
    'smsBalanceTitle': 'Uzmobile баланси',
    'smsBalanceBody':
        'Uzmobile операторида баланс бўлмаса SIM карта SMS қабул қилмаслиги мумкин.',
    'understood': 'Тушундим',
    'policyLoginPrefix': 'Кириш орқали ',
    'policyRegisterPrefix': 'Рўйхатдан ўтиш орқали ',
    'policyAnd': ' ва ',
    'policySuffix': ' сиёсатини қабул қиласиз',
    'policyTerms': 'Шартлар',
    'policyPrivacy': 'Махфийлик',
    'stepForm': 'Маълумотлар',
    'stepVerify': 'Тасдиқлаш',
    'stepEnterApp': 'Дастурга\nкиринг',
    'phoneExistsTitle': 'Рақам рўйхатдан ўтган',
    'phoneExistsBody':
        '{phone} рақами аллақачон рўйхатдан ўтган.\n\nУшбу рақам билан тизимга киринг.',
    'cancelShort': 'Бекор',
    'socialComingSoon': '{name} орқали кириш тез орада улашилади',
    'telegramConnecting': 'Уланмоқда...',
    'telegramConnectingHint': 'Телеграм очилмоқда',
    'telegramWaitingTitle': 'Телеграм кутилмоқда',
    'telegramWaitingHint':
        'Телеграмда телефон рақамингизни юборинг ва иловага қайтиш тугмасини босинг',
    'telegramOpenAgain': 'Телеграмни қайта очиш',
    'telegramRetry': 'Қайтадан уриниш',
    'telegramBackToLogin': 'Киришга қайтиш',
    'telegramSessionExpired': 'Вақт тугади. Қайтадан уриниб кўринг.',
    'tgConnectTitle': 'Телеграмни улаш',
    'tgConnectSubtitle':
        'Билдиришномаларни Телеграм орқали олиш учун ҳисобингизни уланг',
    'tgConnectStep1': 'Телеграм очилади ва ботимиз топилади',
    'tgConnectStep2': 'Телеграмда «Start» тугмасини босинг',
    'tgConnectStep3': 'Ҳисобингиз автоматик боғланади',
    'tgConnectOpen': 'Телеграмни очиш',
    'tgConnectWaitingTitle': 'Телеграмда тасдиқланг',
    'tgConnectWaitingHint':
        'Телеграмда «Start» тугмасини босинг. Боғлангач автоматик қайтасиз.',
    'tgConnectSuccessTitle': 'Телеграм уланди!',
    'tgConnectSuccessHint':
        'Энди муҳим билдиришномаларни Телеграм орқали оласиз.',
    'tgConnectErrorTitle': 'Улаб бўлмади',
    'tgConnectErrorHint':
        'Бу Телеграм ҳисоби бошқа фойдаланувчига боғланган бўлиши мумкин. Қайтадан уриниб кўринг.',
    'loginInfoPrefix': 'Аввал ҳисоб яратмаган бўлсангиз ',
    'loginInfoAction': 'Ҳисоб Яратиш',
    'loginInfoSuffix': ' ни босинг',
    'tapMapToSelect': 'Жойлашувни танлаш учун харитага босинг',
    'locationPermDenied': 'Жойлашувга рухсат берилмаган. Созламаларга ўтинг.',
    'locationError': 'Жойлашувни аниқлашда хатолик юз берди',
    'tutorialStep1Title': "Mahsulot qo'shing",
    'tutorialStep1Desc': 'Tayyorlanadigan mahsulot turini kiriting',
    'tutorialStep2Title': "Xom ashyo qo'shing",
    'tutorialStep2Desc': 'Retsept uchun ingredientlarni kiriting',
    'tutorialStep3Title': 'Hisoblash yarating',
    'tutorialStep3Desc': "1 ta mahsulot uchun miqdorini kiriting",
    'tutorialGoAction': "O'tish",
    'tutorialSkip': "O'tkazib yuborish",
    'tutorialStep4Title': 'Chiqimni qayd eting',
    'tutorialStep4Desc': 'Bugun qancha mahsulot chiqqanini kiriting',
    'tutorialGoSetup': "Sozlamalar tugmasini bosing",
    'tutorialGoSetupSub': "Mahsulot, xom ashyo va hisoblashni sozlang",
    'tutorialTapAdd': "Qo'shish tugmasini bosing",
    'tutorialProductIncomeTitle': "Mahsulot kirimi",
    'tutorialProductIncomeDesc':
        "Bugungi mahsulot chiqimini shu tugma orqali qayd eting",
    'tutorialOpenCardTitle': "Bo'limga o'ting",
    'tutorialOpenCardDesc': "Bu kartani bosib, tegishli sozlamaga kiring",
    'tutorialSettingsHintTitle': "Бошлаш учун созланг",
    'tutorialSettingsHintMessage':
        "Маҳсулот ва хом ашёларни киритинг — илова таннарх ва фойдани ўзи ҳисоблаб беради.",
    'createBusiness': 'Бизнес яратиш',
    'businessTypeStep': 'Категория',
    'businessDetailsStep': 'Маълумотлар',
    'businessLocationStep': 'Локация',
    'selectBusinessType': 'Бизнес турини танланг',
    'selectBusinessTypeDesc': 'Ўзингизга мос категорияни танланг',
    'businessDetailsTitle': 'Бизнес ҳақида',
    'businessDetailsDesc': 'Бизнесингизнинг асосий маълумотларини киритинг',
    'businessName': 'Бизнес номи',
    'businessDescHint': 'Қисқача тавсиф (ихтиёрий)',
    'description': 'Тавсиф',
    'address': 'Манзил',
    'businessLocationTitle': 'Локация',
    'businessLocationDesc':
        'GPS орқали жойлашувни сақланг ёки мanzilni қўлда киритинг',
    'useGpsLocation': 'GPS орқали жойлашув',
    'fetchingLocation': 'Жойлашув аниқланмоқда...',
    'locationSaved': 'Жойлашув сақланди',
    'orManualAddress': 'ёки қўлда киритинг',
    'addressHint': 'Масалан: Тошкент ш., Амир Темур кўчаси, 1',
    'locationOptionalNote': 'Локация ихтиёрий. Кейинчалик ҳам қўшиш мумкин.',
    'businessCreated': 'Бизнес яратилди! 🎉',
    'businessCreatedDesc': '{name} муваффақиятли яратилди.',
    'startWorking': 'Ишни бошлаш',
    'fieldRequired': 'Бу майдон мажбурий',
    'continueWizard': 'Давом этиш',
    'customBusinessTypeInfo':
        'Бизнесингиз турини ёзинг — биз уни ҳисобга оламиз',
    'customBusinessTypeHint': 'Масалан: Пишириқлар, Лимон лимонади...',
    'businessNameHint': 'Масалан: Марказий Новвойхона',
    'businessNameRequired': 'Бизнес номини киритинг',
    'businessNameMinLength': 'Камида 2 та ҳарф',
    'selectCurrency': 'Валюта',
    'selectCurrencyDesc': 'Ҳисобот ва нархларда ишлатиладиган валютани танланг',
    'gpsAutoDetectSubtitle': 'Ҳозирги жойлашувингизни автоматик аниқлаш',
    'orDivider': 'ёки',
    'manualAddressLabel': 'Манзилни қўлда киритинг',
    'createBusinessSubmit': 'Бизнесни яратиш',
    // ── Employees ──
    'employeesTitle': 'Ходимлар',
    'employeesMenuDesc': 'Ходимлар ва уларнинг рухсатлари',
    'addEmployee': 'Ходим қўшиш',
    'employeeNameLabel': 'Ходим исми',
    'employeePhoneLabel': 'Телефон рақам',
    'employeePasswordLabel': 'Парол',
    'employeesEmptyTitle': 'Ҳали ходим йўқ',
    'employeesEmptyDesc': 'Биринчи ходимингизни қўшинг ва рухсатларини созланг',
    'employeeSeatActive': 'Фаол',
    'employeeSeatPastDue': 'Тўлов керак',
    'employeeSeatRenews': 'Янгиланади: {date}',
    'employeeFreeSlotsLeft': 'Бепул ўрин: {n} та қолди',
    'employeeNoFreeSlots': 'Бепул ўринлар тугади',
    'employeeFridayDiscount': 'Жума чегирмаси −{percent}%',
    'employeeConfirmTitle': 'Кодни тасдиқланг',
    'employeeConfirmSentTo': '{phone} рақамига 4 хонали код юборилди',
    'employeeCodeLabel': 'Тасдиқлаш коди',
    'employeeConfirmBtn': 'Тасдиқлаш',
    'employeeCreatedMsg': 'Ходим муваффақиятли қўшилди',
    'employeeRemoveTitle': 'Ходимни чиқариш',
    'employeeRemoveConfirm': 'Бу ходим бизнесга кира олмайди. Давом этамизми?',
    'employeeRemovedMsg': 'Ходим чиқарилди',
    'employeePermsTitle': 'Рухсатлар',
    'employeePermsDesc': 'Ходим қайси бўлимларни бошқара олишини танланг',
    'employeePermsSaved': 'Рухсатлар сақланди',
    'employeeSaveBtn': 'Сақлаш',
    'employeeContinueBtn': 'Давом этиш',
    'permViewReports': 'Ҳисоботлар',
    'permManageProducts': 'Маҳсулотлар',
    'permManageRecipes': 'Ретсептлар',
    'permManageProduction': 'Ишлаб чиқариш',
    'permManageExpenses': 'Харажатлар',
    'permManageSales': 'Сотув / Қайтариш',
    'languageSelectTitle': 'Тилни танланг',
    'languageSelectSubtitle':
        '7 та til — o\'zbek (lotin va kirill), ingliz, rus, qozoq, qirg\'iz va turk',
    'onboardingContinue': 'Давом этиш',
    'authErrorGoogleNoToken':
        'Google orqali kirish amalga oshmadi. Qayta urinib ko\'ring.',
    'authErrorAppleNoToken':
        'Apple orqali kirish amalga oshmadi. Qayta urinib ko\'ring.',
    'authErrorGoogleUnsupported':
        'Bu qurilmada Google orqali kirish qo\'llab-quvvatlanmaydi.',
  };

  static const _ru = {
    'inventorySave': 'Сохранить',
    'inventoryAuto': 'Авто',
    'ratingYourPlace': 'Ваше место',
    'ratingLeaderNow': 'Вы лидер! Удержите своё место',
    'ratingToNext': 'До {place}-го места осталось {n} баллов',
    'ratingWouldBe': 'После подтверждения вы были бы на {place}-м месте',
    'ratingNotListedShort':
        'В рейтинге видны только подтверждённые бизнесы. Ваши баллы копятся.',
    'ratingLeaders': 'Лидеры',
    'ratingBusinessesCount': '{n} бизнесов',
    'ratingPlaceLabel': 'Место',
    'ratingPointsLabel': 'Баллы',
    'ratingPreviewTitle': 'Так вас видят в рейтинге',
    'ratingExtraInfo': 'Дополнительная информация',
    'ratingPhoneMissingTitle': 'Номер телефона не привязан',
    'ratingPhoneMissingBody':
        'Вы зарегистрировались через email, а не по номеру телефона. Чтобы номер был виден в рейтинге, привяжите его в профиле.',
    'ratingPhoneLink': 'Привязать номер',
    'linkPhoneAction': 'Привязать',
    'linkPhoneTitle': 'Привязка номера',
    'linkPhoneNewTitle': 'Ваш номер телефона',
    'linkPhoneSubtitle':
        'На номер придёт код подтверждения. Потом вы сможете входить и по нему.',
    'linkPhoneSuccess': 'Номер телефона привязан.',
    'imagePick': 'Выбрать фото',
    'imageChange': 'Заменить фото',
    'imageRemove': 'Удалить фото',
    'ratingTitle': 'Рейтинг',
    'ratingPoints': 'балл',
    'ratingMyRank': '{rank}-е место из {total}',
    'ratingPlace': '{rank}-е место',
    'ratingHistory': 'История баллов',
    'ratingRules': 'Условия рейтинга',
    'ratingSettings': 'Настройки рейтинга',
    'ratingEmpty': 'В рейтинге пока нет бизнесов',
    'ratingYou': 'вы',
    'ratingReasonProduction': 'За день выпуска продукции',
    'ratingReasonSetup': 'За полную настройку',
    'ratingReasonOther': 'Бонусные баллы',
    'ratingAwardTitle': 'Баллы начислены!',
    'ratingAwardTotal': 'Всего: {n} баллов',
    'ratingAwardOk': 'Отлично!',
    'ratingRulesIntro': 'Как набирать баллы?',
    'ratingRuleProductionTitle': 'Выпуск продукции каждый день',
    'ratingRuleProductionDesc':
        'За каждый день с записью выпуска — один раз в день.',
    'ratingRuleSetupTitle': 'Полная настройка',
    'ratingRuleSetupDesc':
        'Когда добавите продукцию, сырьё и рецепт — один раз.',
    'ratingRulesNoteTitle': 'Важно',
    'ratingRulesNote3':
        'При равенстве баллов выше тот, кто присоединился раньше.',
    'ratingRulesNote4': '1, 2 и 3 места выделяются отдельно.',
    'ratingSettingsAuto':
        'Название, фото и баллы видны в рейтинге автоматически. Ниже выберите, что ещё показать.',
    'ratingBusinessPhoto': 'Фото бизнеса',
    'ratingShowPhone': 'Показывать номер телефона',
    'ratingShowProducts': 'Показывать продукцию',
    'ratingShowProductsHint':
        'Виды продукции видны с фото. Фото добавляются в Настройки → Продукция.',
    'ratingShowLocation': 'Показывать местоположение',
    'ratingLocationDetect': 'Определить',
    'ratingLocationUpdate': 'Обновить',
    'ratingLocationNone': 'Местоположение ещё не определено',
    'ratingSettingsSaved': 'Настройки сохранены',
    'ratingCall': 'Позвонить',
    'ratingOpenMap': 'На карте',
    'ratingProducts': 'Продукция',
    'ratingNoExtraInfo': 'Бизнес не поделился дополнительной информацией.',
    'ratingHistoryEmpty': 'Баллов пока нет',
    'ratingNotListedTitle': 'Вы пока не в рейтинге',
    'ratingNotListedBody':
        'В рейтинге видны только подтверждённые бизнесы. Баллы всё равно копятся — после подтверждения аккаунта вы сразу займёте своё место.',
    'ratingEmptyHint': 'Здесь появятся подтверждённые бизнесы.',
    'ratingReasonVerified': 'За подтверждение аккаунта',
    'ratingRuleVerifiedTitle': 'Подтверждённый аккаунт',
    'ratingRuleVerifiedDesc': 'Когда аккаунт подтверждён — за каждый период.',
    'ratingRulesNote1': 'В рейтинге видны только подтверждённые бизнесы.',
    'ratingRulesNote2':
        'Баллы копятся у всех — после подтверждения вы попадёте в рейтинг со всеми набранными баллами.',
    'ratingTotalPoints': 'Всего баллов',
    'inventoryTitle': 'Склад сырья',
    'inventoryTotalValue': 'Стоимость на складе',
    'inventoryLowCount': 'Заканчивается: {n}',
    'inventoryEmptyTitle': 'Склад пока пуст',
    'inventoryEmptySubtitle':
        'Отмечайте закупку сырья — остаток и цена посчитаются сами',
    'inventoryRestock': 'Приход',
    'inventoryRestockTitle': 'Приход сырья',
    'inventoryHistory': 'История прихода',
    'inventoryLow': 'Мало',
    'inventoryOut': 'Закончилось',
    'inventoryDaysLeft': 'хватит на ~{n} дн.',
    'inventoryStock': 'Остаток',
    'inventoryUnitPrice': 'Цена за единицу',
    'inventoryValue': 'Стоимость',
    'inventoryCount': 'Пересчёт',
    'inventoryCountHint': 'Сколько на самом деле на складе?',
    'inventoryCountSaved': 'Остаток обновлён',
    'inventoryMinStock': 'Порог предупреждения',
    'inventoryMinStockAuto': 'Авто — если хватит меньше чем на 2 дня',
    'inventoryNewIngredient': 'Новое сырьё',
    'inventoryQuantity': 'Количество',
    'inventoryTotalAmount': 'Общая сумма',
    'inventoryCashNote': 'Сумма запишется в кассу как расход',
    'inventoryRestockSaved': 'Приход сохранён',
    'inventorySearchHint': 'Сырьё или заметка',
    'inventoryTypeAll': 'Все',
    'inventoryTypeConsumption': 'Расход',
    'inventoryHistoryEmpty': 'Ничего не найдено',
    'inventoryDeleteTitle': 'Удалить приход?',
    'inventoryDeleteBody': 'Остаток на складе и расход в кассе тоже отменятся.',
    'inventoryLowBanner': 'Заканчивается: {names}',
    'inventoryRemaining': 'Остаток: {v}',
    'inventoryDate': 'Дата',
    'inventoryToday': 'Сегодня',
    'inventoryPickIngredient': 'Выберите сырьё',
    'inventoryValidation': 'Введите количество и сумму',
    'recipeKindPickTitle': 'Что создаём?',
    'recipeKindSingleTitle': 'Один продукт',
    'recipeKindSingleSubtitle': 'Из 1 партии выходит один продукт',
    'recipeKindMixTitle': 'Смешанная партия',
    'recipeKindMixSubtitle': 'Из 1 партии выходит несколько продуктов',
    'recipeSectionSingle': 'Рецепты продуктов',
    'recipeSectionMix': 'Смешанные партии',
    'mixCreateTitle': 'Смешанная партия',
    'mixEditTitle': 'Изменить смешанную партию',
    'mixProductsTitle': 'Какие продукты выходят?',
    'mixProductsHint':
        'Минимум 2. Можно добавлять и продукты, у которых есть свой рецепт.',
    'mixUnitTitle': 'Единица партии',
    'mixCopyFrom': 'Взять из рецепта:',
    'mixCopyConfirmTitle': 'Заменить сырьё?',
    'mixCopyConfirmAction': 'Заменить',
    'mixValidationProducts': 'Добавьте минимум 2 продукта',
    'mixNameLabel': 'Название',
    'mixNameHint': 'Например: Обычное тесто',
    'mixUnitCostTitle': 'Себестоимость 1 шт (по стоимости продаж)',
    'recipeOutputsAddCount': 'Добавить ({n})',
    'mixCopyConfirmBody': 'Текущий список будет заменён сырьём из «{name}».',
    'mixBatchCost': 'Затраты на 1 {unit}',
    'productionOutRecipeLabel': 'Что приготовили?',
    'productionOutNoRecipes':
        'Пока нет расчётов. Сначала создайте рецепт в разделе «Расчёт».',
    'productionOutItemsTitle': 'Что получилось?',
    'productionOutItemsHint':
        'Заполнено по обычному распределению. Если сегодня иначе — измените количество.',
    'productionOutItemsReset': 'Как обычно',
    'productionSettingsTitle': 'Настройки выпуска',
    'productionSettingWithoutRecipe': 'Товары без рецепта',
    'productionSettingWithoutRecipeDesc':
        'Отмечать выпуск товаров без рецепта — вводится только количество',
    'productionOutQtyTitle': 'Сколько вышло?',
    'productionOutEnableWithoutRecipe': 'Включить ввод без рецепта',
    'productionOutItemsEmpty': 'Укажите количество хотя бы одного продукта',
    'productionOutTotalPieces': 'Всего вышло',
    'productionOutSaveChanges': 'Сохранить изменения',
    'productionEditTitle': 'Изменить выпуск',
    'productionDetailProducts': 'По продуктам',
    'recipeOutputsAdd': 'Добавить ещё продукт',
    'recipeOutputsAddHint': 'Если из одной партии выходит несколько продуктов',
    'recipeOutputsMultiHint':
        'Это обычное распределение — при вводе выпуска его можно менять. Затраты делятся между продуктами по стоимости продаж.',
    'recipeOutputsPickTitle': 'Какой ещё продукт выходит?',
    'recipeOutputsPickEmpty':
        'Нет свободных продуктов. Сначала создайте новый продукт в разделе «Продукты».',
    'shopAddressLoading': "Определяем адрес…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "Как называется ваш бизнес?",
    'shopOptional': "необязательно",
    'shopMyLocation': "Моё местоположение",
    'shopPickOnMap': "На карте",
    'shopConfirmLocation': "Выбрать это место",
    'shopMoveMapHint': "Двигайте карту — метка должна указывать точное место",
    'shopLocationChange': "Изменить",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Ваш номер телефона",
    'authPasswordTitle': "Введите пароль",
    'authLoginWithCode': "Забыли пароль? Войдите по SMS-коду",
    'authCodeTitle': "Введите код из SMS",
    'authCodeSentTo': "4-значный код отправлен на {phone}",
    'authChangeNumber': "Изменить номер",
    'authSetPasswordSubtitle':
        "Задайте пароль для быстрого входа. Это можно сделать и позже.",
    'authRepeatPassword': "Повторите пароль",
    'authPasswordsMismatch': "Пароли не совпадают",
    'authSave': "Сохранить",
    'authLater': "Позже",
    'ob1a': "Пекарня, самсахана, шашлычная и другие",
    'ob1b': "Несколько бизнесов в одном приложении",
    'ob1c': "Совместная работа с сотрудниками",
    'ob2a': "Себестоимость по рецепту — автоматически",
    'ob2b': "Точная прибыль по каждому товару",
    'ob2c': "Учёт расхода сырья",
    'ob3a': "Ежедневное производство и продажи",
    'ob3b': "Касса: приход и расход",
    'ob3c': "Контроль заказов и магазинов",
    'changePasswordTitle': "Смена пароля",
    'changePasswordMenuDesc': "Обновить пароль для входа",
    'setPasswordTitle': "Установка пароля",
    'setPasswordHint':
        "Вы вошли в систему. Теперь задайте новый пароль — в следующий раз входите с ним.",
    'currentPasswordHint': "Текущий пароль",
    'passwordChangedSuccess': "Пароль изменён",
    'passwordMinHint': "Минимум 8 символов",
    'statsChartTitle': "Последние 30 дней",
    'statsIncome': "Доход",
    'statsExpense': "Расход",
    'statsProfit': "Прибыль",
    'statsTotalsTitle': "Итого",
    'statsIngredientCost': "Сырьё",
    'statsExternalExpenses': "Прочие расходы",
    'statsEmptyDesc':
        "График появится после того, как вы внесёте выпуск и расходы",
    'statsTrueCostTitle': "Реальная себестоимость",
    'statsTrueCostInfoTitle': "Что такое реальная себестоимость?",
    'statsTrueCostInfoBody':
        "Себестоимость на странице расчёта считается только по сырью. Но продукт несёт и другие расходы — аренда, топливо, зарплата.\n\nРеальная себестоимость — это сырьё плюс доля этих расходов, приходящаяся на продукт.\n\nРаспределение по доле дохода: продукт, принёсший больше денег, несёт больше расходов. Например, если прочих расходов 300 000 сум, а самса дала 2/3 общего дохода, на неё приходится 200 000 сум.\n\nСтавьте цену продажи выше этой суммы — иначе продукт приносит убыток.",
    'notificationsTitle': "Уведомления",
    'notificationsMenuDesc': "Сообщения и напоминания",
    'notificationsEmptyTitle': "Уведомлений нет",
    'notificationsEmptyDesc': "Новые сообщения появятся здесь",
    'notificationsMarkAllRead': "Отметить все как прочитанные",
    'notificationsAllRead': "Все отмечены как прочитанные",
    'notificationsDeleted': "Уведомление удалено",
    'notificationsSettings': "Настройки уведомлений",
    'notifPrefAll': "Все уведомления",
    'notifPrefAllDesc':
        "Управляет утренними пожеланиями и напоминаниями о заказах",
    'notifPrefsNote':
        "Если выключить, утренние пожелания и напоминания о заказах приходить не будут. Добавление сотрудника и системные сообщения важны — они придут в любом случае.",
    'ordersNewTitle': 'Новый заказ',
    'ordersEditTitle': 'Редактировать заказ',
    'ordersDetailTitle': 'Заказ',
    'ordersTabToday': 'Сегодня',
    'ordersTabTomorrow': 'Завтра',
    'ordersTabAll': 'Все',
    'ordersFilterAll': 'Все',
    'ordersStatusActive': 'Активный',
    'ordersStatusDelivered': 'Выдан',
    'ordersStatusCancelled': 'Отменён',
    'ordersEmpty': 'Заказов нет',
    'ordersEmptyDesc': 'Создайте первый заказ — укажите клиента и продукты',
    'ordersPaid': 'Оплачен',
    'ordersUnpaid': 'Не оплачен',
    'ordersPartiallyPaid': 'Задаток {paid} · Остаток {remaining}',
    'ordersDeliverAction': 'Выдан',
    'ordersDeliverTitle': 'Выдача заказа',
    'ordersRemainingLabel': 'Остаток',
    'ordersPaymentNowLabel': 'Оплата сейчас',
    'ordersFillAll': 'Всё',
    'ordersPayLater': 'Оплатит позже',
    'ordersPayLaterHint':
        'Заказ будет выдан без оплаты — остаток оплатят позже',
    'ordersDeliverConfirm': 'Выдан',
    'ordersDelivered': 'Заказ выдан',
    'ordersSelectCustomerRequired': 'Выберите клиента',
    'ordersPaymentAdded': 'Оплата добавлена',
    'ordersDeliveredAt': 'Время выдачи',
    'ordersAddPayment': 'Добавить оплату',
    'ordersPaymentAmountLabel': 'Сумма оплаты',
    'ordersPaymentDateLabel': 'Время оплаты',
    'ordersPaymentNoteLabel': 'Комментарий',
    'ordersPaymentExceeds': 'Оплата не должна превышать остаток',
    'ordersPaymentsTitle': 'Оплаты',
    'ordersNoPayments': 'Оплат пока нет',
    'ordersItemsTitle': 'Продукты',
    'ordersProductLabel': 'Продукт',
    'ordersAddItem': 'Добавить продукт',
    'ordersNoProducts': 'Сначала добавьте продукты в разделе «Настройка»',
    'ordersUnitPriceLabel': 'Цена за единицу',
    'ordersCustomerTitle': 'Клиент',
    'ordersExistingCustomer': 'Существующий клиент',
    'ordersNewCustomer': 'Новый клиент',
    'ordersSelectCustomer': 'Выберите клиента',
    'ordersSearchCustomer': 'Имя или телефон...',
    'ordersNoCustomers': 'Клиент не найден',
    'ordersCustomerNameLabel': 'Имя',
    'ordersDeliveryTitle': 'Выдача',
    'ordersDeliveryDateLabel': 'Дата',
    'ordersDeliveryTimeLabel': 'Время',
    'ordersOtherDate': 'Другая дата',
    'ordersAdvanceLabel': 'Задаток (предоплата)',
    'ordersAdvanceExceeds': 'Задаток не должен превышать общую сумму',
    'ordersRemainingAfterAdvance': 'Останется при выдаче',
    'ordersTotalBelowPaid':
        'Общая сумма не должна быть меньше уже оплаченной ({paid})',
    'ordersNoteLabel': 'Комментарий',
    'ordersNotePlaceholder': 'Например: на свадьбу, готово к утру',
    'ordersCreated': 'Заказ создан',
    'ordersUpdated': 'Заказ обновлён',
    'ordersCancelOrder': 'Отменить',
    'ordersCancelTitle': 'Отменить заказ?',
    'ordersCancelDescription':
        'Заказ перейдёт в статус «Отменён», вернуть его в работу нельзя.',
    'ordersCancelledToast': 'Заказ отменён',
    'ordersDeleteDescription':
        'Заказ будет удалён навсегда. Это действие нельзя отменить.',
    'ordersDeletedToast': 'Заказ удалён',
    'ordersNotFound': 'Заказ не найден',
    'ordersSummaryPaid': 'Оплачено',
    'ordersNotActiveEdit': 'Редактировать можно только активный заказ',
    'ordersCreate': 'Новый заказ',
    'ordersTotalLabel': 'Итого',
    'ordersLoadMore': 'Загрузить ещё',
    'customersTitle': 'Клиенты',
    'customersNewTitle': 'Новый клиент',
    'customersEditTitle': 'Редактировать клиента',
    'customersDetailTitle': 'Клиент',
    'customersEmpty': 'Клиентов пока нет',
    'customersEmptyDesc': 'Добавьте первого клиента',
    'customersCreated': 'Клиент добавлен',
    'customersUpdated': 'Клиент обновлён',
    'customersDeleted': 'Клиент удалён',
    'customersDeleteTitle': 'Удалить клиента?',
    'customersDeleteConfirm': 'Клиент будет удалён безвозвратно. Продолжить?',
    'customersNoteLabel': 'Примечание',
    'customersNameLabel': 'Имя',
    'customersOrdersHistory': 'История заказов',
    'customersSearchHint': 'Поиск по имени или телефону',
    'customersCreateOrder': 'Создать заказ',
    'customersNotFound': 'Клиент не найден',
    'permManageOrders': 'Заказы',
    'permManageOrdersDesc': 'Управление клиентами и заказами',
    'noPermissionTitle': 'Нет доступа',
    'featureNotEnabledTitle': 'Раздел не подключён',
    'featureNotEnabledDesc': 'Этот раздел пока не подключён к вашему аккаунту.',
    'telegramLinkPromptTitle': 'Подключите Telegram',
    'telegramLinkPromptDesc':
        'Подключите аккаунт Telegram, чтобы вовремя получать важные сообщения и чтобы мы могли связаться с вами при необходимости.',
    'telegramLinkPromptAction': 'Подключить',
    'noPermissionDesc': 'У вас нет доступа к этому разделу',
    'quantityLabel': 'Количество',

    'devicesTitle': 'Устройства',
    'devicesMenuDesc': 'Активные сессии',
    'devicesEmptyTitle': 'Нет устройств',
    'devicesEmptyDesc': 'Активные сессии появятся здесь',
    'deviceCurrent': 'Текущее',
    'deviceLastActive': 'Последняя активность',
    'deviceUnknown': 'Неизвестное устройство',
    'deviceRevoke': 'Выйти',
    'deviceRevokeTitle': 'Выйти с устройства',
    'deviceRevokeConfirm': 'Сессия этого устройства будет завершена.',
    'deviceRevokeCurrentConfirm':
        'Это текущее устройство. После выхода вы выйдете из системы.',
    'deviceRevokedMsg': 'Устройство отключено',
    'deviceRevokeFailed': 'Не удалось отключить',
    'copyAction': 'Копировать',
    'copiedMsg': 'Скопировано',
    'hello': 'Привет',
    'defaultUser': 'Пользователь',
    'bakery': 'Бизнес',
    'bakeries': 'Бизнесы',
    'selectBusiness': 'Выберите бизнес',
    'selectBusinessSubtitle': 'Выберите бизнес, которым хотите управлять',
    'noBusiness': 'Бизнесов пока нет',
    'createFirstBusiness': 'Создайте свой первый бизнес\nи начните управление',
    'addBusiness': 'Добавить бизнес',
    'shopSettingsTitle': 'Настройки бизнеса',
    'shopNameLabel': 'Название',
    'shopNameHint': 'Например: Моя пекарня',
    'shopAddressLabel': 'Адрес',
    'shopAddressHint': 'Например: Ташкент, Чиланзар',
    'shopUpdateSuccess': 'Бизнес обновлён',
    'shopDeleteButton': 'Удалить бизнес',
    'shopDeleteTitle': 'Удалить бизнес',
    'shopDeleteMessage':
        'Удалить бизнес «{name}»? Это действие нельзя отменить.',
    'shopDeleteSuccess': 'Бизнес удалён',
    'manage': 'Управление',
    'todayProfit': 'Прибыль за сегодня',
    'todayLoss': 'Убыток за сегодня',
    'netRevenue': 'Выручка',
    'expense': 'Расход',
    'baked': 'Выпечено',
    'sack': 'Мешок',
    'sold': 'Продано',
    'returned': 'Возвращено',
    'pcs': 'шт',
    'sacks': 'мешк.',
    'noBreadToday': 'Сегодня хлеб ещё не выпекался',
    'income': 'Доход',
    'profit': 'Прибыль',
    'productOut': 'Продукция выпущена',
    'productReturned': 'Возврат продукции',
    'dashboardKpiOutput': 'Выпуск',
    'dashboardKpiBatch': 'Партии',
    'dashboardKpiSold': 'Продано',
    'dashboardKpiReturned': 'Возврат',
    'dashboardCarouselEmptyTitle': 'Сегодня продукция не выпекалась',
    'dashboardCarouselEmptySubtitle':
        'После создания партии здесь появится сводка по продукции',
    'productDetailProduced': 'Всего выпущено',
    'productDetailReturnedQty': 'Возвращённое количество',
    'productDetailNetQty': 'Чистое количество',
    'productDetailGross': 'Валовая сумма',
    'productDetailReturnsAmount': 'Сумма возврата',
    'productDetailNetAmount': 'Чистая выручка',
    'productDetailBatchesTitle': 'ПАРТИИ',
    'productDetailReturnedSuffix': 'Возврат:',
    'dashboardEmptyOutput': 'Выпуск не записан',
    'dashboardSectionOutput': 'Выпуск за сегодня',
    'dashboardTabOutput': 'Выпуск продукции',
    'dashboardTabExpense': 'Внешние расходы',
    'dashboardEmptyExpense': 'Расходы не записаны',
    'dashboardBatchUnitGeneric': 'парт.',
    'currency': 'сум',
    'home': 'Главная',
    'cashRegister': 'Внешний расход',
    'cashbox': 'Касса',
    'forgotPassword': 'Забыли пароль?',
    'forgotPasswordTitle': 'Восстановление пароля',
    'changePhoneTitle': 'Изменение номера телефона',
    'changePhoneAction': 'Изменить',
    'changePhoneCurrent': 'Текущий номер',
    'changePhoneNewTitle': 'Новый номер',
    'changePhoneNewSubtitle': 'На новый номер придёт код подтверждения.',
    'changePhoneCodeTitle': 'Подтвердите номер',
    'changePhoneSendCode': 'Отправить код',
    'changePhoneConfirm': 'Подтвердить и сохранить',
    'changePhoneNotice':
        'Пока код не подтверждён, старый номер остаётся прежним.',
    'changePhoneSuccess': 'Номер телефона изменён.',
    'updateAvailableTitle': 'Доступно обновление',
    'updateAvailableMessage': 'Вышла новая версия приложения. Обновить сейчас?',
    'updateAvailableMessageVersion':
        'Вышла новая версия приложения — {version}. Обновить сейчас?',
    'updateNow': 'Обновить',
    'updateLater': 'Позже',
    'forgotPasswordPhoneTitle': 'Ваш номер телефона',
    'forgotPasswordPhoneSubtitle':
        'Введите номер, на который зарегистрирован аккаунт — отправим код по SMS.',
    'forgotPasswordCodeTitle': 'Код подтверждения',
    'forgotPasswordNewTitle': 'Новый пароль',
    'forgotPasswordNewSubtitle':
        'Придумайте новый пароль — не короче 8 символов.',
    'forgotPasswordSendCode': 'Отправить код',
    'forgotPasswordSave': 'Сохранить и войти',
    'newPasswordHint': 'Новый пароль',
    'dashboardProductCost': 'Затраты на продукцию',
    'yearly': 'Годовой',
    'cashFilterClear': 'Сбросить фильтр',
    'cashEntryDetail': 'Запись',
    'cashEdit': 'Изменить',
    'cashSaveChanges': 'Сохранить изменения',
    'cashFilterTitle': 'Выберите период',
    'cashFilterApply': 'Применить',
    'cashCategoryRename': 'Переименовать',
    'cashCategoryDeleteTitle': 'Удалить категорию?',
    'cashCategoryInUse': 'Эта категория используется в записях',
    'cashCreateIncomeSubtitle':
        'Выберите тип и введите сумму — быстро и понятно.',
    'cashNetResult': 'Чистый результат',
    'cashProfit': 'Прибыль',
    'cashLoss': 'Убыток',
    'cashIncome': 'Приход',
    'cashExpense': 'Расход',
    'cashSettingsTitle': 'Настройки кассы',
    'cashSettingsSubtitle':
        'Переносить ли операции с главной страницы в кассу — решайте сами.',
    'cashSettingTrackProduction': 'Выпуск продукции в кассу',
    'cashSettingTrackProductionDesc':
        'Дневная выручка как приход, стоимость сырья как расход',
    'cashSettingTrackReturns': 'Возвраты в кассу',
    'cashSettingTrackReturnsDesc':
        'Сумма возвращённой продукции записывается как расход',
    'cashAutoEntryHint':
        'Эта запись создана на главной странице — измените её там',
    'cashCreateIncomeTitle': 'Добавить приход',
    'cashCreateExpenseTitle': 'Добавить расход',
    'cashDescriptionHint': 'Необязательный комментарий',
    'cashEmptyTitle': 'За этот период движений нет',
    'cashEmptyMessage': 'Добавьте приход или расход — результат появится здесь',
    'cashDeleteTitle': 'Удалить запись?',
    'cashDeleteMessage': 'Это действие нельзя отменить.',
    'cashNet': 'Чистый итог',
    'statistics': 'Статистика',
    'orders': 'Заказы',
    'ordersComingSoon': 'Скоро',
    'ordersComingSoonDesc':
        'Раздел заказов находится в разработке.\nСкоро будет готов!',
    'charts': 'Графики',
    'chartsScreenTitle': 'Подробные графики',
    'chartRevenue': 'Распределение доходов',
    'chartProduction': 'Производство',
    'chartExpenses': 'Распределение расходов',
    'chartProfitTrend': 'Тренд прибыли',
    'reportScreenTitle': 'Отчёт',
    'reportPickRange': 'Период',
    'reportPickSingleDate': 'Дата',
    'reportChipToday': 'Сегодня',
    'reportChipYesterday': 'Вчера',
    'reportRangeLast7': '7 дней',
    'reportRangeLast30': '30 дней',
    'reportSectionSummary': 'Сводка',
    'reportSectionReturnsByType': 'Возвраты по типу',
    'reportSectionProducts': 'По продуктам',
    'reportGrossRevenue': 'Выручка до возвратов',
    'reportReturnsRecords': 'зап.',
    'reportProductionRecords': 'Записей выпуска',
    'reportEmptyReturns': 'Нет возвратов за период',
    'reportEmptyProducts': 'Нет данных по продуктам',
    'reportProductProduced': 'Выпущено',
    'reportExpandTypesCount': 'Типов: {n}',
    'reportExpandProductsCount': '{n} поз.',
    'profileTab': 'Профиль',
    'navHistory': 'История',
    'historyTitle': 'История',
    'historyTabCreated': 'Создано',
    'historyTabReturns': 'Возвраты',
    'historyTabCash': 'Расходы',
    'historyTotalReturns': 'Всего возвратов',
    'historyCreatedEmpty': 'Пока нет выпусков продукции',
    'historyReturnsEmpty': 'Пока нет возвратов',
    'returnDetailTitle': 'Возврат',
    'noExpenseToday': 'Сегодня расходов нет',
    'addExpense': 'Расход',
    'expenseCreateTitle': 'Добавить расход',
    'expenseCreateSubtitle': 'Выберите тип и введите сумму.',
    'expenseCategorySearchHint': 'Поиск категорий',
    'expenseAddCategory': 'Новая категория',
    'expenseAddCategoryTitle': 'Своя категория',
    'expenseAddCategoryNameHint': 'Например: реклама',
    'expenseAddCategorySave': 'Сохранить категорию',
    'expenseSelectCategory': 'Тип',
    'expenseAmountLabel': 'Сумма',
    'expenseDescriptionLabel': 'Комментарий (необязательно)',
    'expenseSubmit': 'Сохранить расход',
    'expenseCategoriesEmpty': 'Ничего не найдено',
    'expenseCategoriesLoadError': 'Не удалось загрузить',
    'daily': 'Дневной',
    'weekly': 'Недельный',
    'periodAll': 'Все',
    'monthly': 'Месячный',
    'loss': 'Убыток',
    'noData': 'Нет данных',
    'production': 'Производство',
    'flourUsage': 'Расход муки',
    'bakedBread': 'Выпечено хлеба',
    'ingredients': 'Ингредиенты',
    'salesAndReturns': 'Продажи и возвраты',
    'totalProduced': 'Всего произведено',
    'returns': 'Возвраты',
    'soldAuto': 'Продано (авто)',
    'returnAmount': 'Сумма возвратов',
    'netIncome': 'Чистый доход',
    'expenses': 'Расходы',
    'internalIngredients': 'Внутренние расходы',
    'external': 'Внешние',
    'total': 'Итого',
    'settings': 'Настройки',
    'breadTypes': 'Типы продукции',
    'breadTypesDesc': 'Виды товаров или услуг — цена для каждой позиции',
    'products': 'Продукты',
    'productsDesc': 'Мука, вода, соль, дрожжи, масло...',
    'recipes': 'Рецепты',
    'recipesDesc': 'Состав и количество для хлеба',
    'settingsCardTypesTitle': 'Типы вашей продукции',
    'settingsCardIngredientsTitle': 'Сырьё и ингредиенты',
    'settingsCardRecipesTitle': 'Система расчёта',
    'settingsTypesDesc_default':
        'Добавляйте категории продукции и услуг, управляйте ценами.',
    'settingsTypesDesc_bakery':
        'Например: патир, самса, лаваш, тандыр... Отдельная цена для каждого вида.',
    'settingsTypesDesc_grill':
        'Например: шашлык, люля, рулет... Отдельная цена за каждую позицию.',
    'settingsTypesDesc_restaurant':
        'Например: блюда, гарниры, напитки... Структурируйте по меню.',
    'settingsIngredientsDesc_default':
        'Введите ингредиенты и сырьё с ценами и единицами измерения.',
    'settingsIngredientsDesc_bakery':
        'Мука, вода, соль, дрожжи, масло — цена и единица для каждого.',
    'settingsIngredientsDesc_grill':
        'Мясо, специи, масло — цена и единица для каждого.',
    'settingsIngredientsDesc_restaurant':
        'Продукты и ингредиенты — связь со складом и себестоимостью.',
    'settingsRecipesDesc_default':
        'Рецепты и себестоимость — маржа и прибыль по каждому товару.',
    'settingsRecipesDesc_bakery':
        'Соотношение ингредиентов и себестоимость — прибыль понятна.',
    'settingsRecipesDesc_grill':
        'Граммы и себестоимость на блюдо — цена и прибыль.',
    'settingsRecipesDesc_restaurant':
        'Себестоимость блюд и напитков — отчёты автоматически.',
    'setupJourneyTitle': 'Порядок настройки',
    'setupJourneyHint':
        'Сначала создайте тип продукции, затем добавьте сырьё и цены, затем настройте расчёт по рецепту — так себестоимость и прибыль будут точными.',
    'setupJourneyStepLabel1': 'Продукция',
    'setupJourneyStepLabel2': 'Сырьё',
    'setupJourneyStepLabel3': 'Расчёт',
    'setupJourneyAllDone': 'Все шаги выполнены',
    'settingsCardCompleted': 'Готово',
    'recipeScreenTitle': 'Рецепты',
    'recipeEmptyTitle': 'Рецептов пока нет',
    'recipeEmptySubtitle':
        'Добавьте рецепты для типов продукции — учёт производства будет точным.',
    'recipeAddCta': 'Добавить рецепт',
    'backToDashboard': 'Вернуться на главную',
    'recipeDeletedSnackbar': 'Рецепт удалён',
    'recipeErrorSnackbar': 'Произошла ошибка',
    'recipeCreateTitle': 'Новый рецепт',
    'recipeStepProduct': 'Продукция',
    'recipeStepBatch': 'Партия',
    'recipeStepIngredients': 'Состав',
    'ingredientUsageTitle': 'Расход сырья',
    'ingredientUsageSubtitle': 'Сырьё, ушедшее на выпуск за этот день',
    'ingredientUsageTotalCost': 'Стоимость сырья всего',
    'ingredientUsageProductions': 'Выпусков: {n}',
    'ingredientUsageEmpty': 'В этот день выпуска не было',
    'ingredientUsageHint': 'Нажмите на строку — сколько ушло на каждый продукт',
    'statsPeriodTotal': 'Итого за период',
    'statsChartHint': 'Нажмите на столбец — точная сумма',
    'outletsTitle': 'Магазины',
    'sectionsDrawerTitle': 'Разделы',
    'outletsBlockSubtitle': 'Кто сколько взял и заплатил',
    'outletsEmptyTitle': 'Магазинов пока нет',
    'outletsEmptySubtitle':
        'Добавьте магазины, куда отдаёте продукцию — выдачи, оплаты и остаток ведутся здесь.',
    'outletAdd': 'Добавить магазин',
    'outletNew': 'Новый магазин',
    'outletEdit': 'Изменить магазин',
    'outletNameLabel': 'Название магазина',
    'outletNameHint': 'Например: магазин на Чорсу',
    'outletAddressHint': 'Улица, ориентир',
    'outletUseLocation': 'Определить местоположение',
    'outletLocationSaved': 'Местоположение получено',
    'outletPhones': 'Телефоны',
    'outletPhoneAdd': 'Добавить номер',
    'outletNoteLabel': 'Заметка',
    'outletPhotoPick': 'Выбрать фото',
    'outletPhotoRemove': 'Убрать фото',
    'outletSaved': 'Магазин сохранён',
    'outletDeleteTitle': 'Удалить магазин',
    'outletDeleteBody': 'Удалить «{name}»? История расчётов сохранится.',
    'outletDelivered': 'Выдано',
    'outletPaid': 'Оплачено',
    'outletReturned': 'Возврат',
    'outletBalance': 'Остаток',
    'outletBalanceOwes': 'Долг магазина',
    'outletBalancePrepaid': 'Переплата',
    'outletBalanceSettled': 'Расчёт закрыт',
    'outletActionDeliver': 'Выдать',
    'outletActionReturn': 'Возврат',
    'outletActionPay': 'Оплата',
    'outletEntryDelivery': 'Выдача продукции',
    'outletEntryReturn': 'Возврат продукции',
    'outletEntryPayment': 'Оплата получена',
    'outletEntryCashOnDelivery': 'Наличными при выдаче',
    'outletLedgerEmpty': 'За этот период записей нет',
    'outletFilterAll': 'Весь период',
    'outletDeliverTitle': 'Выдать продукцию',
    'outletReturnTitle': 'Возврат продукции',
    'outletPayTitle': 'Принять оплату',
    'outletItemsHint':
        'Введите количество — цена берётся из продукта, при необходимости измените',
    'outletPaidNowLabel': 'Оплачено сейчас наличными',
    'outletPaidNowHint': '0 — в долг',
    'outletTotalLabel': 'Итого',
    'outletAmountLabel': 'Сумма',
    'outletEntrySaved': 'Записано',
    'outletEntryDeleteBody': 'Удалить запись? Остаток пересчитается.',
    'outletValidationItems': 'Укажите количество хотя бы одного продукта',
    'outletValidationAmount': 'Введите сумму',
    'outletPaidExceeds': 'Наличные не могут превышать итог',
    'cashSettingTrackOutlets': 'Расчёты с магазинами',
    'cashSettingTrackOutletsDesc':
        'Продукция в долг — расход из кассы, оплата магазина — приход',
    'dashboardOutletCredit': 'В долг магазинам',
    'outletEdgeHint': 'Разделы',
    'recipeEditTitle': 'Изменить расчёт',
    'recipeEditHint':
        'Добавьте сырьё или измените количество — себестоимость пересчитается',
    'recipeUpdateSuccess': 'Расчёт обновлён',
    'recipeEditPreviewTitle': 'Новый расчёт',
    'recipeStepMode': 'Тип расчёта',
    'recipeModeQuestion': 'Как считать этот продукт?',
    'recipeModeSingleTitle': 'Одна штука',
    'recipeModeSingleSubtitle': 'Состав на 1 штуку',
    'recipeModeSetTitle': 'Партия',
    'recipeModeSetSubtitle': 'Мешок, блок, казан...',
    'recipeSetPickTitle': 'Какая партия вам подходит?',
    'recipeCustomUnitAdd': 'Своя',
    'recipeCustomUnitTitle': 'Своя единица партии',
    'recipeCustomUnitSubtitle': 'Выберите стикер и название — видно только вам',
    'recipeCustomUnitNameHint': 'Например: Ляган, Тандыр',
    'recipeCustomUnitSaved': 'Единица добавлена',
    'recipeCustomUnitDeleteTitle': 'Удалить единицу',
    'recipeCustomUnitDeleteBody': 'Удалить единицу «{name}»?',
    'recipeIngredientTapHint': 'Нажмите на сырьё — оно добавится в список',
    'recipeValidationQuantityMissing': 'Укажите количество для каждого сырья',
    'recipeSingleIngredientTitle': 'Только 1 сырьё',
    'recipeSingleIngredientBody':
        'Обычно в составе продукта несколько видов сырья. Добавить остальные?',
    'recipeSingleIngredientAddMore': 'Добавить ещё',
    'recipeSingleIngredientSaveAnyway': 'Сохранить так',
    'recipeSingleUnitMissing': 'Единица «Штука» для расчёта не найдена',
    'recipeSelectProductTitle': 'Для какого продукта?',
    'recipeSelectProductSubtitle':
        'Выберите один тип — для каждого типа один рецепт.',
    'recipeAlreadyExists': 'Рецепт уже создан',
    'recipeBatchCarouselTitle': 'Единица партии',
    'recipeBatchCarouselSubtitle':
        'Как считаете на производстве: мешок, блок, комплект...',
    'recipeOutputLabel': 'Количество продукции',
    'recipeOutputHint': 'Например: 100',
    'recipeOutputSectionTitle': 'Количество продукции',
    'recipeOutputSectionHelper':
        'Сколько единиц продукции получается из 1 партии?',
    'recipeIngredientsSectionTitle': 'Количество сырья на одну партию',
    'recipeOutputLabelDynamic': 'Сколько продукции с 1 {unit}?',
    'recipeIngredientsSectionTitleDynamic': 'Количество сырья на 1 {unit}',
    'recipeIngredientsSectionSubtitleDynamic':
        'Укажите, сколько каждого сырья идёт на 1 {unit}.',
    'recipeIngredientsSectionSubtitle':
        'Введите количества на одну партию в выбранной единице.',
    'recipeAddIngredient': 'Добавить позицию',
    'recipeCreateNewIngredientDivider': 'ИЛИ',
    'recipeCreateNewIngredient': 'Создать новое сырьё',
    'recipeCreateNewIngredientShort': 'Новое',
    'recipeCreateNewIngredientHint':
        'Если его нет в списке — добавьте прямо отсюда',
    'recipeValidationSelectProduct': 'Выберите тип продукции',
    'recipeValidationBatch': 'Выберите единицу партии',
    'recipeValidationOutput': 'Введите количество выпуска',
    'recipeValidationIngredients': 'Добавьте хотя бы одно сырьё',
    'recipeValidationDuplicateIngredient':
        'Один и тот же ингредиент добавлен дважды',
    'recipeSaveSuccess': 'Рецепт сохранён',
    'recipeRecipeBatchLine': '1 {unit} → {qty} шт',
    'recipeBack': 'Назад',
    'recipeIngredientSelectHint': 'Сырьё',
    'recipeCardStatTitleOutput': 'Выпуск',
    'recipeCardStatTitleBatchCost': 'Себестоимость партии',
    'recipeCardStatTitleUnitCost': 'Себестоимость 1 шт',
    'recipeCardSectionIngredients': 'Состав',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Удалить рецепт?',
    'recipeDeleteConfirmBody':
        'Рецепт «{name}» будет удалён. Это действие нельзя отменить.',
    'recipeCardTooltipOutput': 'Количество продукции за одну партию.',
    'recipeCardTooltipBatchCost': 'Себестоимость сырья на одну партию (всего).',
    'recipeCardTooltipUnitCost':
        'Себестоимость единицы продукции (всего ÷ выпуск).',
    'productionDetailTitle': 'Партия подробно',
    'productionDetailSummary': 'Закрытая сегодня партия',
    'productionDetailBatch': 'Количество партий',
    'productionDetailOutput': 'Выпуск',
    'productionDetailFlour': 'Расход муки',
    'productionDetailIngredientCost': 'Себестоимость сырья',
    'productionDetailSalesEstimate': 'Ориентировочная выручка',
    'productionDetailBreakdown': 'По ингредиентам',
    'productionDetailOneRecipeBatch': '1 партия (рецепт)',
    'productionDetailQtyTotal': 'Итого количество',
    'productionDetailGrams': '{g} г',
    'productionDetailPricePerUnit': 'Цена за единицу',
    'productionDetailNoIngredients':
        'Ингредиенты рецепта отсутствуют или не загрузились.',
    'productionDetailReturnToday': 'Возврат за сегодня (по этому типу)',
    'productionDetailEdit': 'Редактировать',
    'productionDetailEditSheetTitle': 'Партия и возвраты',
    'productionDetailEditBatchLabel': 'Количество партий сегодня',
    'productionDetailEditReturnsTitle': 'Возвраты по этому типу (сегодня)',
    'productionDetailEditNoReturns': 'За сегодня возвратов по этому типу нет',
    'productionDetailEditSaveBatch': 'Сохранить партию',
    'productionDetailBatchUpdated': 'Партия обновлена',
    'productionDetailReturnDeleted': 'Возврат удалён',
    'productionDetailDeleteReturnTitle': 'Удалить возврат?',
    'productionDetailDeleteReturnBody':
        'Запись будет удалена. Главная и суммы обновятся.',
    'productionDetailDeleteProductionTitle': 'Удалить выпуск?',
    'productionDetailDeleteProductionBody':
        'Запись о выпуске будет удалена. Если по этому типу за дату не останется других партий, все возвраты за этот день для этого типа тоже будут удалены.',
    'productionDetailProductionDeleted': 'Выпуск удалён',
    'productionOutTitle': 'Выпуск продукции',
    'productionOutStep1': 'Продукция',
    'productionOutStep2': 'Партия',
    'productionOutStep3': 'Итог',
    'productionOutStep1Title': 'Какая продукция?',
    'productionOutStep1Subtitle':
        'Выберите тип, привязанный к расчёту (рецепту).',
    'productionOutCategoryLabel': 'Тип продукции',
    'productionOutCategoryHint': 'Выберите',
    'productionOutNoRecipeWarning':
        'Для этого типа нет рецепта. Сначала создайте расчёт в разделе «Система расчёта».',
    'productionOutStep2Title': 'Количество партий',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Допускаются дроби (например: 1.5).',
    'productionOutBatchFieldLabel': 'Количество ({unit})',
    'productionOutSummaryTitle': 'Расчёт',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Затраты',
    'productionOutIngredientsPreview': 'Расход сырья',
    'productionOutCta': 'Записать выпуск',
    'productionOutSuccess': 'Выпуск {qty} {unit} записан',
    'productionOutValidationSelectProduct': 'Выберите тип продукции',
    'productionOutValidationNoRecipe': 'Для этого типа нет рецепта',
    'productionOutValidationBatch': 'Введите количество партий больше 0',
    'productionOutStep3Title': 'Проверка и сохранение',
    'productionOutStep3Subtitle': 'Проверьте данные и сохраните.',
    'productionOutNext': 'Далее',
    'productionOutSearchHint': 'Поиск продукции',
    'productionOutSearchEmpty': 'Ничего не найдено',
    'returnCreateTitle': 'Возврат продукции',
    'returnCreateSubtitle':
        'Укажите тип и количество возврата. При выборе типа цена продажи подставится автоматически.',
    'returnProfitInfoTitle': 'Прибыль и учёт',
    'returnProfitInfoBody':
        'После записи возврата обновятся дневные продажи, выручка и прибыль (главная и отчёты) — так отражается реальное финансовое положение.',
    'returnProfitInfoShort': 'Учёт возврата важен для корректной прибыли.',
    'returnProductionLabel': 'Партия (выпуск)',
    'returnNoProductionForCategory':
        'За сегодня нет выпуска по этому типу. Сначала запишите выпуск.',
    'returnSearchHint': 'Поиск продукции',
    'returnSearchEmpty': 'Ничего не найдено',
    'returnCategoryLabel': 'Тип продукции',
    'returnQuantityTitle': 'Количество возврата',
    'returnQuantitySubtitle': 'Введите целое число (шт.).',
    'returnPriceLabel': 'Цена за штуку',
    'returnReasonLabel': 'Причина (необязательно)',
    'returnReasonHint': 'Например: клиент, качество',
    'returnCta': 'Записать возврат',
    'returnValidationSelectProduct': 'Выберите тип продукции',
    'returnValidationQty': 'Количество должно быть больше 0',
    'returnValidationPrice': 'Введите корректную цену',
    'returnSuccess': 'Возврат записан',
    'returnPieceSuffix': 'шт.',
    'returnTotalLabel': 'Сумма возврата',
    'returnAddReason': 'Добавить причину',
    'entryChange': 'Изменить',
    'productCategoriesTitle': 'Типы продукции',
    'productCategoriesEmptyTitle': 'Пока нет типов продукции',
    'productCategoriesEmptySubtitle':
        'Добавьте виды товаров или услуг, которые продаёте',
    'addProductCategoryModalTitle': 'Новый тип',
    'addProductCategoryModalSubtitle': 'Введите название и цену продажи',
    'productCategoriesNameLabel': 'Название',
    'productCategoriesNameHint': 'Например: лаваш, сет-меню',
    'sellingPriceLabel': 'Цена продажи',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Валюта',
    'productCategoriesAddCta': 'Добавить тип',
    'snackbarFillAllFields': 'Заполните все поля',
    'snackbarErrorGeneric': 'Произошла ошибка',
    'apiClientTimeout': 'Время ожидания истекло',
    'apiClientNoConnection': 'Нет подключения к интернету',
    'apiClientUnexpected': 'Неожиданная ошибка',
    'apiInvalidResponseFormat': 'Неверный формат ответа',
    'actionAdd': 'Добавить',
    'actionSave': 'Сохранить',
    'editProductCategoryModalTitle': 'Редактировать тип',
    'editIngredientModalTitle': 'Редактировать сырьё',
    'snackbarCategoryAdded': 'Добавлено: {name}',
    'snackbarCategoryDeleted': 'Удалено: {name}',
    'snackbarCategoryUpdated': 'Обновлено: {name}',
    'ingredientsEmptyTitle': 'Сырья пока нет',
    'ingredientsEmptySubtitle':
        'Укажите название, единицу измерения и цену за единицу для рецептов и себестоимости.',
    'addIngredientModalTitle': 'Новое сырьё',
    'addIngredientModalSubtitle':
        'Название, единица и цена. Валюта — кнопка справа от суммы.',
    'ingredientNameLabel': 'Название',
    'ingredientNameHint': 'Например: мука, вода, соль',
    'ingredientUnitFieldLabel': 'Единица измерения',
    'ingredientPricePerUnitLabel': 'Цена за 1 единицу',
    'ingredientPricePerUnitLabelDynamic': 'Цена за 1 {unit}',
    'productSellingPriceLabelDynamic': 'Цена продажи за 1 {unit}',
    'ingredientUnit_kg': 'Килограмм (kg)',
    'ingredientUnit_gram': 'Грамм (g)',
    'ingredientUnit_litr': 'Литр (l)',
    'ingredientUnit_dona': 'Штука',
    'ingredientsAddCta': 'Добавить сырьё',
    'ingredientAddHeroTitle': 'Новое сырьё',
    'ingredientPriceHintBanner':
        'Введите полную цену за выбранную единицу (например, за 1 кг, 1 л или 1 шт.). В рецепте можно использовать г или мл — здесь хранится общая цена.',
    'ingredientUnitChipsLabel': 'Единица измерения',
    'snackbarIngredientAdded': 'Добавлено: {name}',
    'snackbarIngredientDeleted': 'Удалено: {name}',
    'snackbarIngredientUpdated': 'Обновлено: {name}',
    'ingredientPriceInfoTitle': 'О цене',
    'ingredientPriceInfoBody':
        'Введите общую цену сырья за единицу (1 кг, 1 шт. или 1 л). В рецептах система сама пересчитает в граммы или миллилитры.',
    'gotIt': 'Понятно',
    'general': 'Общие',
    'manageAndSwitch': 'Управление и переключение',
    'staff': 'Сотрудники',
    'staffManagement': 'Управление персоналом',
    'darkMode': 'Тёмная тема',
    'enabled': 'Включено',
    'disabled': 'Выключено',
    'language': 'Язык',
    'verifiedAccount': 'Подтверждённый аккаунт',
    'verifiedAccountDesc':
        'Ваш аккаунт подтверждён. Все возможности TAQSEEM открыты для вас.',
    'aboutApp': 'О приложении',
    'aboutAppDescription':
        'TAQSEEM — приложение для точного расчёта себестоимости, прибыли и расходов малого и среднего производственного бизнеса.',
    'developer': 'Разработчик',
    'website': 'Сайт',
    'support': 'Поддержка',
    'assetImagesPreview': 'Изображения (просмотр)',
    'version': 'Версия',
    'logout': 'Выйти из системы',
    'unknown': 'Неизвестно',
    'profileInfo': 'Данные профиля',
    'profileInfoDesc': 'Телефон, почта и настройки Telegram',
    'phoneNumber': 'Номер телефона',
    'email': 'Эл. почта',
    'telegram': 'Телеграм',
    'linked': 'Привязан',
    'notLinked': 'Не привязан',
    'link': 'Привязать',
    'changePhoto': 'Изменить фото',
    'aboutTagline': 'Управляйте бизнесом одним взглядом',
    'aboutWhyTitle': 'Почему TAQSEEM?',
    'aboutWhyBody':
        'TAQSEEM — современная система управления для малого и среднего производственного бизнеса. Видите ежедневное производство, расходы, возвраты и чистую прибыль в одном месте, в реальном времени.',
    'aboutFeaturesTitle': 'Основные возможности',
    'featProductionTitle': 'Учёт производства',
    'featProductionDesc': 'Контроль ежедневного объёма и себестоимости.',
    'featExpensesTitle': 'Управление расходами',
    'featExpensesDesc': 'Отслеживайте все расходы по категориям.',
    'featReturnsTitle': 'Возвраты',
    'featReturnsDesc': 'Точный учёт возвратов и потерь.',
    'featReportsTitle': 'Статистика и отчёты',
    'featReportsDesc': 'Дневные, недельные и месячные графики и аналитика.',
    'featMultiShopTitle': 'Несколько точек',
    'featMultiShopDesc': 'Управляйте несколькими точками из одного аккаунта.',
    'featRecipesTitle': 'Рецепты',
    'featRecipesDesc': 'Автоматический расчёт себестоимости ингредиентов.',
    'featMultiLangTitle': 'Мультиязычность',
    'featMultiLangDesc':
        'Приложение на 7 языках: узбекский, русский, казахский и др.',
    'featDarkModeTitle': 'Тёмная / светлая тема',
    'featDarkModeDesc': 'Удобные ночной и дневной режимы.',
    'aboutContactTitle': 'Свяжитесь с нами',
    'aboutTelegramChannel': 'Telegram-канал',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Поддержка',
    'aboutWebsite': 'Веб-сайт',
    'personalInfo': 'Личные данные',
    'pressBackAgainToExit': 'Нажмите ещё раз, чтобы выйти',
    'editAction': 'Редактировать',
    'editExpense': 'Редактировать расход',
    'deleteExpense': 'Удалить расход',
    'deleteExpenseConfirm': 'Удалить этот расход?',
    'expenseDeleted': 'Расход удалён',
    'expenseUpdated': 'Расход обновлён',
    'expenseDeleteFailed': 'Ошибка удаления',
    'expenseUpdateFailed': 'Ошибка обновления',
    'undo': 'Отменить',
    'loginMethods': 'Способы входа',
    'editName': 'Изменить имя',
    'editEmail': 'Изменить email',
    'profileUpdated': 'Данные обновлены',
    'invalidEmail': 'Неверный email',
    'nameRequired': 'Имя обязательно',
    'readOnly': 'Нельзя изменить',
    'takePhoto': 'Сделать фото',
    'chooseFromGallery': 'Выбрать из галереи',
    'removePhoto': 'Удалить фото',
    'removePhotoConfirm': 'Удалить фото профиля?',
    'remove': 'Удалить',
    'uploadingPhoto': 'Загрузка...',
    'photoUpdated': 'Фото обновлено',
    'photoRemoved': 'Фото удалено',
    'photoUploadFailed': 'Не удалось загрузить фото',
    'businessOwner': 'Владелец бизнеса',
    'seller': 'Продавец',
    'deleteAccount': 'Удалить аккаунт',
    'deleteAccountDesc': 'Полное удаление вашего аккаунта',
    'deleteAccountConfirm': 'Удалить навсегда',
    'deleteAccountTitle': 'Удалить аккаунт?',
    'deleteAccountWarning':
        'При удалении аккаунта все ваши магазины, отчёты, рецепты и данные будут безвозвратно удалены. Действие отменить нельзя.',
    'deleteAccountContinue': 'Продолжить',
    'deleteAccountFinalTitle': 'Окончательное подтверждение',
    'deleteAccountFinalWarning':
        'Это последний шаг. После нажатия аккаунт и все ваши данные будут немедленно удалены.',
    'deleteAccountProcessing': 'Удаление аккаунта...',
    'deleteAccountSuccess': 'Аккаунт успешно удалён.',
    'deleteAccountFailed': 'Не удалось удалить аккаунт.',
    'signInWithApple': 'Войти с Apple',
    'appleSignInFailed': 'Ошибка входа через Apple.',
    'signInWithGoogle': 'Войти через Google',
    'googleSignInFailed': 'Ошибка входа через Google.',
    'cancel': 'Отмена',
    'delete': 'Удалить',
    'privacyPolicy': 'Политика конфиденциальности',
    'privacyPolicyDesc': 'Защита персональных данных',
    'termsOfService': 'Условия использования',
    'termsOfServiceDesc': 'Правила оказания услуг',
    'contactSection': 'Связь',
    'socialChannels': 'Наши соцсети',
    'socialChannelsDesc': 'Новости и анонсы',
    'supportContact': 'Техническая поддержка',
    'supportContactDesc': 'Свяжитесь с нами через Telegram',
    'account': 'Аккаунт',
    'logoutDesc': 'Выйти из аккаунта',
    'logoutConfirm': 'Вы хотите выйти из системы?',
    'madeInUzbekistan': 'Сделано в Узбекистане',
    'goBack': 'Вернуться назад',
    'onboardingTitle1': 'Для любого бизнеса',
    'onboardingDesc1':
        'Пекарня, шашлычная, самсахана, кондитерская, фастфуд — управляйте из одного места',
    'onboardingTitle2': 'Себестоимость и прибыль',
    'onboardingDesc2':
        'Точно рассчитайте себестоимость каждого продукта и узнайте реальную прибыль',
    'onboardingTitle3': 'Бизнес под контролем',
    'onboardingDesc3':
        'Отслеживайте продажи, расходы и производство в реальном времени',
    'skip': 'Пропустить',
    'next': 'Далее',
    'getStarted': 'Начать',
    'welcomeBack': 'Добро пожаловать!',
    'loginSubtitle': 'Войдите для продолжения',
    'password': 'Пароль',
    'enterPhone': 'Введите телефон',
    'enterPassword': 'Введите пароль',
    'loginButton': 'Войти',
    'noAccount': 'Нет аккаунта?',
    'registerLink': 'Зарегистрируйтесь',
    'tryAgain': 'Повторить',
    'noInternet': 'Ошибка подключения к интернету',
    'appTagline': 'Умная система для малого бизнеса',
    'firstTimeHint': 'Входите впервые? Сначала ',
    'createNewAccount': 'создайте новый аккаунт',
    'registerTitle': 'Регистрация',
    'registerSubtitle': 'Введите все данные',
    'fullNameHint': 'Имя и фамилия',
    'enterName': 'Введите имя',
    'confirmPasswordHint': 'Подтвердите пароль',
    'passwordsNotMatch': 'Пароли не совпадают',
    'otpTitle': 'Введите код',
    'otpSentTo': '4-значный код подтверждения\nотправлен на {phone}.',
    'resendCode': 'Отправить код повторно',
    'resendIn': 'Повторная отправка: {time}',
    'codeNotReceived': 'Код не пришёл?',
    'smsHelpTitle': 'SMS-код не пришёл?',
    'smsHelpCauses': 'Частые причины:',
    'smsSpamTitle': 'Папка Спам',
    'smsSpamBody':
        'Проверьте папку «Спам» в SMS. Наше SMS отправлено с номера 4546.',
    'smsBalanceTitle': 'Баланс Uzmobile',
    'smsBalanceBody':
        'Если у вас нет баланса на Uzmobile, SIM-карта может не принимать SMS.',
    'understood': 'Понятно',
    'policyLoginPrefix': 'Входя, вы принимаете ',
    'policyRegisterPrefix': 'Регистрируясь, вы принимаете ',
    'policyAnd': ' и ',
    'policySuffix': '',
    'policyTerms': 'Условия',
    'policyPrivacy': 'Конфиденциальность',
    'stepForm': 'Данные',
    'stepVerify': 'Подтверждение',
    'stepEnterApp': 'Войти\nв приложение',
    'phoneExistsTitle': 'Номер уже зарегистрирован',
    'phoneExistsBody':
        'Номер {phone} уже зарегистрирован.\n\nВойдите с этим номером.',
    'cancelShort': 'Отмена',
    'socialComingSoon': 'Вход через {name} скоро появится',
    'telegramConnecting': 'Подключение...',
    'telegramConnectingHint': 'Открываем Telegram',
    'telegramWaitingTitle': 'Ожидание Telegram',
    'telegramWaitingHint':
        'Отправьте номер телефона в Telegram и нажмите кнопку возврата в приложение',
    'telegramOpenAgain': 'Открыть Telegram снова',
    'telegramRetry': 'Попробовать снова',
    'telegramBackToLogin': 'Вернуться к входу',
    'telegramSessionExpired': 'Время истекло. Попробуйте снова.',
    'tgConnectTitle': 'Подключить Telegram',
    'tgConnectSubtitle':
        'Подключите аккаунт, чтобы получать уведомления через Telegram',
    'tgConnectStep1': 'Откроется Telegram и наш бот',
    'tgConnectStep2': 'Нажмите «Start» в Telegram',
    'tgConnectStep3': 'Ваш аккаунт подключится автоматически',
    'tgConnectOpen': 'Открыть Telegram',
    'tgConnectWaitingTitle': 'Подтвердите в Telegram',
    'tgConnectWaitingHint':
        'Нажмите «Start» в Telegram. После подключения вы вернётесь автоматически.',
    'tgConnectSuccessTitle': 'Telegram подключён!',
    'tgConnectSuccessHint':
        'Теперь вы будете получать важные уведомления в Telegram.',
    'tgConnectErrorTitle': 'Не удалось подключить',
    'tgConnectErrorHint':
        'Возможно, этот аккаунт Telegram уже привязан к другому пользователю. Попробуйте снова.',
    'loginInfoPrefix': 'Если у вас нет аккаунта, ',
    'loginInfoAction': 'Создайте аккаунт',
    'loginInfoSuffix': '',
    'tapMapToSelect': 'Нажмите на карту, чтобы выбрать местоположение',
    'locationPermDenied':
        'Доступ к местоположению запрещён. Откройте настройки.',
    'locationError': 'Не удалось определить местоположение',
    'tutorialStep1Title': 'Добавьте продукт',
    'tutorialStep1Desc': 'Введите тип производимого продукта',
    'tutorialStep2Title': 'Добавьте сырьё',
    'tutorialStep2Desc': 'Введите ингредиенты для рецепта',
    'tutorialStep3Title': 'Создайте расчёт',
    'tutorialStep3Desc': 'Укажите количество сырья на 1 продукт',
    'tutorialGoAction': 'Перейти',
    'tutorialSkip': 'Пропустить',
    'tutorialStep4Title': 'Запишите расход',
    'tutorialStep4Desc': 'Введите сколько продуктов выпущено сегодня',
    'tutorialGoSetup': 'Нажмите кнопку настройки',
    'tutorialGoSetupSub': 'Настройте продукты, сырьё и расчёты',
    'tutorialTapAdd': 'Нажмите кнопку добавить',
    'tutorialProductIncomeTitle': 'Приход продукта',
    'tutorialProductIncomeDesc':
        'Запишите сегодняшний выпуск продукции через эту кнопку',
    'tutorialOpenCardTitle': 'Откройте раздел',
    'tutorialOpenCardDesc': 'Нажмите на эту карточку, чтобы войти в настройки',
    'tutorialSettingsHintTitle': 'Сначала настройте',
    'tutorialSettingsHintMessage':
        'Добавьте продукты и сырьё — приложение само посчитает себестоимость и прибыль.',
    'createBusiness': 'Создать бизнес',
    'businessTypeStep': 'Категория',
    'businessDetailsStep': 'Информация',
    'businessLocationStep': 'Локация',
    'selectBusinessType': 'Выберите тип бизнеса',
    'selectBusinessTypeDesc':
        'Выберите подходящую категорию — интерфейс адаптируется',
    'businessDetailsTitle': 'О бизнесе',
    'businessDetailsDesc': 'Введите основные данные вашего бизнеса',
    'businessName': 'Название бизнеса',
    'businessDescHint': 'Краткое описание (необязательно)',
    'description': 'Описание',
    'address': 'Адрес',
    'businessLocationTitle': 'Местоположение',
    'businessLocationDesc':
        'Сохраните GPS-координаты или введите адрес вручную',
    'useGpsLocation': 'Определить по GPS',
    'fetchingLocation': 'Определение местоположения...',
    'locationSaved': 'Местоположение сохранено',
    'orManualAddress': 'или введите вручную',
    'addressHint': 'Например: г. Ташкент, ул. Амира Темура, 1',
    'locationOptionalNote':
        'Местоположение необязательно. Можно добавить позже.',
    'businessCreated': 'Бизнес создан! 🎉',
    'businessCreatedDesc': '{name} успешно создан.',
    'startWorking': 'Начать работу',
    'fieldRequired': 'Это поле обязательно',
    'continueWizard': 'Продолжить',
    'customBusinessTypeInfo': 'Укажите тип бизнеса — мы это учтём',
    'customBusinessTypeHint': 'Например: Выпечка, Лимонады...',
    'businessNameHint': 'Например: Центральная пекарня',
    'businessNameRequired': 'Введите название бизнеса',
    'businessNameMinLength': 'Минимум 2 символа',
    'selectCurrency': 'Валюта',
    'selectCurrencyDesc': 'Валюта для отчётов и цен',
    'gpsAutoDetectSubtitle': 'Автоматически определить текущее местоположение',
    'orDivider': 'или',
    'manualAddressLabel': 'Введите адрес вручную',
    'createBusinessSubmit': 'Создать бизнес',
    // ── Employees ──
    'employeesTitle': 'Сотрудники',
    'employeesMenuDesc': 'Сотрудники и их права',
    'addEmployee': 'Добавить сотрудника',
    'employeeNameLabel': 'Имя сотрудника',
    'employeePhoneLabel': 'Номер телефона',
    'employeePasswordLabel': 'Пароль',
    'employeesEmptyTitle': 'Сотрудников пока нет',
    'employeesEmptyDesc': 'Добавьте первого сотрудника и настройте его права',
    'employeeSeatActive': 'Активно',
    'employeeSeatPastDue': 'Требуется оплата',
    'employeeSeatRenews': 'Продление: {date}',
    'employeeFreeSlotsLeft': 'Бесплатных мест: осталось {n}',
    'employeeNoFreeSlots': 'Бесплатные места закончились',
    'employeeFridayDiscount': 'Пятничная скидка −{percent}%',
    'employeeConfirmTitle': 'Подтвердите код',
    'employeeConfirmSentTo': 'На номер {phone} отправлен 4-значный код',
    'employeeCodeLabel': 'Код подтверждения',
    'employeeConfirmBtn': 'Подтвердить',
    'employeeCreatedMsg': 'Сотрудник успешно добавлен',
    'employeeRemoveTitle': 'Удалить сотрудника',
    'employeeRemoveConfirm':
        'Этот сотрудник не сможет войти в бизнес. Продолжить?',
    'employeeRemovedMsg': 'Сотрудник удалён',
    'employeePermsTitle': 'Права доступа',
    'employeePermsDesc': 'Выберите, какими разделами может управлять сотрудник',
    'employeePermsSaved': 'Права сохранены',
    'employeeSaveBtn': 'Сохранить',
    'employeeContinueBtn': 'Продолжить',
    'permViewReports': 'Отчёты',
    'permManageProducts': 'Продукты',
    'permManageRecipes': 'Рецепты',
    'permManageProduction': 'Производство',
    'permManageExpenses': 'Расходы',
    'permManageSales': 'Продажи / Возврат',
    'languageSelectTitle': 'Выберите язык',
    'languageSelectSubtitle':
        '7 языков — английский, узбекский (латиница и кириллица), русский, казахский, киргизский и турецкий',
    'onboardingContinue': 'Продолжить',
    'authErrorGoogleNoToken':
        'Не удалось войти через Google. Попробуйте снова.',
    'authErrorAppleNoToken': 'Не удалось войти через Apple. Попробуйте снова.',
    'authErrorGoogleUnsupported':
        'Вход через Google не поддерживается на этом устройстве.',
  };

  static const _kk = {
    'inventorySave': 'Сақтау',
    'inventoryAuto': 'Автоматты',
    'ratingYourPlace': 'Сіздің орныңыз',
    'ratingLeaderNow': 'Сіз көшбасшысыз! Орныңызды сақтаңыз',
    'ratingToNext': '{place}-орынға шығу үшін тағы {n} ұпай',
    'ratingWouldBe': 'Аккаунт расталса, қазір {place}-орында болар едіңіз',
    'ratingNotListedShort':
        'Рейтингте тек расталған бизнестер көрінеді. Ұпайларыңыз жиналып жатыр.',
    'ratingLeaders': 'Көшбасшылар',
    'ratingBusinessesCount': '{n} бизнес',
    'ratingPlaceLabel': 'Орын',
    'ratingPointsLabel': 'Ұпай',
    'ratingPreviewTitle': 'Рейтингте осылай көрінесіз',
    'ratingExtraInfo': 'Қосымша ақпарат',
    'ratingPhoneMissingTitle': 'Телефон нөмірі қосылмаған',
    'ratingPhoneMissingBody':
        'Сіз телефон нөмірімен емес, email арқылы тіркелгенсіз. Рейтингте нөмір көрінуі үшін профиліңізге телефон нөміріңізді қосыңыз.',
    'ratingPhoneLink': 'Нөмір қосу',
    'linkPhoneAction': 'Қосу',
    'linkPhoneTitle': 'Телефон нөмірін қосу',
    'linkPhoneNewTitle': 'Телефон нөміріңіз',
    'linkPhoneSubtitle':
        'Нөміріңізге растау коды жіберіледі. Кейін осы нөмірмен де кіре аласыз.',
    'linkPhoneSuccess': 'Телефон нөмірі қосылды.',
    'imagePick': 'Сурет таңдау',
    'imageChange': 'Суретті ауыстыру',
    'imageRemove': 'Суретті өшіру',
    'ratingTitle': 'Рейтинг',
    'ratingPoints': 'ұпай',
    'ratingMyRank': '{total} бизнестің ішінде {rank}-орын',
    'ratingPlace': '{rank}-орын',
    'ratingHistory': 'Ұпай тарихы',
    'ratingRules': 'Рейтинг шарттары',
    'ratingSettings': 'Рейтинг баптаулары',
    'ratingEmpty': 'Рейтингте әзірге бизнес жоқ',
    'ratingYou': 'сіз',
    'ratingReasonProduction': 'Өнім шығарған күн үшін',
    'ratingReasonSetup': 'Баптауларды толық орнатқаны үшін',
    'ratingReasonOther': 'Бонус ұпай',
    'ratingAwardTitle': 'Ұпай қосылды!',
    'ratingAwardTotal': 'Барлығы: {n} ұпай',
    'ratingAwardOk': 'Керемет!',
    'ratingRulesIntro': 'Ұпай қалай жиналады?',
    'ratingRuleProductionTitle': 'Күн сайын өнім шығару',
    'ratingRuleProductionDesc':
        'Өнім шығуын енгізген әр күн үшін — күніне бір рет.',
    'ratingRuleSetupTitle': 'Баптауларды толық орнату',
    'ratingRuleSetupDesc': 'Өнім, шикізат және рецептті енгізгенде — бір рет.',
    'ratingRulesNoteTitle': 'Маңызды',
    'ratingRulesNote3':
        'Ұпай тең болса, ертерек қосылған бизнес жоғары тұрады.',
    'ratingRulesNote4': '1, 2 және 3-орындар бөлек белгіленеді.',
    'ratingSettingsAuto':
        'Бизнес атауы, суреті және ұпайы рейтингте автоматты көрінеді. Төменде тағы не көрінетінін таңдаңыз.',
    'ratingBusinessPhoto': 'Бизнес суреті',
    'ratingShowPhone': 'Телефон нөмірі көрінсін',
    'ratingShowProducts': 'Өнімдер көрінсін',
    'ratingShowProductsHint':
        'Өнім түрлері суретімен көрінеді. Суреттерді Баптаулар → Өнімдер бөлімінде қосыңыз.',
    'ratingShowLocation': 'Орналасқан жері көрінсін',
    'ratingLocationDetect': 'Анықтау',
    'ratingLocationUpdate': 'Жаңарту',
    'ratingLocationNone': 'Орналасқан жер әлі анықталмаған',
    'ratingSettingsSaved': 'Баптаулар сақталды',
    'ratingCall': 'Қоңырау шалу',
    'ratingOpenMap': 'Картада',
    'ratingProducts': 'Өнімдер',
    'ratingNoExtraInfo': 'Бизнес қосымша ақпарат бөліспеген.',
    'ratingHistoryEmpty': 'Әзірге ұпай жоқ',
    'ratingNotListedTitle': 'Сіз әлі рейтингте жоқсыз',
    'ratingNotListedBody':
        'Рейтингте тек расталған бизнестер көрінеді. Ұпайларыңыз бәрібір жиналады — аккаунтыңыз расталғаннан кейін бірден өз орныңызды аласыз.',
    'ratingEmptyHint': 'Мұнда расталған бизнестер көрінеді.',
    'ratingReasonVerified': 'Аккаунт расталғаны үшін',
    'ratingRuleVerifiedTitle': 'Расталған аккаунт',
    'ratingRuleVerifiedDesc': 'Аккаунтыңыз расталғанда — әр кезең үшін.',
    'ratingRulesNote1': 'Рейтингте тек расталған бизнестер көрінеді.',
    'ratingRulesNote2':
        'Ұпай барлық бизнестерге жиналады — расталғаннан кейін жинаған ұпайларыңызбен рейтингке шығасыз.',
    'ratingTotalPoints': 'Барлық ұпай',
    'inventoryTitle': 'Шикізат қоймасы',
    'inventoryTotalValue': 'Қоймадағы құн',
    'inventoryLowCount': '{n} аз қалды',
    'inventoryEmptyTitle': 'Қойма әзірге бос',
    'inventoryEmptySubtitle':
        'Шикізат сатып алғанда кіріс жасаңыз — қалдық пен баға өзі есептеледі',
    'inventoryRestock': 'Кіріс',
    'inventoryRestockTitle': 'Шикізат кірісі',
    'inventoryHistory': 'Кіріс тарихы',
    'inventoryLow': 'Аз қалды',
    'inventoryOut': 'Таусылды',
    'inventoryDaysLeft': '~{n} күнге жетеді',
    'inventoryStock': 'Қалдық',
    'inventoryUnitPrice': 'Бірлік бағасы',
    'inventoryValue': 'Құны',
    'inventoryCount': 'Санау',
    'inventoryCountHint': 'Қоймада шын мәнінде қанша бар?',
    'inventoryCountSaved': 'Қалдық жаңартылды',
    'inventoryMinStock': 'Ескерту шегі',
    'inventoryMinStockAuto': 'Автоматты — 2 күнге жетпесе',
    'inventoryNewIngredient': 'Жаңа шикізат',
    'inventoryQuantity': 'Мөлшері',
    'inventoryTotalAmount': 'Жалпы сома',
    'inventoryCashNote': 'Сома кассаға шығыс болып жазылады',
    'inventoryRestockSaved': 'Кіріс сақталды',
    'inventorySearchHint': 'Шикізат немесе ескертпе',
    'inventoryTypeAll': 'Барлығы',
    'inventoryTypeConsumption': 'Шығын',
    'inventoryHistoryEmpty': 'Ештеңе табылмады',
    'inventoryDeleteTitle': 'Кірісті өшіресіз бе?',
    'inventoryDeleteBody': 'Қойма қалдығы мен кассадағы шығыс та жойылады.',
    'inventoryLowBanner': 'Аз қалды: {names}',
    'inventoryRemaining': 'Қалдық: {v}',
    'inventoryDate': 'Күні',
    'inventoryToday': 'Бүгін',
    'inventoryPickIngredient': 'Шикізатты таңдаңыз',
    'inventoryValidation': 'Мөлшер мен соманы енгізіңіз',
    'recipeKindPickTitle': 'Қандай есептеу жасаймыз?',
    'recipeKindSingleTitle': 'Бір өнім',
    'recipeKindSingleSubtitle': '1 партиядан бір ғана өнім шығады',
    'recipeKindMixTitle': 'Аралас партия',
    'recipeKindMixSubtitle': '1 партиядан бірнеше өнім шығады',
    'recipeSectionSingle': 'Өнім рецептері',
    'recipeSectionMix': 'Аралас партиялар',
    'mixCreateTitle': 'Аралас партия',
    'mixEditTitle': 'Аралас партияны өңдеу',
    'mixProductsTitle': 'Қандай өнімдер шығады?',
    'mixProductsHint': 'Кемінде 2. Өз рецепті бар өнімдерді де қосуға болады.',
    'mixUnitTitle': 'Партия бірлігі',
    'mixCopyFrom': 'Рецептен алу:',
    'mixCopyConfirmTitle': 'Шикізат ауыстырылсын ба?',
    'mixCopyConfirmAction': 'Ауыстыру',
    'mixValidationProducts': 'Кемінде 2 өнім қосыңыз',
    'mixNameLabel': 'Атауы',
    'mixNameHint': 'Мысалы: Қарапайым қамыр',
    'mixUnitCostTitle': '1 дана өзіндік құны (сату құнына қарай)',
    'recipeOutputsAddCount': 'Қосу ({n})',
    'mixCopyConfirmBody': 'Ағымдағы тізім «{name}» шикізатымен ауыстырылады.',
    'mixBatchCost': '1 {unit} шығыны',
    'productionOutRecipeLabel': 'Не дайындалды?',
    'productionOutNoRecipes':
        'Әзірге есептеу жоқ. Алдымен «Есептеу» бөлімінде рецепт жасаңыз.',
    'productionOutItemsTitle': 'Не шықты?',
    'productionOutItemsHint':
        'Әдеттегі бөлуден толтырылды. Бүгін басқаша болса — санын өзгертіңіз.',
    'productionOutItemsReset': 'Әдеттегідей',
    'productionSettingsTitle': 'Шығару баптаулары',
    'productionSettingWithoutRecipe': 'Рецептсіз өнімдер',
    'productionSettingWithoutRecipeDesc':
        'Рецепті жоқ өнімді де шығару — тек саны енгізіледі',
    'productionOutQtyTitle': 'Қанша шықты?',
    'productionOutEnableWithoutRecipe': 'Рецептсіз енгізуді қосу',
    'productionOutItemsEmpty': 'Кемінде бір өнімнің санын енгізіңіз',
    'productionOutTotalPieces': 'Барлығы шықты',
    'productionOutSaveChanges': 'Өзгерістерді сақтау',
    'productionEditTitle': 'Шығарылымды өңдеу',
    'productionDetailProducts': 'Өнімдер бойынша',
    'recipeOutputsAdd': 'Тағы өнім қосу',
    'recipeOutputsAddHint': 'Бір партиядан бірнеше өнім шықса',
    'recipeOutputsMultiHint':
        'Бұл әдеттегі бөлу — шығарылымды енгізгенде өзгертуге болады. Шығын өнімдерге сату құнына қарай бөлінеді.',
    'recipeOutputsPickTitle': 'Тағы қандай өнім шығады?',
    'recipeOutputsPickEmpty':
        'Қосуға бос өнім жоқ. Алдымен «Өнімдер» бөлімінде жаңа өнім жасаңыз.',
    'shopAddressLoading': "Мекенжай анықталуда…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "Бизнесіңіздің атауы қандай?",
    'shopOptional': "міндетті емес",
    'shopMyLocation': "Қазіргі орным",
    'shopPickOnMap': "Картадан",
    'shopConfirmLocation': "Осы орынды таңдау",
    'shopMoveMapHint': "Картаны жылжытыңыз — белгі нақты орынға түссін",
    'shopLocationChange': "Өзгерту",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Телефон нөміріңіз",
    'authPasswordTitle': "Құпиясөзді енгізіңіз",
    'authLoginWithCode': "Құпиясөзді ұмыттыңыз ба? SMS кодпен кіріңіз",
    'authCodeTitle': "SMS кодты енгізіңіз",
    'authCodeSentTo': "{phone} нөміріне 4 таңбалы код жіберілді",
    'authChangeNumber': "Нөмірді өзгерту",
    'authSetPasswordSubtitle':
        "Келесі жолы жылдам кіру үшін құпиясөз орнатыңыз. Мұны кейін де жасауға болады.",
    'authRepeatPassword': "Құпиясөзді қайталаңыз",
    'authPasswordsMismatch': "Құпиясөздер сәйкес емес",
    'authSave': "Сақтау",
    'authLater': "Кейінірек",
    'ob1a': "Наубайхана, самсахана, шашлықхана және басқалар",
    'ob1b': "Бірнеше бизнес бір қосымшада",
    'ob1c': "Қызметкерлермен бірге жұмыс",
    'ob2a': "Рецепт бойынша өзіндік құн — автоматты",
    'ob2b': "Әр өнімнің нақты пайдасы",
    'ob2c': "Шикізат шығынын есепке алу",
    'ob3a': "Күнделікті өндіріс пен сату",
    'ob3b': "Касса: кіріс пен шығыс",
    'ob3c': "Тапсырыстар мен дүкендерді бақылау",
    'changePasswordTitle': "Құпия сөзді өзгерту",
    'changePasswordMenuDesc': "Кіру құпия сөзін жаңарту",
    'setPasswordTitle': "Құпия сөз орнату",
    'setPasswordHint':
        "Жүйеге кірдіңіз. Енді жаңа құпия сөз орнатыңыз — келесі жолы сонымен кіресіз.",
    'currentPasswordHint': "Ағымдағы құпия сөз",
    'passwordChangedSuccess': "Құпия сөз өзгертілді",
    'passwordMinHint': "Кемінде 8 таңба",
    'statsChartTitle': "Соңғы 30 күн",
    'statsIncome': "Табыс",
    'statsExpense': "Шығыс",
    'statsProfit': "Пайда",
    'statsTotalsTitle': "Жиыны",
    'statsIngredientCost': "Шикізат",
    'statsExternalExpenses': "Басқа шығыстар",
    'statsEmptyDesc':
        "Шығарылым мен шығыс енгізілгеннен кейін мұнда график шығады",
    'statsTrueCostTitle': "Өнімнің нақты өзіндік құны",
    'statsTrueCostInfoTitle': "Нақты өзіндік құн дегеніміз не?",
    'statsTrueCostInfoBody':
        "Есептеу бетіндегі өзіндік құн тек шикізат бойынша есептеледі. Бірақ өнім жалдау, отын, жалақы сияқты басқа шығыстарды да көтереді.\n\nНақты өзіндік құн — шикізат үстіне сол шығыстардың өнімге тиесілі үлесі қосылғаны.\n\nБөлу табыс үлесі бойынша: көбірек ақша әкелген өнім көбірек шығыс көтереді. Мысалы, басқа шығыс 300 000 сом болса және самса жалпы табыстың 2/3 бөлігін берсе, оған 200 000 сом тиеді.\n\nСату бағасын осы сомадан жоғары қойыңыз — әйтпесе өнім зиян әкеледі.",
    'notificationsTitle': "Хабарламалар",
    'notificationsMenuDesc': "Хабарлар мен еске салулар",
    'notificationsEmptyTitle': "Хабарлама жоқ",
    'notificationsEmptyDesc': "Жаңа хабарлар осында көрінеді",
    'notificationsMarkAllRead': "Барлығын оқылды деп белгілеу",
    'notificationsAllRead': "Барлығы оқылды деп белгіленді",
    'notificationsDeleted': "Хабарлама өшірілді",
    'notificationsSettings': "Хабарлама параметрлері",
    'notifPrefAll': "Барлық хабарламалар",
    'notifPrefAllDesc':
        "Күнделікті тілек пен тапсырыс еске салуларын басқарады",
    'notifPrefsNote':
        "Өшірілсе күнделікті тілек пен тапсырыс еске салулары келмейді. Қызметкер қосу және жүйелік хабарлар маңызды — олар бәрібір жеткізіледі.",
    'ordersNewTitle': 'Жаңа тапсырыс',
    'ordersEditTitle': 'Тапсырысты өңдеу',
    'ordersDetailTitle': 'Тапсырыс',
    'ordersTabToday': 'Бүгін',
    'ordersTabTomorrow': 'Ертең',
    'ordersTabAll': 'Барлығы',
    'ordersFilterAll': 'Барлығы',
    'ordersStatusActive': 'Белсенді',
    'ordersStatusDelivered': 'Табысталды',
    'ordersStatusCancelled': 'Бас тартылған',
    'ordersEmpty': 'Тапсырыстар жоқ',
    'ordersEmptyDesc':
        'Алғашқы тапсырысты жасаңыз — клиент пен өнімдерді енгізіңіз',
    'ordersPaid': 'Төленді',
    'ordersUnpaid': 'Төленбеген',
    'ordersPartiallyPaid': 'Аванс {paid} · Қалдық {remaining}',
    'ordersDeliverAction': 'Табысталды',
    'ordersDeliverTitle': 'Тапсырысты табыстау',
    'ordersRemainingLabel': 'Қалдық',
    'ordersPaymentNowLabel': 'Қазір алынған төлем',
    'ordersFillAll': 'Барлығын',
    'ordersPayLater': 'Кейін төлейді',
    'ordersPayLaterHint': 'Төлемсіз табысталады — қалдығы кейін төленеді',
    'ordersDeliverConfirm': 'Табысталды',
    'ordersDelivered': 'Тапсырыс табысталды',
    'ordersSelectCustomerRequired': 'Клиентті таңдаңыз',
    'ordersPaymentAdded': 'Төлем қосылды',
    'ordersDeliveredAt': 'Табысталған уақыты',
    'ordersAddPayment': 'Төлем қосу',
    'ordersPaymentAmountLabel': 'Төлем сомасы',
    'ordersPaymentDateLabel': 'Төлем уақыты',
    'ordersPaymentNoteLabel': 'Түсініктеме',
    'ordersPaymentExceeds': 'Төлем қалдықтан аспауы керек',
    'ordersPaymentsTitle': 'Төлемдер',
    'ordersNoPayments': 'Әзірге төлем жоқ',
    'ordersItemsTitle': 'Өнімдер',
    'ordersProductLabel': 'Өнім',
    'ordersAddItem': 'Өнім қосу',
    'ordersNoProducts': 'Алдымен Баптау бөлімінен өнім қосыңыз',
    'ordersUnitPriceLabel': 'Бірлік бағасы',
    'ordersCustomerTitle': 'Клиент',
    'ordersExistingCustomer': 'Бар клиент',
    'ordersNewCustomer': 'Жаңа клиент',
    'ordersSelectCustomer': 'Клиентті таңдаңыз',
    'ordersSearchCustomer': 'Аты немесе телефон...',
    'ordersNoCustomers': 'Клиент табылмады',
    'ordersCustomerNameLabel': 'Аты',
    'ordersDeliveryTitle': 'Табыстау',
    'ordersDeliveryDateLabel': 'Күні',
    'ordersDeliveryTimeLabel': 'Уақыты',
    'ordersOtherDate': 'Басқа күн',
    'ordersAdvanceLabel': 'Аванс (алдын ала төлем)',
    'ordersAdvanceExceeds': 'Аванс жалпы сомадан аспауы керек',
    'ordersRemainingAfterAdvance': 'Табыстауда қалады',
    'ordersTotalBelowPaid':
        'Жалпы сома төленген сомадан ({paid}) аз болмауы керек',
    'ordersNoteLabel': 'Түсініктеме',
    'ordersNotePlaceholder': 'Мысалы: тойға, таңертеңге дайын болсын',
    'ordersCreated': 'Тапсырыс жасалды',
    'ordersUpdated': 'Тапсырыс жаңартылды',
    'ordersCancelOrder': 'Бас тарту',
    'ordersCancelTitle': 'Тапсырыстан бас тартасыз ба?',
    'ordersCancelDescription':
        'Тапсырыс бас тартылған күйге өтеді және оны қайта белсендіру мүмкін емес.',
    'ordersCancelledToast': 'Тапсырыстан бас тартылды',
    'ordersDeleteDescription':
        'Тапсырыс біржола жойылады. Бұл әрекетті кері қайтару мүмкін емес.',
    'ordersDeletedToast': 'Тапсырыс жойылды',
    'ordersNotFound': 'Тапсырыс табылмады',
    'ordersSummaryPaid': 'Төленді',
    'ordersNotActiveEdit': 'Тек белсенді тапсырысты өңдеуге болады',
    'ordersCreate': 'Жаңа тапсырыс',
    'ordersTotalLabel': 'Жиыны',
    'ordersLoadMore': 'Көбірек жүктеу',
    'customersTitle': 'Клиенттер',
    'customersNewTitle': 'Жаңа клиент',
    'customersEditTitle': 'Клиентті өңдеу',
    'customersDetailTitle': 'Клиент',
    'customersEmpty': 'Клиенттер жоқ',
    'customersEmptyDesc': 'Алғашқы клиентіңізді қосыңыз',
    'customersCreated': 'Клиент қосылды',
    'customersUpdated': 'Клиент жаңартылды',
    'customersDeleted': 'Клиент жойылды',
    'customersDeleteTitle': 'Клиент жойылсын ба?',
    'customersDeleteConfirm': 'Клиент толығымен жойылады. Жалғастырасыз ба?',
    'customersNoteLabel': 'Ескертпе',
    'customersNameLabel': 'Аты',
    'customersOrdersHistory': 'Тапсырыс тарихы',
    'customersSearchHint': 'Аты немесе телефон бойынша іздеу',
    'customersCreateOrder': 'Тапсырыстар жасау',
    'customersNotFound': 'Клиент табылмады',
    'permManageOrders': 'Тапсырыстар',
    'permManageOrdersDesc': 'Клиенттер мен тапсырыстарды басқару',
    'noPermissionTitle': 'Рұқсат жоқ',
    'featureNotEnabledTitle': 'Бөлім қосылмаған',
    'featureNotEnabledDesc': 'Бұл бөлім аккаунтыңызда әзірге қосылмаған.',
    'telegramLinkPromptTitle': 'Telegram-ды қосыңыз',
    'telegramLinkPromptDesc':
        'Маңызды хабарламаларды уақытында алу үшін және қажет болғанда сізбен байланыса алуымыз үшін Telegram аккаунтыңызды қосыңыз.',
    'telegramLinkPromptAction': 'Қосу',
    'noPermissionDesc': 'Бұл бөлімге рұқсат жоқ',
    'quantityLabel': 'San',

    'devicesTitle': 'Құрылғылар',
    'devicesMenuDesc': 'Белсенді сессиялар',
    'devicesEmptyTitle': 'Құрылғылар жоқ',
    'devicesEmptyDesc': 'Белсенді сессиялар осында көрінеді',
    'deviceCurrent': 'Ағымдағы',
    'deviceLastActive': 'Соңғы белсенділік',
    'deviceUnknown': 'Белгісіз құрылғы',
    'deviceRevoke': 'Шығу',
    'deviceRevokeTitle': 'Құрылғыдан шығу',
    'deviceRevokeConfirm': 'Бұл құрылғы сессиясы аяқталады.',
    'deviceRevokeCurrentConfirm':
        'Бұл ағымдағы құрылғы. Шықсаңыз, жүйеден шығасыз.',
    'deviceRevokedMsg': 'Құрылғы шығарылды',
    'deviceRevokeFailed': 'Шығару мүмкін болмады',
    'copyAction': 'Көшіру',
    'copiedMsg': 'Көшірілді',
    'hello': 'Сәлем',
    'defaultUser': 'Пайдаланушы',
    'bakery': 'Бизнес',
    'bakeries': 'Бизнестер',
    'selectBusiness': 'Бизнес таңдаңыз',
    'selectBusinessSubtitle': 'Басқарғыңыз келген бизнесті таңдаңыз',
    'noBusiness': 'Бизнес жоқ',
    'createFirstBusiness':
        'Алғашқы бизнесіңізді жасаңыз\nжәне басқаруды бастаңыз',
    'addBusiness': 'Жаңа бизнес қосу',
    'shopSettingsTitle': 'Бизнес баптаулары',
    'shopNameLabel': 'Бизнес атауы',
    'shopNameHint': 'Мысалы: Нан дүкенім',
    'shopAddressLabel': 'Мекенжай',
    'shopAddressHint': 'Мысалы: Ташкент, Чиланзар',
    'shopUpdateSuccess': 'Бизнес жаңартылды',
    'shopDeleteButton': 'Бизнесті жою',
    'shopDeleteTitle': 'Бизнесті жою',
    'shopDeleteMessage':
        '«{name}» бизнесін жоюды қалайсыз ба? Бұл әрекетті қайтару мүмкін емес.',
    'shopDeleteSuccess': 'Бизнес жойылды',
    'manage': 'Басқару',
    'todayProfit': 'Бүгінгі пайда',
    'todayLoss': 'Бүгінгі шығын',
    'netRevenue': 'Түсім',
    'expense': 'Шығын',
    'baked': 'Пісірілген',
    'sack': 'Қап',
    'sold': 'Сатылған',
    'returned': 'Қайтарылған',
    'pcs': 'дана',
    'sacks': 'қап',
    'noBreadToday': 'Бүгін нан әлі пісірілмеді',
    'income': 'Табыс',
    'profit': 'Пайда',
    'productOut': 'Өнім шығарылды',
    'productReturned': 'Өнім қайтарылды',
    'dashboardKpiOutput': 'Өнім шығымы',
    'dashboardKpiBatch': 'Топтам',
    'dashboardKpiSold': 'Сатылған',
    'dashboardKpiReturned': 'Қайтарылған',
    'dashboardCarouselEmptyTitle': 'Бүгін өнім жасалмаған',
    'dashboardCarouselEmptySubtitle':
        'Жаңа партия жасағаннан кейін мұнда жалпы өндіріс көрінеді',
    'productDetailProduced': 'Жалпы жасалды',
    'productDetailReturnedQty': 'Қайтарылған мөлшер',
    'productDetailNetQty': 'Таза мөлшер',
    'productDetailGross': 'Жалпы сома',
    'productDetailReturnsAmount': 'Қайтарылған сома',
    'productDetailNetAmount': 'Таза табыс',
    'productDetailBatchesTitle': 'ПАРТИЯЛАР',
    'productDetailReturnedSuffix': 'Қайтарылды:',
    'dashboardEmptyOutput': 'Шығыс тіркелмеген',
    'dashboardSectionOutput': 'Бүгінгі шығыстар',
    'dashboardTabOutput': 'Өнім шығысы',
    'dashboardTabExpense': 'Сыртқы шығын',
    'dashboardEmptyExpense': 'Шығын тіркелмеген',
    'dashboardBatchUnitGeneric': 'партия',
    'currency': 'сом',
    'home': 'Басты',
    'cashRegister': 'Сыртқы шығын',
    'cashbox': 'Касса',
    'forgotPassword': 'Құпия сөзді ұмыттыңыз ба?',
    'forgotPasswordTitle': 'Құпия сөзді қалпына келтіру',
    'changePhoneTitle': 'Телефон нөмірін өзгерту',
    'changePhoneAction': 'Өзгерту',
    'changePhoneCurrent': 'Ағымдағы нөмір',
    'changePhoneNewTitle': 'Жаңа нөмір',
    'changePhoneNewSubtitle': 'Жаңа нөмірге растау коды жіберіледі.',
    'changePhoneCodeTitle': 'Нөмірді растаңыз',
    'changePhoneSendCode': 'Код жіберу',
    'changePhoneConfirm': 'Растау және сақтау',
    'changePhoneNotice': 'Код расталмайынша, ескі нөміріңіз өзгермейді.',
    'changePhoneSuccess': 'Телефон нөмірі өзгертілді.',
    'updateAvailableTitle': 'Жаңарту бар',
    'updateAvailableMessage':
        'Қолданбаның жаңа нұсқасы шықты. Қазір жаңартасыз ба?',
    'updateAvailableMessageVersion':
        'Қолданбаның жаңа нұсқасы шықты — {version}. Қазір жаңартасыз ба?',
    'updateNow': 'Жаңарту',
    'updateLater': 'Кейінірек',
    'forgotPasswordPhoneTitle': 'Телефон нөміріңіз',
    'forgotPasswordPhoneSubtitle':
        'Тіркелген нөміріңізді енгізіңіз — SMS арқылы код жібереміз.',
    'forgotPasswordCodeTitle': 'Растау коды',
    'forgotPasswordNewTitle': 'Жаңа құпия сөз',
    'forgotPasswordNewSubtitle':
        'Кемінде 8 таңбадан тұратын жаңа құпия сөз ойлап табыңыз.',
    'forgotPasswordSendCode': 'Код жіберу',
    'forgotPasswordSave': 'Сақтап кіру',
    'newPasswordHint': 'Жаңа құпия сөз',
    'dashboardProductCost': 'Өнім шығыны',
    'yearly': 'Жылдық',
    'cashFilterClear': 'Сүзгіні тазалау',
    'cashEntryDetail': 'Жазба',
    'cashEdit': 'Өңдеу',
    'cashSaveChanges': 'Өзгерістерді сақтау',
    'cashFilterTitle': 'Кезеңді таңдаңыз',
    'cashFilterApply': 'Қолдану',
    'cashCategoryRename': 'Атын өзгерту',
    'cashCategoryDeleteTitle': 'Санат жойылсын ба?',
    'cashCategoryInUse': 'Бұл санат жазбаларда қолданылған',
    'cashCreateIncomeSubtitle':
        'Түрін таңдап, соманы енгізіңіз — жылдам әрі түсінікті.',
    'cashNetResult': 'Таза нәтиже',
    'cashProfit': 'Пайда',
    'cashLoss': 'Шығын',
    'cashIncome': 'Кіріс',
    'cashExpense': 'Шығыс',
    'cashSettingsTitle': 'Касса параметрлері',
    'cashSettingsSubtitle':
        'Басты беттегі операциялар кассаға көшірілсін бе — өзіңіз шешесіз.',
    'cashSettingTrackProduction': 'Өнім шығысы кассаға түссін',
    'cashSettingTrackProductionDesc':
        'Күндік түсім кіріс, шикізат құны шығыс болып жазылады',
    'cashSettingTrackReturns': 'Қайтарым кассаға түссін',
    'cashSettingTrackReturnsDesc':
        'Қайтарылған өнім сомасы шығыс болып жазылады',
    'cashAutoEntryHint':
        'Бұл жазба басты беттен алынған — соны жерден өзгертіңіз',
    'cashCreateIncomeTitle': 'Кіріс қосу',
    'cashCreateExpenseTitle': 'Шығыс қосу',
    'cashDescriptionHint': 'Қосымша түсініктеме',
    'cashEmptyTitle': 'Бұл кезеңде қозғалыс жоқ',
    'cashEmptyMessage': 'Кіріс не шығыс қосыңыз — нәтиже осында көрінеді',
    'cashDeleteTitle': 'Жазба жойылсын ба?',
    'cashDeleteMessage': 'Бұл әрекетті қайтару мүмкін емес.',
    'cashNet': 'Таза нәтиже',
    'statistics': 'Статистика',
    'orders': 'Тапсырыстар',
    'ordersComingSoon': 'Жақында',
    'ordersComingSoonDesc':
        'Тапсырыстар бөлімі әзірленуде.\nЖақын арада дайын болады!',
    'charts': 'Графиктер',
    'chartsScreenTitle': 'Толық графиктер',
    'chartRevenue': 'Табыс бөлінісі',
    'chartProduction': 'Өндіріс',
    'chartExpenses': 'Шығын бөлінісі',
    'chartProfitTrend': 'Пайда трендi',
    'reportScreenTitle': 'Есеп',
    'reportPickRange': 'Аралық',
    'reportPickSingleDate': 'Күн',
    'reportChipToday': 'Бүгін',
    'reportChipYesterday': 'Кеше',
    'reportRangeLast7': '7 күн',
    'reportRangeLast30': '30 күн',
    'reportSectionSummary': 'Жалпы көрсеткіштер',
    'reportSectionReturnsByType': 'Қайтарулар (түрі бойынша)',
    'reportSectionProducts': 'Өнім бойынша',
    'reportGrossRevenue': 'Түсім (қайтарудан бұрын)',
    'reportReturnsRecords': 'жазба',
    'reportProductionRecords': 'Шығыс жазбалары',
    'reportEmptyReturns': 'Бұл кезеңде қайтару жоқ',
    'reportEmptyProducts': 'Өнім бойынша дерек жоқ',
    'reportProductProduced': 'Өндірілген',
    'reportExpandTypesCount': '{n} түр',
    'reportExpandProductsCount': '{n} өнім',
    'profileTab': 'Профиль',
    'navHistory': 'Тарих',
    'historyTitle': 'Тарих',
    'historyTabCreated': 'Жасалған',
    'historyTabReturns': 'Қайтарылған',
    'historyTabCash': 'Шығындар',
    'historyTotalReturns': 'Жалпы қайтарылған',
    'historyCreatedEmpty': 'Әлі өнім шығымы жоқ',
    'historyReturnsEmpty': 'Әлі қайтару жазылмаған',
    'returnDetailTitle': 'Қайтару толығырақ',
    'noExpenseToday': 'Бүгін шығын жазылмаған',
    'addExpense': 'Шығын',
    'expenseCreateTitle': 'Шығын қосу',
    'expenseCreateSubtitle': 'Түрін таңдаңыз, соманы енгізіңіз.',
    'expenseCategorySearchHint': 'Іздеу',
    'expenseAddCategory': 'Жаңа санат',
    'expenseAddCategoryTitle': 'Өз санатыңыз',
    'expenseAddCategoryNameHint': 'Мысалы: жарнама',
    'expenseAddCategorySave': 'Сақтау',
    'expenseSelectCategory': 'Түрі',
    'expenseAmountLabel': 'Сома',
    'expenseDescriptionLabel': 'Түсініктеме (міндетті емес)',
    'expenseSubmit': 'Сақтау',
    'expenseCategoriesEmpty': 'Табылмады',
    'expenseCategoriesLoadError': 'Жүктелмеді',
    'daily': 'Күнделікті',
    'weekly': 'Апталық',
    'periodAll': 'Барлығы',
    'monthly': 'Айлық',
    'loss': 'Шығын',
    'noData': 'Деректер жоқ',
    'production': 'Өндіріс',
    'flourUsage': 'Ұн шығыны',
    'bakedBread': 'Пісірілген нан',
    'ingredients': 'Ингредиенттер',
    'salesAndReturns': 'Сату және қайтару',
    'totalProduced': 'Барлығы өндірілген',
    'returns': 'Қайтару',
    'soldAuto': 'Сатылған (авто)',
    'returnAmount': 'Қайтару сомасы',
    'netIncome': 'Таза табыс',
    'expenses': 'Шығындар',
    'internalIngredients': 'Ішкі шығындар',
    'external': 'Сыртқы',
    'total': 'Барлығы',
    'settings': 'Баптаулар',
    'breadTypes': 'Өнім түрлері',
    'breadTypesDesc': 'Сататын өнім немесе қызмет түрлері — әрқайсысына баға',
    'products': 'Өнімдер',
    'productsDesc': 'Ұн, су, тұз, ашытқы, май...',
    'recipes': 'Рецепттер',
    'recipesDesc': 'Нан үшін құрамы мен мөлшері',
    'settingsCardTypesTitle': 'Өнім түрлеріңіз',
    'settingsCardIngredientsTitle': 'Шикізат',
    'settingsCardRecipesTitle': 'Есептеу жүйесі',
    'settingsTypesDesc_default':
        'Сататын өнім мен қызмет түрлерін қосыңыз, бағаларды басқарыңыз.',
    'settingsTypesDesc_bakery':
        'Мысалы: патир, самса, лаваш, тандыр... Әр түр үшін бөлек баға.',
    'settingsTypesDesc_grill':
        'Мысалы: шашлық, люля, рулет... Әр позиция үшін бөлек баға.',
    'settingsTypesDesc_restaurant':
        'Мысалы: тағамдар, гарнирлер, сусындар... Мәзір бойынша реттеңіз.',
    'settingsIngredientsDesc_default':
        'Ингредиенттер мен шикізатты бағасы мен өлшемімен енгізіңіз.',
    'settingsIngredientsDesc_bakery':
        'Ұн, су, тұз, ашытқы, май — әрқайсысының бағасы мен өлшемі.',
    'settingsIngredientsDesc_grill':
        'Ет, дәмдеуіштер, май — әрқайсысының бағасы мен өлшемі.',
    'settingsIngredientsDesc_restaurant':
        'Өнім мен ингредиенттер — қойма және өзіндік құнмен байланысыңыз.',
    'settingsRecipesDesc_default':
        'Рецепттер мен өзіндік құн — әр тауар үшін маржа мен пайда.',
    'settingsRecipesDesc_bakery':
        'Әр өнім үшін ингредиенттер қатынасы мен өзіндік құн — пайда анық.',
    'settingsRecipesDesc_grill':
        'Әр тағам үшін грамм және өзіндік құн — баға мен пайда есебі.',
    'settingsRecipesDesc_restaurant':
        'Тағам мен сусындар үшін өзіндік құн және сату — есептер автоматты.',
    'setupJourneyTitle': 'Баптау реті',
    'setupJourneyHint':
        'Алдымен сатылатын өнім түрін жасаңыз, содан кейін шикізат пен бағаларды енгізіңіз, соңында рецепт арқылы есептеуді жүйелеңіз — сонда өзіндік құн пен пайда нақты болады.',
    'setupJourneyStepLabel1': 'Өнім',
    'setupJourneyStepLabel2': 'Шикізат',
    'setupJourneyStepLabel3': 'Есептеу',
    'setupJourneyAllDone': 'Барлық қадам орындалды',
    'settingsCardCompleted': 'Орындалды',
    'recipeScreenTitle': 'Рецепттер',
    'recipeEmptyTitle': 'Әлі рецепттер жоқ',
    'recipeEmptySubtitle':
        'Өнім түрлері үшін рецепт қосыңыз — өндіріс есебі дәл болады.',
    'recipeAddCta': 'Рецепт қосу',
    'backToDashboard': 'Басты бетке оралу',
    'recipeDeletedSnackbar': 'Рецепт жойылды',
    'recipeErrorSnackbar': 'Қате пайда болды',
    'recipeCreateTitle': 'Жаңа рецепт',
    'recipeStepProduct': 'Өнім',
    'recipeStepBatch': 'Партия',
    'recipeStepIngredients': 'Құрам',
    'ingredientUsageTitle': 'Шикізат шығыны',
    'ingredientUsageSubtitle': 'Осы күнгі өндіріске кеткен шикізат',
    'ingredientUsageTotalCost': 'Шикізаттың жалпы құны',
    'ingredientUsageProductions': '{n} өндіріс',
    'ingredientUsageEmpty': 'Бұл күні өндіріс болмады',
    'ingredientUsageHint': 'Жолды басыңыз — әр өнімге қанша кеткені',
    'statsPeriodTotal': 'Кезең жиыны',
    'statsChartHint': 'Бағанды басыңыз — нақты сома',
    'outletsTitle': 'Дүкендер',
    'sectionsDrawerTitle': 'Бөлімдер',
    'outletsBlockSubtitle': 'Кім қанша алды, қанша төледі',
    'outletsEmptyTitle': 'Дүкендер әзірге жоқ',
    'outletsEmptySubtitle':
        'Өнім тарататын дүкендеріңізді қосыңыз — берілген өнім, төлем және қалдық осында жүргізіледі.',
    'outletAdd': 'Дүкен қосу',
    'outletNew': 'Жаңа дүкен',
    'outletEdit': 'Дүкенді өңдеу',
    'outletNameLabel': 'Дүкен атауы',
    'outletNameHint': 'Мысалы: Чорсу дүкені',
    'outletAddressHint': 'Көше, бағдар',
    'outletUseLocation': 'Орналасқан жерді алу',
    'outletLocationSaved': 'Орналасқан жер алынды',
    'outletPhones': 'Телефон нөмірлері',
    'outletPhoneAdd': 'Нөмір қосу',
    'outletNoteLabel': 'Ескертпе',
    'outletPhotoPick': 'Сурет таңдау',
    'outletPhotoRemove': 'Суретті алып тастау',
    'outletSaved': 'Дүкен сақталды',
    'outletDeleteTitle': 'Дүкенді өшіру',
    'outletDeleteBody': '«{name}» өшірілсін бе? Есеп тарихы сақталады.',
    'outletDelivered': 'Берілді',
    'outletPaid': 'Төленді',
    'outletReturned': 'Қайтты',
    'outletBalance': 'Қалдық',
    'outletBalanceOwes': 'Дүкен қарызы',
    'outletBalancePrepaid': 'Алдын ала төленген',
    'outletBalanceSettled': 'Есеп тең',
    'outletActionDeliver': 'Беру',
    'outletActionReturn': 'Қайтару',
    'outletActionPay': 'Төлем',
    'outletEntryDelivery': 'Өнім берілді',
    'outletEntryReturn': 'Өнім қайтты',
    'outletEntryPayment': 'Төлем қабылданды',
    'outletEntryCashOnDelivery': 'Беру кезінде қолма-қол',
    'outletLedgerEmpty': 'Бұл кезеңде жазба жоқ',
    'outletFilterAll': 'Бүкіл кезең',
    'outletDeliverTitle': 'Өнім беру',
    'outletReturnTitle': 'Өнім қайтару',
    'outletPayTitle': 'Төлем қабылдау',
    'outletItemsHint':
        'Мөлшерін енгізіңіз — баға өнімнен алынады, қажет болса өзгертіңіз',
    'outletPaidNowLabel': 'Қазір қолма-қол төленді',
    'outletPaidNowHint': '0 — қарызға',
    'outletTotalLabel': 'Барлығы',
    'outletAmountLabel': 'Сома',
    'outletEntrySaved': 'Жазылды',
    'outletEntryDeleteBody': 'Бұл жазба өшірілсін бе? Қалдық қайта есептеледі.',
    'outletValidationItems': 'Кем дегенде бір өнімнің мөлшерін енгізіңіз',
    'outletValidationAmount': 'Соманы енгізіңіз',
    'outletPaidExceeds': 'Қолма-қол сома жалпыдан аспауы керек',
    'cashSettingTrackOutlets': 'Дүкендермен есеп',
    'cashSettingTrackOutletsDesc':
        'Қарызға берілген өнім — кассадан шығыс, дүкен төлемі — кіріс',
    'dashboardOutletCredit': 'Дүкен қарызы',
    'outletEdgeHint': 'Бөлімдер',
    'recipeEditTitle': 'Есепті өңдеу',
    'recipeEditHint':
        'Шикізат қосыңыз немесе мөлшерін өзгертіңіз — өзіндік құн қайта есептеледі',
    'recipeUpdateSuccess': 'Есеп жаңартылды',
    'recipeEditPreviewTitle': 'Жаңа есеп',
    'recipeStepMode': 'Есеп түрі',
    'recipeModeQuestion': 'Бұл өнімді қалай есептейміз?',
    'recipeModeSingleTitle': 'Бір дана',
    'recipeModeSingleSubtitle': '1 дана өнім құрамы',
    'recipeModeSetTitle': 'Партия',
    'recipeModeSetSubtitle': 'Қап, блок, қазан...',
    'recipeSetPickTitle': 'Сізге қай партия ыңғайлы?',
    'recipeCustomUnitAdd': 'Өзім',
    'recipeCustomUnitTitle': 'Өз партия бірлігіңіз',
    'recipeCustomUnitSubtitle':
        'Стикер таңдап, атау беріңіз — тек сізге көрінеді',
    'recipeCustomUnitNameHint': 'Мысалы: Табақ, Тандыр',
    'recipeCustomUnitSaved': 'Бірлік қосылды',
    'recipeCustomUnitDeleteTitle': 'Бірлікті өшіру',
    'recipeCustomUnitDeleteBody': '«{name}» бірлігі өшірілсін бе?',
    'recipeIngredientTapHint': 'Шикізатты басыңыз — тізімге қосылады',
    'recipeValidationQuantityMissing': 'Әр шикізаттың мөлшерін енгізіңіз',
    'recipeSingleIngredientTitle': 'Тек 1 шикізат',
    'recipeSingleIngredientBody':
        'Әдетте өнім құрамында бірнеше шикізат болады. Қалғандарын да қосасыз ба?',
    'recipeSingleIngredientAddMore': 'Тағы қосу',
    'recipeSingleIngredientSaveAnyway': 'Осылай сақтау',
    'recipeSingleUnitMissing': 'Бір дана есебі үшін «Дана» бірлігі табылмады',
    'recipeSelectProductTitle': 'Қай өнім үшін?',
    'recipeSelectProductSubtitle':
        'Бір түрді таңдаңыз — әр түр үшін бір рецепт.',
    'recipeAlreadyExists': 'Рецепт бар',
    'recipeBatchCarouselTitle': 'Партия бірлігі',
    'recipeBatchCarouselSubtitle':
        'Өндірісте қалай есептейсіз: қап, блок, жиынтық...',
    'recipeOutputLabel': 'Өнім саны',
    'recipeOutputHint': 'Мысалы: 100',
    'recipeOutputSectionTitle': 'Өнім саны',
    'recipeOutputSectionHelper': '1 партиядан неше өнім шығады?',
    'recipeIngredientsSectionTitle': 'Бір партияға шикізат мөлшері',
    'recipeOutputLabelDynamic': '1 {unit}тан қанша өнім шығады?',
    'recipeIngredientsSectionTitleDynamic': '1 {unit} үшін шикізат мөлшері',
    'recipeIngredientsSectionSubtitleDynamic':
        '1 {unit}ға қанша шикізат кететінін көрсетіңіз.',
    'recipeIngredientsSectionSubtitle':
        'Таңдалған бірліктегі бір партияға кететін мөлшерлерді енгізіңіз.',
    'recipeAddIngredient': 'Қосу',
    'recipeCreateNewIngredientDivider': 'НЕМЕСЕ',
    'recipeCreateNewIngredient': 'Жаңа шикізат қосу',
    'recipeCreateNewIngredientShort': 'Жаңа',
    'recipeCreateNewIngredientHint':
        'Тізімде болмаса — осы жерден қоса беріңіз',
    'recipeValidationSelectProduct': 'Өнім түрін таңдаңыз',
    'recipeValidationBatch': 'Партия бірлігін таңдаңыз',
    'recipeValidationOutput': 'Шығу санын енгізіңіз',
    'recipeValidationIngredients': 'Кемінде бір шикізат қосыңыз',
    'recipeValidationDuplicateIngredient': 'Бір ингредиент екі рет қосылған',
    'recipeSaveSuccess': 'Рецепт сақталды',
    'recipeRecipeBatchLine': '1 {unit} → {qty} дана',
    'recipeBack': 'Артқа',
    'recipeIngredientSelectHint': 'Шикізат',
    'recipeCardStatTitleOutput': 'Шығару',
    'recipeCardStatTitleBatchCost': 'Партия өзіндік құны',
    'recipeCardStatTitleUnitCost': '1 дана өзіндік құны',
    'recipeCardSectionIngredients': 'Құрам',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Рецептті жою?',
    'recipeDeleteConfirmBody':
        '«{name}» рецепті жойылады. Бұл әрекетті болдырмауға болмайды.',
    'recipeCardTooltipOutput': 'Бір партиядан шығатын өнім саны.',
    'recipeCardTooltipBatchCost':
        'Бір партияға шикізаттың өзіндік құны (жалпы).',
    'recipeCardTooltipUnitCost':
        'Бір өнім бірлігінің өзіндік құны (жалпы ÷ шығару).',
    'productionDetailTitle': 'Партия толығырақ',
    'productionDetailSummary': 'Бүгін жабылған партия',
    'productionDetailBatch': 'Партия саны',
    'productionDetailOutput': 'Шығару',
    'productionDetailFlour': 'Ұн шығыны',
    'productionDetailIngredientCost': 'Шикізат құны',
    'productionDetailSalesEstimate': 'Болжамды түсім',
    'productionDetailBreakdown': 'Ингредиенттер бойынша',
    'productionDetailOneRecipeBatch': '1 партия (рецепт)',
    'productionDetailQtyTotal': 'Жалпы мөлшер',
    'productionDetailGrams': '{g} г',
    'productionDetailPricePerUnit': 'Бірлік бағасы',
    'productionDetailNoIngredients':
        'Рецепт ингредиенттері жоқ немесе жүктелмеді.',
    'productionDetailReturnToday': 'Бүгінгі қайтару (осы түр бойынша)',
    'productionDetailEdit': 'Өңдеу',
    'productionDetailEditSheetTitle': 'Партия және қайтарулар',
    'productionDetailEditBatchLabel': 'Бүгінгі партия саны',
    'productionDetailEditReturnsTitle': 'Осы түр бойынша қайтарулар (бүгін)',
    'productionDetailEditNoReturns': 'Бүгін осы түр бойынша қайтару жоқ',
    'productionDetailEditSaveBatch': 'Партияны сақтау',
    'productionDetailBatchUpdated': 'Партия жаңартылды',
    'productionDetailReturnDeleted': 'Қайтару жойылды',
    'productionDetailDeleteReturnTitle': 'Қайтаруды жою керек пе?',
    'productionDetailDeleteReturnBody':
        'Жазба жойылады. Басты бет пен сомалар жаңартылады.',
    'productionDetailDeleteProductionTitle': 'Шығымды жою керек пе?',
    'productionDetailDeleteProductionBody':
        'Бұл шығыс жазбасы жойылады. Осы түр мен күнде басқа партия қалмаса, сол күнге жазылған барлық қайтарулар да жойылады.',
    'productionDetailProductionDeleted': 'Шығыс жойылды',
    'productionOutTitle': 'Өнім шығарылымы',
    'productionOutStep1': 'Өнім',
    'productionOutStep2': 'Топтам',
    'productionOutStep3': 'Қорытынды',
    'productionOutStep1Title': 'Қай өнім?',
    'productionOutStep1Subtitle': 'Есептеуге байланған өнім түрін таңдаңыз.',
    'productionOutCategoryLabel': 'Өнім түрі',
    'productionOutCategoryHint': 'Таңдаңыз',
    'productionOutNoRecipeWarning':
        'Бұл түр үшін рецепт жоқ. Алдымен «Есептеу» бөлімінде рецепт жасаңыз.',
    'productionOutStep2Title': 'Партия мөлшері',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Бөлшек сандарға рұқсат (мысалы: 1.5).',
    'productionOutBatchFieldLabel': '{unit} мөлшері',
    'productionOutSummaryTitle': 'Есеп',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Шығын',
    'productionOutIngredientsPreview': 'Шикізат шығыны',
    'productionOutCta': 'Шығымды тіркеу',
    'productionOutSuccess': '{qty} {unit} шығым тіркелді',
    'productionOutValidationSelectProduct': 'Өнім түрін таңдаңыз',
    'productionOutValidationNoRecipe': 'Бұл түр үшін рецепт жоқ',
    'productionOutValidationBatch': 'Партия мөлшері 0-дан үлкен болсын',
    'productionOutStep3Title': 'Тексеру және сақтау',
    'productionOutStep3Subtitle': 'Дұрыс болса, сақтаңыз.',
    'productionOutNext': 'Келесі',
    'productionOutSearchHint': 'Өнім іздеу',
    'productionOutSearchEmpty': 'Ештеңе табылмады',
    'returnCreateTitle': 'Өнім қайтарылды',
    'returnCreateSubtitle':
        'Қайтарылған түр мен мөлшерді енгізіңіз. Түр таңдалғанда сату бағасы автоматты шығады.',
    'returnProfitInfoTitle': 'Пайда және есеп',
    'returnProfitInfoBody':
        'Қайтару тіркелгенде күнделікті сату, түсім және пайда көрсеткіштері (басты бет және есептер) сәйкес жаңартылады — бұл нақты қаржылық жағдайды білдіреді.',
    'returnProfitInfoShort':
        'Өнім қайтарылуын енгізу пайданы дұрыс есептеу үшін маңызды.',
    'returnProductionLabel': 'Партия (шығару)',
    'returnNoProductionForCategory':
        'Бұл түр үшін бүгін шығарылым жоқ. Алдымен шығарылым қосыңыз.',
    'returnSearchHint': 'Өнім іздеу',
    'returnSearchEmpty': 'Ештеңе табылмады',
    'returnCategoryLabel': 'Өнім түрі',
    'returnQuantityTitle': 'Қайтарылған мөлшер',
    'returnQuantitySubtitle': 'Бүтін сан (дана) енгізіңіз.',
    'returnPriceLabel': 'Бір дана бағасы',
    'returnReasonLabel': 'Себебі (міндетті емес)',
    'returnReasonHint': 'Мысалы: тұтынушы, сапа',
    'returnCta': 'Қайтаруды тіркеу',
    'returnValidationSelectProduct': 'Өнім түрін таңдаңыз',
    'returnValidationQty': 'Мөлшер 0-дан үлкен болсын',
    'returnValidationPrice': 'Бағаны дұрыс енгізіңіз',
    'returnSuccess': 'Қайтару тіркелді',
    'returnPieceSuffix': 'дана',
    'returnTotalLabel': 'Қайтарым сомасы',
    'returnAddReason': 'Себеп қосу',
    'entryChange': 'Өзгерту',
    'productCategoriesTitle': 'Өнім түрлері',
    'productCategoriesEmptyTitle': 'Әлі өнім түрлері жоқ',
    'productCategoriesEmptySubtitle':
        'Сататын өнім немесе қызмет түрлерін қосыңыз',
    'addProductCategoryModalTitle': 'Жаңа түр',
    'addProductCategoryModalSubtitle': 'Атауы мен сату бағасын енгізіңіз',
    'productCategoriesNameLabel': 'Өнім атауы',
    'productCategoriesNameHint': 'Мысалы: лаваш, сет-меню',
    'sellingPriceLabel': 'Сату бағасы',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Валюта',
    'productCategoriesAddCta': 'Түр қосу',
    'snackbarFillAllFields': 'Барлық өрістерді толтырыңыз',
    'snackbarErrorGeneric': 'Қате пайда болды',
    'apiClientTimeout': 'Қосылу уақыты бітті',
    'apiClientNoConnection': 'Интернет байланысы жоқ',
    'apiClientUnexpected': 'Күтпеген қате',
    'apiInvalidResponseFormat': 'Күтпеген жауап форматы',
    'actionAdd': 'Қосу',
    'actionSave': 'Сақтау',
    'editProductCategoryModalTitle': 'Түрді өңдеу',
    'editIngredientModalTitle': 'Шикізатты өңдеу',
    'snackbarCategoryAdded': '{name} қосылды',
    'snackbarCategoryDeleted': '{name} жойылды',
    'snackbarCategoryUpdated': '{name} жаңартылды',
    'ingredientsEmptyTitle': 'Әлі шикізат жоқ',
    'ingredientsEmptySubtitle':
        'Рецепт және өзіндік құн үшін атау, өлшем бірлігі және 1 бірлік бағасын енгізіңіз.',
    'addIngredientModalTitle': 'Жаңа шикізат',
    'addIngredientModalSubtitle':
        'Атау, бірлік және баға. Валютаны баға жанындағы түйме арқылы таңдаңыз.',
    'ingredientNameLabel': 'Атауы',
    'ingredientNameHint': 'Мысалы: ұн, су, тұз',
    'ingredientUnitFieldLabel': 'Өлшем бірлігі',
    'ingredientPricePerUnitLabel': '1 бірлік бағасы',
    'ingredientPricePerUnitLabelDynamic': '1 {unit} бағасын енгізіңіз',
    'productSellingPriceLabelDynamic': '1 {unit} сату бағасы',
    'ingredientUnit_kg': 'Килограмм (kg)',
    'ingredientUnit_gram': 'Грамм (g)',
    'ingredientUnit_litr': 'Литр (l)',
    'ingredientUnit_dona': 'Дана',
    'ingredientsAddCta': 'Шикізат қосу',
    'ingredientAddHeroTitle': 'Жаңа шикізат',
    'ingredientPriceHintBanner':
        'Бағаны таңдалған бірлік бойынша толық енгізіңіз (мысалы, 1 кг, 1 л немесе 1 дана). Рецептте г немесе мл қолдансаңыз да, мұнда жалпы баға сақталады.',
    'ingredientUnitChipsLabel': 'Өлшем бірлігі',
    'snackbarIngredientAdded': '{name} қосылды',
    'snackbarIngredientDeleted': '{name} жойылды',
    'snackbarIngredientUpdated': '{name} жаңартылды',
    'ingredientPriceInfoTitle': 'Баға туралы',
    'ingredientPriceInfoBody':
        'Шикізат бағасын бірлікке қарай жазыңыз (1 кг, 1 дана немесе 1 л). Рецепттерде жүйе грамм немесе мл-ге өзі есептейді.',
    'gotIt': 'Түсінікті',
    'general': 'Жалпы',
    'manageAndSwitch': 'Басқару және ауыстыру',
    'staff': 'Қызметкерлер',
    'staffManagement': 'Персоналды басқару',
    'darkMode': 'Түнгі режим',
    'enabled': 'Қосылған',
    'disabled': 'Өшірілген',
    'language': 'Тіл',
    'verifiedAccount': 'Расталған есептік жазба',
    'verifiedAccountDesc':
        'Есептік жазбаңыз расталған. TAQSEEM-нің барлық мүмкіндіктері сізге ашық.',
    'aboutApp': 'Қолданба туралы',
    'aboutAppDescription':
        'TAQSEEM — шағын және орта өндірістік бизнестердің өзіндік құнын, пайдасын және шығындарын дәл есептеу қолданбасы.',
    'developer': 'Әзірлеуші',
    'website': 'Веб-сайт',
    'support': 'Қолдау',
    'assetImagesPreview': 'Суреттер (көрініс)',
    'version': 'Нұсқа',
    'logout': 'Жүйеден шығу',
    'unknown': 'Белгісіз',
    'profileInfo': 'Профиль деректері',
    'profileInfoDesc': 'Телефон, пошта және Телеграм баптаулары',
    'phoneNumber': 'Телефон нөмірі',
    'email': 'Эл. пошта',
    'telegram': 'Телеграм',
    'linked': 'Байланған',
    'notLinked': 'Байланбаған',
    'link': 'Байлау',
    'changePhoto': 'Суретті өзгерту',
    'aboutTagline': 'Бизнесіңізді бір қарауда басқарыңыз',
    'aboutWhyTitle': 'Неге TAQSEEM?',
    'aboutWhyBody':
        'TAQSEEM — шағын және орта өндірістік бизнеске арналған заманауи басқару жүйесі. Күнделікті өндіріс, шығын, қайтарымдар мен таза пайданы бір жерде, нақты уақытта көріңіз.',
    'aboutFeaturesTitle': 'Негізгі мүмкіндіктер',
    'featProductionTitle': 'Өндіріс есебі',
    'featProductionDesc': 'Күнделікті көлем мен өзіндік құн бақылауы.',
    'featExpensesTitle': 'Шығын басқару',
    'featExpensesDesc': 'Барлық шығындарды санаттар бойынша бақылаңыз.',
    'featReturnsTitle': 'Қайтарымдар',
    'featReturnsDesc': 'Қайтарылғандар мен шығындарды дәл есепке алыңыз.',
    'featReportsTitle': 'Статистика және есептер',
    'featReportsDesc': 'Күндік, апталық, айлық графиктер және аналитика.',
    'featMultiShopTitle': 'Бірнеше нүкте',
    'featMultiShopDesc': 'Бірнеше нүктені бір аккаунттан басқарыңыз.',
    'featRecipesTitle': 'Рецепттер',
    'featRecipesDesc': 'Рецепт және ингредиент құнын автоматты есептеу.',
    'featMultiLangTitle': 'Көп тілді',
    'featMultiLangDesc': '7 тілде: қазақ, өзбек, орыс, қырғыз және басқалары.',
    'featDarkModeTitle': 'Қараңғы / жарық режим',
    'featDarkModeDesc': 'Көзге жайлы түнгі және күндізгі режимдер.',
    'aboutContactTitle': 'Бізбен байланысыңыз',
    'aboutTelegramChannel': 'Telegram арнасы',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Қолдау',
    'aboutWebsite': 'Веб-сайт',
    'personalInfo': 'Жеке деректер',
    'pressBackAgainToExit': 'Шығу үшін тағы бір рет басыңыз',
    'editAction': 'Өңдеу',
    'editExpense': 'Шығынды өңдеу',
    'deleteExpense': 'Шығынды жою',
    'deleteExpenseConfirm': 'Бұл шығынды жоюды растайсыз ба?',
    'expenseDeleted': 'Шығын жойылды',
    'expenseUpdated': 'Шығын жаңартылды',
    'expenseDeleteFailed': 'Жою кезінде қате',
    'expenseUpdateFailed': 'Жаңарту кезінде қате',
    'undo': 'Қайтару',
    'loginMethods': 'Кіру тәсілдері',
    'editName': 'Атын өзгерту',
    'editEmail': 'Email өзгерту',
    'profileUpdated': 'Деректер жаңартылды',
    'invalidEmail': 'Email дұрыс емес',
    'nameRequired': 'Аты қажет',
    'readOnly': 'Өзгерту мүмкін емес',
    'takePhoto': 'Сурет түсіру',
    'chooseFromGallery': 'Галереядан таңдау',
    'removePhoto': 'Суретті жою',
    'removePhotoConfirm': 'Профиль суретін жоясыз ба?',
    'remove': 'Жою',
    'uploadingPhoto': 'Жүктелуде...',
    'photoUpdated': 'Сурет жаңартылды',
    'photoRemoved': 'Сурет жойылды',
    'photoUploadFailed': 'Суретті жүктеу мүмкін болмады',
    'businessOwner': 'Бизнес иесі',
    'seller': 'Сатушы',
    'deleteAccount': 'Аккаунтты жою',
    'deleteAccountDesc': 'Аккаунтыңызды толығымен жою',
    'deleteAccountConfirm': 'Біржола жою',
    'deleteAccountTitle': 'Аккаунтты жоясыз ба?',
    'deleteAccountWarning':
        'Аккаунтыңыз жойылса, барлық дүкендеріңіз, есептеріңіз, рецепттеріңіз және деректеріңіз мүлдем жойылады. Бұл әрекетті қайтару мүмкін емес.',
    'deleteAccountContinue': 'Жалғастыру',
    'deleteAccountFinalTitle': 'Соңғы растау',
    'deleteAccountFinalWarning':
        'Бұл соңғы мүмкіндік. Түймені басқан соң аккаунт пен барлық деректер бірден жойылады.',
    'deleteAccountProcessing': 'Аккаунт жойылуда...',
    'deleteAccountSuccess': 'Аккаунт сәтті жойылды.',
    'deleteAccountFailed': 'Аккаунтты жою сәтсіз аяқталды.',
    'signInWithApple': 'Apple арқылы кіру',
    'appleSignInFailed': 'Apple арқылы кіру қатесі.',
    'signInWithGoogle': 'Google арқылы кіру',
    'googleSignInFailed': 'Google арқылы кіру қатесі.',
    'cancel': 'Бас тарту',
    'delete': 'Жою',
    'privacyPolicy': 'Құпиялылық саясаты',
    'privacyPolicyDesc': 'Жеке деректерді қорғау',
    'termsOfService': 'Қолдану шарттары',
    'termsOfServiceDesc': 'Қызмет көрсету ережелері',
    'contactSection': 'Байланыс',
    'socialChannels': 'Әлеуметтік желілеріміз',
    'socialChannelsDesc': 'Жаңалықтар мен хабарландырулар',
    'supportContact': 'Техникалық қолдау',
    'supportContactDesc': 'Telegram арқылы бізбен байланысыңыз',
    'account': 'Аккаунт',
    'logoutDesc': 'Аккаунттан шығу',
    'logoutConfirm': 'Жүйеден шыққыңыз келе ме?',
    'madeInUzbekistan': 'Өзбекстанда жасалған',
    'goBack': 'Артқа қайту',
    'onboardingTitle1': 'Кез келген бизнес үшін',
    'onboardingDesc1':
        'Наубайхана, шашлықхана, самсахана, кондитерлік, фастфуд — барлығын бір жерден басқарыңыз',
    'onboardingTitle2': 'Өзіндік құн және пайда есебі',
    'onboardingDesc2':
        'Әр өнімнің өзіндік құнын дәл есептеп, нақты пайданы біліңіз',
    'onboardingTitle3': 'Бизнесіңіз бақылауда',
    'onboardingDesc3':
        'Сатылым, шығын және өндірісті нақты уақытта қадағалаңыз',
    'skip': 'Өткізіп жіберу',
    'next': 'Келесі',
    'getStarted': 'Бастау',
    'welcomeBack': 'Қош келдіңіз!',
    'loginSubtitle': 'Жалғастыру үшін жүйеге кіріңіз',
    'password': 'Құпия сөз',
    'enterPhone': 'Телефонды енгізіңіз',
    'enterPassword': 'Құпия сөзді енгізіңіз',
    'loginButton': 'Кіру',
    'noAccount': 'Аккаунт жоқ па?',
    'registerLink': 'Тіркеліңіз',
    'tryAgain': 'Қайта көру',
    'noInternet': 'Интернет қосылымында қате',
    'appTagline': 'Шағын бизнес үшін ақылды жүйе',
    'firstTimeHint': 'Алғаш рет кіріп жатырсыз ба? Алдымен ',
    'createNewAccount': 'жаңа аккаунт жасаңыз',
    'registerTitle': 'Тіркелу',
    'registerSubtitle': 'Барлық деректерді енгізіңіз',
    'fullNameHint': 'Аты-жөні',
    'enterName': 'Атыңызды енгізіңіз',
    'confirmPasswordHint': 'Құпия сөзді растаңыз',
    'passwordsNotMatch': 'Құпия сөздер сәйкес емес',
    'otpTitle': 'Кодты енгізіңіз',
    'otpSentTo': '4 санды растау коды\n{phone}\nнөміріне жіберілді.',
    'resendCode': 'Кодты қайта жіберу',
    'resendIn': 'Қайта жіберу: {time}',
    'codeNotReceived': 'Код келмеді ме?',
    'smsHelpTitle': 'SMS код келмеді ме?',
    'smsHelpCauses': 'Жиі кездесетін себептер:',
    'smsSpamTitle': 'Spam қалтасы',
    'smsSpamBody':
        'SMS бөлімінде «Spam» немесе «Қажетсіз» қалтасын тексеріңіз. Біздің SMS 4546 нөмірінен келеді.',
    'smsBalanceTitle': 'Uzmobile балансы',
    'smsBalanceBody':
        'Uzmobile операторында баланс болмаса SIM карта SMS қабылдамауы мүмкін.',
    'understood': 'Түсіндім',
    'policyLoginPrefix': 'Кіру арқылы ',
    'policyRegisterPrefix': 'Тіркелу арқылы ',
    'policyAnd': ' және ',
    'policySuffix': ' саясатын қабылдайсыз',
    'policyTerms': 'Шарттар',
    'policyPrivacy': 'Құпиялылық',
    'stepForm': 'Деректер',
    'stepVerify': 'Растау',
    'stepEnterApp': 'Қолданбаға\nкіру',
    'phoneExistsTitle': 'Нөмір тіркелген',
    'phoneExistsBody':
        '{phone} нөмірі бұрыннан тіркелген.\n\nОсы нөмірмен жүйеге кіріңіз.',
    'cancelShort': 'Болдырмау',
    'socialComingSoon': '{name} арқылы кіру жақында қосылады',
    'telegramConnecting': 'Қосылуда...',
    'telegramConnectingHint': 'Telegram ашылуда',
    'telegramWaitingTitle': 'Telegram күтілуде',
    'telegramWaitingHint':
        'Telegram-да телефон нөміріңізді жіберіп, қолданбаға қайту батырмасын басыңыз',
    'telegramOpenAgain': 'Telegram-ды қайта ашу',
    'telegramRetry': 'Қайталап көру',
    'telegramBackToLogin': 'Кіруге қайту',
    'telegramSessionExpired': 'Уақыт бітті. Қайталап көріңіз.',
    'tgConnectTitle': 'Telegram-ды қосу',
    'tgConnectSubtitle':
        'Telegram арқылы хабарландыруларды алу үшін аккаунтыңызды қосыңыз',
    'tgConnectStep1': 'Telegram және ботымыз ашылады',
    'tgConnectStep2': 'Telegram-да «Start» түймесін басыңыз',
    'tgConnectStep3': 'Аккаунтыңыз автоматты қосылады',
    'tgConnectOpen': 'Telegram-ды ашу',
    'tgConnectWaitingTitle': 'Telegram-да растаңыз',
    'tgConnectWaitingHint':
        'Telegram-да «Start» түймесін басыңыз. Қосылғаннан кейін автоматты ораласыз.',
    'tgConnectSuccessTitle': 'Telegram қосылды!',
    'tgConnectSuccessHint':
        'Енді маңызды хабарландыруларды Telegram арқылы аласыз.',
    'tgConnectErrorTitle': 'Қосу мүмкін болмады',
    'tgConnectErrorHint':
        'Бұл Telegram аккаунты басқа пайдаланушыға байланған болуы мүмкін. Қайталап көріңіз.',
    'loginInfoPrefix': 'Бұрын аккаунт жасамаған болсаңыз ',
    'loginInfoAction': 'Аккаунт Жасаңыз',
    'loginInfoSuffix': ' деп басыңыз',
    'tapMapToSelect': 'Орынды таңдау үшін картаға басыңыз',
    'locationPermDenied': 'Орынға рұқсат жоқ. Параметрлерге өтіңіз.',
    'locationError': 'Орынды анықтауда қате орын алды',
    'tutorialStep1Title': 'Өнім қосыңыз',
    'tutorialStep1Desc': 'Өндірілетін өнім түрін енгізіңіз',
    'tutorialStep2Title': 'Шикізат қосыңыз',
    'tutorialStep2Desc': 'Рецепт үшін ингредиенттерді енгізіңіз',
    'tutorialStep3Title': 'Есеп жасаңыз',
    'tutorialStep3Desc': '1 өнімге шикізат мөлшерін енгізіңіз',
    'tutorialGoAction': 'Өту',
    'tutorialSkip': 'Өткізіп жіберу',
    'tutorialStep4Title': 'Шығымды жазыңыз',
    'tutorialStep4Desc': 'Бүгін қанша өнім шыққанын енгізіңіз',
    'tutorialGoSetup': 'Баптау түймесін басыңыз',
    'tutorialGoSetupSub': 'Өнімдер, шикізат және есептеуді баптаңыз',
    'tutorialTapAdd': 'Қосу түймесін басыңыз',
    'tutorialProductIncomeTitle': 'Өнім кірісі',
    'tutorialProductIncomeDesc':
        'Бүгінгі өнім шығарылымын осы түйме арқылы тіркеңіз',
    'tutorialOpenCardTitle': 'Бөлімге өтіңіз',
    'tutorialOpenCardDesc': 'Осы картаны басып, тиісті параметрге кіріңіз',
    'tutorialSettingsHintTitle': 'Алдымен баптаңыз',
    'tutorialSettingsHintMessage':
        'Өнімдер мен шикізатты қосыңыз — қолданба өзіндік құн мен пайданы өзі есептейді.',
    'createBusiness': 'Бизнес жасау',
    'businessTypeStep': 'Санат',
    'businessDetailsStep': 'Деректер',
    'businessLocationStep': 'Орналасу',
    'selectBusinessType': 'Бизнес түрін таңдаңыз',
    'selectBusinessTypeDesc': 'Өзіңізге сәйкес санатты таңдаңыз',
    'businessDetailsTitle': 'Бизнес туралы',
    'businessDetailsDesc': 'Бизнесіңіздің негізгі деректерін енгізіңіз',
    'businessName': 'Бизнес атауы',
    'businessDescHint': 'Қысқаша сипаттама (міндетті емес)',
    'description': 'Сипаттама',
    'address': 'Мекенжай',
    'businessLocationTitle': 'Орналасу',
    'businessLocationDesc':
        'GPS арқылы орнын сақтаңыз немесе мекенжайды қолмен енгізіңіз',
    'useGpsLocation': 'GPS арқылы анықтау',
    'fetchingLocation': 'Орналасу анықталуда...',
    'locationSaved': 'Орналасу сақталды',
    'orManualAddress': 'немесе қолмен енгізіңіз',
    'addressHint': 'Мысалы: Ташкент қ., Амир Темур к., 1',
    'locationOptionalNote': 'Орналасу міндетті емес. Кейінірек қосуға болады.',
    'businessCreated': 'Бизнес жасалды! 🎉',
    'businessCreatedDesc': '{name} сәтті жасалды.',
    'startWorking': 'Жұмысты бастау',
    'fieldRequired': 'Бұл өріс міндетті',
    'continueWizard': 'Жалғастыру',
    'customBusinessTypeInfo': 'Бизнес түріңізді жазыңыз — біз ескереміз',
    'customBusinessTypeHint': 'Мысалы: Пісірімдер, Лимонад...',
    'businessNameHint': 'Мысалы: Орталық наубайхана',
    'businessNameRequired': 'Бизнес атауын енгізіңіз',
    'businessNameMinLength': 'Кемінде 2 таңба',
    'selectCurrency': 'Валюта',
    'selectCurrencyDesc': 'Есептер мен бағалар үшін валюта',
    'gpsAutoDetectSubtitle': 'Ағымдағы орныңызды автоматты анықтау',
    'orDivider': 'немесе',
    'manualAddressLabel': 'Мекенжайды қолмен енгізіңіз',
    'createBusinessSubmit': 'Бизнес жасау',
    // ── Employees ──
    'employeesTitle': 'Қызметкерлер',
    'employeesMenuDesc': 'Қызметкерлер және олардың рұқсаттары',
    'addEmployee': 'Қызметкер қосу',
    'employeeNameLabel': 'Қызметкер аты',
    'employeePhoneLabel': 'Телефон нөмірі',
    'employeePasswordLabel': 'Құпия сөз',
    'employeesEmptyTitle': 'Әзірге қызметкер жоқ',
    'employeesEmptyDesc': 'Алғашқы қызметкеріңізді қосып, рұқсаттарын баптаңыз',
    'employeeSeatActive': 'Белсенді',
    'employeeSeatPastDue': 'Төлем қажет',
    'employeeSeatRenews': 'Жаңарады: {date}',
    'employeeFreeSlotsLeft': 'Тегін орын: {n} қалды',
    'employeeNoFreeSlots': 'Тегін орындар бітті',
    'employeeFridayDiscount': 'Жұма жеңілдігі −{percent}%',
    'employeeConfirmTitle': 'Кодты растаңыз',
    'employeeConfirmSentTo': '{phone} нөміріне 4 таңбалы код жіберілді',
    'employeeCodeLabel': 'Растау коды',
    'employeeConfirmBtn': 'Растау',
    'employeeCreatedMsg': 'Қызметкер сәтті қосылды',
    'employeeRemoveTitle': 'Қызметкерді шығару',
    'employeeRemoveConfirm':
        'Бұл қызметкер бизнеске кіре алмайды. Жалғастырамыз ба?',
    'employeeRemovedMsg': 'Қызметкер шығарылды',
    'employeePermsTitle': 'Рұқсаттар',
    'employeePermsDesc': 'Қызметкер қай бөлімдерді басқара алатынын таңдаңыз',
    'employeePermsSaved': 'Рұқсаттар сақталды',
    'employeeSaveBtn': 'Сақтау',
    'employeeContinueBtn': 'Жалғастыру',
    'permViewReports': 'Есептер',
    'permManageProducts': 'Өнімдер',
    'permManageRecipes': 'Рецепттер',
    'permManageProduction': 'Өндіріс',
    'permManageExpenses': 'Шығындар',
    'permManageSales': 'Сату / Қайтару',
    'languageSelectTitle': 'Тілді таңдаңыз',
    'languageSelectSubtitle':
        '7 тіл — ағылшын, өзбек (латын және кириллица), орыс, қазақ, қырғыз және түрік',
    'onboardingContinue': 'Жалғастыру',
    'authErrorGoogleNoToken':
        'Google арқылы кіру сәтсіз аяқталды. Қайта көріңіз.',
    'authErrorAppleNoToken':
        'Apple арқылы кіру сәтсіз аяқталды. Қайта көріңіз.',
    'authErrorGoogleUnsupported':
        'Бұл құрылғыда Google арқылы кіру қолдау көрсетілмейді.',
  };

  static const _ky = {
    'inventorySave': 'Сактоо',
    'inventoryAuto': 'Автоматтык',
    'ratingYourPlace': 'Сиздин ордуңуз',
    'ratingLeaderNow': 'Сиз лидерсиз! Ордуңузду сактаңыз',
    'ratingToNext': '{place}-орунга чыгуу үчүн дагы {n} упай',
    'ratingWouldBe': 'Аккаунт ырасталса, азыр {place}-орунда болмоксуз',
    'ratingNotListedShort':
        'Рейтингде ырасталган бизнестер гана көрүнөт. Упайларыңыз топтолуп жатат.',
    'ratingLeaders': 'Лидерлер',
    'ratingBusinessesCount': '{n} бизнес',
    'ratingPlaceLabel': 'Орун',
    'ratingPointsLabel': 'Упай',
    'ratingPreviewTitle': 'Рейтингде ушундай көрүнөсүз',
    'ratingExtraInfo': 'Кошумча маалымат',
    'ratingPhoneMissingTitle': 'Телефон номери байланган эмес',
    'ratingPhoneMissingBody':
        'Сиз телефон номери менен эмес, email аркылуу катталгансыз. Рейтингде номер көрүнүшү үчүн профилиңизге телефон номериңизди байлаңыз.',
    'ratingPhoneLink': 'Номер байлоо',
    'linkPhoneAction': 'Байлоо',
    'linkPhoneTitle': 'Телефон номерин байлоо',
    'linkPhoneNewTitle': 'Телефон номериңиз',
    'linkPhoneSubtitle':
        'Номериңизге ырастоо коду жөнөтүлөт. Кийин бул номер менен да кире аласыз.',
    'linkPhoneSuccess': 'Телефон номери байланды.',
    'imagePick': 'Сүрөт тандоо',
    'imageChange': 'Сүрөттү алмаштыруу',
    'imageRemove': 'Сүрөттү өчүрүү',
    'ratingTitle': 'Рейтинг',
    'ratingPoints': 'упай',
    'ratingMyRank': '{total} бизнестин ичинен {rank}-орун',
    'ratingPlace': '{rank}-орун',
    'ratingHistory': 'Упай тарыхы',
    'ratingRules': 'Рейтинг шарттары',
    'ratingSettings': 'Рейтинг жөндөөлөрү',
    'ratingEmpty': 'Рейтингде азырынча бизнес жок',
    'ratingYou': 'сиз',
    'ratingReasonProduction': 'Продукция чыгарган күн үчүн',
    'ratingReasonSetup': 'Жөндөөлөрдү толук жөндөгөнү үчүн',
    'ratingReasonOther': 'Бонус упай',
    'ratingAwardTitle': 'Упай кошулду!',
    'ratingAwardTotal': 'Бардыгы: {n} упай',
    'ratingAwardOk': 'Сонун!',
    'ratingRulesIntro': 'Упай кантип топтолот?',
    'ratingRuleProductionTitle': 'Күн сайын продукция чыгаруу',
    'ratingRuleProductionDesc':
        'Продукция чыгышын киргизген ар бир күн үчүн — күнүнө бир жолу.',
    'ratingRuleSetupTitle': 'Жөндөөлөрдү толук жөндөө',
    'ratingRuleSetupDesc':
        'Продукция, чийки зат жана рецептти киргизгенде — бир жолу.',
    'ratingRulesNoteTitle': 'Маанилүү',
    'ratingRulesNote3':
        'Упай бирдей болсо, эртерээк кошулган бизнес жогору турат.',
    'ratingRulesNote4': '1, 2 жана 3-орундар өзгөчө белгиленет.',
    'ratingSettingsAuto':
        'Бизнестин аталышы, сүрөтү жана упайы рейтингде автоматтык көрүнөт. Төмөндө дагы эмне көрүнөрүн тандаңыз.',
    'ratingBusinessPhoto': 'Бизнес сүрөтү',
    'ratingShowPhone': 'Телефон номери көрүнсүн',
    'ratingShowProducts': 'Продукциялар көрүнсүн',
    'ratingShowProductsHint':
        'Продукция түрлөрү сүрөтү менен көрүнөт. Сүрөттөрдү Жөндөөлөр → Продукциялар бөлүмүндө кошуңуз.',
    'ratingShowLocation': 'Жайгашкан жери көрүнсүн',
    'ratingLocationDetect': 'Аныктоо',
    'ratingLocationUpdate': 'Жаңыртуу',
    'ratingLocationNone': 'Жайгашкан жер азырынча аныкталган жок',
    'ratingSettingsSaved': 'Жөндөөлөр сакталды',
    'ratingCall': 'Чалуу',
    'ratingOpenMap': 'Картада',
    'ratingProducts': 'Продукциялар',
    'ratingNoExtraInfo': 'Бизнес кошумча маалымат бөлүшкөн жок.',
    'ratingHistoryEmpty': 'Азырынча упай жок',
    'ratingNotListedTitle': 'Сиз азырынча рейтингде жоксуз',
    'ratingNotListedBody':
        'Рейтингде ырасталган бизнестер гана көрүнөт. Упайларыңыз баары бир топтолот — аккаунтуңуз ырасталгандан кийин дароо өз ордуңузду ээлейсиз.',
    'ratingEmptyHint': 'Бул жерде ырасталган бизнестер көрүнөт.',
    'ratingReasonVerified': 'Аккаунт ырасталганы үчүн',
    'ratingRuleVerifiedTitle': 'Ырасталган аккаунт',
    'ratingRuleVerifiedDesc': 'Аккаунтуңуз ырасталганда — ар бир мөөнөт үчүн.',
    'ratingRulesNote1': 'Рейтингде ырасталган бизнестер гана көрүнөт.',
    'ratingRulesNote2':
        'Упай бардык бизнестерге топтолот — ырасталгандан кийин топтогон упайларыңыз менен рейтингге чыгасыз.',
    'ratingTotalPoints': 'Бардык упай',
    'inventoryTitle': 'Чийки зат кампасы',
    'inventoryTotalValue': 'Кампадагы нарк',
    'inventoryLowCount': '{n} аз калды',
    'inventoryEmptyTitle': 'Кампа азырынча бош',
    'inventoryEmptySubtitle':
        'Чийки зат сатып алганда кирим кылыңыз — калдык жана баа өзү эсептелет',
    'inventoryRestock': 'Кирим',
    'inventoryRestockTitle': 'Чийки зат кирими',
    'inventoryHistory': 'Кирим тарыхы',
    'inventoryLow': 'Аз калды',
    'inventoryOut': 'Түгөндү',
    'inventoryDaysLeft': '~{n} күнгө жетет',
    'inventoryStock': 'Калдык',
    'inventoryUnitPrice': 'Бирдик баасы',
    'inventoryValue': 'Наркы',
    'inventoryCount': 'Саноо',
    'inventoryCountHint': 'Кампада чындыгында канча бар?',
    'inventoryCountSaved': 'Калдык жаңыртылды',
    'inventoryMinStock': 'Эскертүү чеги',
    'inventoryMinStockAuto': 'Автоматтык — 2 күнгө жетпесе',
    'inventoryNewIngredient': 'Жаңы чийки зат',
    'inventoryQuantity': 'Саны',
    'inventoryTotalAmount': 'Жалпы сумма',
    'inventoryCashNote': 'Сумма кассага чыгым болуп жазылат',
    'inventoryRestockSaved': 'Кирим сакталды',
    'inventorySearchHint': 'Чийки зат же эскертүү',
    'inventoryTypeAll': 'Баары',
    'inventoryTypeConsumption': 'Чыгым',
    'inventoryHistoryEmpty': 'Эч нерсе табылган жок',
    'inventoryDeleteTitle': 'Киримди өчүрөсүзбү?',
    'inventoryDeleteBody': 'Кампа калдыгы жана кассадагы чыгым да жокко чыгат.',
    'inventoryLowBanner': 'Аз калды: {names}',
    'inventoryRemaining': 'Калдык: {v}',
    'inventoryDate': 'Күнү',
    'inventoryToday': 'Бүгүн',
    'inventoryPickIngredient': 'Чийки затты тандаңыз',
    'inventoryValidation': 'Сан жана сумманы киргизиңиз',
    'recipeKindPickTitle': 'Кандай эсептөө түзөбүз?',
    'recipeKindSingleTitle': 'Бир продукция',
    'recipeKindSingleSubtitle': '1 партиядан бир гана продукция чыгат',
    'recipeKindMixTitle': 'Аралаш партия',
    'recipeKindMixSubtitle': '1 партиядан бир нече продукция чыгат',
    'recipeSectionSingle': 'Продукция рецепттери',
    'recipeSectionMix': 'Аралаш партиялар',
    'mixCreateTitle': 'Аралаш партия',
    'mixEditTitle': 'Аралаш партияны түзөтүү',
    'mixProductsTitle': 'Кайсы продукциялар чыгат?',
    'mixProductsHint':
        'Жок дегенде 2. Өз рецепти бар продукцияларды да кошсо болот.',
    'mixUnitTitle': 'Партия бирдиги',
    'mixCopyFrom': 'Рецепттен алуу:',
    'mixCopyConfirmTitle': 'Чийки зат алмаштырылсынбы?',
    'mixCopyConfirmAction': 'Алмаштыруу',
    'mixValidationProducts': 'Жок дегенде 2 продукция кошуңуз',
    'mixNameLabel': 'Аталышы',
    'mixNameHint': 'Мисалы: Жөнөкөй камыр',
    'mixUnitCostTitle': '1 даана өздүк наркы (сатуу наркына жараша)',
    'recipeOutputsAddCount': 'Кошуу ({n})',
    'mixCopyConfirmBody':
        'Учурдагы тизме «{name}» чийки заты менен алмаштырылат.',
    'mixBatchCost': '1 {unit} чыгымы',
    'productionOutRecipeLabel': 'Эмне даярдалды?',
    'productionOutNoRecipes':
        'Азырынча эсептөө жок. Адегенде «Эсептөө» бөлүмүндө рецепт түзүңүз.',
    'productionOutItemsTitle': 'Эмне чыкты?',
    'productionOutItemsHint':
        'Адаттагы бөлүштүрүүдөн толтурулду. Бүгүн башкача болсо — санын өзгөртүңүз.',
    'productionOutItemsReset': 'Адаттагыдай',
    'productionSettingsTitle': 'Чыгаруу жөндөөлөрү',
    'productionSettingWithoutRecipe': 'Рецептсиз продукциялар',
    'productionSettingWithoutRecipeDesc':
        'Рецепти жок продукцияны да чыгаруу — саны гана киргизилет',
    'productionOutQtyTitle': 'Канча чыкты?',
    'productionOutEnableWithoutRecipe': 'Рецептсиз киргизүүнү күйгүзүү',
    'productionOutItemsEmpty': 'Жок дегенде бир продукциянын санын киргизиңиз',
    'productionOutTotalPieces': 'Баары чыкты',
    'productionOutSaveChanges': 'Өзгөрүүлөрдү сактоо',
    'productionEditTitle': 'Чыгарууну түзөтүү',
    'productionDetailProducts': 'Продукциялар боюнча',
    'recipeOutputsAdd': 'Дагы продукция кошуу',
    'recipeOutputsAddHint': 'Бир партиядан бир нече продукция чыкса',
    'recipeOutputsMultiHint':
        'Бул адаттагы бөлүштүрүү — чыгарууну киргизгенде өзгөртсө болот. Чыгым продукцияларга сатуу наркына жараша бөлүнөт.',
    'recipeOutputsPickTitle': 'Дагы кайсы продукция чыгат?',
    'recipeOutputsPickEmpty':
        'Кошууга бош продукция жок. Адегенде «Продукциялар» бөлүмүндө жаңы продукция түзүңүз.',
    'shopAddressLoading': "Дарек аныкталууда…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "Бизнесиңиздин аталышы кандай?",
    'shopOptional': "милдеттүү эмес",
    'shopMyLocation': "Азыркы жайым",
    'shopPickOnMap': "Картадан",
    'shopConfirmLocation': "Ушул жерди тандоо",
    'shopMoveMapHint': "Картаны жылдырыңыз — белги так жерге түшсүн",
    'shopLocationChange': "Өзгөртүү",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Телефон номериңиз",
    'authPasswordTitle': "Сырсөзүңүздү жазыңыз",
    'authLoginWithCode': "Сырсөздү унуттуңузбу? SMS код менен кириңиз",
    'authCodeTitle': "SMS кодду жазыңыз",
    'authCodeSentTo': "{phone} номерине 4 сандуу код жөнөтүлдү",
    'authChangeNumber': "Номерди өзгөртүү",
    'authSetPasswordSubtitle':
        "Кийинки жолу тез кирүү үчүн сырсөз коюңуз. Муну кийин да кылсаңыз болот.",
    'authRepeatPassword': "Сырсөздү кайталаңыз",
    'authPasswordsMismatch': "Сырсөздөр дал келбейт",
    'authSave': "Сактоо",
    'authLater': "Кийинчерээк",
    'ob1a': "Нан бышыруучу жай, самсакана, шашлыкана жана башкалар",
    'ob1b': "Бир нече бизнес бир тиркемеде",
    'ob1c': "Кызматкерлер менен бирге иштөө",
    'ob2a': "Рецепт боюнча өздүк нарк — автоматтык",
    'ob2b': "Ар бир товардын так пайдасы",
    'ob2c': "Чийки зат чыгымынын эсеби",
    'ob3a': "Күнүмдүк өндүрүш жана сатуу",
    'ob3b': "Касса: киреше жана чыгаша",
    'ob3c': "Буйрутмаларды жана дүкөндөрдү көзөмөлдөө",
    'changePasswordTitle': "Сырсөздү өзгөртүү",
    'changePasswordMenuDesc': "Кирүү сырсөзүн жаңылоо",
    'setPasswordTitle': "Сырсөз коюу",
    'setPasswordHint':
        "Тутумга кирдиңиз. Эми жаңы сырсөз коюңуз — кийинки жолу ошону менен кирesiз.",
    'currentPasswordHint': "Учурдагы сырсөз",
    'passwordChangedSuccess': "Сырсөз өзгөртүлдү",
    'passwordMinHint': "Эң аз дегенде 8 белги",
    'statsChartTitle': "Акыркы 30 күн",
    'statsIncome': "Киреше",
    'statsExpense': "Чыгаша",
    'statsProfit': "Пайда",
    'statsTotalsTitle': "Жалпы",
    'statsIngredientCost': "Чийки зат",
    'statsExternalExpenses': "Башка чыгашалар",
    'statsEmptyDesc':
        "Чыгарылыш жана чыгаша киргизилгенден кийин бул жерде график чыгат",
    'statsTrueCostTitle': "Продукциянын чыныгы өздүк наркы",
    'statsTrueCostInfoTitle': "Чыныгы өздүк нарк деген эмне?",
    'statsTrueCostInfoBody':
        "Эсептөө бетиндеги өздүк нарк чийки заттан гана эсептелет. Бирок продукция ижара, күйүүчү май, эмгек акы сыяктуу башка чыгашаларды да көтөрөт.\n\nЧыныгы өздүк нарк — чийки заттын үстүнө ошол чыгашалардын продукцияга тиешелүү үлүшү кошулганы.\n\nБөлүштүрүү киреше үлүшү боюнча: көбүрөөк акча алып келген продукция көбүрөөк чыгаша көтөрөт. Мисалы, башка чыгаша 300 000 сом болсо жана самса жалпы кирешенин 2/3 бөлүгүн берсе, ага 200 000 сом туура келет.\n\nСатуу баасын ушул сумманын үстүнө коюңуз — болбосо продукция зыян алып келет.",
    'notificationsTitle': "Билдирүүлөр",
    'notificationsMenuDesc': "Кабарлар жана эскертүүлөр",
    'notificationsEmptyTitle': "Билдирүү жок",
    'notificationsEmptyDesc': "Жаңы кабарлар ушул жерде көрүнөт",
    'notificationsMarkAllRead': "Баарын окулду деп белгилөө",
    'notificationsAllRead': "Баары окулду деп белгиленди",
    'notificationsDeleted': "Билдирүү өчүрүлдү",
    'notificationsSettings': "Билдирүү жөндөөлөрү",
    'notifPrefAll': "Бардык билдирүүлөр",
    'notifPrefAllDesc': "Күнүмдүк каалоо жана заказ эскертүүлөрүн башкарат",
    'notifPrefsNote':
        "Өчүрүлсө күнүмдүк каалоо жана заказ эскертүүлөрү келбейт. Кызматкер кошуу жана тутум кабарлары маанилүү — алар баары бир жеткирилет.",
    'ordersNewTitle': 'Жаңы заказ',
    'ordersEditTitle': 'Заказды оңдоо',
    'ordersDetailTitle': 'Заказ',
    'ordersTabToday': 'Бүгүн',
    'ordersTabTomorrow': 'Эртең',
    'ordersTabAll': 'Баары',
    'ordersFilterAll': 'Баары',
    'ordersStatusActive': 'Активдүү',
    'ordersStatusDelivered': 'Тапшырылды',
    'ordersStatusCancelled': 'Жокко чыгарылган',
    'ordersEmpty': 'Заказдар жок',
    'ordersEmptyDesc':
        'Биринчи заказды түзүңүз — кардарды жана продуктуларды киргизиңиз',
    'ordersPaid': 'Төлөндү',
    'ordersUnpaid': 'Төлөнгөн жок',
    'ordersPartiallyPaid': 'Аванс {paid} · Калдык {remaining}',
    'ordersDeliverAction': 'Тапшырылды',
    'ordersDeliverTitle': 'Заказды тапшыруу',
    'ordersRemainingLabel': 'Калдык',
    'ordersPaymentNowLabel': 'Азыр алынган төлөм',
    'ordersFillAll': 'Баарын',
    'ordersPayLater': 'Кийин төлөйт',
    'ordersPayLaterHint': 'Төлөмсүз тапшырылат — калдыгы кийин төлөнөт',
    'ordersDeliverConfirm': 'Тапшырылды',
    'ordersDelivered': 'Заказ тапшырылды',
    'ordersSelectCustomerRequired': 'Кардарды тандаңыз',
    'ordersPaymentAdded': 'Төлөм кошулду',
    'ordersDeliveredAt': 'Тапшырылган убакыт',
    'ordersAddPayment': 'Төлөм кошуу',
    'ordersPaymentAmountLabel': 'Төлөм суммасы',
    'ordersPaymentDateLabel': 'Төлөм убактысы',
    'ordersPaymentNoteLabel': 'Эскертүү',
    'ordersPaymentExceeds': 'Төлөм калдыктан ашпашы керек',
    'ordersPaymentsTitle': 'Төлөмдөр',
    'ordersNoPayments': 'Азырынча төлөм жок',
    'ordersItemsTitle': 'Продуктулар',
    'ordersProductLabel': 'Продукт',
    'ordersAddItem': 'Продукт кошуу',
    'ordersNoProducts': 'Адегенде Жөндөө бөлүмүнөн продукт кошуңуз',
    'ordersUnitPriceLabel': 'Бирдик баасы',
    'ordersCustomerTitle': 'Кардар',
    'ordersExistingCustomer': 'Учурдагы кардар',
    'ordersNewCustomer': 'Жаңы кардар',
    'ordersSelectCustomer': 'Кардарды тандаңыз',
    'ordersSearchCustomer': 'Аты же телефон...',
    'ordersNoCustomers': 'Кардар табылган жок',
    'ordersCustomerNameLabel': 'Аты',
    'ordersDeliveryTitle': 'Тапшыруу',
    'ordersDeliveryDateLabel': 'Дата',
    'ordersDeliveryTimeLabel': 'Убакыт',
    'ordersOtherDate': 'Башка дата',
    'ordersAdvanceLabel': 'Аванс (алдын ала төлөм)',
    'ordersAdvanceExceeds': 'Аванс жалпы суммадан ашпашы керек',
    'ordersRemainingAfterAdvance': 'Тапшырууда калат',
    'ordersTotalBelowPaid':
        'Жалпы сумма төлөнгөн суммадан ({paid}) аз болбошу керек',
    'ordersNoteLabel': 'Эскертүү',
    'ordersNotePlaceholder': 'Мисалы: тойго, эртең мененкиге даяр болсун',
    'ordersCreated': 'Заказ түзүлдү',
    'ordersUpdated': 'Заказ жаңыланды',
    'ordersCancelOrder': 'Жокко чыгаруу',
    'ordersCancelTitle': 'Заказ жокко чыгарылсынбы?',
    'ordersCancelDescription':
        'Заказ жокко чыгарылган абалга өтөт жана аны кайра активдештирүү мүмкүн эмес.',
    'ordersCancelledToast': 'Заказ жокко чыгарылды',
    'ordersDeleteDescription':
        'Заказ биротоло өчүрүлөт. Бул аракетти артка кайтаруу мүмкүн эмес.',
    'ordersDeletedToast': 'Заказ өчүрүлдү',
    'ordersNotFound': 'Заказ табылган жок',
    'ordersSummaryPaid': 'Төлөндү',
    'ordersNotActiveEdit': 'Активдүү заказды гана оңдоого болот',
    'ordersCreate': 'Жаңы заказ',
    'ordersTotalLabel': 'Жалпы',
    'ordersLoadMore': 'Көбүрөөк жүктөө',
    'customersTitle': 'Кардарлар',
    'customersNewTitle': 'Жаңы кардар',
    'customersEditTitle': 'Кардарды түзөтүү',
    'customersDetailTitle': 'Кардар',
    'customersEmpty': 'Кардарлар жок',
    'customersEmptyDesc': 'Биринчи кардарыңызды кошуңуз',
    'customersCreated': 'Кардар кошулду',
    'customersUpdated': 'Кардар жаңыланды',
    'customersDeleted': 'Кардар өчүрүлдү',
    'customersDeleteTitle': 'Кардар өчүрүлсүнбү?',
    'customersDeleteConfirm': 'Кардар толук өчүрүлөт. Улантасызбы?',
    'customersNoteLabel': 'Эскертүү',
    'customersNameLabel': 'Аты',
    'customersOrdersHistory': 'Заказдар тарыхы',
    'customersSearchHint': 'Аты же телефон боюнча издөө',
    'customersCreateOrder': 'Заказдар түзүү',
    'customersNotFound': 'Кардар табылган жок',
    'permManageOrders': 'Заказдар',
    'permManageOrdersDesc': 'Кардарлар менен Заказдар башкаруу',
    'noPermissionTitle': 'Уруксат жок',
    'featureNotEnabledTitle': 'Бөлүм күйгүзүлгөн эмес',
    'featureNotEnabledDesc':
        'Бул бөлүм аккаунтуңузда азырынча күйгүзүлгөн эмес.',
    'telegramLinkPromptTitle': 'Telegram\'ды туташтырыңыз',
    'telegramLinkPromptDesc':
        'Маанилүү билдирүүлөрдү өз убагында алуу үчүн жана керек болгондо сиз менен байланыша алуубуз үчүн Telegram аккаунтуңузду туташтырыңыз.',
    'telegramLinkPromptAction': 'Туташтыруу',
    'noPermissionDesc': 'Бул бөлүмгө уруксат берилген эмес',
    'quantityLabel': 'Sany',

    'devicesTitle': 'Түзмөктөр',
    'devicesMenuDesc': 'Активдүү сессиялар',
    'devicesEmptyTitle': 'Түзмөктөр жок',
    'devicesEmptyDesc': 'Активдүү сессиялар бул жерде көрүнөт',
    'deviceCurrent': 'Учурдагы',
    'deviceLastActive': 'Акыркы аракет',
    'deviceUnknown': 'Белгисиз түзмөк',
    'deviceRevoke': 'Чыгуу',
    'deviceRevokeTitle': 'Түзмөктөн чыгуу',
    'deviceRevokeConfirm': 'Бул түзмөктүн сессиясы аяктайт.',
    'deviceRevokeCurrentConfirm':
        'Бул учурдагы түзмөк. Чыксаңыз, системадан чыгасыз.',
    'deviceRevokedMsg': 'Түзмөк чыгарылды',
    'deviceRevokeFailed': 'Чыгаруу мүмкүн болбоду',
    'copyAction': 'Көчүрүү',
    'copiedMsg': 'Көчүрүлдү',
    'hello': 'Салам',
    'defaultUser': 'Колдонуучу',
    'bakery': 'Бизнес',
    'bakeries': 'Бизнестер',
    'selectBusiness': 'Бизнес тандаңыз',
    'selectBusinessSubtitle': 'Башкаргыңыз келген бизнести тандаңыз',
    'noBusiness': 'Азырынча бизнес жок',
    'createFirstBusiness':
        'Биринчи бизнесиңизди жасаңыз\nжана башкарууну баштаңыз',
    'addBusiness': 'Жаңы бизнес кошуу',
    'shopSettingsTitle': 'Бизнес жөндөөлөрү',
    'shopNameLabel': 'Бизнес аталышы',
    'shopNameHint': 'Мисалы: Нан дүкөнүм',
    'shopAddressLabel': 'Дарек',
    'shopAddressHint': 'Мисалы: Ташкент, Чиланзар',
    'shopUpdateSuccess': 'Бизнес жаңыланды',
    'shopDeleteButton': 'Бизнести жок кылуу',
    'shopDeleteTitle': 'Бизнести жок кылуу',
    'shopDeleteMessage':
        '«{name}» бизнесин жок кылгыңыз келеби? Бул аракетти кайтаруу мүмкүн эмес.',
    'shopDeleteSuccess': 'Бизнес жок кылынды',
    'manage': 'Башкаруу',
    'todayProfit': 'Бүгүнкү пайда',
    'todayLoss': 'Бүгүнкү зыян',
    'netRevenue': 'Түшүм',
    'expense': 'Чыгым',
    'baked': 'Бышырылган',
    'sack': 'Кап',
    'sold': 'Сатылган',
    'returned': 'Кайтарылган',
    'pcs': 'даана',
    'sacks': 'кап',
    'noBreadToday': 'Бүгүн нан бышырылган жок',
    'income': 'Киреше',
    'profit': 'Пайда',
    'productOut': 'Продукция чыгарылды',
    'productReturned': 'Продукция кайтарылды',
    'dashboardKpiOutput': 'Өнүм чыгымы',
    'dashboardKpiBatch': 'Топтом',
    'dashboardKpiSold': 'Сатылган',
    'dashboardKpiReturned': 'Кайтарылган',
    'dashboardCarouselEmptyTitle': 'Бүгүн азык-түлүк жасалган жок',
    'dashboardCarouselEmptySubtitle':
        'Жаңы партия түзгөнүңүздөн кийин бул жерде жалпы өндүрүш көрсөтүлөт',
    'productDetailProduced': 'Жалпы чыгарылды',
    'productDetailReturnedQty': 'Кайтарылган саны',
    'productDetailNetQty': 'Таза саны',
    'productDetailGross': 'Жалпы сумма',
    'productDetailReturnsAmount': 'Кайтарылган сумма',
    'productDetailNetAmount': 'Таза киреше',
    'productDetailBatchesTitle': 'ПАРТИЯЛАР',
    'productDetailReturnedSuffix': 'Кайтарылды:',
    'dashboardEmptyOutput': 'Чыгым жазылган эмес',
    'dashboardSectionOutput': 'Бүгүнкү чыгымдар',
    'dashboardTabOutput': 'Продукт чыгымы',
    'dashboardTabExpense': 'Сырткы чыгым',
    'dashboardEmptyExpense': 'Чыгаша жазылган эмес',
    'dashboardBatchUnitGeneric': 'партия',
    'currency': 'сом',
    'home': 'Башкы',
    'cashRegister': 'Тышкы чыгаша',
    'cashbox': 'Касса',
    'forgotPassword': 'Сырсөздү унуттуңузбу?',
    'forgotPasswordTitle': 'Сырсөздү калыбына келтирүү',
    'changePhoneTitle': 'Телефон номерин өзгөртүү',
    'changePhoneAction': 'Өзгөртүү',
    'changePhoneCurrent': 'Учурдагы номер',
    'changePhoneNewTitle': 'Жаңы номер',
    'changePhoneNewSubtitle': 'Жаңы номерге ырастоо коду жөнөтүлөт.',
    'changePhoneCodeTitle': 'Номерди ырастаңыз',
    'changePhoneSendCode': 'Код жөнөтүү',
    'changePhoneConfirm': 'Ырастоо жана сактоо',
    'changePhoneNotice': 'Код ырасталмайынча, эски номериңиз өзгөрбөйт.',
    'changePhoneSuccess': 'Телефон номери өзгөртүлдү.',
    'updateAvailableTitle': 'Жаңыртуу бар',
    'updateAvailableMessage':
        'Колдонмонун жаңы версиясы чыкты. Азыр жаңыртасызбы?',
    'updateAvailableMessageVersion':
        'Колдонмонун жаңы версиясы чыкты — {version}. Азыр жаңыртасызбы?',
    'updateNow': 'Жаңыртуу',
    'updateLater': 'Кийинчерээк',
    'forgotPasswordPhoneTitle': 'Телефон номериңиз',
    'forgotPasswordPhoneSubtitle':
        'Катталган номериңизди киргизиңиз — SMS аркылуу код жөнөтөбүз.',
    'forgotPasswordCodeTitle': 'Ырастоо коду',
    'forgotPasswordNewTitle': 'Жаңы сырсөз',
    'forgotPasswordNewSubtitle':
        'Жок дегенде 8 белгиден турган жаңы сырсөз ойлоп табыңыз.',
    'forgotPasswordSendCode': 'Код жөнөтүү',
    'forgotPasswordSave': 'Сактап кирүү',
    'newPasswordHint': 'Жаңы сырсөз',
    'dashboardProductCost': 'Продукция чыгымы',
    'yearly': 'Жылдык',
    'cashFilterClear': 'Чыпканы тазалоо',
    'cashEntryDetail': 'Жазуу',
    'cashEdit': 'Түзөтүү',
    'cashSaveChanges': 'Өзгөрүүлөрдү сактоо',
    'cashFilterTitle': 'Мезгилди тандаңыз',
    'cashFilterApply': 'Колдонуу',
    'cashCategoryRename': 'Атын өзгөртүү',
    'cashCategoryDeleteTitle': 'Категория өчүрүлсүнбү?',
    'cashCategoryInUse': 'Бул категория жазууларда колдонулган',
    'cashCreateIncomeSubtitle':
        'Түрүн тандап, сумманы киргизиңиз — тез жана түшүнүктүү.',
    'cashNetResult': 'Таза жыйынтык',
    'cashProfit': 'Пайда',
    'cashLoss': 'Зыян',
    'cashIncome': 'Киреше',
    'cashExpense': 'Чыгаша',
    'cashSettingsTitle': 'Касса жөндөөлөрү',
    'cashSettingsSubtitle':
        'Башкы беттеги операциялар кассага көчүрүлсүнбү — өзүңүз чечесиз.',
    'cashSettingTrackProduction': 'Продукция чыгымы кассага түшсүн',
    'cashSettingTrackProductionDesc':
        'Күндүк түшүм киреше, чийки зат наркы чыгаша болуп жазылат',
    'cashSettingTrackReturns': 'Кайтарым кассага түшсүн',
    'cashSettingTrackReturnsDesc':
        'Кайтарылган продукция суммасы чыгаша болуп жазылат',
    'cashAutoEntryHint':
        'Бул жазуу башкы беттен алынган — ошол жерден өзгөртүңүз',
    'cashCreateIncomeTitle': 'Киреше кошуу',
    'cashCreateExpenseTitle': 'Чыгаша кошуу',
    'cashDescriptionHint': 'Милдеттүү эмес түшүндүрмө',
    'cashEmptyTitle': 'Бул мезгилде кыймыл жок',
    'cashEmptyMessage':
        'Киреше же чыгаша кошуңуз — жыйынтык ушул жерде көрүнөт',
    'cashDeleteTitle': 'Жазуу өчүрүлсүнбү?',
    'cashDeleteMessage': 'Бул аракетти кайтарууга болбойт.',
    'cashNet': 'Таза жыйынтык',
    'statistics': 'Статистика',
    'orders': 'Буйрутмалар',
    'ordersComingSoon': 'Жакында',
    'ordersComingSoonDesc':
        'Буйрутмалар бөлүмү иштелүүдө.\nЖакын арада даяр болот!',
    'charts': 'Графиктер',
    'chartsScreenTitle': 'Толук графиктер',
    'chartRevenue': 'Киреше бөлүнүшү',
    'chartProduction': 'Өндүрүш',
    'chartExpenses': 'Чыгым бөлүнүшү',
    'chartProfitTrend': 'Пайда тренди',
    'reportScreenTitle': 'Отчёт',
    'reportPickRange': 'Аралык',
    'reportPickSingleDate': 'Күн',
    'reportChipToday': 'Бүгүн',
    'reportChipYesterday': 'Кечээ',
    'reportRangeLast7': '7 күн',
    'reportRangeLast30': '30 күн',
    'reportSectionSummary': 'Жалпы көрсөткүчтөр',
    'reportSectionReturnsByType': 'Кайтаруулар (түрү боюнча)',
    'reportSectionProducts': 'Өнүм боюнча',
    'reportGrossRevenue': 'Түшүм (кайтаруудан мурун)',
    'reportReturnsRecords': 'жазуу',
    'reportProductionRecords': 'Чыгым жазмалары',
    'reportEmptyReturns': 'Бул мезгилде кайтаруу жок',
    'reportEmptyProducts': 'Өнүм боюнча маалымат жок',
    'reportProductProduced': 'Чыгарылган',
    'reportExpandTypesCount': '{n} түр',
    'reportExpandProductsCount': '{n} өнүм',
    'profileTab': 'Профиль',
    'navHistory': 'Тарых',
    'historyTitle': 'Тарых',
    'historyTabCreated': 'Жаратылган',
    'historyTabReturns': 'Кайтарылган',
    'historyTabCash': 'Чыгашалар',
    'historyTotalReturns': 'Жалпы кайтарылган',
    'historyCreatedEmpty': 'Азырынча өнүм чыгымы жок',
    'historyReturnsEmpty': 'Азырынча кайтаруу жок',
    'returnDetailTitle': 'Кайтаруу',
    'noExpenseToday': 'Бүгүн чыгым жазылган жок',
    'addExpense': 'Чыгым',
    'expenseCreateTitle': 'Чыгым кошуу',
    'expenseCreateSubtitle': 'Түрүн тандаңыз, сумманы киргизиңиз.',
    'expenseCategorySearchHint': 'Издөө',
    'expenseAddCategory': 'Жаңы категория',
    'expenseAddCategoryTitle': 'Өзүңүз үчүн',
    'expenseAddCategoryNameHint': 'Мисалы: жарнама',
    'expenseAddCategorySave': 'Сактоо',
    'expenseSelectCategory': 'Түрү',
    'expenseAmountLabel': 'Сумма',
    'expenseDescriptionLabel': 'Эскертүү (милдеттүү эмес)',
    'expenseSubmit': 'Сактоо',
    'expenseCategoriesEmpty': 'Табылган жок',
    'expenseCategoriesLoadError': 'Жүктөлбөй калды',
    'daily': 'Күндүк',
    'weekly': 'Жумалык',
    'periodAll': 'Баары',
    'monthly': 'Айлык',
    'loss': 'Зыян',
    'noData': 'Маалымат жок',
    'production': 'Өндүрүш',
    'flourUsage': 'Ун чыгымы',
    'bakedBread': 'Бышырылган нан',
    'ingredients': 'Ингредиенттер',
    'salesAndReturns': 'Сатуу жана кайтаруу',
    'totalProduced': 'Жалпы өндүрүлгөн',
    'returns': 'Кайтаруу',
    'soldAuto': 'Сатылган (авто)',
    'returnAmount': 'Кайтаруу суммасы',
    'netIncome': 'Таза киреше',
    'expenses': 'Чыгымдар',
    'internalIngredients': 'Ички чыгымдар',
    'external': 'Тышкы',
    'total': 'Бардыгы',
    'settings': 'Жөндөөлөр',
    'breadTypes': 'Өнүм түрлөрү',
    'breadTypesDesc': 'Сатылган өнүм же кызмат түрлөрү — ар бирине баа',
    'products': 'Продукттар',
    'productsDesc': 'Ун, суу, туз, ачыткы, май...',
    'recipes': 'Рецепттер',
    'recipesDesc': 'Нан үчүн курамы жана өлчөмү',
    'settingsCardTypesTitle': 'Өнүм түрлөрүңүз',
    'settingsCardIngredientsTitle': 'Чийки зат',
    'settingsCardRecipesTitle': 'Эсептөө системасы',
    'settingsTypesDesc_default':
        'Сатылган өнүм жана кызмат түрлөрүн кошуңуз, бааларды башкарыңыз.',
    'settingsTypesDesc_bakery':
        'Мисалы: патир, самса, лаваш, тандыр... Ар бир түр үчүн өзүнчө баа.',
    'settingsTypesDesc_grill':
        'Мисалы: шашлык, люля, рулет... Ар бир позиция үчүн өзүнчө баа.',
    'settingsTypesDesc_restaurant':
        'Мисалы: тамактар, гарнирлер, суусундуктар... Меню боюнча тартиптеңиз.',
    'settingsIngredientsDesc_default':
        'Ингредиенттер жана чийки заттарды баасы жана өлчөмү менен киргизиңиз.',
    'settingsIngredientsDesc_bakery':
        'Ун, суу, туз, ачыткы, май — ар биринин баасы жана өлчөмү.',
    'settingsIngredientsDesc_grill':
        'Эт, татымалдар, май — ар биринин баасы жана өлчөмү.',
    'settingsIngredientsDesc_restaurant':
        'Өнүм жана ингредиенттер — кампа жана өзүнүн баасы менен байланышыңыз.',
    'settingsRecipesDesc_default':
        'Рецепттер жана өзүнүн баасы — ар бир өнүм үчүн маржа жана пайда.',
    'settingsRecipesDesc_bakery':
        'Ар бир өнүм үчүн ингредиенттер катышы жана өзүнүн баасы — пайда анык.',
    'settingsRecipesDesc_grill':
        'Ар бир тамак үчүн грамм жана өзүнүн баасы — баа жана пайда эсеби.',
    'settingsRecipesDesc_restaurant':
        'Тамак жана суусундуктар үчүн өзүнүн баасы жана сатуу — отчёттор автоматтык.',
    'setupJourneyTitle': 'Орнотуу тартиби',
    'setupJourneyHint':
        'Алды менен сатылган өнүм түрүн түзүңүз, андан кийин чийки зат жана бааларды киргизиңиз, акырында рецепт аркылуу эсептөөнү жөндөңүз — ошондо өзүнүн баасы жана пайда так болот.',
    'setupJourneyStepLabel1': 'Өнүм',
    'setupJourneyStepLabel2': 'Чийки зат',
    'setupJourneyStepLabel3': 'Эсептөө',
    'setupJourneyAllDone': 'Бардык кадамдар аткарылды',
    'settingsCardCompleted': 'Аткарылды',
    'recipeScreenTitle': 'Рецепттер',
    'recipeEmptyTitle': 'Азырынча рецепттер жок',
    'recipeEmptySubtitle':
        'Өнүм түрлөрү үчүн рецепт кошуңуз — өндүрүш эсеби так болот.',
    'recipeAddCta': 'Рецепт кошуу',
    'backToDashboard': 'Негизги бетке кайтуу',
    'recipeDeletedSnackbar': 'Рецепт өчүрүлдү',
    'recipeErrorSnackbar': 'Ката кетти',
    'recipeCreateTitle': 'Жаңы рецепт',
    'recipeStepProduct': 'Өнүм',
    'recipeStepBatch': 'Партия',
    'recipeStepIngredients': 'Курамы',
    'ingredientUsageTitle': 'Чийки зат сарпталышы',
    'ingredientUsageSubtitle': 'Ушул күнкү өндүрүшкө кеткен чийки зат',
    'ingredientUsageTotalCost': 'Чийки заттын жалпы наркы',
    'ingredientUsageProductions': '{n} өндүрүш',
    'ingredientUsageEmpty': 'Бул күнү өндүрүш болгон жок',
    'ingredientUsageHint': 'Сапты басыңыз — ар продуктка канча кеткени',
    'statsPeriodTotal': 'Мезгил жыйынтыгы',
    'statsChartHint': 'Мамычаны басыңыз — так сумма',
    'outletsTitle': 'Дүкөндөр',
    'sectionsDrawerTitle': 'Бөлүмдөр',
    'outletsBlockSubtitle': 'Ким канча алды, канча төлөдү',
    'outletsEmptyTitle': 'Дүкөндөр азырынча жок',
    'outletsEmptySubtitle':
        'Продукт тараткан дүкөндөрүңүздү кошуңуз — берилген продукт, төлөм жана калдык ушул жерде жүргүзүлөт.',
    'outletAdd': 'Дүкөн кошуу',
    'outletNew': 'Жаңы дүкөн',
    'outletEdit': 'Дүкөндү түзөтүү',
    'outletNameLabel': 'Дүкөн аты',
    'outletNameHint': 'Мисалы: Чорсу дүкөнү',
    'outletAddressHint': 'Көчө, багыт',
    'outletUseLocation': 'Жайгашкан жерди алуу',
    'outletLocationSaved': 'Жайгашкан жер алынды',
    'outletPhones': 'Телефон номерлери',
    'outletPhoneAdd': 'Номер кошуу',
    'outletNoteLabel': 'Эскертүү',
    'outletPhotoPick': 'Сүрөт тандоо',
    'outletPhotoRemove': 'Сүрөттү алып салуу',
    'outletSaved': 'Дүкөн сакталды',
    'outletDeleteTitle': 'Дүкөндү өчүрүү',
    'outletDeleteBody': '«{name}» өчүрүлсүнбү? Эсеп тарыхы сакталат.',
    'outletDelivered': 'Берилди',
    'outletPaid': 'Төлөндү',
    'outletReturned': 'Кайтты',
    'outletBalance': 'Калдык',
    'outletBalanceOwes': 'Дүкөн карызы',
    'outletBalancePrepaid': 'Алдын ала төлөнгөн',
    'outletBalanceSettled': 'Эсеп тең',
    'outletActionDeliver': 'Берүү',
    'outletActionReturn': 'Кайтаруу',
    'outletActionPay': 'Төлөм',
    'outletEntryDelivery': 'Продукт берилди',
    'outletEntryReturn': 'Продукт кайтты',
    'outletEntryPayment': 'Төлөм кабыл алынды',
    'outletEntryCashOnDelivery': 'Берүүдө накталай',
    'outletLedgerEmpty': 'Бул мезгилде жазуу жок',
    'outletFilterAll': 'Бүт мезгил',
    'outletDeliverTitle': 'Продукт берүү',
    'outletReturnTitle': 'Продукт кайтаруу',
    'outletPayTitle': 'Төлөм кабыл алуу',
    'outletItemsHint':
        'Өлчөмүн киргизиңиз — баа продукттан алынат, керек болсо өзгөртүңүз',
    'outletPaidNowLabel': 'Азыр накталай төлөндү',
    'outletPaidNowHint': '0 — карызга',
    'outletTotalLabel': 'Жалпы',
    'outletAmountLabel': 'Сумма',
    'outletEntrySaved': 'Жазылды',
    'outletEntryDeleteBody': 'Бул жазуу өчүрүлсүнбү? Калдык кайра эсептелет.',
    'outletValidationItems': 'Жок дегенде бир продукттун өлчөмүн киргизиңиз',
    'outletValidationAmount': 'Сумманы киргизиңиз',
    'outletPaidExceeds': 'Накталай сумма жалпыдан ашпасын',
    'cashSettingTrackOutlets': 'Дүкөндөр менен эсеп',
    'cashSettingTrackOutletsDesc':
        'Карызга берилген продукт — кассадан чыгым, дүкөн төлөмү — кириш',
    'dashboardOutletCredit': 'Дүкөн карызы',
    'outletEdgeHint': 'Бөлүмдөр',
    'recipeEditTitle': 'Эсепти түзөтүү',
    'recipeEditHint':
        'Чийки зат кошуңуз же өлчөмүн өзгөртүңүз — өздүк наркы кайра эсептелет',
    'recipeUpdateSuccess': 'Эсеп жаңыланды',
    'recipeEditPreviewTitle': 'Жаңы эсеп',
    'recipeStepMode': 'Эсеп түрү',
    'recipeModeQuestion': 'Бул продуктту кантип эсептейбиз?',
    'recipeModeSingleTitle': 'Бир даана',
    'recipeModeSingleSubtitle': '1 даана продукт курамы',
    'recipeModeSetTitle': 'Партия',
    'recipeModeSetSubtitle': 'Кап, блок, казан...',
    'recipeSetPickTitle': 'Сизге кайсы партия ыңгайлуу?',
    'recipeCustomUnitAdd': 'Өзүм',
    'recipeCustomUnitTitle': 'Өз партия бирдигиңиз',
    'recipeCustomUnitSubtitle':
        'Стикер тандап, ат бериңиз — сизге гана көрүнөт',
    'recipeCustomUnitNameHint': 'Мисалы: Табак, Тандыр',
    'recipeCustomUnitSaved': 'Бирдик кошулду',
    'recipeCustomUnitDeleteTitle': 'Бирдикти өчүрүү',
    'recipeCustomUnitDeleteBody': '«{name}» бирдиги өчүрүлсүнбү?',
    'recipeIngredientTapHint': 'Чийки затты басыңыз — тизмеге кошулат',
    'recipeValidationQuantityMissing': 'Ар бир чийки заттын өлчөмүн киргизиңиз',
    'recipeSingleIngredientTitle': 'Бир гана чийки зат',
    'recipeSingleIngredientBody':
        'Адатта продукттун курамында бир нече чийки зат болот. Калгандарын да кошосузбу?',
    'recipeSingleIngredientAddMore': 'Дагы кошуу',
    'recipeSingleIngredientSaveAnyway': 'Ушундай сактоо',
    'recipeSingleUnitMissing':
        'Бир даана эсеби үчүн «Даана» бирдиги табылган жок',
    'recipeSelectProductTitle': 'Кайсы өнүм үчүн?',
    'recipeSelectProductSubtitle':
        'Бир түрдү тандаңыз — ар бир түр үчүн бир рецепт.',
    'recipeAlreadyExists': 'Рецепт бар',
    'recipeBatchCarouselTitle': 'Партия бирдиги',
    'recipeBatchCarouselSubtitle':
        'Өндүрүштө кантип эсептейсиз: кап, блок, топтом...',
    'recipeOutputLabel': 'Өнүм саны',
    'recipeOutputHint': 'Мисалы: 100',
    'recipeOutputSectionTitle': 'Өнүм саны',
    'recipeOutputSectionHelper': '1 партиядан канча өнүм чыгат?',
    'recipeIngredientsSectionTitle': 'Бир партия үчүн чийки зат өлчөмү',
    'recipeOutputLabelDynamic': '1 {unit}тан канча өнүм чыгат?',
    'recipeIngredientsSectionTitleDynamic': '1 {unit} үчүн чийки зат өлчөмү',
    'recipeIngredientsSectionSubtitleDynamic':
        '1 {unit}га канча чийки зат кетерин көрсөтүңүз.',
    'recipeIngredientsSectionSubtitle':
        'Тандалган бирдикте бир партияга кеткен көлөмдөрдү киргизиңиз.',
    'recipeAddIngredient': 'Кошуу',
    'recipeCreateNewIngredientDivider': 'ЖЕ',
    'recipeCreateNewIngredient': 'Жаңы чийки зат кошуу',
    'recipeCreateNewIngredientShort': 'Жаңы',
    'recipeCreateNewIngredientHint':
        'Тизимде болбосо — ушул жерден кошуп коюңуз',
    'recipeValidationSelectProduct': 'Өнүм түрүн тандаңыз',
    'recipeValidationBatch': 'Партия бирдигин тандаңыз',
    'recipeValidationOutput': 'Чыгым санын киргизиңиз',
    'recipeValidationIngredients': 'Эң аз бир чийки зат кошуңуз',
    'recipeValidationDuplicateIngredient':
        'Ошол эле ингредиент эки жолу кошулган',
    'recipeSaveSuccess': 'Рецепт сакталды',
    'recipeRecipeBatchLine': '1 {unit} → {qty} даана',
    'recipeBack': 'Артка',
    'recipeIngredientSelectHint': 'Чийки зат',
    'recipeCardStatTitleOutput': 'Чыгым',
    'recipeCardStatTitleBatchCost': 'Партиянын өздүк наркы',
    'recipeCardStatTitleUnitCost': '1 даананын өздүк наркы',
    'recipeCardSectionIngredients': 'Курамы',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Рецептти өчүрүү?',
    'recipeDeleteConfirmBody':
        '«{name}» рецепти өчүрүлөт. Бул аракетти кайтаруу мүмкүн эмес.',
    'recipeCardTooltipOutput': 'Бир партиядан чыккан өнүм саны.',
    'recipeCardTooltipBatchCost':
        'Бир партия үчүн чийки заттын өзүнүн баасы (жалпы).',
    'recipeCardTooltipUnitCost':
        'Бир өнүм бирдигинин өзүнүн баасы (жалпы ÷ чыгым).',
    'productionDetailTitle': 'Партия толук маалымат',
    'productionDetailSummary': 'Бүгүн жабылган партия',
    'productionDetailBatch': 'Партия саны',
    'productionDetailOutput': 'Чыгым',
    'productionDetailFlour': 'Ун чыгымы',
    'productionDetailIngredientCost': 'Чийки зат баасы',
    'productionDetailSalesEstimate': 'Болжолдуу түшүм',
    'productionDetailBreakdown': 'Ингредиенттер боюнча',
    'productionDetailOneRecipeBatch': '1 партия (рецепт)',
    'productionDetailQtyTotal': 'Жалпы көлөм',
    'productionDetailGrams': '{g} г',
    'productionDetailPricePerUnit': 'Бирдик баасы',
    'productionDetailNoIngredients': 'Рецепт ингредиенттери жок же жүктөлбөдү.',
    'productionDetailReturnToday': 'Бүгүнкү кайтаруу (бул түр боюнча)',
    'productionDetailEdit': 'Оңдоо',
    'productionDetailEditSheetTitle': 'Партия жана кайтаруулар',
    'productionDetailEditBatchLabel': 'Бүгүнкү партия саны',
    'productionDetailEditReturnsTitle': 'Бул түр боюнча кайтаруулар (бүгүн)',
    'productionDetailEditNoReturns': 'Бүгүн бул түр боюнча кайтаруу жок',
    'productionDetailEditSaveBatch': 'Партияны сактоо',
    'productionDetailBatchUpdated': 'Партия жаңыланды',
    'productionDetailReturnDeleted': 'Кайтаруу өчүрүлдү',
    'productionDetailDeleteReturnTitle': 'Кайтарууну өчүрөсүзбү?',
    'productionDetailDeleteReturnBody':
        'Жазуу өчүрүлөт. Башкы бет жана суммалар жаңыланат.',
    'productionDetailDeleteProductionTitle': 'Чыгымды өчүрүү?',
    'productionDetailDeleteProductionBody':
        'Бул чыгым жазуусу өчүрүлөт. Ошол түр жана күнү боюнча башка партия калбаса, ошол күнгө жазылган бардык кайтаруулар да өчүрүлөт.',
    'productionDetailProductionDeleted': 'Чыгым өчүрүлдү',
    'productionOutTitle': 'Өнүм чыгымы',
    'productionOutStep1': 'Өнүм',
    'productionOutStep2': 'Топтом',
    'productionOutStep3': 'Жыйынтык',
    'productionOutStep1Title': 'Кайсы өнүм?',
    'productionOutStep1Subtitle': 'Эсептөөгө байланган өнүм түрүн тандаңыз.',
    'productionOutCategoryLabel': 'Өнүм түрү',
    'productionOutCategoryHint': 'Тандаңыз',
    'productionOutNoRecipeWarning':
        'Бул түр үчүн рецепт жок. Алдын ала «Эсептөө» бөлүмүндө рецепт түзүңүз.',
    'productionOutStep2Title': 'Партия көлөмү',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Бөлүнгөн сандар (мисалы: 1.5).',
    'productionOutBatchFieldLabel': '{unit} көлөмү',
    'productionOutSummaryTitle': 'Эсеп',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Чыгым',
    'productionOutIngredientsPreview': 'Чийки зат чыгымы',
    'productionOutCta': 'Чыгымды каттоо',
    'productionOutSuccess': '{qty} {unit} чыгым катталды',
    'productionOutValidationSelectProduct': 'Өнүм түрүн тандаңыз',
    'productionOutValidationNoRecipe': 'Бул түр үчүн рецепт жок',
    'productionOutValidationBatch': 'Партия көлөмү 0дон чоң болсун',
    'productionOutStep3Title': 'Текшерүү жана сактоо',
    'productionOutStep3Subtitle': 'Туура болсо, сактаңыз.',
    'productionOutNext': 'Кийинки',
    'productionOutSearchHint': 'Өнүм издөө',
    'productionOutSearchEmpty': 'Эч нерсе табылган жок',
    'returnCreateTitle': 'Өнүм кайтарылды',
    'returnCreateSubtitle':
        'Кайтарылган түр жана көлөмдү киргизиңиз. Түр тандалганда сату баасы автоматтык чыгат.',
    'returnProfitInfoTitle': 'Пайда жана эсеп',
    'returnProfitInfoBody':
        'Кайтаруу катталганда күндөлүк сатуу, түшүм жана пайда көрсөткүчтөрү (башкы бет жана отчеттор) ошого ылайык жаңыланат — бул чыныгы каржылык абалды чагылдырат.',
    'returnProfitInfoShort':
        'Өнүм кайтаруусун киргизүү пайданы туура эсептөө үчүн маанилүү.',
    'returnProductionLabel': 'Партия (чыгым)',
    'returnNoProductionForCategory':
        'Бул түр боюнча бүгүн чыгым жазылган жок. Алды менен чыгым киргизиңиз.',
    'returnSearchHint': 'Өнүм издөө',
    'returnSearchEmpty': 'Эч нерсе табылган жок',
    'returnCategoryLabel': 'Өнүм түрү',
    'returnQuantityTitle': 'Кайтарылган көлөм',
    'returnQuantitySubtitle': 'Бүтүн сан (дана) киргизиңиз.',
    'returnPriceLabel': 'Бир дана баасы',
    'returnReasonLabel': 'Себеп (милдеттүү эмес)',
    'returnReasonHint': 'Мисалы: кардар, сапат',
    'returnCta': 'Кайтарууну каттоо',
    'returnValidationSelectProduct': 'Өнүм түрүн тандаңыз',
    'returnValidationQty': 'Көлөм 0дон чоң болсун',
    'returnValidationPrice': 'Бааны туура киргизиңиз',
    'returnSuccess': 'Кайтаруу катталды',
    'returnPieceSuffix': 'дана',
    'returnTotalLabel': 'Кайтаруу суммасы',
    'returnAddReason': 'Себеп кошуу',
    'entryChange': 'Өзгөртүү',
    'productCategoriesTitle': 'Өнүм түрлөрү',
    'productCategoriesEmptyTitle': 'Азырынча өнүм түрлөрү жок',
    'productCategoriesEmptySubtitle':
        'Сатылган өнүм же кызмат түрлөрүн кошуңуз',
    'addProductCategoryModalTitle': 'Жаңы түр',
    'addProductCategoryModalSubtitle': 'Ат жана сатуу баасын киргизиңиз',
    'productCategoriesNameLabel': 'Өнүм аты',
    'productCategoriesNameHint': 'Мисалы: лаваш, сет-меню',
    'sellingPriceLabel': 'Сатуу баасы',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Валюта',
    'productCategoriesAddCta': 'Түр кошуу',
    'snackbarFillAllFields': 'Бардык талааларды толтуруңуз',
    'snackbarErrorGeneric': 'Ката кетти',
    'apiClientTimeout': 'Байланыш убактысы бүттү',
    'apiClientNoConnection': 'Интернет байланышы жок',
    'apiClientUnexpected': 'Күтүлбөгөн ката',
    'apiInvalidResponseFormat': 'Күтүлбөгөн жооп форматы',
    'actionAdd': 'Кошуу',
    'actionSave': 'Сактоо',
    'editProductCategoryModalTitle': 'Түрдү оңдоо',
    'editIngredientModalTitle': 'Чийки затты оңдоо',
    'snackbarCategoryAdded': '{name} кошулду',
    'snackbarCategoryDeleted': '{name} өчүрүлдү',
    'snackbarCategoryUpdated': '{name} жаңыланды',
    'ingredientsEmptyTitle': 'Азырынча чийки зат жок',
    'ingredientsEmptySubtitle':
        'Рецепт жана өздүк баа үчүн ат, өлчөм бирдиги жана 1 бирдик баасын киргизиңиз.',
    'addIngredientModalTitle': 'Жаңы чийки зат',
    'addIngredientModalSubtitle':
        'Ат, бирдик жана баа. Валютаны баанын жанындагы баскыч менен тандаңыз.',
    'ingredientNameLabel': 'Аталышы',
    'ingredientNameHint': 'Мисалы: ун, суу, туз',
    'ingredientUnitFieldLabel': 'Өлчөм бирдиги',
    'ingredientPricePerUnitLabel': '1 бирдик баасы',
    'ingredientPricePerUnitLabelDynamic': '1 {unit} баасын жазыңыз',
    'productSellingPriceLabelDynamic': '1 {unit} сатуу баасы',
    'ingredientUnit_kg': 'Килограмм (kg)',
    'ingredientUnit_gram': 'Грамм (g)',
    'ingredientUnit_litr': 'Литр (l)',
    'ingredientUnit_dona': 'Дана',
    'ingredientsAddCta': 'Чийки зат кошуу',
    'ingredientAddHeroTitle': 'Жаңы чийки зат',
    'ingredientPriceHintBanner':
        'Бааны тандалган бирдик боюнча толук киргизиңиз (мисалы, 1 кг, 1 л же 1 дана). Рецептте г же мл колдонсоңуз да, бул жерде жалпы баа сакталат.',
    'ingredientUnitChipsLabel': 'Өлчөм бирдиги',
    'snackbarIngredientAdded': '{name} кошулду',
    'snackbarIngredientDeleted': '{name} өчүрүлдү',
    'snackbarIngredientUpdated': '{name} жаңыланды',
    'ingredientPriceInfoTitle': 'Баа жөнүндө',
    'ingredientPriceInfoBody':
        'Чийки заттын баасын бирдикке карата киргизиңиз (1 кг, 1 дана же 1 л). Рецепттерде система грамм же мл өзү эсептейт.',
    'gotIt': 'Түшүнүктүү',
    'general': 'Жалпы',
    'manageAndSwitch': 'Башкаруу жана алмаштыруу',
    'staff': 'Кызматкерлер',
    'staffManagement': 'Персоналды башкаруу',
    'darkMode': 'Түнкү режим',
    'enabled': 'Күйгүзүлгөн',
    'disabled': 'Өчүрүлгөн',
    'language': 'Тил',
    'verifiedAccount': 'Ырасталган аккаунт',
    'verifiedAccountDesc':
        'Аккаунтуңуз ырасталган. TAQSEEM-дин бардык мүмкүнчүлүктөрү сиз үчүн ачык.',
    'aboutApp': 'Тиркеме жөнүндө',
    'aboutAppDescription':
        'TAQSEEM — чакан жана орто өндүрүш бизнестеринин өздүк наркын, пайдасын жана чыгымдарын так эсептөө тиркемеси.',
    'developer': 'Иштеп чыгуучу',
    'website': 'Веб-сайт',
    'support': 'Колдоо',
    'assetImagesPreview': 'Сүрөттөр (көрүнүш)',
    'version': 'Версия',
    'logout': 'Тутумдан чыгуу',
    'unknown': 'Белгисиз',
    'profileInfo': 'Профиль маалыматы',
    'profileInfoDesc': 'Телефон, почта жана Телеграм жөндөөлөрү',
    'phoneNumber': 'Телефон номери',
    'email': 'Эл. почта',
    'telegram': 'Телеграм',
    'linked': 'Байланган',
    'notLinked': 'Байланбаган',
    'link': 'Байлоо',
    'changePhoto': 'Сүрөттү өзгөртүү',
    'aboutTagline': 'Бизнесиңизди бир караштан башкарыңыз',
    'aboutWhyTitle': 'Эмне үчүн TAQSEEM?',
    'aboutWhyBody':
        'TAQSEEM — чакан жана орто өндүрүш бизнеси үчүн заманбап башкаруу тутуму. Күнүмдүк өндүрүш, чыгашалар, кайтарымдар жана таза кирешени бир жерден реалдуу убакытта көрүңүз.',
    'aboutFeaturesTitle': 'Негизги мүмкүнчүлүктөр',
    'featProductionTitle': 'Өндүрүш эсеби',
    'featProductionDesc': 'Күнүмдүк көлөм жана өздүк нарк көзөмөлү.',
    'featExpensesTitle': 'Чыгаша башкаруусу',
    'featExpensesDesc': 'Бардык чыгашаларды категория боюнча көзөмөлдөңүз.',
    'featReturnsTitle': 'Кайтарымдар',
    'featReturnsDesc': 'Кайтарылгандар жана жоготууларды так эсептеңиз.',
    'featReportsTitle': 'Статистика жана отчёттор',
    'featReportsDesc': 'Күнүмдүк, жумалык, айлык графиктер жана аналитика.',
    'featMultiShopTitle': 'Бир нече чекит',
    'featMultiShopDesc': 'Бир нече чекитти бир аккаунттан башкарыңыз.',
    'featRecipesTitle': 'Рецепттер',
    'featRecipesDesc': 'Рецепт жана ингредиент наркын автоматтык эсептөө.',
    'featMultiLangTitle': 'Көп тилдүү',
    'featMultiLangDesc': '7 тилде: кыргыз, өзбек, орус, казак ж.б.',
    'featDarkModeTitle': 'Караңгы / жарык режим',
    'featDarkModeDesc': 'Көзгө жагымдуу түнкү жана күндүзгү режимдер.',
    'aboutContactTitle': 'Биз менен байланышыңыз',
    'aboutTelegramChannel': 'Telegram каналы',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Колдоо',
    'aboutWebsite': 'Веб-сайт',
    'personalInfo': 'Жеке маалымат',
    'pressBackAgainToExit': 'Чыгуу үчүн дагы бир жолу басыңыз',
    'editAction': 'Түзөтүү',
    'editExpense': 'Чыгашаны түзөтүү',
    'deleteExpense': 'Чыгашаны өчүрүү',
    'deleteExpenseConfirm': 'Бул чыгашаны өчүрүүнү тастыктайсызбы?',
    'expenseDeleted': 'Чыгаша өчүрүлдү',
    'expenseUpdated': 'Чыгаша жаңыртылды',
    'expenseDeleteFailed': 'Өчүрүүдө ката',
    'expenseUpdateFailed': 'Жаңыртууда ката',
    'undo': 'Кайтаруу',
    'loginMethods': 'Кирүү ыкмалары',
    'editName': 'Атты өзгөртүү',
    'editEmail': 'Email өзгөртүү',
    'profileUpdated': 'Маалымат жаңыртылды',
    'invalidEmail': 'Email туура эмес',
    'nameRequired': 'Ат керек',
    'readOnly': 'Өзгөртүү мүмкүн эмес',
    'takePhoto': 'Сүрөт тартуу',
    'chooseFromGallery': 'Галереядан тандоо',
    'removePhoto': 'Сүрөттү өчүрүү',
    'removePhotoConfirm': 'Профиль сүрөтүн өчүрөсүзбү?',
    'remove': 'Өчүрүү',
    'uploadingPhoto': 'Жүктөлүүдө...',
    'photoUpdated': 'Сүрөт жаңыртылды',
    'photoRemoved': 'Сүрөт өчүрүлдү',
    'photoUploadFailed': 'Сүрөттү жүктөө мүмкүн болгон жок',
    'businessOwner': 'Бизнес ээси',
    'seller': 'Сатуучу',
    'deleteAccount': 'Аккаунтту жок кылуу',
    'deleteAccountDesc': 'Аккаунтуңузду толугу менен жок кылуу',
    'deleteAccountConfirm': 'Биротоло жок кылуу',
    'deleteAccountTitle': 'Аккаунтту жок кыласызбы?',
    'deleteAccountWarning':
        'Аккаунтуңуз жок кылынса, бардык дүкөндөрүңүз, эсептериңиз, рецепттериңиз жана маалыматтарыңыз толугу менен жок кылынат. Бул аракетти кайтарууга мүмкүн эмес.',
    'deleteAccountContinue': 'Улантуу',
    'deleteAccountFinalTitle': 'Акыркы ырастоо',
    'deleteAccountFinalWarning':
        'Бул акыркы мүмкүнчүлүк. Баскычты бассаңыз аккаунт жана бардык маалыматтар дароо жок кылынат.',
    'deleteAccountProcessing': 'Аккаунт жок кылынып жатат...',
    'deleteAccountSuccess': 'Аккаунт ийгиликтүү жок кылынды.',
    'deleteAccountFailed': 'Аккаунтту жок кылууда ката кетти.',
    'signInWithApple': 'Apple менен кирүү',
    'appleSignInFailed': 'Apple аркылуу кирүүдө ката.',
    'signInWithGoogle': 'Google менен кирүү',
    'googleSignInFailed': 'Google аркылуу кирүүдө ката.',
    'cancel': 'Жокко чыгаруу',
    'delete': 'Жок кылуу',
    'privacyPolicy': 'Купуялуулук саясаты',
    'privacyPolicyDesc': 'Жеке маалыматтарды коргоо',
    'termsOfService': 'Колдонуу шарттары',
    'termsOfServiceDesc': 'Кызмат көрсөтүү эрежелери',
    'contactSection': 'Байланыш',
    'socialChannels': 'Социалдык тармактарыбыз',
    'socialChannelsDesc': 'Жаңылыктар жана жарыялар',
    'supportContact': 'Техникалык колдоо',
    'supportContactDesc': 'Telegram аркылуу биз менен байланышыңыз',
    'account': 'Аккаунт',
    'logoutDesc': 'Аккаунттан чыгуу',
    'logoutConfirm': 'Системадан чыккыңыз келеби?',
    'madeInUzbekistan': 'Өзбекстанда жасалган',
    'goBack': 'Артка кайтуу',
    'onboardingTitle1': 'Каалаган бизнес үчүн',
    'onboardingDesc1':
        'Нан цехи, шашлыкхана, самсахана, кондитердик, фастфуд — баарын бир жерден башкарыңыз',
    'onboardingTitle2': 'Баа жана пайда эсеби',
    'onboardingDesc2':
        'Ар бир продуктун өздүк баасын так эсептеп, чыныгы пайданы билиңиз',
    'onboardingTitle3': 'Бизнесиңиз көзөмөлдө',
    'onboardingDesc3':
        'Сатуу, чыгым жана өндүрүштү реалдуу убакытта көзөмөлдөңүз',
    'skip': 'Өткөрүп жиберүү',
    'next': 'Кийинки',
    'getStarted': 'Баштоо',
    'welcomeBack': 'Кош келиңиз!',
    'loginSubtitle': 'Улантуу үчүн тутумга кириңиз',
    'password': 'Сыр сөз',
    'enterPhone': 'Телефонду киргизиңиз',
    'enterPassword': 'Сыр сөздү киргизиңиз',
    'loginButton': 'Кирүү',
    'noAccount': 'Аккаунт жокпу?',
    'registerLink': 'Катталыңыз',
    'tryAgain': 'Кайра аракет',
    'noInternet': 'Интернет туташуусунда ката',
    'appTagline': 'Кичи бизнес үчүн акылдуу тутум',
    'firstTimeHint': 'Биринчи жолу кирип жатасызбы? Алгач ',
    'createNewAccount': 'жаңы аккаунт түзүңүз',
    'registerTitle': 'Катталуу',
    'registerSubtitle': 'Бардык маалыматтарды киргизиңиз',
    'fullNameHint': 'Аты-жөнү',
    'enterName': 'Атыңызды киргизиңиз',
    'confirmPasswordHint': 'Сыр сөздү ырастаңыз',
    'passwordsNotMatch': 'Сыр сөздөр дал келбейт',
    'otpTitle': 'Кодду киргизиңиз',
    'otpSentTo': '4 орундуу ырастоо коду\n{phone}\nномерине жөнөтүлдү.',
    'resendCode': 'Кодду кайра жөнөтүү',
    'resendIn': 'Кайра жөнөтүү: {time}',
    'codeNotReceived': 'Код келбедиби?',
    'smsHelpTitle': 'SMS код келбедиби?',
    'smsHelpCauses': 'Жалпы себептер:',
    'smsSpamTitle': 'Spam папкасы',
    'smsSpamBody':
        'SMS бөлүмүндөгү «Spam» же «Керексиз» папкасын текшериңиз. Биздин SMS 4546 номерден келет.',
    'smsBalanceTitle': 'Uzmobile балансы',
    'smsBalanceBody':
        'Uzmobile операторунда баланс болбосо SIM карта SMS кабыл албашы мүмкүн.',
    'understood': 'Түшүндүм',
    'policyLoginPrefix': 'Кирүү менен ',
    'policyRegisterPrefix': 'Катталуу менен ',
    'policyAnd': ' жана ',
    'policySuffix': ' саясатын кабыл аласыз',
    'policyTerms': 'Шарттар',
    'policyPrivacy': 'Купуялык',
    'stepForm': 'Маалыматтар',
    'stepVerify': 'Ырастоо',
    'stepEnterApp': 'Колдонмого\nкирүү',
    'phoneExistsTitle': 'Номер катталган',
    'phoneExistsBody':
        '{phone} номери мурунтан катталган.\n\nОшол номер менен тутумга кириңиз.',
    'cancelShort': 'Жокко чыгаруу',
    'socialComingSoon': '{name} аркылуу кирүү жакында кошулат',
    'telegramConnecting': 'Туташууда...',
    'telegramConnectingHint': 'Telegram ачылууда',
    'telegramWaitingTitle': 'Telegram күтүлүүдө',
    'telegramWaitingHint':
        'Telegram-да телефон номериңизди жөнөтүп, колдонмого кайтуу баскычын басыңыз',
    'telegramOpenAgain': 'Telegram-ды кайра ачуу',
    'telegramRetry': 'Кайра аракет кылуу',
    'telegramBackToLogin': 'Кирүүгө кайтуу',
    'telegramSessionExpired': 'Убакыт бүттү. Кайра аракет кылыңыз.',
    'tgConnectTitle': 'Telegram кошуу',
    'tgConnectSubtitle':
        'Telegram аркылуу билдирүүлөрдү алуу үчүн аккаунтуңузду кошуңуз',
    'tgConnectStep1': 'Telegram жана ботубуз ачылат',
    'tgConnectStep2': 'Telegram-да «Start» баскычын басыңыз',
    'tgConnectStep3': 'Аккаунтуңуз автоматтык кошулат',
    'tgConnectOpen': 'Telegram ачуу',
    'tgConnectWaitingTitle': 'Telegram-да ырастаңыз',
    'tgConnectWaitingHint':
        'Telegram-да «Start» баскычын басыңыз. Кошулгандан кийин автоматтык кайтасыз.',
    'tgConnectSuccessTitle': 'Telegram кошулду!',
    'tgConnectSuccessHint':
        'Эми маанилүү билдирүүлөрдү Telegram аркылуу аласыз.',
    'tgConnectErrorTitle': 'Кошулган жок',
    'tgConnectErrorHint':
        'Бул Telegram аккаунту башка колдонуучуга байланган болушу мүмкүн. Кайра аракет кылыңыз.',
    'loginInfoPrefix': 'Мурда аккаунт жасабаган болсоңуз ',
    'loginInfoAction': 'Аккаунт Жасаңыз',
    'loginInfoSuffix': ' деп басыңыз',
    'tapMapToSelect': 'Жайгашуу тандоо үчүн картага басыңыз',
    'locationPermDenied':
        'Жайгашууга уруксат берилген эмес. Жөндөөлөргө өтүңүз.',
    'locationError': 'Жайгашууну аныктоодо ката чыкты',
    'tutorialStep1Title': 'Продукт кошуңуз',
    'tutorialStep1Desc': 'Өндүрүлүүчү продукт түрүн киргизиңиз',
    'tutorialStep2Title': 'Чийки зат кошуңуз',
    'tutorialStep2Desc': 'Рецепт үчүн ингредиенттерди киргизиңиз',
    'tutorialStep3Title': 'Эсеп жасаңыз',
    'tutorialStep3Desc': '1 продуктка чийки зат өлчөмүн киргизиңиз',
    'tutorialGoAction': 'Өтүү',
    'tutorialSkip': 'Өткөрүп жибер',
    'tutorialStep4Title': 'Чыгымды жазыңыз',
    'tutorialStep4Desc': 'Бүгүн канча продукт чыкканын киргизиңиз',
    'tutorialGoSetup': 'Жөндөөлөр баскычын басыңыз',
    'tutorialGoSetupSub': 'Продукт, чийки зат жана эсепти жөндөңүз',
    'tutorialTapAdd': 'Кошуу баскычын басыңыз',
    'tutorialProductIncomeTitle': 'Продукт кирими',
    'tutorialProductIncomeDesc':
        'Бүгүнкү продукт чыгарылышын ушул баскыч аркылуу каттаңыз',
    'tutorialOpenCardTitle': 'Бөлүмгө өтүңүз',
    'tutorialOpenCardDesc': 'Бул картаны басып, тиешелүү жөндөөгө кириңиз',
    'tutorialSettingsHintTitle': 'Адегенде жөндөңүз',
    'tutorialSettingsHintMessage':
        'Продукт жана чийки затты кошуңуз — тиркеме өздүк нарк жана кирешени өзү эсептейт.',
    'createBusiness': 'Бизнес түзүү',
    'businessTypeStep': 'Категория',
    'businessDetailsStep': 'Маалыматтар',
    'businessLocationStep': 'Жайгашуу',
    'selectBusinessType': 'Бизнес түрүн тандаңыз',
    'selectBusinessTypeDesc': 'Өзүңүзгө ылайык категорияны тандаңыз',
    'businessDetailsTitle': 'Бизнес жөнүндө',
    'businessDetailsDesc': 'Бизнесиңиздин негизги маалыматтарын киргизиңиз',
    'businessName': 'Бизнес аты',
    'businessDescHint': 'Кыскача сыпаттама (милдеттүү эмес)',
    'description': 'Сыпаттама',
    'address': 'Дарек',
    'businessLocationTitle': 'Жайгашуу',
    'businessLocationDesc':
        'GPS аркылуу жайгашуун сактаңыз же даректи кол менен киргизиңиз',
    'useGpsLocation': 'GPS аркылуу аныктоо',
    'fetchingLocation': 'Жайгашуу аныкталууда...',
    'locationSaved': 'Жайгашуу сакталды',
    'orManualAddress': 'же кол менен киргизиңиз',
    'addressHint': 'Мисалы: Ташкент ш., Амир Темур көч., 1',
    'locationOptionalNote': 'Жайгашуу милдеттүү эмес. Кийинчерек кошсо болот.',
    'businessCreated': 'Бизнес түзүлдү! 🎉',
    'businessCreatedDesc': '{name} ийгиликтүү түзүлдү.',
    'startWorking': 'Иштеп баштоо',
    'fieldRequired': 'Бул талаа милдеттүү',
    'continueWizard': 'Улантуу',
    'customBusinessTypeInfo': 'Бизнес түрүңүздү жазыңыз — биз эске алабыз',
    'customBusinessTypeHint': 'Мисалы: Пишириктер, Лимонад...',
    'businessNameHint': 'Мисалы: Борбордук наан цехи',
    'businessNameRequired': 'Бизнес атын киргизиңиз',
    'businessNameMinLength': 'Эң аз 2 символ',
    'selectCurrency': 'Валюта',
    'selectCurrencyDesc': 'Отчёттор жана баалар үчүн валюта',
    'gpsAutoDetectSubtitle': 'Учурдагы жайгашуунузду автоматтык аныктоо',
    'orDivider': 'же',
    'manualAddressLabel': 'Даректи кол менен киргизиңиз',
    'createBusinessSubmit': 'Бизнес түзүү',
    // ── Employees ──
    'employeesTitle': 'Кызматкерлер',
    'employeesMenuDesc': 'Кызматкерлер жана алардын уруксаттары',
    'addEmployee': 'Кызматкер кошуу',
    'employeeNameLabel': 'Кызматкердин аты',
    'employeePhoneLabel': 'Телефон номери',
    'employeePasswordLabel': 'Сырсөз',
    'employeesEmptyTitle': 'Азырынча кызматкер жок',
    'employeesEmptyDesc':
        'Биринчи кызматкериңизди кошуп, уруксаттарын жөндөңүз',
    'employeeSeatActive': 'Активдүү',
    'employeeSeatPastDue': 'Төлөм керек',
    'employeeSeatRenews': 'Жаңыланат: {date}',
    'employeeFreeSlotsLeft': 'Акысыз орун: {n} калды',
    'employeeNoFreeSlots': 'Акысыз орундар бүттү',
    'employeeFridayDiscount': 'Жума арзандатуусу −{percent}%',
    'employeeConfirmTitle': 'Кодду ырастаңыз',
    'employeeConfirmSentTo': '{phone} номерине 4 орундуу код жөнөтүлдү',
    'employeeCodeLabel': 'Ырастоо коду',
    'employeeConfirmBtn': 'Ырастоо',
    'employeeCreatedMsg': 'Кызматкер ийгиликтүү кошулду',
    'employeeRemoveTitle': 'Кызматкерди чыгаруу',
    'employeeRemoveConfirm': 'Бул кызматкер бизнеске кире албайт. Улантабызбы?',
    'employeeRemovedMsg': 'Кызматкер чыгарылды',
    'employeePermsTitle': 'Уруксаттар',
    'employeePermsDesc': 'Кызматкер кайсы бөлүмдөрдү башкара аларын тандаңыз',
    'employeePermsSaved': 'Уруксаттар сакталды',
    'employeeSaveBtn': 'Сактоо',
    'employeeContinueBtn': 'Улантуу',
    'permViewReports': 'Отчеттор',
    'permManageProducts': 'Азыктар',
    'permManageRecipes': 'Рецепттер',
    'permManageProduction': 'Өндүрүш',
    'permManageExpenses': 'Чыгымдар',
    'permManageSales': 'Сатуу / Кайтаруу',
    'languageSelectTitle': 'Тилди тандаңыз',
    'languageSelectSubtitle':
        '7 тил — англис, орус, кыргыз, өзбек (латын жана кирилл), казак жана түрк',
    'onboardingContinue': 'Улантуу',
    'authErrorGoogleNoToken':
        'Google аркылуу кирүү ишке ашпады. Кайра аракет кылыңыз.',
    'authErrorAppleNoToken':
        'Apple аркылуу кирүү ишке ашпады. Кайра аракет кылыңыз.',
    'authErrorGoogleUnsupported':
        'Бул түзмөктө Google аркылуу кирүү колдоого алынбайт.',
  };

  static const _tr = {
    'inventorySave': 'Kaydet',
    'inventoryAuto': 'Otomatik',
    'ratingYourPlace': 'Sıranız',
    'ratingLeaderNow': 'Liderdesiniz! Yerinizi koruyun',
    'ratingToNext': '{place}. sıraya çıkmak için {n} puan daha',
    'ratingWouldBe': 'Hesabınız doğrulansa şu an {place}. sırada olurdunuz',
    'ratingNotListedShort':
        'Sıralamada yalnızca doğrulanmış işletmeler görünür. Puanlarınız birikiyor.',
    'ratingLeaders': 'Liderler',
    'ratingBusinessesCount': '{n} işletme',
    'ratingPlaceLabel': 'Sıra',
    'ratingPointsLabel': 'Puan',
    'ratingPreviewTitle': 'Sıralamada böyle görünürsünüz',
    'ratingExtraInfo': 'Ek bilgiler',
    'ratingPhoneMissingTitle': 'Telefon numarası bağlı değil',
    'ratingPhoneMissingBody':
        'Telefon numarasıyla değil, e-posta ile kayıt oldunuz. Numaranın sıralamada görünmesi için profilinize telefon numaranızı ekleyin.',
    'ratingPhoneLink': 'Numara ekle',
    'linkPhoneAction': 'Bağla',
    'linkPhoneTitle': 'Telefon numarası ekle',
    'linkPhoneNewTitle': 'Telefon numaranız',
    'linkPhoneSubtitle':
        'Numaranıza doğrulama kodu gönderilir. Sonra bu numarayla da giriş yapabilirsiniz.',
    'linkPhoneSuccess': 'Telefon numarası bağlandı.',
    'imagePick': 'Fotoğraf seç',
    'imageChange': 'Fotoğrafı değiştir',
    'imageRemove': 'Fotoğrafı kaldır',
    'ratingTitle': 'Sıralama',
    'ratingPoints': 'puan',
    'ratingMyRank': '{total} işletme içinde {rank}. sıra',
    'ratingPlace': '{rank}. sıra',
    'ratingHistory': 'Puan geçmişi',
    'ratingRules': 'Sıralama kuralları',
    'ratingSettings': 'Sıralama ayarları',
    'ratingEmpty': 'Sıralamada henüz işletme yok',
    'ratingYou': 'siz',
    'ratingReasonProduction': 'Üretim yapılan gün için',
    'ratingReasonSetup': 'Ayarları eksiksiz yaptığı için',
    'ratingReasonOther': 'Bonus puan',
    'ratingAwardTitle': 'Puan eklendi!',
    'ratingAwardTotal': 'Toplam: {n} puan',
    'ratingAwardOk': 'Harika!',
    'ratingRulesIntro': 'Puan nasıl toplanır?',
    'ratingRuleProductionTitle': 'Her gün üretim',
    'ratingRuleProductionDesc':
        'Üretim kaydı girilen her gün için — günde bir kez.',
    'ratingRuleSetupTitle': 'Ayarları tamamlama',
    'ratingRuleSetupDesc': 'Ürün, hammadde ve tarif eklediğinizde — bir kez.',
    'ratingRulesNoteTitle': 'Önemli',
    'ratingRulesNote3': 'Puanlar eşitse, daha önce katılan işletme üstte olur.',
    'ratingRulesNote4': '1., 2. ve 3. sıralar ayrıca vurgulanır.',
    'ratingSettingsAuto':
        'İşletme adı, fotoğrafı ve puanı sıralamada otomatik görünür. Aşağıdan başka neyin görüneceğini seçin.',
    'ratingBusinessPhoto': 'İşletme fotoğrafı',
    'ratingShowPhone': 'Telefon numarası görünsün',
    'ratingShowProducts': 'Ürünler görünsün',
    'ratingShowProductsHint':
        'Ürün çeşitleri fotoğraflarıyla görünür. Fotoğrafları Ayarlar → Ürünler bölümünden ekleyin.',
    'ratingShowLocation': 'Konum görünsün',
    'ratingLocationDetect': 'Belirle',
    'ratingLocationUpdate': 'Güncelle',
    'ratingLocationNone': 'Konum henüz belirlenmedi',
    'ratingSettingsSaved': 'Ayarlar kaydedildi',
    'ratingCall': 'Ara',
    'ratingOpenMap': 'Haritada',
    'ratingProducts': 'Ürünler',
    'ratingNoExtraInfo': 'İşletme ek bilgi paylaşmadı.',
    'ratingHistoryEmpty': 'Henüz puan yok',
    'ratingNotListedTitle': 'Henüz sıralamada değilsiniz',
    'ratingNotListedBody':
        'Sıralamada yalnızca doğrulanmış işletmeler görünür. Puanlarınız yine de birikir — hesabınız doğrulanınca hemen yerinizi alırsınız.',
    'ratingEmptyHint': 'Doğrulanmış işletmeler burada görünür.',
    'ratingReasonVerified': 'Hesap doğrulandığı için',
    'ratingRuleVerifiedTitle': 'Doğrulanmış hesap',
    'ratingRuleVerifiedDesc': 'Hesabınız doğrulandığında — her dönem için.',
    'ratingRulesNote1': 'Sıralamada yalnızca doğrulanmış işletmeler görünür.',
    'ratingRulesNote2':
        'Puanlar tüm işletmelerde birikir — doğrulandıktan sonra topladığınız puanlarla sıralamaya girersiniz.',
    'ratingTotalPoints': 'Toplam puan',
    'inventoryTitle': 'Hammadde deposu',
    'inventoryTotalValue': 'Depo değeri',
    'inventoryLowCount': '{n} tanesi azaldı',
    'inventoryEmptyTitle': 'Depo henüz boş',
    'inventoryEmptySubtitle':
        'Hammadde aldığınızda giriş yapın — stok ve fiyat otomatik hesaplanır',
    'inventoryRestock': 'Giriş',
    'inventoryRestockTitle': 'Hammadde girişi',
    'inventoryHistory': 'Giriş geçmişi',
    'inventoryLow': 'Az kaldı',
    'inventoryOut': 'Bitti',
    'inventoryDaysLeft': '~{n} gün yeter',
    'inventoryStock': 'Stok',
    'inventoryUnitPrice': 'Birim fiyatı',
    'inventoryValue': 'Değeri',
    'inventoryCount': 'Sayım',
    'inventoryCountHint': 'Depoda gerçekte ne kadar var?',
    'inventoryCountSaved': 'Stok güncellendi',
    'inventoryMinStock': 'Uyarı eşiği',
    'inventoryMinStockAuto': 'Otomatik — 2 günden az yeterse',
    'inventoryNewIngredient': 'Yeni hammadde',
    'inventoryQuantity': 'Miktar',
    'inventoryTotalAmount': 'Toplam tutar',
    'inventoryCashNote': 'Tutar kasaya gider olarak yazılır',
    'inventoryRestockSaved': 'Giriş kaydedildi',
    'inventorySearchHint': 'Hammadde veya not',
    'inventoryTypeAll': 'Tümü',
    'inventoryTypeConsumption': 'Tüketim',
    'inventoryHistoryEmpty': 'Hiçbir şey bulunamadı',
    'inventoryDeleteTitle': 'Giriş silinsin mi?',
    'inventoryDeleteBody': 'Depo stoku ve kasa gideri de geri alınır.',
    'inventoryLowBanner': 'Azaldı: {names}',
    'inventoryRemaining': 'Stok: {v}',
    'inventoryDate': 'Tarih',
    'inventoryToday': 'Bugün',
    'inventoryPickIngredient': 'Hammadde seçin',
    'inventoryValidation': 'Miktar ve tutarı girin',
    'recipeKindPickTitle': 'Ne oluşturalım?',
    'recipeKindSingleTitle': 'Tek ürün',
    'recipeKindSingleSubtitle': '1 partiden tek ürün çıkar',
    'recipeKindMixTitle': 'Karma parti',
    'recipeKindMixSubtitle': '1 partiden birkaç farklı ürün çıkar',
    'recipeSectionSingle': 'Ürün tarifleri',
    'recipeSectionMix': 'Karma partiler',
    'mixCreateTitle': 'Karma parti',
    'mixEditTitle': 'Karma partiyi düzenle',
    'mixProductsTitle': 'Hangi ürünler çıkıyor?',
    'mixProductsHint': 'En az 2. Kendi tarifi olan ürünler de eklenebilir.',
    'mixUnitTitle': 'Parti birimi',
    'mixCopyFrom': 'Tariften al:',
    'mixCopyConfirmTitle': 'Hammadde değiştirilsin mi?',
    'mixCopyConfirmAction': 'Değiştir',
    'mixValidationProducts': 'En az 2 ürün ekleyin',
    'mixNameLabel': 'Adı',
    'mixNameHint': 'Örn: Normal hamur',
    'mixUnitCostTitle': '1 adet maliyeti (satış değerine göre)',
    'recipeOutputsAddCount': 'Ekle ({n})',
    'mixCopyConfirmBody': 'Mevcut liste «{name}» hammaddesiyle değiştirilecek.',
    'mixBatchCost': '1 {unit} maliyeti',
    'productionOutRecipeLabel': 'Ne hazırlandı?',
    'productionOutNoRecipes':
        'Henüz hesaplama yok. Önce «Hesaplama» bölümünde tarif oluşturun.',
    'productionOutItemsTitle': 'Ne çıktı?',
    'productionOutItemsHint':
        'Olağan dağılıma göre dolduruldu. Bugün farklıysa adedi değiştirin.',
    'productionOutItemsReset': 'Olağana dön',
    'productionSettingsTitle': 'Üretim ayarları',
    'productionSettingWithoutRecipe': 'Tarifsiz ürünler',
    'productionSettingWithoutRecipeDesc':
        'Tarifi olmayan ürünü de üretime kaydet — yalnızca adet girilir',
    'productionOutQtyTitle': 'Kaç adet çıktı?',
    'productionOutEnableWithoutRecipe': 'Tarifsiz girişi aç',
    'productionOutItemsEmpty': 'En az bir ürünün adedini girin',
    'productionOutTotalPieces': 'Toplam çıkan',
    'productionOutSaveChanges': 'Değişiklikleri kaydet',
    'productionEditTitle': 'Üretimi düzenle',
    'productionDetailProducts': 'Ürünlere göre',
    'recipeOutputsAdd': 'Başka ürün ekle',
    'recipeOutputsAddHint': 'Bir partiden birkaç farklı ürün çıkıyorsa',
    'recipeOutputsMultiHint':
        'Bu olağan dağılımdır, üretim girerken değiştirilebilir. Maliyet ürünlere satış değerine göre bölünür.',
    'recipeOutputsPickTitle': 'Başka hangi ürün çıkıyor?',
    'recipeOutputsPickEmpty':
        'Eklenecek boş ürün yok. Önce «Ürünler» bölümünde yeni ürün oluşturun.',
    'shopAddressLoading': "Adres belirleniyor…",
    // Biznes yaratish — nom va joylashuv.
    'shopNameQuestion': "İşletmenizin adı ne?",
    'shopOptional': "isteğe bağlı",
    'shopMyLocation': "Konumum",
    'shopPickOnMap': "Haritadan",
    'shopConfirmLocation': "Bu konumu seç",
    'shopMoveMapHint': "Haritayı kaydırın — işaret tam yeri göstersin",
    'shopLocationChange': "Değiştir",
    // Kirish oqimi va tanishtiruv (phone-first auth).
    'authPhoneTitle': "Telefon numaranız",
    'authPasswordTitle': "Şifrenizi girin",
    'authLoginWithCode': "Şifrenizi mi unuttunuz? SMS koduyla giriş yapın",
    'authCodeTitle': "SMS kodunu girin",
    'authCodeSentTo': "{phone} numarasına 4 haneli kod gönderildi",
    'authChangeNumber': "Numarayı değiştir",
    'authSetPasswordSubtitle':
        "Bir dahaki sefere hızlı giriş için şifre belirleyin. Bunu daha sonra da yapabilirsiniz.",
    'authRepeatPassword': "Şifreyi tekrarlayın",
    'authPasswordsMismatch': "Şifreler eşleşmiyor",
    'authSave': "Kaydet",
    'authLater': "Daha sonra",
    'ob1a': "Fırın, börekçi, kebapçı ve diğerleri",
    'ob1b': "Birden fazla işletme tek uygulamada",
    'ob1c': "Çalışanlarla birlikte çalışma",
    'ob2a': "Tarifle maliyet — otomatik",
    'ob2b': "Her ürünün net kârı",
    'ob2c': "Hammadde tüketimi takibi",
    'ob3a': "Günlük üretim ve satış",
    'ob3b': "Kasa: gelir ve gider",
    'ob3c': "Sipariş ve mağaza kontrolü",
    'changePasswordTitle': "Şifre değiştir",
    'changePasswordMenuDesc': "Giriş şifresini güncelle",
    'setPasswordTitle': "Şifre belirle",
    'setPasswordHint':
        "Giriş yaptınız. Şimdi yeni bir şifre belirleyin — bir dahaki sefere onunla girersiniz.",
    'currentPasswordHint': "Mevcut şifre",
    'passwordChangedSuccess': "Şifre değiştirildi",
    'passwordMinHint': "En az 8 karakter",
    'statsChartTitle': "Son 30 gün",
    'statsIncome': "Gelir",
    'statsExpense': "Gider",
    'statsProfit': "Kâr",
    'statsTotalsTitle': "Toplam",
    'statsIngredientCost': "Hammadde",
    'statsExternalExpenses': "Diğer giderler",
    'statsEmptyDesc':
        "Üretim ve gider girildikten sonra burada grafik görünecek",
    'statsTrueCostTitle': "Ürünün gerçek maliyeti",
    'statsTrueCostInfoTitle': "Gerçek maliyet nedir?",
    'statsTrueCostInfoBody':
        "Hesaplama sayfasındaki maliyet yalnızca hammaddeden hesaplanır. Ancak ürün kira, yakıt, maaş gibi diğer giderleri de üstlenir.\n\nGerçek maliyet — hammaddenin üzerine bu giderlerin ürüne düşen payının eklenmiş hâlidir.\n\nDağıtım gelir payına göre: daha çok para getiren ürün daha çok gider üstlenir. Örneğin diğer giderler 300 000 som ise ve samsa toplam gelirin 2/3'ünü sağladıysa, ona 200 000 som düşer.\n\nSatış fiyatını bu tutarın üzerinde tutun — aksi hâlde ürün zarar ettirir.",
    'notificationsTitle': "Bildirimler",
    'notificationsMenuDesc': "Mesajlar ve hatırlatmalar",
    'notificationsEmptyTitle': "Bildirim yok",
    'notificationsEmptyDesc': "Yeni mesajlar burada görünecek",
    'notificationsMarkAllRead': "Tümünü okundu işaretle",
    'notificationsAllRead': "Tümü okundu olarak işaretlendi",
    'notificationsDeleted': "Bildirim silindi",
    'notificationsSettings': "Bildirim ayarları",
    'notifPrefAll': "Tüm bildirimler",
    'notifPrefAllDesc': "Günlük dilek ve sipariş hatırlatmalarını yönetir",
    'notifPrefsNote':
        "Kapatılırsa günlük dilek ve sipariş hatırlatmaları gelmez. Çalışan ekleme ve sistem mesajları önemlidir — onlar yine de iletilir.",
    'ordersNewTitle': 'Yeni sipariş',
    'ordersEditTitle': 'Siparişi düzenle',
    'ordersDetailTitle': 'Sipariş',
    'ordersTabToday': 'Bugün',
    'ordersTabTomorrow': 'Yarın',
    'ordersTabAll': 'Tümü',
    'ordersFilterAll': 'Tümü',
    'ordersStatusActive': 'Aktif',
    'ordersStatusDelivered': 'Teslim edildi',
    'ordersStatusCancelled': 'İptal edildi',
    'ordersEmpty': 'Sipariş yok',
    'ordersEmptyDesc': 'İlk siparişi oluşturun — müşteri ve ürünleri girin',
    'ordersPaid': 'Ödendi',
    'ordersUnpaid': 'Ödenmedi',
    'ordersPartiallyPaid': 'Kapora {paid} · Kalan {remaining}',
    'ordersDeliverAction': 'Teslim edildi',
    'ordersDeliverTitle': 'Siparişi teslim et',
    'ordersRemainingLabel': 'Kalan',
    'ordersPaymentNowLabel': 'Şimdi alınan ödeme',
    'ordersFillAll': 'Tamamı',
    'ordersPayLater': 'Sonra ödeyecek',
    'ordersPayLaterHint': 'Ödemesiz teslim edilir — kalan daha sonra ödenir',
    'ordersDeliverConfirm': 'Teslim edildi',
    'ordersDelivered': 'Sipariş teslim edildi',
    'ordersSelectCustomerRequired': 'Müşteri seçin',
    'ordersPaymentAdded': 'Ödeme eklendi',
    'ordersDeliveredAt': 'Teslim zamanı',
    'ordersAddPayment': 'Ödeme ekle',
    'ordersPaymentAmountLabel': 'Ödeme tutarı',
    'ordersPaymentDateLabel': 'Ödeme zamanı',
    'ordersPaymentNoteLabel': 'Not',
    'ordersPaymentExceeds': 'Ödeme kalan tutarı aşmamalı',
    'ordersPaymentsTitle': 'Ödemeler',
    'ordersNoPayments': 'Henüz ödeme yok',
    'ordersItemsTitle': 'Ürünler',
    'ordersProductLabel': 'Ürün',
    'ordersAddItem': 'Ürün ekle',
    'ordersNoProducts': 'Önce Kurulum bölümünden ürün ekleyin',
    'ordersUnitPriceLabel': 'Birim fiyat',
    'ordersCustomerTitle': 'Müşteri',
    'ordersExistingCustomer': 'Mevcut müşteri',
    'ordersNewCustomer': 'Yeni müşteri',
    'ordersSelectCustomer': 'Müşteri seçin',
    'ordersSearchCustomer': 'İsim veya telefon...',
    'ordersNoCustomers': 'Müşteri bulunamadı',
    'ordersCustomerNameLabel': 'İsim',
    'ordersDeliveryTitle': 'Teslimat',
    'ordersDeliveryDateLabel': 'Tarih',
    'ordersDeliveryTimeLabel': 'Saat',
    'ordersOtherDate': 'Başka tarih',
    'ordersAdvanceLabel': 'Kapora (ön ödeme)',
    'ordersAdvanceExceeds': 'Kapora toplam tutarı aşmamalı',
    'ordersRemainingAfterAdvance': 'Teslimde kalan',
    'ordersTotalBelowPaid': 'Toplam tutar, ödenmiş tutardan ({paid}) az olamaz',
    'ordersNoteLabel': 'Not',
    'ordersNotePlaceholder': 'Örn: düğün için, sabaha hazır olsun',
    'ordersCreated': 'Sipariş oluşturuldu',
    'ordersUpdated': 'Sipariş güncellendi',
    'ordersCancelOrder': 'İptal et',
    'ordersCancelTitle': 'Sipariş iptal edilsin mi?',
    'ordersCancelDescription':
        'Sipariş iptal edildi durumuna geçer ve yeniden etkinleştirilemez.',
    'ordersCancelledToast': 'Sipariş iptal edildi',
    'ordersDeleteDescription':
        'Sipariş kalıcı olarak silinir. Bu işlem geri alınamaz.',
    'ordersDeletedToast': 'Sipariş silindi',
    'ordersNotFound': 'Sipariş bulunamadı',
    'ordersSummaryPaid': 'Ödenen',
    'ordersNotActiveEdit': 'Yalnızca aktif siparişler düzenlenebilir',
    'ordersCreate': 'Yeni sipariş',
    'ordersTotalLabel': 'Toplam',
    'ordersLoadMore': 'Daha fazla yükle',
    'customersTitle': 'Müşteriler',
    'customersNewTitle': 'Yeni müşteri',
    'customersEditTitle': 'Müşteriyi düzenle',
    'customersDetailTitle': 'Müşteri',
    'customersEmpty': 'Müşteri yok',
    'customersEmptyDesc': 'İlk müşterinizi ekleyin',
    'customersCreated': 'Müşteri eklendi',
    'customersUpdated': 'Müşteri güncellendi',
    'customersDeleted': 'Müşteri silindi',
    'customersDeleteTitle': 'Müşteri silinsin mi?',
    'customersDeleteConfirm':
        'Müşteri kalıcı olarak silinecek. Devam edilsin mi?',
    'customersNoteLabel': 'Not',
    'customersNameLabel': 'İsim',
    'customersOrdersHistory': 'Sipariş geçmişi',
    'customersSearchHint': 'İsim veya telefona göre ara',
    'customersCreateOrder': 'Sipariş oluştur',
    'customersNotFound': 'Müşteri bulunamadı',
    'permManageOrders': 'Siparişler',
    'permManageOrdersDesc': 'Müşteri ve sipariş yönetimi',
    'noPermissionTitle': 'Yetki yok',
    'featureNotEnabledTitle': 'Bölüm etkin değil',
    'featureNotEnabledDesc': 'Bu bölüm hesabınızda henüz etkin değil.',
    'telegramLinkPromptTitle': 'Telegram\'ı bağlayın',
    'telegramLinkPromptDesc':
        'Önemli mesajları zamanında almanız ve gerektiğinde sizinle iletişime geçebilmemiz için Telegram hesabınızı bağlayın.',
    'telegramLinkPromptAction': 'Bağla',
    'noPermissionDesc': 'Bu bölüme erişim izniniz yok',
    'quantityLabel': 'Miktar',

    'devicesTitle': 'Cihazlar',
    'devicesMenuDesc': 'Aktif oturumlar',
    'devicesEmptyTitle': 'Cihaz yok',
    'devicesEmptyDesc': 'Aktif oturumlar burada görünür',
    'deviceCurrent': 'Mevcut',
    'deviceLastActive': 'Son etkinlik',
    'deviceUnknown': 'Bilinmeyen cihaz',
    'deviceRevoke': 'Çıkar',
    'deviceRevokeTitle': 'Cihazdan çıkar',
    'deviceRevokeConfirm': 'Bu cihazın oturumu sonlandırılacak.',
    'deviceRevokeCurrentConfirm':
        'Bu geçerli cihaz. Çıkarırsanız oturumunuz kapanır.',
    'deviceRevokedMsg': 'Cihaz çıkarıldı',
    'deviceRevokeFailed': 'Çıkarılamadı',
    'copyAction': 'Kopyala',
    'copiedMsg': 'Kopyalandı',
    'hello': 'Merhaba',
    'defaultUser': 'Kullanıcı',
    'bakery': 'İşletme',
    'bakeries': 'İşletmeler',
    'selectBusiness': 'İşletme seçin',
    'selectBusinessSubtitle': 'Yönetmek istediğiniz işletmeyi seçin',
    'noBusiness': 'Henüz işletme yok',
    'createFirstBusiness': 'İlk işletmenizi oluşturun\nve yönetmeye başlayın',
    'addBusiness': 'Yeni işletme ekle',
    'shopSettingsTitle': 'İşletme ayarları',
    'shopNameLabel': 'İşletme adı',
    'shopNameHint': 'Örn: Fırınım',
    'shopAddressLabel': 'Adres',
    'shopAddressHint': 'Örn: Taşkent, Çilanzar',
    'shopUpdateSuccess': 'İşletme güncellendi',
    'shopDeleteButton': 'İşletmeyi sil',
    'shopDeleteTitle': 'İşletmeyi sil',
    'shopDeleteMessage':
        '«{name}» işletmesini silmek istiyor musunuz? Bu işlem geri alınamaz.',
    'shopDeleteSuccess': 'İşletme silindi',
    'manage': 'Yönet',
    'todayProfit': 'Bugünkü kâr',
    'todayLoss': 'Bugünkü zarar',
    'netRevenue': 'Hasılat',
    'expense': 'Gider',
    'baked': 'Pişirilen',
    'sack': 'Çuval',
    'sold': 'Satılan',
    'returned': 'İade edildi',
    'pcs': 'adet',
    'sacks': 'çuval',
    'noBreadToday': 'Bugün henüz ekmek pişirilmedi',
    'income': 'Gelir',
    'profit': 'Kâr',
    'productOut': 'Ürün çıktı',
    'productReturned': 'Ürün iadesi',
    'dashboardKpiOutput': 'Ürün çıkışı',
    'dashboardKpiBatch': 'Toplam',
    'dashboardKpiSold': 'Satılan',
    'dashboardKpiReturned': 'İade',
    'dashboardCarouselEmptyTitle': 'Bugün ürün üretilmedi',
    'dashboardCarouselEmptySubtitle':
        'Yeni bir parti oluşturduğunuzda burada toplam üretim görünecek',
    'productDetailProduced': 'Toplam üretildi',
    'productDetailReturnedQty': 'İade edilen miktar',
    'productDetailNetQty': 'Net miktar',
    'productDetailGross': 'Brüt tutar',
    'productDetailReturnsAmount': 'İade tutarı',
    'productDetailNetAmount': 'Net gelir',
    'productDetailBatchesTitle': 'PARTİLER',
    'productDetailReturnedSuffix': 'İade:',
    'dashboardEmptyOutput': 'Çıkış kaydı yok',
    'dashboardSectionOutput': 'Bugünkü çıkışlar',
    'dashboardTabOutput': 'Ürün çıkışı',
    'dashboardTabExpense': 'Dış giderler',
    'dashboardEmptyExpense': 'Gider kaydı yok',
    'dashboardBatchUnitGeneric': 'parti',
    'currency': 'som',
    'home': 'Ana sayfa',
    'cashRegister': 'Dış gider',
    'cashbox': 'Kasa',
    'forgotPassword': 'Şifrenizi mi unuttunuz?',
    'forgotPasswordTitle': 'Şifre sıfırlama',
    'changePhoneTitle': 'Telefon numarasını değiştir',
    'changePhoneAction': 'Değiştir',
    'changePhoneCurrent': 'Mevcut numara',
    'changePhoneNewTitle': 'Yeni numara',
    'changePhoneNewSubtitle': 'Yeni numaraya doğrulama kodu gönderilecek.',
    'changePhoneCodeTitle': 'Numarayı doğrulayın',
    'changePhoneSendCode': 'Kod gönder',
    'changePhoneConfirm': 'Doğrula ve kaydet',
    'changePhoneNotice': 'Kod doğrulanana kadar eski numaranız değişmez.',
    'changePhoneSuccess': 'Telefon numarası değiştirildi.',
    'updateAvailableTitle': 'Güncelleme var',
    'updateAvailableMessage':
        'Uygulamanın yeni sürümü çıktı. Şimdi güncellensin mi?',
    'updateAvailableMessageVersion':
        'Uygulamanın yeni sürümü çıktı — {version}. Şimdi güncellensin mi?',
    'updateNow': 'Güncelle',
    'updateLater': 'Daha sonra',
    'forgotPasswordPhoneTitle': 'Telefon numaranız',
    'forgotPasswordPhoneSubtitle':
        'Kayıtlı numaranızı girin — SMS ile kod göndereceğiz.',
    'forgotPasswordCodeTitle': 'Doğrulama kodu',
    'forgotPasswordNewTitle': 'Yeni şifre',
    'forgotPasswordNewSubtitle':
        'En az 8 karakterden oluşan yeni bir şifre belirleyin.',
    'forgotPasswordSendCode': 'Kod gönder',
    'forgotPasswordSave': 'Kaydet ve gir',
    'newPasswordHint': 'Yeni şifre',
    'dashboardProductCost': 'Ürün maliyeti',
    'yearly': 'Yıllık',
    'cashFilterClear': 'Filtreyi temizle',
    'cashEntryDetail': 'Kayıt',
    'cashEdit': 'Düzenle',
    'cashSaveChanges': 'Değişiklikleri kaydet',
    'cashFilterTitle': 'Dönemi seçin',
    'cashFilterApply': 'Uygula',
    'cashCategoryRename': 'Yeniden adlandır',
    'cashCategoryDeleteTitle': 'Kategori silinsin mi?',
    'cashCategoryInUse': 'Bu kategori kayıtlarda kullanılıyor',
    'cashCreateIncomeSubtitle':
        'Türü seçin, tutarı girin — hızlı ve anlaşılır.',
    'cashNetResult': 'Net sonuç',
    'cashProfit': 'Kâr',
    'cashLoss': 'Zarar',
    'cashIncome': 'Gelir',
    'cashExpense': 'Gider',
    'cashSettingsTitle': 'Kasa ayarları',
    'cashSettingsSubtitle':
        'Ana sayfadaki işlemler kasaya aktarılsın mı — siz seçin.',
    'cashSettingTrackProduction': 'Ürün çıkışı kasaya işlensin',
    'cashSettingTrackProductionDesc':
        'Günlük hasılat gelir, hammadde bedeli gider olarak yazılır',
    'cashSettingTrackReturns': 'İadeler kasaya işlensin',
    'cashSettingTrackReturnsDesc':
        'İade edilen ürün tutarı gider olarak yazılır',
    'cashAutoEntryHint': 'Bu kayıt ana sayfadan alındı — oradan düzenleyin',
    'cashCreateIncomeTitle': 'Gelir ekle',
    'cashCreateExpenseTitle': 'Gider ekle',
    'cashDescriptionHint': 'İsteğe bağlı açıklama',
    'cashEmptyTitle': 'Bu dönemde hareket yok',
    'cashEmptyMessage':
        'Gelir veya gider ekleyin — dönem sonucu burada görünür',
    'cashDeleteTitle': 'Kayıt silinsin mi?',
    'cashDeleteMessage': 'Bu işlem geri alınamaz.',
    'cashNet': 'Net sonuç',
    'statistics': 'İstatistik',
    'orders': 'Siparişler',
    'ordersComingSoon': 'Yakında',
    'ordersComingSoonDesc':
        'Siparişler bölümü geliştiriliyor.\nYakında hazır olacak!',
    'charts': 'Grafikler',
    'chartsScreenTitle': 'Detaylı grafikler',
    'chartRevenue': 'Gelir dağılımı',
    'chartProduction': 'Üretim',
    'chartExpenses': 'Gider dağılımı',
    'chartProfitTrend': 'Kâr trendi',
    'reportScreenTitle': 'Rapor',
    'reportPickRange': 'Aralık',
    'reportPickSingleDate': 'Tarih',
    'reportChipToday': 'Bugün',
    'reportChipYesterday': 'Dün',
    'reportRangeLast7': '7 gün',
    'reportRangeLast30': '30 gün',
    'reportSectionSummary': 'Özet',
    'reportSectionReturnsByType': 'İadeler (türe göre)',
    'reportSectionProducts': 'Ürüne göre',
    'reportGrossRevenue': 'Gelir (iadeden önce)',
    'reportReturnsRecords': 'kayıt',
    'reportProductionRecords': 'Çıkış kayıtları',
    'reportEmptyReturns': 'Bu dönemde iade yok',
    'reportEmptyProducts': 'Ürün verisi yok',
    'reportProductProduced': 'Üretilen',
    'reportExpandTypesCount': '{n} tür',
    'reportExpandProductsCount': '{n} ürün',
    'profileTab': 'Profil',
    'navHistory': 'Geçmiş',
    'historyTitle': 'Geçmiş',
    'historyTabCreated': 'Üretilen',
    'historyTabReturns': 'İadeler',
    'historyTabCash': 'Giderler',
    'historyTotalReturns': 'Toplam iadeler',
    'historyCreatedEmpty': 'Henüz ürün çıkışı yok',
    'historyReturnsEmpty': 'Henüz iade kaydı yok',
    'returnDetailTitle': 'İade detayı',
    'noExpenseToday': 'Bugün gider kaydedilmedi',
    'addExpense': 'Gider',
    'expenseCreateTitle': 'Gider ekle',
    'expenseCreateSubtitle': 'Türü seçin ve tutarı girin.',
    'expenseCategorySearchHint': 'Kategori ara',
    'expenseAddCategory': 'Yeni kategori',
    'expenseAddCategoryTitle': 'Kendi kategoriniz',
    'expenseAddCategoryNameHint': 'Örn: reklam',
    'expenseAddCategorySave': 'Kategoriyi kaydet',
    'expenseSelectCategory': 'Tür',
    'expenseAmountLabel': 'Tutar',
    'expenseDescriptionLabel': 'Açıklama (isteğe bağlı)',
    'expenseSubmit': 'Kaydet',
    'expenseCategoriesEmpty': 'Sonuç yok',
    'expenseCategoriesLoadError': 'Yüklenemedi',
    'daily': 'Günlük',
    'weekly': 'Haftalık',
    'periodAll': 'Tümü',
    'monthly': 'Aylık',
    'loss': 'Zarar',
    'noData': 'Veri yok',
    'production': 'Üretim',
    'flourUsage': 'Un tüketimi',
    'bakedBread': 'Pişirilen ekmek',
    'ingredients': 'Malzemeler',
    'salesAndReturns': 'Satış ve iade',
    'totalProduced': 'Toplam üretilen',
    'returns': 'İade',
    'soldAuto': 'Satılan (oto)',
    'returnAmount': 'İade tutarı',
    'netIncome': 'Net gelir',
    'expenses': 'Giderler',
    'internalIngredients': 'İç giderler',
    'external': 'Dış',
    'total': 'Toplam',
    'settings': 'Ayarlar',
    'breadTypes': 'Ürün türleri',
    'breadTypesDesc': 'Satılan ürün veya hizmet türleri — her biri için fiyat',
    'products': 'Ürünler',
    'productsDesc': 'Un, su, tuz, maya, yağ...',
    'recipes': 'Tarifler',
    'recipesDesc': 'Ekmek için malzeme ve miktarlar',
    'settingsCardTypesTitle': 'Ürün türleriniz',
    'settingsCardIngredientsTitle': 'Hammaddeler',
    'settingsCardRecipesTitle': 'Hesaplama sistemi',
    'settingsTypesDesc_default':
        'Satış ürün ve hizmet türlerini ekleyin, fiyatları yönetin.',
    'settingsTypesDesc_bakery':
        'Örneğin: patır, samsa, lavaş, tandır... Her tür için ayrı fiyat.',
    'settingsTypesDesc_grill':
        'Örneğin: şiş, köfte, rulo... Her kalem için ayrı fiyat.',
    'settingsTypesDesc_restaurant':
        'Örneğin: yemekler, garnitürler, içecekler... Menüye göre düzenleyin.',
    'settingsIngredientsDesc_default': 'Malzemeleri fiyat ve birimle girin.',
    'settingsIngredientsDesc_bakery':
        'Un, su, tuz, maya, yağ — her biri için fiyat ve birim.',
    'settingsIngredientsDesc_grill':
        'Et, baharat, yağ — her biri için fiyat ve birim.',
    'settingsIngredientsDesc_restaurant':
        'Ürün ve malzemeler — depo ve maliyetle bağlayın.',
    'settingsRecipesDesc_default':
        'Tarifler ve maliyet — her ürün için marj ve kâr.',
    'settingsRecipesDesc_bakery': 'Her ürün için oran ve maliyet — kâr net.',
    'settingsRecipesDesc_grill':
        'Her yemek için gram ve maliyet — fiyat ve kâr.',
    'settingsRecipesDesc_restaurant':
        'Yemek ve içecekler için maliyet ve satış — raporlar otomatik.',
    'setupJourneyTitle': 'Kurulum sırası',
    'setupJourneyHint':
        'Önce ürün türünü oluşturun, ardından hammaddeleri ve fiyatları girin, son olarak reçete ile hesaplamayı düzenleyin — böylece maliyet ve kâr net olur.',
    'setupJourneyStepLabel1': 'Ürün',
    'setupJourneyStepLabel2': 'Hammadde',
    'setupJourneyStepLabel3': 'Hesaplama',
    'setupJourneyAllDone': 'Tüm adımlar tamam',
    'settingsCardCompleted': 'Tamam',
    'recipeScreenTitle': 'Tarifler',
    'recipeEmptyTitle': 'Henüz tarif yok',
    'recipeEmptySubtitle':
        'Ürün türleri için tarif ekleyin — üretim hesabı net olsun.',
    'recipeAddCta': 'Tarif ekle',
    'backToDashboard': 'Ana sayfaya dön',
    'recipeDeletedSnackbar': 'Tarif silindi',
    'recipeErrorSnackbar': 'Bir hata oluştu',
    'recipeCreateTitle': 'Yeni tarif',
    'recipeStepProduct': 'Ürün',
    'recipeStepBatch': 'Parti',
    'recipeStepIngredients': 'İçerik',
    'ingredientUsageTitle': 'Hammadde tüketimi',
    'ingredientUsageSubtitle': 'Bu günkü üretime giden hammadde',
    'ingredientUsageTotalCost': 'Toplam hammadde maliyeti',
    'ingredientUsageProductions': '{n} üretim',
    'ingredientUsageEmpty': 'Bu gün üretim yok',
    'ingredientUsageHint': 'Satıra dokunun — hangi ürüne ne kadar gitti',
    'statsPeriodTotal': 'Dönem toplamı',
    'statsChartHint': 'Çubuğa dokunun — kesin tutar',
    'outletsTitle': 'Bayiler',
    'sectionsDrawerTitle': 'Bölümler',
    'outletsBlockSubtitle': 'Kim ne aldı, ne ödedi',
    'outletsEmptyTitle': 'Henüz bayi yok',
    'outletsEmptySubtitle':
        'Ürün dağıttığınız bayileri ekleyin — teslimatlar, ödemeler ve bakiye burada tutulur.',
    'outletAdd': 'Bayi ekle',
    'outletNew': 'Yeni bayi',
    'outletEdit': 'Bayiyi düzenle',
    'outletNameLabel': 'Bayi adı',
    'outletNameHint': 'Örneğin: Çarşı bayisi',
    'outletAddressHint': 'Sokak, tarif',
    'outletUseLocation': 'Konumu al',
    'outletLocationSaved': 'Konum alındı',
    'outletPhones': 'Telefonlar',
    'outletPhoneAdd': 'Numara ekle',
    'outletNoteLabel': 'Not',
    'outletPhotoPick': 'Fotoğraf seç',
    'outletPhotoRemove': 'Fotoğrafı kaldır',
    'outletSaved': 'Bayi kaydedildi',
    'outletDeleteTitle': 'Bayiyi sil',
    'outletDeleteBody': '«{name}» silinsin mi? Hesap geçmişi korunur.',
    'outletDelivered': 'Teslim',
    'outletPaid': 'Ödendi',
    'outletReturned': 'İade',
    'outletBalance': 'Bakiye',
    'outletBalanceOwes': 'Bayi borcu',
    'outletBalancePrepaid': 'Ön ödeme',
    'outletBalanceSettled': 'Hesap kapalı',
    'outletActionDeliver': 'Teslim',
    'outletActionReturn': 'İade',
    'outletActionPay': 'Ödeme',
    'outletEntryDelivery': 'Ürün teslimi',
    'outletEntryReturn': 'Ürün iadesi',
    'outletEntryPayment': 'Ödeme alındı',
    'outletEntryCashOnDelivery': 'Teslimatta nakit',
    'outletLedgerEmpty': 'Bu dönemde kayıt yok',
    'outletFilterAll': 'Tüm dönem',
    'outletDeliverTitle': 'Ürün teslim et',
    'outletReturnTitle': 'Ürün iadesi',
    'outletPayTitle': 'Ödeme al',
    'outletItemsHint':
        'Miktarı girin — fiyat üründen alınır, gerekirse değiştirin',
    'outletPaidNowLabel': 'Şimdi nakit ödendi',
    'outletPaidNowHint': '0 — veresiye',
    'outletTotalLabel': 'Toplam',
    'outletAmountLabel': 'Tutar',
    'outletEntrySaved': 'Kaydedildi',
    'outletEntryDeleteBody': 'Bu kayıt silinsin mi? Bakiye yeniden hesaplanır.',
    'outletValidationItems': 'En az bir ürün miktarı girin',
    'outletValidationAmount': 'Tutarı girin',
    'outletPaidExceeds': 'Nakit tutar toplamı aşamaz',
    'cashSettingTrackOutlets': 'Bayi hesapları',
    'cashSettingTrackOutletsDesc':
        'Veresiye ürün — kasadan gider, bayi ödemesi — gelir olarak yazılır',
    'dashboardOutletCredit': 'Bayi veresiyesi',
    'outletEdgeHint': 'Bölümler',
    'recipeEditTitle': 'Hesabı düzenle',
    'recipeEditHint':
        'Hammadde ekleyin veya miktarı değiştirin — maliyet yeniden hesaplanır',
    'recipeUpdateSuccess': 'Hesap güncellendi',
    'recipeEditPreviewTitle': 'Yeni hesap',
    'recipeStepMode': 'Hesap türü',
    'recipeModeQuestion': 'Bu ürün nasıl hesaplansın?',
    'recipeModeSingleTitle': 'Tek parça',
    'recipeModeSingleSubtitle': '1 parça ürünün içeriği',
    'recipeModeSetTitle': 'Parti',
    'recipeModeSetSubtitle': 'Çuval, blok, kazan...',
    'recipeSetPickTitle': 'Hangi parti size uygun?',
    'recipeCustomUnitAdd': 'Kendim',
    'recipeCustomUnitTitle': 'Kendi parti biriminiz',
    'recipeCustomUnitSubtitle':
        'Bir çıkartma seçip ad verin — yalnızca siz görürsünüz',
    'recipeCustomUnitNameHint': 'Örneğin: Tepsi, Tandır',
    'recipeCustomUnitSaved': 'Birim eklendi',
    'recipeCustomUnitDeleteTitle': 'Birimi sil',
    'recipeCustomUnitDeleteBody': '«{name}» birimi silinsin mi?',
    'recipeIngredientTapHint': 'Hammaddeye dokunun — listeye eklenir',
    'recipeValidationQuantityMissing': 'Her hammadde için miktar girin',
    'recipeSingleIngredientTitle': 'Yalnızca 1 hammadde',
    'recipeSingleIngredientBody':
        'Genellikle bir üründe birden fazla hammadde bulunur. Diğerlerini de ekleyelim mi?',
    'recipeSingleIngredientAddMore': 'Daha ekle',
    'recipeSingleIngredientSaveAnyway': 'Böyle kaydet',
    'recipeSingleUnitMissing': 'Tek parça hesabı için «Adet» birimi bulunamadı',
    'recipeSelectProductTitle': 'Hangi ürün için?',
    'recipeSelectProductSubtitle':
        'Tek tür seçin — her tür için bir tarif olur.',
    'recipeAlreadyExists': 'Tarif mevcut',
    'recipeBatchCarouselTitle': 'Parti birimi',
    'recipeBatchCarouselSubtitle':
        'Üretimde nasıl sayıyorsunuz: çuval, blok, set...',
    'recipeOutputLabel': 'Ürün adedi',
    'recipeOutputHint': 'Örn: 100',
    'recipeOutputSectionTitle': 'Ürün adedi',
    'recipeOutputSectionHelper': '1 partiden kaç ürün çıkar?',
    'recipeIngredientsSectionTitle': '1 parti için hammadde miktarı',
    'recipeOutputLabelDynamic': '1 {unit}dan ne kadar ürün çıkar?',
    'recipeIngredientsSectionTitleDynamic': '1 {unit} için hammadde miktarı',
    'recipeIngredientsSectionSubtitleDynamic':
        '1 {unit} için gereken her hammadde miktarını girin.',
    'recipeIngredientsSectionSubtitle':
        'Seçilen birimde tek partiye giren miktarları girin.',
    'recipeAddIngredient': 'Kalem ekle',
    'recipeCreateNewIngredientDivider': 'VEYA',
    'recipeCreateNewIngredient': 'Yeni hammadde oluştur',
    'recipeCreateNewIngredientShort': 'Yeni',
    'recipeCreateNewIngredientHint': 'Listede yoksa doğrudan buradan ekleyin',
    'recipeValidationSelectProduct': 'Ürün türünü seçin',
    'recipeValidationBatch': 'Parti birimini seçin',
    'recipeValidationOutput': 'Çıkış miktarını girin',
    'recipeValidationIngredients': 'En az bir hammadde ekleyin',
    'recipeValidationDuplicateIngredient': 'Aynı malzeme iki kez eklenmiş',
    'recipeSaveSuccess': 'Tarif kaydedildi',
    'recipeRecipeBatchLine': '1 {unit} → {qty} adet',
    'recipeBack': 'Geri',
    'recipeIngredientSelectHint': 'Hammadde',
    'recipeCardStatTitleOutput': 'Çıkış',
    'recipeCardStatTitleBatchCost': 'Parti maliyeti',
    'recipeCardStatTitleUnitCost': '1 adet maliyeti',
    'recipeCardSectionIngredients': 'İçerik',
    'recipeCardIngredientLine': '{name} · {qty} {unit}',
    'recipeDeleteConfirmTitle': 'Tarif silinsin mi?',
    'recipeDeleteConfirmBody':
        '«{name}» tarifi silinecek. Bu işlem geri alınamaz.',
    'recipeCardTooltipOutput': 'Tek partide çıkan ürün adedi.',
    'recipeCardTooltipBatchCost': 'Tek parti için hammadde maliyeti (toplam).',
    'recipeCardTooltipUnitCost': 'Birim ürün maliyeti (toplam ÷ çıkış).',
    'productionDetailTitle': 'Parti detayı',
    'productionDetailSummary': 'Bugün kapanan parti',
    'productionDetailBatch': 'Parti sayısı',
    'productionDetailOutput': 'Çıkış',
    'productionDetailFlour': 'Kullanılan un',
    'productionDetailIngredientCost': 'Hammadde maliyeti',
    'productionDetailSalesEstimate': 'Tahmini gelir',
    'productionDetailBreakdown': 'Malzemelere göre',
    'productionDetailOneRecipeBatch': '1 parti (reçete)',
    'productionDetailQtyTotal': 'Toplam miktar',
    'productionDetailGrams': '{g} g',
    'productionDetailPricePerUnit': 'Birim fiyat',
    'productionDetailNoIngredients': 'Reçete malzemeleri yok veya yüklenemedi.',
    'productionDetailReturnToday': 'Bugünkü iade (bu tür için)',
    'productionDetailEdit': 'Düzenle',
    'productionDetailEditSheetTitle': 'Parti ve iadeler',
    'productionDetailEditBatchLabel': 'Bugünkü parti sayısı',
    'productionDetailEditReturnsTitle': 'Bu türe ait iadeler (bugün)',
    'productionDetailEditNoReturns': 'Bugün bu tür için iade kaydı yok',
    'productionDetailEditSaveBatch': 'Partiyi kaydet',
    'productionDetailBatchUpdated': 'Parti güncellendi',
    'productionDetailReturnDeleted': 'İade silindi',
    'productionDetailDeleteReturnTitle': 'İade silinsin mi?',
    'productionDetailDeleteReturnBody':
        'Kayıt silinecek. Ana sayfa ve tutarlar güncellenir.',
    'productionDetailDeleteProductionTitle': 'Çıkışı sil?',
    'productionDetailDeleteProductionBody':
        'Bu çıkış kaydı silinir. Bu tür ve tarihte başka parti kalmazsa, o güne ait tüm iadeler de silinir.',
    'productionDetailProductionDeleted': 'Çıkış silindi',
    'productionOutTitle': 'Ürün çıkışı',
    'productionOutStep1': 'Ürün',
    'productionOutStep2': 'Toplam',
    'productionOutStep3': 'Onay',
    'productionOutStep1Title': 'Hangi ürün?',
    'productionOutStep1Subtitle': 'Hesaplamaya bağlı ürün türünü seçin.',
    'productionOutCategoryLabel': 'Ürün türü',
    'productionOutCategoryHint': 'Seçin',
    'productionOutNoRecipeWarning':
        'Bu tür için tarif yok. Önce «Hesaplama» bölümünde tarif oluşturun.',
    'productionOutStep2Title': 'Parti miktarı',
    'productionOutStep2Subtitle':
        '1 {unit} = {qty} {productUnit}. Ondalıklar kullanılabilir (ör. 1.5).',
    'productionOutBatchFieldLabel': '{unit} miktarı',
    'productionOutSummaryTitle': 'Hesap',
    'productionOutTotalOutput': '{qty} {unit}',
    'productionOutCostLabel': 'Maliyet',
    'productionOutIngredientsPreview': 'Hammadde kullanımı',
    'productionOutCta': 'Çıkışı kaydet',
    'productionOutSuccess': '{qty} {unit} çıkış kaydedildi',
    'productionOutValidationSelectProduct': 'Ürün türünü seçin',
    'productionOutValidationNoRecipe': 'Bu tür için tarif yok',
    'productionOutValidationBatch': 'Parti miktarı 0\'dan büyük olsun',
    'productionOutStep3Title': 'Kontrol ve kayıt',
    'productionOutStep3Subtitle': 'Doğruysa kaydedin.',
    'productionOutNext': 'İleri',
    'productionOutSearchHint': 'Ürün ara',
    'productionOutSearchEmpty': 'Sonuç yok',
    'returnCreateTitle': 'Ürün iadesi',
    'returnCreateSubtitle':
        'İade türü ve miktarı girin. Tür seçildiğinde satış fiyatı otomatik gelir.',
    'returnProfitInfoTitle': 'Kâr ve hesap',
    'returnProfitInfoBody':
        'İade kaydedildiğinde günlük satış, gelir ve kâr göstergeleri (ana sayfa ve raporlar) buna göre güncellenir — gerçek finansal durumu yansıtır.',
    'returnProfitInfoShort':
        'İade girmek kârın doğru hesaplanması için önemlidir.',
    'returnProductionLabel': 'Parti (çıkış)',
    'returnNoProductionForCategory':
        'Bu tür için bugün çıkış yok. Önce çıkış girin.',
    'returnSearchHint': 'Ürün ara',
    'returnSearchEmpty': 'Sonuç yok',
    'returnCategoryLabel': 'Ürün türü',
    'returnQuantityTitle': 'İade miktarı',
    'returnQuantitySubtitle': 'Tam sayı (adet) girin.',
    'returnPriceLabel': 'Birim fiyat',
    'returnReasonLabel': 'Sebep (isteğe bağlı)',
    'returnReasonHint': 'Örn.: müşteri, kalite',
    'returnCta': 'İadeyi kaydet',
    'returnValidationSelectProduct': 'Ürün türünü seçin',
    'returnValidationQty': 'Miktar 0’dan büyük olmalı',
    'returnValidationPrice': 'Geçerli bir fiyat girin',
    'returnSuccess': 'İade kaydedildi',
    'returnPieceSuffix': 'adet',
    'returnTotalLabel': 'İade tutarı',
    'returnAddReason': 'Neden ekle',
    'entryChange': 'Değiştir',
    'productCategoriesTitle': 'Ürün türleri',
    'productCategoriesEmptyTitle': 'Henüz ürün türü yok',
    'productCategoriesEmptySubtitle':
        'Sattığınız ürün veya hizmet türlerini ekleyin',
    'addProductCategoryModalTitle': 'Yeni tür',
    'addProductCategoryModalSubtitle': 'Ad ve satış fiyatını girin',
    'productCategoriesNameLabel': 'Ürün adı',
    'productCategoriesNameHint': 'Örn: lavaş, set menü',
    'sellingPriceLabel': 'Satış fiyatı',
    'sellingPriceHint': '0',
    'currencyPickerLabel': 'Para birimi',
    'productCategoriesAddCta': 'Tür ekle',
    'snackbarFillAllFields': 'Lütfen tüm alanları doldurun',
    'snackbarErrorGeneric': 'Bir hata oluştu',
    'apiClientTimeout': 'Bağlantı zaman aşımı',
    'apiClientNoConnection': 'İnternet bağlantısı yok',
    'apiClientUnexpected': 'Beklenmeyen hata',
    'apiInvalidResponseFormat': 'Geçersiz yanıt formatı',
    'actionAdd': 'Ekle',
    'actionSave': 'Kaydet',
    'editProductCategoryModalTitle': 'Türü düzenle',
    'editIngredientModalTitle': 'Hammaddeyi düzenle',
    'snackbarCategoryAdded': '{name} eklendi',
    'snackbarCategoryDeleted': '{name} silindi',
    'snackbarCategoryUpdated': '{name} güncellendi',
    'ingredientsEmptyTitle': 'Henüz hammadde yok',
    'ingredientsEmptySubtitle':
        'Reçete ve maliyet için ad, birim ve birim fiyatını girin.',
    'addIngredientModalTitle': 'Yeni hammadde',
    'addIngredientModalSubtitle':
        'Ad, birim ve fiyat. Para birimini fiyatın yanındaki düğmeden seçin.',
    'ingredientNameLabel': 'Ad',
    'ingredientNameHint': 'Örn: un, su, tuz',
    'ingredientUnitFieldLabel': 'Ölçü birimi',
    'ingredientPricePerUnitLabel': '1 birim fiyatı',
    'ingredientPricePerUnitLabelDynamic': '1 {unit} fiyatını girin',
    'productSellingPriceLabelDynamic': '1 {unit} satış fiyatı',
    'ingredientUnit_kg': 'Kilogram (kg)',
    'ingredientUnit_gram': 'Gram (g)',
    'ingredientUnit_litr': 'Litre (l)',
    'ingredientUnit_dona': 'Adet',
    'ingredientsAddCta': 'Hammadde ekle',
    'ingredientAddHeroTitle': 'Yeni hammadde',
    'ingredientPriceHintBanner':
        'Fiyatı seçilen birim için tam girin (ör. 1 kg, 1 L veya 1 adet). Reçetede g veya ml kullanılsa da burada toplam fiyat saklanır.',
    'ingredientUnitChipsLabel': 'Ölçü birimi',
    'snackbarIngredientAdded': '{name} eklendi',
    'snackbarIngredientDeleted': '{name} silindi',
    'snackbarIngredientUpdated': '{name} güncellendi',
    'ingredientPriceInfoTitle': 'Fiyat hakkında',
    'ingredientPriceInfoBody':
        'Hammadde fiyatını birim başına girin (1 kg, 1 adet veya 1 l). Tariflerde sistem gram veya ml’ye kendisi çevirir.',
    'gotIt': 'Anladım',
    'general': 'Genel',
    'manageAndSwitch': 'Yönetim ve değiştirme',
    'staff': 'Çalışanlar',
    'staffManagement': 'Personel yönetimi',
    'darkMode': 'Karanlık mod',
    'enabled': 'Açık',
    'disabled': 'Kapalı',
    'language': 'Dil',
    'verifiedAccount': 'Doğrulanmış hesap',
    'verifiedAccountDesc':
        'Hesabınız doğrulandı. TAQSEEM\'in tüm özellikleri sizin için açık.',
    'aboutApp': 'Uygulama hakkında',
    'aboutAppDescription':
        'TAQSEEM — küçük ve orta ölçekli üretim işletmeleri için maliyet, kâr ve giderleri doğru hesaplama uygulaması.',
    'developer': 'Geliştirici',
    'website': 'Web sitesi',
    'support': 'Destek',
    'assetImagesPreview': 'Görseller (önizleme)',
    'version': 'Sürüm',
    'logout': 'Çıkış yap',
    'unknown': 'Bilinmiyor',
    'profileInfo': 'Profil bilgileri',
    'profileInfoDesc': 'Telefon, e-posta ve Telegram ayarları',
    'phoneNumber': 'Telefon numarası',
    'email': 'E-posta',
    'telegram': 'Telegram',
    'linked': 'Bağlı',
    'notLinked': 'Bağlı değil',
    'link': 'Bağla',
    'changePhoto': 'Fotoğrafı değiştir',
    'aboutTagline': 'İşinizi tek bakışta yönetin',
    'aboutWhyTitle': 'Neden TAQSEEM?',
    'aboutWhyBody':
        'TAQSEEM — küçük ve orta ölçekli üretim işletmeleri için modern yönetim sistemi. Günlük üretim, gider, iadeler ve net kârı tek yerde, gerçek zamanlı görün.',
    'aboutFeaturesTitle': 'Temel özellikler',
    'featProductionTitle': 'Üretim takibi',
    'featProductionDesc': 'Günlük üretim miktarı ve maliyet kontrolü.',
    'featExpensesTitle': 'Gider yönetimi',
    'featExpensesDesc': 'Tüm giderleri kategorilere göre takip edin.',
    'featReturnsTitle': 'İadeler',
    'featReturnsDesc': 'İadelerin ve kayıpların hassas takibi.',
    'featReportsTitle': 'İstatistik ve raporlar',
    'featReportsDesc': 'Günlük, haftalık, aylık grafikler ve analitik.',
    'featMultiShopTitle': 'Çoklu şube',
    'featMultiShopDesc': 'Birden fazla şubeyi tek hesaptan yönetin.',
    'featRecipesTitle': 'Reçeteler',
    'featRecipesDesc': 'Reçete ve malzeme maliyetini otomatik hesaplayın.',
    'featMultiLangTitle': 'Çok dilli',
    'featMultiLangDesc': '7 dil: Türkçe, Özbekçe, Rusça, Kazakça ve diğerleri.',
    'featDarkModeTitle': 'Koyu / açık tema',
    'featDarkModeDesc': 'Göze rahat gece ve gündüz modları.',
    'aboutContactTitle': 'Bize ulaşın',
    'aboutTelegramChannel': 'Telegram kanalı',
    'aboutInstagram': 'Instagram',
    'aboutSupport': 'Destek',
    'aboutWebsite': 'Web sitesi',
    'personalInfo': 'Kişisel bilgiler',
    'pressBackAgainToExit': 'Çıkmak için tekrar basın',
    'editAction': 'Düzenle',
    'editExpense': 'Gideri düzenle',
    'deleteExpense': 'Gideri sil',
    'deleteExpenseConfirm': 'Bu gideri silmek istediğinize emin misiniz?',
    'expenseDeleted': 'Gider silindi',
    'expenseUpdated': 'Gider güncellendi',
    'expenseDeleteFailed': 'Silme başarısız',
    'expenseUpdateFailed': 'Güncelleme başarısız',
    'undo': 'Geri al',
    'loginMethods': 'Giriş yöntemleri',
    'editName': 'Adı düzenle',
    'editEmail': 'E-postayı düzenle',
    'profileUpdated': 'Bilgiler güncellendi',
    'invalidEmail': 'E-posta geçersiz',
    'nameRequired': 'Ad gerekli',
    'readOnly': 'Değiştirilemez',
    'takePhoto': 'Fotoğraf çek',
    'chooseFromGallery': 'Galeriden seç',
    'removePhoto': 'Fotoğrafı kaldır',
    'removePhotoConfirm': 'Profil fotoğrafı kaldırılsın mı?',
    'remove': 'Kaldır',
    'uploadingPhoto': 'Yükleniyor...',
    'photoUpdated': 'Fotoğraf güncellendi',
    'photoRemoved': 'Fotoğraf kaldırıldı',
    'photoUploadFailed': 'Fotoğraf yüklenemedi',
    'businessOwner': 'İşletme sahibi',
    'seller': 'Satıcı',
    'deleteAccount': 'Hesabı sil',
    'deleteAccountDesc': 'Hesabınızı kalıcı olarak silin',
    'deleteAccountConfirm': 'Kalıcı olarak sil',
    'deleteAccountTitle': 'Hesabınızı silmek istiyor musunuz?',
    'deleteAccountWarning':
        'Hesabınızı silerseniz tüm mağazalarınız, raporlarınız, tarifleriniz ve verileriniz kalıcı olarak silinir. Bu işlem geri alınamaz.',
    'deleteAccountContinue': 'Devam et',
    'deleteAccountFinalTitle': 'Son onay',
    'deleteAccountFinalWarning':
        'Bu son şans. Düğmeye basarsanız hesabınız ve tüm verileriniz hemen silinir.',
    'deleteAccountProcessing': 'Hesap siliniyor...',
    'deleteAccountSuccess': 'Hesabınız başarıyla silindi.',
    'deleteAccountFailed': 'Hesap silinemedi.',
    'signInWithApple': 'Apple ile giriş yap',
    'appleSignInFailed': 'Apple ile giriş yapılamadı.',
    'signInWithGoogle': 'Google ile giriş yap',
    'googleSignInFailed': 'Google ile giriş yapılamadı.',
    'cancel': 'İptal',
    'delete': 'Sil',
    'privacyPolicy': 'Gizlilik Politikası',
    'privacyPolicyDesc': 'Kişisel verilerin korunması',
    'termsOfService': 'Kullanım Koşulları',
    'termsOfServiceDesc': 'Hizmet şartları',
    'contactSection': 'İletişim',
    'socialChannels': 'Sosyal medya hesaplarımız',
    'socialChannelsDesc': 'Haberler ve duyurular',
    'supportContact': 'Teknik destek',
    'supportContactDesc': 'Telegram üzerinden bize ulaşın',
    'account': 'Hesap',
    'logoutDesc': 'Hesabınızdan çıkın',
    'logoutConfirm': 'Sistemden çıkmak istiyor musunuz?',
    'madeInUzbekistan': "Özbekistan'da üretildi",
    'goBack': 'Geri dön',
    'onboardingTitle1': 'Her işletme için',
    'onboardingDesc1':
        'Fırın, mangal evi, börekçi, pastane, fast food — hepsini tek yerden yönetin',
    'onboardingTitle2': 'Maliyet ve kâr hesabı',
    'onboardingDesc2':
        'Her ürünün maliyetini doğru hesaplayın ve gerçek kârınızı öğrenin',
    'onboardingTitle3': 'İşletmeniz kontrol altında',
    'onboardingDesc3': 'Satış, gider ve üretimi gerçek zamanlı takip edin',
    'skip': 'Atla',
    'next': 'İleri',
    'getStarted': 'Başla',
    'welcomeBack': 'Hoş geldiniz!',
    'loginSubtitle': 'Devam etmek için giriş yapın',
    'password': 'Şifre',
    'enterPhone': 'Telefon girin',
    'enterPassword': 'Şifre girin',
    'loginButton': 'Giriş yap',
    'noAccount': 'Hesabınız yok mu?',
    'registerLink': 'Kayıt olun',
    'tryAgain': 'Tekrar dene',
    'noInternet': 'İnternet bağlantısında hata',
    'appTagline': 'Küçük işletmeler için akıllı sistem',
    'firstTimeHint': 'İlk kez mi giriyorsunuz? Önce ',
    'createNewAccount': 'yeni hesap oluşturun',
    'registerTitle': 'Kayıt ol',
    'registerSubtitle': 'Tüm bilgileri girin',
    'fullNameHint': 'Ad ve soyad',
    'enterName': 'Adınızı girin',
    'confirmPasswordHint': 'Şifreyi onaylayın',
    'passwordsNotMatch': 'Şifreler eşleşmiyor',
    'otpTitle': 'Kodu girin',
    'otpSentTo': '4 haneli doğrulama kodu\n{phone}\nnumarasına gönderildi.',
    'resendCode': 'Kodu yeniden gönder',
    'resendIn': 'Yeniden gönder: {time}',
    'codeNotReceived': 'Kod gelmedi mi?',
    'smsHelpTitle': 'SMS kodu gelmedi mi?',
    'smsHelpCauses': 'Sık karşılaşılan nedenler:',
    'smsSpamTitle': 'Spam klasörü',
    'smsSpamBody':
        'SMS bölümündeki «Spam» veya «Gereksiz» klasörünü kontrol edin. SMS\'imiz 4546 numarasından gelir.',
    'smsBalanceTitle': 'Uzmobile bakiyesi',
    'smsBalanceBody':
        'Uzmobile operatöründe bakiye yoksa SIM kart SMS alamayabilir.',
    'understood': 'Anladım',
    'policyLoginPrefix': 'Giriş yaparak ',
    'policyRegisterPrefix': 'Kayıt olarak ',
    'policyAnd': ' ve ',
    'policySuffix': "'ni kabul etmiş olursunuz",
    'policyTerms': 'Koşulları',
    'policyPrivacy': 'Gizlilik Politikası',
    'stepForm': 'Bilgiler',
    'stepVerify': 'Doğrulama',
    'stepEnterApp': 'Uygulamaya\ngiriş',
    'phoneExistsTitle': 'Numara kayıtlı',
    'phoneExistsBody':
        '{phone} numarası zaten kayıtlı.\n\nBu numara ile giriş yapın.',
    'cancelShort': 'İptal',
    'socialComingSoon': '{name} ile giriş yakında eklenecek',
    'telegramConnecting': 'Bağlanıyor...',
    'telegramConnectingHint': 'Telegram açılıyor',
    'telegramWaitingTitle': 'Telegram bekleniyor',
    'telegramWaitingHint':
        "Telegram'da telefon numaranızı gönderin ve uygulamaya dönüş düğmesine basın",
    'telegramOpenAgain': "Telegram'ı tekrar aç",
    'telegramRetry': 'Tekrar dene',
    'telegramBackToLogin': 'Girişe dön',
    'telegramSessionExpired': 'Süre doldu. Tekrar deneyin.',
    'tgConnectTitle': "Telegram'ı bağla",
    'tgConnectSubtitle':
        'Telegram üzerinden bildirim almak için hesabınızı bağlayın',
    'tgConnectStep1': 'Telegram ve botumuz açılır',
    'tgConnectStep2': "Telegram'da «Start» düğmesine basın",
    'tgConnectStep3': 'Hesabınız otomatik bağlanır',
    'tgConnectOpen': "Telegram'ı aç",
    'tgConnectWaitingTitle': "Telegram'da onaylayın",
    'tgConnectWaitingHint':
        "Telegram'da «Start» düğmesine basın. Bağlandıktan sonra otomatik döneceksiniz.",
    'tgConnectSuccessTitle': 'Telegram bağlandı!',
    'tgConnectSuccessHint':
        'Artık önemli bildirimleri Telegram üzerinden alacaksınız.',
    'tgConnectErrorTitle': 'Bağlanamadı',
    'tgConnectErrorHint':
        'Bu Telegram hesabı başka bir kullanıcıya bağlı olabilir. Tekrar deneyin.',
    'loginInfoPrefix': 'Daha önce hesap oluşturmadıysanız ',
    'loginInfoAction': 'Hesap Oluşturun',
    'loginInfoSuffix': "'a tıklayın",
    'tapMapToSelect': 'Konum seçmek için haritaya dokunun',
    'locationPermDenied': 'Konum izni reddedildi. Ayarlardan açın.',
    'locationError': 'Konum belirlenirken hata oluştu',
    'tutorialStep1Title': 'Ürün ekleyin',
    'tutorialStep1Desc': 'Ürettiğiniz ürün türünü girin',
    'tutorialStep2Title': 'Hammadde ekleyin',
    'tutorialStep2Desc': 'Tarif için gerekli malzemeleri girin',
    'tutorialStep3Title': 'Hesaplama oluşturun',
    'tutorialStep3Desc': '1 ürün için hammadde miktarını girin',
    'tutorialGoAction': 'Git',
    'tutorialSkip': 'Atla',
    'tutorialStep4Title': 'Çıkışı kaydedin',
    'tutorialStep4Desc': 'Bugün kaç ürün çıktığını girin',
    'tutorialGoSetup': 'Ayarlar düğmesine basın',
    'tutorialGoSetupSub': 'Ürünler, hammadde ve hesaplamayı ayarlayın',
    'tutorialTapAdd': 'Ekle düğmesine basın',
    'tutorialProductIncomeTitle': 'Ürün girişi',
    'tutorialProductIncomeDesc': 'Bugünkü ürün çıkışını bu düğme ile kaydedin',
    'tutorialOpenCardTitle': 'Bölüme gidin',
    'tutorialOpenCardDesc': 'Bu kartaya basarak ilgili ayara girin',
    'tutorialSettingsHintTitle': 'Önce ayarlayın',
    'tutorialSettingsHintMessage':
        'Ürünleri ve hammaddeleri girin — uygulama maliyet ve kârı otomatik hesaplar.',
    'createBusiness': 'İşletme oluştur',
    'businessTypeStep': 'Kategori',
    'businessDetailsStep': 'Bilgiler',
    'businessLocationStep': 'Konum',
    'selectBusinessType': 'İşletme türü seçin',
    'selectBusinessTypeDesc':
        'Size uygun kategoriyi seçin — uygulama buna göre uyarlanır',
    'businessDetailsTitle': 'İşletme hakkında',
    'businessDetailsDesc': 'İşletmenizin temel bilgilerini girin',
    'businessName': 'İşletme adı',
    'businessDescHint': 'Kısa açıklama (isteğe bağlı)',
    'description': 'Açıklama',
    'address': 'Adres',
    'businessLocationTitle': 'Konum',
    'businessLocationDesc': 'GPS ile konumu kaydedin veya adresi elle girin',
    'useGpsLocation': 'GPS ile konumu belirle',
    'fetchingLocation': 'Konum belirleniyor...',
    'locationSaved': 'Konum kaydedildi',
    'orManualAddress': 'veya elle girin',
    'addressHint': 'Örneğin: Taşkent, Amir Timur Cd., 1',
    'locationOptionalNote': 'Konum isteğe bağlıdır. Daha sonra da eklenebilir.',
    'businessCreated': 'İşletme oluşturuldu! 🎉',
    'businessCreatedDesc': '{name} başarıyla oluşturuldu.',
    'startWorking': 'Çalışmaya başla',
    'fieldRequired': 'Bu alan zorunludur',
    'continueWizard': 'Devam et',
    'customBusinessTypeInfo': 'İşletme türünüzü yazın — dikkate alırız',
    'customBusinessTypeHint': 'Örneğin: Hamur işleri, Limonata...',
    'businessNameHint': 'Örneğin: Merkez Fırın',
    'businessNameRequired': 'İşletme adını girin',
    'businessNameMinLength': 'En az 2 karakter',
    'selectCurrency': 'Para birimi',
    'selectCurrencyDesc': 'Raporlar ve fiyatlar için para birimi',
    'gpsAutoDetectSubtitle': 'Mevcut konumunuzu otomatik belirle',
    'orDivider': 'veya',
    'manualAddressLabel': 'Adresi elle girin',
    'createBusinessSubmit': 'İşletmeyi oluştur',
    // ── Employees ──
    'employeesTitle': 'Çalışanlar',
    'employeesMenuDesc': 'Çalışanlar ve yetkileri',
    'addEmployee': 'Çalışan ekle',
    'employeeNameLabel': 'Çalışan adı',
    'employeePhoneLabel': 'Telefon numarası',
    'employeePasswordLabel': 'Şifre',
    'employeesEmptyTitle': 'Henüz çalışan yok',
    'employeesEmptyDesc': 'İlk çalışanınızı ekleyin ve yetkilerini ayarlayın',
    'employeeSeatActive': 'Aktif',
    'employeeSeatPastDue': 'Ödeme gerekli',
    'employeeSeatRenews': 'Yenileniyor: {date}',
    'employeeFreeSlotsLeft': 'Ücretsiz koltuk: {n} kaldı',
    'employeeNoFreeSlots': 'Ücretsiz koltuklar bitti',
    'employeeFridayDiscount': 'Cuma indirimi −{percent}%',
    'employeeConfirmTitle': 'Kodu onaylayın',
    'employeeConfirmSentTo': '{phone} numarasına 4 haneli kod gönderildi',
    'employeeCodeLabel': 'Onay kodu',
    'employeeConfirmBtn': 'Onayla',
    'employeeCreatedMsg': 'Çalışan başarıyla eklendi',
    'employeeRemoveTitle': 'Çalışanı çıkar',
    'employeeRemoveConfirm':
        'Bu çalışan işletmeye giriş yapamayacak. Devam edelim mi?',
    'employeeRemovedMsg': 'Çalışan çıkarıldı',
    'employeePermsTitle': 'Yetkiler',
    'employeePermsDesc': 'Çalışanın hangi bölümleri yönetebileceğini seçin',
    'employeePermsSaved': 'Yetkiler kaydedildi',
    'employeeSaveBtn': 'Kaydet',
    'employeeContinueBtn': 'Devam et',
    'permViewReports': 'Raporlar',
    'permManageProducts': 'Ürünler',
    'permManageRecipes': 'Tarifler',
    'permManageProduction': 'Üretim',
    'permManageExpenses': 'Giderler',
    'permManageSales': 'Satış / İade',
    'languageSelectTitle': 'Dil seçin',
    'languageSelectSubtitle':
        '7 dil — İngilizce, Özbekçe (Latin ve Kiril), Rusça, Kazakça, Kırgızca ve Türkçe',
    'onboardingContinue': 'Devam et',
    'authErrorGoogleNoToken': 'Google ile giriş başarısız. Tekrar deneyin.',
    'authErrorAppleNoToken': 'Apple ile giriş başarısız. Tekrar deneyin.',
    'authErrorGoogleUnsupported': 'Bu cihazda Google ile giriş desteklenmiyor.',
  };
}
