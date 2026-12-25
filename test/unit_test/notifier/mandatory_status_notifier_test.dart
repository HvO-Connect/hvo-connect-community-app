import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/notifier/category_change_notifier.dart';

Field _field(String id, List<String> value) {
  return Field(
    id: id,
    value: value,
    deactivateMandatory: false,
    isMandatory: true,
    type: 'Text',
    options: const [],
  );
}

Category _category(List<Field> elements) {
  return Category(name: 'c', comment: '', elements: elements);
}

void main() {
  late MandatoryStatusNotifier notifier;
  late int notifications;

  setUp(() {
    notifier = MandatoryStatusNotifier();
    notifications = 0;
    notifier.addListener(() => notifications++);
  });

  test('first update notifies', () {
    notifier.updateOneStatuses(_category([_field('a', [])]));
    expect(notifications, 1);
  });

  test('typing without status change does not notify again', () {
    final field = _field('a', []);
    final category = _category([field]);
    notifier.updateOneStatuses(category);

    field.value = ['M'];
    notifier.updateOneStatuses(category);
    expect(notifications, 2);
    expect(category.notFilledButMandatory, 0);

    for (final text in ['Mü', 'Mül', 'Müll', 'Mülle', 'Müller']) {
      field.value = [text];
      notifier.updateOneStatuses(category);
    }
    expect(notifications, 2);
  });

  test('notifies when different fields are missing with the same count', () {
    final a = _field('a', []);
    final b = _field('b', ['x']);
    final category = _category([a, b]);
    notifier.updateOneStatuses(category);

    a.value = ['x'];
    b.value = [];
    notifier.updateOneStatuses(category);
    expect(category.notFilledButMandatory, 1);
    expect(notifications, 2);
  });

  test('direct updateMandatoryStatus does not swallow the notification', () {
    final field = _field('a', []);
    final category = _category([field]);
    notifier.updateOneStatuses(category);

    field.value = ['x'];
    category.updateMandatoryStatus();
    notifier.updateOneStatuses(category);
    expect(notifications, 2);
  });

  test('updateAllStatuses notifies once and only on change', () {
    final a = _field('a', []);
    final categories = [_category([a]), _category([_field('b', ['x'])])];
    notifier.updateAllStatuses(categories);
    expect(notifications, 1);

    notifier.updateAllStatuses(categories);
    expect(notifications, 1);

    a.value = ['x'];
    notifier.updateAllStatuses(categories);
    expect(notifications, 2);
  });
}
