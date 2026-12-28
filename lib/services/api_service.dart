import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/province.dart';

const String provincesEndpoint =
  'https://use.apiindonesia.id/api/v1/wilayah/provinsi';

/// Isi API key lewat --dart-define=API_INDONESIA_API_KEY=... saat menjalankan app.
const String _defaultApiKey =
    String.fromEnvironment('API_INDONESIA_API_KEY');

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode == null ? message : 'HTTP $statusCode: $message';
}

/// Membaca envelope API Indonesia yang membungkus hasil dalam properti `data`.
List<Province> parseProvinces(String responseBody) {
  final decoded = jsonDecode(responseBody);
  if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
    throw const FormatException('Format respons API provinsi tidak sesuai.');
  }

  return (decoded['data'] as List)
      .map((item) => Province.fromJson(Map<String, dynamic>.from(item as Map)))
      .toList();
}

/// Service hanya mengirim GET untuk mengambil daftar provinsi.
class ApiService {
  ApiService({
    http.Client? client,
    String apiKey = _defaultApiKey,
    this.useBackgroundIsolate = true,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey.trim();

  final http.Client _client;
  final String _apiKey;
  final bool useBackgroundIsolate;
  final List<HttpLogEntry> _logs = [];

  List<HttpLogEntry> get logs => List.unmodifiable(_logs);
  bool get hasApiKey => _apiKey.isNotEmpty;

  static const Duration _timeout = Duration(seconds: 15);

  void clearLogs() => _logs.clear();

  void _recordLog({
    required Uri uri,
    required int statusCode,
    required int durationMs,
    required String body,
    bool isError = false,
  }) {
    final trimmed = body.length > 360 ? '${body.substring(0, 360)}...' : body;
    _logs.insert(
      0,
      HttpLogEntry(
        method: 'GET',
        url: uri.toString(),
        statusCode: statusCode,
        durationMs: durationMs,
        timestamp: DateTime.now(),
        previewBody: trimmed,
        isError: isError,
      ),
    );
    if (_logs.length > 30) _logs.removeLast();
  }

  Future<List<Province>> fetchProvinces() async {
    final uri = Uri.parse(provincesEndpoint).replace(
      queryParameters: const {'page': '1', 'per_page': '100'},
    );
    final headers = <String, String>{'Accept': 'application/json'};
    if (_apiKey.isNotEmpty) headers['x-api-key'] = _apiKey;
    final stopwatch = Stopwatch()..start();

    try {
      final response =
          await _client.get(uri, headers: headers).timeout(_timeout);
      stopwatch.stop();
      final isOk = response.statusCode >= 200 && response.statusCode < 300;
      _recordLog(
        uri: uri,
        statusCode: response.statusCode,
        durationMs: stopwatch.elapsedMilliseconds,
        body: response.body,
        isError: !isOk,
      );

      if (!isOk) {
        var message = 'Gagal mengambil daftar provinsi.';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic> && decoded['error'] is Map) {
            message = (decoded['error']['message'] ?? message).toString();
          }
        } on FormatException {
          // Gunakan pesan umum jika server tidak mengirim JSON error.
        }
        if (response.statusCode == 401) {
          message = 'API key tidak ada atau tidak valid. Periksa konfigurasi key.';
        } else if (response.statusCode == 402) {
          message = 'Kredit API tidak mencukupi. Periksa dashboard API Indonesia.';
        }
        throw ApiException(message, statusCode: response.statusCode);
      }

      if (useBackgroundIsolate) {
        return await compute(parseProvinces, response.body);
      }
      return parseProvinces(response.body);
    } on ApiException {
      rethrow;
    } catch (error) {
      stopwatch.stop();
      _recordLog(
        uri: uri,
        statusCode: 0,
        durationMs: stopwatch.elapsedMilliseconds,
        body: error.toString(),
        isError: true,
      );
      throw ApiException('Tidak dapat mengambil daftar provinsi: $error');
    }
  }

  void dispose() => _client.close();
}
