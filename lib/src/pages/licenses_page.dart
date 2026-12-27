import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:app/l10n/gen/app_localizations.dart';

import '../services/license_service.dart';
import '../widgets/license_tile.dart';

// License page with search.
class LicensesPage extends StatefulWidget {
  const LicensesPage({super.key});

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  List<PackageLicense>? _allLicenses;
  List<PackageLicense> _filtered = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _appName = '';
  String _appVersion = '';

  final TextEditingController _searchController = TextEditingController();
  final LicenseService _service = LicenseService();

  @override
  void initState() {
    super.initState();
    _loadAll();
    _searchController.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadAppInfo(), _loadLicenses()]);
  }

  Future<void> _loadAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appName = info.appName;
          _appVersion = info.version;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadLicenses() async {
    try {
      final licenses = await _service.fetchLicenses();
      if (mounted) {
        setState(() {
          _allLicenses = licenses;
          _filtered = licenses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppLocalizations.of(context)!.licensesPageErrorLoading(e);
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilter() {
    if (_allLicenses == null) return;
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filtered = query.isEmpty
          ? _allLicenses!
          : _allLicenses!
              .where((l) => l.packageName.toLowerCase().contains(query))
              .toList();
    });
  }

  void _clearSearch() => _searchController.clear();

  void _showFallbackLicensePage() {
    showLicensePage(
      context: context,
      applicationName: _appName.isNotEmpty ? _appName : 'App',
      applicationVersion: _appVersion.isNotEmpty ? _appVersion : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.licensesPageTitle),
            if (_appName.isNotEmpty || _appVersion.isNotEmpty)
              Text(
                [_appName, _appVersion].where((s) => s.isNotEmpty).join(' · '),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimary
                          .withAlpha(180),
                    ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.licensesPageFallbackTooltip,
            icon: const Icon(Icons.open_in_new),
            onPressed: _showFallbackLicensePage,
          ),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(controller: _searchController, onClear: _clearSearch),
          Expanded(child: _buildBody(l10n)),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.licensesPageLoading),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return _ErrorView(
        message: _errorMessage!,
        retryLabel: l10n.licensesPageRetry,
        fallbackLabel: l10n.licensesPageFallbackTooltip,
        onFallback: _showFallbackLicensePage,
        onRetry: () {
          setState(() {
            _isLoading = true;
            _errorMessage = null;
          });
          _loadLicenses();
        },
      );
    }

    if (_filtered.isEmpty) {
      return Center(child: Text(l10n.licensesPageEmpty));
    }

    return Scrollbar(
      child: ListView.builder(
        key: const PageStorageKey('licenses_list'),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _filtered.length,
        itemBuilder: (_, index) => LicenseTile(license: _filtered[index]),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClear;

  const _SearchBar({required this.controller, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.licensesPageSearchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isNotEmpty
                ? IconButton(
                    tooltip: l10n.licensesPageSearchClear,
                    icon: const Icon(Icons.clear),
                    onPressed: onClear,
                  )
                : const SizedBox.shrink(),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final String retryLabel;
  final String fallbackLabel;
  final VoidCallback onFallback;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.retryLabel,
    required this.fallbackLabel,
    required this.onFallback,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onFallback,
              icon: const Icon(Icons.open_in_new),
              label: Text(fallbackLabel),
            ),
          ],
        ),
      ),
    );
  }
}
