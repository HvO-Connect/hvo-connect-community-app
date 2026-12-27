import 'package:app/components/share/protocol_share_dialog.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/sharing/protocol_share_models.dart';
import 'package:app/src/sharing/protocol_share_service.dart';
import 'package:app/src/sharing/share_code_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Service that keeps the shares in memory.
class _FakeShareService extends ProtocolShareService {
  _FakeShareService({required super.store, required DateTime Function() clock, this.failCreateWith})
      : _clock = clock,
        super(now: clock);

  final DateTime Function() _clock;
  final ShareFailure? failCreateWith;
  final List<ProtocolShareSummary> shares = [];
  int created = 0;
  final List<String> revoked = [];

  @override
  Future<ShareConfig> getConfig({bool forceRefresh = false}) async =>
      const ShareConfig(enabled: true, validityMinutes: 120, maxDownloads: 2);

  @override
  Future<CreatedProtocolShare> create(String protocolId) async {
    if (failCreateWith != null) throw ShareException(failCreateWith!);
    created++;
    final now = _clock().toUtc();
    final share = CreatedProtocolShare(
      id: 'share-$created',
      kennung: '3D9-7K2Q9$created',
      code: 'K7M2QP9XR$created',
      link: 'https://share.example.org/s/3D9-7K2Q9$created',
      expiresAt: now.add(const Duration(hours: 2)),
      maxDownloads: 2,
    );
    shares.add(ProtocolShareSummary(
      id: share.id,
      kennung: share.kennung,
      createdAt: now,
      expiresAt: share.expiresAt,
      maxDownloads: 2,
      downloadCount: 0,
    ));
    await store.save(StoredShareCode.fromCreated(share));
    return share;
  }

  @override
  Future<List<ProtocolShareSummary>> listActive(String protocolId) async => List.of(shares);

  @override
  Future<void> revoke(String protocolId, String shareId) async {
    revoked.add(shareId);
    shares.removeWhere((s) => s.id == shareId);
    await store.remove(shareId);
  }
}

Widget _host(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

Future<void> _open(WidgetTester tester, _FakeShareService service, DateTime Function() clock) async {
  await tester.pumpWidget(_host(Builder(
    builder: (context) => TextButton(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => ProtocolShareDialog(protocolId: 'p1', service: service, now: clock),
      ),
      child: const Text('open'),
    ),
  )));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  final start = DateTime.utc(2026, 9, 25, 12);
  late DateTime now;
  late InMemoryShareCodeStore store;
  late _FakeShareService service;

  setUp(() {
    now = start;
    store = InMemoryShareCodeStore();
    service = _FakeShareService(store: store, clock: () => now);
  });

  testWidgets('with no share yet it explains the limits and offers to create one', (tester) async {
    await _open(tester, service, () => now);

    expect(find.textContaining('120 minutes'), findsOneWidget);
    expect(find.textContaining('at most 2 times'), findsOneWidget);
    expect(find.byKey(const Key('share-create')), findsOneWidget);
    expect(find.byKey(const Key('share-code')), findsNothing);
  });

  testWidgets('creating a share shows identifier, grouped code, address, countdown and retrievals', (tester) async {
    await _open(tester, service, () => now);

    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    expect(find.text('3D9-7K2Q91'), findsOneWidget);
    expect(find.byKey(const Key('share-code')), findsOneWidget);
    expect(find.text('K7M2Q-P9XR1'), findsOneWidget, reason: 'code is shown grouped, ready to read aloud');
    expect(find.text('https://share.example.org/s/3D9-7K2Q91'), findsOneWidget);
    expect(find.text('Expires in 2:00:00'), findsOneWidget);
    expect(find.text('2 retrievals left'), findsOneWidget);
    expect(find.textContaining('separately from the address'), findsOneWidget);
  });

  testWidgets('the QR code of the address is hidden until requested and can be hidden again', (tester) async {
    await _open(tester, service, () => now);
    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('toggle-qr-share-1')));
    await tester.tap(find.byKey(const Key('toggle-qr-share-1')));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.textContaining('contains only the address'), findsOneWidget);
    expect(find.text('Hide QR code'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('toggle-qr-share-1')));
    await tester.tap(find.byKey(const Key('toggle-qr-share-1')));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsNothing);
  });

  testWidgets('the countdown follows the clock', (tester) async {
    await _open(tester, service, () => now);
    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    now = start.add(const Duration(minutes: 30, seconds: 15));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Expires in 1:29:45'), findsOneWidget);
  });

  testWidgets('a share disappears from the display when it expires', (tester) async {
    await _open(tester, service, () => now);
    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    now = start.add(const Duration(hours: 2, seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(const Key('share-code')), findsNothing);
  });

  testWidgets('a share created on another device shows no code, only that it exists', (tester) async {
    service.shares.add(ProtocolShareSummary(
      id: 'elsewhere',
      kennung: '3D9-ZZZZZZ',
      createdAt: start,
      expiresAt: start.add(const Duration(hours: 1)),
      maxDownloads: 2,
      downloadCount: 1,
    ));

    await _open(tester, service, () => now);

    expect(find.text('3D9-ZZZZZZ'), findsOneWidget);
    expect(find.byKey(const Key('code-unavailable')), findsOneWidget);
    expect(find.byKey(const Key('share-code')), findsNothing);
    expect(find.text('1 retrieval left'), findsOneWidget);
  });

  testWidgets('revoking removes the share and its stored code', (tester) async {
    await _open(tester, service, () => now);
    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('revoke-share-1')));
    await tester.tap(find.byKey(const Key('revoke-share-1')));
    await tester.pumpAndSettle();

    expect(service.revoked, ['share-1']);
    expect(find.byKey(const Key('share-code')), findsNothing);
    expect(await store.get('share-1'), isNull);
  });

  testWidgets('a refusal from the server is explained instead of failing silently', (tester) async {
    service = _FakeShareService(store: store, clock: () => now, failCreateWith: ShareFailure.notAllowed);
    await _open(tester, service, () => now);

    await tester.tap(find.byKey(const Key('share-create')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('share-error')), findsOneWidget);
    expect(find.textContaining('not allowed'), findsOneWidget);
  });

  testWidgets('every failure has a message', (tester) async {
    await tester.pumpWidget(_host(Builder(builder: (context) {
      final l = AppLocalizations.of(context)!;
      return Column(children: [
        for (final f in ShareFailure.values) Text(shareFailureText(l, f)),
      ]);
    })));

    for (final f in ShareFailure.values) {
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      expect(shareFailureText(l, f), isNotEmpty, reason: '$f');
    }
  });
}
