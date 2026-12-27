import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/protocol_template_resolver.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/pages/fill_protocol_templates/fields_fillable_template.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakeUserManager extends ChangeNotifier implements UserManager {
  @override
  bool hasPermission(Permission perm, {bool checkApplication = true, bool checkGroups = true}) => true;

  @override
  UserData? get currentUser => UserData(groupPermissions: {}, applicationPermissions: {});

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

const _hideIfKontrolle = {
  'Mode': 'hideIf',
  'Match': 'any',
  'Conditions': [
    {'FieldId': 'kontrolle', 'Operator': 'equals', 'Value': 'true'},
  ],
};

// Two template versions that differ in the mandatory setting and conditions.
// The legacy version has no condition format.
Map<String, dynamic> _template(int version, {bool legacy = false}) => {
      'id': 't1',
      'version': version,
      'templateModel': {
        if (!legacy) 'ConditionFormat': 2,
        'Schema': [
          {
            'Name': 'A',
            'Elements': [
              {'ID': 'kontrolle', 'Name': 'Kontrolle v$version', 'Type': 'Checkbox', 'Mandatory': false},
              {
                'ID': 'befund',
                'Name': 'Befund',
                'Type': 'Checkbox',
                'Mandatory': version == 1,
                if (version == 1 && !legacy) 'Visibility': _hideIfKontrolle,
              },
            ],
            if (legacy) 'Ruleset': [_legacyHideBefundRule],
          },
          for (final name in ['B', 'C']) {'Name': name, 'Elements': []},
        ],
      },
    };

const _legacyHideBefundRule = {
  'ID': 'r1',
  'TriggerFieldId': 'kontrolle',
  'Condition': {'Operator': 'equals', 'Value': 'true'},
  'Actions': [
    {'Type': 'hideField', 'TargetFieldIds': ['befund']},
  ],
};

// Protocol with a checked field. Old rule copies are ignored.
List<dynamic> _protocolSchema({bool withLegacyRulesCopy = false}) => [
      {
        'Name': 'A',
        'Elements': [
          {'ID': 'kontrolle', 'Value': ['true']},
          {'ID': 'befund', 'Value': []},
        ],
        if (withLegacyRulesCopy) 'Ruleset': [_legacyHideBefundRule],
      },
      for (final name in ['B', 'C']) {'Name': name, 'Elements': []},
    ];

// Local protocols may use another version offline.
typedef _Case = ({
  String name,
  bool local,
  int? cachedVersion,
  int protocolVersion,
  bool online,
  int? localCopyVersion,
  bool expectFetch,
  int? expectedVersion,
});

const List<_Case> _cases = [
  (
    name: 'Neues Protokoll, online', local: false,
    cachedVersion: 2, protocolVersion: 2, online: true, localCopyVersion: null,
    expectFetch: false, expectedVersion: 2,
  ),
  (
    name: 'Neues Protokoll, offline', local: false,
    cachedVersion: 2, protocolVersion: 2, online: false, localCopyVersion: null,
    expectFetch: false, expectedVersion: 2,
  ),
  (
    name: 'Lokales Protokoll, gleiche Version, offline', local: true,
    cachedVersion: 1, protocolVersion: 1, online: false, localCopyVersion: null,
    expectFetch: false, expectedVersion: 1,
  ),
  (
    name: 'Lokales Protokoll mit Template-Kopie, ältere Version, offline: Version der Kopie', local: true,
    cachedVersion: 2, protocolVersion: 1, online: false, localCopyVersion: 1,
    expectFetch: false, expectedVersion: 1,
  ),
  (
    name: 'Lokales Protokoll mit Template-Kopie, ältere Version, online: Kopie, kein Abruf', local: true,
    cachedVersion: 2, protocolVersion: 1, online: true, localCopyVersion: 1,
    expectFetch: false, expectedVersion: 1,
  ),
  (
    // The copy does not match the version and is ignored.
    name: 'Lokales Protokoll, Template-Kopie anderer Version: normaler Weg', local: true,
    cachedVersion: 1, protocolVersion: 1, online: false, localCopyVersion: 2,
    expectFetch: false, expectedVersion: 1,
  ),
  (
    name: 'Lokales Protokoll ohne Template-Kopie, ältere Version, online: Version vom Backend', local: true,
    cachedVersion: 2, protocolVersion: 1, online: true, localCopyVersion: null,
    expectFetch: true, expectedVersion: 1,
  ),
  (
    // Saved before template copies existed, uses the current version.
    name: 'Lokales Protokoll ohne Template-Kopie, ältere Version, offline: Rückfall auf aktuelle Version', local: true,
    cachedVersion: 2, protocolVersion: 1, online: false, localCopyVersion: null,
    expectFetch: true, expectedVersion: 2,
  ),
  (
    name: 'Entwurf/abgelehnt, gleiche Version', local: false,
    cachedVersion: 2, protocolVersion: 2, online: true, localCopyVersion: null,
    expectFetch: false, expectedVersion: 2,
  ),
  (
    name: 'Entwurf/abgelehnt, ältere Version: Template und Bedingungen der Entwurfs-Version', local: false,
    cachedVersion: 2, protocolVersion: 1, online: true, localCopyVersion: null,
    expectFetch: true, expectedVersion: 1,
  ),
  (
    // Never uses the version of another template.
    name: 'Entwurf/abgelehnt/veröffentlicht, ältere Version, offline: keine fremde Version', local: false,
    cachedVersion: 2, protocolVersion: 1, online: false, localCopyVersion: null,
    expectFetch: true, expectedVersion: null,
  ),
  (
    name: 'Entwurf/abgelehnt, gleiche Version, offline', local: false,
    cachedVersion: 2, protocolVersion: 2, online: false, localCopyVersion: null,
    expectFetch: false, expectedVersion: 2,
  ),
  (
    name: 'Entwurf/abgelehnt, Template nicht lokal: Version vom Backend', local: false,
    cachedVersion: null, protocolVersion: 1, online: true, localCopyVersion: null,
    expectFetch: true, expectedVersion: 1,
  ),
  (
    name: 'Template weder lokal noch abrufbar: keine Kategorien', local: false,
    cachedVersion: null, protocolVersion: 1, online: false, localCopyVersion: null,
    expectFetch: true, expectedVersion: null,
  ),
];

void main() {
  group('Jeder Fall: Template-Version, Pflicht-Infos und Bedingungen', () {
    for (final c in _cases) {
      test(c.name, () async {
        var fetches = 0;
        final template = await resolveProtocolTemplate(
          localProtocolTemplate: c.localCopyVersion == null ? null : _template(c.localCopyVersion!),
          cached: c.cachedVersion == null ? null : _template(c.cachedVersion!),
          protocolVersion: c.protocolVersion,
          allowOtherVersion: c.local,
          fetchVersion: () async {
            fetches++;
            if (!c.online) throw Exception('offline');
            return _template(c.protocolVersion);
          },
        );

        expect(fetches, c.expectFetch ? 1 : 0, reason: 'Abruf vom Backend');
        if (c.expectedVersion == null) {
          expect(template, isNull);
          return;
        }
        expect(template!['version'], c.expectedVersion);

        final categories = buildProtocolCategories(
          _protocolSchema(withLegacyRulesCopy: true),
          template['templateModel']['Schema'] as List<dynamic>,
        );
        final befund = categories.first.elements.firstWhere((f) => f.id == 'befund');
        final isV1 = c.expectedVersion == 1;
        expect(befund.isMandatory, isV1, reason: 'Pflicht-Info');
        expect(befund.hiddenByRuleset, isV1, reason: 'Bedingung');
      });
    }
  });

  group('Templates im alten Format (vor den Bedingungen)', () {
    test('lokale Kopie im alten Format wird verworfen, die Version neu geladen', () async {
      var fetches = 0;
      final result = await resolveProtocolTemplate(
        localProtocolTemplate: _template(1, legacy: true),
        cached: _template(2),
        protocolVersion: 1,
        fetchVersion: () async {
          fetches++;
          return _template(1);
        },
      );
      expect(fetches, 1);
      expect(result!['templateModel']['ConditionFormat'], 2);
    });

    test('gespeichertes Template im alten Format wird trotz gleicher Version neu geladen', () async {
      var fetches = 0;
      final result = await resolveProtocolTemplate(
        cached: _template(2, legacy: true),
        protocolVersion: 2,
        fetchVersion: () async {
          fetches++;
          return _template(2);
        },
      );
      expect(fetches, 1);
      expect(result!['templateModel']['ConditionFormat'], 2);
    });

    test('offline direkt nach dem Update: altes Template als Rückfall, ohne Bedingungen', () async {
      final result = await resolveProtocolTemplate(
        cached: _template(1, legacy: true),
        protocolVersion: 1,
        fetchVersion: () async => throw Exception('offline'),
      );
      expect(result!['templateModel']['ConditionFormat'], isNull);

      final categories = buildProtocolCategories(
        _protocolSchema(),
        result['templateModel']['Schema'] as List<dynamic>,
      );
      expect(categories.first.elements.firstWhere((f) => f.id == 'befund').hiddenByRuleset, isFalse);
    });
  });

  group('resolveProtocolTemplate', () {
    test('Lokales Protokoll, Abruf liefert nichts: gespeicherte Version wie bisher', () async {
      final result = await resolveProtocolTemplate(
        cached: _template(2),
        protocolVersion: 1,
        allowOtherVersion: true,
        fetchVersion: () async => null,
      );
      expect(result!['version'], 2);
    });

    test('Protokoll vom Backend, Abruf liefert nichts (z. B. Version gelöscht): keine fremde Version', () async {
      final result = await resolveProtocolTemplate(
        cached: _template(2),
        protocolVersion: 1,
        fetchVersion: () async => null,
      );
      expect(result, isNull);
    });

    test('Protokoll vom Backend, Abruf schlägt fehl (Timeout/Serverfehler): keine fremde Version', () async {
      final result = await resolveProtocolTemplate(
        cached: _template(2),
        protocolVersion: 1,
        fetchVersion: () async => throw Exception('timeout'),
      );
      expect(result, isNull);
    });

    test('Protokoll vom Backend, gleiche Version im alten Format, offline: altes Template derselben Version', () async {
      final result = await resolveProtocolTemplate(
        cached: _template(2, legacy: true),
        protocolVersion: 2,
        fetchVersion: () async => throw Exception('offline'),
      );
      expect(result!['version'], 2);
    });

    test('Protokoll ohne Version: gespeicherte Version, kein Abruf', () async {
      var fetches = 0;
      final result = await resolveProtocolTemplate(
        cached: _template(2),
        protocolVersion: null,
        fetchVersion: () async {
          fetches++;
          return null;
        },
      );
      expect(result!['version'], 2);
      expect(fetches, 0);
    });
  });

  group('buildProtocolCategories', () {
    test('mehr Kategorien im Protokoll als im Template: kein Absturz, Felder sichtbar', () {
      final categories = buildProtocolCategories(
        [
          ..._protocolSchema(),
          {
            'Name': 'D',
            'Elements': [
              {'ID': 'extra', 'Value': []},
            ],
          },
        ],
        _template(1)['templateModel']['Schema'] as List<dynamic>,
      );
      expect(categories.map((c) => c.name), ['A', 'B', 'C', 'D']);
      expect(categories.last.elements.single.hiddenByRuleset, isFalse);
    });
  });

  group('Feld-Seite', () {
    final de = lookupAppLocalizations(const Locale('de'));
    final publishedProtocol = <String, dynamic>{
      'id': 'p1',
      'protocolModel': {'version': 1},
    };

    Future<void> pumpPage(
      WidgetTester tester, {
      required Map<String, dynamic> template,
      required int index,
      bool isEvaluationMode = false,
      List<dynamic>? protocolSchema,
    }) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final categories = buildProtocolCategories(
        protocolSchema ?? _protocolSchema(),
        template['templateModel']['Schema'] as List<dynamic>,
      );
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<UserManager>.value(value: _FakeUserManager()),
          ChangeNotifierProvider(create: (_) => MandatoryStatusNotifier()),
          ChangeNotifierProvider.value(value: OnlineStatusNotifier()),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FieldsFillableTemplatePage(
            templateId: 't1',
            template: template,
            publishedProtocol: publishedProtocol,
            category: categories[index],
            categoryIndex: index,
            categories: categories,
            isEvaluationMode: isEvaluationMode,
            isWatchMode: true,
            isSubgroup: true,
            localTemplateId: 'local-1',
            groupId: 'g1',
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    FieldsFillableTemplatePage currentPage(WidgetTester tester) =>
        tester.widget<FieldsFillableTemplatePage>(find.byType(FieldsFillableTemplatePage));

    void expectPassedThrough(
      FieldsFillableTemplatePage page, {
      required Map<String, dynamic> template,
      required int index,
      required bool isEvaluationMode,
    }) {
      expect(page.categoryIndex, index);
      expect(page.isEvaluationMode, isEvaluationMode);
      expect(page.template, same(template));
      expect(page.publishedProtocol, same(publishedProtocol));
      expect(page.isWatchMode, isTrue);
      expect(page.groupId, 'g1');
      if (!isEvaluationMode) {
        expect(page.isSubgroup, isTrue);
        expect(page.localTemplateId, 'local-1');
      }
    }

    testWidgets('Felder aus übergebenem Template v1, Bedingung blendet "Befund" aus', (tester) async {
      await pumpPage(tester, template: _template(1), index: 0);
      expect(find.text('Kontrolle v1'), findsOneWidget);
      expect(find.text('Befund'), findsNothing);
    });

    testWidgets('Felder aus übergebenem Template v2, ohne Bedingung ist "Befund" sichtbar', (tester) async {
      await pumpPage(tester, template: _template(2), index: 0);
      expect(find.text('Kontrolle v2'), findsOneWidget);
      expect(find.text('Befund'), findsOneWidget);
    });

    testWidgets('Weiter beim Ausfüllen gibt alle Werte weiter', (tester) async {
      final template = _template(1);
      await pumpPage(tester, template: template, index: 0);
      await tester.tap(find.text(de.nextCategory));
      await tester.pumpAndSettle();

      expectPassedThrough(currentPage(tester), template: template, index: 1, isEvaluationMode: false);
    });

    testWidgets('Zurück beim Ausfüllen gibt alle Werte weiter', (tester) async {
      final template = _template(1);
      await pumpPage(tester, template: template, index: 1);
      await tester.tap(find.text(de.previousCategory));
      await tester.pumpAndSettle();

      expectPassedThrough(currentPage(tester), template: template, index: 0, isEvaluationMode: false);
    });

    testWidgets('Weiter und Zurück in der Auswertung geben alle Werte weiter', (tester) async {
      final template = _template(1);
      await pumpPage(tester, template: template, index: 1, isEvaluationMode: true);
      await tester.tap(find.text(de.nextCategory));
      await tester.pumpAndSettle();
      expectPassedThrough(currentPage(tester), template: template, index: 2, isEvaluationMode: true);

      await tester.tap(find.text(de.previousCategory));
      await tester.pumpAndSettle();
      expectPassedThrough(currentPage(tester), template: template, index: 1, isEvaluationMode: true);
    });

    testWidgets('Untergruppen-Protokoll bleibt nach Weiter nur lesbar', (tester) async {
      await pumpPage(tester, template: _template(1), index: 1);
      await tester.tap(find.text(de.nextCategory));
      await tester.pumpAndSettle();

      expect(find.text(de.backToOverview), findsOneWidget);
      expect(find.text(de.saveProtocol), findsNothing);
    });

    group('ausgeblendete Kategorie', () {
      final template = {
        'id': 't1',
        'version': 1,
        'templateModel': {
          'ConditionFormat': 2,
          'Schema': [
            {
              'Name': 'A',
              'Elements': [
                {'ID': 'kontrolle', 'Name': 'Kontrolle', 'Type': 'Checkbox', 'Mandatory': false},
              ],
            },
            {
              'Name': 'B',
              'Visibility': _hideIfKontrolle,
              'Elements': [
                {'ID': 'b1', 'Name': 'Feld B', 'Type': 'Checkbox', 'Mandatory': true},
              ],
            },
            {
              'Name': 'C',
              'Elements': [
                {'ID': 'c1', 'Name': 'Feld C', 'Type': 'Checkbox', 'Mandatory': false},
              ],
            },
          ],
        },
      };
      final protocolSchema = [
        {
          'Name': 'A',
          'Elements': [
            {'ID': 'kontrolle', 'Value': ['true']},
          ],
        },
        {
          'Name': 'B',
          'Elements': [
            {'ID': 'b1', 'Value': []},
          ],
        },
        {
          'Name': 'C',
          'Elements': [
            {'ID': 'c1', 'Value': []},
          ],
        },
      ];

      testWidgets('Weiter überspringt sie', (tester) async {
        await pumpPage(tester, template: template, index: 0, protocolSchema: protocolSchema);
        await tester.tap(find.text(de.nextCategory));
        await tester.pumpAndSettle();
        expect(currentPage(tester).categoryIndex, 2);
      });

      testWidgets('Zurück überspringt sie', (tester) async {
        await pumpPage(tester, template: template, index: 2, protocolSchema: protocolSchema);
        await tester.tap(find.text(de.previousCategory));
        await tester.pumpAndSettle();
        expect(currentPage(tester).categoryIndex, 0);
      });
    });
  });
}
