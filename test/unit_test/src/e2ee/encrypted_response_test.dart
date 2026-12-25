// Checks that data is only accepted from encrypted responses.
import 'dart:convert';

import 'package:app/components/http_request.dart';
import 'package:app/src/auth/authenticator.dart';
import 'package:app/src/e2ee/e2ee_manager.dart';
import 'package:app/src/e2ee/e2ee_startup_coordinator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:openid_client/openid_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _backend = 'https://api.example.org';
const _data = '{"name":"Group A"}';

typedef _Reply = Future<http.Response> Function(_FakeServer server);

// Small backend with real keys that can answer in different ways.
class _FakeServer {
  static const userId = 'server-user';
  static const deviceId = 7;

  final _identity = generateIdentityKeyPair();
  final _signedPreKey = Curve.generateKeyPair();
  late final _store = InMemorySignalProtocolStore(_identity, 1234);

  late Map<String, dynamic> _device;
  int registrations = 0;
  final List<String> requests = [];
  final List<_Reply> replies = [];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/meta/ready')) return http.Response('', 200);
    if (path.endsWith('/device/register')) {
      registrations++;
      _device = jsonDecode(request.body) as Map<String, dynamic>;
      await _store.deleteAllSessions('client');
      return http.Response(
          jsonEncode({'id': 'entity', 'serverUserId': userId, 'serverDeviceId': deviceId}), 200);
    }
    if (path.contains('/device/prekeys/')) {
      final publicKey = _signedPreKey.publicKey.serialize();
      return http.Response(
          jsonEncode({
            'registrationId': 1234,
            'identityPublicKey': base64Encode(_identity.getPublicKey().serialize()),
            'signedPreKeyId': 1,
            'signedPreKeyPublic': base64Encode(publicKey),
            'signedPreKeySignature':
                base64Encode(Curve.calculateSignature(_identity.getPrivateKey(), publicKey)),
          }),
          200);
    }
    requests.add('${request.method} $path');
    return replies.removeAt(0)(this);
  }

  Future<http.Response> encrypted(String body, {int status = 200}) async {
    final address = SignalProtocolAddress('client', _device['deviceId'] as int);
    if (!await _store.containsSession(address)) {
      final signed = _device['signedPreKey'] as Map<String, dynamic>;
      await SessionBuilder.fromSignalStore(_TrustingStore(_store), address)
          .processPreKeyBundle(PreKeyBundle(
        _device['registrationId'] as int,
        address.getDeviceId(),
        _device['preKeyId'] as int,
        Curve.decodePoint(base64Decode(_device['preKeyPublic'] as String), 0),
        signed['keyId'] as int,
        Curve.decodePoint(base64Decode(signed['publicKey'] as String), 0),
        base64Decode(signed['signature'] as String),
        IdentityKey.fromBytes(base64Decode(_device['identityPublicKey'] as String), 0),
      ));
    }
    final message = await SessionCipher.fromStore(_TrustingStore(_store), address)
        .encrypt(Uint8List.fromList(utf8.encode(body)));
    return wrapped(base64Encode(message.serialize()), message.getType(), status: status);
  }

  http.Response wrapped(String payload, int messageType, {int status = 200}) => http.Response(
      jsonEncode({
        'success': true,
        'payload': payload,
        'error': null,
        'messageType': messageType,
        'serverDeviceId': deviceId,
      }),
      status,
      headers: {'content-type': 'application/x-e2ee+json'});

  http.Response keysMissing() => http.Response('{"error":"Encryption keys missing"}', 400,
      headers: {'x-e2ee-reset': 'true'});

  http.Response base64Only(String body, {int status = 200}) =>
      wrapped(base64Encode(utf8.encode(body)), 0, status: status);
}

// The test server accepts the new keys of a device that registered again.
class _TrustingStore extends SignalProtocolStore {
  _TrustingStore(this._inner);
  final InMemorySignalProtocolStore _inner;

