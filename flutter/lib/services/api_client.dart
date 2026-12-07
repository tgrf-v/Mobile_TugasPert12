import 'dart:convert';
import 'package:http/http.dart' as http;

const String defaultApiBaseUrl = 'http://127.0.0.1:8000';

/// Exception terstruktur untuk error jaringan maupun status HTTP 4xx/5xx.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  bool get isNetworkError => statusCode == null;

  @override
  String toString() => message;
}

/// Lapisan HTTP generik yang memisahkan logika jaringan dari widget UI.
class ApiClient {
  final http.Client client;
  final String baseUrl;

  ApiClient(this.client, {this.baseUrl = defaultApiBaseUrl});

  Future<dynamic> request(
    String endpoint,
    String method, {
    int? id,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl/$endpoint').replace(
      queryParameters: id == null ? null : {'id': '$id'},
    );
    late http.Response response;
    try {
      final req = http.Request(method, uri)
        ..headers['Content-Type'] = 'application/json';
      if (body != null) {
        req.body = jsonEncode(body);
      }
      final streamed = await client.send(req).timeout(const Duration(seconds: 10));
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server API ($baseUrl). Pastikan backend PHP aktif.',
      );
    }

    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        throw ApiException(
          'Respons server bukan JSON yang valid',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMsg = data is Map ? data['error']?.toString() : null;
      final friendly = response.statusCode == 409
          ? (serverMsg ?? 'Data sudah terdaftar (duplikat).')
          : (serverMsg ?? 'Permintaan gagal');
      throw ApiException(
        'HTTP ${response.statusCode}: $friendly',
        statusCode: response.statusCode,
      );
    }
    return data;
  }

  void close() => client.close();
}
