import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'app_logger.dart';

const _defaultHeaders = <String, String>{'User-Agent': 'CarbuSimul/1.0'};
const _defaultTimeout = Duration(seconds: 15);
const _maxAttempts = 3;

// ── Client injectable ───────────────────────────────────────────────────────
//
// Un client unique partagé par tous les services réseau. Peut être remplacé
// dans les tests via [setHttpClient] (p.ex. avec `http.MockClient`).

http.Client _client = http.Client();

/// Remplace le client HTTP global — **à utiliser dans les tests uniquement**.
///
/// Retourne le client précédent pour permettre de restaurer l'état.
http.Client setHttpClient(http.Client client) {
  final previous = _client;
  _client = client;
  return previous;
}

bool _isTransient(Object e) =>
    e is SocketException ||
    e is TimeoutException ||
    e is http.ClientException;

bool _retryableStatus(int code) => code == 408 || code == 429 || code >= 500;

Duration _backoff(int attempt) =>
    Duration(milliseconds: (200 * math.pow(2, attempt)).toInt());

Future<T> _withRetry<T>(
  String label,
  Future<T> Function() run, {
  int maxAttempts = _maxAttempts,
}) async {
  Object? lastError;
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    try {
      return await run();
    } on Exception catch (e) {
      lastError = e;
      if (!_isTransient(e) || attempt == maxAttempts - 1) rethrow;
      appLog.fine('$label retry ${attempt + 1}/$maxAttempts after $e');
      await Future<void>.delayed(_backoff(attempt));
    }
  }
  throw lastError ?? Exception('$label failed');
}

Future<http.Response> httpGetRetry(
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = _defaultTimeout,
  int maxAttempts = _maxAttempts,
  bool retryOn5xx = true,
}) async {
  return _withRetry('GET $uri', () async {
    final res = await _client
        .get(uri, headers: {..._defaultHeaders, ...?headers})
        .timeout(timeout);
    if (retryOn5xx && _retryableStatus(res.statusCode)) {
      throw http.ClientException('HTTP ${res.statusCode}', uri);
    }
    return res;
  }, maxAttempts: maxAttempts);
}

Future<http.Response> httpPostRetry(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
  Duration timeout = _defaultTimeout,
  int maxAttempts = _maxAttempts,
  bool retryOn5xx = true,
}) async {
  return _withRetry('POST $uri', () async {
    final res = await _client
        .post(uri, headers: {..._defaultHeaders, ...?headers}, body: body)
        .timeout(timeout);
    if (retryOn5xx && _retryableStatus(res.statusCode)) {
      throw http.ClientException('HTTP ${res.statusCode}', uri);
    }
    return res;
  }, maxAttempts: maxAttempts);
}