  @override
  Future<bool> isTrustedIdentity(SignalProtocolAddress a, IdentityKey? k, Direction d) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<IdentityKeyPair> getIdentityKeyPair() => _inner.getIdentityKeyPair();
  @override
  Future<int> getLocalRegistrationId() => _inner.getLocalRegistrationId();
  @override
  Future<bool> saveIdentity(SignalProtocolAddress a, IdentityKey? k) => _inner.saveIdentity(a, k);
  @override
  Future<IdentityKey?> getIdentity(SignalProtocolAddress a) => _inner.getIdentity(a);
  @override
  Future<SessionRecord> loadSession(SignalProtocolAddress a) => _inner.loadSession(a);
  @override
  Future<void> storeSession(SignalProtocolAddress a, SessionRecord r) => _inner.storeSession(a, r);
  @override
  Future<bool> containsSession(SignalProtocolAddress a) => _inner.containsSession(a);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeServer server;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => call.method == 'check' ? ['wifi'] : null,
    );
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'apiUrl': _backend,
      'authProviderId': 'keycloak',
      'email': 'user@example.org',
    });
    final issuer = Issuer(OpenIdProviderMetadata.fromJson({'issuer': 'https://auth.example.org'}));
    AuthenticatorOpenID().c = Client(issuer, 'web-client').createCredential(
      accessToken: 'token',
      tokenType: 'Bearer',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );
    E2EEStartupCoordinator.instance.reset(reason: 'test');
    await E2EEManager().resetLocalState();
    server = _FakeServer();
  });

  Future<http.Response> send(HttpMethod method, String endpoint) => http.runWithClient(
        () => HttpRequest(timeout: const Duration(seconds: 20)).sendRequest(
          method: method,
          endpoint: endpoint,
          data: method == HttpMethod.GET ? null : {'name': 'Group A'},
        ),
        () => MockClient(server.handle),
      );

  test('returns the data of an encrypted response', () async {
    server.replies.add((s) => s.encrypted(_data));

    expect((await send(HttpMethod.GET, '/group')).body, _data);
    expect(server.registrations, 1);
  });

  test('rejects a Base64 response and does not repeat the request', () async {
    server.replies.add((s) async => s.base64Only(_data));

    await expectLater(send(HttpMethod.GET, '/group'), throwsException);
    expect(server.registrations, 1);
    expect(server.requests, hasLength(1));
  });

  for (final method in [HttpMethod.GET, HttpMethod.DELETE]) {
    test('renews the keys when the server asks for it: ${method.name}', () async {
      server.replies
        ..add((s) async => s.keysMissing())
        ..add((s) async => s.keysMissing())
        ..add((s) => s.encrypted(_data));

      expect((await send(method, '/group')).body, _data);
      expect(server.registrations, 2);
      expect(server.requests, hasLength(3));
    });
  }

  test('never repeats a write and drops the Base64 content', () async {
    server.replies.add((s) async => s.base64Only(_data, status: 201));

    final response = await send(HttpMethod.POST, '/protocol');

    expect(server.requests, ['POST /v1/protocol']);
    expect(response.statusCode, 201);
    expect(response.body, isEmpty);
    expect(server.registrations, 1);
  });

  test('rejects an export that is not encrypted', () async {
    server.replies.add((s) async => s.base64Only('a;b'));

    await expectLater(send(HttpMethod.POST, '/statistic/csv/basic'), throwsException);
  });

  for (final body in [_data, '[{"name":"Group A"}]', 'plain text']) {
    test('rejects plain content on an encrypted endpoint: $body', () async {
      server.replies.add((s) async => http.Response(body, 200));

      await expectLater(send(HttpMethod.GET, '/group'), throwsException);
      expect(server.registrations, 1);
      expect(server.requests, hasLength(1));
    });
  }

  test('rejects a response that cannot be decrypted', () async {
    server.replies.add((s) async => s.wrapped(base64Encode([1, 2, 3]), CiphertextMessage.whisperType));

    await expectLater(send(HttpMethod.GET, '/group'), throwsException);
  });

  test('accepts an empty response', () async {
    server.replies.add((s) async => http.Response('', 204));

    expect((await send(HttpMethod.DELETE, '/protocol/1')).statusCode, 204);
  });

  test('keeps the status of a plain error response', () async {
    server.replies.add((s) async => http.Response('{"error":"no"}', 403));

    await expectLater(
      send(HttpMethod.GET, '/group'),
      throwsA(isA<BackendStatusException>().having((e) => e.statusCode, 'statusCode', 403)),
    );
  });

  test('allows plain content on endpoints without encryption', () async {
    server.replies.add((s) async => http.Response(_data, 200));

    expect((await send(HttpMethod.GET, '/regex')).body, _data);
  });

  test('does not decode Base64 content on endpoints without encryption', () async {
    server.replies.add((s) async => s.base64Only(_data));

    await expectLater(send(HttpMethod.GET, '/regex'), throwsException);
  });
}
