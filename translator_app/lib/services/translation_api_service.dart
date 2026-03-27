import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/exceptions.dart';

class TranslationApiService {
  // LibreTranslate is free & open-source — can self-host or use public instances
  static const String _baseUrl = 'https://libretranslate.com';
  static const Duration _timeout = Duration(seconds: 15);

  // ─── Public API ───────────────────────────────────────────────────────────

  /// Translates [text] from [fromLang] to [toLang]
  /// Throws [TranslatorException] subclasses on failure
  Future<String> translate({
    required String text,
    required String fromLang,
    required String toLang,
    String? apiKey,
  }) async {
    _validateInput(text: text, fromLang: fromLang, toLang: toLang);

    final uri = Uri.parse('$_baseUrl/translate');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'q': text,
              'source': fromLang,
              'target': toLang,
              'format': 'text',
              if (apiKey != null) 'api_key': apiKey,
            }),
          )
          .timeout(_timeout);

      return _parseResponse(response);
    } on SocketException {
      throw const NoInternetException();
    } on TimeoutException {
      throw const TimeoutException();
    } on TranslatorException {
      rethrow; // already typed, bubble up
    } catch (e) {
      throw ApiException('حدث خطأ غير متوقع', details: e.toString());
    }
  }

  /// Fetches list of supported languages from LibreTranslate
  Future<List<Map<String, String>>> fetchSupportedLanguages() async {
    try {
      final uri = Uri.parse('$_baseUrl/languages');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((l) => {'code': l['code'] as String, 'name': l['name'] as String})
            .toList();
      }
      return [];
    } catch (_) {
      return []; // Non-critical — we have a hardcoded fallback list
    }
  }

  // ─── Validation ───────────────────────────────────────────────────────────

  void _validateInput({
    required String text,
    required String fromLang,
    required String toLang,
  }) {
    if (text.trim().isEmpty) {
      throw const InvalidInputException('النص فارغ، اكتب شيئاً للترجمة');
    }
    if (text.trim().length > 5000) {
      throw const InvalidInputException('النص طويل جداً (الحد الأقصى 5000 حرف)');
    }
    if (fromLang == toLang) {
      throw const SameLanguageException();
    }
  }

  // ─── Response Parsing ─────────────────────────────────────────────────────

  String _parseResponse(http.Response response) {
    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data.containsKey('translatedText')) {
          final result = data['translatedText'] as String;
          if (result.trim().isEmpty) {
            throw const ApiException('الترجمة جاءت فارغة');
          }
          return result;
        }

        // Error from API with 200 status (rare edge case)
        if (data.containsKey('error')) {
          throw ApiException(data['error'] as String);
        }

        throw const ApiException('استجابة غير متوقعة من الخادم');
      } on FormatException {
        throw const ApiException('خطأ في تحليل الاستجابة');
      }
    }

    throw ApiException.fromStatusCode(response.statusCode);
  }
}
