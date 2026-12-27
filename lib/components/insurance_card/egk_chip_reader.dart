import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'egk_chip_data.dart';

// Why reading the chip failed.
enum EgkChipError {
  // No USB card reader attached.
  noReader,

  // The user did not allow access to the reader.
  permissionDenied,

  // No card in the reader.
  noCard,

  // The card is not a health card.
  notEgk,

  // The reader is not supported.
  unsupportedReader,

  // The card needs an authentication that the app does not support.
  authRequired,

  // Communication or data error.
  failed,
}

class EgkChipException implements Exception {
  final EgkChipError error;

  const EgkChipException(this.error);

  @override
  String toString() => 'EgkChipException($error)';
}

// Whether this platform supports the USB card reader.
bool egkChipReadSupported({TargetPlatform? platform, String? iosVersion}) {
  if (kIsWeb) return false;
  switch (platform ?? defaultTargetPlatform) {
    case TargetPlatform.android:
      return true;
    case TargetPlatform.iOS:
      final version = iosVersion ?? Platform.operatingSystemVersion;
      final major = int.tryParse(RegExp(r'\d+').firstMatch(version)?.group(0) ?? '');
      return major != null && major >= 16;
    default:
      return false;
  }
}

// Reads the health card with a USB card reader.
// The data is neither logged nor stored.
class EgkChipReader {
  static const MethodChannel _channel = MethodChannel('egk_card_reader');

  // Whether a USB card reader is attached.
  Future<bool> readerAttached() async {
    try {
      return await _channel.invokeMethod<bool>('readerAttached') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  // Reads the card and asks for USB access on first use.
  Future<EgkChipFiles> read() async {
    final Map<Object?, Object?>? data;
    try {
      data = await _channel.invokeMapMethod<Object?, Object?>('read');
    } on PlatformException catch (e) {
      throw EgkChipException(_error(e.code));
    } on MissingPluginException {
      throw const EgkChipException(EgkChipError.noReader);
    }
    final personal = data?['pd'];
    final insurance = data?['vd'];
    if (personal is! Uint8List || insurance is! Uint8List) {
      throw const EgkChipException(EgkChipError.failed);
    }
    return EgkChipFiles(personal, insurance);
  }

  static EgkChipError _error(String code) => switch (code) {
    'NO_READER' => EgkChipError.noReader,
    'PERMISSION_DENIED' => EgkChipError.permissionDenied,
    'NO_CARD' => EgkChipError.noCard,
    'NOT_EGK' => EgkChipError.notEgk,
    'UNSUPPORTED_READER' => EgkChipError.unsupportedReader,
    'AUTH_REQUIRED' => EgkChipError.authRequired,
    _ => EgkChipError.failed,
  };
}
