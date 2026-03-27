import 'package:hive_flutter/hive_flutter.dart';
import '../models/translation_model.dart';
import '../utils/exceptions.dart';

class HiveCacheService {
  static const String _translationsBoxName = 'translations';
  static const int _maxCacheSize = 500;

  Box<TranslationEntry>? _box;

  // ─── Initialization ──────────────────────────────────────────────────────

  Future<void> init() async {
    try {
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(TranslationEntryAdapter());
      }
      _box = await Hive.openBox<TranslationEntry>(_translationsBoxName);
    } catch (e) {
      throw CacheException('فشل في تهيئة الكاش', details: e.toString());
    }
  }

  Box<TranslationEntry> get _safeBox {
    if (_box == null || !_box!.isOpen) {
      throw const CacheException('الكاش غير مفتوح');
    }
    return _box!;
  }

  // ─── Read ─────────────────────────────────────────────────────────────────

  /// Returns a cached translation if it exists, null otherwise
  TranslationEntry? getTranslation({
    required String text,
    required String fromLang,
    required String toLang,
  }) {
    try {
      final key = _buildKey(text, fromLang, toLang);
      return _safeBox.get(key);
    } catch (e) {
      // Don't throw on read failures — just return null and fetch from API
      return null;
    }
  }

  /// Returns all cached entries
  List<TranslationEntry> getAllEntries() {
    try {
      return _safeBox.values.toList();
    } catch (e) {
      return [];
    }
  }

  // ─── Write ────────────────────────────────────────────────────────────────

  /// Saves a translation to the cache
  Future<void> saveTranslation(TranslationEntry entry) async {
    try {
      await _evictIfNeeded();
      await _safeBox.put(entry.cacheKey, entry);
    } catch (e) {
      throw CacheException('فشل في حفظ الترجمة', details: e.toString());
    }
  }

  // ─── Search (Similar Words) ───────────────────────────────────────────────

  /// Finds cached entries whose source text is similar to [query]
  /// using case-insensitive substring matching + Levenshtein similarity
  List<TranslationEntry> findSimilar({
    required String query,
    required String fromLang,
    required String toLang,
    int maxResults = 5,
    double minSimilarity = 0.4,
  }) {
    if (query.trim().isEmpty) return [];

    try {
      final normalizedQuery = query.toLowerCase().trim();
      final allEntries = _safeBox.values
          .where((e) => e.fromLang == fromLang && e.toLang == toLang)
          .toList();

      final scored = <_ScoredEntry>[];

      for (final entry in allEntries) {
        final normalizedSource = entry.sourceText.toLowerCase().trim();

        // Skip exact match (already shown as result)
        if (normalizedSource == normalizedQuery) continue;

        double score = 0;

        // Substring bonus
        if (normalizedSource.contains(normalizedQuery) ||
            normalizedQuery.contains(normalizedSource)) {
          score += 0.5;
        }

        // Word-level overlap
        final queryWords = normalizedQuery.split(' ');
        final sourceWords = normalizedSource.split(' ');
        final commonWords =
            queryWords.where((w) => sourceWords.contains(w)).length;
        if (queryWords.isNotEmpty) {
          score += commonWords / queryWords.length * 0.5;
        }

        // Levenshtein similarity
        score += _similarityScore(normalizedQuery, normalizedSource) * 0.3;

        if (score >= minSimilarity) {
          scored.add(_ScoredEntry(entry, score));
        }
      }

      scored.sort((a, b) => b.score.compareTo(a.score));
      return scored.take(maxResults).map((e) => e.entry).toList();
    } catch (e) {
      return [];
    }
  }

  // ─── Delete ───────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    try {
      await _safeBox.clear();
    } catch (e) {
      throw CacheException('فشل في مسح الكاش', details: e.toString());
    }
  }

  Future<void> deleteEntry(TranslationEntry entry) async {
    try {
      await entry.delete();
    } catch (e) {
      throw CacheException('فشل في حذف السجل');
    }
  }

  // ─── Stats ────────────────────────────────────────────────────────────────

  int get cacheSize => _box?.length ?? 0;

  // ─── Private Helpers ──────────────────────────────────────────────────────

  String _buildKey(String text, String from, String to) =>
      '${text.toLowerCase().trim()}_${from}_$to';

  /// Remove oldest entries when cache is full
  Future<void> _evictIfNeeded() async {
    if (_safeBox.length >= _maxCacheSize) {
      final entries = _safeBox.values.toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final toDelete = entries.take(50).toList();
      for (final entry in toDelete) {
        await entry.delete();
      }
    }
  }

  /// Simple normalized Levenshtein distance → similarity in [0, 1]
  double _similarityScore(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final maxLen = a.length > b.length ? a.length : b.length;
    final dist = _levenshtein(a, b);
    return 1.0 - dist / maxLen;
  }

  int _levenshtein(String a, String b) {
    final m = a.length, n = b.length;
    final dp = List.generate(m + 1, (i) => List.filled(n + 1, 0));
    for (int i = 0; i <= m; i++) dp[i][0] = i;
    for (int j = 0; j <= n; j++) dp[0][j] = j;
    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        dp[i][j] = a[i - 1] == b[j - 1]
            ? dp[i - 1][j - 1]
            : 1 + [dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1]]
                    .reduce((x, y) => x < y ? x : y);
      }
    }
    return dp[m][n];
  }
}

class _ScoredEntry {
  final TranslationEntry entry;
  final double score;
  _ScoredEntry(this.entry, this.score);
}
