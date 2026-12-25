import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Field extends FillableFieldWidget {
  final FieldHeaderAction? action;
  final Widget? textAction;

  _Field({required super.ableToDeactivateMandatory, this.action, this.textAction})
      : super(
          id: 'f1',
          name: 'Feld',
          mandatory: true,
          category: Category(name: 'c', comment: '', elements: [
            Field(id: 'f1', value: [], deactivateMandatory: false, isMandatory: true, type: 'Text', options: []),
          ]),
        );

  @override
  Map<String, dynamic> toJson() => {};

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) =>
      buildBaseFieldWidget(context, const Text('Inhalt'), action: action, textAction: textAction);
}

Future<void> _pump(WidgetTester tester, _Field field) {
  return tester.pumpWidget(MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ChangeNotifierProvider(
        create: (_) => MandatoryStatusNotifier(),
        child: Builder(builder: field.buildFieldWidget),
      ),
    ),
  ));
}

void main() {
  final button = find.widgetWithText(OutlinedButton, 'Scannen');

  testWidgets('action sits right in the row of the mandatory switch', (tester) async {
    var pressed = 0;
    await _pump(
      tester,
      _Field(
        ableToDeactivateMandatory: true,
        action: FieldHeaderAction(label: 'Scannen', icon: Icons.camera_alt, onPressed: () => pressed++),
      ),
    );

    final switchFinder = find.byType(Switch);
    expect(tester.getCenter(button).dy, moreOrLessEquals(tester.getCenter(switchFinder).dy, epsilon: 1));
    expect(tester.getTopRight(button).dx, greaterThan(tester.getTopRight(switchFinder).dx));

    await tester.tap(button);
    expect(pressed, 1);
  });

  testWidgets('without switch the action still has its row, without both there is none', (tester) async {
    await _pump(
      tester,
      _Field(
        ableToDeactivateMandatory: false,
        action: FieldHeaderAction(label: 'Scannen', icon: Icons.camera_alt, onPressed: () {}),
      ),
    );
    expect(button, findsOneWidget);
    expect(tester.getTopLeft(button).dy, lessThan(tester.getTopLeft(find.text('Inhalt')).dy));

    await _pump(tester, _Field(ableToDeactivateMandatory: false));
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(Row), findsOneWidget, reason: 'only the title row');
  });

  testWidgets('busy: spinner instead of the icon, button disabled', (tester) async {
    await _pump(
      tester,
      _Field(
        ableToDeactivateMandatory: false,
        action: FieldHeaderAction(label: 'Scannen', icon: Icons.camera_alt, onPressed: () {}, busy: true),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt), findsNothing);
    expect(tester.widget<ButtonStyleButton>(find.byWidgetPredicate((w) => w is ButtonStyleButton)).enabled, false);
  });

  group('text action (e.g. "Adresse übernehmen")', () {
    final text = find.widgetWithText(TextButton, 'Adresse übernehmen');
    Widget textAction() => TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.menu_book_outlined),
          label: const Text('Adresse übernehmen'),
        );
    FieldHeaderAction scan() => FieldHeaderAction(label: 'Scannen', icon: Icons.camera_alt, onPressed: () {});

    void width(WidgetTester tester, double w) {
      tester.view.physicalSize = Size(w, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('with mandatory switch: switch and action stay in their row, text action below on the left', (tester) async {
      width(tester, 1000);
      await _pump(tester, _Field(ableToDeactivateMandatory: true, action: scan(), textAction: textAction()));

      final switchFinder = find.byType(Switch);
      expect(tester.getCenter(button).dy, moreOrLessEquals(tester.getCenter(switchFinder).dy, epsilon: 1));
      expect(tester.getTopLeft(text).dy, greaterThanOrEqualTo(tester.getBottomLeft(switchFinder).dy));
      expect(tester.getTopLeft(text).dx, lessThan(tester.getTopRight(switchFinder).dx));
      expect(tester.getBottomLeft(text).dy, lessThanOrEqualTo(tester.getTopLeft(find.text('Inhalt')).dy));
    });

    testWidgets('without switch and enough room: text action left, action right in one row', (tester) async {
      width(tester, 1000);
      await _pump(tester, _Field(ableToDeactivateMandatory: false, action: scan(), textAction: textAction()));

      expect(tester.getCenter(text).dy, moreOrLessEquals(tester.getCenter(button).dy, epsilon: 1));
      expect(tester.getTopRight(text).dx, lessThan(tester.getTopLeft(button).dx));
      expect(tester.getTopRight(button).dx, greaterThan(900));
      expect(tester.getBottomLeft(text).dy, lessThanOrEqualTo(tester.getTopLeft(find.text('Inhalt')).dy));
    });

    testWidgets('without switch and too narrow: action stays top right, text action moves below on the left', (tester) async {
      width(tester, 300);
      await _pump(tester, _Field(ableToDeactivateMandatory: false, action: scan(), textAction: textAction()));

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(text).dy, greaterThanOrEqualTo(tester.getBottomLeft(button).dy));
      expect(tester.getTopLeft(text).dx, lessThan(tester.getTopLeft(button).dx));
      expect(tester.getTopRight(button).dx, greaterThan(250));
      expect(tester.getBottomLeft(text).dy, lessThanOrEqualTo(tester.getTopLeft(find.text('Inhalt')).dy));
    });

    testWidgets('only a text action: top left above the content', (tester) async {
      width(tester, 1000);
      await _pump(tester, _Field(ableToDeactivateMandatory: false, textAction: textAction()));

      expect(tester.getTopLeft(text).dx, lessThan(100));
      expect(tester.getBottomLeft(text).dy, lessThanOrEqualTo(tester.getTopLeft(find.text('Inhalt')).dy));
    });
  });
}
