// AES-256-GCM: WebCrypto in the browser, pointycastle elsewhere.
// Both use the same format.
export 'aes_gcm_pointycastle.dart' if (dart.library.js_interop) 'aes_gcm_webcrypto.dart';
