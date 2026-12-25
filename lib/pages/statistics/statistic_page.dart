import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/statistics_helper.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/components/csv_downloader.dart';
import 'package:app/components/deprecated_badge.dart';

import 'widgets/dashboard_tab.dart';
import 'widgets/basic_stats_tab.dart';
import 'widgets/field_analysis_tab.dart';
import 'widgets/comparison_tab.dart';
import 'widgets/value_search_tab.dart';
import 'widgets/odometer_tab.dart';
import 'widgets/vehicle_trip_export_tab.dart';
import 'widgets/field_sum_tab.dart';
import 'widgets/duration_tab.dart';
import 'widgets/helper_hours_tab.dart';
import 'package:app/components/duration_statistic_selection.dart';

class StatisticPage extends StatefulWidget {
  const StatisticPage({super.key});

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> with SingleTickerProviderStateMixin {
  bool showNotch = false;
  bool isLoading = true;
  bool isLoadingStats = false;
  bool isDownloadingBasicCsv = false;
  bool isDownloadingFieldAnalysisCsv = false;
  bool isDownloadingVehicleTripCsv = false;
  bool isDownloadingFieldSumCsv = false;
  bool isDownloadingDurationCsv = false;

  List<Map<String, dynamic>> templates = [];
  List<Map<String, dynamic>> groupList = [];

  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final StatisticHelper statisticHelper = StatisticHelper();
  final UserGroupLoader groupLoader = UserGroupLoader();

  Map<String, dynamic>? statistics;
  Map<String, dynamic>? fieldStatistics;
  Map<String, dynamic>? comparisonData;

  String? selectedTemplateId;
  String? selectedFieldId;
  String? selectedFieldName;

  List<Map<String, dynamic>> fieldAnalysisFields = [];
  bool isLoadingFieldAnalysisFields = false;

  List<Map<String, dynamic>> valueSearchFields = [];
  bool isLoadingValueSearchFields = false;

  DateTime? startDate;
  DateTime? endDate;

  // State of the odometer statistic.
  String? odometerSelectedVehicle;
  Map<String, dynamic>? odometerResult;

  // State of the vehicle trip export.
  String? vehicleTripSelectedGroupId;
  DateTime? vehicleTripStartDate;
  DateTime? vehicleTripEndDate;
  bool vehicleTripOnlyOwnGroups = false;

  // State of the field sum export.
  String? fieldSumFieldId;
  String? fieldSumFieldName;
  List<Map<String, dynamic>> fieldSumFields = [];
  bool isLoadingFieldSumFields = false;

  // State of the duration export.
  DurationStatisticSelection durationSelection = const DurationStatisticSelection();
  List<Map<String, dynamic>> durationFields = [];
  bool isLoadingDurationFields = false;

  // State of the helper hours export.
  String? helperHoursFieldId;
  String? helperHoursFieldName;
  List<Map<String, dynamic>> helperHoursFields = [];
  bool isLoadingHelperHoursFields = false;
  bool isDownloadingHelperHoursCsv = false;

  // State of the time period comparison.
  DateTime? period1Start;
  DateTime? period1End;
  DateTime? period2Start;
  DateTime? period2End;

  // State of the value search.
  String? valueSearchFieldId;
  String? valueSearchFieldName;
  String? valueSearchFieldType;
  Map<String, dynamic>? valueSearchFieldData;
  String? valueSearchValue;
  DateTime? valueSearchStartDate;
  DateTime? valueSearchEndDate;
  Map<String, dynamic>? valueSearchResults;
  int valueSearchPage = 0;
  final int valueSearchPageSize = 50;
  bool onlyOwnGroups = false;
  late TabController _tabController;

  String? _fieldAnalysisFieldsLoadedForTemplateId;
  String? _valueSearchFieldsLoadedForTemplateId;
  String? _fieldSumFieldsLoadedForTemplateId;
  String? _durationFieldsLoadedForTemplateId;
  String? _helperHoursFieldsLoadedForTemplateId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 10, vsync: this);
    _tabController.addListener(_handleTabChanged);
    loadTemplatesData();
  }

  void _handleTabChanged() {
    if (selectedTemplateId == null) return;
    if (_tabController.index == 2) {
      _ensureFieldAnalysisFieldsLoaded();
    } else if (_tabController.index == 4) {
      _ensureValueSearchFieldsLoaded();
    } else if (_tabController.index == 5) {
      _ensureFieldSumFieldsLoaded();
    } else if (_tabController.index == 6) {
      _ensureDurationFieldsLoaded();
    } else if (_tabController.index == 7) {
      _ensureHelperHoursFieldsLoaded();
    }
  }

  void _ensureFieldAnalysisFieldsLoaded() {
    if (selectedTemplateId == null || isLoadingFieldAnalysisFields) return;
    if (_fieldAnalysisFieldsLoadedForTemplateId == selectedTemplateId) return;
    loadFieldAnalysisFields(selectedTemplateId!);
  }

  void _ensureValueSearchFieldsLoaded() {
    if (selectedTemplateId == null || isLoadingValueSearchFields) return;
    if (_valueSearchFieldsLoadedForTemplateId == selectedTemplateId) return;
    loadValueSearchFields(selectedTemplateId!);
  }

  void _ensureFieldSumFieldsLoaded() {
    if (selectedTemplateId == null || isLoadingFieldSumFields) return;
    if (_fieldSumFieldsLoadedForTemplateId == selectedTemplateId) return;
    loadFieldSumFields(selectedTemplateId!);
  }

  void _ensureDurationFieldsLoaded() {
    if (selectedTemplateId == null || isLoadingDurationFields) return;
    if (_durationFieldsLoadedForTemplateId == selectedTemplateId) return;
    loadDurationFields(selectedTemplateId!);
  }

  void _ensureHelperHoursFieldsLoaded() {
    if (selectedTemplateId == null || isLoadingHelperHoursFields) return;
    if (_helperHoursFieldsLoadedForTemplateId == selectedTemplateId) return;
    loadHelperHoursFields(selectedTemplateId!);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadGroups() async {
    groupList = await UserGroupLoader().loadGroupsForStatistic();
  }

  Future<void> fetchTemplates() async {
    try {
      final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();
      if (!backendOk) {
        ErrorNotification(
          AppLocalizations.of(context)!.offlineNoticeTitle,
          Icons.error_outline,
        ).show(context);
        return;
      }
      final fetchedTemplates = await backendSaver.fetchTemplatesForStatistics(
        context,
        isStillNeeded: () => mounted,
      );
      if (!mounted) return;
      if (fetchedTemplates.isNotEmpty) {
        setState(() {
          templates = fetchedTemplates;
        });
      }
    } catch (e) {
      return;
    }
  }

  Future<void> loadTemplatesData() async {
    setState(() {
      isLoading = true;
    });
    try {
      await loadGroups();
      await fetchTemplates();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> downloadBasicStatisticCsv() async {
    if (selectedTemplateId == null ||
        startDate == null ||
        endDate == null) {
      return;
    }

    setState(() {
      isDownloadingBasicCsv = true;
    });

    try {
      await CsvDownloader().downloadBasicStatistic(
        context: context,
        templateId: selectedTemplateId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroups: onlyOwnGroups,
      );
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingBasicCsv = false;
        });
      }
    }
  }

  Future<void> downloadFieldAnalysisStatisticCsv() async {
    if (selectedTemplateId == null ||
        selectedFieldId == null ||
        startDate == null ||
        endDate == null) {
      return;
    }

    setState(() {
      isDownloadingFieldAnalysisCsv = true;
    });

    try {
      await CsvDownloader().downloadFieldAnalysisStatistic(
        context: context,
        templateId: selectedTemplateId!,
        fieldId: selectedFieldId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroups: onlyOwnGroups,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: '
            '$error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingFieldAnalysisCsv = false;
        });
      }
    }
  }

  Future<void> downloadVehicleTripStatisticCsv() async {
    if (vehicleTripSelectedGroupId == null ||
        vehicleTripStartDate == null ||
        vehicleTripEndDate == null) {
      return;
    }

    setState(() {
      isDownloadingVehicleTripCsv = true;
    });

    try {
      await CsvDownloader().downloadVehicleTripStatistic(
        context: context,
        groupId: vehicleTripSelectedGroupId!,
        startDate: vehicleTripStartDate!,
        endDate: vehicleTripEndDate!,
        onlyOwnGroups: vehicleTripOnlyOwnGroups,
      );
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingVehicleTripCsv = false;
        });
      }
    }
  }

  Future<void> downloadFieldSumStatisticCsv() async {
    if (selectedTemplateId == null ||
        fieldSumFieldId == null ||
        startDate == null ||
        endDate == null) {
      return;
    }

    setState(() {
      isDownloadingFieldSumCsv = true;
    });

    try {
      await CsvDownloader().downloadFieldSumStatistic(
        context: context,
        templateId: selectedTemplateId!,
        fieldId: fieldSumFieldId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroups: onlyOwnGroups,
      );
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingFieldSumCsv = false;
        });
      }
    }
  }

  Future<void> downloadHelperHoursStatisticCsv() async {
    if (selectedTemplateId == null ||
        helperHoursFieldId == null ||
        startDate == null ||
        endDate == null) {
      return;
    }

    setState(() {
      isDownloadingHelperHoursCsv = true;
    });

    try {
      await CsvDownloader().downloadHelperHoursStatistic(
        context: context,
        templateId: selectedTemplateId!,
        fieldId: helperHoursFieldId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroups: onlyOwnGroups,
      );
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingHelperHoursCsv = false;
        });
      }
    }
  }

  Future<void> downloadDurationStatisticCsv() async {
    if (selectedTemplateId == null ||
        !durationSelection.isComplete ||
        startDate == null ||
        endDate == null) {
      return;
    }

    setState(() {
      isDownloadingDurationCsv = true;
    });

    try {
      await CsvDownloader().downloadDurationStatistic(
        context: context,
        templateId: selectedTemplateId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroups: onlyOwnGroups,
        selection: durationSelection,
      );
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isDownloadingDurationCsv = false;
        });
      }
    }
  }

  // Field types supported by the field analysis.
  static const _fieldAnalysisFieldTypes = {
    'yesno',
    'checkbox',
    'multiplecheckbox',
    'singleselect',
    'multiselect',
    'singleuser',
    'multipleuser',
    'alarmautofill',
    'measurement',
    'measurementtimeseries',
    'personaldata',
    'injurymap',
    'volumein',
    'volumeout',
    'multipleaidservices',
  };

  static const _searchableFieldTypes = {
    'singleselect',
    'multiselect',
    'text',
    'yesno',
    'checkbox',
    'processnumber'
  };

  // Field types supported by the field sum.
  static const _fieldSumFieldTypes = {
    'text',
    'smalltext',
  };

  bool _hasValidIdAndName(Map<String, dynamic> field) {
    final fieldId = (field['id'] as String? ?? '').trim();
    final fieldName = (field['name'] as String? ?? '').trim();
    return fieldId.isNotEmpty && fieldName.isNotEmpty;
  }

  List<Map<String, dynamic>> _filterFieldAnalysisFields(
      List<Map<String, dynamic>> fields,
      ) {
    return fields.where((field) {
      final fieldType = (field['type'] as String? ?? '').trim().toLowerCase();
      return _hasValidIdAndName(field) && _fieldAnalysisFieldTypes.contains(fieldType);
    }).toList();
  }

  List<Map<String, dynamic>> _filterSearchableFields(
      List<Map<String, dynamic>> fields,
      ) {
    return fields.where((field) {
      final fieldType = (field['type'] as String? ?? '').trim().toLowerCase();
      return _hasValidIdAndName(field) && _searchableFieldTypes.contains(fieldType);
    }).toList();
  }

  List<Map<String, dynamic>> _filterFieldSumFields(
      List<Map<String, dynamic>> fields,
      ) {
    return fields.where((field) {
      final fieldType = (field['type'] as String? ?? '').trim().toLowerCase();
      return _hasValidIdAndName(field) && _fieldSumFieldTypes.contains(fieldType);
    }).toList();
  }

  Future<void> loadFieldAnalysisFields(String templateId) async {
    setState(() {
      isLoadingFieldAnalysisFields = true;
      fieldAnalysisFields = [];
    });

    try {
      final fetchedFields = await backendSaver.fetchFieldsAllVersions(
        context,
        templateId,
        purpose: FieldsAllVersionsPurpose.analysis,
      );
      final filtered = _filterFieldAnalysisFields(fetchedFields);
      _fieldAnalysisFieldsLoadedForTemplateId = templateId;
      if (mounted) {
        setState(() {
          fieldAnalysisFields = filtered;
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.templateFieldLoadError,
          Icons.error_outline,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingFieldAnalysisFields = false;
        });
      }
    }
  }

  Future<void> loadValueSearchFields(String templateId) async {
    setState(() {
      isLoadingValueSearchFields = true;
      valueSearchFields = [];
    });

    try {
      final fetchedFields = await backendSaver.fetchFieldsAllVersions(
        context,
        templateId,
        purpose: FieldsAllVersionsPurpose.search,
      );
      final filtered = _filterSearchableFields(fetchedFields);
      _valueSearchFieldsLoadedForTemplateId = templateId;
      if (mounted) {
        setState(() {
          valueSearchFields = filtered;
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.templateFieldLoadError,
          Icons.error_outline,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingValueSearchFields = false;
        });
      }
    }
  }

  // The selected field is reset, because the template is shared across tabs.
  Future<void> loadFieldSumFields(String templateId) async {
    setState(() {
      isLoadingFieldSumFields = true;
      fieldSumFields = [];
      fieldSumFieldId = null;
      fieldSumFieldName = null;
    });

    try {
      final fetchedFields = await backendSaver.fetchFieldsAllVersions(
        context,
        templateId,
        purpose: FieldsAllVersionsPurpose.analysis,
      );
      final filtered = _filterFieldSumFields(fetchedFields);
      _fieldSumFieldsLoadedForTemplateId = templateId;
      if (mounted) {
        setState(() {
          fieldSumFields = filtered;
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.templateFieldLoadError,
          Icons.error_outline,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingFieldSumFields = false;
        });
      }
    }
  }

  // The selected field is reset, because the template is shared across tabs.
  Future<void> loadHelperHoursFields(String templateId) async {
    setState(() {
      isLoadingHelperHoursFields = true;
      helperHoursFields = [];
      helperHoursFieldId = null;
      helperHoursFieldName = null;
    });

    try {
      final fetchedFields = await backendSaver.fetchFieldsAllVersions(
        context,
        templateId,
        purpose: FieldsAllVersionsPurpose.analysis,
      );
      final filtered = fetchedFields
          .where((field) =>
              _hasValidIdAndName(field) &&
              (field['type'] as String? ?? '').trim().toLowerCase() == 'multiplehelperhours')
          .toList();
      _helperHoursFieldsLoadedForTemplateId = templateId;
      if (mounted) {
        setState(() {
          helperHoursFields = filtered;
          if (filtered.length == 1) {
            helperHoursFieldId = filtered.first['id'] as String?;
            helperHoursFieldName = filtered.first['name'] as String?;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.templateFieldLoadError,
          Icons.error_outline,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingHelperHoursFields = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> _filterDurationFields(
      List<Map<String, dynamic>> fields,
      ) {
    return fields
        .where((field) => _hasValidIdAndName(field) && (isDurationTimeField(field) || isDurationDateField(field)))
        .toList();
  }

  // The selection is reset, because the template is shared across tabs.
  Future<void> loadDurationFields(String templateId) async {
    setState(() {
      isLoadingDurationFields = true;
      durationFields = [];
      durationSelection = const DurationStatisticSelection();
    });

    try {
      final fetchedFields = await backendSaver.fetchFieldsAllVersions(
        context,
        templateId,
        purpose: FieldsAllVersionsPurpose.search,
      );
      final filtered = _filterDurationFields(fetchedFields);
      _durationFieldsLoadedForTemplateId = templateId;
      if (mounted) {
        setState(() {
          durationFields = filtered;
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.templateFieldLoadError,
          Icons.error_outline,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingDurationFields = false;
        });
      }
    }
  }

  Map<String, dynamic>? _durationField(String? fieldId) {
    if (fieldId == null) return null;
    for (final field in durationFields) {
      if (field['id'] == fieldId) return field;
    }
    return null;
  }

  // Vehicles of the odometer field of a template.
  List<String> _getOdometerVehicles(String templateId) {
    final template = templates.firstWhere(
      (t) => t['id'] == templateId,
      orElse: () => {},
    );

    if (template.isEmpty) return [];
    final templateModel = template['templateModel'] as Map<String, dynamic>?;
    if (templateModel == null) return [];

    final schema = templateModel['Schema'] as List<dynamic>? ?? [];
    for (final category in schema) {
      final elements = (category['Elements'] as List<dynamic>?) ?? [];
      for (final element in elements) {
        if ((element['Type'] as String?) == 'Odometer') {
          return List<String>.from((element['Options'] as List<dynamic>?) ?? []);
        }
      }
    }
    return [];
  }

  Future<void> tryFetchStatistics(bool buttonClick) async {
    if (selectedTemplateId != null && buttonClick) {
      setState(() => isLoadingStats = true);
      final stats = await statisticHelper.fetchStatistics(
        templateId: selectedTemplateId!,
        onlyOwnGroup: onlyOwnGroups,
      );

      if (stats != null) {
        setState(() {
          statistics = stats;
          isLoadingStats = false;
        });
      } else {
        setState(() => isLoadingStats = false);
        ErrorNotification(AppLocalizations.of(context)!.statisticsFetchError, Icons.error_outline).show(context);
      }
    } else if (selectedTemplateId != null && startDate != null && endDate != null) {
      setState(() => isLoadingStats = true);
      final stats = await statisticHelper.fetchStatistics(
        templateId: selectedTemplateId!,
        startDate: startDate!,
        endDate: endDate!,
        onlyOwnGroup: onlyOwnGroups,
      );

      if (stats != null) {
        setState(() {
          statistics = stats;
          isLoadingStats = false;
        });
      } else {
        setState(() => isLoadingStats = false);
        ErrorNotification(AppLocalizations.of(context)!.statisticsFetchError, Icons.error_outline).show(context);
      }
    }
  }

  Future<void> fetchFieldStatistics() async {
    if (selectedTemplateId == null || selectedFieldId == null || startDate == null || endDate == null) return;

    setState(() => isLoadingStats = true);

    final stats = await statisticHelper.fetchFieldStatistics(
      templateId: selectedTemplateId!,
      fieldId: selectedFieldId!,
      startDate: startDate!,
      endDate: endDate!,
      onlyOwnGroup: onlyOwnGroups,
    );

    setState(() {
      fieldStatistics = stats;
      isLoadingStats = false;
    });
  }

  Future<void> compareTimePeriods() async {
    if (selectedTemplateId == null ||
        period1Start == null || period1End == null ||
        period2Start == null || period2End == null) {
      return;
    }

    setState(() => isLoadingStats = true);

    final comparison = await statisticHelper.compareTimePeriods(
      templateId: selectedTemplateId!,
      period1Start: period1Start!,
      period1End: period1End!,
      period2Start: period2Start!,
      period2End: period2End!,
      onlyOwnGroup: onlyOwnGroups,
    );

    setState(() {
      comparisonData = comparison;
      isLoadingStats = false;
    });
  }

  Future<void> fetchProtocolsByValue() async {
    if (selectedTemplateId == null ||
        valueSearchFieldId == null ||
        valueSearchValue == null ||
        valueSearchValue!.isEmpty) {
      return;
    }

    setState(() => isLoadingStats = true);

    final results = await statisticHelper.fetchProtocolsByFieldValue(
      templateId: selectedTemplateId!,
      fieldId: valueSearchFieldId!,
      fieldValue: valueSearchValue!,
      startDate: valueSearchStartDate,
      endDate: valueSearchEndDate,
      page: valueSearchPage,
      pageSize: valueSearchPageSize,
      onlyOwnGroup: onlyOwnGroups,
    );

    if (results == null) {
      setState(() => isLoadingStats = false);
      return;
    }

    setState(() {
      final newItems = (results['matchingProtocols'] as List?) ?? [];
      final oldItems = (valueSearchResults?['matchingProtocols'] as List?) ?? [];

      final merged = (valueSearchPage == 0) ? newItems : [...oldItems, ...newItems];

      valueSearchResults = {
        ...results,
        'matchingProtocols': merged,
      };
      isLoadingStats = false;
    });
  }

  Future<void> fetchOdometer() async {
    if (selectedTemplateId == null || odometerSelectedVehicle == null || startDate == null || endDate == null) return;

    setState(() => isLoadingStats = true);

    final stats = await statisticHelper.fetchOdometerStatistics(
      templateId: selectedTemplateId!,
      vehicle: odometerSelectedVehicle!,
      startDate: startDate!,
      endDate: endDate!,
      onlyOwnGroup: onlyOwnGroups,
    );

    if (stats != null) {
      setState(() {
        odometerResult = stats;
        isLoadingStats = false;
      });
    } else {
      setState(() => isLoadingStats = false);
      ErrorNotification(AppLocalizations.of(context)!.statisticsFetchError, Icons.error_outline).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleWidget(
      requiredPermission: [Permission.readStatistics],
      allPermissionsRequired: true,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.navBarItemStats,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              Tab(text: AppLocalizations.of(context)!.dashboardTab, icon: const Icon(Icons.dashboard)),
              Tab(text: AppLocalizations.of(context)!.statsBasic, icon: const Icon(Icons.analytics)),
              Tab(text: AppLocalizations.of(context)!.statsFieldAnalysis, icon: const Icon(Icons.pie_chart)),
              Tab(text: AppLocalizations.of(context)!.statsCompareTimePeriods, icon: const Icon(Icons.compare_arrows)),
              Tab(text: AppLocalizations.of(context)!.statsFieldValues, icon: const Icon(Icons.filter_list)),
              Tab(
                icon: const Icon(Icons.functions),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.fieldSumCsvExportTab),
                    const SizedBox(width: 6),
                    NewBadge(tooltip: AppLocalizations.of(context)!.newFieldSumCsvExportTooltip),
                  ],
                ),
              ),
              Tab(
                icon: const Icon(Icons.timelapse),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.durationCsvExportTab),
                    const SizedBox(width: 6),
                    NewBadge(tooltip: AppLocalizations.of(context)!.newDurationCsvExportTooltip),
                  ],
                ),
              ),
              Tab(
                icon: const Icon(Icons.groups),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.helperHoursCsvExportTab),
                    const SizedBox(width: 6),
                    NewBadge(tooltip: AppLocalizations.of(context)!.newHelperHoursCsvExportTooltip),
                  ],
                ),
              ),
              Tab(
                icon: const Icon(Icons.route),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.vehicleTripCsvExportTab),
                    const SizedBox(width: 6),
                    NewBadge(tooltip: AppLocalizations.of(context)!.newVehicleTripCsvExportTooltip),
                  ],
                ),
              ),
              Tab(
                icon: const Icon(Icons.speed),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.odometerStatisticsTab),
                    const SizedBox(width: 6),
                    DeprecatedBadge(tooltip: AppLocalizations.of(context)!.deprecatedOdometerTooltip),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            const DashboardTab(),
            _whenLoaded(_buildBasicStatsTab),
            _whenLoaded(_buildFieldAnalysisTab),
            _whenLoaded(_buildComparisonTab),
            _whenLoaded(_buildValueSearchTab),
            _whenLoaded(_buildFieldSumTab),
            _whenLoaded(_buildDurationTab),
            _whenLoaded(_buildHelperHoursTab),
            _whenLoaded(_buildVehicleTripExportTab),
            _whenLoaded(_buildOdometerTab),
          ],
        ),
        bottomNavigationBar: NavBar(),
      ),
    );
  }

  Widget _whenLoaded(Widget Function() build) =>
      isLoading ? const Center(child: CircularProgressIndicator()) : build();

  Widget _buildBasicStatsTab() {
    return BasicStatsTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      startDate: startDate,
      endDate: endDate,
      isLoadingStats: isLoadingStats,
      isDownloadingCsv: isDownloadingBasicCsv,
      statistics: statistics,
      onlyOwnGroups: onlyOwnGroups,
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
        tryFetchStatistics(false);
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
        tryFetchStatistics(false);
      },
      onExecute: () => tryFetchStatistics(false),
      onOnlyOwnChanged: (val) {
        setState(() {
          onlyOwnGroups = val;
        });
        tryFetchStatistics(false);
      },
      onDownloadCsv: downloadBasicStatisticCsv,
    );
  }

  Widget _buildFieldAnalysisTab() {
    return FieldAnalysisTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      selectedFieldId: selectedFieldId,
      selectedFieldName: selectedFieldName,
      startDate: startDate,
      endDate: endDate,
      isLoadingStats: isLoadingStats,
      isDownloadingCsv: isDownloadingFieldAnalysisCsv,
      fieldStatistics: fieldStatistics,
      fields: fieldAnalysisFields,
      isLoadingFields: isLoadingFieldAnalysisFields,
      onlyOwnGroups: onlyOwnGroups,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
        fetchFieldStatistics();
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
        if (templateId != null) {
          loadFieldAnalysisFields(templateId);
        }
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
        fetchFieldStatistics();
      },
      onFieldSelected: (fieldId, fieldName) {
        setState(() {
          selectedFieldId = fieldId;
          selectedFieldName = fieldName;
        });
        fetchFieldStatistics();
      },
      onExecute: fetchFieldStatistics,
      onDownloadCsv: downloadFieldAnalysisStatisticCsv,
    );
  }

  Widget _buildComparisonTab() {
    return ComparisonTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      period1Start: period1Start,
      period1End: period1End,
      period2Start: period2Start,
      period2End: period2End,
      isLoadingStats: isLoadingStats,
      comparisonData: comparisonData,
      onlyOwnGroups: onlyOwnGroups,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
        compareTimePeriods();
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
      },
      onPeriod1DateSelected: (date, isStart) {
        setState(() {
          if (isStart) {
            period1Start = date;
          } else {
            period1End = date;
          }
        });
      },
      onPeriod2DateSelected: (date, isStart) {
        setState(() {
          if (isStart) {
            period2Start = date;
          } else {
            period2End = date;
          }
        });
        compareTimePeriods();
      },
      onCompare: compareTimePeriods,
    );
  }

  Widget _buildValueSearchTab() {
    return ValueSearchTab(
      templates: templates,
      groupList: groupList,
      valueSearchTemplateId: selectedTemplateId,
      valueSearchFieldId: valueSearchFieldId,
      valueSearchFieldName: valueSearchFieldName,
      valueSearchFieldType: valueSearchFieldType,
      valueSearchFieldData: valueSearchFieldData,
      valueSearchValue: valueSearchValue,
      valueSearchStartDate: valueSearchStartDate,
      valueSearchEndDate: valueSearchEndDate,
      isLoadingStats: isLoadingStats,
      valueSearchResults: valueSearchResults,
      searchableFields: valueSearchFields,
      isLoadingFields: isLoadingValueSearchFields,
      onlyOwnGroups: onlyOwnGroups,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
        fetchProtocolsByValue();
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          valueSearchFieldId = null;
          valueSearchFieldName = null;
          valueSearchFieldType = null;
          valueSearchFieldData = null;
          valueSearchValue = null;
          valueSearchResults = null;
        });
        if (templateId != null) {
          loadValueSearchFields(templateId);
        }
      },
      onFieldSelected: (fieldId, fieldName, fieldType, fieldData) {
        setState(() {
          valueSearchFieldId = fieldId;
          valueSearchFieldName = fieldName;
          valueSearchFieldType = fieldType;
          valueSearchFieldData = fieldData;
          valueSearchValue = null;
          valueSearchResults = null;
        });
      },
      onValueSelected: (value) {
        setState(() {
          valueSearchValue = value;
        });
      },
      onStartDateSelected: (date) {
        setState(() => valueSearchStartDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => valueSearchEndDate = date);
      },
      onSearch: () {
        setState(() {
          valueSearchPage = 0;
          valueSearchResults = null;
        });
        fetchProtocolsByValue();
      },
      onLoadMore: () {
        setState(() => valueSearchPage++);
        fetchProtocolsByValue();
      },
    );
  }

  Widget _buildOdometerTab() {
    return OdometerTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      startDate: startDate,
      endDate: endDate,
      onlyOwnGroups: onlyOwnGroups,
      selectedVehicle: odometerSelectedVehicle,
      isLoadingStats: isLoadingStats,
      odometerResult: odometerResult,
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
          odometerSelectedVehicle = null;
          odometerResult = null;
        });
        if (templateId != null) {
          final vehicles = _getOdometerVehicles(templateId);
          if (vehicles.length == 1) {
            setState(() {
              odometerSelectedVehicle = vehicles.first;
            });
            if (startDate != null && endDate != null) fetchOdometer();
          }
        }
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
        if (selectedTemplateId != null && odometerSelectedVehicle != null && endDate != null) fetchOdometer();
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
        if (selectedTemplateId != null && odometerSelectedVehicle != null && startDate != null) fetchOdometer();
      },
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
        if (selectedTemplateId != null && odometerSelectedVehicle != null && startDate != null && endDate != null) fetchOdometer();
      },
      onVehicleSelected: (String? p1) {
        setState(() {
          odometerSelectedVehicle = p1;
          odometerResult = null;
        });
        if (selectedTemplateId != null && p1 != null && startDate != null && endDate != null) fetchOdometer();
      },
      onExecute: () {
        odometerResult = null;
        fetchOdometer();
      },
    );
  }

  Widget _buildVehicleTripExportTab() {
    return VehicleTripExportTab(
      groupList: groupList,
      selectedGroupId: vehicleTripSelectedGroupId,
      startDate: vehicleTripStartDate,
      endDate: vehicleTripEndDate,
      onlyOwnGroups: vehicleTripOnlyOwnGroups,
      isDownloadingCsv: isDownloadingVehicleTripCsv,
      onGroupSelected: (groupId) {
        setState(() {
          vehicleTripSelectedGroupId = groupId;
        });
      },
      onStartDateSelected: (date) {
        setState(() => vehicleTripStartDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => vehicleTripEndDate = date);
      },
      onOnlyOwnChanged: (val) {
        setState(() => vehicleTripOnlyOwnGroups = val);
      },
      onDownloadCsv: downloadVehicleTripStatisticCsv,
    );
  }

  Widget _buildFieldSumTab() {
    return FieldSumTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      selectedFieldId: fieldSumFieldId,
      selectedFieldName: fieldSumFieldName,
      startDate: startDate,
      endDate: endDate,
      isDownloadingCsv: isDownloadingFieldSumCsv,
      fields: fieldSumFields,
      isLoadingFields: isLoadingFieldSumFields,
      onlyOwnGroups: onlyOwnGroups,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
        if (templateId != null) {
          loadFieldSumFields(templateId);
        }
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
      },
      onFieldSelected: (fieldId, fieldName) {
        setState(() {
          fieldSumFieldId = fieldId;
          fieldSumFieldName = fieldName;
        });
      },
      onDownloadCsv: downloadFieldSumStatisticCsv,
    );
  }

  Widget _buildHelperHoursTab() {
    return HelperHoursTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      selectedFieldId: helperHoursFieldId,
      selectedFieldName: helperHoursFieldName,
      startDate: startDate,
      endDate: endDate,
      isDownloadingCsv: isDownloadingHelperHoursCsv,
      fields: helperHoursFields,
      isLoadingFields: isLoadingHelperHoursFields,
      onlyOwnGroups: onlyOwnGroups,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
        if (templateId != null) {
          loadHelperHoursFields(templateId);
        }
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
      },
      onFieldSelected: (fieldId, fieldName) {
        setState(() {
          helperHoursFieldId = fieldId;
          helperHoursFieldName = fieldName;
        });
      },
      onDownloadCsv: downloadHelperHoursStatisticCsv,
    );
  }

  Widget _buildDurationTab() {
    return DurationTab(
      templates: templates,
      groupList: groupList,
      selectedTemplateId: selectedTemplateId,
      startDate: startDate,
      endDate: endDate,
      isDownloadingCsv: isDownloadingDurationCsv,
      fields: durationFields,
      isLoadingFields: isLoadingDurationFields,
      onlyOwnGroups: onlyOwnGroups,
      selection: durationSelection,
      onOnlyOwnChanged: (val) {
        setState(() => onlyOwnGroups = val);
      },
      onTemplateSelected: (templateId) {
        setState(() {
          selectedTemplateId = templateId;
          selectedFieldId = null;
          selectedFieldName = null;
          fieldStatistics = null;
        });
        if (templateId != null) {
          loadDurationFields(templateId);
        }
      },
      onStartDateSelected: (date) {
        setState(() => startDate = date);
      },
      onEndDateSelected: (date) {
        setState(() => endDate = date);
      },
      onTimeFieldSelected: (point, fieldId) {
        setState(() {
          durationSelection = durationSelection.withTimeField(point, _durationField(fieldId));
        });
      },
      onTimeStatusSelected: (point, status) {
        setState(() {
          durationSelection = durationSelection.withTimeStatus(point, status);
        });
      },
      onDateFieldSelected: (point, fieldId) {
        setState(() {
          durationSelection = durationSelection.withDateField(point, fieldId);
        });
      },
      onDownloadCsv: downloadDurationStatisticCsv,
    );
  }
}

