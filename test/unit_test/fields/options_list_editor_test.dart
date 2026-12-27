import 'package:app/components/field_handler/fields/multiple_select.dart';
import 'package:app/components/field_handler/fields/mutiple_checkbox.dart';
import 'package:app/components/field_handler/fields/single_select.dart';
import 'package:app/components/field_handler/widgets/options_list_editor.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/l10n/gen/app_localizations_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

// Fields that use the shared option list.
final _fields = <String, (TemplateField Function(List<String>), List<String> Function(TemplateField))>{
  'Singleselect': (
    (options) => SingleSelectFieldTemplate(name: 'F', id: 'f1', options: options),
    (field) => (field as SingleSelectFieldTemplate).options,
  ),
  'Multiselect': (
    (options) => MultipleSelectFieldTemplate(name: 'F', id: 'f1', options: options),
    (field) => (field as MultipleSelectFieldTemplate).options,
  ),
  'MultipleCheckbox': (
    (options) => MultipleCheckboxFieldTemplate(name: 'F', id: 'f1', options: options),
    (field) => (field as MultipleCheckboxFieldTemplate).options,
  ),
};

void main() {
  final l10n = AppLocalizationsDe();

  for (final MapEntry(key: type, value: (create, optionsOf)) in _fields.entries) {
    group('$type: shared option list', () {
      testWidgets('editing, adding and deleting work as before, no markers', (tester) async {
        tester.view.physicalSize = const Size(1200, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final field = create(['A', 'B']);
        await tester.pumpWidget(_app(Builder(builder: field.buildExtraFields)));
        expect(find.byType(OptionsListEditor), findsOneWidget);
        expect(find.widgetWithText(TextField, 'A'), findsOneWidget);

        await tester.enterText(find.widgetWithText(TextField, 'B'), 'C');
        await tester.tap(find.text(l10n.protocolTemplateFieldsAddOptions));
        await tester.pump();
        expect(optionsOf(field), ['A', 'C', '']);
        expect(find.text('${l10n.protocolTemplateFieldsOption} 3'), findsOneWidget);
        expect(find.text(l10n.protocolTemplateFieldsOptionEmptyError), findsNothing);
        expect(field.toJson()['Options'], ['A', 'C']);

        await tester.tap(find.byIcon(Icons.delete).first);
        await tester.pump();
        expect(optionsOf(field), ['C', '']);
        expect(find.widgetWithText(TextField, 'A'), findsNothing);
        expect(find.widgetWithText(TextField, 'C'), findsOneWidget);
      });

      testWidgets('rebuilding the field dialog keeps the entered options', (tester) async {
        final field = create(['A']);
        late StateSetter rebuild;
        await tester.pumpWidget(_app(StatefulBuilder(builder: (context, setState) {
          rebuild = setState;
          return field.buildExtraFields(context);
        })));

        await tester.enterText(find.widgetWithText(TextField, 'A'), 'Neu');
        rebuild(() {});
        await tester.pump();
        expect(find.widgetWithText(TextField, 'Neu'), findsOneWidget);
        expect(optionsOf(field), ['Neu']);
      });
    });
  }
}
