import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/category_handler/category.dart';

void main() {
  test('Signature-like JSON in Field.value counts as filled for mandatory check', () {
    final signaturePayload = '{"w":200,"h":100,"b":"' "A" '"}';

    final field = Field(
      id: 'sig1',
      value: [signaturePayload],
      deactivateMandatory: false,
      isMandatory: true, type: 'Signature', options: [],
    );

    final category = Category(
      name: 'c',
      comment: '',
      elements: [field],
    );

    expect(category.allMandatoryFilled, isTrue);
  });
}

