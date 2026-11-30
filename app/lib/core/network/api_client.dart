// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/token_store.dart';
import 'api_exception.dart';

class ApiResponse {
  const ApiResponse({
    required this.data,
    required this.headers,
    required this.statusCode,
  });

  final dynamic data;
  final Map<String, String> headers;
  final int statusCode;
}

class ApiClient {
  ApiClient({required http.Client client, required TokenStore tokenStore})
    : _client = client,
      _tokenStore = tokenStore;

  final http.Client _client;
  final TokenStore _tokenStore;

  Future<ApiResponse> request(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool includeAccessToken = true,
  }) async {
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    if (headers != null) request.headers.addAll(headers);
    if (includeAccessToken) {
      final token = await _tokenStore.readAccessToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    http.StreamedResponse streamed;
    try {
      streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 30));
    } on Exception catch (error) {
      throw ApiException('Не удалось связаться с Океан.Маркет: $error');
    }

    http.Response response;
    try {
      // The timeout must cover the response body as well, not only headers.
      response = await http.Response.fromStream(
        streamed,
      ).timeout(const Duration(seconds: 30));
    } on Exception catch (error) {
      throw ApiException('Не удалось получить ответ Океан.Маркет: $error');
    }
    dynamic decoded;
    if (response.body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        decoded = response.body;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final map = decoded is Map ? decoded : const <String, dynamic>{};
      final message =
          map['message']?.toString() ??
          'Ошибка сервера (${response.statusCode}).';
      final code = map['code']?.toString() ?? '';
      throw ApiException(message, code: code, statusCode: response.statusCode);
    }

    return ApiResponse(
      data: decoded,
      headers: response.headers,
      statusCode: response.statusCode,
    );
  }
}
