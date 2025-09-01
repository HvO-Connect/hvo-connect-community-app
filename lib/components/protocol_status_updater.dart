import 'package:app/components/http_request.dart';

class ProtocolStatusUpdater {
  Future<void> updateStatusOfProtocol(String protocolId, String status, {int retries = 10, Duration delay = const Duration(milliseconds: 350)}) async {
    int attempt = 1;

    while (attempt <= retries) {
      try {
        final response = await HttpRequest().sendRequest(
          method: HttpMethod.POST,
          endpoint: '/protocol/$protocolId/status',
          data: int.parse(status),
        );

        if (response.statusCode == 200 || response.statusCode == 405) {
          return;
        }
      } catch (e) {
        String errorMessage = e.toString();
        if (errorMessage.contains('status: 405')) {
          return;
        }
      }

      await Future.delayed(delay);
      attempt++;
    }
  }

}