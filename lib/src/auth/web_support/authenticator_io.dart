import 'package:openid_client/openid_client_io.dart' as io;

export 'package:openid_client/openid_client_io.dart';

typedef Authenticator = io.Authenticator;

// Gives callers the same function on every platform.
Future<void> processResult(Map<String, String> params) => io.Authenticator.processResult(params);

// Alias to avoid a conflict with the Flow class of Flutter.
typedef OidcFlow = io.Flow;
