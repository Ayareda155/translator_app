import 'package:flutter/foundation.dart';
import '../models/translation_model.dart';
import '../models/language_model.dart';
import '../services/hive_cache_service.dart';
import '../services/translation_api_service.dart';
import '../utils/exceptions.dart';

enum TranslationStatus { idle, loading, success, error, cached }

class TranslationProvider extends ChangeNotifier {
  final HiveCacheService _cache;
  final TranslationApiService _api;

  TranslationProvider({
    HiveCacheService? cache,
    TranslationApiService? api,
  })  : _cache = cache ?? HiveCacheService(),
        _api = api ?? TranslationApiService();

  // ─── State ────────────────────────────────────────────────────────────────

  TranslationStatus _status = TranslationStatus.idle;
  String _translatedText = '';
  String _errorMessage = '';
  String? _errorDetails;

  Language _fromLanguage = Language.findByCode('en');
  Language _toLanguage = Language.findByCode('ar');

  List<TranslationEntry> _similarEntries = [];
  List<TranslationEntry> _history = [];

  bool _isFromCache = false;

  // ─── Getters ──────────────────────────────────────────────────────────────

  TranslationStatus get status => _status;
  String get translatedText => _translatedText;
  String get errorMessage => _errorMessage;
  String? get errorDetails => _errorDetails;
  Language get fromLanguage => _fromLanguage;
  Language get toLanguage => _toLanguage;
  List<TranslationEntry> get similarEntries => _similarEntries;
  List<TranslationEntry> get history => _history;
  bool get isLoading => _status == TranslationStatus.loading;
  bool get isFromCache => _isFromCache;
  bool get hasError => _status == TranslationStatus.error;
  int get cacheSize => _cache.cacheSize;

  // ─── Init ─────────────────────────────────────────────────────────────────

  Future<void> init() async {
    try {
      await _cache.init();
      _loadHistory();
      notifyListeners();
    } on CacheException catch (e) {
      _setError(e.message, e.details);
    }
  }

  // ─── Translation ──────────────────────────────────────────────────────────

  Future<void> translate(String text) async {
    // Reset state
    _setLoading();
    _similarEntries = [];

    try {
      // 1️⃣ Check cache first
      final cached = _cache.getTranslation(
        text: text,
        fromLang: _fromLanguage.code,
        toLang: _toLanguage.code,
      );

      if (cached != null) {
        _setSuccess(cached.translatedText, fromCache: true);
        _loadHistory();
        return;
      }

      // 2️⃣ Fetch from API
      final result = await _api.translate(
        text: text,
        fromLang: _fromLanguage.code,
        toLang: _toLanguage.code,
      );

      // 3️⃣ Save to Hive cache
      final entry = TranslationEntry(
        sourceText: text,
        translatedText: result,
        fromLang: _fromLanguage.code,
        toLang: _toLanguage.code,
        createdAt: DateTime.now(),
      );
      await _cache.saveTranslation(entry);

      _setSuccess(result, fromCache: false);
      _loadHistory();
    } on TranslatorException catch (e) {
      _setError(e.message, e.details);
    } catch (e) {
      _setError('خطأ غير متوقع', e.toString());
    }
  }

  // ─── Similar Words Search ─────────────────────────────────────────────────

  void searchSimilar(String query) {
    if (query.trim().isEmpty) {
      _similarEntries = [];
      notifyListeners();
      return;
    }

    _similarEntries = _cache.findSimilar(
      query: query,
      fromLang: _fromLanguage.code,
      toLang: _toLanguage.code,
    );
    notifyListeners();
  }

  // ─── Language Swap ────────────────────────────────────────────────────────

  void swapLanguages() {
    final temp = _fromLanguage;
    _fromLanguage = _toLanguage;
    _toLanguage = temp;
    _reset();
  }

  void setFromLanguage(Language lang) {
    if (lang.code == _toLanguage.code) {
      swapLanguages();
      return;
    }
    _fromLanguage = lang;
    _reset();
  }

  void setToLanguage(Language lang) {
    if (lang.code == _fromLanguage.code) {
      swapLanguages();
      return;
    }
    _toLanguage = lang;
    _reset();
  }

  // ─── Cache Management ─────────────────────────────────────────────────────

  Future<void> clearCache() async {
    try {
      await _cache.clearAll();
      _history = [];
      notifyListeners();
    } on CacheException catch (e) {
      _setError(e.message, e.details);
    }
  }

  Future<void> deleteHistoryEntry(TranslationEntry entry) async {
    try {
      await _cache.deleteEntry(entry);
      _loadHistory();
    } catch (_) {}
  }

  // ─── Private ──────────────────────────────────────────────────────────────

  void _loadHistory() {
    _history = _cache
        .getAllEntries()
        .where((e) =>
            e.fromLang == _fromLanguage.code && e.toLang == _toLanguage.code)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  void _setLoading() {
    _status = TranslationStatus.loading;
    _translatedText = '';
    _errorMessage = '';
    _errorDetails = null;
    _isFromCache = false;
    notifyListeners();
  }

  void _setSuccess(String text, {required bool fromCache}) {
    _status = fromCache ? TranslationStatus.cached : TranslationStatus.success;
    _translatedText = text;
    _isFromCache = fromCache;
    notifyListeners();
  }

  void _setError(String message, [String? details]) {
    _status = TranslationStatus.error;
    _errorMessage = message;
    _errorDetails = details;
    notifyListeners();
  }

  void _reset() {
    _status = TranslationStatus.idle;
    _translatedText = '';
    _errorMessage = '';
    _similarEntries = [];
    _isFromCache = false;
    _loadHistory();
    notifyListeners();
  }
}
