import 'package:app/components/insurance_card/card_text_recognizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('card_text_recognition');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];
  Object? response;

  setUp(() {
    calls.clear();
    response = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return response;
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null);
  });

  Future<List<dynamic>> process() => CardTextRecognizer().process(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        width: 2,
        height: 1,
        bytesPerRow: 8,
        rotation: 90,
        format: CardImageFormat.bgra8888,
      );

  test('sends the image with its metadata', () async {
    response = [];
    await process();
    expect(calls.single.method, 'process');
    expect(calls.single.arguments, {
      'bytes': Uint8List.fromList([1, 2, 3, 4]),
      'width': 2,
      'height': 1,
      'bytesPerRow': 8,
      'rotation': 90,
      'format': 'bgra8888',
      'average': false,
    });
  });

  test('sends the photo path with the card frame', () async {
    response = [
      {'text': 'MUSTERMANN', 'left': 1, 'top': 2, 'right': 3, 'bottom': 4},
    ];
    final lines = await CardTextRecognizer().processFile(
      path: '/cache/photo.jpg',
      area: const Size(400, 800),
      frame: const Rect.fromLTRB(20, 300, 380, 527),
    );
    expect(calls.single.method, 'processFile');
    expect(calls.single.arguments, {
      'path': '/cache/photo.jpg',
      'areaWidth': 400.0,
      'areaHeight': 800.0,
      'frameLeft': 20.0,
      'frameTop': 300.0,
      'frameRight': 380.0,
      'frameBottom': 527.0,
      'margin': 0.15,
    });
    expect(lines.single.text, 'MUSTERMANN');
  });

  test('lines with text and box; int and double coordinates', () async {
    response = [
      {'text': '3. Name', 'left': 10, 'top': 20, 'right': 110, 'bottom': 40},
      {'text': 'MUSTERMANN', 'left': 10.5, 'top': 45.25, 'right': 200.0, 'bottom': 65.0},
    ];
    final lines = await CardTextRecognizer().process(
      bytes: Uint8List(0),
      width: 1,
      height: 1,
      bytesPerRow: 1,
      rotation: 0,
      format: CardImageFormat.nv21,
    );
    expect(lines.map((l) => l.text), ['3. Name', 'MUSTERMANN']);
    expect(lines[0].box, const Rect.fromLTRB(10, 20, 110, 40));
    expect(lines[1].box, const Rect.fromLTRB(10.5, 45.25, 200, 65));
  });

  test('incomplete entries are skipped, no result means no lines', () async {
    response = [
      {'text': 'ohne Box'},
      {'text': 5, 'left': 0, 'top': 0, 'right': 1, 'bottom': 1},
      'kein Eintrag',
      {'text': 'ok', 'left': 0, 'top': 0, 'right': 1, 'bottom': 1},
    ];
    expect((await process()).map((l) => l.text), ['ok']);

    response = null;
    expect(await process(), isEmpty);
  });

  test('native errors reach the scanner', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (call) async => throw PlatformException(code: 'RECOGNITION_FAILED'),
    );
    expect(process(), throwsA(isA<PlatformException>()));
  });

  test('close is passed on', () async {
    await CardTextRecognizer().close();
    expect(calls.single.method, 'close');
  });
}
