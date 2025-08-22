import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app/src/secure_store.dart';
import 'package:app/src/auth/backend_service_page.dart';
import 'notifier/online_status_notifier.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';

enum HttpMethod { GET, POST, PUT, DELETE, DELETE_WITH_BODY  }

class HttpRequest {
  final Duration timeout;
  final String apiVersion;
  HttpRequest({this.timeout = const Duration(seconds: 3), this.apiVersion = 'v1'});

  Future<String?> getBaseUrl() async {
    return await SecureStore.read(key: "apiUrl");
  }

  Future<Uri> buildUrl(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final fullUrl = '${baseUrl!.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl}'
        '/$apiVersion'
        '${endpoint.startsWith('/') ? endpoint : '/$endpoint'}';
    return Uri.parse(fullUrl);
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await OIDCWebAuth.instance.ensureFreshAccessToken();

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<http.Response> sendRequest({
    required HttpMethod method,
    required String endpoint,
    dynamic data,
    BuildContext? context,
  }) async {
    final url = await buildUrl(endpoint);
    final headers = await getHeaders();

    if (data is String) {
      return _makeRequest(() async {
        switch (method) {
          case HttpMethod.GET:
            return http.get(url, headers: headers);
          case HttpMethod.POST:
            return http.post(url, headers: headers, body: data);
          case HttpMethod.PUT:
            return http.put(url, headers: headers, body: data);
          case HttpMethod.DELETE:
            return http.delete(url, headers: headers);
          case HttpMethod.DELETE_WITH_BODY:
            final req = http.Request('DELETE', url)
              ..headers.addAll(headers)
              ..body = jsonEncode(data);
            final streamed = await req.send();
            return http.Response.fromStream(streamed);
        }
      }, context);
    }

    return _makeRequest(() async {
      switch (method) {
        case HttpMethod.GET:
          return http.get(url, headers: headers);
        case HttpMethod.POST:
          return http.post(url, headers: headers, body: jsonEncode(data));
        case HttpMethod.PUT:
          return http.put(url, headers: headers, body: jsonEncode(data));
        case HttpMethod.DELETE:
          return http.delete(url, headers: headers);
        case HttpMethod.DELETE_WITH_BODY:
          final req = http.Request('DELETE', url)
            ..headers.addAll(headers)
            ..body = jsonEncode(data);
          final streamed = await req.send();
          return http.Response.fromStream(streamed);
      }
    }, context);
  }

  Future<http.Response> _makeRequest(
      Future<http.Response> Function() requestFunc, BuildContext? context) async {
    try {
      final response = await requestFunc().timeout(timeout);

      if (response.statusCode == 401 && context != null && context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const BackendServicePage()),
              (route) => false,
        );
      }

      return _handleResponse(response);
    } on SocketException catch (_) {
      await OnlineStatusNotifier().checkIfSystemIsOnline();
      throw Exception('Network error – possibly offline');
    } on TimeoutException catch (_) {
      await OnlineStatusNotifier().checkIfSystemIsOnline();
      throw Exception('Request timeout');
    } on HttpException catch (e) {
      throw Exception('Backend responded with error: ${e.statusCode}');
    } catch (e) {
      throw Exception('Request error: $e');
    }
  }

  http.Response _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final isOnline = OnlineStatusNotifier().isOnline;
      if (!isOnline){
        OnlineStatusNotifier().checkIfSystemIsOnline();
      }
      return response;
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }
}

class HttpException implements Exception {
  final int statusCode;
  final String body;
  HttpException(this.statusCode, this.body);

  @override
  String toString() => 'HttpException: $statusCode – $body';
}