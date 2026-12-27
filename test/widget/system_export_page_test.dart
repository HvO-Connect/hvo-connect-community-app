import 'dart:typed_data';

import 'package:app/components/role_widget.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:app/src/system_export/models/export_metadata.dart';
import 'package:app/src/system_export/models/export_request.dart';
import 'package:app/src/system_export/models/import_result.dart';
import 'package:app/src/system_export/system_export_service.dart';
import 'package:app/src/widgets/export_start_dialog.dart';
import 'package:app/src/widgets/import_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// User manager with configurable permissions.

class _FakeUserManager extends ChangeNotifier implements UserManager {
  final Set<Permission> _permissions;

  _FakeUserManager({Set<Permission> permissions = const {}})
      : _permissions = permissions;

  @override
  bool hasPermission(
    Permission perm, {
    bool checkApplication = true,
    bool checkGroups = true,
  }) =>
      _permissions.contains(perm);

  @override
  UserData? get currentUser => UserData(
        groupPermissions: {},
        applicationPermissions: {'global': _permissions},
      );

  @override
  Future<void> fetchAndSetUserData() async {}
  @override
  Object? get lastFetchError => null;
  @override
  Future<void> loadPermissionsFromCache() async {}
  @override
  Future<bool> canFetch() async => false;
  @override
  void startPeriodicCheck() {}
  @override
  void stopAutoRefresh() {}
  @override
  void clearUserData() {}
  @override
  List<dynamic> parsePermissions(dynamic decoded) => [];
  @override
  DatabaseService get databaseService => DatabaseService();
}

class _FakeSystemExportService extends SystemExportService {
  List<ExportMetadata> exportsToReturn = [];
  bool throwOnList = false;

  @override
  Future<List<ExportMetadata>> listExports({BuildContext? context}) async {
    if (throwOnList) throw Exception('network error');
    return exportsToReturn;
  }

  @override
  Future<ExportMetadata> startExport(ExportRequest req,
      {BuildContext? context}) async =>
      ExportMetadata(
        id: 'fake-id',
        objectName: 'export-fake.hvoe',
        createdAt: DateTime.now(),
        scope: req.scope,
        status: 'pending',
      );

  @override
  Future<void> deleteExport(String exportId, {BuildContext? context}) async {}

  @override
  Future<Uint8List> downloadAndDecrypt(String exportId,
      {String? cekHex, BuildContext? context}) async =>
      Uint8List.fromList([1, 2, 3]);

  @override
  Future<ImportResult> importByObjectName({
    required String password,
    required String exportObjectName,
    BuildContext? context,
  }) async =>
      const ImportResult(success: true, message: 'ok');

  @override
  Future<ImportResult> importByFile({
    required Uint8List fileBytes,
    required String password,
    BuildContext? context,
  }) async =>
      const ImportResult(success: true, message: 'ok');
}

Widget _wrap(Widget child, UserManager userManager) {
  return ChangeNotifierProvider<UserManager>.value(
    value: userManager,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('RoleWidget – system:export permission guard', () {
    testWidgets('shows child when user has systemExport permission',
        (tester) async {
      final manager = _FakeUserManager(
        permissions: {Permission.systemExport},
      );

      await tester.pumpWidget(
        _wrap(
          RoleWidget(
            requiredPermission: const [Permission.systemExport],
            onlyApplicationPermissions: true,
            child: const Text('SECRET CONTENT'),
          ),
          manager,
        ),
      );
      await tester.pump();

      expect(find.text('SECRET CONTENT'), findsOneWidget);
    });

    testWidgets('hides child and shows error card when permission missing',
        (tester) async {
      final manager = _FakeUserManager(permissions: {});

      await tester.pumpWidget(
        _wrap(
          RoleWidget(
            requiredPermission: const [Permission.systemExport],
            onlyApplicationPermissions: true,
            child: const Text('SECRET CONTENT'),
          ),
          manager,
        ),
      );
      await tester.pump();

      expect(find.text('SECRET CONTENT'), findsNothing);
      expect(find.byType(Card), findsWidgets);
    });
  });

  group('ExportStartDialog', () {
    testWidgets('renders with scope selector and checkboxes', (tester) async {
      final manager = _FakeUserManager(permissions: {Permission.systemExport});

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showDialog<ExportRequest>(
                context: ctx,
                builder: (_) => const ExportStartDialog(),
              ),
              child: const Text('Open'),
            ),
          ),
          manager,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(ExportStartDialog), findsOneWidget);

      expect(find.byType(SegmentedButton<String>), findsOneWidget);

      final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
      for (final cb in checkboxes) {
        expect(cb.value, isTrue);
      }
    });

    testWidgets('confirm button is enabled with valid scope', (tester) async {
      final manager = _FakeUserManager(permissions: {Permission.systemExport});

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showDialog<ExportRequest>(
                context: ctx,
                builder: (_) => const ExportStartDialog(),
              ),
              child: const Text('Open'),
            ),
          ),
          manager,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final confirmFinder = find.byWidgetPredicate((w) => w is FilledButton);
      expect(confirmFinder, findsWidgets);
      final btn = tester.widgetList<FilledButton>(confirmFinder).last;
      expect(btn.onPressed, isNotNull);
    });
  });

  group('ImportDialog', () {
    testWidgets('import button disabled when key and object name empty',
        (tester) async {
      final manager = _FakeUserManager(permissions: {Permission.systemExport});
      final service = _FakeSystemExportService();

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                builder: (_) => ImportDialog(service: service),
              ),
              child: const Text('Open'),
            ),
          ),
          manager,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(ImportDialog), findsOneWidget);

      final buttons = tester.widgetList<FilledButton>(
          find.byWidgetPredicate((w) => w is FilledButton));
      final importBtn = buttons.last;
      expect(importBtn.onPressed, isNull);
    });

    testWidgets('import button enabled after valid key and object name entered',
        (tester) async {
      final manager = _FakeUserManager(permissions: {Permission.systemExport});
      final service = _FakeSystemExportService();

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                builder: (_) => ImportDialog(service: service),
              ),
              child: const Text('Open'),
            ),
          ),
          manager,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'export-2026-04-01-12345.hvoe',
      );

      await tester.enterText(
        find.byType(TextFormField).last,
        'a' * 40,
      );
      await tester.pump();

      final buttons = tester.widgetList<FilledButton>(
          find.byWidgetPredicate((w) => w is FilledButton));
      final importBtn = buttons.last;
      expect(importBtn.onPressed, isNotNull);
    });

    testWidgets('AES key with wrong length keeps button disabled',
        (tester) async {
      final manager = _FakeUserManager(permissions: {Permission.systemExport});
      final service = _FakeSystemExportService();

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                builder: (_) => ImportDialog(service: service),
              ),
              child: const Text('Open'),
            ),
          ),
          manager,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'export-2026-04-01-12345.hvoe',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'a' * 32,
      );
      await tester.pump();

      final buttons = tester.widgetList<FilledButton>(
          find.byWidgetPredicate((w) => w is FilledButton));
      final importBtn = buttons.last;
      expect(importBtn.onPressed, isNull);
    });
  });
}
