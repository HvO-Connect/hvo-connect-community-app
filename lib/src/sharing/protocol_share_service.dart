import 'dart:convert';

import 'package:app/components/http_request.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import 'protocol_share_models.dart';
import 'share_code_store.dart';

enum ShareFailure {
  disabled,
  notAllowed,
  notApproved,
  tooManyActive,
  pdfUnavailable,
  forbidden,
  network,
  unknown,
}

class ShareException implements Exception {
  final ShareFailure failure;
  final int? statusCode;

  const ShareException(this.failure, {this.statusCode});

  @override
  String toString() => 'ShareException($failure, status: $statusCode)';
}

// Finds the reason why a share could not be created.
ShareFailure classifyCreateFailure(int statusCode, String body) {
  final text = body.toLowerCase();
  switch (statusCode) {
    case 404:
      return ShareFailure.disabled;
    case 403:
      return text.contains('template') ? ShareFailure.notAllowed : ShareFailure.forbidden;
    case 409:
      if (text.contains('too many')) return ShareFailure.tooManyActive;
      if (text.contains('pdf')) return ShareFailure.pdfUnavailable;
      return ShareFailure.notApproved;
    default:
      return ShareFailure.unknown;
  }
}

class ProtocolShareService {
  ProtocolShareService({HttpRequest? http, ShareCodeStore? store, DateTime Function()? now})
      : _http = http ?? HttpRequest(),
        store = store ?? SecureShareCodeStore(),
        _now = now ?? DateTime.now;

  final HttpRequest _http;
  final ShareCodeStore store;
  final DateTime Function() _now;

  static ShareConfig? _cachedConfig;
  static DateTime? _cachedAt;
  static const _configTtl = Duration(minutes: 10);

  @visibleForTesting
  static void resetCache() {
    _cachedConfig = null;
    _cachedAt = null;
  }

  // Whether sharing is available. Never throws.
  Future<ShareConfig> getConfig({bool forceRefresh = false}) async {
    final cached = _cachedConfig;
    final at = _cachedAt;
    if (!forceRefresh && cached != null && at != null && _now().difference(at) < _configTtl) {
      return cached;
    }
    try {
      final response = await _http.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/protocol/sharing/config',
      );
      final config = ShareConfig.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      _cachedConfig = config;
      _cachedAt = _now();
      return config;
    } catch (_) {
      return ShareConfig.disabled;
    }
  }

  Future<CreatedProtocolShare> create(String protocolId) async {
    final http.Response response;
    try {
      response = await _http.sendRequest(
        method: HttpMethod.POST,
        endpoint: '/protocol/$protocolId/share',
        data: <String, dynamic>{},
        allowedStatusCodes: const {403, 404, 409},
      );
    } catch (_) {
      throw const ShareException(ShareFailure.network);
    }

    if (response.statusCode != 200) {
      throw ShareException(classifyCreateFailure(response.statusCode, response.body),
          statusCode: response.statusCode);
    }

    final share = CreatedProtocolShare.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    await store.save(StoredShareCode.fromCreated(share));
    return share;
  }

  Future<List<ProtocolShareSummary>> listActive(String protocolId) async {
    try {
      final response = await _http.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/protocol/$protocolId/shares',
      );
      final now = _now();
      return (jsonDecode(response.body) as List)
          .map((e) => ProtocolShareSummary.fromJson(e as Map<String, dynamic>))
          .where((s) => s.isActive(now))
          .toList();
    } catch (_) {
      throw const ShareException(ShareFailure.network);
    }
  }

  Future<void> revoke(String protocolId, String shareId) async {
    try {
      await _http.sendRequest(
        method: HttpMethod.DELETE,
        endpoint: '/protocol/$protocolId/share/$shareId',
      );
    } catch (_) {
      throw const ShareException(ShareFailure.network);
    }
    await store.remove(shareId);
  }

  // Stored access code, or null if it is not on this device.
  Future<StoredShareCode?> storedCode(String shareId) async {
    final entry = await store.get(shareId);
    if (entry == null) return null;
    if (!entry.expiresAt.isAfter(_now())) {
      await store.remove(shareId);
      return null;
    }
    return entry;
  }

  Future<void> purgeExpiredCodes() => store.purgeExpired(_now());
}
