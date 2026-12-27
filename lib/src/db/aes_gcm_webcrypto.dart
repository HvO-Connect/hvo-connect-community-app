import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// AES-256-GCM with the WebCrypto of the browser.
class AesGcm {
  // The key can be used, but not read back.
  final Future<web.CryptoKey> _key;

  AesGcm(Uint8List key) : _key = _import(key);

  static Future<web.CryptoKey> _import(Uint8List key) {
    return web.window.crypto.subtle
        .importKey('raw', key.toJS, 'AES-GCM'.toJS, false, ['encrypt'.toJS, 'decrypt'.toJS].toJS)
        .toDart;
  }

  Future<Uint8List> encrypt(Uint8List nonce, Uint8List aad, Uint8List plaintext) async {
    final result = await web.window.crypto.subtle.encrypt(_params(nonce, aad), await _key, plaintext.toJS).toDart;
    return (result! as JSArrayBuffer).toDart.asUint8List();
  }

  // Throws if the key is wrong or the data was changed.
  Future<Uint8List> decrypt(Uint8List nonce, Uint8List aad, Uint8List sealed) async {
    final result = await web.window.crypto.subtle.decrypt(_params(nonce, aad), await _key, sealed.toJS).toDart;
    return (result! as JSArrayBuffer).toDart.asUint8List();
  }

  // Parameters for the WebCrypto calls.
  static JSObject _params(Uint8List nonce, Uint8List aad) {
    return JSObject()
      ..['name'] = 'AES-GCM'.toJS
      ..['iv'] = nonce.toJS
      ..['additionalData'] = aad.toJS
      ..['tagLength'] = 128.toJS;
  }
}
