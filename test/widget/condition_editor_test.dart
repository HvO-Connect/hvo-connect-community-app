import 'package:app/components/category_handler/condition_editor_model.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/widgets/condition_editor.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _cond(String fieldId, bool value) =>
    {'FieldId': fieldId, 'Operator': 'equals', 'Value': '$value'};

final _schema = [
  {
    'Name': 'Einsatz',
    'Elements': [
      {'ID': 'kontrolle', 'Name': 'Kontrolle', 'Type': 'Checkbox'},
      {'ID': 'frage', 'Name': 'Frage', 'Type': 'YesNo'},
      {'ID': 'text', 'Name': 'Notiz', 'Type': 'Text'},
    ],
  },
  {
    'Name': 'Transport',
    'Elements': [
      {'ID': 'ziel', 'Name': 'Ziel', 'Type': 'Text'},
    ],
  },
];

TemplateConditionIndex _index() => TemplateConditionIndex(_schema.map(EditorCategory.fromJson).toList());

final _de = lookupAppLocalizations(const Locale('de'));

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ));
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, Finder dropdown, String item) async {
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  group('VisibilityRuleEditor', () {
    testWidgets('Einblenden wenn Auslöser gewählt: liefert die Regel', (tester) async {
      VisibilityRule? result;
      final index = _index();
      await _pump(
        tester,
        VisibilityRuleEditor(
          initial: null,
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: true),
          index: index,
          onChanged: (rule) => result = rule,
        ),
      );

      expect(find.text(_de.conditionsAlwaysVisible), findsOneWidget);
      await _select(tester, find.text(_de.conditionsAlwaysVisible), _de.conditionsShowIf);
      expect(result, isNull, reason: 'noch kein Auslöser gewählt');

      await _select(tester, find.text(_de.conditionsTrigger), 'Frage');
      expect(result!.showIf, isTrue);
      expect(result!.group.conditions.single.fieldId, 'frage');
      expect(result!.group.conditions.single.value, isTrue);

      await _select(tester, find.text(_de.conditionsYes), _de.conditionsNo);
      expect(result!.group.conditions.single.value, isFalse);

      await _select(tester, find.text(_de.conditionsShowIf), _de.conditionsAlwaysVisible);
      expect(result, isNull);
    });

    testWidgets('Auswahl gruppiert nach Kategorie, nur Ja/Nein und Checkbox', (tester) async {
      final index = _index();
      await _pump(
        tester,
        VisibilityRuleEditor(
          initial: const VisibilityRule(
            showIf: false,
            group: ConditionGroup(matchAll: false, conditions: [FieldCondition(fieldId: 'kontrolle', value: true)]),
          ),
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: true),
          index: index,
          onChanged: (_) {},
        ),
      );

      await tester.tap(find.text('Kontrolle'));
      await tester.pumpAndSettle();
      expect(find.text('Einsatz'), findsOneWidget, reason: 'Kategorie als Überschrift');
      expect(find.text('Frage'), findsOneWidget);
      expect(find.text('Notiz'), findsNothing, reason: 'Text ist kein Auslöser');
    });

    testWidgets('alle/eine davon erscheint ab zwei Bedingungen', (tester) async {
      ConditionGroup? group;
      final index = _index();
      await _pump(
        tester,
        ConditionGroupEditor(
          initial: ConditionGroup(matchAll: false, conditions: [FieldCondition.tryFromJson(_cond('kontrolle', true))!]),
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: true),
          index: index,
          onChanged: (g) => group = g,
        ),
      );
      expect(find.text(_de.conditionsMatchAny), findsNothing);

      await tester.tap(find.text(_de.conditionsAdd));
      await tester.pumpAndSettle();
      await _select(tester, find.text(_de.conditionsTrigger).last, 'Frage');
      expect(group!.conditions.map((c) => c.fieldId), ['kontrolle', 'frage']);

      await _select(tester, find.text(_de.conditionsMatchAny), _de.conditionsMatchAll);
      expect(group!.matchAll, isTrue);

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();
      expect(group!.conditions.map((c) => c.fieldId), ['frage']);
    });

    testWidgets('nicht mehr angebotener Auslöser bleibt sichtbar', (tester) async {
      final index = _index();
      await _pump(
        tester,
        ConditionGroupEditor(
          initial: ConditionGroup(matchAll: false, conditions: [FieldCondition.tryFromJson(_cond('gelöscht', true))!]),
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: true),
          index: index,
          onChanged: (_) {},
        ),
      );
      expect(find.text(_de.conditionsDeletedField), findsOneWidget);
    });

    testWidgets('ohne mögliche Auslöser: Hinweis statt Auswahl', (tester) async {
      final index = TemplateConditionIndex([
        EditorCategory.fromJson(_schema[1]),
      ]);
      await _pump(
        tester,
        ConditionGroupEditor(
          initial: null,
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: true),
          index: index,
          onChanged: (_) {},
        ),
      );
      expect(find.text(_de.conditionsNoTriggers), findsOneWidget);
    });
  });

  group('MandatoryOffIfEditor', () {
    testWidgets('Schalter an/aus liefert Gruppe bzw. null', (tester) async {
      ConditionGroup? group = const ConditionGroup(matchAll: false, conditions: []);
      final index = _index();
      await _pump(
        tester,
        MandatoryOffIfEditor(
          initial: null,
          options: index.triggerOptions(const ConditionTarget.field('ziel'), forVisibility: false),
          index: index,
          onChanged: (g) => group = g,
        ),
      );

      await tester.tap(find.text(_de.conditionsMandatoryOff));
      await tester.pumpAndSettle();
      await _select(tester, find.text(_de.conditionsTrigger), 'Kontrolle');
      expect(group!.conditions.single.fieldId, 'kontrolle');

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(group, isNull);
    });
  });

  group('Texte', () {
    test('Bedingung, Sichtbarkeit und Pflicht als Text', () {
      final index = _index();
      final rule = VisibilityRule.tryFromJson({
        'Mode': 'hideIf',
        'Match': 'all',
        'Conditions': [_cond('kontrolle', true), _cond('frage', false)],
      })!;
      expect(visibilityText(_de, index, rule), 'Ausblenden (alle): Kontrolle ist an; Frage ist Nein');
      expect(
        mandatoryOffText(_de, index, ConditionGroup.tryFromJson({'Match': 'any', 'Conditions': [_cond('x', false)]})!),
        'Pflicht aufheben (eine davon): (gelöschtes Feld) ist aus',
      );
    });

    test('ConversionWarnings übersetzt, unbekannter Code roh', () {
      expect(conversionWarningText(_de, 'cycleRemoved'), _de.conditionWarningCycleRemoved);
      expect(conversionWarningText(_de, 'neu'), 'neu');
    });
  });

  group('ConversionWarnings', () {
    const kontrolle = ConversionWarning('kontrolle', 'cycleRemoved');
    const frage = ConversionWarning('frage', 'yesNoUnansweredChanged');
    const ziel = ConversionWarning('ziel', 'mixedShowHide');

    Future<List<Set<ConversionWarning>>> open(WidgetTester tester, List<ConversionWarning> warnings) async {
      final done = <Set<ConversionWarning>>[];
      await _pump(
        tester,
        ConversionWarningsButton(warnings: warnings, index: _index(), onDone: (d) async => done.add(d)),
      );
      if (warnings.isNotEmpty) {
        await tester.tap(find.byIcon(Icons.warning_amber_rounded));
        await tester.pumpAndSettle();
      }
      return done;
    }

    testWidgets('ohne Hinweise kein Icon', (tester) async {
      await open(tester, const []);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    });

    testWidgets('Icon zeigt Anzahl, Dialog listet in Template-Reihenfolge mit Feld und Kategorie', (tester) async {
      await _pump(
        tester,
        ConversionWarningsButton(warnings: const [ziel, kontrolle], index: _index(), onDone: (_) async {}),
      );
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.warning_amber_rounded));
      await tester.pumpAndSettle();
      expect(find.text(_de.conditionsWarningsTitle), findsOneWidget);
      final kontrolleTop = tester.getTopLeft(find.text('Kontrolle · Einsatz')).dy;
      final zielTop = tester.getTopLeft(find.text('Ziel · Transport')).dy;
      expect(kontrolleTop, lessThan(zielTop));
      expect(find.text(_de.conditionWarningMixedShowHide), findsOneWidget);
    });

    testWidgets('einzeln erledigen entfernt nur diesen Hinweis', (tester) async {
      final done = await open(tester, const [kontrolle, frage]);

      await tester.tap(find.byTooltip(_de.conditionsWarningDone).first);
      await tester.pumpAndSettle();
      expect(done, [
        {kontrolle},
      ]);
      expect(find.text('Kontrolle · Einsatz'), findsNothing);
      expect(find.text('Frage · Einsatz'), findsOneWidget);
    });

    testWidgets('alle erledigen schließt den Dialog', (tester) async {
      final done = await open(tester, const [kontrolle, frage]);

      await tester.tap(find.text(_de.conditionsWarningsAllDone));
      await tester.pumpAndSettle();
      expect(done, [
        {kontrolle, frage},
      ]);
      expect(find.text(_de.conditionsWarningsTitle), findsNothing);
    });
  });

  testWidgets('Übersicht listet Kategorie- und Feldbedingungen', (tester) async {
    final schema = [
      {
        'Name': 'Einsatz',
        'Elements': [
          {'ID': 'kontrolle', 'Name': 'Kontrolle', 'Type': 'Checkbox'},
          {
            'ID': 'befund',
            'Name': 'Befund',
            'Type': 'Text',
            'Visibility': {'Mode': 'showIf', 'Match': 'any', 'Conditions': [_cond('kontrolle', true)]},
          },
        ],
      },
      {
        'Name': 'Transport',
        'Visibility': {'Mode': 'hideIf', 'Match': 'any', 'Conditions': [_cond('kontrolle', false)]},
        'Elements': <Map<String, dynamic>>[],
      },
    ];
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => showConditionsOverview(context, schema),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Befund · Einsatz'), findsOneWidget);
    expect(find.text('Einblenden (eine davon): Kontrolle ist an'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Ausblenden (eine davon): Kontrolle ist aus'), findsOneWidget);
  });

  testWidgets('Pflicht umschalten meldet sich beim Feld-Dialog', (tester) async {
    final field = TextFieldTemplate(name: 'Notiz', id: 'text');
    var calls = 0;
    field.onMandatoryChanged = () => calls++;
    await _pump(tester, Builder(builder: (context) => field.buildFieldEditor(context)));

    await tester.tap(find.text(_de.mandatory));
    await tester.pumpAndSettle();
    expect(field.mandatory, isTrue);
    expect(calls, 1);
  });
}
