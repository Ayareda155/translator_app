import 'package:hive/hive.dart';

part 'translation_model.g.dart';

@HiveType(typeId: 0)
class TranslationEntry extends HiveObject {
  @HiveField(0)
  final String sourceText;

  @HiveField(1)
  final String translatedText;

  @HiveField(2)
  final String fromLang;

  @HiveField(3)
  final String toLang;

  @HiveField(4)
  final DateTime createdAt;

  TranslationEntry({
    required this.sourceText,
    required this.translatedText,
    required this.fromLang,
    required this.toLang,
    required this.createdAt,
  });

  // Unique cache key
  String get cacheKey => '${sourceText.toLowerCase().trim()}_${fromLang}_$toLang';

  @override
  String toString() =>
      'TranslationEntry($sourceText -> $translatedText [$fromLang->$toLang])';
}
