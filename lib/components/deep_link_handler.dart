import 'package:app_links/app_links.dart';
import 'package:flutter/cupertino.dart';

class DeepLinkHandler {
  static String? pendingApiUrl;
  final AppLinks _appLinks = AppLinks();

  Stream<Uri> get uriStream => _appLinks.uriLinkStream;

  void init(BuildContext context) {
    _appLinks.uriLinkStream.listen(_handleUri);
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleUri(uri);
    });
  }

  Future<void> handleInitialUri() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        _handleUri(uri);
      }
    } catch (e) {
      debugPrint('$e');
    }
  }

  void _handleUri(Uri uri) {
    final encodedApiUrl = uri.queryParameters['apiUrl'];
    if (encodedApiUrl != null) {
      try {
        final decodedApiUrl = Uri.decodeComponent(encodedApiUrl);
        pendingApiUrl = decodedApiUrl;
      } catch (e) {
        debugPrint('$e');
      }
    }
  }

}
