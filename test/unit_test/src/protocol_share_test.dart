import 'package:app/src/sharing/protocol_share_models.dart';
import 'package:app/src/sharing/protocol_share_service.dart';
import 'package:app/src/sharing/share_code_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatShareCode', () {
    test('groups a 10 character code in fives', () {
      expect(formatShareCode('K7M2QP9XR4'), 'K7M2Q-P9XR4');
    });

    test('is idempotent and case-insensitive', () {
      expect(formatShareCode('k7m2q-p9xr4'), 'K7M2Q-P9XR4');
      expect(formatShareCode(formatShareCode('K7M2QP9XR4')), 'K7M2Q-P9XR4');
    });

    test('handles other lengths without dropping characters', () {
      expect(formatShareCode('ABCDEFGH'), 'ABCDE-FGH');
      expect(formatShareCode('ABCDEFGHJKLM'), 'ABCDE-FGHJK-LM');
    });
  });

  group('formatRemainingTime', () {
    test('shows hours only when there are some', () {
      expect(formatRemainingTime(const Duration(hours: 1, minutes: 42, seconds: 10)), '1:42:10');
      expect(formatRemainingTime(const Duration(minutes: 42, seconds: 5)), '42:05');
      expect(formatRemainingTime(const Duration(seconds: 9)), '00:09');
    });

    test('never goes negative', () {
      expect(formatRemainingTime(const Duration(seconds: -30)), '00:00');
    });
  });

  group('models', () {
    test('CreatedProtocolShare.fromJson reads the API response', () {
      final share = CreatedProtocolShare.fromJson({
        'id': '7c1b',
        'kennung': '3D9-7K2Q9X',
        'code': 'K7M2QP9XR4',
        'link': 'https://share.example.org/s/3D9-7K2Q9X',
        'expiresAt': '2026-09-25T14:00:00.0000000+00:00',
        'maxDownloads': 2,
      });

      expect(share.kennung, '3D9-7K2Q9X');
      expect(share.code, 'K7M2QP9XR4');
      expect(share.expiresAt, DateTime.utc(2026, 9, 25, 14));
      expect(share.maxDownloads, 2);
    });

    test('ProtocolShareSummary counts remaining retrievals and activity', () {
      final summary = ProtocolShareSummary.fromJson({
        'id': 'a',
        'kennung': '3D9-AAAAAA',
        'createdAt': '2026-09-25T12:00:00Z',
        'expiresAt': '2026-09-25T14:00:00Z',
        'maxDownloads': 2,
        'downloadCount': 1,
      });

      expect(summary.remainingDownloads, 1);
      expect(summary.isActive(DateTime.utc(2026, 9, 25, 13)), isTrue);
      expect(summary.isActive(DateTime.utc(2026, 9, 25, 14)), isFalse, reason: 'expired');

      final used = ProtocolShareSummary.fromJson({
        'id': 'b',
        'kennung': '3D9-BBBBBB',
        'createdAt': '2026-09-25T12:00:00Z',
        'expiresAt': '2026-09-25T14:00:00Z',
        'maxDownloads': 2,
        'downloadCount': 2,
      });
      expect(used.remainingDownloads, 0);
      expect(used.isActive(DateTime.utc(2026, 9, 25, 13)), isFalse, reason: 'used up');
    });

    test('StoredShareCode round-trips through JSON', () {
      final stored = StoredShareCode(
        shareId: 'x',
        kennung: '3D9-7K2Q9X',
        code: 'K7M2QP9XR4',
        link: 'https://share.example.org/s/3D9-7K2Q9X',
        expiresAt: DateTime.utc(2026, 9, 25, 14),
      );

      final back = StoredShareCode.fromJson(stored.toJson());

      expect(back.code, stored.code);
      expect(back.expiresAt, stored.expiresAt);
    });

    test('ShareConfig defaults to disabled', () {
      expect(ShareConfig.fromJson({}).enabled, isFalse);
      expect(ShareConfig.fromJson({'enabled': true, 'validityMinutes': 120, 'maxDownloads': 2}).validityMinutes, 120);
    });
  });

  group('classifyCreateFailure', () {
    test('maps the API answers to failures', () {
      expect(classifyCreateFailure(404, 'Sharing is not enabled on this instance.'), ShareFailure.disabled);
      expect(classifyCreateFailure(403, 'Sharing is not allowed for this template.'), ShareFailure.notAllowed);
      expect(classifyCreateFailure(403, ''), ShareFailure.forbidden);
      expect(classifyCreateFailure(409, 'Only approved protocols can be shared.'), ShareFailure.notApproved);
      expect(classifyCreateFailure(409, 'There are already too many active shares for this protocol.'),
          ShareFailure.tooManyActive);
      expect(classifyCreateFailure(409, 'The signed PDF for this protocol is not available.'),
          ShareFailure.pdfUnavailable);
      expect(classifyCreateFailure(500, 'boom'), ShareFailure.unknown);
    });
  });

  group('InMemoryShareCodeStore', () {
    StoredShareCode entry(String id, DateTime expires) => StoredShareCode(
        shareId: id, kennung: 'K', code: 'C', link: 'L', expiresAt: expires);

    test('purges only expired codes', () async {
      final store = InMemoryShareCodeStore();
      await store.save(entry('old', DateTime.utc(2026, 9, 25, 12)));
      await store.save(entry('live', DateTime.utc(2026, 9, 25, 14)));

      final removed = await store.purgeExpired(DateTime.utc(2026, 9, 25, 13));

      expect(removed, 1);
      expect(await store.get('old'), isNull);
      expect(await store.get('live'), isNotNull);
    });
  });

  group('ProtocolShareService.storedCode', () {
    test('returns a live code, and forgets an expired one', () async {
      final store = InMemoryShareCodeStore();
      var now = DateTime.utc(2026, 9, 25, 12);
      final service = ProtocolShareService(store: store, now: () => now);
      await store.save(StoredShareCode(
          shareId: 's', kennung: 'K', code: 'CODE', link: 'L', expiresAt: DateTime.utc(2026, 9, 25, 14)));

      expect((await service.storedCode('s'))?.code, 'CODE');

      now = DateTime.utc(2026, 9, 25, 14, 0, 1);
      expect(await service.storedCode('s'), isNull);
      expect(await store.get('s'), isNull, reason: 'expired codes must not linger on the device');
    });

    test('is null for a share created on another device', () async {
      final service = ProtocolShareService(store: InMemoryShareCodeStore());
      expect(await service.storedCode('unknown'), isNull);
    });
  });
}
